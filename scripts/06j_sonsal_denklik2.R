# 06j_sonsal_denklik2.R
# Denklik kontrolü 2 (notlar/32 Bölüm 8; Gemini'nin hakem notu, kullanıcının onayı "Evet, önce kontrol").
# 06i'ye göre üç ek:
#   1. v_raw (serilere özgü eğilim sapması / s_v) karşılaştırılır. v5h'de generated quantities'te Kalman'ın ikinci
#      geçişiyle üretilir ve parçacık süzgecine gider; 06i'de denetlenmemişti.
#   2. Ortalamanın yanında %5 ve %95 nicelikleri de karşılaştırılır (MCSE'leriyle).
#   3. Acinetobacter'in modelde Gram-negatiflere bağlı 9 parametresi (σ_η, σ_ε, ν × 3 grup) çift sayılmasın diye
#      üst parametre istatistiklerinden çıkarılır.
# Referans: ön kaydın dönüşümsüz yazılışı (temel_model.stan), adapt_delta 0,99 ile (06i'deki referans yakınsamamıştı).
# YALNIZ YAPAY VERİ (06h, 4 ülke, aynı tohum).
# Kullanım: Rscript scripts/06j_sonsal_denklik2.R <etiket_referans> <etiket_yeni>

set.seed(20261219)
suppressMessages({ library(data.table); library(digest) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cik <- file.path(kok, "output", "06h_hiz_olcumu")
arg <- commandArgs(trailingOnly = TRUE); ref <- arg[1]; yeni <- arg[2]

karsilastir <- function(tab, ad) {
  a <- tab[etiket == ref]; b <- tab[etiket == yeni]
  stopifnot(nrow(a) > 0, nrow(a) == nrow(b))
  k <- merge(a, b, by = "variable", suffixes = c("_a", "_b"))
  k[, z_ort := (mean_b - mean_a) / sqrt(mcse_mean_a^2 + mcse_mean_b^2)]
  k[, z_q05 := (q05_b - q05_a) / sqrt(mcse_q05_a^2 + mcse_q05_b^2)]
  k[, z_q95 := (q95_b - q95_a) / sqrt(mcse_q95_a^2 + mcse_q95_b^2)]
  k[, sd_orani := sd_b / sd_a]
  oz <- function(z) sprintf("ortalama %.3f, SS %.3f, |z|>2: %d (beklenen ~%.1f), |z|>3: %d (beklenen ~%.1f)",
                            mean(z), sd(z), sum(abs(z) > 2), 2 * pnorm(-2) * length(z), sum(abs(z) > 3), 2 * pnorm(-3) * length(z))
  satir <- c(sprintf("== %s (%d değişken)", ad, nrow(k)),
             paste("  Ortalama farkı z:", oz(k$z_ort)),
             paste("  %5 niceliği farkı z:", oz(k$z_q05)),
             paste("  %95 niceliği farkı z:", oz(k$z_q95)),
             sprintf("  Sonsal SS oranı (yeni / referans): medyan %.3f, çeyrekler %.3f–%.3f, aralık %.3f–%.3f",
                     median(k$sd_orani), quantile(k$sd_orani, .25), quantile(k$sd_orani, .75), min(k$sd_orani), max(k$sd_orani)),
             sprintf("  Referansın yakınsaması: en büyük R̂ %.4f, en küçük bulk-ESS %.0f; yeninin: %.4f, %.0f",
                     max(k$rhat_a), min(k$ess_bulk_a), max(k$rhat_b), min(k$ess_bulk_b)))
  buyuk <- k[abs(z_ort) > 3 | abs(z_q05) > 3 | abs(z_q95) > 3, .(variable, mean_a, mean_b, z_ort, z_q05, z_q95)]
  if (nrow(buyuk)) satir <- c(satir, "  |z| > 3 olanlar:", paste("   ", capture.output(print(buyuk))))
  list(k = k, satir = satir)
}

norm_col <- function(dt) {
  if ("5%" %in% names(dt)) setnames(dt, "5%", "q05")
  if ("95%" %in% names(dt)) setnames(dt, "95%", "q95")
  if ("mcse_q5" %in% names(dt)) setnames(dt, "mcse_q5", "mcse_q05")
  dt
}

ust <- norm_col(fread(file.path(cik, "04b_ust_parametre_ozeti.csv")))
ust <- ust[!(bagli_grup == TRUE & aile %in% c("sigma_eta", "sigma_eps", "nu"))]   # bağlı 9 parametre çift sayılmasın
vr <- norm_col(fread(file.path(cik, "06_vraw_ozeti.csv")))
u <- karsilastir(ust, "Üst parametreler (Acinetobacter'in bağlı 9 parametresi hariç)")
w <- karsilastir(vr, "v_raw (serilere özgü eğilim sapması / s_v)")
aile <- u$k[, .(n = .N, z_ort = round(mean(z_ort), 2), z_q05 = round(mean(z_q05), 2), z_q95 = round(mean(z_q95), 2),
                sd_orani = round(median(sd_orani), 3)), by = .(aile = aile_a)]
ozet <- c(sprintf("Referans: %s", ref), sprintf("Yeni:     %s", yeni), "", u$satir, "", w$satir, "",
          "Üst parametre aileleri (ortalama z'ler; aile içi değerler ortak üst parametre yüzünden bağımlıdır):",
          capture.output(print(aile)))
writeLines(ozet, file.path(cik, "07_denklik2_ozeti.txt")); cat(ozet, sep = "\n")
fwrite(rbind(u$k[, tur := "ust"], w$k[, tur := "v_raw"], fill = TRUE), file.path(cik, "07_denklik2_tablosu.csv"))
