# r02_rapor_tablolar.R
# Rapor 3 (raporlar/rapor02/) için LaTeX tablolarını dış listelerden ve denetim çıktılarından üretir.
# Yeni hesap yok, test yok, direnç verisi yok; yalnız data/external/turetilmis/ dosyaları biçimlendirilir.
# Girdiler: scripts/06a_dis_listeler.R ve scripts/06a2_dis_liste_denetimi.R çıktıları.
# Kullanım (proje kökünden): Rscript scripts/r02_rapor_tablolar.R

set.seed(20261209)   # betikte rastgele işlem yok; kural gereği yazıldı
suppressPackageStartupMessages({ library(data.table); library(knitr); library(digest) })
girdi <- file.path(getwd(), "data", "external", "turetilmis")
cikti <- file.path(getwd(), "raporlar", "rapor02", "tablolar")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

# Girdi bütünlüğü: türetilmiş listelerin ve denetim dosyalarının SHA-256 özetleri
for (lst in c("SHA256SUMS_turetilmis.txt", "SHA256SUMS_denetim.txt")) {
  for (s in readLines(file.path(girdi, lst))) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(girdi, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}

r   <- function(f) fread(file.path(girdi, f), encoding = "UTF-8")
sy  <- function(x, d = 0) ifelse(is.na(x), "--", formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ","))
yaz <- function(df, ad, baslik, etiket, hiza, kucuk = FALSE) {
  tx <- kable(df, format = "latex", booktabs = TRUE, align = strsplit(hiza, "")[[1]], escape = FALSE,
              caption = baslik, label = etiket, linesep = "")
  if (kucuk) tx <- sub("\\centering", "\\centering\\footnotesize\\setlength{\\tabcolsep}{4pt}", tx, fixed = TRUE)
  tx <- sub("\\begin{tabular}", "\\sigdir{\\begin{tabular}", tx, fixed = TRUE)
  tx <- sub("\\end{tabular}", "\\end{tabular}}", tx, fixed = TRUE)
  writeLines(tx, file.path(cikti, paste0(ad, ".tex")))
}

pat <- c("Acinetobacter spp." = "\\emph{Acinetobacter} spp.", "Enterococcus faecalis" = "\\emph{E. faecalis}",
         "Enterococcus faecium" = "\\emph{E. faecium}", "Escherichia coli" = "\\emph{E. coli}",
         "Klebsiella pneumoniae" = "\\emph{K. pneumoniae}", "Pseudomonas aeruginosa" = "\\emph{P. aeruginosa}",
         "Staphylococcus aureus" = "\\emph{S. aureus}", "Streptococcus pneumoniae" = "\\emph{S. pneumoniae}")
grp <- c("Aminoglycosides" = "Aminoglikozitler", "Aminopenicillins" = "Aminopenisilinler", "Carbapenems" = "Karbapenemler",
         "Fluoroquinolones" = "Florokinolonlar", "Third-generation cephalosporins" = "3. kuşak sefalosporinler",
         "Ceftazidime" = "Seftazidim", "PiperacillinTazobactam" = "Piperasilin-tazobaktam", "Meticillin (MRSA)" = "Metisilin (MRSA)",
         "High-level gentamicin" = "Yüksek düzey gentamisin", "Vancomycin" = "Vankomisin", "Macrolides" = "Makrolidler",
         "Penicillins" = "Penisilinler")
sinif <- c(etkilenen = "Etkilenen", kismen_etkilenen = "Kısmen", etkilenmeyen = "Etkilenmeyen")
ulke <- c(AUT = "Avusturya", BEL = "Belçika", BGR = "Bulgaristan", HRV = "Hırvatistan", CYP = "Kıbrıs", CZE = "Çekya",
          DNK = "Danimarka", EST = "Estonya", FIN = "Finlandiya", FRA = "Fransa", DEU = "Almanya", GRC = "Yunanistan",
          HUN = "Macaristan", IRL = "İrlanda", ITA = "İtalya", LVA = "Letonya", LTU = "Litvanya", LUX = "Lüksemburg",
          MLT = "Malta", NLD = "Hollanda", POL = "Polonya", PRT = "Portekiz", ROU = "Romanya", SVK = "Slovakya",
          SVN = "Slovenya", ESP = "İspanya", SWE = "İsveç", ISL = "İzlanda", LIE = "Lihtenştayn", NOR = "Norveç",
          GBR = "Birleşik Krallık")
