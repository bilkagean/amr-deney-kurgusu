# cloud/gcp_stan_isci.R
# Run 1 (Pilot: 11 Stan) ve Run 3 (Ana: kalan 189 Stan) ortak GCP Stan işçisi.
# S-08 kuralları:
#   - Model: stan/temel_model_e1_egitim.stan (temel_model_e1.stan ile birebir aynı model/sonsal)
#   - Ayar:  4 zincir x (2000 ısınma + 4000 örnek), init = 0.2
#            Deneme 1: adapt_delta = 0.95, max_treedepth = 10
#            Deneme 2 (Ö-7A merdiveni, AYNI veri — seçim yanlılığı 0): adapt_delta = 0.99, max_treedepth = 12
#            Deneme 3 (S-08 Kural 4 — yalnız 0.99 da geçmezse yeni tohum): adapt_delta = 0.99, max_treedepth = 12
#   - Yakınsama kuralı: R̂ < 1.01, bulk-ESS > 400, tail-ESS > 400, ıraksama = 0 (tüm parametreler)
#   - Geçmezse: teşhis kaydedilir, raporlanır; 0.99 merdiveninde bile yakınsamayan oran %5'i aşarsa durulur.
#   - Çıktı: 200 inceltilmiş sonsal çekilişi (160 üst/grup parametresi, ~140 KB/uyum) + teşhis CSV;
#            her uyum biter bitmez GCS kovasına checkpoint'lenir ve ham CSV'ler silinir.
#
# Kullanım:
#   Rscript cloud/gcp_stan_isci.R <gorev_csv> <paket_rds> <stan_exe> <cikti_dir> <id_virgullu> <gcs_prefix> <paralel_is>

suppressMessages({
  library(data.table)
  library(cmdstanr)
  library(posterior)
  library(parallel)
})

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 7L) {
  stop("Kullanım: Rscript gcp_stan_isci.R <gorev_csv> <paket_rds> <stan_exe> <cikti_dir> <ids> <gcs_prefix_or_NONE> <paralel_is>")
}

gorev_csv  <- args[1]
paket_rds  <- args[2]
stan_exe   <- args[3]
cikti_dir  <- args[4]
id_str     <- args[5]
gcs_prefix <- args[6]
n_par      <- as.integer(args[7])

dir.create(cikti_dir, showWarnings = FALSE, recursive = TRUE)
gorev <- fread(gorev_csv)
paket <- readRDS(paket_rds)

# R/benzetim_veri_uret.R dosyasını bul (yerelde ya da /opt/amr/ altında)
uret_aday <- c("R/benzetim_veri_uret.R", "/opt/amr/R/benzetim_veri_uret.R", file.path(dirname(paket_rds), "benzetim_veri_uret.R"))
uret_yol <- uret_aday[file.exists(uret_aday)][1]
if (is.na(uret_yol)) stop("benzetim_veri_uret.R bulunamadı!")
source(uret_yol)

# Derlenmiş Stan çalıştırılabilirini yükle (yoksa .stan dosyasından derle)
mod <- if (grepl("\\.stan$", stan_exe)) {
  cmdstan_model(stan_exe, stanc_options = list("O1"), quiet = TRUE)
} else {
  cmdstan_model(exe_file = stan_exe)
}

# ID listesini ayrıştır ("1,2,3" veya "1:10,101")
parse_ids <- function(s) {
  parts <- trimws(unlist(strsplit(s, ",")))
  out <- integer()
  for (p in parts) {
    if (grepl(":", p, fixed = TRUE)) {
      ab <- as.integer(unlist(strsplit(p, ":")))
      out <- c(out, seq.int(ab[1], ab[2]))
    } else if (nzchar(p)) {
      out <- c(out, as.integer(p))
    }
  }
  unique(out)
}
hedef_ids <- parse_ids(id_str)
cat(sprintf("=== GCP Stan İşçisi Başladı | %d görev | paralel=%d | GCS=%s ===\n",
            length(hedef_ids), n_par, gcs_prefix))

ust_kayit <- c("m_g", "tau_g", "delta_g", "s_u", "s_v", "sigma_eta", "sigma_eps", "nu")

gcs_var_mi <- function(dosya_adi) {
  if (identical(gcs_prefix, "NONE") || !nzchar(gcs_prefix)) return(FALSE)
  rc <- system2("gsutil", c("-q", "stat", paste0(sub("/$", "", gcs_prefix), "/", dosya_adi)),
                stdout = FALSE, stderr = FALSE)
  identical(rc, 0L)
}

