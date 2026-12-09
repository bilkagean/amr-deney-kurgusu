# 06a2_dis_liste_denetimi.R
# 6. adım, 6a denetimi (notlar/18 madde 1 üzerine; kullanıcı onayıyla, 09.12.2026).
#
# scripts/06a_dis_listeler.R'nin çıkardığı beş dış listeyi iki yolla denetler:
#   1. BAĞIMSIZ İKİNCİ ÇIKARIM (sayısal listeler). Aynı kaynak dosyalar, 06a'nın hiçbir fonksiyonu
#      kullanılmadan, farklı bir okuma yöntemiyle yeniden okunur ve iki sonuç satır satır otomatik
#      karşılaştırılır:
#        A  Liste 5 ve Liste 2 (ECDC metaverisi): 06a PDF'i sözcük koordinatlarıyla (pdftotext -tsv) okur;
#           burada satır düzeniyle (pdftotext -layout) ve karakter sütunu konumlarıyla okunur.
#        B  Liste 4a (Eurostat): ayrı ayrıştırma ve uzun biçime çevirme.
#        C  Liste 4b (ECDC yoğun bakım): R tabanı (base) ile ayrı toplama.
#        D  Liste 4c (DSÖ): P-skoru ikinci yoldan, "acm.mean - expected.mean" ile hesaplanır
#           (06a "excess.mean" sütununu kullanır).
#        E  Liste 1 (EUCAST): "Changes" sayfasından çıkan MIC değişikliği, organizma sekmelerindeki
#           sayısal kırılma noktalarının yıldan yıla değişimiyle çapraz denetlenir. Bu tam bağımsız
#           değildir (sayısal tablo 06a'nın 01c çıktısıdır) ama aynı EUCAST dosyasının iki ayrı
#           bölümünü karşılaştırır.
#   2. TOHUMLU ÖRNEKLEM İLE ELLE KARŞILAŞTIRMA (metinden sınıflama gerektiren listeler ve
#      iki yöntemin ayrıştığı satırlar). Betik yalnız hangi satırların elle bakılacağını seçer ve
#      boş bir denetim formu yazar (91_elle_denetim_listesi.csv). Elle karşılaştırmanın sonucu
#      ayrı bir dosyaya (92_elle_denetim_sonuclari.csv) kaynağa bakılarak elle yazılır.
#      Küçük listeler tamamen, büyük listeler örneklemle denetlenir:
#        01a grup-ilaç eşlemesi (26) ve Liste 3 Cassini (26): tamamı
#        Liste 1 yıllık sınıf: "etkilenen" tamamı; "kısmen etkilenen" 20; "etkilenmeyen" 20
#        01b EUCAST değişiklik satırları: 40
#        Liste 5 metaverisi: iki yöntemin ayrıştığı ya da yalnız birinde çıkan bütün satırlar + aynı çıkan 30
#        Liste 2 geçiş adayları: aday kurallardan en az birinin işaretlediği bütün ülke-yıllar
#        Liste 4a, 4b, 4c: her birinden 5 satır (ikinci çıkarım aynı dosyayı okuduğu için kaynağa bakış)
#      Örneklem boyutu notu: 40 satırda hiç hata bulunmazsa hata oranının %95 üst sınırı yaklaşık 3/40 = %7,5'tir
#      ("üçler kuralı"); 20 satırda yaklaşık %15.
#
# KÖRLÜK: A bölümünde yalnız 06a'nın okuduğu metaveri sayfaları açılır; her sayfada direnç/antibiyotik terimi
#   aranır, bulunursa betik durur. Tablo 3'te yalnız "Lab" sütunlarının değerleri tutulur; izolat sayısı ve
#   yoğun bakım yüzdesi sütunları satır düzeninde aynı satırda bulunduğu için bellekte bir an görünür ama
#   hiçbir değişkene atanmaz ve yazılmaz (06a ile aynı ilke). Direnç tablolarının sayfaları açılmaz.
#   GLASS'tan hiçbir dosya okunmaz (Liste 4c'nin ülke listesi 06a çıktısından alınır).
#
# Hiçbir hipotez testi yapılmaz; hiçbir direnç verisi okunmaz.
# Kullanım (proje kökünden, 06a'dan sonra): Rscript scripts/06a2_dis_liste_denetimi.R

TOHUM <- 20261210L
set.seed(TOHUM)
suppressPackageStartupMessages({
  library(data.table)
  library(readxl)
  library(digest)
})

kok   <- getwd()
dis   <- file.path(kok, "data", "external")
turet <- file.path(dis, "turetilmis")

pdf_bin <- Sys.which("pdftotext")
if (!nzchar(pdf_bin) && file.exists("/opt/homebrew/bin/pdftotext")) pdf_bin <- "/opt/homebrew/bin/pdftotext"
if (!nzchar(pdf_bin)) stop("pdftotext bulunamadı.")

