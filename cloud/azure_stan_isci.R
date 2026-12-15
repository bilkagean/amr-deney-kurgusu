# cloud/azure_stan_isci.R
# Run 3b (Azure Container Apps Job / yerel Mac / herhangi bir bulut) tek-Stan işçisi.
# S-08 + U-04 kuralları (cloud/gcp_stan_isci.R ile BİREBİR aynı model, tohum ve yakınsama merdiveni):
#   - Model: stan/temel_model_e1_egitim.stan (temel_model_e1.stan ile birebir aynı model/sonsal)
#   - Deneme 1: adapt_delta = 0.95, max_treedepth = 10 (orijinal tohum_egitim)
#   - Deneme 2: adapt_delta = 0.99, max_treedepth = 12 (AYNI sentetik veri — Ö-7A merdiveni, seçim yanlılığı 0)
#   - Deneme 3..MAX_DENEME: adapt_delta = 0.99, max_treedepth = 12 (yeni sentetik veri — S-08 Kural 4 / U-07)
#   - Yakınsama kuralı: R̂ < 1.01, bulk-ESS > 400, tail-ESS > 400, ıraksama = 0
#   - Çıktı: 200 inceltilmiş çekiliş (.rds, ~215 KB) + teşhis CSV; isteğe bağlı Azure Blob SAS URL'ye PUT.
#
# Kullanım:
#   Rscript cloud/azure_stan_isci.R <stan_id> [cikti_dir]
#   Ortam değişkenleri (opsiyonel):
#     BLOB_BASE_URL  : https://<hesap>.blob.core.windows.net/stan-uyumlar
#     BLOB_SAS_TOKEN : sv=... (başında ? olmadan)
#     AMR_APP_DIR    : /app (varsayılan)
#     START_DENEME   : başlangıç deneme no (varsayılan 1; Modal'da d=1..3 bitenler için 4)
#     MAX_DENEME     : azami deneme no (varsayılan 3; 15-ülke U-07 devamı için 5)

suppressMessages({
  library(data.table)
  library(cmdstanr)
  library(posterior)
})

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1L) stop("Kullanım: Rscript azure_stan_isci.R <stan_id> [cikti_dir]")
sid <- as.integer(args[1])
cikti_dir <- if (length(args) >= 2L) args[2] else "/tmp/stan_out"
dir.create(cikti_dir, showWarnings = FALSE, recursive = TRUE)

app_dir <- Sys.getenv("AMR_APP_DIR", unset = "/app")
gorev_csv <- file.path(app_dir, "stan_gorev_listesi.csv")
paket_rds <- file.path(app_dir, "benzetim_parametre_paketi.rds")
uret_yol  <- file.path(app_dir, "benzetim_veri_uret.R")
stan_exe  <- file.path(app_dir, "temel_model_e1_egitim")

cmdstan_env <- Sys.getenv("CMDSTAN", unset = "/opt/cmdstan/cmdstan-2.40.0")
if (dir.exists(cmdstan_env)) set_cmdstan_path(cmdstan_env)

source(uret_yol)
gorev <- fread(gorev_csv)
paket <- readRDS(paket_rds)
row <- gorev[stan_id == sid]
if (nrow(row) != 1L) stop("stan_id bulunamadı: ", sid)

mod <- if (file.exists(stan_exe)) {
  cmdstan_model(exe_file = stan_exe)
} else {
  cmdstan_model(file.path(app_dir, "temel_model_e1_egitim.stan"), stanc_options = list("O1"))
}

blob_base <- Sys.getenv("BLOB_BASE_URL", unset = "")
blob_sas  <- Sys.getenv("BLOB_SAS_TOKEN", unset = "")

blob_var_mi <- function(ad) {
  if (!nzchar(blob_base) || !nzchar(blob_sas)) return(FALSE)
  url <- sprintf("%s/%s?%s", sub("/$", "", blob_base), ad, sub("^\\?", "", blob_sas))
  res <- processx::run(
    "curl",
    c("-s", "-o", "/dev/null", "-I", "-w", "%{http_code}", url),
    error_on_status = FALSE
  )
  identical(res$status, 0L) && identical(trimws(res$stdout), "200")
}

