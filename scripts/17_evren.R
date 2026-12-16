# 17_evren.R
# Ön kayıt Bölüm 12 (çoklu test) ve 7.3 / 8 / 9 karar kuralları: beş birincil testin Holm ailesi ve hipotez kararları.
# Girdi: 11_bozulma, 12_h1, 13_h2, 14_h3 çıktıları. Çıktı: output/17_evren/.
#
# Holm ailesi (değişmedi; notlar/29 A1): H1-z², H1-logit, H2-z², H2-logit, H3; aile boyu α = 0,05.
#   - Birincil p'ler: 12 ve 13'ün "birincil" tek yönlü p'si; H3 için Monte Carlo p (S-09 Ek 3, 8 koşulun en büyüğü).
#   - Dengeli panel ve kompozisyon koşulları (7.3 k4–k5; 8 k3; Bölüm 10): ilgili testin p'si ailede birincilin
#     yerine konup Holm yeniden hesaplanır; o testin düzeltilmiş p'si < 0,05 olmalı.
# Kararlar:
#   - H_A (ön koşul, sabit sıra): 11_bozulma kararı aynen; H1/H2 "modeli bozdu" yorumu yalnız H_A reddedilirse.
#   - H1 (KEŞİFSEL, S-11): her yanıt için k1 Holm < 0,05, k2 öncül TOST, k3 plasebo (yıl + 8 kontrolün her biri;
#     kullanıcı kararı 17.12.2026), k4 dengeli, k5 kompozisyon; en az bir yanıt sağlarsa 7.3 tablosundaki ifade,
#     ama "keşifsel" etiketiyle ve "rakip açıklamalar dışlandı" cümlesi kurulmadan.
#   - H2: her yanıt için k1 Holm < 0,05, k2 geri dönüş, k3 dengeli ve kompozisyon; en az bir yanıt.
#   - H3: Holm Monte Carlo p < 0,05 VE pratik önem (SS_fazla × 8 ≥ 0,1); olumsuzsa "ayrışma gösterilemedi".
# Bu sürümde UYGULANMAYAN: çoklu evren (Bölüm 12; Ek D'nin 179 geçerli birleşimi, spesifikasyon eğrisi) — 17b adımı.
#
# Kullanım: Rscript scripts/17_evren.R [kok_cikti_klasoru] [cikti_klasoru]
#   kok_cikti_klasoru: 11_bozulma, 12_h1, 13_h2, 14_h3 alt klasörlerini içeren yer (varsayılan output/)

