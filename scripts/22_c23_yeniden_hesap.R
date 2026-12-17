# 22_c23_yeniden_hesap.R
# Ç-23 / İP-11 (S-24): makalenin A bölümü ana sayılarının, makaledeki formüllerle, R'de ayrı yazılmış kodla yeniden hesabı.
# Girdi: resmî ATLAS dışa aktarımından türetilen data/derived/atlas_hucre.csv (SHA-256 denetimli).
# Analiz kümesi (makalenin kodundan teyit, S-24): 30 ülke = Kıbrıs dışında bütün ülkeler (Birleşik Krallık ve
#   Lihtenştayn dahil; config/included_regions_official.txt); 25 grup = S. pneumoniae penisilin dışarıda
#   (plateau.py PRIMARY_EXCLUDE). Dondurulmuş sabitler: prereg46.py NS (Ek Tablo S8'in yuvarlanmamış değerleri).
# Kestiriciler: R/kopru_makale_yontemi.R (Ç-13). Tolerans (İP-11): sayımlar birebir; yüzdeler ± 0,1 puan; N ve β ± %1;
#   korelasyonlar ± 0,01 (İP-11'de yazılı değil; burada sabitlendi); GA'lar ayrı dosyada, tohuma bağlı.
# Kullanım: Rscript scripts/22_c23_yeniden_hesap.R [B]   (B: bootstrap yineleme sayısı, varsayılan 2000)
set.seed(20261224L)
suppressMessages({ library(data.table); library(digest); library(parallel) })
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
source(file.path(kok, "R", "kopru_makale_yontemi.R"))
arg <- commandArgs(trailingOnly = TRUE); B <- if (length(arg)) as.integer(arg[1]) else 2000L
cik <- file.path(kok, "output", "22_c23"); dir.create(cik, showWarnings = FALSE, recursive = TRUE)
for (s in readLines(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "derived", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
hc <- fread(file.path(kok, "data", "derived", "atlas_hucre.csv"), select = c("iso3", "yil", "patojen", "grup", "N", "R"))
hc <- hc[!is.na(N) & !is.na(R) & N > 0 & R >= 0 & R <= N & iso3 != "CYP" & !(patojen == "Streptococcus pneumoniae" & grup == "Penicillins")]
hc[, seri := paste(iso3, patojen, grup, sep = " | ")]
stopifnot(uniqueN(hc$iso3) == 30L, uniqueN(hc[, .(patojen, grup)]) == 25L)
NS <- data.table(patojen = c("Acinetobacter spp.", "Enterococcus faecalis", "Enterococcus faecium", "Escherichia coli",
                             "Klebsiella pneumoniae", "Pseudomonas aeruginosa", "Staphylococcus aureus", "Streptococcus pneumoniae"),
                 N = c(64.6, 87.2, 74.8, 652.0, 159.9, 164.2, 201.1, 531.5))
yeni <- c(2018:2022, 2024L, 2025L)
satir <- list(); ek <- function(ad, makale, r, tol, tur) satir[[length(satir) + 1L]] <<- data.table(sayi_adi = ad, makale_degeri = makale, R_degeri = r, tolerans_turu = tur, tolerans = tol)

# ---- İlk aşama: 2000–2017, 1–3 yıl ----
a <- degisimler(hc, 1:3, 2000L, 2017L)
ek("ilk_asama_degisim", 13347, nrow(a), 0, "birebir"); ek("ilk_asama_seri", 538, uniqueN(a$seri), 0, "birebir")
ek("ilk_asama_ulke", 29, uniqueN(a$iso3), 0, "birebir")
Np <- function(x) x[, sum(h * pq0) / sum(d^2 - s)]
ek("N_toplam", 107, Np(a), 0.01, "goreli")
for (hh in c(1L, 2L, 3L, 5L)) ek(sprintf("N_gecikme_%d", hh), c(96, 106, 113, NA, 109)[hh], Np(degisimler(hc, hh, 2000L, 2017L)), 0.01, "goreli")
Nt <- N_moment(a)
ek("N_E_faecium", 39, Nt[patojen == "Enterococcus faecium", N], 0.01, "goreli")
ek("N_S_pneumoniae", 305, Nt[patojen == "Streptococcus pneumoniae", N], 0.01, "goreli")
b_on <- beta_ml(a)$beta; ek("beta_2017_oncesi", 0.95, b_on, 0.01, "goreli")

# ---- İkinci aşama: iki ucu 2017–2025, 1–6 yıl ----
b <- degisimler(hc, 1:6, 2017L, 2025L)
ek("ikinci_asama_degisim", 14320, nrow(b), 0, "birebir")
ek("binom_kapsama_yuzde", 65.5, 100 * binom_kapsama(b), 0.1, "puan")
m <- tek_sabit_z(b, NS)
ek("tek_sabit_kapsama_yuzde", 94.9, 100 * mean(abs(m$z) <= 1.96), 0.1, "puan")
ek("tek_sabit_SS", 0.99, sd(m$z), 0.01, "goreli")
my <- m[t0 %in% yeni & (t0 + h) %in% yeni]
ek("iki_ucu_yeni_degisim", 8737, nrow(my), 0, "birebir")
ek("iki_ucu_yeni_kapsama_yuzde", 94.8, 100 * mean(abs(my$z) <= 1.96), 0.1, "puan")
bant <- list(c(.05, .10, 98.6), c(.10, .20, 97.2), c(.20, .35, 93.3), c(.35, .50, 90.6), c(.50, .70, 90.5))
for (bb in bant) ek(sprintf("bant_%02d_%02d_kapsama_yuzde", round(100 * bb[1]), round(100 * bb[2])), bb[3],
                    100 * m[p0 >= bb[1] & p0 < bb[2], mean(abs(z) <= 1.96)], 0.1, "puan")
s17 <- degisimler(hc, 1:3, 2017L, 2025L)
b_son <- beta_ml(s17)$beta
ek("beta_2017_sonrasi", 2.10, b_son, 0.01, "goreli"); ek("beta_farki", 1.14, b_son - b_on, 0.01, "goreli")

# ---- Birlikte hareket (Ek S4: çift başına korelasyonların ortalaması, >= 80 ortak gözlem) ----
k1 <- birlikte_hareket(hc, 2000L, 2017L); k2 <- birlikte_hareket(hc, 2017L, 2025L, t0_min = 2017L)
ek("korelasyon_tur_ici_ilk", 0.55, k1$cift_ort_tur_ici, 0.01, "mutlak"); ek("korelasyon_turler_arasi_ilk", 0.09, k1$cift_ort_turler_arasi, 0.01, "mutlak")
ek("korelasyon_tur_ici_2017", 0.63, k2$cift_ort_tur_ici, 0.01, "mutlak"); ek("korelasyon_turler_arasi_2017", 0.11, k2$cift_ort_turler_arasi, 0.01, "mutlak")

# ---- Eğilim: 2013–2017 her yıl >= 30 izolat; 2022 hedefi ----
h30 <- hc[N >= 30]
e <- h30[yil %in% 2013:2017, .(k = .N, z = if (.N == 5L) cochran_armitage_z(N[order(yil)], R[order(yil)]) else NA_real_), by = seri][k == 5L & is.finite(z)]
ek("egilim_seri", 612, nrow(e), 0, "birebir"); ek("egilim_anlamli_yuzde", 37, 100 * mean(abs(e$z) > 1.96), 0.5, "puan (makale tamsayı)")
ey <- egilim_sonraki_yon(h30, 2013:2017, 2022L)
ek("egilim_2022_seri", 583, ey$n_seri, 0, "birebir"); ek("egilim_2022_anlamli", 214, ey$n_anlamli, 0, "birebir")
# Ek Tablo S9 tanımı: uyum, değişimi sıfır olmayan anlamlı serilerde; beklenen, anlamlı seriler içindeki artan eğilim ve
# artan değişim paylarından. (egilim_sonraki_yon bu iki ayrıntıda farklıdır; onun ham değerleri de yazılır.)
sa <- ey$seri[anlamli == TRUE & yon_sonra != 0]
ek("egilim_2022_uyum_yuzde", 56.4, 100 * sa[, mean(yon_egilim == yon_sonra)], 0.1, "puan")
ek("egilim_2022_beklenen_yuzde", 51.2, 100 * sa[, mean(yon_egilim > 0) * mean(yon_sonra > 0) + mean(yon_egilim < 0) * mean(yon_sonra < 0)], 0.1, "puan")
ek("egilim_2022_uyum_yuzde_islevin_tanimi", NA, 100 * ey$uyum, NA, "bilgi"); ek("egilim_2022_beklenen_yuzde_islevin_tanimi", NA, 100 * ey$taban, NA, "bilgi")

o <- rbindlist(satir)
o[, fark := R_degeri - makale_degeri]
o[, sonuc := fcase(is.na(makale_degeri), NA_character_,
                   tolerans_turu == "birebir", fifelse(fark == 0, "tuttu", "tutmadi"),
                   tolerans_turu == "goreli", fifelse(abs(fark) <= tolerans * abs(makale_degeri) + 0.005 * (makale_degeri < 10), "tuttu", "tutmadi"),
                   default = fifelse(abs(fark) <= tolerans + 1e-9, "tuttu", "tutmadi"))]
o[is.na(makale_degeri), sonuc := "bilgi (S9 dışı tanım)"]
fwrite(o, file.path(cik, "B23_yeniden_hesap.csv"))
print(o[, .(sayi_adi, makale_degeri, R = round(R_degeri, 3), sonuc)], nrows = 100)

# ---- β güven aralıkları: aynı ülke örneklemiyle önce, sonra ve fark (2.000 yineleme) ----
xb <- rbind(cbind(a, donem = "once"), cbind(s17, donem = "sonra"), fill = TRUE)
fb <- function(x) { bo <- beta_ml(x[donem == "once"])$beta; bs <- beta_ml(x[donem == "sonra"])$beta; c(bo, bs, bs - bo) }
t0 <- Sys.time(); bt <- ulke_bootstrap(xb, fb, B, 20261224L)
ga_t <- data.table(olcu = c("beta_2017_oncesi", "beta_2017_sonrasi", "beta_farki"), nokta = c(b_on, b_son, b_son - b_on),
                   ga_alt = apply(bt, 2, function(v) ga(v)[1]), ga_ust = apply(bt, 2, function(v) ga(v)[2]),
                   makale_metin = c("0,59–1,33 (Özet/Bulgular-1); 0,56–1,28 (Bulgular-2)", "1,68–2,44 (Bulgular); 1,76–2,44 (Tablo 1)", "0,70–1,61"),
                   B = B, tohum = 20261224L)
fwrite(ga_t, file.path(cik, "B23_beta_ga.csv")); print(ga_t)
cat(sprintf("bootstrap süresi: %.0f sn\n", as.numeric(difftime(Sys.time(), t0, units = "secs"))))
writeLines(c(sprintf("Betik: scripts/22_c23_yeniden_hesap.R  Tarih: %s  B = %d", format(Sys.time(), "%Y-%m-%d %H:%M"), B),
             "Tohum: 20261224", capture.output(sessionInfo())), file.path(cik, "99_oturum_22.txt"))
d <- setdiff(list.files(cik), "SHA256SUMS_22.txt")
writeLines(sprintf("%s  %s", vapply(d, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), d), file.path(cik, "SHA256SUMS_22.txt"))
