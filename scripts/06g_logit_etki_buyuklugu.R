# 06g_logit_etki_buyuklugu.R
# 6e öncesi: logit düzey yanıtı için benzetimdeki etki büyüklükleri (ön kayıt Bölüm 11; notlar/29 A3 = A, E2).
#   küçük = 0,5 × SS, orta = 1 × SS; SS = grubun yıllık logit değişiminin standart sapması.
#
# Okunan tek veri: output/04_betimsel/D4a_yillar_arasi_degisim_gosterge.csv
#   (4. adımda hesaplandı; yalnız keşif grubu, 2005–2016; git commit 63da524). Yeni veri görülmez.
# D4a'nın dönemi 2005–2016'dır (eğitim + iç doğrulama dilimi); 4. adımda böyle tanımlandı.
# Benzetimin kompozisyon olayı da aynı tablodan (2 × SS) tanımlıdır (Paket 5, 5.1A).

set.seed(20261214)
suppressMessages({ library(data.table); library(digest) })

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
cik <- file.path(kok, "output", "06g_logit_etki")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)

# Ham verinin SHA-256 denetimi (her betikte; burada ham veri okunmaz)
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cat("SHA-256 tamam: data/raw\n")

girdi <- file.path(kok, "output", "04_betimsel", "D4a_yillar_arasi_degisim_gosterge.csv")
girdi_sha <- digest(file = girdi, algo = "sha256")

d <- fread(girdi, encoding = "UTF-8")[olcek == "logit farkı" & donem == "2005–2016"]
d <- d[, .(gosterge, n_degisim = n, ss_logit = ss)]
d[, `:=`(kucuk_logit = 0.5 * ss_logit, orta_logit = 1.0 * ss_logit)]
d[, `:=`(kucuk_OR = exp(kucuk_logit), orta_OR = exp(orta_logit),
         kompozisyon_kayma_logit = 2 * ss_logit)]
setorder(d, gosterge)
fwrite(d, file.path(cik, "01_logit_etki_buyuklukleri.csv"))

q <- function(x) sprintf("medyan %.3f (çeyrekler %.3f–%.3f; en küçük %.3f, en büyük %.3f)",
                         median(x), quantile(x, .25), quantile(x, .75), min(x), max(x))
ozet <- c(
  sprintf("Gösterge sayısı: %d (keşif grubu, 2005–2016)", nrow(d)),
  paste("Yıllık logit değişimi SS:", q(d$ss_logit)),
  paste("Küçük etki (0,5 × SS), logit:", q(d$kucuk_logit)),
  paste("Küçük etki, odds oranı:", q(d$kucuk_OR)),
  paste("Orta etki (1 × SS), logit:", q(d$orta_logit)),
  paste("Orta etki, odds oranı:", q(d$orta_OR)),
  sprintf("Girdi: %s  SHA-256 %s", basename(girdi), girdi_sha)
)
writeLines(ozet, file.path(cik, "00_ozet.txt")); cat(ozet, sep = "\n")

writeLines(c(sprintf("Betik: scripts/06g_logit_etki_buyuklugu.R  Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M")),
             "Tohum: 20261214", capture.output(sessionInfo())), file.path(cik, "99_oturum_06g.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_06g.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""),
                   dosyalar), file.path(cik, "SHA256SUMS_06g.txt"))
