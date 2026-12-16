# scripts/08d_run4_pilot_kapisi.R
# N-02 A: Run 4a+4b öncesi 7 koşullu pilot kapısı denetleyicisi.
# Yedi koşulun TAMAMI geçerse çıkış kodu 0 döner (Run 4 bu onayla başlar);
# biri bile geçmezse çıkış kodu 1 döner, durulur ve kullanıcıya sorulur.
#
# Kullanım:
#   Rscript scripts/08d_run4_pilot_kapisi.R <pilot_wb_dir> <pilot_cs_dir> <rap_dir> [ucretsiz_kredi_usd] [tavan_usd]

Sys.setenv(PKG_CXXFLAGS = "-O3 -ffp-contract=off")

suppressMessages({
  library(data.table)
  library(Rcpp)
})

set.seed(20261216L)
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

args <- commandArgs(trailingOnly = TRUE)
wb_dir   <- if (length(args) >= 1L) args[1] else file.path(kok, "output", "08_benzetim", "pilot_run4_wb")
cs_dir   <- if (length(args) >= 2L) args[2] else file.path(kok, "output", "08_benzetim", "pilot_run4_cs")
rap_dir  <- if (length(args) >= 3L) args[3] else file.path(kok, "output", "08_benzetim", "pilot_run4_rapor")
kredi    <- if (length(args) >= 4L) as.numeric(args[4]) else 490.0 # Vultr 300 + Linode 95 + AWS 95
tavan    <- if (length(args) >= 5L) as.numeric(args[5]) else 60.0  # N-04 C

dir.create(rap_dir, showWarnings = FALSE, recursive = TRUE)

sourceCpp(file.path(kok, "R", "suzgec_yola.cpp"))
source(file.path(kok, "R", "benzetim_veri_uret.R"))
source(file.path(kok, "R", "cr2_yardimci.R"))

wb_files <- sort(list.files(wb_dir, pattern = "^dal_[0-9]{3}_[0-9]{2}\\.rds$", full.names = TRUE))
cs_files <- sort(list.files(cs_dir, pattern = "^dal_[0-9]{3}_[0-9]{2}\\.rds$", full.names = TRUE))
stopifnot(length(wb_files) > 0L, length(wb_files) == length(cs_files))

wb_objs <- lapply(wb_files, readRDS)
cs_objs <- lapply(cs_files, readRDS)
wb_ana  <- rbindlist(lapply(wb_objs, `[[`, "ana"), fill = TRUE)
cs_ana  <- rbindlist(lapply(cs_objs, `[[`, "ana"), fill = TRUE)

key_cols <- c("stan_id", "dal_idx", "standart", "covid", "kompozisyon", "zamanlama")
setorderv(wb_ana, key_cols)
setorderv(cs_ana, key_cols)
stopifnot(nrow(wb_ana) == nrow(cs_ana))

# 08e raporunu pilot klasörüne çalıştır (Koşul 3 ve Koşul 4 için)
rc_08e <- system2("Rscript", shQuote(c(file.path(kok, "scripts", "08e_benzetim_raporu.R"), wb_dir, rap_dir)))
stopifnot(rc_08e == 0L)

# --- KOŞUL 1: Boş/NA birincil sonuç = 0 ---
pcols <- c("h1z_p", "h1l_p", "h2z_p", "h2l_p", "ha19_p", "ha20_p")
n_na_birincil <- sum(vapply(pcols, function(c) sum(!is.finite(wb_ana[[c]])), integer(1)))
k1_ok <- (n_na_birincil == 0L)

# --- KOŞUL 2: A3 ve B4 bit eşitliği (aynı derleme, aynı makine) ---
paket <- readRDS(file.path(kok, "output", "08_benzetim", "hazirlik", "benzetim_parametre_paketi.rds"))
s1    <- readRDS(file.path(kok, "output", "08_benzetim", "stan_uyumlar", "stan_001.rds"))
w_t   <- uret_dogrulama_dunyasi(paket, 15L, "yuksek", 50001001L)
s00 <- w_t$kur_senaryo("yok", "yok", "yok", "ortak")
s10 <- w_t$kur_senaryo("orta", "yok", "yok", "ortak")
s01 <- w_t$kur_senaryo("yok", "var", "yok", "ortak")
s11 <- w_t$kur_senaryo("orta", "var", "yok", "ortak")
h1_r <- w_t$h1_s0 + 1L
add_err <- max(abs((s11$th[h1_r, 16:17] - s00$th[h1_r, 16:17]) -
                   ((s10$th[h1_r, 16:17] - s00$th[h1_r, 16:17]) + (s01$th[h1_r, 16:17] - s00$th[h1_r, 16:17]))),
               na.rm = TRUE)