gcs_yukle <- function(yerel_yol) {
  if (identical(gcs_prefix, "NONE") || !nzchar(gcs_prefix)) return(invisible(TRUE))
  rc <- system2("gsutil", c("-q", "cp", yerel_yol, paste0(sub("/$", "", gcs_prefix), "/")),
                stdout = FALSE, stderr = FALSE)
  if (!identical(rc, 0L)) warning("gsutil yükleme uyarısı: ", yerel_yol)
}

tek_stan_kos <- function(sid) {
  row <- gorev[stan_id == sid]
  if (nrow(row) != 1L) stop("stan_id bulunamadı: ", sid)

  rds_ad <- sprintf("stan_%03d.rds", sid)
  tes_ad <- sprintf("stan_%03d_teshis.csv", sid)
  rds_yol <- file.path(cikti_dir, rds_ad)
  tes_yol <- file.path(cikti_dir, tes_ad)

  # Checkpoint kontrolü: yerelde ya da GCS'de zaten varsa atla
  if (file.exists(rds_yol) || gcs_var_mi(rds_ad)) {
    cat(sprintf("[stan_%03d] Zaten mevcut (checkpoint), atlanıyor.\n", sid))
    return(data.table(stan_id = sid, durum = "MEVCUT", deneme = 0L, duvar_sn = 0, cekirdek_sn = 0,
                      max_rhat = NA_real_, min_bulk = NA_real_, min_tail = NA_real_, iraksama = NA_integer_, gecti = TRUE))
  }

  tes_satirlar <- list()
  secilen_fit <- NULL
  secilen_tohum_eg <- NA_integer_
  secilen_tohum_st <- NA_integer_

  for (den in 1:3) {
    # Deneme 1: adapt_delta=0.95, max_treedepth=10 (orijinal veri)
    # Deneme 2: adapt_delta=0.99, max_treedepth=12 (AYNI sentetik veri — Ö-7A merdiveni, seçim yanlılığı yok)
    # Deneme 3: adapt_delta=0.99, max_treedepth=12 (yeni sentetik veri — S-08 Kural 4)
    ad_val <- if (den == 1L) 0.95 else 0.99
    td_val <- if (den == 1L) 10L  else 12L
    t_eg   <- if (den <= 2L) row$tohum_egitim else row$tohum_egitim + 100000L
    t_st   <- row$tohum_stan + (den - 1L) * 100000L
    eg <- uret_egitim_verisi(paket, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, tohum = t_eg)

    tmp_csv <- file.path(cikti_dir, sprintf("tmp_csv_%03d_d%d", sid, den))
    dir.create(tmp_csv, showWarnings = FALSE, recursive = TRUE)

    t0 <- Sys.time()
    fit <- tryCatch(
      mod$sample(
        data = eg$stan_veri,
        chains = 4L, parallel_chains = 4L,
        iter_warmup = 2000L, iter_sampling = 4000L,
        adapt_delta = ad_val, max_treedepth = td_val, init = 0.2, seed = t_st,
        refresh = 0L, show_messages = FALSE,
        output_dir = tmp_csv
      ),
      error = function(e) e
    )
    wall <- as.numeric(difftime(Sys.time(), t0, units = "secs"))

    if (inherits(fit, "error")) {
      tes_satirlar[[den]] <- data.table(
        stan_id = sid, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, m_idx = row$m_idx,
        deneme = den, adapt_delta = ad_val, max_treedepth = td_val,
        tohum_egitim = t_eg, tohum_stan = t_st,
        duvar_sn = round(wall, 1), cekirdek_sn = NA_real_,
        max_rhat = NA_real_, min_bulk = NA_real_, min_tail = NA_real_,
        iraksama = NA_integer_, gecti = FALSE,
        not = paste("HATA:", conditionMessage(fit))
      )
      unlink(tmp_csv, recursive = TRUE)
      next
    }

    cek_sn <- sum(fit$time()$chains$total)
    oz <- as.data.table(fit$summary(NULL, "rhat", "ess_bulk", "ess_tail"))[variable != "lp__"]
    dg <- fit$diagnostic_summary(quiet = TRUE)
    rhat   <- max(oz$rhat, na.rm = TRUE)
    bulk   <- min(oz$ess_bulk, na.rm = TRUE)
    tail_e <- min(oz$ess_tail, na.rm = TRUE)
    irak   <- sum(dg$num_divergent)
    gecti  <- is.finite(rhat) && (rhat < 1.01) && (bulk > 400) && (tail_e > 400) && (irak == 0L)

    tes_satirlar[[den]] <- data.table(
      stan_id = sid, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, m_idx = row$m_idx,
      deneme = den, adapt_delta = ad_val, max_treedepth = td_val,
      tohum_egitim = t_eg, tohum_stan = t_st,
      duvar_sn = round(wall, 1), cekirdek_sn = round(cek_sn, 1),
      max_rhat = round(rhat, 4), min_bulk = round(bulk, 1), min_tail = round(tail_e, 1),
      iraksama = as.integer(irak), gecti = gecti,
      not = if (gecti) "OK" else "YAKINSAMADI"
    )

    cat(sprintf("[stan_%03d | I=%d %s | d=%d ad=%.2f] duvar=%.0fs cek=%.0fs R̂=%.4f bulk=%.0f tail=%.0f div=%d -> %s\n",
                sid, row$I_ulke, row$asiri_duzey, den, ad_val, wall, cek_sn, rhat, bulk, tail_e, irak,
                if (gecti) "GECTI" else "GECMEDI"))

    if (gecti) {
      # 16.000 çekilişten deterministik olarak 200 çekiliş çek (ilk 50'si D=50, tamamı D=200 kontrolü)
      dr_mat <- fit$draws(variables = ust_kayit, format = "draws_matrix")
      set.seed(4100000L + sid)
      idx200 <- sample.int(nrow(dr_mat), 200L, replace = FALSE)
      cek200 <- as.matrix(dr_mat[idx200, , drop = FALSE])
      secilen_fit <- list(
        stan_id = sid, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, m_idx = row$m_idx,
        deneme = den, adapt_delta = ad_val, max_treedepth = td_val,
        tohum_egitim = t_eg, tohum_stan = t_st,
        duvar_sn = wall, cekirdek_sn = cek_sn,
        max_rhat = rhat, min_bulk = bulk, min_tail = tail_e, iraksama = irak,
        cek200 = cek200,
        cmdstan_surum = cmdstan_version()
      )
      unlink(tmp_csv, recursive = TRUE)
      break
    }
    unlink(tmp_csv, recursive = TRUE)
  }

  tes_dt <- rbindlist(tes_satirlar, fill = TRUE)
  fwrite(tes_dt, tes_yol)
  gcs_yukle(tes_yol)

  if (!is.null(secilen_fit)) {
    saveRDS(secilen_fit, rds_yol, compress = "xz")
    gcs_yukle(rds_yol)
  }
  tes_dt[.N, .(stan_id, durum = not, deneme, duvar_sn, cekirdek_sn, max_rhat, min_bulk, min_tail, iraksama, gecti)]
}

