# 11_bozulma.R
# H_A · Bozulma (ön kayıt Bölüm 6; ön koşul, sabit sıra). Girdi: 09_suzgec_z.R çıktısı. Çıktı: output/11_bozulma/.
#
# Birincil (K7; Ö-6A): doğrulama grubu, Acinetobacter'siz (3.4), 2015–2025. T ∈ {2019, 2020} için panel Chow
#   öngörü testi: z²_st = α_s + β_T · 1[t ≥ T] + hata. Ülke kümeli CR2 + Satterthwaite (Woodbury ve clubSandwich
#   birlikte, N-22 A); β_T > 0 tek yönlü; iki T arasında Holm.
# "Bozuldu" kararı: en az bir T'de Holm sonrası p < 0,05 VE o yıldan sonra %95 kapsama < %93.
# Zamanlama tablosu (Bölüm 6) için ek: her aday başlangıç yılı T = 2016..2024 için aynı Chow katsayısı (betimsel)
#   ve 2017 v7.0 florokinolon kuralı: dört florokinolon grubu çıkarılınca T = 2017 etkisi (betimsel).
# Sabit sıra: H1 ve H2'nin "modeli bozdu" yorumu ancak H_A reddedilirse yapılır; testleri H_A'dan bağımsız koşar.
# Bu sürümde UYGULANMAYAN ikinciller: sup-Wald (bootstrap/permütasyon p), Giacomini–Rossi, CUSUM grafiği,
#   yıl düzeyi küme bootstrap'lı Christoffersen, varyans bileşeni LRT, yedek karma modelin z'leri.
#
# Kullanım: Rscript scripts/11_bozulma.R [z_dosyasi] [cikti_klasoru]

set.seed(20261222)
suppressMessages({ library(data.table); library(digest); library(fixest); library(clubSandwich) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
z_yol <- if (length(arg) >= 1L && nzchar(arg[1])) arg[1] else file.path(kok, "output", "09_suzgec_z", "01_z_hucre.csv")
cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "11_bozulma")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_kontrol(file.path(kok, "data", "external", "turetilmis", "SHA256SUMS_turetilmis.txt"), file.path(kok, "data", "external", "turetilmis"))
z_sha <- file.path(dirname(z_yol), "SHA256SUMS_09.txt"); if (file.exists(z_sha)) sha_kontrol(z_sha, dirname(z_yol))
source(file.path(kok, "R", "cr2_yardimci.R")); source(file.path(kok, "R", "analiz_ortak.R"))
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

ha <- analiz_paneli(kok, z_yol)[yari == "dogrulama" & yil %between% c(2015L, 2025L) & bagli == FALSE]
chow <- function(x, T_) {
  x <- copy(x); x[, post := as.integer(yil >= T_)]
  r <- ha_cr2_kesin(x, "post", yontem = "ikisi")
  data.table(T = T_, est = r$est, se = r$se, df = r$df, t = r$t, p_tek = r$p_tek, n_obs = r$n_obs,
             kapsama_sonra = mean(x[yil >= T_, kapsar95]), kapsama_once = mean(x[yil < T_, kapsar95]),
             cr2_goreli_fark = if (is.null(r$uyum)) NA_real_ else max(unlist(r$uyum)))
}
bir <- rbind(chow(ha, 2019L), chow(ha, 2020L))
p <- bir$p_tek; o <- order(p); bir[, p_holm := NA_real_]
bir$p_holm[o] <- pmin(1, cummax(p[o] * c(2, 1)))
bir[, bozuldu_T := p_holm < 0.05 & kapsama_sonra < 0.93]
fwrite(bir, file.path(cik, "01_chow_birincil.csv"))
karar <- any(bir$bozuldu_T)
for (r in seq_len(nrow(bir))) yaz_g("T = %d: β = %.3f (SE %.3f), p = %.4g, Holm p = %.4g, kapsama (≥T) = %.3f -> %s",
  bir$T[r], bir$est[r], bir$se[r], bir$p_tek[r], bir$p_holm[r], bir$kapsama_sonra[r], if (bir$bozuldu_T[r]) "bozuldu" else "bozulmadı")
yaz_g("H_A KARARI: %s", if (karar) "BOZULMA VAR (H_A reddedildi)" else "bozulma gösterilemedi (H_A reddedilmedi)")

# Zamanlama tablosu için betimsel: her aday T
zam <- rbindlist(lapply(2016:2024, function(T_) chow(ha, T_)))
fwrite(zam, file.path(cik, "02_zamanlama_betimsel.csv"))
# 2017 v7.0 florokinolon kuralı (4.4A): dört florokinolon grubu çıkarılınca T = 2017
fq <- rbind(cbind(kume = "tum_gruplar", chow(ha, 2017L)),
            cbind(kume = "florokinolon_haric", chow(ha[grup != "Fluoroquinolones"], 2017L)))
fwrite(fq, file.path(cik, "03_florokinolon_2017.csv"))
yil_oz <- ha[, .(hucre = .N, z2_ort = mean(z2), kapsama = mean(kapsar95)), by = yil][order(yil)]
fwrite(yil_oz, file.path(cik, "04_yil_ozeti.csv"))

yaz_g("CR2 Woodbury–clubSandwich en büyük göreli fark: %.2e", max(c(bir$cr2_goreli_fark, zam$cr2_goreli_fark), na.rm = TRUE))
yaz_g("UYGULANMAYAN (bu sürüm): sup-Wald, Giacomini–Rossi, CUSUM, bootstrap'lı Christoffersen, varyans bileşeni LRT, karma model z'leri")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/11_bozulma.R  Tarih: %s  Girdi: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), z_yol),
             "Tohum: 20261222", capture.output(sessionInfo())), file.path(cik, "99_oturum_11.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_11.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_11.txt"))
