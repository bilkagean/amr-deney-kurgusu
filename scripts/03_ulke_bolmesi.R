# 03_ulke_bolmesi.R
# Adım 3 (DENEY-KURGUSU.md; karar belgesi notlar/10-adim3-ulke-bolmesi.md, Bölüm 9–10):
# ATLAS ülkelerinin keşif ve doğrulama gruplarına tabakalı kurayla ayrılması.
#
# Kararlar (09.12.2026):
#   1. Lihtenştayn bölme dışı (veri yalnız 2022–2025). Birleşik Krallık doğrudan keşfe (2020 sonrası veri yok). 30 ülke, 15 / 15.
#   2. Büyüklük: ülkenin 2005–2016 toplam test edilen izolat sayısı (N; bütün tekil gruplar toplamı).
#   3. Bölge: başkent boylamına göre batıdan doğuya sıralanıp 10'arlı üç gruba kesilir (Batı, Orta, Doğu).
#   4. Her bölge büyüklüğe göre ikiye (5 büyük, 5 küçük): 6 tabaka × 5 ülke. Kurayla seçilen 3 tabakada 3 keşif + 2 doğrulama,
#      öbür 3 tabakada 2 keşif + 3 doğrulama. Toplam 15 / 15.
#   5. Görülmüş ülkeler için ek kural yok (saf kura).
#   6. Tohum 20261208; R varsayılan üreteci (Mersenne-Twister, Inversion, Rejection); kura bir kez çekilir.
#   8. Çıktılar output/03_bolme/.
#
# KÖRLÜK: yalnız iso3, yil, N (atlas_hucre.csv) ve iso3, yil_sayisi (atlas_seri.csv) okunur. R, I, S, %R okunmaz.
# TEK SEFERLİK: output/03_bolme/k1_bolme.csv varsa betik çalışmayı reddeder (yeni kura çekilmez).
# Kullanım (proje kökünden): Rscript scripts/03_ulke_bolmesi.R

