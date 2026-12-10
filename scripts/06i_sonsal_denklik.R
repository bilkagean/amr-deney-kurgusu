# 06i_sonsal_denklik.R
# İki yazılışın (temel_model = ön kaydın dönüşümsüz yazılışı, temel_model_v5h) aynı sonsal dağılımı verdiğinin
# denetimi. Aynı yapay veride (06h_hiz_olcumu.R, aynı tohum, 4 ülke) iki uyumun üst parametre özetleri karşılaştırılır.
# YALNIZ YAPAY VERİ.
#
# Ölçütler:
#   1. Standart fark z = (ort_v5h - ort_v0) / sqrt(MCSE_v5h^2 + MCSE_v0^2), 162 üst parametrede.
#      Aynı dağılımsa z'ler 0 etrafında simetrik ve SS ≈ 1; |z| > 3 şansla ortalama ~0,4 parametrede.
#   2. Sonsal SS oranı SS_v5h / SS_v0 ≈ 1.
#   3. Gerçek değerin geri bulunması: (ort - gerçek) / SS; Acinetobacter grupları hariç
#      (veride serbest üretildi, modelde Gram-negatiflere bağlı).
# Kullanım: Rscript scripts/06i_sonsal_denklik.R <etiket_referans> <etiket_yeni>

set.seed(20261216)
suppressMessages({ library(data.table); library(digest) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cik <- file.path(kok, "output", "06h_hiz_olcumu")
arg <- commandArgs(trailingOnly = TRUE)
ref <- arg[1]; yeni <- arg[2]

u <- fread(file.path(cik, "04_ust_parametre_ozeti.csv"))
a <- u[etiket == ref]; b <- u[etiket == yeni]
stopifnot(nrow(a) > 0, nrow(b) > 0)
k <- merge(a[, .(variable, aile, gercek, bagli_grup, ort_a = mean, sd_a = sd, mcse_a = mcse_mean, rhat_a = rhat)],
           b[, .(variable, ort_b = mean, sd_b = sd, mcse_b = mcse_mean, rhat_b = rhat)], by = "variable")
k[, z := (ort_b - ort_a) / sqrt(mcse_a^2 + mcse_b^2)]
k[, sd_orani := sd_b / sd_a]
k[, sapma_gercek_a := (ort_a - gercek) / sd_a]
k[, sapma_gercek_b := (ort_b - gercek) / sd_b]
fwrite(k, file.path(cik, "05_denklik_tablosu.csv"))

aile_oz <- k[, .(n = .N, z_ort = round(mean(z), 2), z_ss = round(sd(z), 2), z_buyuk3 = sum(abs(z) > 3),
                 sd_orani_medyan = round(median(sd_orani), 3), sd_orani_min = round(min(sd_orani), 3),
                 sd_orani_max = round(max(sd_orani), 3)), by = aile]
gt <- k[!is.na(gercek) & bagli_grup == FALSE]
ozet <- c(
  sprintf("Referans: %s", ref), sprintf("Yeni:     %s", yeni),
  sprintf("Parametre: %d", nrow(k)),
  sprintf("Standart fark z: ortalama %.3f, SS %.3f, |z| > 3 olan %d (şansla beklenen ~%.1f), |z| > 2 olan %d (beklenen ~%.1f)",
          mean(k$z), sd(k$z), sum(abs(k$z) > 3), 2 * pnorm(-3) * nrow(k), sum(abs(k$z) > 2), 2 * pnorm(-2) * nrow(k)),
  sprintf("Shapiro-Wilk (z normal mi): p = %.3f", shapiro.test(k$z)$p.value),
  sprintf("Sonsal SS oranı (yeni / referans): medyan %.3f, çeyrekler %.3f–%.3f, en küçük %.3f, en büyük %.3f",
          median(k$sd_orani), quantile(k$sd_orani, .25), quantile(k$sd_orani, .75), min(k$sd_orani), max(k$sd_orani)),
  sprintf("Gerçek değer ±2 SS içinde (Acinetobacter hariç, %d parametre): referans %.1f%%, yeni %.1f%%",
          nrow(gt), 100 * mean(abs(gt$sapma_gercek_a) < 2), 100 * mean(abs(gt$sapma_gercek_b) < 2)),
  "", "Aile bazında:", capture.output(print(aile_oz)),
  "", "|z| > 3 olanlar:", capture.output(print(k[abs(z) > 3, .(variable, ort_a, ort_b, mcse_a, mcse_b, z)])))
writeLines(ozet, file.path(cik, "05_denklik_ozeti.txt")); cat(ozet, sep = "\n")