# ---- 0. SHA-256 denetimleri -----------------------------------------------------------------------
sha_denetle <- function(liste, klasor) {
  for (s in readLines(liste, warn = FALSE)) {
    if (!nzchar(trimws(s))) next
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_denetle(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
sha_denetle(file.path(dis, "SHA256SUMS_external.txt"), dis)
sha_denetle(file.path(turet, "SHA256SUMS_turetilmis.txt"), turet)

oku <- function(f) fread(file.path(turet, f), encoding = "UTF-8", colClasses = "character")

# ==================================================================================================
# A. LİSTE 5 VE LİSTE 2 · ECDC METAVERİSİ · İKİNCİ ÇIKARIM (pdftotext -layout)
# ==================================================================================================
yasak2 <- paste0("(?i)(resistant|susceptib|carbapenem|quinolone|cephalosporin|aminoglycoside|\\bmrsa\\b|",
                 "vancomycin|penicillin|macrolide|ceftazidime|piperacillin|oxacillin|cefoxitin|gentamicin|",
                 "ampicillin|amoxicillin|imipenem|meropenem|ciprofloxacin)")

# Ülke adı -> ISO3 (bu betikte ayrıca yazıldı)
ulke2 <- c(Austria = "AUT", Belgium = "BEL", Bulgaria = "BGR", Croatia = "HRV", Cyprus = "CYP",
           Czechia = "CZE", Denmark = "DNK", Estonia = "EST", Finland = "FIN", France = "FRA",
           Germany = "DEU", Greece = "GRC", Hungary = "HUN", Iceland = "ISL", Ireland = "IRL",
           Italy = "ITA", Latvia = "LVA", Lithuania = "LTU", Luxembourg = "LUX", Malta = "MLT",
           Netherlands = "NLD", Norway = "NOR", Poland = "POL", Portugal = "PRT", Romania = "ROU",
           Slovakia = "SVK", Slovenia = "SVN", Spain = "ESP", Sweden = "SWE", Liechtenstein = "LIE",
           `United Kingdom` = "GBR")

# Raporlar ve sayfalar: 06a ile aynı sayfa belirtimi (körlük gereği başka sayfa açılmaz)
rap2 <- list(
  list(kod = "B1", onc = 1L, dosya = "ecdc/Country_summaries-AER-EARS-Net_2019.pdf", sayfalar = seq(1L, 59L, 2L), yillar = 2015:2019),
  list(kod = "B2", onc = 2L, dosya = "ecdc/AER_EARS-Net_2020_country-summaries.pdf", sayfalar = seq(1L, 57L, 2L), yillar = 2016:2020),
  list(kod = "B3", onc = 3L, dosya = "ecdc/antimicrobial-resistance-annual-epidemiological-report-country-summaries-2024-data.pdf", sayfalar = seq(1L, 146L, 5L), yillar = 2020:2024),
  list(kod = "B4", onc = 4L, dosya = "ecdc/EARS-Net-AER-All-Countries-2026.pdf", sayfalar = seq(1L, 146L, 5L), yillar = 2021:2025)
)

# Bir satırdaki sözcükler ve karakter konumları
sozcukler <- function(satir) {
  m <- gregexpr("\\S+", satir)[[1L]]
  if (m[1L] == -1L) return(data.table(t = character(), bas = integer(), son = integer()))
  data.table(t = regmatches(satir, list(m))[[1L]], bas = as.integer(m),
             son = as.integer(m) + attr(m, "match.length") - 1L)
}
deger_mi <- function(t) grepl("^([0-9][0-9.,]*[*a-d]?|Unknown\\*?|ND|NA|High|Medium|Low|-|–)$", t) |
  grepl("^(High|Medium|Low|Unknown)[*a-d]?$", t)
dipnot_harfi <- function(t) grepl("^[a-d*]$", t)

# Değer bölgesindeki sözcükleri en yakın yıl sütununa ata (en çok `tol` karakter uzaklık)
# Düzeltme (ilk çalıştırma sonrası): satır düzeninde bitişik sütunlar kayabiliyor (ör. "Medium Medium").
# Değer bölgesinde tam yıl sayısı kadar sözcük varsa sırayla atanır; yoksa en yakın yıl sütununa.
yillara_ata <- function(satir, merkez, x0, tol = 9) {
  satir <- gsub("(Low|Medium|High)\\s*[-–]\\s*(Low|Medium|High)", "\\1-\\2", satir)
  w <- sozcukler(satir)[bas >= x0 & !dipnot_harfi(t)]
  out <- rep(NA_character_, length(merkez))
  if (nrow(w) == 0L) return(out)
  if (nrow(w) == length(merkez)) return(w$t)
  w[, mk := (bas + son) / 2]
  for (i in seq_len(nrow(w))) {
    d <- abs(merkez - w$mk[i]); k <- which.min(d)
    if (d[k] <= tol) out[k] <- if (is.na(out[k])) w$t[i] else paste(out[k], w$t[i])
  }
  out
}

std2 <- function(x, tip) {
  if (is.na(x)) return(NA_character_)
  x <- gsub("\\s*[-–]\\s*", "-", trimws(x))
  x <- sub("\\*+$", "", x)
  if (grepl("^[0-9]", x)) x <- sub("[a-d]$", "", x)
  if (grepl("^(Unknown|High|Medium|Low)[a-d]$", x)) x <- sub("[a-d]$", "", x)
  if (tolower(x) %in% c("unknown", "nd", "na", "-", "n/a")) return("bilinmiyor")
  if (tip == "sayi") {
    v <- suppressWarnings(as.numeric(gsub(",", ".", gsub(" ", "", x), fixed = TRUE)))
    return(if (is.na(v)) paste0("OKUNAMADI:", x) else as.character(v))
  }
  x
}

yil_basligi <- function(lay, bas, bit, yillar) {
  for (i in seq(bas, bit)) {
    w <- sozcukler(lay[i])
    w[, t := sub("[a-d*]+$", "", t)]   # dipnotlu yıl başlığı (ör. B2 Lüksemburg "2020c")
    if (all(as.character(yillar) %in% w$t)) {
      w <- w[t %in% as.character(yillar)][!duplicated(t)]
      w <- w[match(as.character(yillar), t)]
      return(list(satir = i, merkez = (w$bas + w$son) / 2, x0 = min(w$bas) - 8L))
    }
  }
  NULL
}

tur2 <- c(escherichia_coli = "^(E\\. ?coli|Escherichia coli)",
          klebsiella_pneumoniae = "^(K\\. ?pneumoniae|Klebsiella pneumoniae)",
          pseudomonas_aeruginosa = "^(P\\. ?aeruginosa|P[a-z]*domonas aeruginosa)",
          acinetobacter_spp = "^Acinetobacter",
          staphylococcus_aureus = "^(S\\. ?aureus|Staphylococcus aureus)",
          streptococcus_pneumoniae = "^(S\\. ?pneumoniae|Streptococcus pneumoniae)",
          enterococcus_faecalis = "^(E\\. ?faecalis|Enterococcus faecalis)",
          enterococcus_faecium = "^(E\\. ?faecium|Enterococcus faecium)")

kayit2 <- list(); kn <- 0L
ekle2 <- function(rk, onc, iso, yillar, ag, deg, vals, tip, sayfa) {
  for (k in seq_along(yillar)) {
    if (is.na(vals[k])) next
    kn <<- kn + 1L
    kayit2[[kn]] <<- data.table(rapor_kodu = rk, oncelik = onc, iso3 = iso, yil = yillar[k], ag = ag,
                                degisken = deg, deger2 = std2(vals[k], tip), ham2 = vals[k], sayfa2 = sayfa)
  }
}
sayfa_sayac2 <- 0L
okunamayan_sayfalar <- character()

for (r in rap2) {
  yol <- file.path(dis, r$dosya)
  for (p in r$sayfalar) {
    lay <- system2(pdf_bin, c("-layout", "-f", p, "-l", p, shQuote(yol), "-"), stdout = TRUE)
    lay <- gsub("\f", "", lay, fixed = TRUE)
    # Tek muafiyet: Polonya sayfasındaki kurum adı (B1 s.45, satır 4, kurumlar bölümü; Tablo 1'in üstünde).
    # İlk çalıştırmada koruma bu adda durdu; yalnız bu tam ifade çıkarılır, başka her eşleşmede betik yine durur.
    lay_k <- gsub("National Reference Centre for Susceptibility Testing", "", lay, fixed = TRUE)
    if (any(grepl(yasak2, lay_k, perl = TRUE))) stop("KÖRLÜK KORUMASI: ", r$dosya, " s.", p, " yasak terim içeriyor.")
    sayfa_sayac2 <- sayfa_sayac2 + 1L
    ilk <- trimws(lay[nzchar(trimws(lay))][1L])
    ad  <- names(ulke2)[tolower(names(ulke2)) == tolower(ilk)]
    if (length(ad) != 1L) stop("Ülke adı tanınmadı: '", ilk, "' ", r$dosya, " s.", p)
    iso <- ulke2[[ad]]

    t1 <- grep("(Coverage and representativeness|Population and hospitals contributing)", lay)[1L]
    t2 <- grep("Laboratories contributing data", lay)[1L]
    t3 <- grep("Annual number of reporting laboratories", lay)[1L]
    if (anyNA(c(t1, t2, t3))) { okunamayan_sayfalar <- c(okunamayan_sayfalar, paste(r$kod, p)); next }

    # --- Tablo 1 ---
    h1 <- yil_basligi(lay, t1 + 1L, t2 - 1L, r$yillar)
    if (!is.null(h1) && h1$satir + 1L <= t2 - 1L) {
      aktif <- NA_character_; tip <- "sayi"; bekleyen <- NULL
      for (i in seq(h1$satir + 1L, t2 - 1L)) {
        ln <- lay[i]
        etiket <- trimws(substr(ln, 1L, h1$x0 - 1L))
        vals <- yillara_ata(ln, h1$merkez, h1$x0)
        if (grepl("^(\\*|ND:|NA:|For data|a$|Not including)", etiket)) break
        if (grepl("^Estimated national population coverage", etiket)) { aktif <- "nufus_kapsami_yuzde"; tip <- "sayi"
        } else if (grepl("^Geographical representativeness", etiket)) { aktif <- "temsiliyet_cografi"; tip <- "temsiliyet"
        } else if (grepl("^Hospital representativeness", etiket)) { aktif <- "temsiliyet_hastane"; tip <- "temsiliyet"
        } else if (grepl("^(Patient and )?isolate (sample )?representativeness", etiket, ignore.case = TRUE)) { aktif <- "temsiliyet_izolat"; tip <- "temsiliyet"
        } else if (grepl("^Blood culture", etiket)) { aktif <- "kan_kulturu_1000_hasta_gunu"; tip <- "sayi"
        } else if (grepl("^Laboratories collecting", etiket) && !is.na(aktif)) {
          ag <- if (grepl("pneumoniae", etiket)) "s_pneumoniae" else "diger_turler"
          if (all(is.na(vals)) && !is.null(bekleyen)) vals <- bekleyen
          ekle2(r$kod, r$onc, iso, r$yillar, ag, aktif, vals, tip, p); bekleyen <- NULL; next
        } else {
          if (!nzchar(etiket) && any(!is.na(vals))) bekleyen <- vals
          next
        }
        if (all(is.na(vals)) && !is.null(bekleyen)) vals <- bekleyen
        ekle2(r$kod, r$onc, iso, r$yillar, "genel", aktif, vals, tip, p); bekleyen <- NULL
      }
    } else okunamayan_sayfalar <- c(okunamayan_sayfalar, paste(r$kod, p, "T1"))

    # --- Tablo 2 ---
    h2 <- yil_basligi(lay, t2 + 1L, t3 - 1L, r$yillar)
    if (!is.null(h2)) {
      for (dg in c("eucast_yuzde", "eqa_yuzde")) {
        re <- if (dg == "eucast_yuzde") "using EUCAST" else "participating in"
        L <- grep(re, lay[seq(h2$satir + 1L, t3 - 1L)])[1L]   # tam satırda ara (etiket değer sınırını aşabilir)
        if (is.na(L)) next
        L <- h2$satir + L
        for (j in L:min(L + 2L, t3 - 1L)) {
          if (j > L && nzchar(trimws(substr(lay[j], 1L, h2$x0 - 1L))) &&
              !grepl("^\\(%\\)$|harmonised|guidelines|EQA$", trimws(substr(lay[j], 1L, h2$x0 - 1L)))) break
          v <- yillara_ata(lay[j], h2$merkez, h2$x0)
          if (any(!is.na(v) & deger_mi(v))) { ekle2(r$kod, r$onc, iso, r$yillar, "genel", dg, v, "sayi", p); break }
        }
      }
    } else okunamayan_sayfalar <- c(okunamayan_sayfalar, paste(r$kod, p, "T2"))

    # --- Tablo 3: yalnız Lab sütunları ---
    hl <- NA_integer_
    for (i in seq(t3 + 1L, min(length(lay), t3 + 15L))) {
      if (length(gregexpr("Lab[s.]", lay[i])[[1L]]) >= 5L && gregexpr("Lab[s.]", lay[i])[[1L]][1L] > 0L) { hl <- i; break }
    }
    if (is.na(hl)) { okunamayan_sayfalar <- c(okunamayan_sayfalar, paste(r$kod, p, "T3")); next }
    lb <- as.integer(gregexpr("Lab[s.]", lay[hl])[[1L]])[1:5]
    x0_3 <- lb[1L] - 3L
    # Düzeltme (ilk çalıştırma sonrası): Lab değerleri başlığa göre kayabiliyor (ör. B4 2023).
    # Yıl başlık satırından yıl blokları kurulur (sınırlar komşu yıl merkezlerinin ortası);
    # her bloktaki en soldaki sözcük o yılın Lab değeridir (sütun sırası: Lab, izolat, yoğun bakım).
    hy <- yil_basligi(lay, t3 + 1L, hl, r$yillar)
    if (is.null(hy)) { okunamayan_sayfalar <- c(okunamayan_sayfalar, paste(r$kod, p, "T3 yıl")); next }
    sinir <- c(x0_3, (head(hy$merkez, -1L) + tail(hy$merkez, -1L)) / 2, Inf)
    i <- hl + 1L
    while (i <= length(lay)) {
      # Etiket: satır başındaki ilk metin parçası (iki ya da daha çok boşluğa kadar); tür adları sütun sınırını aşabilir
      etiket <- sub("\\s{2,}.*$", "", trimws(lay[i], which = "left"))
      if (grepl("^(\\*|Labs:|Proportion|Percentage|a$|Number of lab)", etiket)) break
      hangi <- names(tur2)[vapply(tur2, function(re) grepl(re, etiket), logical(1L))]
      if (length(hangi) == 1L) {
        satir_v <- lay[i]
        w <- sozcukler(satir_v)[bas >= x0_3]
        # Sarılmış etiket (ör. "Acinetobacter / spp."): değerler alt satırda ve alt satırın etiketi boşsa.
        # Düzeltme: ilk sürüm etiketi dolu alt satırı da alıyordu (Yunanistan 2015 S. pneumoniae boş satırına
        # E. faecalis değerini yazdı).
        if (nrow(w) == 0L && i < length(lay) && !nzchar(trimws(substr(lay[i + 1L], 1L, x0_3 - 1L)))) satir_v <- lay[i + 1L]
        w <- sozcukler(satir_v)[bas >= x0_3 & !dipnot_harfi(t)]
        w[, mk := (bas + son) / 2]
        labv <- vapply(1:5, function(k) {
          b <- w[mk >= sinir[k] & mk < sinir[k + 1L]][order(bas)]
          if (nrow(b) == 0L) NA_character_ else b$t[1L]
        }, character(1L))
        ekle2(r$kod, r$onc, iso, r$yillar, "genel", paste0("lab_sayisi_", hangi), labv, "sayi", p)
        rm(w, satir_v)   # Lab dışı sütunlar hiçbir değişkene atanmaz
      }
      i <- i + 1L
    }
  }
}
meta2_ham <- rbindlist(kayit2)

# 06a ile aynı öncelik kuralı (L6A), bağımsız uygulanır: her (iso3, yil, degisken) için en yeni rapor
meta2_ham[, en_yeni := max(oncelik), by = .(iso3, yil, degisken)]
meta2 <- unique(meta2_ham[oncelik == en_yeni], by = c("iso3", "yil", "ag", "degisken"))
meta2[, yil := as.character(yil)]

meta1 <- oku("05_metaveri_ecdc.csv")
kars_A <- merge(meta1[, .(iso3, yil, ag, degisken, rapor1 = rapor_kodu, deger1 = deger, ham1 = ham_deger,
                          kaynak_dosya, sayfa1 = kaynak_sayfa)],
                meta2[, .(iso3, yil, ag, degisken, rapor2 = rapor_kodu, deger2, ham2, sayfa2)],
                by = c("iso3", "yil", "ag", "degisken"), all = TRUE)
kars_A[, sonuc := fifelse(is.na(deger1), "yalniz_ikinci",
                  fifelse(is.na(deger2), "yalniz_birinci",
                  fifelse(deger1 == deger2 & rapor1 == rapor2, "ayni", "farkli")))]
setorder(kars_A, sonuc, iso3, degisken, yil)
fwrite(kars_A, file.path(turet, "90a_denetim_metaveri_iki_yontem.csv"))

# Liste 2 adayları da metaverinin EUCAST satırlarından türer; ayrı denetimi: EUCAST satırlarının uyumu
l2_1 <- oku("02_eucast_gecis_yillari.csv")

# ==================================================================================================
# B. LİSTE 4a · EUROSTAT · İKİNCİ HESAP
# ==================================================================================================
eu <- fread(file.path(dis, "eurostat", "demo_mexrt.tsv"), sep = "\t", colClasses = "character", header = TRUE)
names(eu) <- trimws(names(eu))
eu[, geo := sub("^.*,", "", get(names(eu)[1L]))]
if (anyDuplicated(eu$geo)) stop("Eurostat dosyasında aynı ülke kodu birden çok satırda; birim seçimi gerekir.")
eu_uzun <- melt(eu, id.vars = "geo", measure.vars = grep("^20[0-9]{2}-[0-9]{2}$", names(eu), value = TRUE),
                variable.name = "ay", value.name = "ham")
eu_uzun[, yil := substr(as.character(ay), 1L, 4L)]
# Değer: baştaki sayı; Eurostat bayrakları (p, e, b ...) atılır; ":" eksik demektir
eu_uzun[, sayi := suppressWarnings(as.numeric(ifelse(grepl("^\\s*-?[0-9]", ham),
                                                     sub("^\\s*(-?[0-9]+(\\.[0-9]+)?).*$", "\\1", ham), NA_character_)))]
eu_ozet <- eu_uzun[yil %in% c("2020", "2021", "2022"),
                   .(n_ay2 = sum(!is.na(sayi)), ort2 = if (sum(!is.na(sayi)) == 12L) mean(sayi) else NA_real_),
                   by = .(atlas2 = geo, yil)]
l4a <- oku("04a_covid_yuku_eurostat.csv")
kars_B <- merge(l4a[, .(iso3, atlas2, yil, ort1 = as.numeric(eurostat_asiri_olum_yuzde_ort), n_ay1 = as.integer(n_ay))],
                eu_ozet, by = c("atlas2", "yil"), all.x = TRUE)
kars_B[is.na(n_ay2), n_ay2 := 0L]
kars_B[, sonuc := fifelse((is.na(ort1) & is.na(ort2)) | (!is.na(ort1) & !is.na(ort2) & abs(ort1 - ort2) < 1e-9),
                          fifelse(n_ay1 == n_ay2, "ayni", "farkli"), "farkli")]
fwrite(kars_B, file.path(turet, "90b_denetim_eurostat_iki_yontem.csv"))

# ==================================================================================================
# C. LİSTE 4b · ECDC YOĞUN BAKIM · İKİNCİ HESAP (R tabanı)
# ==================================================================================================
icu <- read.csv(file.path(dis, "ecdc", "hosp_icu_admission_rates.csv"), fileEncoding = "UTF-8-BOM",
                stringsAsFactors = FALSE)
icu <- icu[icu$indicator == "Weekly new ICU admissions per 100k", ]
icu$yil <- substr(icu$year_week, 1L, 4L)
icu <- icu[icu$yil %in% c("2020", "2021", "2022"), ]
icu$iso3 <- unname(ulke2[icu$country])
if (anyNA(icu$iso3)) stop("ICU: tanınmayan ülke: ", paste(unique(icu$country[is.na(icu$iso3)]), collapse = ", "))
top2 <- aggregate(value ~ iso3 + yil, data = icu, FUN = function(v) c(t = sum(v), n = length(v)), na.action = na.omit)
top2 <- data.table(iso3 = top2$iso3, yil = top2$yil, toplam2 = top2$value[, "t"], n2 = as.integer(top2$value[, "n"]))
l4b <- oku("04b_covid_yuku_ecdc_icu.csv")
kars_C <- merge(l4b[, .(iso3, yil, toplam1 = as.numeric(ecdc_icu_100k_yillik_toplam), n1 = as.integer(n_hafta), durum1 = durum)],
                top2, by = c("iso3", "yil"), all = TRUE)
kars_C[is.na(n2), n2 := 0L]
kars_C[, durum2 := fifelse(n2 == 0L, "bilinmiyor", fifelse(n2 < 50L, "kismi_yil", "tam"))]
kars_C[, sonuc := fifelse(n1 == n2 & durum1 == durum2 &
                            ((n2 == 0L) | (!is.na(toplam1) & abs(toplam1 - toplam2) < 1e-6)), "ayni", "farkli")]
fwrite(kars_C, file.path(turet, "90c_denetim_ecdc_icu_iki_yontem.csv"))

# ==================================================================================================
# D. LİSTE 4c · DSÖ P-SKORU · İKİNCİ YOL (acm.mean - expected.mean)
# ==================================================================================================
l4c <- oku("04c_covid_yuku_dso_glass.csv")
gecici <- file.path(tempdir(), paste0("dso_", TOHUM))
dir.create(gecici, showWarnings = FALSE)
unzip(file.path(dis, "who", "2023-05-19_covid-19_gem.zip"),
      files = "2023-05-19_covid-19_gem/WHO_COVID_Excess_Deaths_EstimatesByCountry.xlsx", exdir = gecici, overwrite = TRUE)
dso <- as.data.table(suppressMessages(read_excel(
  file.path(gecici, "2023-05-19_covid-19_gem", "WHO_COVID_Excess_Deaths_EstimatesByCountry.xlsx"),
  sheet = "Deaths by year and month", skip = 12)))
dso <- dso[iso3 %in% unique(l4c$iso3) & year %in% c(2020, 2021)]
dso_ozet <- dso[, .(n_ay2 = sum(!is.na(acm.mean) & !is.na(expected.mean)),
                    p2 = 100 * (sum(acm.mean) - sum(expected.mean)) / sum(expected.mean)),
                by = .(iso3, yil = as.character(year))]
dso_ozet[n_ay2 != 12L, p2 := NA_real_]
unlink(gecici, recursive = TRUE)
kars_D <- merge(l4c[, .(iso3, yil, p1 = as.numeric(dso_p_skoru_yuzde), tutarlilik_farki)], dso_ozet,
                by = c("iso3", "yil"), all.x = TRUE)
# İki yol tanım gereği aynı olmalı (excess = acm - expected); 0,01 puandan büyük fark "farkli" sayılır
kars_D[, sonuc := fifelse((is.na(p1) & is.na(p2)) | (!is.na(p1) & !is.na(p2) & abs(p1 - p2) < 0.01), "ayni", "farkli")]
fwrite(kars_D, file.path(turet, "90d_denetim_dso_iki_yol.csv"))

# ==================================================================================================
# E. LİSTE 1 · EUCAST · "Changes" SAYFASI ile SAYISAL TABLOLARIN ÇAPRAZ DENETİMİ
# ==================================================================================================
l1y <- oku("01_standart_etkilenen_gruplar_yillik.csv")
esl <- oku("01a_atlas_grup_ilac_esleme.csv")
# Düzeltme (ilk çalıştırma sonrası): çapraz denetim artık 06a'nın 01c tablosunu kullanmaz (01c'de dipnot
# yapışık ilaç adları yüzünden eksik yıllar bulundu). EUCAST organizma sekmeleri burada ayrıca okunur.
eu_dosya <- c("v_5.0_Breakpoint_Table_01.xls", "v_6.0_Breakpoint_table.xls", "v_7.1_Breakpoint_Tables.xls",
              "v_8.1_Breakpoint_Tables.xlsx", "v_9.0_Breakpoint_Tables.xlsx", "v_10.0_Breakpoint_Tables.xlsx",
              "v_11.0_Breakpoint_Tables.xlsx", "v_12.0_Breakpoint_Tables.xlsx", "v_13.1_Breakpoint_Tables.xlsx",
              "v_14.0_Breakpoint_Tables.xlsx", "v_15.0_Breakpoint_Tables.xlsx")
sekme_bas <- c(Enterobacterales = "enterobac", Pseudomonas = "pseud", Acinetobacter = "acinet",
               Staphylococcus = "staph", Enterococcus = "enteroc", S.pneumoniae = "pneumo")
ilac_ad <- c(AMP = "ampicillin", AMX = "amoxicillin", CIP = "ciprofloxacin", LVX = "levofloxacin", OFX = "ofloxacin",
             CTX = "cefotaxime", CRO = "ceftriaxone", CAZ = "ceftazidime", GEN = "gentamicin", GEH = "gentamicin",
             TOB = "tobramycin", NET = "netilmicin", IPM = "imipenem", MEM = "meropenem", TZP = "piperacillin-tazobactam",
             FOX = "cefoxitin", OXA = "oxacillin", PEN = "benzylpenicillin", ERY = "erythromycin",
             CLR = "clarithromycin", AZM = "azithromycin", VAN = "vancomycin")
gecerli2 <- c("0.001", "0.002", "0.004", "0.008", "0.016", "0.03", "0.06", "0.125", "0.25", "0.5",
              "1", "2", "4", "8", "16", "32", "64", "128", "256", "512")
mic_temiz2 <- function(x) {          # dipnot rakamı yapışık değer (ör. "162" -> "16"): en uzun geçerli önek
  x <- gsub("[()]", "", trimws(as.character(x)))
  if (is.na(x) || !nzchar(x)) return(NA_character_)
  if (!grepl("^[0-9.]+", x)) return(sub("[0-9,]+$", "", x))
  on <- gecerli2[startsWith(x, gecerli2)]
  if (length(on) == 0L) return(paste0("?", x))
  on[which.max(nchar(on))]
}
kayit_e <- list()
for (fi in seq_along(eu_dosya)) {
  yol <- file.path(dis, "eucast", eu_dosya[fi]); shs <- excel_sheets(yol)
  for (aile in names(sekme_bas)) {
    sh <- shs[startsWith(tolower(shs), sekme_bas[[aile]]) | grepl(sekme_bas[[aile]], tolower(shs), fixed = TRUE)][1L]
    d <- suppressMessages(read_excel(yol, sheet = sh, col_names = FALSE, col_types = "text"))
    bas <- NA_integer_
    for (r in seq_len(min(25L, nrow(d)))) if (any(gsub("\\s", "", unlist(d[r, ])) %in% "S≤")) { bas <- r; break }
    if (is.na(bas)) stop("EUCAST başlığı yok: ", eu_dosya[fi], " / ", sh)
    hucre <- gsub("\\s", "", unlist(d[bas, ]))
    cs <- which(hucre == "S≤")[1L]; cr <- which(hucre == "R>")[1L]
    et <- tolower(gsub("[\r\n]+", " ", d[[1L]]))
    for (kod in names(ilac_ad)) {
      ad <- ilac_ad[[kod]]
      sat <- which(startsWith(et, ad) & !grepl("^[-/]", substring(et, nchar(ad) + 1L)))
      sat <- sat[sat > bas]
      for (r in sat) kayit_e[[length(kayit_e) + 1L]] <- data.table(
        eucast_aile = aile, ilac_kodu = kod, yil = 2014L + fi, etiket = et[r],
        S = mic_temiz2(d[[cs]][r]), R = mic_temiz2(d[[cr]][r]), sekme = sh, satir = r)
    }
  }
}
syl <- rbindlist(kayit_e)
fwrite(syl, file.path(turet, "90e_denetim_eucast_sayisal_ikinci_okuma.csv"))
syl[, imza := paste(S, R, sep = "/")]
imza_yil <- syl[, .(imza = paste(sort(unique(imza)), collapse = " | ")), by = .(eucast_aile, ilac_kodu, yil)]
setorder(imza_yil, eucast_aile, ilac_kodu, yil)
imza_yil[, sayisal_degisti := yil > 2015L & imza != shift(imza), by = .(eucast_aile, ilac_kodu)]
capraz <- l1y[, .(patojen, grup, yil = as.integer(yil), eucast_aile, mic1 = mic_degisikligi == "TRUE", sinif_L1A)]
capraz <- merge(capraz, esl[, .(patojen, grup, ilaclar_2019, ilaclar_2020)], by = c("patojen", "grup"))
capraz[, sayisal_degisen_ilaclar := mapply(function(a, y, i19, i20) {
  kod <- trimws(strsplit(if (y <= 2019L) i19 else i20, ",")[[1L]])
  x <- imza_yil[eucast_aile == a & yil == y & ilac_kodu %in% kod & sayisal_degisti == TRUE]$ilac_kodu
  paste(x, collapse = ";")
}, eucast_aile, yil, ilaclar_2019, ilaclar_2020)]
capraz[, sayisal := nzchar(sayisal_degisen_ilaclar)]
capraz[, sonuc := fifelse(mic1 == sayisal, "ayni", fifelse(mic1, "changes_var_sayisal_yok", "sayisal_var_changes_yok"))]
fwrite(capraz, file.path(turet, "90e_denetim_eucast_capraz.csv"))

# ==================================================================================================
# F. ELLE DENETİM FORMU (tohumlu örneklem)
# ==================================================================================================
orn <- function(dt, n) if (nrow(dt) <= n) dt else dt[sort(sample.int(nrow(dt), n))]
satir_yaz <- function(dt, liste, dosya, anahtar, deger, kaynak, secim) {
  if (nrow(dt) == 0L) return(NULL)
  data.table(liste = liste, dosya = dosya,
             satir_anahtari = do.call(paste, c(lapply(anahtar, function(k) paste0(k, "=", dt[[k]])), sep = "; ")),
             cikarilan = do.call(paste, c(lapply(deger, function(k) paste0(k, "=", dt[[k]])), sep = "; ")),
             kaynak = do.call(paste, c(lapply(kaynak, function(k) as.character(dt[[k]])), sep = " ")),
             secim = secim)
}
l3  <- oku("03_hastane_baglantisi_sinifi.csv")
l1b <- oku("01b_eucast_degisiklikler_ham.csv")
form <- rbindlist(list(
  satir_yaz(esl, "Liste 1 (01a)", "01a_atlas_grup_ilac_esleme.csv", c("patojen", "grup"),
            c("ilaclar_2019", "ilaclar_2020", "ears_grup_tanimi_degisti_2020"), "kaynak_protokol", "tamami"),
  satir_yaz(l1y[sinif_L1A == "etkilenen"], "Liste 1 (yillik)", "01_standart_etkilenen_gruplar_yillik.csv",
            c("patojen", "grup", "yil"), c("sinif_L1A", "degisiklik_ozeti"), c("kaynak_dosya", "kaynak_satir"), "tamami_etkilenen"),
  satir_yaz(orn(l1y[sinif_L1A == "kismen_etkilenen"], 20L), "Liste 1 (yillik)", "01_standart_etkilenen_gruplar_yillik.csv",
            c("patojen", "grup", "yil"), c("sinif_L1A", "degisiklik_ozeti"), c("kaynak_dosya", "kaynak_satir"), "orneklem_20_kismen"),
  satir_yaz(orn(l1y[sinif_L1A == "etkilenmeyen"], 20L), "Liste 1 (yillik)", "01_standart_etkilenen_gruplar_yillik.csv",
            c("patojen", "grup", "yil"), c("sinif_L1A"), c("eucast_aile"), "orneklem_20_etkilenmeyen"),
  satir_yaz(orn(l1b, 40L), "Liste 1 (01b)", "01b_eucast_degisiklikler_ham.csv",
            c("yil", "surum", "patojen", "grup"), c("eslesen_ilac", "degisiklik_basligi", "degisiklik_metni", "mic_degisikligi", "dis_tur_bayrak"),
            c("kaynak_dosya", "kaynak_sekme", "kaynak_satir"), "orneklem_40"),
  satir_yaz(capraz[sonuc != "ayni"], "Liste 1 (capraz)", "90e_denetim_eucast_capraz.csv",
            c("patojen", "grup", "yil"), c("mic1", "sayisal_degisen_ilaclar", "sonuc"), c("eucast_aile"), "iki_bolum_ayristi"),
  satir_yaz(l3, "Liste 3 (Cassini)", "03_hastane_baglantisi_sinifi.csv", c("patojen", "grup"),
            c("esleme_turu", "hai_yuzde_dogrudan", "hai_yuzde_vaka_agirlikli", "kanit_turu", "sinif_birincil"),
            c("kaynak_dosya", "kaynak_sayfa_ve_satir"), "tamami"),
  satir_yaz(kars_A[sonuc != "ayni"], "Liste 5 (metaveri)", "90a_denetim_metaveri_iki_yontem.csv",
            c("iso3", "yil", "ag", "degisken"), c("rapor1", "ham1", "deger1", "rapor2", "ham2", "deger2", "sonuc"),
            c("kaynak_dosya", "sayfa1", "sayfa2"), "iki_yontem_ayristi"),
  satir_yaz(orn(kars_A[sonuc == "ayni"], 30L), "Liste 5 (metaveri)", "90a_denetim_metaveri_iki_yontem.csv",
            c("iso3", "yil", "ag", "degisken"), c("rapor1", "ham1", "deger1"), c("kaynak_dosya", "sayfa1"), "orneklem_30_ayni"),
  satir_yaz(l2_1[aday_A_5puan == "TRUE" | aday_B_buyuk_sicrama == "TRUE" | aday_C_100e_ulasma == "TRUE"],
            "Liste 2 (gecis)", "02_eucast_gecis_yillari.csv", c("iso3", "yil"),
            c("onceki_eucast", "eucast_yuzde", "aday_A_5puan", "aday_B_buyuk_sicrama", "aday_C_100e_ulasma", "bilesim_olayi_2019"),
            c("kaynak_dosya", "kaynak_sayfa"), "tamami_aday_isaretli"),
  satir_yaz(orn(l4a, 5L), "Liste 4a (Eurostat)", "04a_covid_yuku_eurostat.csv", c("iso3", "yil"),
            c("eurostat_asiri_olum_yuzde_ort", "n_ay"), c("kaynak_dosya", "kaynak_satir"), "orneklem_5"),
  satir_yaz(orn(l4b, 5L), "Liste 4b (ECDC ICU)", "04b_covid_yuku_ecdc_icu.csv", c("iso3", "yil"),
            c("ecdc_icu_100k_yillik_toplam", "n_hafta", "durum"), c("kaynak_dosya", "kaynak_satir_araligi"), "orneklem_5"),
  satir_yaz(orn(l4c, 5L), "Liste 4c (DSO)", "04c_covid_yuku_dso_glass.csv", c("iso3", "yil"),
            c("dso_p_skoru_yuzde", "n_ay"), c("kaynak_dosya", "kaynak_satir_ay"), "orneklem_5")
), fill = TRUE)
form[, `:=`(elle_sonuc = "", elle_not = "")]
fwrite(form, file.path(turet, "91_elle_denetim_listesi.csv"))

# ==================================================================================================
# ÖZET
# ==================================================================================================
say <- function(x) paste(sprintf("%s %d", names(table(x)), as.integer(table(x))), collapse = ", ")
ozet <- c(
  "Betik: scripts/06a2_dis_liste_denetimi.R",
  sprintf("Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("Tohum: %d", TOHUM),
  "",
  sprintf("A Metaveri (Liste 5), iki yöntem: %s  [toplam %d]", say(kars_A$sonuc), nrow(kars_A)),
  sprintf("  körlük denetiminden geçen sayfa: %d; okunamayan sayfa/tablo: %s", sayfa_sayac2,
          if (length(okunamayan_sayfalar)) paste(okunamayan_sayfalar, collapse = ", ") else "yok"),
  sprintf("B Eurostat (Liste 4a), iki yöntem: %s", say(kars_B$sonuc)),
  sprintf("C ECDC yoğun bakım (Liste 4b), iki yöntem: %s", say(kars_C$sonuc)),
  sprintf("D DSÖ P-skoru (Liste 4c), iki yol: %s", say(kars_D$sonuc)),
  sprintf("E EUCAST Changes ile sayısal tablo: %s", say(capraz$sonuc)),
  "",
  sprintf("Elle denetim formu: %d satır (%s)", nrow(form), say(form$secim)),
  "",
  "--- sessionInfo() ---",
  capture.output(sessionInfo())
)
writeLines(ozet, file.path(turet, "90_denetim_ozet.txt"))
cat(ozet[1:14], sep = "\n")
