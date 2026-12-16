# 15_kompozisyon.R
# H_D · Kompozisyon (ön kayıt Bölüm 10). Girdi: 09 z dosyası, 12_h1 ve 13_h2 çıktıları. Çıktı: output/15_kompozisyon/.
#
# 1. ATLAS N kuralı (Bölüm 10, olay listesi madde 5; kilitten sonra aynı kuralla): ülke × patojen toplam N'i önceki
#    yıla göre ≥ 2 ya da ≤ 1/2 -> N sıçraması olayı. 2005–2014 ve metaverisi bilinmeyen hücreler için olay listesini
#    tamamlar; ayrı dosyaya yazılır (Ek C dosyası değişmez).
# 2. H1 ve H2 birincil modelleri için kompozisyon testleri (Bölüm 10, testler 1–5):
#    dengeli panel ve kovaryatlar 12/13'te koşuldu (buradan okunur); burada ek olarak
#    (4) olaylı ülke–yıllar dışarıda ve (5) bir ülke dışarıda (jackknife, raporlanır).
# 3. Karar kuralı: H1 ve H2 etkisinin %95 GA'sı dengeli panelde VE kompozisyon kovaryatlarıyla da sıfırı dışlamalı;
#    aksi hâlde "kompozisyon değişimiyle karışık".
# Bu sürümde UYGULANMAYAN: H3 için kompozisyon testleri, olay etkisi analizi (ikincil; olay türü başına olay
#   çalışması, BH), GLASS'ta kompozisyon (16'da).
#
# Kullanım: Rscript scripts/15_kompozisyon.R [z_dosyasi] [kok_cikti_klasoru] [cikti_klasoru]

