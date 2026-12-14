# scripts/08c_pilot_ozet.R
# Run 2 (Modal Pilot) çıktılarını okur ve S-08 Kural 2, 3, 5 gereği:
#   1) Her 24 hücrede Stan uyumlarına (m = 1..10) göre kümelenmiş MCSE, tek yönlü ANOVA
#      sınıf içi korelasyon (ICC) ve M = 50 (K = 20) için öngörülen etkin tekrar (R_eff) hesaplar.
#   2) 2 kritik boş hücrede 200 eşleştirilmiş dalda D = 50 vs D = 200 test istatistiklerini
#      (t, kestirim, p, E[z^2], %95 kapsama ve ret uyuşmazlığı) yan yana raporlar.

suppressMessages(library(data.table))
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

raw_dir <- file.path(kok, "output", "08_benzetim", "pilot_run2_v2_raw")
cik     <- file.path(kok, "output", "08_benzetim", "pilot_ozet_v2")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)

dosyalar <- sort(list.files(raw_dir, pattern = "^dal_.*\\.rds$", full.names = TRUE))
if (length(dosyalar) == 0L) stop("Pilot dal dosyası bulunamadı: ", raw_dir)

yuk <- lapply(dosyalar, readRDS)
ana  <- rbindlist(lapply(yuk, `[[`, "ana"), fill = TRUE)
kars <- rbindlist(lapply(yuk, `[[`, "kars_50_200"), fill = TRUE)
cat(sprintf("Yüklendi: %d dal | %d hücre-tekrar satırı | %d adet 50/200 çifti\n",
            length(dosyalar), nrow(ana), nrow(kars)))

# Tek yönlü ANOVA ICC ve küme-sağlam MCSE yardımcısı (x: 0/1 ret göstergesi veya sürekli istatistik)
icc_hesapla <- function(x, grp) {
  ok <- is.finite(x)
  x <- x[ok]; grp <- factor(grp[ok])
  M <- nlevels(grp)
  if (M < 2L) return(list(ort = mean(x), mcse_kume = NA_real_, icc = NA_real_, reff_M50 = NA_real_))
  ni <- as.numeric(table(grp))
  k_bar <- mean(ni)
  g_ort <- tapply(x, grp, mean)
  gen_ort <- mean(x)
  MSB <- sum(ni * (g_ort - gen_ort)^2) / (M - 1)
  MSW <- sum((x - g_ort[grp])^2) / (length(x) - M)
  k0 <- (sum(ni) - sum(ni^2) / sum(ni)) / (M - 1)
  s2_b <- max((MSB - MSW) / k0, 0)
  s2_w <- max(MSW, 1e-12)
  icc  <- s2_b / (s2_b + s2_w)
  mcse_k <- sd(g_ort) / sqrt(M)
  reff_50 <- 1000 / (1 + (20 - 1) * icc)
  list(ort = gen_ort, mcse_kume = mcse_k, icc = icc, reff_M50 = reff_50)
}

# Kritik boş hücreler + genel özet (tek yönlü alfa = 0.05 ve Holm en katı 0.05/5 = 0.01)
ana[, ret_h1z_05 := as.integer(h1z_p < 0.05)]
ana[, ret_h1z_01 := as.integer(h1z_p < 0.01)]
ana[, ret_h1l_05 := as.integer(h1l_p < 0.05)]
ana[, ret_h2z_05 := as.integer(h2z_p < 0.05)]
ana[, ret_h2l_05 := as.integer(h2l_p < 0.05)]
ana[, ret_ha_05  := as.integer((pmin(2 * ha19_p, 1) < 0.05 & kaps19 < 0.93) |
                               (pmin(2 * ha20_p, 1) < 0.05 & kaps20 < 0.93))]

icc_ozet <- ana[standart == "yok" & covid == "yok" & zamanlama == "ortak", {
  met <- list(
    H1_z2_ret05  = icc_hesapla(ret_h1z_05, stan_id),
    H1_z2_t      = icc_hesapla(h1z_t, stan_id),
    H2_z2_ret05  = icc_hesapla(ret_h2z_05, stan_id),
    H2_z2_t      = icc_hesapla(h2z_t, stan_id),
    HA_ret05     = icc_hesapla(ret_ha_05, stan_id),
    ort_z2       = icc_hesapla(ort_z2, stan_id)
  )
  rbindlist(lapply(names(met), function(nm) {
    m <- met[[nm]]
    data.table(metrik = nm, ort = round(m$ort, 4), mcse_kume = round(m$mcse_kume, 4),
               icc = round(m$icc, 4), reff_M50 = round(m$reff_M50, 1))
  }))
}, by = .(kompozisyon)]

cat("\n=== KRİTİK BOŞ HÜCRELERDE ICC VE ETKİN TEKRAR (M = 50) ===\n")
print(icc_ozet)
fwrite(icc_ozet, file.path(cik, "01_pilot_icc_ve_reff.csv"))

max_icc_ret <- max(icc_ozet[grepl("ret05", metrik), icc], na.rm = TRUE)
cat(sprintf("\nKritik boş hücrelerde en büyük ret-oranı ICC: %.4f -> Karar kuralı (<= 0.05): %s\n",
            max_icc_ret, if (max_icc_ret <= 0.05) "M = 50 UYGUN ✓" else "ICC > 0.05 -> DUR VE KULLANICIYA SOR!"))

# 50 vs 200 çekiliş eşleştirilmiş karşılaştırma (S-08 Kural 5)
kars_ozet <- kars[, .(
  n_cift = .N,
  h1z_fark_est_ort  = round(mean(h1z_est_50 - h1z_est_200, na.rm = TRUE), 5),
  h1z_fark_t_ort    = round(mean(h1z_t_50 - h1z_t_200, na.rm = TRUE), 4),
  h1z_fark_t_ss     = round(sd(h1z_t_50 - h1z_t_200, na.rm = TRUE), 4),
  h1z_kor_t         = round(cor(h1z_t_50, h1z_t_200, use = "complete.obs"), 5),
  h1z_ret05_uyusmaz_pct = round(100 * mean((h1z_p_50 < 0.05) != (h1z_p_200 < 0.05), na.rm = TRUE), 2),
  h2z_fark_t_ort    = round(mean(h2z_t_50 - h2z_t_200, na.rm = TRUE), 4),
  h2z_kor_t         = round(cor(h2z_t_50, h2z_t_200, use = "complete.obs"), 5),
  h2z_ret05_uyusmaz_pct = round(100 * mean((h2z_p_50 < 0.05) != (h2z_p_200 < 0.05), na.rm = TRUE), 2),
  ha19_kor_t        = round(cor(ha19_t_50, ha19_t_200, use = "complete.obs"), 5),
  ort_z2_fark       = round(mean(ort_z2_50 - ort_z2_200, na.rm = TRUE), 5),
  kaps19_fark_puan  = round(100 * mean(kaps19_50 - kaps19_200, na.rm = TRUE), 3)
), by = .(kompozisyon)]

cat(sprintf("\n=== D = 50 vs D = 200 EŞLEŞTİRİLMİŞ KARŞILAŞTIRMA (%d DAL) ===\n", length(dosyalar)))
print(kars_ozet)
fwrite(kars_ozet, file.path(cik, "02_pilot_50_vs_200_karsilastirma.csv"))
fwrite(ana, file.path(cik, "03_pilot_tum_dallar.csv"))