set.seed(20261224)
suppressMessages({ library(data.table); library(digest) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
ana <- if (length(arg) >= 1L && nzchar(arg[1])) arg[1] else file.path(kok, "output")
cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "17_evren")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
yol <- function(a, f) { p <- list.files(ana, pattern = paste0("^", a, "$"), full.names = TRUE, include.dirs = TRUE)
  if (!length(p)) p <- file.path(ana, a); file.path(p[1], f) }
for (a in c("11_bozulma", "12_h1", "13_h2", "14_h3")) {
  sl <- list.files(dirname(yol(a, "x")), pattern = "^SHA256SUMS_", full.names = TRUE)
  for (s in readLines(sl[1])) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(dirname(sl[1]), f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", a, "/", f)
  }
}
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

ha <- fread(yol("11_bozulma", "01_chow_birincil.csv"))
h1 <- fread(yol("12_h1", "03_karar_kurali_girdileri.csv")); h1v <- fread(yol("12_h1", "01_h1_varyantlar.csv"))
h2 <- fread(yol("13_h2", "02_karar_kurali_girdileri.csv")); h2v <- fread(yol("13_h2", "01_h2_varyantlar.csv"))
h3 <- fread(yol("14_h3", "01_toplu_test.csv"))

holm <- function(p) { o <- order(p); m <- length(p); a <- numeric(m); a[o] <- pmin(1, cummax(p[o] * (m - seq_len(m) + 1))); a }
aile <- c(H1_z2 = h1[yanit == "z2", k1_etki_p_ham], H1_logit = h1[yanit == "logit", k1_etki_p_ham],
          H2_z2 = h2[yanit == "z2", k1_etki_p_ham], H2_logit = h2[yanit == "logit", k1_etki_p_ham], H3 = h3$p_mc_temkinli)
holm_p <- setNames(holm(aile), names(aile))
yerine <- function(test, p_yeni) { a <- aile; a[test] <- p_yeni; setNames(holm(a), names(a))[test] }
at <- data.table(test = names(aile), p_ham = aile, p_holm = holm_p)
fwrite(at, file.path(cik, "01_holm_ailesi.csv"))

# H_A
ha_karar <- any(ha$bozuldu_T)
# H1 (keşifsel)
h1k <- rbindlist(lapply(c("z2", "logit"), function(yn) {
  r <- h1[yanit == yn]; tst <- paste0("H1_", yn)
  data.table(hipotez = "H1", yanit = yn, k1_holm_p = holm_p[[tst]], k1 = holm_p[[tst]] < 0.05,
             k2_oncul = isTRUE(r$k2_oncul_tost), k3_plasebo = isTRUE(r$k3_plasebo),
             k4_dengeli_holm_p = yerine(tst, r$k4_dengeli_p_ham), k5_kompozisyon_holm_p = yerine(tst, r$k5_kompozisyon_p_ham))
}))
h1k[, `:=`(k4 = k4_dengeli_holm_p < 0.05, k5 = k5_kompozisyon_holm_p < 0.05)]
h1k[, kural := k1 & k2_oncul & k3_plasebo & k4 & k5]
h2k <- rbindlist(lapply(c("z2", "logit"), function(yn) {
  r <- h2[yanit == yn]; tst <- paste0("H2_", yn)
  data.table(hipotez = "H2", yanit = yn, k1_holm_p = holm_p[[tst]], k1 = holm_p[[tst]] < 0.05, k2_geri_donus = isTRUE(r$k2_geri_donus),
             k3_dengeli_holm_p = yerine(tst, r$k3_dengeli_p_ham), k3_kompozisyon_holm_p = yerine(tst, r$k3_kompozisyon_p_ham))
}))
h2k[, k3 := k3_dengeli_holm_p < 0.05 & k3_kompozisyon_holm_p < 0.05]
h2k[, kural := k1 & k2_geri_donus & k3]
h3k <- data.table(hipotez = "H3", holm_p = holm_p[["H3"]], pratik_onem = isTRUE(h3$pratik_onem))
h3k[, kural := holm_p < 0.05 & pratik_onem]
fwrite(h1k, file.path(cik, "02_h1_kural.csv")); fwrite(h2k, file.path(cik, "03_h2_kural.csv")); fwrite(h3k, file.path(cik, "04_h3_kural.csv"))

ifade <- function(z, l, etiket) {   # 7.3 tablosu (H2 için "kural değişikliği" yerine "COVID yükü")
  if (z && l) sprintf("%s hem raporlanan direnç düzeyini kaydırdı hem öngörülebilirliği bozdu", etiket)
  else if (!z && l) sprintf("%s raporlanan düzeyi kaydırdı; öngörülebilirlik kalıcı olarak bozulmadı", etiket)
  else if (z && !l) sprintf("%s öngörülebilirliği bozdu, ama düzeyi belirli bir yönde kaydırmadı", etiket)
  else "Etki gösterilemedi; eşdeğerlik sınırı aşılamıyorsa \"sonuç belirsiz\""
}
karar <- data.table(
  hipotez = c("H_A", "H1", "H2", "H3"),
  statu = c("ön koşul", "KEŞİFSEL (S-11)", "doğrulayıcı", "doğrulayıcı (benzetimle ayarlı, S-09 Ek 3)"),
  sonuc = c(if (ha_karar) "bozulma var" else "bozulma gösterilemedi",
            ifade(h1k[yanit == "z2", kural], h1k[yanit == "logit", kural], "Kural değişikliği"),
            ifade(h2k[yanit == "z2", kural], h2k[yanit == "logit", kural], "COVID yükü"),
            if (h3k$kural) "ayrışma var (Avrupa ortak yörüngesinden kalıcı uzaklaşan ülke–seriler)" else "ayrışma gösterilemedi"),
  ek = c("H1/H2'nin 'modeli bozdu' yorumu yalnız H_A reddedilirse",
         "Desteklense bile 'verilerle uyumlu ve rakip açıklamalar dışlandı' cümlesi kurulmaz; keşifsel",
         if (any(h2k$kural)) "verilerle uyumlu ve rakip açıklamalar dışlandı" else "",
         "Güç ölçülmedi; olumsuz sonuç 'yok' değil 'gösterilemedi' olarak yazılır"))
fwrite(karar, file.path(cik, "05_hipotez_kararlari.csv"))
for (r in seq_len(nrow(at))) yaz_g("%-9s p_ham = %.4g  Holm p = %.4g", at$test[r], at$p_ham[r], at$p_holm[r])
for (r in seq_len(nrow(karar))) yaz_g("%s [%s]: %s", karar$hipotez[r], karar$statu[r], karar$sonuc[r])
yaz_g("UYGULANMAYAN (bu sürüm): çoklu evren (Ek D, 179 birleşim) — 17b adımı")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/17_evren.R  Tarih: %s  Girdi kökü: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), ana),
             "Tohum: 20261224", capture.output(sessionInfo())), file.path(cik, "99_oturum_17.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_17.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_17.txt"))
