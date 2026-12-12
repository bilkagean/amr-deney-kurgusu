# scripts/08e_benzetim_raporu.R
# 8. adım (Benzetim) ana çıktılarının (96 hücre x 1.000 tekrar = 96.000 sonuç) ve
# 200 sentetik E1 Stan uyumunun eksiksiz istatistiksel raporu (S-08 + S-09 + U-04).
#
# Ürettikleri (output/08_benzetim/rapor/):
#   01_tip1_hata_ve_icc.csv       : Tüm boş hücrelerde I. tip hata, küme-sağlam MCSE, ICC, R_eff
#   02_guc_tablosu.csv            : Tüm güç hücreleri (alfa=0.05 ve Holm 0.05/5=0.01), MCSE_küme, ICC, R_eff
#   03_twfe_vs_sa_cs.csv          : H1 TWFE vs Sun-Abraham vs Callaway-Sant'Anna yanlılık ve RMSE
#   04_stan_yakinsama_ozeti.csv   : 200 Stan uyumunun yakınsama denetimi (U-04 + S-08 Kural 4)
#   05_benzetim_ozet.md           : 9. adım (doğrulama açılışı) öncesi ikinci göz raporu
#   99_oturum_08e.txt             : Oturum ve tohum/sürüm kaydı

suppressMessages(library(data.table))

set.seed(20261213L)
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

raw_dir  <- file.path(kok, "output", "08_benzetim", "ana_run4_raw")
stan_dir <- file.path(kok, "output", "08_benzetim", "stan_uyumlar")
rap_dir  <- file.path(kok, "output", "08_benzetim", "rapor")
dir.create(rap_dir, showWarnings = FALSE, recursive = TRUE)

# 1. 4.000 dal dosyasını yükle ve tamlık kontrolü yap
dosyalar <- sort(list.files(raw_dir, pattern = "^dal_[0-9]{3}_[0-9]{2}\\.rds$", full.names = TRUE))
if (length(dosyalar) == 0L) stop("Run 4 dal çıktısı bulunamadı: ", raw_dir)
cat(sprintf("Yükleniyor: %d dal dosyası...\n", length(dosyalar)))

yuk <- lapply(dosyalar, function(f) readRDS(f)$ana)
ana <- rbindlist(yuk, fill = TRUE)
cat(sprintf("Toplam satır: %d (beklenen tam set: 96.000) | Benzersiz Stan: %d | Hücre sayısı: %d\n",
            nrow(ana), uniqueN(ana$stan_id),
            uniqueN(ana[, .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)])))

# Karar göstergeleri (tek yönlü alfa = 0.05 ve Holm en katı eşik 0.05 / 5 = 0.01)
ana[, `:=`(
  ret_h1z_05 = as.integer(h1z_p < 0.05),
  ret_h1z_01 = as.integer(h1z_p < 0.01),
  ret_h1l_05 = as.integer(h1l_p < 0.05),
  ret_h1l_01 = as.integer(h1l_p < 0.01),
  ret_h2z_05 = as.integer(h2z_p < 0.05),
  ret_h2z_01 = as.integer(h2z_p < 0.01),
  ret_h2l_05 = as.integer(h2l_p < 0.05),
  ret_h2l_01 = as.integer(h2l_p < 0.01),
  ret_ha_05  = as.integer((pmin(2 * ha19_p, 1) < 0.05 & kaps19 < 0.93) |
                          (pmin(2 * ha20_p, 1) < 0.05 & kaps20 < 0.93))
)]

# Küme-sağlam MCSE, tek yönlü ANOVA ICC ve etkin tekrar sayısı (S-08 Kural 2)
kume_ozet <- function(x, grp) {
  ok <- is.finite(x)
  x <- x[ok]; grp <- factor(grp[ok])
  n <- length(x); M <- nlevels(grp)
  if (M < 2L || n < 4L) {
    return(list(n = n, M = M, ort = NA_real_, mcse_kume = NA_real_,
                mcse_basit = NA_real_, icc = NA_real_, reff = NA_real_))
  }
  ni <- as.numeric(table(grp))
  g_ort <- tapply(x, grp, mean)
  gen_ort <- mean(x)
  MSB <- sum(ni * (g_ort - gen_ort)^2) / (M - 1)
  MSW <- sum((x - g_ort[grp])^2) / (n - M)
  k0  <- (n - sum(ni^2) / n) / (M - 1)
  s2_b <- max((MSB - MSW) / k0, 0)
  s2_w <- max(MSW, 1e-12)
  icc  <- s2_b / (s2_b + s2_w)
  mcse_k <- sd(g_ort) / sqrt(M)
  mcse_b <- sd(x) / sqrt(n)
  reff   <- n / (1 + (mean(ni) - 1) * icc)
  list(n = n, M = M, ort = gen_ort, mcse_kume = mcse_k,
       mcse_basit = mcse_b, icc = icc, reff = reff)
}