# Paralel çalıştır (her iş 4 zincir kullanır -> n_par <= floor(vCPU / 4))
son_list <- if (n_par <= 1L) {
  lapply(hedef_ids, tek_stan_kos)
} else {
  mclapply(hedef_ids, tek_stan_kos, mc.cores = n_par, mc.preschedule = FALSE)
}
son_dt <- rbindlist(son_list, fill = TRUE)
ozet_yol <- file.path(cikti_dir, sprintf("ozet_batch_%s.csv", format(Sys.time(), "%Y%m%d_%H%M%S")))
fwrite(son_dt, ozet_yol)
gcs_yukle(ozet_yol)

cat("\n=== BATCH ÖZETİ ===\n")
print(son_dt)
ilk_basarisiz <- sum(son_dt$durum != "MEVCUT" & (son_dt$deneme > 1L | !son_dt$gecti), na.rm = TRUE)
merdiven_sonrasi_basarisiz <- sum(son_dt$durum != "MEVCUT" & (son_dt$deneme > 2L | !son_dt$gecti), na.rm = TRUE)
toplam_yeni <- sum(son_dt$durum != "MEVCUT", na.rm = TRUE)
if (toplam_yeni > 0L) {
  cat(sprintf("ad=0.95 geçmeyen: %d / %d (%%%.1f) | ad=0.99 merdiveni sonrası yeni tohum/başarısız: %d / %d (%%%.1f) | Kesin başarısız: %d\n",
              ilk_basarisiz, toplam_yeni, 100 * ilk_basarisiz / toplam_yeni,
              merdiven_sonrasi_basarisiz, toplam_yeni, 100 * merdiven_sonrasi_basarisiz / toplam_yeni,
              sum(!son_dt$gecti, na.rm = TRUE)))
}