TOHUM <- 20261208
RNGkind(kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
set.seed(TOHUM)
suppressPackageStartupMessages({ library(data.table); library(digest) })

kok    <- getwd()
ham    <- file.path(kok, "data", "raw")
turet  <- file.path(kok, "data", "derived")
cikti  <- file.path(kok, "output", "03_bolme")
bolme_dosyasi <- file.path(cikti, "k1_bolme.csv")
if (file.exists(bolme_dosyasi)) stop("Bölme zaten yapılmış: ", bolme_dosyasi, " — kura yeniden çekilmez.")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

# ---- A. SHA-256 kontrolleri (ham ve türetilmiş) ------------------------------------
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_kontrol(file.path(ham, "SHA256SUMS.txt"), ham)
sha_kontrol(file.path(turet, "SHA256SUMS_atlas.txt"), turet)

# ---- B. Yalnız yapısal sütunlar ---------------------------------------------------------
h <- fread(file.path(turet, "atlas_hucre.csv"), select = c("iso3", "yil", "N"))
s <- fread(file.path(turet, "atlas_seri.csv"),  select = c("iso3", "yil_sayisi"))

# ---- C. Evren (Karar 1) ---------------------------------------------------------------
bolme_disi <- data.table(iso3 = "LIE", neden = "Veri yalnız 2022–2025; eğitim döneminde yok (Karar 1)")
zorunlu    <- data.table(iso3 = "GBR", yari = "kesif", neden = "2020 sonrası ATLAS'ta veri yok (Karar 1)")
tum_ulkeler <- sort(unique(h$iso3))
if (length(tum_ulkeler) != 31L) stop("ATLAS'ta 31 ülke bekleniyordu: ", length(tum_ulkeler))
evren <- setdiff(tum_ulkeler, bolme_disi$iso3)
if (length(evren) != 30L) stop("Bölme evreni 30 ülke değil")

# ---- D. Bölge (Karar 3): başkent boylamı, batıdan doğuya, 10'arlı üç grup ---------------
# Başkent koordinatları (derece, doğu +). Veriden bağımsız; kesim noktalarındaki boşluklar geniş (aşağıda denetlenir).
baskent <- data.table(
  iso3   = c("ISL","PRT","IRL","ESP","GBR","FRA","BEL","NLD","LUX","NOR",
             "ITA","DNK","DEU","CZE","SVN","MLT","HRV","AUT","SVK","SWE",
             "HUN","POL","BGR","GRC","LVA","EST","FIN","LTU","ROU","CYP"),
  ulke   = c("İzlanda","Portekiz","İrlanda","İspanya","Birleşik Krallık","Fransa","Belçika","Hollanda","Lüksemburg","Norveç",
             "İtalya","Danimarka","Almanya","Çekya","Slovenya","Malta","Hırvatistan","Avusturya","Slovakya","İsveç",
             "Macaristan","Polonya","Bulgaristan","Yunanistan","Letonya","Estonya","Finlandiya","Litvanya","Romanya","Kıbrıs"),
  baskent = c("Reykjavík","Lizbon","Dublin","Madrid","Londra","Paris","Brüksel","Amsterdam","Lüksemburg","Oslo",
              "Roma","Kopenhag","Berlin","Prag","Ljubljana","Valletta","Zagreb","Viyana","Bratislava","Stockholm",
              "Budapeşte","Varşova","Sofya","Atina","Riga","Tallinn","Helsinki","Vilnius","Bükreş","Lefkoşa"),
  boylam = c(-21.94, -9.14, -6.26, -3.70, -0.13, 2.35, 4.35, 4.90, 6.13, 10.75,
             12.50, 12.57, 13.40, 14.42, 14.51, 14.51, 15.98, 16.37, 17.11, 18.07,
             19.04, 21.01, 23.32, 23.73, 24.11, 24.75, 24.94, 25.28, 26.10, 33.38))
if (!setequal(baskent$iso3, evren)) stop("Başkent tablosu bölme evreniyle aynı değil")
setorder(baskent, boylam, iso3)
baskent[, sira := .I]
baskent[, bolge := fifelse(sira <= 10, "Batı", fifelse(sira <= 20, "Orta", "Doğu"))]
bosluk <- c(baskent$boylam[11] - baskent$boylam[10], baskent$boylam[21] - baskent$boylam[20])
if (any(bosluk < 0.5)) stop("Bölge kesim noktasında boylam boşluğu 0,5°'den dar; kural yeniden ele alınmalı")

# ---- E. Büyüklük (Karar 2) ve tabakalar (Karar 4) -------------------------------------
n_egitim <- h[yil >= 2005 & yil <= 2016 & !is.na(N), .(N_egitim_2005_2016 = sum(N)), by = iso3]
u <- merge(baskent, n_egitim, by = "iso3", all.x = TRUE)
if (anyNA(u$N_egitim_2005_2016) || any(u$N_egitim_2005_2016 <= 0)) stop("Bir ülkenin 2005–2016 N toplamı yok")
setorder(u, bolge, -N_egitim_2005_2016, iso3)
u[, bolge_ici_sira := seq_len(.N), by = bolge]
u[, buyukluk := fifelse(bolge_ici_sira <= 5, "büyük", "küçük")]
u[, tabaka := paste(bolge, buyukluk)]
tabaka_sirasi <- c("Batı büyük", "Batı küçük", "Orta büyük", "Orta küçük", "Doğu büyük", "Doğu küçük")
if (!all(u[, .N, by = tabaka]$N == 5L) || !setequal(unique(u$tabaka), tabaka_sirasi)) stop("Tabakalar 6 × 5 değil")

# ---- F. Kura (Karar 4, 5, 6) ----------------------------------------------------------
# Rastgele sayı çağrılarının sırası sabittir:
#   1) 6 tabakadan hangi 3'ünün 3 keşif yeri alacağı: sample.int(6, 3), tabakalar tabaka_sirasi düzeninde.
#   2) Her tabakada, tabaka_sirasi düzeninde, zorunlu olmayan ülkeler iso3 alfabetik sırasında dizilir ve
#      kalan keşif yerleri sample.int(aday sayısı, kalan yer) ile seçilir. Seçilmeyenler doğrulamaya gider.
bolme_cek <- function(u, tohum) {
  set.seed(tohum)
  uc_kesif <- tabaka_sirasi[sort(sample.int(6L, 3L))]
  sonuc <- copy(u)
  sonuc[, `:=`(yari = NA_character_, atama = NA_character_)]
  sonuc[iso3 %in% zorunlu$iso3, `:=`(yari = "kesif", atama = paste("zorunlu:", zorunlu$neden[match(iso3, zorunlu$iso3)]))]
  for (t in tabaka_sirasi) {
    kesif_yeri <- if (t %in% uc_kesif) 3L else 2L
    kalan <- kesif_yeri - sonuc[tabaka == t & yari %in% "kesif", .N]
    adaylar <- sort(sonuc[tabaka == t & is.na(yari), iso3])
    secilen <- adaylar[sample.int(length(adaylar), kalan)]
    sonuc[tabaka == t & iso3 %in% secilen, `:=`(yari = "kesif", atama = "kura")]
    sonuc[tabaka == t & is.na(yari), `:=`(yari = "dogrulama", atama = "kura")]
  }
  sonuc[, uc_kesifli_tabaka := tabaka %in% uc_kesif]
  sonuc[]
}
bolme <- bolme_cek(u, TOHUM)

# Denetimler
if (bolme[yari == "kesif", .N] != 15L || bolme[yari == "dogrulama", .N] != 15L) stop("Gruplar 15 / 15 değil")
if (bolme[iso3 == "GBR", yari] != "kesif") stop("Birleşik Krallık keşifte değil")
# Yeniden üretilebilirlik: aynı tohum aynı sonucu vermeli (yeni kura değildir; yalnız denetim)
if (!identical(bolme_cek(u, TOHUM)[order(iso3), yari], bolme[order(iso3), yari])) stop("Kura yeniden üretilemedi")

# ---- G. Denge raporu (yalnız yapısal) --------------------------------------------------
seri_ozet <- s[, .(seri_sayisi = .N, seri_uzunlugu_medyan = as.numeric(median(yil_sayisi))), by = iso3]
bolme <- merge(bolme, seri_ozet, by = "iso3", all.x = TRUE)
denge <- bolme[, .(ulke = .N, N_egitim_toplam = sum(N_egitim_2005_2016), N_egitim_medyan = as.numeric(median(N_egitim_2005_2016)),
                   seri_toplam = sum(seri_sayisi), seri_uzunlugu_medyan = as.numeric(median(seri_uzunlugu_medyan))), by = yari]
denge_tabaka <- dcast(bolme[, .N, by = .(tabaka, yari)], tabaka ~ yari, value.var = "N", fill = 0)

# ---- H. Çıktılar -----------------------------------------------------------------------
cikti_tablo <- rbind(
  bolme[order(match(tabaka, tabaka_sirasi), -N_egitim_2005_2016),
        .(iso3, ulke, baskent, boylam, bolge, N_egitim_2005_2016, buyukluk, tabaka, uc_kesifli_tabaka, yari, atama)],
  data.table(iso3 = "LIE", ulke = "Lihtenştayn", baskent = "Vaduz", boylam = 9.52, bolge = NA_character_,
             N_egitim_2005_2016 = NA_real_, buyukluk = NA_character_, tabaka = NA_character_, uc_kesifli_tabaka = NA,
             yari = "bolme_disi", atama = paste("bölme dışı:", bolme_disi$neden)))
fwrite(cikti_tablo,  bolme_dosyasi)
fwrite(denge,        file.path(cikti, "02_denge_yari.csv"))
fwrite(denge_tabaka, file.path(cikti, "03_denge_tabaka.csv"))
sha_bolme <- digest(file = bolme_dosyasi, algo = "sha256")
writeLines(paste0(sha_bolme, "  k1_bolme.csv"), file.path(cikti, "SHA256SUMS_bolme.txt"))

satir <- function(d) paste0("| ", apply(d, 1, paste, collapse = " | "), " |")
belge <- c(
  "# Ülke bölmesi (keşif / doğrulama) · mühürlü kayıt",
  "",
  paste0("Tarih: ", format(Sys.time(), "%Y-%m-%d %H:%M"), " · Betik: `scripts/03_ulke_bolmesi.R` · Tohum: ", TOHUM,
         " · Üreteç: ", paste(RNGkind(), collapse = ", "), " · ", R.version.string),
  paste0("Bölme dosyası: `output/03_bolme/k1_bolme.csv` · SHA-256: `", sha_bolme, "`"),
  "",
  "Kararlar: `notlar/10-adim3-ulke-bolmesi.md`, Bölüm 9–10. Girdi yalnız yapısaldı (ülke, yıl, N, seri uzunluğu); direnç değerleri okunmadı.",
  "",
  "## Algoritma",
  "1. Evren: ATLAS'ın 31 ülkesinden Lihtenştayn çıkarıldı (30 ülke). Birleşik Krallık zorunlu olarak keşfe.",
  "2. Bölge: başkent boylamına göre batıdan doğuya sıralanıp 10'arlı üç grup (Batı, Orta, Doğu).",
  "3. Büyüklük: 2005–2016 toplam N; her bölgede ilk 5 'büyük', son 5 'küçük'. 6 tabaka × 5 ülke.",
  "4. Kura: `set.seed(20261208)`; önce `sample.int(6, 3)` ile 3 keşif yeri alacak 3 tabaka seçildi; sonra her tabakada (sıra: Batı büyük, Batı küçük, Orta büyük, Orta küçük, Doğu büyük, Doğu küçük) zorunlu olmayan ülkeler alfabetik dizilip kalan keşif yerleri `sample.int` ile dolduruldu.",
  "5. Aynı tohumla yeniden çalıştırma aynı sonucu verdi (denetim). Kura bir kez çekildi.",
  "",
  "## Sonuç",
  "| ISO3 | Ülke | Bölge | Tabaka | Grup | Atama |",
  "|---|---|---|---|---|---|",
  satir(cikti_tablo[, .(iso3, ulke, fifelse(is.na(bolge), "—", bolge), fifelse(is.na(tabaka), "—", tabaka),
                        c(kesif = "keşif", dogrulama = "doğrulama", bolme_disi = "bölme dışı")[yari], atama)]),
  "",
  "## Denge (yalnız yapısal)",
  "| Grup | Ülke | 2005–2016 N toplamı | N medyanı | Seri sayısı | Seri uzunluğu medyanı |",
  "|---|---|---|---|---|---|",
  satir(denge[, .(yari, ulke, N_egitim_toplam, N_egitim_medyan, seri_toplam, seri_uzunlugu_medyan)]),
  "",
  "## Bundan sonraki kurallar",
  "- Doğrulama grubunun direnç değerlerine (R, I, S, %R) temel model (7. adım) ve benzetim (8. adım) bitmeden dokunulmaz.",
  "- 4. adımın direnç özetleri yalnız keşif grubundan ve eğitim döneminden çıkarılır; yapısal özetler bütün ülkelerden.",
  "- Ek 1'de görülen iki ilaç–bakteri çifti (P. aeruginosa piperasilin-tazobaktam, E. coli aminoglikozitler) H1'in doğrulamasında kullanılmaz (Rehber 02, H1 öngörü 3).",
  "- Güç yetmezse: önce eğitim 2000'den başlatılır; yetmezse keşiften doğrulamaya ülke aktarılır (sapma; kuralı ön kayıtta).")
writeLines(belge, file.path(cikti, "k1_bolme.md"))
writeLines(c(paste("Tohum:", TOHUM), paste("RNGkind:", paste(RNGkind(), collapse = ", ")),
             paste("Tarih:", format(Sys.time(), "%Y-%m-%d %H:%M")), capture.output(sessionInfo())),
           file.path(cikti, "99_oturum.txt"))

print(cikti_tablo[, .(iso3, ulke, bolge, tabaka, yari, atama)], nrows = 40)
print(denge); print(denge_tabaka)
cat("SHA-256 k1_bolme.csv:", sha_bolme, "\n")