S <- nrow(w_t$seri); gs <- w_t$seri$g; is_ <- w_t$seri$i
all_s0 <- 0:(S - 1L); empty_mu <- matrix(0, S, 1000L)
d_row <- s1$cek200[1, ]
cl_cek <- function(dr, nm, idx) unname(dr[paste0(nm, "[", idx, "]")])
set.seed(100101001L); u_y <- rnorm(15L); v_y <- rnorm(S)
m_v <- cl_cek(d_row, "m_g", gs); tau_v <- cl_cek(d_row, "tau_g", gs)
ds_v <- cl_cek(d_row, "delta_g", gs) + unname(d_row["s_u"]) * u_y[is_] + unname(d_row["s_v"]) * v_y
se_v <- cl_cek(d_row, "sigma_eta", gs); sp_v <- cl_cek(d_row, "sigma_eps", gs); nu_v <- cl_cek(d_row, "nu", gs)
tek <- suzgec_yola_dilim(all_s0, w_t$ilk0, 0L, 20L, 10L, s11$Nm, s11$Rm, w_t$Om,
                         m_v, tau_v, ds_v, se_v, sp_v, nu_v, empty_mu, 1000L, 1L, 1L, 1L)
d1 <- suzgec_yola_dilim(all_s0, w_t$ilk0, 0L, 9L, 10L, s11$Nm, s11$Rm, w_t$Om,
                        m_v, tau_v, ds_v, se_v, sp_v, nu_v, empty_mu, 1000L, 1L, 1L, 1L)
d2 <- suzgec_yola_dilim(all_s0, w_t$ilk0, 10L, 13L, 10L, s11$Nm, s11$Rm, w_t$Om,
                        m_v, tau_v, ds_v, se_v, sp_v, nu_v, d1$mu, 1000L, 1L, 1L, 1L)
d3 <- suzgec_yola_dilim(all_s0, w_t$ilk0, 14L, 20L, 10L, s11$Nm, s11$Rm, w_t$Om,
                        m_v, tau_v, ds_v, se_v, sp_v, nu_v, d2$mu, 1000L, 1L, 1L, 1L)
bit_fark <- max(
  abs(tek$top[, 11:21]  - cbind(d2$top,  d3$top)),
  abs(tek$top2[, 11:21] - cbind(d2$top2, d3$top2)),
  abs(tek$le[, 11:21]   - cbind(d2$le,   d3$le)),
  abs(tek$lt[, 11:21]   - cbind(d2$lt,   d3$lt))
)
k2_ok <- (add_err < 1e-13 && bit_fark == 0)

# --- KOŞUL 3: Temiz boş hücrede I. tip hata iki yönlü N-20 A bandında ---
tip1 <- fread(file.path(rap_dir, "01_tip1_hata_ve_icc.csv"))
temiz_bos <- tip1[standart == "yok" & covid == "yok" & kompozisyon == "yok" & zamanlama == "ortak" &
                  test %in% c("ret_h1z_05", "ret_h1l_05", "ret_h2z_05", "ret_h2l_05")]
k3_ok <- (nrow(temiz_bos) > 0L && all(temiz_bos$bant_icinde == TRUE))

# --- KOŞUL 4: Gerçekleşen Δz² ve Δlogit tablosu üretildi ---
ge_yol <- file.path(rap_dir, "06_gerceklesen_etki_tablosu.csv")
ge <- if (file.exists(ge_yol)) fread(ge_yol) else data.table()
k4_ok <- (nrow(ge) > 0L && all(is.finite(ge$gercek_dz2_mud)) && all(is.finite(ge$gercek_dlogit_mud)))

# --- KOŞUL 5: Bulutta ölçülen süre ve maliyetle tam Run 4 tahmini N-04 tavanının altında ---
sure_dt <- data.table(
  I_ulke = vapply(wb_objs, function(x) as.integer(x$ana$I_ulke[1]), integer(1)),
  sure_sn = vapply(wb_objs, function(x) as.numeric(x$sure_sn), numeric(1))
)
ort15 <- mean(sure_dt[I_ulke == 15L, sure_sn])
ort30 <- mean(sure_dt[I_ulke == 30L, sure_sn])
# 2.000 x 15-ülke + 2.000 x 30-ülke çekirdek-saat tahmini
tah_cek_saat <- (2000 * ort15 + 2000 * ort30) / 3600.0
# En yüksek birim bulut fiyatı (Linode $0.027/vCPU-saat; Vultr $0.0164/vCPU-saat) ile muhafazakâr maliyet
tah_brut_usd <- tah_cek_saat * 0.027
tah_cepten_usd <- max(0.0, tah_brut_usd - kredi)
k5_ok <- (is.finite(tah_cek_saat) && tah_cepten_usd <= tavan)

# --- KOŞUL 6: Woodbury vs clubSandwich (göreli <= 1e-9 + %100 aynı ret kararları + genelleştirilmiş ters) ---
met_cols <- c("h1z_est", "h1z_se", "h1z_df", "h1z_p", "h1z_pre_ci90",
              "h1l_est", "h1l_se", "h1l_df", "h1l_p", "h1l_pre_ci90",
              "h2z_est", "h2z_se", "h2z_df", "h2z_p",
              "h2l_est", "h2l_se", "h2l_df", "h2l_p",
              "ha19_est", "ha19_p", "ha20_est", "ha20_p")