blob_yukle <- function(yerel_yol, ad) {
  if (!nzchar(blob_base) || !nzchar(blob_sas)) return(invisible(TRUE))
  url <- sprintf("%s/%s?%s", sub("/$", "", blob_base), ad, sub("^\\?", "", blob_sas))
  son_hata <- ""
  for (den in 1:3) {
    res <- processx::run(
      "curl",
      c("-sS", "-f", "-X", "PUT", "-H", "x-ms-blob-type: BlockBlob",
        "--data-binary", paste0("@", yerel_yol), url),
      error_on_status = FALSE
    )
    if (identical(res$status, 0L)) return(invisible(TRUE))
    son_hata <- sprintf("status=%d stderr=%s", res$status, trimws(res$stderr))
    Sys.sleep(2 * den)
  }
  stop("Blob yükleme hatası (", ad, "): ", son_hata)
}

start_den <- suppressWarnings(as.integer(Sys.getenv("START_DENEME", unset = "1")))
if (is.na(start_den) || start_den < 1L) start_den <- 1L
max_den <- suppressWarnings(as.integer(Sys.getenv("MAX_DENEME", unset = "3")))
if (is.na(max_den) || max_den < start_den) max_den <- max(3L, start_den)

rds_ad  <- sprintf("stan_%03d.rds", sid)
tes_ad  <- if (start_den > 1L) sprintf("stan_%03d_teshis_d%d.csv", sid, start_den) else sprintf("stan_%03d_teshis.csv", sid)
rds_yol <- file.path(cikti_dir, rds_ad)
tes_yol <- file.path(cikti_dir, tes_ad)

if (file.exists(rds_yol) || blob_var_mi(rds_ad)) {
  cat(sprintf("[stan_%03d] Zaten mevcut (checkpoint), atlanıyor.\n", sid))
  quit(save = "no", status = 0L)
}

cat(sprintf("=== Azure Stan İşçisi | stan_%03d (I=%d, %s) | deneme=%d..%d | CmdStan %s | R %s ===\n",
            sid, row$I_ulke, row$asiri_duzey, start_den, max_den, cmdstan_version(), getRversion()))

ust_kayit <- c("m_g", "tau_g", "delta_g", "s_u", "s_v", "sigma_eta", "sigma_eps", "nu")
tes_satirlar <- list()
secilen_fit <- NULL

for (den in seq.int(start_den, max_den)) {
  ad_val <- if (den == 1L) 0.95 else 0.99
  td_val <- if (den == 1L) 10L  else 12L
  t_eg   <- if (den <= 2L) row$tohum_egitim else row$tohum_egitim + (den - 2L) * 100000L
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
      refresh = 500L, show_messages = TRUE,
      output_dir = tmp_csv
    ),
    error = function(e) e
  )
  wall <- as.numeric(difftime(Sys.time(), t0, units = "secs"))

  if (inherits(fit, "error")) {
    tes_satirlar[[length(tes_satirlar) + 1L]] <- data.table(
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

  tes_satirlar[[length(tes_satirlar) + 1L]] <- data.table(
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
      cmdstan_surum = cmdstan_version(),
      r_surum = as.character(getRversion()),
      ortam = Sys.getenv("AMR_ORTAM", unset = "azure_container_apps")
    )
    unlink(tmp_csv, recursive = TRUE)
    break
  }
  unlink(tmp_csv, recursive = TRUE)
}

tes_dt <- rbindlist(tes_satirlar, fill = TRUE)
fwrite(tes_dt, tes_yol)
blob_yukle(tes_yol, tes_ad)

if (!is.null(secilen_fit)) {
  saveRDS(secilen_fit, rds_yol, compress = "xz")
  blob_yukle(rds_yol, rds_ad)
  cat(sprintf("=== TAMAMLANDI: %s yüklendi ===\n", rds_ad))
} else {
  cat(sprintf("=== UYARI: stan_%03d %d..%d denemede yakınsamadı, teşhis yüklendi ===\n", sid, start_den, max_den))
}
