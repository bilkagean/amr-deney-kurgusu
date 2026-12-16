# scripts/08d_kompozisyon_sikligi.R
# D-11 A (16.12.2026): Benzetimdeki kompozisyon olayı sıklığının (p_komp) keşif grubunun
# 2005–2014 eğitim verisinden O7 kuralıyla (ülke × patojen toplam N'i önceki yıla göre
# >= 2 katına çıkma veya <= 0,5 yarıya inme) ölçülmesi.
#
# ÖNEMLİ (CLAUDE.md Kural 1 & K1 körlüğü):
#   - Bu betik YALNIZ kullanıcının açık çalıştırma onayından sonra çalıştırılır.
#   - Yalnız R/veri_kesif.R üzerinden 15 keşif ülkesinin 2005–2014 eğitim dönemi verisini okur.
#   - Doğrulama ülkelerine (15 ülke) ve 2015–2025 verisine HİÇ dokunmaz (K1 körlüğü tam).
#   - Ham ve türetilmiş veri SHA-256 özetleri her çalışmada doğrulanır.

set.seed(20261216L)

suppressPackageStartupMessages({
  library(data.table)
  library(digest)
})

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s)
    f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) {
      stop("SHA-256 uyuşmazlığı: ", f)
    }
  }
}
sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"), file.path(kok, "data", "derived"))

# K1 körlük denetimli keşif okuyucusu: DILIM_SON = 2014L (2015–2025 dahi okunmaz!)
source(file.path(kok, "R", "veri_kesif.R"))
v <- hazirla_kesif(kok, EGITIM_BAS = 2005L, EGITIM_SON = 2014L, DILIM_SON = 2014L)
stopifnot(length(v$kesif) == 15L, max(v$ob$yil) <= 2014L, all(v$ob$iso3 %in% v$kesif))

# Gözlenen 2005–2014 eğitim hücrelerini patojen bilgisiyle birleştir
eg <- merge(v$ob[, .(iso3, g, yil, N)], v$gruplar[, .(g, patojen, grup)], by = "g")

# 1) Birincil O7 tanımı (ön kayıt Bölüm 12 & Ek C, D-11 A):
#    Ülke × patojen × yıl toplam N'i (sum(N)) önceki ardışık yıla göre >= 2 veya <= 0.5
pat_yil <- eg[, .(toplam_N = sum(N), maks_N = max(N), grup_say = .N), by = .(iso3, patojen, yil)]
setorder(pat_yil, iso3, patojen, yil)
pat_yil[, `:=`(
  onceki_yil = shift(yil),
  onceki_sum = shift(toplam_N),
  onceki_max = shift(maks_N)
), by = .(iso3, patojen)]

ard_pat <- pat_yil[!is.na(onceki_yil) & yil - onceki_yil == 1L & onceki_sum > 0 & toplam_N > 0]
ard_pat[, oran_sum := toplam_N / onceki_sum]
ard_pat[, oran_max := maks_N / onceki_max]
ard_pat[, o7_sum := (oran_sum >= 2.0 | oran_sum <= 0.5)]
ard_pat[, o7_max := (oran_max >= 2.0 | oran_max <= 0.5)]

p_o7_birincil <- mean(ard_pat$o7_sum)
p_o7_duyar_max <- mean(ard_pat$o7_max)

# 2) Ek betimsel bağlam: ülke × yıl toplam N O7 oranı ve en az 1 patojende O7 görülen ülke × yıl oranı
ulke_yil <- eg[, .(toplam_N = sum(N)), by = .(iso3, yil)]
setorder(ulke_yil, iso3, yil)
ulke_yil[, `:=`(onceki_yil = shift(yil), onceki_N = shift(toplam_N)), by = iso3]
ard_ulke <- ulke_yil[!is.na(onceki_yil) & yil - onceki_yil == 1L & onceki_N > 0 & toplam_N > 0]
ard_ulke[, oran := toplam_N / onceki_N]
ard_ulke[, o7_ulke := (oran >= 2.0 | oran <= 0.5)]

uy_herhangi_pat <- ard_pat[, .(herhangi_o7 = any(o7_sum), n_pat = .N, n_o7 = sum(o7_sum)), by = .(iso3, yil)]

ozet <- data.table(
  tanim = c(
    "O7_birincil_ulke_patojen_yil_sumN",
    "O7_duyarlilik_ulke_patojen_yil_maxN",
    "O7_baglam_ulke_yil_toplamN",
    "O7_baglam_ulke_yil_en_az_1_patojen"
  ),
  olay_sayisi = c(
    sum(ard_pat$o7_sum),
    sum(ard_pat$o7_max),
    sum(ard_ulke$o7_ulke),
    sum(uy_herhangi_pat$herhangi_o7)
  ),
  ardisik_cift_sayisi = c(
    nrow(ard_pat),
    nrow(ard_pat),
    nrow(ard_ulke),
    nrow(uy_herhangi_pat)
  ),
  oran = c(
    p_o7_birincil,
    p_o7_duyar_max,
    mean(ard_ulke$o7_ulke),
    mean(uy_herhangi_pat$herhangi_o7)
  )
)

cik_dir <- file.path(kok, "output", "08_benzetim", "hazirlik")
fwrite(ozet, file.path(cik_dir, "04_d11_kompozisyon_sikligi_ozet.csv"))
fwrite(ard_pat[o7_sum == TRUE, .(iso3, patojen, onceki_yil, yil, onceki_sum, toplam_N, oran_sum = round(oran_sum, 3))],
       file.path(cik_dir, "04_d11_o7_olaylari_kesif_2005_2014.csv"))

writeLines(c(
  sprintf("Betik: scripts/08d_kompozisyon_sikligi.R | Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  "Tohum: 20261216 | Kapsam: YALNIZ 15 keşif ülkesi, 2005–2014 (K1 körlüğü tam)",
  sprintf("Birincil p_komp (D-11 A, O7 ülke x patojen x yıl sum(N)): %.6f (%d / %d)",
          p_o7_birincil, sum(ard_pat$o7_sum), nrow(ard_pat)),
  "", capture.output(sessionInfo())
), file.path(cik_dir, "99_oturum_08d_d11.txt"))

cat("=== D-11 A: KEŞİF 2005–2014 O7 KOMPOZİSYON OLAY SIKLIĞI ===\n")
print(ozet)
cat(sprintf("\nÖnerilen üreteç olasılığı p_komp = %.4f (eski kaynaksız değer: 0.1200)\n", p_o7_birincil))