max_rel_wb <- max(vapply(met_cols, function(col) {
  x <- wb_ana[[col]]; y <- cs_ana[[col]]
  ok <- is.finite(x) & is.finite(y)
  if (!any(ok)) return(0)
  max(abs(x[ok] - y[ok]) / pmax(abs(y[ok]), 1e-12))
}, numeric(1)))
ret_ayni_05 <- all(vapply(pcols, function(col) identical(wb_ana[[col]] < 0.05, cs_ana[[col]] < 0.05), logical(1)))
ret_ayni_01 <- all(vapply(pcols, function(col) identical(wb_ana[[col]] < 0.01, cs_ana[[col]] < 0.01), logical(1)))
# Genelleştirilmiş ters uç durum testi (1 - lambda = 0)
set.seed(123L)
cl_e <- rep(sprintf("C%02d", 1:15), each = 20L)
X_e <- cbind(int = 1, x1 = rnorm(300L), x_c1 = as.numeric(cl_e == "C01"))
y_e <- 0.5 + 1.2 * X_e[, "x1"] + 0.8 * X_e[, "x_c1"] + rnorm(300L)
wb_e <- woodbury_cr2_hesapla(X_e, y_e, cl_e)
fit_e <- lm(y_e ~ X_e - 1)
Vcs_e <- clubSandwich::vcovCR(fit_e, cluster = cl_e, type = "CR2", inverse_var = TRUE)
ginv_fark <- max(abs(wb_e$vcov - as.matrix(Vcs_e)))
k6_ok <- (max_rel_wb <= 1e-9 && ret_ayni_05 && ret_ayni_01 && ginv_fark <= 1e-12)

# --- KOŞUL 7: Katman başına tam 1.000 dal (4.000 toplam) + K <= 48 x 200 Stan sıfır çakışma ---
man <- fread(file.path(kok, "output", "08_benzetim", "hazirlik", "stan_140_dondurulmus_liste.csv"))
kat_sum <- man[, .(top_dal = sum(n_dal), maks_dal = max(n_dal)), by = kosul_ad]
cak <- tohum_cakisma_testi(200L, 48L, 1L, 10L, 21L)
k7_ok <- (nrow(man) == 140L && all(kat_sum$top_dal == 1000L) && sum(man$n_dal) == 4000L &&
          max(kat_sum$maks_dal) <= 48L && cak$cakisma == 0)

kapilar <- data.table(
  kosul = 1:7,
  ad = c(
    "Bos/NA birincil sonuc = 0",
    "A3 toplamsallik & B4 Yol A bit esitligi = 0",
    "Temiz bos hucre I. tip hata iki yonlu N-20 A bandinda",
    "Gerceklesen Delta_z2 ve Delta_logit tablosu uretildi",
    "Bulutta olculen sure/maliyetle tam Run 4 <= N-04 tavan",
    "Woodbury vs clubSandwich <= 1e-9, %100 ret uyumu, ginv",
    "Katman basina tam 1000 dal (4000) & 0 tohum cakismasi"
  ),
  gecti = c(k1_ok, k2_ok, k3_ok, k4_ok, k5_ok, k6_ok, k7_ok),
  detay = c(
    sprintf("NA=%d", n_na_birincil),
    sprintf("add_err=%.2e, bit_fark=%.1e", add_err, bit_fark),
    sprintf("%d/%d hucre bantta", sum(temiz_bos$bant_icinde), nrow(temiz_bos)),
    sprintf("%d satir uretildi", nrow(ge)),
    sprintf("15u=%.1fs 30u=%.1fs | %.1f cek-sa | brut=$%.2f | cepten=$%.2f (tavan=$%.0f)",
            ort15, ort30, tah_cek_saat, tah_brut_usd, tah_cepten_usd, tavan),
    sprintf("maks_rel=%.2e | ret05=%s ret01=%s | ginv=%.2e", max_rel_wb, ret_ayni_05, ret_ayni_01, ginv_fark),
    sprintf("140 Stan, %d dal, maks_K=%d, cakisma=%.0f", sum(man$n_dal), max(kat_sum$maks_dal), cak$cakisma)
  )
)

fwrite(kapilar, file.path(rap_dir, "00_n02_7_kosul_kapisi.csv"))
cat("\n=== N-02 A: 7 KOSULLU PILOT KAPISI OZETI ===\n")
print(kapilar)
hepsi_ok <- all(kapilar$gecti)
cat(sprintf("\nGENEL SONUC: %s (%d / 7)\n", ifelse(hepsi_ok, "GECTI -> RUN 4 BASLAYABILIR", "KALDI -> DUR VE SOR"), sum(kapilar$gecti)))
if (!hepsi_ok) quit(save = "no", status = 1L)