hucre_ozetle <- function(dt, test_sutunlar) {
  rbindlist(lapply(test_sutunlar, function(col) {
    dt[, {
      o <- kume_ozet(get(col), stan_id)
      .(test = col, n = o$n, M = o$M,
        oran = round(o$ort, 4),
        mcse_kume = round(o$mcse_kume, 4),
        mcse_basit = round(o$mcse_basit, 4),
        icc = round(o$icc, 4),
        reff = round(o$reff, 1),
        esik_05_ust = round(0.05 + 2 * o$mcse_kume, 4),
        esik_gecti = (o$ort <= 0.05 + 2 * o$mcse_kume))
    }, by = .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)]
  }))
}

# 2. I. Tip Hata Tablosu (boş hücreler: H1 için standart="yok", H2 için covid="yok", H_A için standart=covid="yok")
t1_h1 <- hucre_ozetle(ana[standart == "yok"], c("ret_h1z_05", "ret_h1l_05"))
t1_h2 <- hucre_ozetle(ana[covid == "yok"],    c("ret_h2z_05", "ret_h2l_05"))
t1_ha <- hucre_ozetle(ana[standart == "yok" & covid == "yok"], c("ret_ha_05"))
tip1_dt <- rbindlist(list(t1_h1, t1_h2, t1_ha), use.names = TRUE)
fwrite(tip1_dt, file.path(rap_dir, "01_tip1_hata_ve_icc.csv"))

# 3. Güç Tablosu (etkili hücreler: alfa = 0.05 ve Holm 0.05/5 = 0.01)
guc_h1 <- hucre_ozetle(ana[standart != "yok"], c("ret_h1z_05", "ret_h1z_01", "ret_h1l_05", "ret_h1l_01"))
guc_h2 <- hucre_ozetle(ana[covid == "var"],    c("ret_h2z_05", "ret_h2z_01", "ret_h2l_05", "ret_h2l_01"))
guc_dt <- rbindlist(list(guc_h1, guc_h2), use.names = TRUE)
guc_dt[, c("esik_05_ust", "esik_gecti") := NULL]
fwrite(guc_dt, file.path(rap_dir, "02_guc_tablosu.csv"))

# 4. TWFE vs Sun-Abraham vs Callaway-Sant'Anna karşılaştırması (H1)
twfe_dt <- ana[, .(
  n = .N,
  sa_z2_ort   = round(mean(h1z_est,  na.rm = TRUE), 4),
  twfe_z2_ort = round(mean(h1z_twfe, na.rm = TRUE), 4),
  cs_z2_ort   = round(mean(h1z_cs,   na.rm = TRUE), 4),
  fark_twfe_sa_z2 = round(mean(h1z_twfe - h1z_est, na.rm = TRUE), 4),
  sa_l_ort    = round(mean(h1l_est,  na.rm = TRUE), 4),
  twfe_l_ort  = round(mean(h1l_twfe, na.rm = TRUE), 4),
  cs_l_ort    = round(mean(h1l_cs,   na.rm = TRUE), 4),
  fark_twfe_sa_l  = round(mean(h1l_twfe - h1l_est, na.rm = TRUE), 4),
  na_sa_z2    = sum(!is.finite(h1z_est)),
  na_cs_z2    = sum(!is.finite(h1z_cs))
), by = .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)]
fwrite(twfe_dt, file.path(rap_dir, "03_twfe_vs_sa_cs.csv"))

# 5. 200 Stan uyumunun yakınsama denetimi (U-04 + S-08 Kural 4)
tes_dosyalar <- sort(list.files(stan_dir, pattern = "^stan_[0-9]{3}_teshis\\.csv$", full.names = TRUE))
stan_ozet_txt <- "Stan teşhis dosyaları stan_uyumlar/ altında bulunamadı."
if (length(tes_dosyalar) > 0L) {
  tes_all <- rbindlist(lapply(tes_dosyalar, fread), fill = TRUE)
  # Her stan_id için son deneme
  setorder(tes_all, stan_id, deneme)
  tes_son <- tes_all[, .SD[.N], by = stan_id]
  fwrite(tes_all, file.path(rap_dir, "04_stan_yakinsama_ozeti.csv"))

  n_stan <- nrow(tes_son)
  n_gecti <- sum(tes_son$gecti, na.rm = TRUE)
  n_d1 <- sum(tes_son$deneme == 1L & tes_son$gecti, na.rm = TRUE)
  n_d2 <- sum(tes_son$deneme == 2L & tes_son$gecti, na.rm = TRUE)
  n_d3 <- sum(tes_son$deneme >= 3L & tes_son$gecti, na.rm = TRUE)
  n_kaldi <- sum(!tes_son$gecti, na.rm = TRUE)
  yeni_tohum_oran <- 100 * (n_d3 + n_kaldi) / n_stan
  stan_ozet_txt <- sprintf(
    "Toplam Stan: %d | Geçen: %d | d=1 (ad=0.95): %d | d=2 (aynı veri ad=0.99): %d | d=3 (yeni tohum): %d | Başarısız: %d | Yeni tohum/başarısız oranı: %.2f%% (S-08 Kural 4 eşiği: <= 5%%)",
    n_stan, n_gecti, n_d1, n_d2, n_d3, n_kaldi, yeni_tohum_oran
  )
}

