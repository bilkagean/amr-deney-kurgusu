# 06d_olay_listesi.R
# 6d: kompozisyon olay listesi (ön kayıt Ek C; Paket 4 kararları 4.12A, 4.13A, 4.14A;
#     ek olay türleri E1, E2, E3: notlar/24 Bölüm 7, 10.12.2026)
#
# Okunan tek veriler (direnç verisi YOK):
#   data/external/turetilmis/05_metaveri_ecdc.csv   (ECDC metaverisi, 2015–2025)
#   data/external/turetilmis/02_eucast_gecis_yillari.csv (EUCAST kullanan laboratuvar payı)
#   data/external/turetilmis/01_standart_etkilenen_gruplar_yillik.csv (EUCAST değişiklik sınıfları)
# ATLAS ve GLASS dosyaları açılmaz; yalnız SHA-256'ları denetlenir.
#
# Olay türleri:
#   sabit_liste       Rehber 02'nin Ek 1 tablosu + İsveç 2009 (5. adım)           -> ülke–yıl (bütün patojenler)
#   clsi_eucast_tanim Liste 2, aday A (pay >= 5 puan arttı ya da %100'e ulaştı), 2019 bileşim olayları hariç -> ülke–yıl
#   bilesim_2019      Liste 2, 2019 bileşim olayı (4.13A)                           -> ülke–yıl
#   lab_sayisi        bir patojenin laboratuvar sayısında önceki yıla göre oran >= 1,5 ya da <= 1/1,5;
#                     ya da 0 ile pozitif arasında geçiş                            -> ülke × patojen × yıl
#   nufus_kapsami     aynı ağda nüfus kapsamında |fark| >= 20 puan                  -> ülke × ağ × yıl
#   ag_degisimi       nüfus kapsamının raporlandığı ağ kümesi önceki yıldan farklı  -> ülke–yıl
#   temsiliyet        (E1) coğrafi, hastane ya da izolat temsiliyetinde aynı ağda >= 1 basamak değişim
#                     (Poor 1, Low 2, Medium 3, Medium/High 3,5, High 4)          -> ülke × ağ × yıl
#   kan_kulturu       (E2) 1000 hasta-günü başına kan kültürü setinde oran >= 1,5 ya da <= 1/1,5 -> ülke–yıl
#   standart_olayi    (E3) Liste 1'de grubun "etkilenen" olduğu yıl, 2020–2025      -> grup × yıl, bütün ülkeler
#                     Kompozisyon olayı DEĞİL: H_D'ye girmez; yalnız H3'ün "tanım adayı" sınıfında kullanılır.
#                     Bu yüzden ayrı dosyaya yazılır (06b_standart_olaylari.csv).
# Karşılaştırma yalnız ardışık iki yılın ikisi de sayısal olduğunda yapılır ("bilinmiyor" atlanır).
# Lihtenştayn analiz dışı olduğu için listeye alınmaz.
# ATLAS N kuralı (2005–2014 ve metaverisi bilinmeyen hücreler) doğrulama ülkelerinin N'ine
# dokunduğu için burada YOK; kilitten sonra 15_kompozisyon.R'de aynı kuralla eklenir.

set.seed(20261212)
suppressMessages({ library(data.table); library(digest) })

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
tur <- file.path(kok, "data", "external", "turetilmis")

# ---- 0. SHA-256 denetimleri --------------------------------------------------------------
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
  cat("SHA-256 tamam:", basename(liste), "\n")
}
sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
sha_kontrol(file.path(tur, "SHA256SUMS_turetilmis.txt"), tur)

# ---- 1. Sabit liste -----------------------------------------------------------------------
sabit <- data.table(
  iso3 = c("GBR", "ITA", "GRC", "CYP", "FRA", "GBR", "FRA", "DEU", "SWE"),
  yil  = c(2016L, 2018L, 2019L, 2019L, 2020L, 2020L, 2023L, 2024L, 2009L),
  aciklama = c("E. coli laboratuvar sayısı 22'den 91'e (Ek 1 K19)",
               "Laboratuvar sayısı 54'ten 97'ye, sonra 214'e (Ek 1 K17)",
               "Laboratuvar sayısı 37'den 6'ya (Ek 1 K18)",
               "Tek laboratuvar (Ek 1 K19)",
               "Ulusal ağ SPARES'e geçti (Ek 1 K19)",
               "Panelden çıktı (Ek 1 K19)",
               "Pnömokok dışında veri yok (Ek 1 K20)",
               "Laboratuvar sayısı 70'ten 117'ye (Ek 1 E1.4)",
               "Toplam N 29.191'den 8'e (4. adım; 5. adım Karar 6A)"),
  kaynak = c(rep("Rehber 02, H_D olay tablosu (s. 18–19)", 8), "notlar/12, Karar 6A"))