ev <- function(x) fifelse(as.logical(x), "\\checkmark", "")
yl <- function(x) { x <- as.character(x); fifelse(is.na(x) | !nzchar(x), "--", gsub(",", ", ", x)) }

# T1 · Liste 1, ana analiz sınıfı (L2A birincil) ve yıllar
l1o <- r("01_standart_etkilenen_gruplar.csv")
t1 <- l1o[, .(Patojen = pat[patojen], `İlaç grubu` = grp[grup], `Ana sınıf (2019--2020)` = sinif[birincil_L2A_sinif],
              `2019 doz tablosu` = ev(doz_tablosu_2019),
              `Etkilenen yıllar 2015--2018` = yl(etkilenen_yillar_2015_2018),
              `Etkilenen yıllar 2019--2025` = yl(etkilenen_yillar_2019_2025))]
yaz(t1, "t1_l1_birincil", "Liste 1: 26 ATLAS grubunun standart değişikliği sınıfı", "l1_birincil", "llcccl", TRUE)

# T2 · Liste 1, yıllara göre sınıf sayıları
l1y <- r("01_standart_etkilenen_gruplar_yillik.csv")
t2 <- l1y[, .(Etkilenen = sum(sinif_L1A == "etkilenen"), `Kısmen` = sum(sinif_L1A == "kismen_etkilenen"),
              Etkilenmeyen = sum(sinif_L1A == "etkilenmeyen"), `Doz tablosu işareti` = sum(doz_tablosu_degisti),
              `Yalnız endikasyon` = sum(mic_yalniz_endikasyon & !mic_genel)), by = .(`Yıl` = yil)]
yaz(t2, "t2_l1_yillik", "Liste 1: yıllara göre sınıf sayıları (26 grup)", "l1_yillik", "rrrrrr")

# T3 · Liste 2, geçiş adayları
l2 <- r("02_eucast_gecis_yillari.csv")[aday_A_5puan | aday_B_buyuk_sicrama | aday_C_100e_ulasma]
t3 <- l2[order(iso3, yil), .(`Ülke` = ulke[iso3], `Yıl` = yil, `Önceki \\%` = onceki_eucast, `Yeni \\%` = eucast_yuzde,
                             `Aday A` = ev(aday_A_5puan), `Aday B` = ev(aday_B_buyuk_sicrama), `Aday C` = ev(aday_C_100e_ulasma),
                             `2019 bileşim` = ev(bilesim_olayi_2019))]
yaz(t3, "t3_l2_gecis", "Liste 2: EUCAST kullanan laboratuvar payının sıçradığı ülke--yıllar ve üç aday kural", "l2_gecis", "lrrrcccc", TRUE)

# T4 · Liste 3, Cassini
l3 <- r("03_hastane_baglantisi_sinifi.csv")
kt <- c(olcumden_tahmin = "Ölçümden tahmin", varsayim = "Varsayım", turetilmis_olcum_ve_varsayim = "Ortalama (ölçüm + varsayım)")
hs <- c(hastane_kaynakli = "Hastane", toplum_agirlikli = "Toplum", siniflanmamis = "--")
t4 <- l3[, .(Patojen = pat[patojen], `İlaç grubu` = grp[grup], `Doğrudan \\%` = sy(hai_yuzde_dogrudan),
             `Vaka-ağırlıklı \\%` = sy(hai_yuzde_vaka_agirlikli, 1), `Kanıt türü` = kt[kanit_turu],
             `Sınıf (birincil)` = hs[sinif_birincil], `Yalnız doğrudan` = hs[sinif_yalniz_dogrudan])]
yaz(t4, "t4_l3_cassini", "Liste 3: hastane bağlantısı sınıfı (Cassini ve ark. 2019)", "l3_cassini", "llrrlll", TRUE)