# 6. Kısa Markdown özet (05_benzetim_ozet.md)
t1_kritik <- tip1_dt[esik_gecti == FALSE]
md <- c(
  "# 8. Adım (Benzetim) Özet Raporu",
  "",
  sprintf("- **Üretim tarihi:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("- **Kaynak betik:** `scripts/08e_benzetim_raporu.R` (tohum `20261213`)"),
  sprintf("- **Veri kapsamı:** `%d` dal / `%d` hücre-tekrar (`%d` Stan kalıbı; tam tasarım: `96.000`)",
          length(dosyalar), nrow(ana), uniqueN(ana$stan_id)),
  sprintf("- **Stan yakınsama (U-04 / S-08 Kural 4):** %s", stan_ozet_txt),
  "",
  "## 1. I. Tip Hata Denetimi (`oran <= 0,05 + 2·MCSE_küme`)",
  sprintf("- Toplam boş hücre-test satırı: `%d` | Eşiği aşan satır sayısı: **`%d`**",
          nrow(tip1_dt), nrow(t1_kritik)),
  sprintf("- Boş hücrelerde en büyük I. tip hata: **`%.4f`** | En büyük `ICC`: **`%.4f`** | En küçük `R_eff`: **`%.1f`**",
          max(tip1_dt$oran, na.rm = TRUE), max(tip1_dt$icc, na.rm = TRUE), min(tip1_dt$reff, na.rm = TRUE)),
  "",
  "## 2. Güç Özeti (Holm en katı eşiği `alfa = 0,05 / 5 = 0,01`)",
  sprintf("- `H1-z²` (Standart = küçük): min `%.3f`, medyan `%.3f`, maks `%.3f`",
          min(guc_dt[test == "ret_h1z_01" & standart == "kucuk", oran], na.rm = TRUE),
          median(guc_dt[test == "ret_h1z_01" & standart == "kucuk", oran], na.rm = TRUE),
          max(guc_dt[test == "ret_h1z_01" & standart == "kucuk", oran], na.rm = TRUE)),
  sprintf("- `H1-z²` (Standart = orta):  min `%.3f`, medyan `%.3f`, maks `%.3f`",
          min(guc_dt[test == "ret_h1z_01" & standart == "orta", oran], na.rm = TRUE),
          median(guc_dt[test == "ret_h1z_01" & standart == "orta", oran], na.rm = TRUE),
          max(guc_dt[test == "ret_h1z_01" & standart == "orta", oran], na.rm = TRUE)),
  sprintf("- `H2-z²` (COVID = var):      min `%.3f`, medyan `%.3f`, maks `%.3f`",
          min(guc_dt[test == "ret_h2z_01", oran], na.rm = TRUE),
          median(guc_dt[test == "ret_h2z_01", oran], na.rm = TRUE),
          max(guc_dt[test == "ret_h2z_01", oran], na.rm = TRUE)),
  "",
  "## 3. Çıktı Dosyaları",
  "- `output/08_benzetim/rapor/01_tip1_hata_ve_icc.csv`",
  "- `output/08_benzetim/rapor/02_guc_tablosu.csv`",
  "- `output/08_benzetim/rapor/03_twfe_vs_sa_cs.csv`",
  "- `output/08_benzetim/rapor/04_stan_yakinsama_ozeti.csv`",
  "",
  "> **K1 Körlük Notu:** Bu raporun tamamı sentetik verilerle üretilmiştir; doğrulama grubu (15 ülke) ve 2017–2025 verisi hâlâ kapalıdır. 9. adım öncesi ikinci göz onayı beklenir."
)
writeLines(md, file.path(rap_dir, "05_benzetim_ozet.md"))

sink(file.path(rap_dir, "99_oturum_08e.txt"))
cat("Tohum: 20261213\n")
cat(stan_ozet_txt, "\n\n")
print(sessionInfo())
sink()

cat("\n=== 8. ADIM RAPORU TAMAMLANDI ===\n")
cat(paste(md, collapse = "\n"), "\n")
