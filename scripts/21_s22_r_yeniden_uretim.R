# 21_s22_r_yeniden_uretim.R
# S-23: S-22'nin (Claude Duet, Python) R'de bağımsız yeniden üretimi. POST HOC, körlük açıldıktan sonra, ön kayıt dışı.
# Hiçbir kararı değiştirmez; Ek-1 K3 "sağlanmadı" olarak kalır.
# Kestiriciler: R/kopru_makale_yontemi.R (14b'deki K3 ile aynı kod).
#   R1 K3 yeniden üretimi (keşif sabitleri -> doğrulama); R2 doğrulama kendi sabitleriyle; R3 keşif kendi sabitleriyle;
#   R4 doğrulama sabitleri -> keşif; R5 200 rastgele 15/15 bölünme (tohum 20261223); R6 H2 MDE.
# Kullanım: KORLUK_ACILIS_ONAY=evet Rscript scripts/21_s22_r_yeniden_uretim.R
#           Rscript scripts/21_s22_r_yeniden_uretim.R <sentetik_hucre.csv> <cikti_klasoru>   (kuru koşu)
set.seed(20261223L)
suppressMessages({ library(data.table); library(digest) })
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
source(file.path(kok, "R", "kopru_makale_yontemi.R"))
arg <- commandArgs(trailingOnly = TRUE); SENTETIK <- length(arg) >= 1L && nzchar(arg[1])
if (SENTETIK) {
  hucre_yol <- arg[1]; cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "21_sentetik")
} else {
  if (!identical(Sys.getenv("KORLUK_ACILIS_ONAY"), "evet")) stop("Gerçek veri için KORLUK_ACILIS_ONAY=evet gerekli.")
  hucre_yol <- file.path(kok, "data", "derived", "atlas_hucre.csv")
  cik <- file.path(kok, "output", "21_s22_r_yeniden_uretim")
}
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
bolme <- fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"))[yari %in% c("kesif", "dogrulama"), .(iso3, yari)]
hc <- fread(hucre_yol, select = c("iso3", "yil", "patojen", "grup", "N", "R"))[iso3 %in% bolme$iso3 & yil %between% c(2005L, 2025L)]
hc <- merge(hc, bolme, by = "iso3")[, seri := paste(iso3, patojen, grup, sep = " | ")]

on <- degisimler(hc, 1:3, 2011L, 2016L)     # sabitler için
sn <- degisimler(hc, 1:6, 2017L, 2025L)     # değerlendirme
on <- merge(on, bolme, by = "iso3"); sn <- merge(sn, bolme, by = "iso3")
# Bir türün moment sabiti N <= 0 çıkarsa (sabit kaynağında Σ(d² − s) <= 0) o tür "kestirilemedi" sayılır ve
# değişimleri iki ölçüden de çıkar; düşen değişim sayısı n_dusen sütununda raporlanır (S-23).
ozet <- function(test, sabit_kaynak) {
  Nt <- N_moment(sabit_kaynak); m <- tek_sabit_z(test, Nt[N > 0])
  o <- tek_sabit_ozet(m)
  data.table(sd_z = o$sd_z, kapsama = o$kapsama, n = o$n, n_dusen = nrow(test) - o$n)
}
sonuc <- rbind(
  cbind(analiz = "R1_K3_yeniden (kesif sabitleri -> dogrulama)", ozet(sn[yari == "dogrulama"], on[yari == "kesif"])),
  cbind(analiz = "R2_dogrulama_kendi_sabitleri", ozet(sn[yari == "dogrulama"], on[yari == "dogrulama"])),
  cbind(analiz = "R3_kesif_kendi_sabitleri", ozet(sn[yari == "kesif"], on[yari == "kesif"])),
  cbind(analiz = "R4_ters (dogrulama sabitleri -> kesif)", ozet(sn[yari == "kesif"], on[yari == "dogrulama"])))
fwrite(sonuc, file.path(cik, "01_sabit_aktarimi.csv"))

# R5: 200 rastgele 15/15 bölünme
ulk <- sort(unique(bolme$iso3)); stopifnot(length(ulk) == 30L)
set.seed(20261223L)
b <- rbindlist(lapply(1:200, function(k) {
  a <- sample(ulk, 15L); t <- setdiff(ulk, a)
  o1 <- ozet(sn[iso3 %in% t], on[iso3 %in% a]); o2 <- ozet(sn[iso3 %in% t], on[iso3 %in% t])
  data.table(bolunme = k, sd_z = o1$sd_z, kapsama = o1$kapsama, n = o1$n, n_dusen = o1$n_dusen, kendi_sd_z = o2$sd_z, kendi_kapsama = o2$kapsama)
}))
fwrite(b, file.path(cik, "02_rastgele_bolunmeler.csv"))
gercek <- sonuc$sd_z[1]
r5 <- data.table(ort_sd_z = mean(b$sd_z), q05 = quantile(b$sd_z, .05), q95 = quantile(b$sd_z, .95),
                 ort_kapsama = mean(b$kapsama), gercek_sd_z = gercek, gercek_yuzdelik = mean(b$sd_z <= gercek),
                 bolunme_dusen_var = sum(b$n_dusen > 0), kendi_ort_sd_z = mean(b$kendi_sd_z), kendi_q05 = quantile(b$kendi_sd_z, .05), kendi_q95 = quantile(b$kendi_sd_z, .95))
fwrite(r5, file.path(cik, "03_bolunme_ozeti.csv"))

# R6: H2 MDE (gerçek koşuda)
if (!SENTETIK) {
  v <- fread(file.path(kok, "output", "13_h2", "01_h2_varyantlar.csv"))[varyant %in% c("birincil", "dengeli_panel", "kompozisyon_kovaryat")]
  mde <- rbindlist(lapply(c(0.05, 0.01), function(a) v[, .(varyant, yanit, alfa_tek = a, df,
    est10 = 10 * est, ga_l10 = 10 * ci95_l, ga_u10 = 10 * ci95_u, mde10 = 10 * (qt(1 - a, df) + qt(0.80, df)) * se)]))
  mde[yanit == "logit", `:=`(est10_OR = exp(est10), ga_l10_OR = exp(ga_l10), ga_u10_OR = exp(ga_u10), mde10_OR = exp(mde10))]
  fwrite(mde, file.path(cik, "04_h2_mde.csv"))
}
cat(capture.output(print(sonuc), print(r5)), sep = "\n", file = file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/21_s22_r_yeniden_uretim.R  Tarih: %s  Veri: %s", format(Sys.time(), "%Y-%m-%d %H:%M"),
                     if (SENTETIK) hucre_yol else "gerçek"), "Tohum: 20261223", capture.output(sessionInfo())),
           file.path(cik, "99_oturum_21.txt"))
d <- setdiff(list.files(cik), "SHA256SUMS_21.txt")
writeLines(sprintf("%s  %s", vapply(d, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), d), file.path(cik, "SHA256SUMS_21.txt"))
print(sonuc); print(r5)