sabit[, `:=`(olay_turu = "sabit_liste", kapsam = "tum", onceki = NA_character_, sonraki = NA_character_)]

# ---- 2. Liste 2: CLSI→EUCAST (aday A) ve 2019 bileşim ---------------------------------------
g <- fread(file.path(tur, "02_eucast_gecis_yillari.csv"))
g <- g[iso3 != "LIE" & (aday_A_5puan == TRUE | bilesim_olayi_2019 == TRUE)]
l2 <- g[, .(iso3, yil = as.integer(yil),
            olay_turu = fifelse(bilesim_olayi_2019 == TRUE, "bilesim_2019", "clsi_eucast_tanim"),
            kapsam = "tum", onceki = as.character(onceki_eucast), sonraki = as.character(eucast_yuzde),
            aciklama = paste0("EUCAST kullanan laboratuvar payı %", onceki_eucast, " → %", eucast_yuzde),
            kaynak = paste0("02_eucast_gecis_yillari.csv; ", kaynak_dosya, " s.", kaynak_sayfa))]

# ---- 3. Liste 5 kuralı ---------------------------------------------------------------------
m <- fread(file.path(tur, "05_metaveri_ecdc.csv"))[iso3 != "LIE"]
m[, sayi := suppressWarnings(as.numeric(deger))]
m[, yil := as.integer(yil)]

# 3a. Laboratuvar sayısı (patojen başına)
lab <- m[grepl("^lab_sayisi_", degisken) & ag == "genel",
         .(iso3, yil, patojen = sub("^lab_sayisi_", "", degisken), sayi, kaynak_dosya, kaynak_sayfa)]
setorder(lab, iso3, patojen, yil)
lab[, `:=`(onceki_yil = shift(yil), onceki = shift(sayi)), by = .(iso3, patojen)]
lab <- lab[!is.na(onceki) & !is.na(sayi) & onceki_yil == yil - 1L]
lab[, oran := fifelse(onceki > 0 & sayi > 0, sayi / onceki, NA_real_)]
lab_olay <- lab[(oran >= 1.5 | oran <= 1 / 1.5) | xor(onceki == 0, sayi == 0)]
l5a <- lab_olay[, .(iso3, yil, olay_turu = "lab_sayisi", kapsam = patojen,
                    onceki = as.character(onceki), sonraki = as.character(sayi),
                    aciklama = sprintf("Laboratuvar sayısı %s → %s (oran %s)", onceki, sayi,
                                       ifelse(is.na(oran), "0 geçişi", formatC(oran, format = "f", digits = 2))),
                    kaynak = paste0("05_metaveri_ecdc.csv; ", kaynak_dosya, " s.", kaynak_sayfa))]

# 3b. Nüfus kapsamı (aynı ağ içinde)
kap <- m[degisken == "nufus_kapsami_yuzde", .(iso3, yil, ag, sayi, kaynak_dosya, kaynak_sayfa)]
setorder(kap, iso3, ag, yil)
kap[, `:=`(onceki_yil = shift(yil), onceki = shift(sayi)), by = .(iso3, ag)]
kap_olay <- kap[!is.na(onceki) & !is.na(sayi) & onceki_yil == yil - 1L & abs(sayi - onceki) >= 20]
l5b <- kap_olay[, .(iso3, yil, olay_turu = "nufus_kapsami", kapsam = paste0("ag:", ag),
                    onceki = as.character(onceki), sonraki = as.character(sayi),
                    aciklama = sprintf("Nüfus kapsamı %%%s → %%%s (%s puan)", onceki, sayi, sayi - onceki),
                    kaynak = paste0("05_metaveri_ecdc.csv; ", kaynak_dosya, " s.", kaynak_sayfa))]

# 3c. Ağ değişimi (kapsamın raporlandığı ağ kümesi)
agk <- unique(m[degisken == "nufus_kapsami_yuzde", .(iso3, yil, ag)])[
  , .(aglar = paste(sort(unique(ag)), collapse = "+")), by = .(iso3, yil)]
setorder(agk, iso3, yil)
agk[, `:=`(onceki_yil = shift(yil), onceki = shift(aglar)), by = iso3]
l5c <- agk[!is.na(onceki) & onceki_yil == yil - 1L & aglar != onceki,
           .(iso3, yil, olay_turu = "ag_degisimi", kapsam = "tum", onceki, sonraki = aglar,
             aciklama = sprintf("Raporlanan ağlar: %s → %s", onceki, aglar),
             kaynak = "05_metaveri_ecdc.csv")]

# 3d. E1 · Temsiliyet kategorisi değişimi
sira <- c(poor = 1, low = 2, medium = 3, "medium/high" = 3.5, high = 4)
tem <- m[grepl("^temsiliyet_", degisken), .(iso3, yil, ag, tur = sub("^temsiliyet_", "", degisken),
                                             deger, kaynak_dosya, kaynak_sayfa)]