# T5 · Liste 4, COVID yükü özeti
a <- r("04a_covid_yuku_eurostat.csv"); b <- r("04b_covid_yuku_ecdc_icu.csv"); cc <- r("04c_covid_yuku_dso_glass.csv")
t5 <- rbindlist(list(
  a[, .(`Gösterge` = "Eurostat aşırı ölüm (ATLAS, birincil)", `Yıl` = yil, `Ülke` = .N, Tam = sum(durum == "tam"),
        `Kısmi` = 0L, Bilinmiyor = sum(durum == "bilinmiyor"), Medyan = sy(median(eurostat_asiri_olum_yuzde_ort, na.rm = TRUE), 1),
        `Aralık` = paste0(sy(min(eurostat_asiri_olum_yuzde_ort, na.rm = TRUE), 1), " / ", sy(max(eurostat_asiri_olum_yuzde_ort, na.rm = TRUE), 1))), by = yil][, yil := NULL],
  b[, .(`Gösterge` = "ECDC yoğun bakım yatışı (ATLAS, duyarlılık)", `Yıl` = yil, `Ülke` = .N, Tam = sum(durum == "tam"),
        `Kısmi` = sum(durum == "kismi_yil"), Bilinmiyor = sum(durum == "bilinmiyor"),
        Medyan = sy(median(ecdc_icu_100k_yillik_toplam[durum == "tam"], na.rm = TRUE), 1),
        `Aralık` = paste0(sy(min(ecdc_icu_100k_yillik_toplam[durum == "tam"], na.rm = TRUE), 1), " / ", sy(max(ecdc_icu_100k_yillik_toplam[durum == "tam"], na.rm = TRUE), 1))), by = yil][, yil := NULL],
  cc[, .(`Gösterge` = "DSÖ P-skoru (GLASS tekrarı)", `Yıl` = yil, `Ülke` = .N, Tam = sum(durum == "tam"),
         `Kısmi` = 0L, Bilinmiyor = sum(durum == "bilinmiyor"), Medyan = sy(median(dso_p_skoru_yuzde, na.rm = TRUE), 1),
         `Aralık` = paste0(sy(min(dso_p_skoru_yuzde, na.rm = TRUE), 1), " / ", sy(max(dso_p_skoru_yuzde, na.rm = TRUE), 1))), by = yil][, yil := NULL]))
yaz(t5, "t5_l4_covid", "Liste 4: ülke--yıl COVID yükü göstergelerinin kapsamı ve dağılımı", "l4_covid", "lrrrrrrl", TRUE)

# T6 · Liste 5, metaveri değişkenleri
m <- r("05_metaveri_ecdc.csv")
ad6 <- c(nufus_kapsami_yuzde = "Nüfus kapsamı (\\%)", temsiliyet_cografi = "Coğrafi temsiliyet", temsiliyet_hastane = "Hastane temsiliyeti",
         temsiliyet_izolat = "İzolat temsiliyeti", kan_kulturu_1000_hasta_gunu = "Kan kültürü seti / 1.000 hasta-günü",
         eucast_yuzde = "EUCAST kullanan laboratuvar (\\%)", eqa_yuzde = "Dış kalite değerlendirmesine katılım (\\%)",
         lab_sayisi_escherichia_coli = "Laboratuvar sayısı, \\emph{E. coli}", lab_sayisi_klebsiella_pneumoniae = "Laboratuvar sayısı, \\emph{K. pneumoniae}",
         lab_sayisi_pseudomonas_aeruginosa = "Laboratuvar sayısı, \\emph{P. aeruginosa}", lab_sayisi_acinetobacter_spp = "Laboratuvar sayısı, \\emph{Acinetobacter}",
         lab_sayisi_staphylococcus_aureus = "Laboratuvar sayısı, \\emph{S. aureus}", lab_sayisi_streptococcus_pneumoniae = "Laboratuvar sayısı, \\emph{S. pneumoniae}",
         lab_sayisi_enterococcus_faecalis = "Laboratuvar sayısı, \\emph{E. faecalis}", lab_sayisi_enterococcus_faecium = "Laboratuvar sayısı, \\emph{E. faecium}")
t6 <- m[, .(Satır = .N, `Değer var` = sum(deger != "bilinmiyor"), Bilinmiyor = sum(deger == "bilinmiyor")), by = degisken]
t6 <- t6[match(names(ad6), degisken)][, .(`Değişken` = ad6[degisken], `Satır`, `Değer var`, Bilinmiyor)]
yaz(t6, "t6_l5_metaveri", "Liste 5: ECDC metaverisi, değişken başına satır sayısı (31 ülke, 2015--2025)", "l5_metaveri", "lrrr", TRUE)