set.seed(20261225)
suppressMessages({ library(data.table); library(digest); library(fixest); library(clubSandwich) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
z_yol <- if (length(arg) >= 1L && nzchar(arg[1])) arg[1] else file.path(kok, "output", "09_suzgec_z", "01_z_hucre.csv")
ana <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output")
cik <- if (length(arg) >= 3L) arg[3] else file.path(kok, "output", "15_kompozisyon")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
source(file.path(kok, "R", "cr2_yardimci.R")); source(file.path(kok, "R", "analiz_ortak.R"))
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

d_tum <- analiz_paneli(kok, z_yol)
# 1. ATLAS N kuralı (bütün ülkeler, bütün yıllar)
np <- d_tum[, .(N_top = sum(N)), by = .(iso3, patojen, yil)][order(iso3, patojen, yil)]
np[, oran := N_top / shift(N_top), by = .(iso3, patojen)][, onceki_yil := shift(yil), by = .(iso3, patojen)]
n_olay <- np[!is.na(oran) & onceki_yil == yil - 1L & (oran >= 2 | oran <= 0.5)]
fwrite(n_olay, file.path(cik, "01_atlas_N_kurali_olaylari.csv"))
yaz_g("ATLAS N kuralı: %d ülke × patojen × yıl olayı", nrow(n_olay))

d <- d_tum[yari == "dogrulama" & yil %between% c(2015L, 2025L)]
d[, olayli_ulke_yil := olay == 1L | paste(iso3, patojen, yil) %chin% n_olay[, paste(iso3, patojen, yil)]]

h1_kos <- function(x, yn) {
  b <- h1_alt(x[bagli == FALSE])
  r <- if (yn == "z2") sunab_genis(b, "z2", NULL, yontem = "woodbury") else sunab_genis(b[nadir_logit_haric == FALSE], "y_logit", "w_logit", yontem = "woodbury")
  r$att[, .(est = Est, ci95_l = CI95_L, ci95_u = CI95_U, p_tek)]
}
h2_kos <- function(x, yn) {
  x <- copy(x); x[, yog := fifelse(yil %in% 2020:2021, asiri_olum, 0)][, yog22 := fifelse(yil == 2022L, asiri_olum, 0)]
  if (yn == "logit") x <- x[nadir_logit_haric == FALSE]
  r <- cr2_fe_fit(x, y_col = if (yn == "z2") "z2" else "y_logit", x_cols = c("yog", "yog22", "logN"), fe_nested = "seri_id",
                  cluster_col = "iso3", fe_cross = "yil", w_col = if (yn == "z2") NULL else "w_logit", yontem = "woodbury")
  v <- setNames(numeric(length(r$coef_names)), r$coef_names); v["yog"] <- 1
  lc <- cr2_kontrast_degerlendir(r, rbind(k = v), level = 0.95)
  data.table(est = lc$Est, ci95_l = lc$CI_L, ci95_u = lc$CI_U, p_tek = pt(lc$Est / lc$SE, lc$df, lower.tail = FALSE))
}
tab <- list()
for (h in c("H1", "H2")) for (yn in c("z2", "logit")) {
  f <- if (h == "H1") h1_kos else h2_kos
  tab[[length(tab) + 1L]] <- cbind(hipotez = h, yanit = yn, varyant = "olayli_ulke_yillar_disarida", f(d[olayli_ulke_yil == FALSE], yn))
  for (u in sort(unique(d$iso3))) {
    r <- tryCatch(f(d[iso3 != u], yn), error = function(e) data.table(est = NA_real_, ci95_l = NA_real_, ci95_u = NA_real_, p_tek = NA_real_))
    tab[[length(tab) + 1L]] <- cbind(hipotez = h, yanit = yn, varyant = paste0("jackknife_", u), r)
  }
}
tab <- rbindlist(tab, fill = TRUE)
fwrite(tab, file.path(cik, "02_olay_disarida_ve_jackknife.csv"))

# 3. Karar (dengeli panel ve kovaryatlar 12/13 çıktılarından)
v12 <- fread(file.path(ana, "12_h1", "01_h1_varyantlar.csv")); v13 <- fread(file.path(ana, "13_h2", "01_h2_varyantlar.csv"))
dislar <- function(v, vr, yn) { r <- v[varyant == vr & yanit == yn]; nrow(r) == 1L && (r$ci95_l > 0 || r$ci95_u < 0) }
hd <- rbindlist(lapply(list(list("H1", v12), list("H2", v13)), function(z) rbindlist(lapply(c("z2", "logit"), function(yn)
  data.table(hipotez = z[[1]], yanit = yn, dengeli_sifiri_dislar = dislar(z[[2]], "dengeli_panel", yn),
             kovaryat_sifiri_dislar = dislar(z[[2]], "kompozisyon_kovaryat", yn))))))
hd[, karar := fifelse(dengeli_sifiri_dislar & kovaryat_sifiri_dislar, "kompozisyon değişimiyle açıklanmıyor", "kompozisyon değişimiyle karışık")]
jk <- tab[grepl("^jackknife_", varyant), .(jackknife_yon_ayni_oran = mean(sign(est) == sign(median(est, na.rm = TRUE)), na.rm = TRUE),
                                             jackknife_en_kucuk = min(est, na.rm = TRUE), jackknife_en_buyuk = max(est, na.rm = TRUE)), by = .(hipotez, yanit)]
hd <- merge(hd, jk, by = c("hipotez", "yanit"))
fwrite(hd, file.path(cik, "03_hd_karari.csv"))
for (r in seq_len(nrow(hd))) yaz_g("%s-%s: %s (dengeli %s, kovaryat %s)", hd$hipotez[r], hd$yanit[r], hd$karar[r],
                                     hd$dengeli_sifiri_dislar[r], hd$kovaryat_sifiri_dislar[r])
yaz_g("UYGULANMAYAN (bu sürüm): H3 kompozisyon testleri, olay etkisi analizi (BH)")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/15_kompozisyon.R  Tarih: %s  Girdi: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), z_yol),
             "Tohum: 20261225", capture.output(sessionInfo())), file.path(cik, "99_oturum_15.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_15.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_15.txt"))