tem[, puan := unname(sira[tolower(trimws(deger))])]
setorder(tem, iso3, tur, ag, yil)
tem[, `:=`(onceki_yil = shift(yil), onceki_deger = shift(deger), onceki_puan = shift(puan)), by = .(iso3, tur, ag)]
tem_olay <- tem[!is.na(onceki_puan) & !is.na(puan) & onceki_yil == yil - 1L & abs(puan - onceki_puan) >= 1]
l5d <- tem_olay[, .(iso3, yil, olay_turu = "temsiliyet", kapsam = fifelse(ag == "genel", "tum", paste0("ag:", ag)),
                    onceki = onceki_deger, sonraki = deger,
                    aciklama = sprintf("%s temsiliyeti %s → %s", tur, onceki_deger, deger),
                    kaynak = paste0("05_metaveri_ecdc.csv; ", kaynak_dosya, " s.", kaynak_sayfa))]

# 3e. E2 · Kan kültürü oranı sıçraması
kk <- m[degisken == "kan_kulturu_1000_hasta_gunu", .(iso3, yil, ag, sayi, kaynak_dosya, kaynak_sayfa)]
setorder(kk, iso3, ag, yil)
kk[, `:=`(onceki_yil = shift(yil), onceki = shift(sayi)), by = .(iso3, ag)]
kk <- kk[!is.na(onceki) & !is.na(sayi) & onceki_yil == yil - 1L & onceki > 0 & sayi > 0]
kk[, oran := sayi / onceki]
l5e <- kk[oran >= 1.5 | oran <= 1 / 1.5,
          .(iso3, yil, olay_turu = "kan_kulturu", kapsam = "tum",
            onceki = as.character(onceki), sonraki = as.character(sayi),
            aciklama = sprintf("Kan kültürü seti / 1000 hasta-günü %s → %s (oran %.2f)", onceki, sayi, oran),
            kaynak = paste0("05_metaveri_ecdc.csv; ", kaynak_dosya, " s.", kaynak_sayfa))]

# 3f. E3 · Standart olayları (ayrı dosya; H_D'ye girmez)
y1 <- fread(file.path(tur, "01_standart_etkilenen_gruplar_yillik.csv"))
std <- y1[sinif_L1A == "etkilenen" & yil >= 2020 & yil <= 2025,
          .(patojen, grup, yil = as.integer(yil), olay_turu = "standart_olayi",
            aciklama = substr(degisiklik_ozeti, 1, 300),
            kaynak = paste0("01_standart_etkilenen_gruplar_yillik.csv; ", kaynak_dosya))]
setorder(std, patojen, grup, yil)
fwrite(std, file.path(tur, "06b_standart_olaylari.csv"))

# ---- 4. Birleştir ve yaz ------------------------------------------------------------------
olay <- rbindlist(list(sabit, l2, l5a, l5b, l5c, l5d, l5e), use.names = TRUE, fill = TRUE)
bolme <- fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"))[, .(iso3, yari)]
olay <- merge(olay, bolme, by = "iso3", all.x = TRUE)
setcolorder(olay, c("iso3", "yari", "yil", "olay_turu", "kapsam", "onceki", "sonraki", "aciklama", "kaynak"))
setorder(olay, iso3, yil, olay_turu, kapsam)
fwrite(olay, file.path(tur, "06_olay_listesi.csv"))

ozet_tur <- olay[, .N, by = olay_turu]
ozet_ulke_yil <- unique(olay[, .(iso3, yari, yil)])[, .N, by = yari]
writeLines(c(
  paste("Tarih:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")), "Tohum: 20261212",
  "Okunan veri: 05_metaveri_ecdc.csv, 02_eucast_gecis_yillari.csv, 01_standart_etkilenen_gruplar_yillik.csv, k1_bolme.csv (direnç verisi yok)",
  "", "Olay türü başına satır:", capture.output(print(ozet_tur)),
  "", paste("Standart olayları (06b, H_D'ye girmez):", nrow(std), "grup × yıl"),
  "", "Olaylı ülke–yıl sayısı (her tür birlikte), grup başına:", capture.output(print(ozet_ulke_yil)),
  "", capture.output(sessionInfo())
), file.path(tur, "99_oturum_06d.txt"))
cikti_dosyalari <- c("06_olay_listesi.csv", "06b_standart_olaylari.csv")
writeLines(sprintf("%s  %s", vapply(cikti_dosyalari, function(f) digest(file = file.path(tur, f), algo = "sha256"), ""),
                   cikti_dosyalari), file.path(tur, "SHA256SUMS_olay.txt"))
print(ozet_tur); print(ozet_ulke_yil)
cat("Bitti:", nrow(olay), "satır\n")