# T7 · Bağımsız ikinci çıkarım
oz <- function(f, kol = "sonuc") { x <- r(f); c(n = nrow(x), ayni = sum(x[[kol]] == "ayni"), farkli = sum(x[[kol]] != "ayni")) }
t7 <- rbindlist(lapply(list(
  list("Liste 5 · ECDC metaverisi", "90a_denetim_metaveri_iki_yontem.csv", "PDF'i sözcük koordinatı yerine satır düzeniyle okuma"),
  list("Liste 4a · Eurostat", "90b_denetim_eurostat_iki_yontem.csv", "Ayrı ayrıştırma ve uzun biçime çevirme"),
  list("Liste 4b · ECDC yoğun bakım", "90c_denetim_ecdc_icu_iki_yontem.csv", "R tabanıyla ayrı toplama"),
  list("Liste 4c · DSÖ P-skoru", "90d_denetim_dso_iki_yol.csv", "Pay: (tüm ölüm $-$ beklenen) ile"),
  list("Liste 1 · EUCAST", "90e_denetim_eucast_capraz.csv", "Organizma sekmelerini ayrı okuyup yıldan yıla sayısal değişim")),
  function(z) { o <- oz(z[[2]]); data.table(Liste = z[[1]], `İkinci yöntem` = z[[3]], `Karşılaştırılan` = sy(o[["n"]]),
                                            Aynı = sy(o[["ayni"]]), Fark = sy(o[["farkli"]])) }))
yaz(t7, "t7_iki_yontem", "Bağımsız ikinci çıkarım: iki yöntemin karşılaştırılması", "iki_yontem", "llrrr", TRUE)

# T8 · Elle denetim
e <- r("92_elle_denetim_sonuclari.csv")
e[, sonuc := c(dogru = "Doğru", dogru_kural_yorumu_gerekli = "Doğru, kural yorumu gerekti",
               yanlis_alarm_ikinci_yontem = "İkinci yöntemin yanlış alarmı", gercek_hata_duzeltildi = "Gerçek hata (düzeltildi)")[elle_sonuc]]
ln <- c("Liste 1 (01a)" = "Grup--ilaç eşlemesi", "Liste 1 (yillik)" = "Liste 1, yıllık sınıflar", "Liste 1 (01b)" = "Liste 1, EUCAST değişiklik satırları",
        "Liste 1 (capraz)" = "Liste 1, iki bölümün ayrıştığı satırlar", "Liste 3 (Cassini)" = "Liste 3, Cassini", "Liste 5 (metaveri)" = "Liste 5, metaveri (aynı çıkanlar)",
        "Liste 2 (gecis)" = "Liste 2, geçiş adayları", "Liste 4a (Eurostat)" = "Liste 4a, Eurostat", "Liste 4b (ECDC ICU)" = "Liste 4b, ECDC yoğun bakım",
        "Liste 4c (DSO)" = "Liste 4c, DSÖ")
t8 <- dcast(e[, .N, by = .(liste, sonuc)], liste ~ sonuc, value.var = "N", fill = 0L)
for (k in c("Doğru", "Doğru, kural yorumu gerekti", "İkinci yöntemin yanlış alarmı", "Gerçek hata (düzeltildi)")) if (!k %in% names(t8)) t8[, (k) := 0L]
t8 <- t8[match(names(ln), liste)][, .(Liste = ln[liste], Satır = `Doğru` + `Doğru, kural yorumu gerekti` + `İkinci yöntemin yanlış alarmı` + `Gerçek hata (düzeltildi)`,
                                      `Doğru`, `Kural yorumu` = `Doğru, kural yorumu gerekti`, `Yanlış alarm` = `İkinci yöntemin yanlış alarmı`,
                                      `Gerçek hata` = `Gerçek hata (düzeltildi)`)]
t8 <- rbind(t8, t8[, .(Liste = "\\textbf{Toplam}", Satır = sum(Satır), `Doğru` = sum(`Doğru`), `Kural yorumu` = sum(`Kural yorumu`),
                       `Yanlış alarm` = sum(`Yanlış alarm`), `Gerçek hata` = sum(`Gerçek hata`))])
yaz(t8, "t8_elle", "Elle denetim: kaynağıyla tek tek karşılaştırılan satırlar", "elle", "lrrrrr", TRUE)

cat("Tablolar yazıldı:", cikti, "\n")
