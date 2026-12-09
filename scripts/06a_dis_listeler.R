# 06a_dis_listeler.R
# 6. adım, 6a (notlar/16-adim6-dis-liste-yontemi.md):
# Onaylı dış kaynaklardan (data/external/) beş dış listeyi çıkarır ve
# data/external/turetilmis/*.csv altına yazar:
#   Liste 1 · EUCAST (v5.0–v15.0) + EARS-Net protokolleri (2020–2021) -> H1 (L1A, L2A)
#   Liste 2 · ECDC ülke özetlerinden EUCAST kullanım yüzdesi ve geçiş yılları -> H1 (L3A)
#   Liste 3 · Cassini ve ark. (2019) ek dosya (mmc1.pdf, s. 216–217) -> H2 hastane sınıfı (L4A)
#   Liste 4 · Eurostat demo_mexrt, ECDC ICU (duyarlılık), DSÖ P-skoru (GLASS) -> H2 (L5A, 8.1)
#   Liste 5 · ECDC ülke özetlerinden metaveri (2015–2025) + çakışma ve Ek 1 karşılaştırması -> H_D (L6A)
#
# KÖRLÜK KURALI (notlar/16 Bölüm 1, kural 3):
#   ECDC ülke özetlerinde (B1–B4) yalnız metaveri sayfaları (her ülkenin 1. sayfası) okunur.
#   Her okunan sayfada direnç/antibiyotik terimi bulunmadığı denetlenir; bulunursa betik durur.
#   Tablo 3'te yalnız raporlayan laboratuvar sayısı (Labs) sütunları alınır; izolat sayısı ve
#   ICU yüzdesi okunmaz, yazılmaz. Direnç tablolarının bulunduğu sayfalar hiç açılmaz.
#   GLASS temiz tablosundan yalnız AB/AEA dışı tekrar ülkelerinin ISO3 listesi okunur (R/%R/N yok).
#
# DÜZELTMELER (09.12.2026, notlar/18 denetimi üzerine; kullanıcı onayıyla):
#   - Her satıra sabit yazılan "denetim_durumu = dogrulandi" sütunu kaldırıldı. Denetim artık ayrı betikte
#     (scripts/06a2_dis_liste_denetimi.R): bağımsız ikinci çıkarım + tohumlu örneklemle elle karşılaştırma.
#   - Liste 3'e "kanit_turu" sütunu eklendi (Cassini'de ölçülmüş tahmin mi, varsayım mı, türetilmiş mi).
#   - Liste 2'de CLSI -> EUCAST geçiş eşiği onaylanmadığı için tek kural yerine üç ADAY kural sütunu ve
#     2019 bileşim olayı işareti yazılır; hangisinin kullanılacağına Paket 4'te karar verilecek.
#   - Ham veri (data/raw) ve GLASS türetilmiş tablo SHA-256 denetimleri eklendi (CLAUDE.md kuralı).
#   - Betik sonunda türetilmiş listelerin SHA-256 özetleri yazılır (SHA256SUMS_turetilmis.txt).
#
# Kullanım (proje kökünden): Rscript scripts/06a_dis_listeler.R

TOHUM <- 20261209L
set.seed(TOHUM)
suppressPackageStartupMessages({
  library(data.table)
  library(readxl)
  library(digest)
})

kok   <- getwd()
dis   <- file.path(kok, "data", "external")
cikti <- file.path(dis, "turetilmis")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

pdftotext_bin <- Sys.which("pdftotext")
if (!nzchar(pdftotext_bin) && file.exists("/opt/homebrew/bin/pdftotext")) {
  pdftotext_bin <- "/opt/homebrew/bin/pdftotext"
}
if (!nzchar(pdftotext_bin)) stop("pdftotext bulunamadı; PATH'te veya /opt/homebrew/bin altında olmalı.")

# ==============================================================================
# 0. SHA-256 DOĞRULAMASI (data/external/SHA256SUMS_external.txt)
# ==============================================================================
sha_dosya <- file.path(dis, "SHA256SUMS_external.txt")
if (!file.exists(sha_dosya)) stop("SHA256SUMS_external.txt bulunamadı.")
sha_sat <- readLines(sha_dosya, warn = FALSE)
sha_sat <- sha_sat[nzchar(trimws(sha_sat))]
sha_kayit <- vector("list", length(sha_sat))
for (i in seq_along(sha_sat)) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", sha_sat[i])
  f <- trimws(sub("^[0-9a-f]{64}\\s+", "", sha_sat[i]))
  tam <- file.path(dis, f)
  if (!file.exists(tam)) stop("Eksik dış dosya: ", f)
  hesap <- digest(file = tam, algo = "sha256")
  if (!identical(hesap, h)) stop("SHA-256 uyuşmazlığı: ", f)
  sha_kayit[[i]] <- data.table(dosya = f, sha256 = hesap, durum = "OK")
}
sha_tab <- rbindlist(sha_kayit)

# Ham veri ve GLASS türetilmiş tablosu (Liste 4c yalnız ISO3 listesini okur) SHA-256 denetimi
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_glass.txt"), file.path(kok, "data", "derived"))

# ATLAS 31 ülke sözlüğü (02_atlas_temizlik.R ile birebir uyumlu)
ulke_sozluk <- data.table(
  atlas2 = c("AT","BE","BG","HR","CY","CZ","DK","EE","FI","FR","DE","EL","HU","IE","IT","LV","LT",
             "LU","MT","NL","PL","PT","RO","SK","SI","ES","SE","IS","LI","NO","UK"),
  iso3   = c("AUT","BEL","BGR","HRV","CYP","CZE","DNK","EST","FIN","FRA","DEU","GRC","HUN","IRL","ITA",
             "LVA","LTU","LUX","MLT","NLD","POL","PRT","ROU","SVK","SVN","ESP","SWE","ISL","LIE","NOR","GBR"),
  ad_en  = c("Austria","Belgium","Bulgaria","Croatia","Cyprus","Czechia","Denmark","Estonia","Finland",
             "France","Germany","Greece","Hungary","Iceland","Ireland","Italy","Latvia","Lithuania",
             "Luxembourg","Malta","Netherlands","Norway","Poland","Portugal","Romania","Slovakia",
             "Slovenia","Spain","Sweden","Liechtenstein","United Kingdom")[
               match(
                 c("AT","BE","BG","HR","CY","CZ","DK","EE","FI","FR","DE","EL","HU","IE","IT","LV","LT",
                   "LU","MT","NL","PL","PT","RO","SK","SI","ES","SE","IS","LI","NO","UK"),
                 c("AT","BE","BG","HR","CY","CZ","DK","EE","FI","FR","DE","EL","HU","IS","IE","IT","LV","LT",
                   "LU","MT","NL","NO","PL","PT","RO","SK","SI","ES","SE","LI","UK")
               )
             ],
  ad_tr  = c("Avusturya","Belçika","Bulgaristan","Hırvatistan","Kıbrıs","Çekya","Danimarka","Estonya",
             "Finlandiya","Fransa","Almanya","Yunanistan","Macaristan","İrlanda","İtalya","Letonya",
             "Litvanya","Lüksemburg","Malta","Hollanda","Polonya","Portekiz","Romanya","Slovakya",
             "Slovenya","İspanya","İsveç","İzlanda","Lihtenştayn","Norveç","Birleşik Krallık")
)

# ==============================================================================
# 1. LİSTE 1 · STANDART DEĞİŞİKLİĞİNDEN ETKİLENEN GRUPLAR (H1 · L1A, L2A)
# ==============================================================================

# 1a. 26 ATLAS grubunun EARS-Net ilaç bileşimi (A13 2020 protokolü = 2019 verisi, Tablo 9 s. 30 [PDF s. 33];
#     A14 2021 protokolü = 2020 verisi, Değişiklikler s. 6 [PDF s. 9] ve Tablo 9 s. 29 [PDF s. 32])
atlas_grup_esleme <- data.table(
  patojen = c(
    rep("Acinetobacter spp.", 3),
    rep("Enterococcus faecalis", 3),
    rep("Enterococcus faecium", 3),
    rep("Escherichia coli", 5),
    rep("Klebsiella pneumoniae", 4),
    rep("Pseudomonas aeruginosa", 5),
    "Staphylococcus aureus",
    rep("Streptococcus pneumoniae", 2)
  ),
  grup = c(
    "Aminoglycosides","Carbapenems","Fluoroquinolones",
    "Aminopenicillins","High-level gentamicin","Vancomycin",
    "Aminopenicillins","High-level gentamicin","Vancomycin",
    "Aminoglycosides","Aminopenicillins","Carbapenems","Fluoroquinolones","Third-generation cephalosporins",
    "Aminoglycosides","Carbapenems","Fluoroquinolones","Third-generation cephalosporins",
    "Aminoglycosides","Carbapenems","Ceftazidime","Fluoroquinolones","PiperacillinTazobactam",
    "Meticillin (MRSA)",
    "Macrolides","Penicillins"
  ),
  eucast_aile = c(
    rep("Acinetobacter", 3),
    rep("Enterococcus", 6),
    rep("Enterobacterales", 9),
    rep("Pseudomonas", 5),
    "Staphylococcus",
    rep("S.pneumoniae", 2)
  ),
  ilaclar_2019 = c(
    "GEN, TOB, NET","IPM, MEM","CIP, LVX",
    "AMX, AMP","GEH","VAN",
    "AMX, AMP","GEH","VAN",
    "GEN, TOB, NET","AMX, AMP","IPM, MEM","CIP, OFX, LVX","CTX, CRO, CAZ",
    "GEN, TOB, NET","IPM, MEM","CIP, OFX, LVX","CTX, CRO, CAZ",
    "GEN, TOB, NET","IPM, MEM","CAZ","CIP, LVX","TZP",
    "FOX, OXA",
    "ERY, CLR, AZM","PEN, OXA"
  ),
  ilaclar_2020 = c(
    "GEN, TOB","IPM, MEM","CIP, LVX",
    "AMX, AMP","GEH","VAN",
    "AMX, AMP","GEH","VAN",
    "GEN, TOB","AMX, AMP","IPM, MEM","CIP, OFX, LVX","CTX, CRO, CAZ",
    "GEN, TOB","IPM, MEM","CIP, OFX, LVX","CTX, CRO, CAZ",
    "TOB","IPM, MEM","CAZ","CIP, LVX","TZP",
    "FOX, OXA",
    "ERY, CLR, AZM","PEN, OXA"
  ),
  ears_grup_tanimi_degisti_2020 = c(
    TRUE, FALSE, FALSE,
    FALSE, FALSE, FALSE,
    FALSE, FALSE, FALSE,
    TRUE, FALSE, FALSE, FALSE, FALSE,
    TRUE, FALSE, FALSE, FALSE,
    TRUE, FALSE, FALSE, FALSE, FALSE,
    FALSE,
    FALSE, FALSE
  ),
  ears_degisiklik_aciklama = c(
    "2020 verisinde NET gruptan çıkarıldı (GEN, TOB, NET -> GEN, TOB)", "", "",
    "", "", "",
    "", "", "",
    "2020 verisinde NET gruptan çıkarıldı (GEN, TOB, NET -> GEN, TOB)", "", "", "", "",
    "2020 verisinde NET gruptan çıkarıldı (GEN, TOB, NET -> GEN, TOB)", "", "", "",
    "2020 verisinde GEN ve NET gruptan çıkarıldı (GEN, TOB, NET -> TOB)", "", "", "", "",
    "",
    "", ""
  ),
  kaynak_protokol = "ecdc/EARS-Net-reporting-protocol-2020.pdf (PDF s. 33, Tablo 9) & ecdc/ears-net-reporting-protocol-2021.pdf (PDF s. 9 ve 32, Tablo 9)"
)
fwrite(atlas_grup_esleme, file.path(cikti, "01a_atlas_grup_ilac_esleme.csv"))

# İlaç kodu -> EUCAST metin eşleme düzenli ifadeleri (bileşik ilaçları yanlış eşlemez)
ilac_regex <- list(
  AMP = "(?i)\\bampicillin\\b(?!-sulbactam)",
  AMX = "(?i)\\bamoxicillin\\b(?!-clavulanic)",
  CIP = "(?i)\\bciprofloxacin\\b",
  LVX = "(?i)\\blevofloxacin\\b",
  OFX = "(?i)\\bofloxacin\\b",
  CTX = "(?i)\\bcefotaxime\\b",
  CRO = "(?i)\\bceftriaxone\\b",
  CAZ = "(?i)\\bceftazidime\\b(?!-avibactam)",
  GEN = "(?i)\\bgentamicin\\b",
  GEH = "(?i)(\\bgentamicin\\b|\\baminoglycoside|\\bhigh-level)",
  TOB = "(?i)\\btobramycin\\b",
  NET = "(?i)\\bnetilmicin\\b",
  IPM = "(?i)\\bimipenem\\b(?!-relebactam)",
  MEM = "(?i)\\bmeropenem\\b(?!-vaborbactam)",
  TZP = "(?i)\\bpiperacillin[-/]tazobactam\\b",
  FOX = "(?i)\\bcefoxitin\\b",
  OXA = "(?i)\\boxacillin\\b",
  PEN = "(?i)\\b(benzylpenicillin|penicillin)\\b",
  ERY = "(?i)\\berythromycin\\b",
  CLR = "(?i)\\bclarithromycin\\b",
  AZM = "(?i)\\bazithromycin\\b",
  VAN = "(?i)\\bvancomycin\\b"
)

# Organizma ailesi -> EUCAST Changes sütun-1 ve organizma sekmesi eşlemesi
aile_changes_regex <- c(
  Enterobacterales = "(?i)^enterobacter",
  Pseudomonas      = "(?i)^pseudomonas",
  Acinetobacter    = "(?i)^acinetobacter",
  Staphylococcus   = "(?i)^staphylococcus",
  Enterococcus     = "(?i)^enterococcus",
  S.pneumoniae     = "(?i)^streptococcus\\s+pneumoniae"
)
aile_sekme_regex <- c(
  Enterobacterales = "(?i)enterobacter",
  Pseudomonas      = "(?i)^pseud",
  Acinetobacter    = "(?i)^acinetob",
  Staphylococcus   = "(?i)^staph",
  Enterococcus     = "(?i)^enterococcus",
  S.pneumoniae     = "(?i)(pneumo|pneumoniae)"
)

eucast_dosyalar <- data.table(
  dosya = c(
    "v_5.0_Breakpoint_Table_01.xls", "v_6.0_Breakpoint_table.xls",
    "v_7.1_Breakpoint_Tables.xls",   "v_8.1_Breakpoint_Tables.xlsx",
    "v_9.0_Breakpoint_Tables.xlsx",  "v_10.0_Breakpoint_Tables.xlsx",
    "v_11.0_Breakpoint_Tables.xlsx", "v_12.0_Breakpoint_Tables.xlsx",
    "v_13.1_Breakpoint_Tables.xlsx", "v_14.0_Breakpoint_Tables.xlsx",
    "v_15.0_Breakpoint_Tables.xlsx"
  ),
  surum_dosya = c("v5.0","v6.0","v7.1","v8.1","v9.0","v10.0","v11.0","v12.0","v13.1","v14.0","v15.0"),
  yil         = 2015L:2025L
)

# 1b. EUCAST "Changes" sayfalarını satır satır ayrıştırma
changes_kayit <- list()
ck_n <- 0L
v10_yeni_I_maddeler <- list()

for (fi in seq_len(nrow(eucast_dosyalar))) {
  fn  <- eucast_dosyalar$dosya[fi]
  yr  <- eucast_dosyalar$yil[fi]
  sv0 <- eucast_dosyalar$surum_dosya[fi]
  yol <- file.path(dis, "eucast", fn)
  d   <- suppressMessages(read_excel(yol, sheet = "Changes", col_names = FALSE))

  aktif_surum <- sv0
  for (r in seq_len(nrow(d))) {
    c1 <- if (is.na(d[[1]][r])) "" else trimws(as.character(d[[1]][r]))
    c2 <- if (ncol(d) < 2 || is.na(d[[2]][r])) "" else as.character(d[[2]][r])
    c1_tek <- gsub("[\r\n]+", " ", c1)

    # Ara sürüm bloklarını yakala (v7.1 içinde v7.0, v8.1 içinde v8.0, v13.1 içinde v13.0)
    # Not: v11.0 satır 5'teki EUCAST yazım hatası ("Version 10.0") dosya başlığındaki v11.0 ile korunur.
    if (r >= 5L && grepl("^Version\\s+[0-9]+\\.[0-9]+", c1_tek, ignore.case = TRUE)) {
      bul <- sub("^(Version\\s+[0-9]+\\.[0-9]+).*$", "\\1", c1_tek, ignore.case = TRUE)
      bul_kisa <- paste0("v", sub("^Version\\s+", "", bul, ignore.case = TRUE))
      if (!(sv0 == "v11.0" && r == 5L)) aktif_surum <- bul_kisa
      next
    }

    # v10.0'daki "Breakpoints related to the new definition of the I category" özel satırı
    if (sv0 == "v10.0" && grepl("new definition of the I category", c1_tek, ignore.case = TRUE)) {
      satirlar <- trimws(unlist(strsplit(c2, "\r?\n")))
      for (sl in satirlar[nzchar(satirlar)]) {
        v10_yeni_I_maddeler[[length(v10_yeni_I_maddeler) + 1L]] <- data.table(
          kaynak_dosya = paste0("eucast/", fn), kaynak_sekme = "Changes", kaynak_satir = r, metin = sl
        )
      }
      next
    }

    # İlgili 6 organizma ailesinden biri mi?
    eslesen_aile <- NA_character_
    for (nm in names(aile_changes_regex)) {
      if (grepl(aile_changes_regex[[nm]], c1_tek, perl = TRUE)) {
        eslesen_aile <- nm; break
      }
    }
    if (is.na(eslesen_aile) || !nzchar(trimws(c2))) next

    # Hücre içindeki satırları alt başlıklarla birlikte ayrıştır
    satirlar <- trimws(unlist(strsplit(c2, "\r?\n")))
    # Eski sürümlerde (v5.0–v6.0) aynı satırda birden çok madde veya '•' bitişik gelebilir
    satirlar <- unlist(strsplit(satirlar, "(?<=.)(?=•)", perl = TRUE))
    satirlar <- trimws(satirlar)
    satirlar <- satirlar[nzchar(satirlar)]

    baslik <- "General"
    for (sl in satirlar) {
      # Alt başlık satırı mı?
      if (grepl("^(General|New breakpoints|Revised breakpoints|Removed breakpoints|Deleted breakpoints|ATUs added|New ATUs|Revised ATUs|Removed ATUs?|New comments|Revised comments|Removed comments|New/revised comments|Revised/new comments)$",
                sl, ignore.case = TRUE)) {
        baslik <- sl
        next
      }
      # Satır içi "Revised breakpoints: ..." biçimi (v5.0–v6.0)
      yerel_baslik <- baslik
      madde <- sub("^[•\\-\\*]\\s*", "", sl)
      if (grepl("^(New breakpoints|Revised breakpoints|Removed breakpoints|Deleted breakpoints|New comments?|Revised comments?|New/revised comments?|Removed comments?)\\s*:",
                madde, ignore.case = TRUE)) {
        yerel_baslik <- sub(":.*$", "", madde)
        madde <- trimws(sub("^[^:]+:\\s*", "", madde))
      }

      # Bu aileye ait ATLAS grupları ve ilaçlarıyla eşleştir
      alt_g <- atlas_grup_esleme[eucast_aile == eslesen_aile]
      for (gi in seq_len(nrow(alt_g))) {
        # 2019 ve öncesi vs 2020 ve sonrası grup ilaç listesi
        ilac_str <- if (yr <= 2019L) alt_g$ilaclar_2019[gi] else alt_g$ilaclar_2020[gi]
        # 2020'de gruptan çıkan ilaçların değişiklikleri de izlenebilsin diye birleşim de kontrol edilir
        ilac_kodlar <- unique(trimws(unlist(strsplit(ilac_str, ",", fixed = TRUE))))
        eslesen_ilaclar <- character()
        for (ik in ilac_kodlar) {
          if (grepl(ilac_regex[[ik]], madde, perl = TRUE)) {
            eslesen_ilaclar <- c(eslesen_ilaclar, ik)
          }
        }
        # Sınıf bazlı yorum satırları (ör. "Aminoglycosides comment 1", "Carbapenems comment 1")
        sinif_re <- switch(
          alt_g$grup[gi],
          "Aminoglycosides"                  = "(?i)\\baminoglycosides?\\b",
          "Aminopenicillins"                 = "(?i)\\bpenicillins?\\b",
          "Carbapenems"                      = "(?i)\\bcarbapenems?\\b",
          "Fluoroquinolones"                 = "(?i)\\bfluoroquinolones?\\b",
          "Third-generation cephalosporins"  = "(?i)\\bcephalosporins?\\b",
          "Ceftazidime"                      = "(?i)\\bcephalosporins?\\b",
          "PiperacillinTazobactam"           = "(?i)\\bpenicillins?\\b",
          "Meticillin (MRSA)"                = "(?i)\\b(cephalosporins?|penicillins?)\\b",
          "High-level gentamicin"            = "(?i)\\baminoglycosides?\\b",
          "Vancomycin"                       = "(?i)\\bglycopeptides?\\b",
          "Macrolides"                       = "(?i)\\bmacrolides?\\b",
          "Penicillins"                      = "(?i)\\bpenicillins?\\b",
          ""
        )
        sinif_eslesme <- FALSE
        # Düzeltme (09.12.2026, 06a2 elle denetimi): sınıf adıyla eşleştirme yalnız yorum başlıklarında yapılıyordu.
        # v15.0 Enterococcus "Revised breakpoints • Several penicillin breakpoints (including new indications)"
        # satırı ilaç adı içermediği için kaçırılıyordu (bağımsız sayısal okuma: ampisilin/amoksisilin iv R 8 -> 4).
        # Artık kırılma noktası başlığı altında, metin açıkça "breakpoint(s)" diyorsa sınıf eşleştirmesi de yapılır.
        if (length(eslesen_ilaclar) == 0L && nzchar(sinif_re) &&
            (grepl("comment", yerel_baslik, ignore.case = TRUE) ||
             (grepl("breakpoint", yerel_baslik, ignore.case = TRUE) && grepl("(?i)\\bbreakpoints?\\b", madde, perl = TRUE))) &&
            grepl(sinif_re, madde, perl = TRUE)) {
          sinif_eslesme <- TRUE
          eslesen_ilaclar <- paste0("SINIF:", alt_g$grup[gi])
        }
        if (length(eslesen_ilaclar) == 0L) next

        # Yanlış tür eşleşmelerini bayrakla (ör. CoNS, S. epidermidis, other enterococci, Morganellaceae)
        dis_tur <- FALSE
        if (alt_g$patojen[gi] == "Staphylococcus aureus" && (
            (grepl("(?i)(S\\.\\s*epidermidis|S\\.\\s*pseudintermedius|S\\.\\s*lugdunensis|S\\.\\s*schleiferi|S\\.\\s*intermedius|coagulase-negative)", madde, perl = TRUE) &&
             !grepl("(?i)S\\.\\s*aureus", madde, perl = TRUE)) ||
            grepl("(?i)cefoxitin\\s+screen\\s+S\\.\\s*epidermidis", madde, perl = TRUE)
        )) {
          dis_tur <- TRUE
        }
        if (alt_g$patojen[gi] %in% c("Enterococcus faecalis", "Enterococcus faecium") &&
            grepl("(?i)(other enterococci|E\\.\\s*casseliflavus|E\\.\\s*gallinarum)", madde, perl = TRUE)) {
          dis_tur <- TRUE
        }
        # v10.0 Enterobacterales Imipenem S<=0.001 yalnız Morganella/Proteus/Providencia içindir (01c ile doğrulandı: E. coli/K. pneumoniae 2/4 sabit)
        if (alt_g$patojen[gi] %in% c("Escherichia coli", "Klebsiella pneumoniae") &&
            yr == 2020L && "IPM" %in% eslesen_ilaclar &&
            grepl("0\\.001", madde, perl = TRUE)) {
          dis_tur <- TRUE
        }
        # Yalnız menenjit veya oral indikasyon notu (ikincil yılların yorumlanması için bayrak)
        # Karar 2A (09.12.2026, notlar/19): yalnız yeni bir endikasyon için eklenen kırılma noktası satırı
        # (menenjit, oral, "iv and oral" ayrımı) genel kırılma noktası değişmediği sürece "kısmen etkilenen" sayılır.
        yalniz_men_oral <- grepl("(?i)\\(meningitis\\)|\\boral\\s*\\(other indications\\)|\\biv and oral\\b", madde, perl = TRUE)
        # Değişiklik niteliği (L1A)
        kirilma_baslik <- grepl("(?i)(new|revised|removed|deleted)\\s+breakpoint", yerel_baslik, perl = TRUE)
        mic_var <- kirilma_baslik && (
          grepl("(?i)\\bMIC\\b|0\\.001|brackets|replaced with Note|changed to (Note|IE|dash)|removed", madde, perl = TRUE) ||
          !grepl("(?i)zone diameter", madde, perl = TRUE)
        )
        zon_var <- kirilma_baslik && grepl("(?i)zone diameter", madde, perl = TRUE)
        yalniz_zon <- kirilma_baslik && zon_var && !mic_var
        atu_yorum_doz <- !kirilma_baslik || yalniz_zon

        ck_n <- ck_n + 1L
        changes_kayit[[ck_n]] <- data.table(
          yil = yr,
          surum = aktif_surum,
          patojen = alt_g$patojen[gi],
          grup = alt_g$grup[gi],
          eslesen_ilac = paste(eslesen_ilaclar, collapse = ";"),
          sinif_bazli_yorum = sinif_eslesme,
          degisiklik_basligi = yerel_baslik,
          degisiklik_metni = madde,
          mic_degisikligi = mic_var && !dis_tur,
          yalniz_zon_degisikligi = yalniz_zon && !dis_tur,
          atu_yorum_veya_genel = atu_yorum_doz && !dis_tur,
          dis_tur_bayrak = dis_tur,
          yalniz_menenjit_veya_oral = yalniz_men_oral,
          kaynak_dosya = paste0("eucast/", fn),
          kaynak_sekme = "Changes",
          kaynak_satir = r
        )
      }
    }
  }
}
changes_ham <- rbindlist(changes_kayit, fill = TRUE)
fwrite(changes_ham, file.path(cikti, "01b_eucast_degisiklikler_ham.csv"))

# 1c. Organizma kırılma noktası sekmelerinden doğrudan sayısal MIC/zon çapraz kontrol tablosu
#     (Üst simge dipnot rakamları ham sütunda korunur; ayrıca temiz sayısal karşılaştırma sütunu eklenir)
gecerli_mic <- c("0.001","0.002","0.004","0.008","0.016","0.03","0.06","0.125","0.25","0.5",
                 "1","2","4","8","16","32","64","128","256","512")

temizle_mic <- function(x) {
  s <- trimws(as.character(x))
  if (is.na(s) || !nzchar(s)) return(NA_character_)
  s_nobrak <- gsub("[\\(\\)]", "", s)
  if (s_nobrak %in% c("-", "IE", "NA", "IP") || grepl("(?i)^Note", s_nobrak, perl = TRUE)) return(s)
  # Önce tam geçerli EUCAST ikili seyreltme dizisiyle eşleşiyorsa koru
  if (s_nobrak %in% gecerli_mic) return(s)
  # Üst simge dipnot rakamı eklenmişse (ör. "81" -> "8", "162" -> "16", "0.251" -> "0.25", "81,2" -> "8")
  s_temiz <- sub(",.*$", "", s_nobrak)
  for (g in rev(gecerli_mic)) {
    if (startsWith(s_temiz, g) && grepl("^[0-9]+$", substring(s_temiz, nchar(g) + 1L))) {
      return(if (grepl("^\\(", s)) paste0("(", g, ")") else g)
    }
  }
  s
}

sayisal_kayit <- list()
sk_n <- 0L
# Her ailedeki temel ATLAS ilaç satırlarını yakala (indikasyon olmayan / genel parenteral satır öncelikli)
for (fi in seq_len(nrow(eucast_dosyalar))) {
  fn  <- eucast_dosyalar$dosya[fi]
  yr  <- eucast_dosyalar$yil[fi]
  sv0 <- eucast_dosyalar$surum_dosya[fi]
  yol <- file.path(dis, "eucast", fn)
  shs <- excel_sheets(yol)

  for (nm in names(aile_sekme_regex)) {
    sh <- grep(aile_sekme_regex[[nm]], shs, value = TRUE, perl = TRUE)[1]
    if (is.na(sh)) stop("EUCAST sekmesi bulunamadı: ", fn, " / ", nm)
    d  <- suppressMessages(read_excel(yol, sheet = sh, col_names = FALSE))
    # Tam "S ≤" başlık hücresini bul (not metinlerindeki "S≤0.001" ifadelerini yanlış seçmez)
    s_sat <- which(apply(d[1:min(18L, nrow(d)), ], 1, function(row) any(grepl("^S[[:space:]]*≤$", trimws(as.character(row))))))[1]
    if (is.na(s_sat)) stop("S<= başlığı bulunamadı: ", fn, " / ", sh)
    hdr_row <- trimws(as.character(unlist(d[s_sat, ])))
    col_mic_s <- which(grepl("^S[[:space:]]*≤$", hdr_row))[1]
    col_mic_r <- which(grepl("^R[[:space:]]*>$", hdr_row))[1]
    col_zon_s <- which(grepl("^S[[:space:]]*≥$", hdr_row))[1]
    col_zon_r <- which(grepl("^R[[:space:]]*<$", hdr_row))[1]

    c1_vec <- trimws(as.character(d[[1]]))
    alt_g  <- atlas_grup_esleme[eucast_aile == nm]
    kodlar <- unique(trimws(unlist(strsplit(c(alt_g$ilaclar_2019, alt_g$ilaclar_2020), ",", fixed = TRUE))))
    for (ik in kodlar) {
      if (ik == "GEH") {
        idx <- grep("(?i)^gentamicin", c1_vec, perl = TRUE)
      } else {
        # Düzeltme (09.12.2026, 06a2 denetimi): eski sürümlerde ilaç adına dipnot yapışık yazılmış
        # ("Piperacillin-tazobactam1", "PiperacillinHE"); sondaki \\b bu satırları kaçırıyordu. Tüm \\b'ler atılır.
        idx <- grep(paste0("^", gsub("\\\\b", "", sub("^\\(\\?i\\)", "", ilac_regex[[ik]]))), c1_vec, ignore.case = TRUE, perl = TRUE)
      }
      for (r in idx) {
        ms_ham <- if (!is.na(col_mic_s)) as.character(d[[col_mic_s]][r]) else NA_character_
        if (!is.na(ms_ham) && grepl("Antimicrobial agent", ms_ham, fixed = TRUE)) next
        sk_n <- sk_n + 1L
        mr_ham <- if (!is.na(col_mic_r)) as.character(d[[col_mic_r]][r]) else NA_character_
        zs_ham <- if (!is.na(col_zon_s)) as.character(d[[col_zon_s]][r]) else NA_character_
        zr_ham <- if (!is.na(col_zon_r)) as.character(d[[col_zon_r]][r]) else NA_character_
        sayisal_kayit[[sk_n]] <- data.table(
          yil = yr, surum = sv0, eucast_aile = nm, ilac_kodu = ik,
          satir_etiketi = gsub("[\r\n]+", " ", c1_vec[r]),
          mic_S_ham = ms_ham, mic_R_ham = mr_ham,
          mic_S_temiz = temizle_mic(ms_ham), mic_R_temiz = temizle_mic(mr_ham),
          zon_S_ham = zs_ham, zon_R_ham = zr_ham,
          kaynak_dosya = paste0("eucast/", fn), kaynak_sekme = sh, kaynak_satir = r
        )
      }
    }
  }
}
sayisal_tab <- rbindlist(sayisal_kayit)
fwrite(sayisal_tab, file.path(cikti, "01c_eucast_sayisal_kirilma_noktalari.csv"))

# 1d. Liste 1: 26 grup × 11 yıl (2015–2025) sınıflaması (L1A, L2A)
izgara_l1 <- CJ(
  id = seq_len(nrow(atlas_grup_esleme)),
  yil = 2015L:2025L
)
izgara_l1 <- merge(izgara_l1, atlas_grup_esleme[, .(id = .I, patojen, grup, eucast_aile,
                                                    ears_grup_tanimi_degisti_2020)], by = "id")
izgara_l1[, id := NULL]

# Changes özetini (dış tür bayrağı FALSE olanlar) grup × yıl düzeyinde topla
chg_ozet <- changes_ham[dis_tur_bayrak == FALSE, .(
  mic_degisikligi = any(mic_degisikligi),
  mic_genel = any(mic_degisikligi & !yalniz_menenjit_veya_oral),
  mic_yalniz_endikasyon = any(mic_degisikligi & yalniz_menenjit_veya_oral),
  yalniz_zon = any(yalniz_zon_degisikligi),
  atu_yorum_genel = any(atu_yorum_veya_genel),
  degisiklik_ozeti = paste(unique(paste0("[", surum, " | ", degisiklik_basligi, "] ", degisiklik_metni)), collapse = " ; "),
  kaynak_dosya = paste(unique(kaynak_dosya), collapse = "; "),
  kaynak_sekme = "Changes",
  kaynak_satir = paste(unique(kaynak_satir), collapse = ";")
), by = .(patojen, grup, yil)]

l1_yil <- merge(izgara_l1, chg_ozet, by = c("patojen", "grup", "yil"), all.x = TRUE)
l1_yil[is.na(mic_degisikligi), mic_degisikligi := FALSE]
l1_yil[is.na(mic_genel), mic_genel := FALSE]
l1_yil[is.na(mic_yalniz_endikasyon), mic_yalniz_endikasyon := FALSE]
l1_yil[is.na(yalniz_zon), yalniz_zon := FALSE]
l1_yil[is.na(atu_yorum_genel), atu_yorum_genel := FALSE]
l1_yil[, ears_tanim_olayi := (yil == 2020L) & ears_grup_tanimi_degisti_2020]

# L1A sınıflama kuralı:
#   etkilenen        : genel MIC kırılma noktası / I aralığı değişikliği veya EARS-Net grup tanımı değişikliği
#   kismen_etkilenen : yalnız disk zonu, ATU, doz notu, yorum ya da yalnız yeni endikasyon satırında MIC (Karar 2A)
#   etkilenmeyen     : hiçbiri
# Karar 1A: EUCAST Changes "Dosages" (doz tablosu) değişiklikleri sınıfı DEĞİŞTİRMEZ; aşağıda ayrı işaret sütunu.
l1_yil[, sinif_L1A := fifelse(
  mic_genel | ears_tanim_olayi, "etkilenen",
  fifelse(mic_yalniz_endikasyon | yalniz_zon | atu_yorum_genel, "kismen_etkilenen", "etkilenmeyen")
)]

# Karar 1A (09.12.2026, notlar/19): doz tablosu değişikliği işareti (sınıfa girmez; duyarlılık analizi için)
doz_kayit <- list()
for (fi in seq_len(nrow(eucast_dosyalar))) {
  d <- suppressMessages(read_excel(file.path(dis, "eucast", eucast_dosyalar$dosya[fi]), sheet = "Changes",
                                   col_names = FALSE, col_types = "text"))
  et <- ifelse(is.na(d[[1L]]), "", trimws(gsub("[\r\n]+", " ", d[[1L]])))
  for (s0 in which(grepl("^Dosage", et))) {
    blok <- s0; j <- s0 + 1L
    while (j <= nrow(d) && et[j] == "") { blok <- c(blok, j); j <- j + 1L }   # etiketsiz devam satırları
    for (b in blok) {
      baslik <- "Dosages"
      for (l in trimws(unlist(strsplit(paste(na.omit(unlist(d[b, -1L])), collapse = "\n"), "\r?\n")))) {
        if (!nzchar(l)) next
        if (!grepl("^[•\\-]", l)) { baslik <- l; next }
        madde <- sub("^[•\\-]\\s*", "", l)
        doz_kayit[[length(doz_kayit) + 1L]] <- data.table(yil = eucast_dosyalar$yil[fi], baslik = baslik, madde = madde,
                                                          kaynak = paste0("eucast/", eucast_dosyalar$dosya[fi], " Changes r", b))
      }
    }
  }
}
doz_tab <- rbindlist(doz_kayit)
l1_yil[, c("doz_tablosu_degisti", "doz_tablosu_ozeti") := {
  kod <- trimws(strsplit(atlas_grup_esleme[patojen == .BY$patojen & grup == .BY$grup,
                                            if (.BY$yil <= 2019L) ilaclar_2019 else ilaclar_2020], ",", fixed = TRUE)[[1L]])
  kod <- setdiff(kod, "GEH")   # GEH (yüksek düzey gentamisin tarama) doz tablosunda yer almaz
  x <- doz_tab[yil == .BY$yil]
  hit <- x[vapply(madde, function(m) any(vapply(kod, function(k) grepl(ilac_regex[[k]], m, perl = TRUE), logical(1L))), logical(1L))]
  list(nrow(hit) > 0L, paste(unique(paste0("[", hit$baslik, "] ", hit$madde)), collapse = " ; "))
}, by = .(patojen, grup, yil)]
l1_yil[is.na(kaynak_dosya) & ears_tanim_olayi, `:=`(
  kaynak_dosya = "ecdc/ears-net-reporting-protocol-2021.pdf",
  kaynak_sekme = "PDF s. 9 ve 32 (Tablo 9)",
  kaynak_satir = "Tablo 9"
)]
l1_yil[ears_tanim_olayi & !is.na(kaynak_dosya) & !grepl("ears-net-reporting-protocol", kaynak_dosya),
       kaynak_dosya := paste0(kaynak_dosya, "; ecdc/ears-net-reporting-protocol-2021.pdf")]
setorder(l1_yil, patojen, grup, yil)
fwrite(l1_yil, file.path(cikti, "01_standart_etkilenen_gruplar_yillik.csv"))

# Grup düzeyinde özet (L2A birincil = v9.0 [2019] + EARS-Net 2020 grup tanımı; v10.0 yeni I sınırı ayrıca bayraklı)
v10_I_metin <- paste(rbindlist(v10_yeni_I_maddeler)$metin, collapse = "\n")
l1_ozet <- l1_yil[, .(
  birincil_v9_2019_sinif = sinif_L1A[yil == 2019L],
  ears_2020_grup_degisti = any(ears_tanim_olayi),
  birincil_L2A_sinif = fifelse(
    sinif_L1A[yil == 2019L] == "etkilenen" | any(ears_tanim_olayi), "etkilenen",
    fifelse(sinif_L1A[yil == 2019L] == "kismen_etkilenen", "kismen_etkilenen", "etkilenmeyen")
  ),
  v10_2020_mic_degisti = mic_degisikligi[yil == 2020L],
  doz_tablosu_2019 = doz_tablosu_degisti[yil == 2019L],
  etkilenen_yillar_2015_2018 = paste(yil[yil <= 2018L & sinif_L1A == "etkilenen"], collapse = ","),
  etkilenen_yillar_2019_2025 = paste(yil[yil >= 2019L & sinif_L1A == "etkilenen"], collapse = ","),
  kismen_yillar_2019_2025    = paste(yil[yil >= 2019L & sinif_L1A == "kismen_etkilenen"], collapse = ","),
  kaynak_ozeti = paste(na.omit(unique(kaynak_dosya[sinif_L1A != "etkilenmeyen"])), collapse = " ; ")
), by = .(patojen, grup)]
fwrite(l1_ozet, file.path(cikti, "01_standart_etkilenen_gruplar.csv"))

# ==============================================================================
# 2 & 5. LİSTE 2 (EUCAST GEÇİŞ YILLARI · L3A) VE LİSTE 5 (METAVERİ · L6A)
#        ECDC ÜLKE ÖZETLERİ (B1–B4) — SIKI KÖRLÜK KORUMALI AYRIŞTIRICI
# ==============================================================================

korluk_yasak_re <- "(?i)(resistant|susceptible|carbapenem|fluoroquinolone|cephalosporin|aminoglycoside|mrsa|vancomycin|penicillin|macrolide|ceftazidime|piperacillin)"

ecdc_raporlar <- data.table(
  rapor_kodu  = c("B1", "B2", "B3", "B4"),
  oncelik     = c(1L, 2L, 3L, 4L), # L6A: en yeni rapor (en yüksek öncelik) esas alınır
  dosya       = c(
    "ecdc/Country_summaries-AER-EARS-Net_2019.pdf",
    "ecdc/AER_EARS-Net_2020_country-summaries.pdf",
    "ecdc/antimicrobial-resistance-annual-epidemiological-report-country-summaries-2024-data.pdf",
    "ecdc/EARS-Net-AER-All-Countries-2026.pdf"
  ),
  bas_sayfa   = c(1L, 1L, 1L, 1L),
  son_sayfa   = c(59L, 57L, 146L, 146L),
  adim        = c(2L, 2L, 5L, 5L),
  yil_bas     = c(2015L, 2016L, 2020L, 2021L),
  yil_son     = c(2019L, 2020L, 2024L, 2025L)
)

# Yardımcı: metin satırından 5 yıllık değer token'larını ayıkla
ayikla_5_deger <- function(metin) {
  # Önce dipnot üst simgesi olabilecek ayrı tek harfleri değil, bitişik tokenları böl
  tok <- unlist(strsplit(trimws(metin), "\\s+"))
  tok <- tok[nzchar(tok)]
  # Başta kalan yalnız dipnot harfini (ör. "c  20  22  21  20  48") temizle
  if (length(tok) == 6L && grepl("^[a-f\\*]$", tok[1])) tok <- tok[-1]
  # "Medium - High" gibi ayrık tireyi birleştir
  if (length(tok) > 5L) {
    m <- paste(tok, collapse = " ")
    m <- gsub("Medium\\s*[-–]\\s*High", "Medium-High", m)
    tok <- unlist(strsplit(m, "\\s+"))
  }
  if (length(tok) != 5L) return(rep(NA_character_, 5L))
  tok
}

standartlastir_deger <- function(ham, tur = c("sayi", "temsiliyet")) {
  tur <- match.arg(tur)
  if (is.na(ham) || !nzchar(trimws(ham))) return(NA_character_)
  s <- trimws(ham)
  # Sondaki dipnot işaretlerini (*, a, b, c, d) temizle (Unknown* -> Unknown, 100* -> 100, 58b -> 58)
  s_temiz <- sub("[\\*a-d]+$", "", s)
  if (tolower(s_temiz) %in% c("unknown", "nd", "na", "-", "—", "n/a")) return("bilinmiyor")
  if (tur == "sayi") {
    s_temiz <- gsub(",", ".", s_temiz, fixed = TRUE)
    val <- suppressWarnings(as.numeric(s_temiz))
    if (is.na(val)) return(paste0("BELIRSIZ:", ham))
    return(as.character(val))
  }
  # Temsiliyet: High, Medium, Medium-High, Low, Poor
  s_temiz
}

# Tür satır adları (B3'teki "Peudomonas aeruginosa" yazım hatası dahil)
tur_desenleri <- c(
  "Escherichia coli"         = "^(Escherichia coli|E\\. coli)\\b",
  "Klebsiella pneumoniae"    = "^(Klebsiella pneumoniae|K\\. pneumoniae)\\b",
  "Pseudomonas aeruginosa"   = "^(Pseudomonas aeruginosa|Peudomonas aeruginosa|P\\. aeruginosa)\\b",
  "Acinetobacter spp."       = "^Acinetobacter(\\s+spp\\.)?\\b",
  "Staphylococcus aureus"    = "^(Staphylococcus aureus|S\\. aureus)\\b",
  "Streptococcus pneumoniae" = "^(Streptococcus pneumoniae|S\\. pneumoniae)\\b",
  "Enterococcus faecalis"    = "^(Enterococcus faecalis|E\\. faecalis)\\b",
  "Enterococcus faecium"     = "^(Enterococcus faecium|E\\. faecium)\\b"
)

meta_kayit <- list()
mk_n <- 0L
korluk_sayac <- 0L

ekle_meta <- function(rapor_kodu, oncelik, dosya, sayfa, satir_no, iso3, ag, degisken, yillar, ham_vec, tur_tipi) {
  for (k in seq_along(yillar)) {
    if (is.na(ham_vec[k]) || !nzchar(trimws(ham_vec[k]))) next
    mk_n <<- mk_n + 1L
    meta_kayit[[mk_n]] <<- data.table(
      rapor_kodu   = rapor_kodu,
      oncelik      = oncelik,
      iso3         = iso3,
      yil          = yillar[k],
      ag           = ag,
      degisken     = degisken,
      deger        = standartlastir_deger(ham_vec[k], tur_tipi),
      ham_deger    = ham_vec[k],
      kaynak_dosya = dosya,
      kaynak_sayfa = sayfa,
      kaynak_satir = satir_no
    )
  }
}

# Yardımcı: belirli y-bandındaki değer sözcüklerini 5 yıl sütununun x-merkezlerine eşle
esle_5_sutun <- function(vw, yr_xc, max_uzak = 30) {
  res <- rep(NA_character_, 5L)
  if (nrow(vw) == 0L) return(res)
  vw <- vw[order(left)]
  for (i in seq_len(nrow(vw))) {
    d <- abs(vw$xc[i] - yr_xc)
    k <- which.min(d)
    if (d[k] <= max_uzak) {
      t_k <- trimws(vw$text[i])
      res[k] <- if (is.na(res[k])) t_k else paste0(res[k], "-", t_k)
    }
  }
  gsub("--+", "-", res)
}

for (ri in seq_len(nrow(ecdc_raporlar))) {
  rk   <- ecdc_raporlar$rapor_kodu[ri]
  onc  <- ecdc_raporlar$oncelik[ri]
  df   <- ecdc_raporlar$dosya[ri]
  yol  <- file.path(dis, df)
  pgs  <- seq(ecdc_raporlar$bas_sayfa[ri], ecdc_raporlar$son_sayfa[ri], by = ecdc_raporlar$adim[ri])
  yrs  <- seq(ecdc_raporlar$yil_bas[ri], ecdc_raporlar$yil_son[ri])

  for (p in pgs) {
    raw_tsv <- system2(pdftotext_bin, c("-tsv", "-f", as.character(p), "-l", as.character(p), shQuote(yol), "-"), stdout = TRUE)
    dt <- fread(text = paste(raw_tsv, collapse = "\n"), sep = "\t", quote = "", na.strings = NULL, encoding = "UTF-8")
    w  <- dt[level == 5L & !is.na(text) & nzchar(trimws(text))]
    # SIKI KÖRLÜK DENETİMİ: sayfa tek bir direnç/antibiyotik kelimesi bile içermemeli
    if (any(grepl(korluk_yasak_re, w$text, perl = TRUE))) {
      stop("KÖRLÜK İHLALİ KORUMASI: ", df, " sayfa ", p, " üzerinde direnç/antibiyotik terimi tespit edildi!")
    }
    korluk_sayac <- korluk_sayac + 1L

    w[, `:=`(xc = left + width / 2, yc = top + height / 2, right = left + width)]

    # Ülke adı: sayfanın en üst satırındaki sözcükler
    w_ust <- w[order(top, left)]
    y0    <- min(w_ust$top)
    ulke_adi <- paste(w_ust[abs(top - y0) <= 5][order(left)]$text, collapse = " ")
    iso_idx  <- which(tolower(ulke_sozluk$ad_en) == tolower(ulke_adi))
    if (length(iso_idx) != 1L) stop("Ülke adı eşleştirilemedi: '", ulke_adi, "' (", df, " s.", p, ")")
    iso3_k <- ulke_sozluk$iso3[iso_idx]

    # Görsel satırları oluştur (küçük üst simge dipnotlar ana satırla birleşmesin diye height >= 5.5 ile kümele)
    w_ana <- w[order(yc, left)]
    w_ana[, ygrp := cumsum(c(TRUE, diff(yc) > 4.5))]
    satir_ozet <- w_ana[, .(
      y_ort = mean(yc), y_min = min(top), y_max = max(top + height),
      metin = paste(text[order(left)], collapse = " ")
    ), by = ygrp]

    # Üç metaveri tablosunun başlık y-konumları
    t1_sat <- satir_ozet[grepl("(?i)(Coverage and representativeness|Population and hospitals contributing)", metin, perl = TRUE)][1L]
    t2_sat <- satir_ozet[grepl("(?i)Laboratories contributing data", metin, perl = TRUE)][1L]
    t3_sat <- satir_ozet[grepl("(?i)Annual number of reporting laboratories", metin, perl = TRUE)][1L]
    if (anyNA(c(t1_sat$y_ort, t2_sat$y_ort, t3_sat$y_ort))) stop("Tablo başlıkları bulunamadı: ", df, " s.", p)

    # --- TABLO 1: Nüfus kapsamı, temsiliyetler, kan kültürü ---
    w_t1 <- w[yc > t1_sat$y_max & yc < t2_sat$y_min]
    yr1_w <- w_t1[text %in% as.character(yrs)][order(yc, left)]
    # İlk 5 yıl başlığını aynı satırdan al
    yr1_y <- yr1_w[, .N, by = .(yb = round(yc / 4) * 4)][N >= 5L][order(yb)][1L]$yb
    yr1_hdr <- yr1_w[abs(round(yc / 4) * 4 - yr1_y) <= 4][order(left)]
    yr1_hdr <- yr1_hdr[!duplicated(text)]
    if (nrow(yr1_hdr) != 5L) stop("Tablo 1 yıl başlıkları bulunamadı: ", df, " s.", p)
    yr1_xc <- yr1_hdr$xc
    yr1_x0 <- min(yr1_hdr$left) - 18

    # Tablo 1 gövde satırları (dipnot satırlarını dışla)
    t1_satirlar <- satir_ozet[y_ort > max(yr1_hdr$top + yr1_hdr$height) & y_ort < t2_sat$y_min]
    aktif_param <- NA_character_
    aktif_tip   <- "sayi"
    onceki_bos_vals <- rep(NA_character_, 5L)
    onceki_bos_y    <- NA_integer_

    for (si in seq_len(nrow(t1_satirlar))) {
      yg <- t1_satirlar$ygrp[si]
      rw <- w_ana[ygrp == yg]
      lbl <- paste(rw[left < yr1_x0][order(left)]$text, collapse = " ")
      # Dipnot bloğu başladıysa Tablo 1 biter
      if (grepl("(?i)^(\\*|ND:|NA:|For data reported|a\\s+Not including|a\\s+Calculated)", lbl, perl = TRUE)) break
      # Değer sözcükleri (yalnız tek harf üst simge dipnotları hariç)
      vw <- rw[left >= yr1_x0 & !(grepl("^[a-f\\*]$", text) & height < 7.5)]
      vals <- esle_5_sutun(vw, yr1_xc)
      y_tag <- as.integer(round(t1_satirlar$y_ort[si]))

      if (grepl("(?i)^Estimated national population coverage", lbl, perl = TRUE)) {
        aktif_param <- "nufus_kapsami_yuzde"; aktif_tip <- "sayi"
        ekle_meta(rk, onc, df, p, y_tag, iso3_k, "genel", aktif_param, yrs, vals, aktif_tip)
        onceki_bos_vals <- rep(NA_character_, 5L)
      } else if (grepl("(?i)^Geographical representativeness", lbl, perl = TRUE)) {
        aktif_param <- "temsiliyet_cografi"; aktif_tip <- "temsiliyet"
        ekle_meta(rk, onc, df, p, y_tag, iso3_k, "genel", aktif_param, yrs, vals, aktif_tip)
        onceki_bos_vals <- rep(NA_character_, 5L)
      } else if (grepl("(?i)^Hospital representativeness", lbl, perl = TRUE)) {
        aktif_param <- "temsiliyet_hastane"; aktif_tip <- "temsiliyet"
        ekle_meta(rk, onc, df, p, y_tag, iso3_k, "genel", aktif_param, yrs, vals, aktif_tip)
        onceki_bos_vals <- rep(NA_character_, 5L)
      } else if (grepl("(?i)^(Patient and )?Isolate (sample )?representativeness", lbl, perl = TRUE)) {
        aktif_param <- "temsiliyet_izolat"; aktif_tip <- "temsiliyet"
        ekle_meta(rk, onc, df, p, y_tag, iso3_k, "genel", aktif_param, yrs, vals, aktif_tip)
        onceki_bos_vals <- rep(NA_character_, 5L)
      } else if (grepl("(?i)^Blood culture sets", lbl, perl = TRUE)) {
        aktif_param <- "kan_kulturu_1000_hasta_gunu"; aktif_tip <- "sayi"
        ekle_meta(rk, onc, df, p, y_tag, iso3_k, "genel", aktif_param, yrs, vals, aktif_tip)
        onceki_bos_vals <- rep(NA_character_, 5L)
      } else if (!is.na(aktif_param) && grepl("(?i)Laboratories collecting", lbl, perl = TRUE)) {
        ag_k <- if (grepl("(?i)pneumoniae", lbl, perl = TRUE)) "s_pneumoniae" else "diger_turler"
        if (all(is.na(vals)) && !all(is.na(onceki_bos_vals))) {
          vals <- onceki_bos_vals; y_tag <- onceki_bos_y
        }
        ekle_meta(rk, onc, df, p, y_tag, iso3_k, ag_k, aktif_param, yrs, vals, aktif_tip)
        onceki_bos_vals <- rep(NA_character_, 5L)
      } else if (!nzchar(trimws(lbl)) && any(!is.na(vals))) {
        # B2 Fransa'da değerler etiketin hemen üstündeki boş satırda çıkabilir
        onceki_bos_vals <- vals; onceki_bos_y <- y_tag
      }
    }

    # --- TABLO 2: EUCAST kullanımı (%) ve EQA katılımı (%) ---
    w_t2 <- w[yc > t2_sat$y_max & yc < t3_sat$y_min]
    yr2_w <- w_t2[text %in% as.character(yrs)][order(yc, left)]
    yr2_y <- yr2_w[, .N, by = .(yb = round(yc / 4) * 4)][N >= 5L][order(yb)][1L]$yb
    yr2_hdr <- yr2_w[abs(round(yc / 4) * 4 - yr2_y) <= 4][order(left)]
    yr2_hdr <- yr2_hdr[!duplicated(text)]
    if (nrow(yr2_hdr) != 5L) stop("Tablo 2 yıl başlıkları bulunamadı: ", df, " s.", p)
    yr2_xc <- yr2_hdr$xc
    yr2_x0 <- min(yr2_hdr$left) - 18
    yr2_bot <- max(yr2_hdr$top + yr2_hdr$height)

    # İki satır etiketinin dikey konumları (EUCAST vs EQA sırası B1 ile B2–B4 arasında ters)
    lbl_t2 <- w_t2[yc > yr2_bot & left < yr2_x0]
    y_euc  <- lbl_t2[grepl("(?i)^EUCAST", text, perl = TRUE)][order(yc)][1L]$yc
    y_eqa  <- lbl_t2[grepl("(?i)^participating", text, perl = TRUE)][order(yc)][1L]$yc
    # Dipnot başlangıcı (değer bandının alt sınırı)
    t2_dip <- satir_ozet[y_ort > max(c(y_euc, y_eqa), na.rm = TRUE) + 4 & y_ort < t3_sat$y_min &
                           grepl("(?i)^(\\*|a\\s+Starting|NA:|ND:|EQA:|For more)", metin, perl = TRUE)]
    y_t2_son <- if (nrow(t2_dip) > 0L) min(t2_dip$y_min) - 1 else t3_sat$y_min

    # İki parametreyi yukarıdan aşağı sırala ve kendi dikey bantlarındaki değerleri al
    p2_tab <- data.table(deg = c("eucast_yuzde", "eqa_yuzde"), y_ref = c(y_euc, y_eqa))[!is.na(y_ref)][order(y_ref)]
    if (nrow(p2_tab) == 2L) {
      # Her parametrenin değer satırı ya üst satırında ya da iki etiket satırının ortasında yer alır
      y_sinir <- mean(p2_tab$y_ref) + 2
      v1 <- w_t2[yc > yr2_bot & yc < y_sinir & left >= yr2_x0 & !(grepl("^[a-f\\*]$", text) & height < 7.5)]
      v2 <- w_t2[yc >= y_sinir & yc < y_t2_son & left >= yr2_x0 & !(grepl("^[a-f\\*]$", text) & height < 7.5)]
      ekle_meta(rk, onc, df, p, as.integer(round(p2_tab$y_ref[1L])), iso3_k, "genel", p2_tab$deg[1L], yrs, esle_5_sutun(v1, yr2_xc), "sayi")
      ekle_meta(rk, onc, df, p, as.integer(round(p2_tab$y_ref[2L])), iso3_k, "genel", p2_tab$deg[2L], yrs, esle_5_sutun(v2, yr2_xc), "sayi")
    }

    # --- TABLO 3: YALNIZ raporlayan laboratuvar sayısı (Labs) — Isolates ve ICU okunmaz! ---
    t3_dip <- satir_ozet[y_ort > t3_sat$y_max &
                           grepl("(?i)^(Proportion of isolates|Percentage of isolates|\\* Number of laboratories|Labs: laboratories|ICU: intensive)", metin, perl = TRUE)]
    y_t3_son <- if (nrow(t3_dip) > 0L) min(t3_dip$y_min) - 1 else max(w$yc) + 10

    w_t3 <- w[yc > t3_sat$y_max & yc < y_t3_son]
    labs_hdr <- w_t3[grepl("^Labs?\\.?$", text)][order(yc, left)]
    labs_y   <- labs_hdr[, .N, by = .(yb = round(yc / 4) * 4)][N >= 5L][order(yb)][1L]$yb
    labs_hdr <- labs_hdr[abs(round(yc / 4) * 4 - labs_y) <= 4][order(left)]
    if (nrow(labs_hdr) != 5L) stop("Tablo 3'te 5 Labs başlığı bulunamadı: ", df, " s.", p)

    lab_left  <- labs_hdr$left
    lab_right <- labs_hdr$right
    lab_xc    <- labs_hdr$xc
    lab_bot   <- max(labs_hdr$top + labs_hdr$height)
    sp_x_max  <- lab_left[1L] - 10

    # Tür satırlarını sol etiket sütununda bul
    sp_satirlar <- satir_ozet[y_ort > lab_bot & y_ort < y_t3_son]
    sp_bul <- list()
    for (sp_nm in names(tur_desenleri)) {
      for (si in seq_len(nrow(sp_satirlar))) {
        rw <- w_ana[ygrp == sp_satirlar$ygrp[si] & left < sp_x_max]
        lbl <- paste(rw[order(left)]$text, collapse = " ")
        if (grepl(tur_desenleri[[sp_nm]], lbl, perl = TRUE)) {
          sp_bul[[sp_nm]] <- sp_satirlar$y_ort[si]
          break
        }
      }
    }
    if (length(sp_bul) > 0L) {
      sp_dt <- data.table(sp = names(sp_bul), y = as.numeric(unlist(sp_bul)))[order(y)]
      for (si in seq_len(nrow(sp_dt))) {
        y_lo <- sp_dt$y[si] - 5
        y_hi <- if (si < nrow(sp_dt)) min(sp_dt$y[si] + 9, sp_dt$y[si + 1L] - 3) else min(sp_dt$y[si] + 9, y_t3_son)
        rw_v <- w_t3[yc >= y_lo & yc <= y_hi]
        lab_vals <- rep(NA_character_, 5L)
        for (k in 1:5) {
          # YALNIZ Labs sütununun dar x-penceresi: soldaki ICU ve sağdaki Isolates sütununa taşmaz
          cand <- rw_v[xc >= (lab_left[k] - 6) & xc <= (lab_right[k] + 10) &
                         !(grepl("^[a-f\\*]$", text) & height < 7.5)]
          if (nrow(cand) > 0L) {
            cand <- cand[order(abs(xc - lab_xc[k]))]
            lab_vals[k] <- cand$text[1L]
          }
        }
        deg_ad <- paste0("lab_sayisi_", gsub("[^a-z]+", "_", tolower(sp_dt$sp[si])))
        deg_ad <- sub("_$", "", deg_ad)
        ekle_meta(rk, onc, df, p, as.integer(round(sp_dt$y[si])), iso3_k, "genel", deg_ad, yrs, lab_vals, "sayi")
      }
    }
  }
}

meta_ham <- rbindlist(meta_kayit)

# Belçika ve Fransa'da iki ağ (diger_turler vs s_pneumoniae) varsa:
#   ana ülke satırı için ag = "diger_turler" (Ek 1 E1.4 ile uyumlu); s_pneumoniae ayrı satırda korunur.
# Örtüşen yıllarda raporlar arası farkları kaydet (L6A)
fark_tab <- meta_ham[, {
  u <- unique(deger[!is.na(deger)])
  if (length(u) > 1L) {
    .(
      raporlar    = paste(rapor_kodu, collapse = " | "),
      degerler    = paste(deger, collapse = " | "),
      ham_degerler = paste(ham_deger, collapse = " | "),
      kaynaklar   = paste0(kaynak_dosya, " s.", kaynak_sayfa, " L", kaynak_satir, collapse = " | "),
      secilen_rapor = rapor_kodu[which.max(oncelik)],
      secilen_deger = deger[which.max(oncelik)]
    )
  }
}, by = .(iso3, yil, ag, degisken)]
fwrite(fark_tab, file.path(cikti, "05b_metaveri_rapor_farklari.csv"))

# L6A: her (iso3, yil, degisken) için en yeni rapor (en yüksek öncelik) esas alınır;
# yeni raporda Belçika/Fransa iki ağa bölündüyse eski raporun tekil "genel" satırı düşürülür.
meta_ham[, max_onc := max(oncelik), by = .(iso3, yil, degisken)]
meta_nihai <- meta_ham[oncelik == max_onc][, max_onc := NULL]
setorder(meta_nihai, iso3, yil, degisken, ag)
meta_nihai <- meta_nihai[, .SD[1L], by = .(iso3, yil, ag, degisken)]
fwrite(meta_nihai, file.path(cikti, "05_metaveri_ecdc.csv"))

# L6A: Ek 1 E1.4 tablolarıyla (rehberler/05-Ek1-veri-onbilgileri.pdf, s. 27–30) otomatik karşılaştırma
# (Nüfus kapsamı %, E. coli raporlayan laboratuvar sayısı, kan kültürü seti / 1000 hasta-günü)
ek1_pdf <- file.path(kok, "rehberler", "05-Ek1-veri-onbilgileri.pdf")
ek1_sat <- system2(pdftotext_bin, c("-layout", "-f", "27", "-l", "30", shQuote(ek1_pdf), "-"), stdout = TRUE)
ek1_tablo_oku <- function(satirlar, bas_re, bit_re, yillar, degisken_ad) {
  b1 <- grep(bas_re, satirlar)[1L]
  if (is.na(b1)) return(data.table())
  b2 <- if (nzchar(bit_re)) grep(bit_re, satirlar[(b1 + 1L):length(satirlar)])[1L] else NA_integer_
  son <- if (is.na(b2)) length(satirlar) else b1 + b2 - 1L
  alt <- satirlar[(b1 + 1L):son]
  kayit <- list(); n <- 0L
  for (li in seq_along(alt)) {
    ln <- trimws(alt[li])
    if (!nzchar(ln)) next
    # Türkçe ülke adıyla eşleştir (en uzun ad önce; "Birleşik Krallık" iki kelimeli)
    esl <- which(vapply(ulke_sozluk$ad_tr, function(u) startsWith(ln, paste0(u, " ")), logical(1L)))
    if (length(esl) != 1L) next
    u_ad <- ulke_sozluk$ad_tr[esl]
    rest <- trimws(substring(ln, nchar(u_ad) + 1L))
    toks <- unlist(strsplit(rest, "\\s+"))
    if (length(toks) != length(yillar)) next
    for (k in seq_along(yillar)) {
      ham_e <- toks[k]
      st_e <- if (ham_e %in% c("B", "ND", "—", "-")) "bilinmiyor"
              else if (grepl("\\?", ham_e)) paste0("BELIRSIZ_EK1:", ham_e)
              else as.character(suppressWarnings(as.numeric(gsub(",", ".", ham_e, fixed = TRUE))))
      n <- n + 1L
      kayit[[n]] <- data.table(
        iso3 = ulke_sozluk$iso3[esl], yil = yillar[k], degisken = degisken_ad,
        ek1_deger = st_e, ek1_ham = ham_e
      )
    }
  }
  rbindlist(kayit)
}
ek1_birlesik <- rbindlist(list(
  ek1_tablo_oku(ek1_sat, "Tahmini ulusal nüfus kapsamı", "Tablo notları:", 2015L:2025L, "nufus_kapsami_yuzde"),
  ek1_tablo_oku(ek1_sat, "Raporlayan laboratuvar sayısı \\(E\\. coli\\)", "Temsiliyet dereceleri", 2015L:2025L, "lab_sayisi_escherichia_coli"),
  ek1_tablo_oku(ek1_sat, "Kan kültürü seti / 1000 hasta-günü", "", 2015L:2020L, "kan_kulturu_1000_hasta_gunu")
), fill = TRUE)

# Belçika ve Fransa'da Ek 1 pnömokok dışı ağı (diger_turler) raporlar; diğer ülkelerde ag = "genel"
ecdc_ana <- meta_nihai[ag %in% c("genel", "diger_turler")]
setorder(ecdc_ana, iso3, yil, degisken, ag) # diger_turler önce (alfabetik: d < g)
ecdc_ana <- ecdc_ana[, .SD[1L], by = .(iso3, yil, degisken)]

ek1_kars <- merge(ek1_birlesik, ecdc_ana[, .(iso3, yil, degisken, ecdc_deger = deger,
                                             ecdc_ham = ham_deger, ecdc_rapor = rapor_kodu,
                                             kaynak_dosya, kaynak_sayfa, kaynak_satir)],
                  by = c("iso3", "yil", "degisken"), all.x = TRUE)
ek1_kars[, celiski := is.na(ecdc_deger) | (ek1_deger != ecdc_deger)]
ek1_kars[, karar_L6A := fifelse(celiski, "ECDC_esas_alinir", "uyumlu")]
fwrite(ek1_kars[celiski == TRUE], file.path(cikti, "05c_metaveri_ek1_karsilastirma.csv"))

# Liste 2: Ülkelerin EUCAST geçiş yılları (L3A)
l2 <- meta_nihai[degisken == "eucast_yuzde" & ag == "genel",
                 .(iso3, yil, eucast_yuzde_ham = ham_deger,
                   eucast_yuzde = suppressWarnings(as.numeric(fifelse(deger == "bilinmiyor", NA_character_, deger))),
                   kaynak_dosya, kaynak_sayfa, kaynak_satir)]
setorder(l2, iso3, yil)
l2[, onceki_eucast := shift(eucast_yuzde, 1L), by = iso3]
l2[, eucast_fark   := eucast_yuzde - onceki_eucast]
# L3A: v9.0 için ortak 2019 (duyarlılık 2020) + CLSI->EUCAST geçişleri ayrı tanım olayı
l2[, v9_ortak_gecis_yili := 2019L]
l2[, v9_duyarlilik_yili  := 2020L]
# CLSI -> EUCAST geçiş olayının eşiği ONAYLANMADI (notlar/18 madde 2). Üç aday kural yan yana yazılır;
# hangisinin kullanılacağına Paket 4'te karar verilir. Hiçbiri şimdilik "birincil" değildir.
#   aday_A_5puan       : önceki pay < 100 ve (artış >= 5 puan ya da pay = 100)  [06a'nın ilk sürümündeki kural]
#   aday_B_buyuk_sicrama: önceki pay < 100 ve (artış >= 20 puan ya da pay %50 eşiğini aşağıdan yukarı geçti)
#   aday_C_100e_ulasma : önceki pay < 100 ve pay = 100
# 2019 bileşim olayı: ECDC ülke özetlerindeki dipnota göre 2019 verisinden itibaren EARS-Net yalnız EUCAST ya da
# EUCAST uyumlu yöntem kullanan laboratuvarları kabul ediyor; 2019'da %100'e çıkış laboratuvar bileşimi değişikliğidir.
l2[, onceki_var := !is.na(onceki_eucast) & !is.na(eucast_yuzde) & onceki_eucast < 100]
l2[, aday_A_5puan        := onceki_var & (eucast_fark >= 5 | eucast_yuzde == 100)]
l2[, aday_B_buyuk_sicrama := onceki_var & (eucast_fark >= 20 | (onceki_eucast < 50 & eucast_yuzde >= 50))]
l2[, aday_C_100e_ulasma  := onceki_var & eucast_yuzde == 100]
l2[, bilesim_olayi_2019  := onceki_var & yil == 2019L & eucast_yuzde == 100]
l2[, onceki_var := NULL]
l2[, gecis_aciklama := fifelse(
  aday_A_5puan | aday_B_buyuk_sicrama | aday_C_100e_ulasma,
  sprintf("EUCAST payı %.1f%% -> %.1f%%", onceki_eucast, eucast_yuzde),
  ""
)]
fwrite(l2, file.path(cikti, "02_eucast_gecis_yillari.csv"))

# ==============================================================================
# 3. LİSTE 3 · HASTANE BAĞLANTISI SINIFI (H2 · L4A — Cassini ve ark. 2019)
# ==============================================================================
# Kaynak: Cassini et al. (2019) Lancet Infect Dis 19:56–66 (PMC6300481),
# Supplementary appendix (data/external/cassini/mmc1.pdf), PDF s. 217 (basılı s. 216).
# Ana metin Tablo 1 (PMC6300481) olgu sayıları yalnız vaka-ağırlıklı patojen ortalaması için kullanılır.
# L4A kuralı: sağlık hizmetiyle ilişkili enfeksiyon (HAI) payı >= %50 -> "hastane_kaynakli",
# < %50 -> "toplum_agirlikli". Cassini'de doğrudan yer almayan 5 ATLAS grubu için
# L4_EK_GRUP_KURALI seçeneği ("vaka_agirlikli" | "agirliksiz" | "yalniz_dogrudan") uygulanır;
# şeffaflık için üç sütun da çıktıya yazılır.

L4_EK_GRUP_KURALI <- "vaka_agirlikli"

cassini_pdf <- file.path(dis, "cassini", "mmc1.pdf")
if (!file.exists(cassini_pdf)) {
  stop("Eksik ek dosya: data/external/cassini/mmc1.pdf.")
}

cas_sat <- system2(pdftotext_bin, c("-layout", "-f", "217", "-l", "217", shQuote(cassini_pdf), "-"), stdout = TRUE)

# PDF s. 217 (basılı s. 216) içinden tüm kural ve yüzdeleri programatik olarak oku ve doğrula
bul_satir <- function(re) {
  i <- grep(re, cas_sat, perl = TRUE)
  if (length(i) == 0L) stop("Cassini PDF s. 217'de beklenen satır bulunamadı: ", re)
  i[1L]
}
s_spn  <- bul_satir("All S\\. pneumoniae")
if (!grepl("100% community-associated", paste(cas_sat[s_spn:min(length(cas_sat), s_spn + 2L)], collapse = " "))) {
  stop("Cassini PDF s. 217'de S. pneumoniae %100 CAI ifadesi doğrulanamadı.")
}
s_carb <- bul_satir("All infections resistant to carbapenems")
s_aci  <- bul_satir("Acinetobacter spp\\.")
s_pse  <- bul_satir("Pseudomonas aeruginosa")
s_enc  <- bul_satir("Enterococcus faecalis and E\\. faecium")

s_res  <- bul_satir("The resulting HAI proportions were:")

yuzde_cikar <- function(bas_re) {
  i_rel <- grep(bas_re, cas_sat[s_res:length(cas_sat)], perl = TRUE)
  if (length(i_rel) == 0L) stop("Cassini sonuç bölümünde başlık bulunamadı: ", bas_re)
  i <- s_res + i_rel[1L] - 1L
  pencere <- cas_sat[i:min(length(cas_sat), i + 3L)]
  j <- grep("([0-9]+)%\\s*\\([0-9]+-[0-9]+%\\)\\s*were considered HAIs", pencere, perl = TRUE)[1L]
  if (is.na(j)) stop("Cassini HAI yüzdesi ayrıştırılamadı: ", bas_re)
  sat_no <- i + j - 1L
  val <- as.numeric(sub("^.*?\\b([0-9]+)%.*$", "\\1", cas_sat[sat_no], perl = TRUE))
  ga  <- sub("^.*\\(([0-9]+-[0-9]+%)\\).*$", "\\1", cas_sat[sat_no], perl = TRUE)
  list(yuzde = val, ga = ga, satir = sat_no)
}

cas_kp3g <- yuzde_cikar("Third-generation cephalosporin-resistant Klebsiella pneumoniae")
cas_ec3g <- yuzde_cikar("Third-generation cephalosporin-resistant Escherichia coli")
cas_mrsa <- yuzde_cikar("Meticillin-resistant Staphylococcus aureus:")
stopifnot(cas_kp3g$yuzde == 68, cas_ec3g$yuzde == 43, cas_mrsa$yuzde == 68)

# Cassini (2019) PMC6300481 Tablo 1 ortanca olgu sayıları (patojen düzeyi vaka-ağırlıklı ortalama için)
# E. coli: 3GCREC = 297416 (43%), CREC = 2619 (100%), ColREC = 7156 (100%)
# K. pneumoniae: 3GCRKP = 68588 (68%), CRKP = 15947 (100%), ColRKP = 7450 (100%)
ec_ort_agirliksiz   <- mean(c(cas_ec3g$yuzde, 100, 100))
ec_ort_vaka         <- weighted.mean(c(cas_ec3g$yuzde, 100, 100), c(297416, 2619, 7156))
kp_ort_agirliksiz   <- mean(c(cas_kp3g$yuzde, 100, 100))
kp_ort_vaka         <- weighted.mean(c(cas_kp3g$yuzde, 100, 100), c(68588, 15947, 7450))

l3_kayit <- vector("list", nrow(atlas_grup_esleme))
for (gi in seq_len(nrow(atlas_grup_esleme))) {
  pat <- atlas_grup_esleme$patojen[gi]
  grp <- atlas_grup_esleme$grup[gi]

  esleme <- NA_character_; hai_dogrudan <- NA_real_; hai_vaka <- NA_real_; hai_ag <- NA_real_
  ga_str <- ""; sat_str <- ""; not_str <- ""

  if (pat == "Acinetobacter spp.") {
    esleme <- "dogrudan_patojen_varsayimi"; hai_dogrudan <- 100; hai_vaka <- 100; hai_ag <- 100
    sat_str <- paste0("PDF s.217 (s.216) L", s_aci)
    not_str <- "Cassini varsayımı: tüm Acinetobacter spp. %100 HAI"
  } else if (pat == "Pseudomonas aeruginosa") {
    esleme <- "dogrudan_patojen_varsayimi"; hai_dogrudan <- 100; hai_vaka <- 100; hai_ag <- 100
    sat_str <- paste0("PDF s.217 (s.216) L", s_pse)
    not_str <- "Cassini varsayımı: tüm P. aeruginosa %100 HAI"
  } else if (pat %in% c("Enterococcus faecalis", "Enterococcus faecium")) {
    esleme <- "dogrudan_patojen_varsayimi"; hai_dogrudan <- 100; hai_vaka <- 100; hai_ag <- 100
    sat_str <- paste0("PDF s.217 (s.216) L", s_enc)
    not_str <- "Cassini varsayımı: tüm E. faecalis ve E. faecium %100 HAI"
  } else if (pat == "Streptococcus pneumoniae") {
    esleme <- "dogrudan_patojen_varsayimi"; hai_dogrudan <- 0; hai_vaka <- 0; hai_ag <- 0
    sat_str <- paste0("PDF s.217 (s.216) L", s_spn)
    not_str <- "Cassini varsayımı: tüm S. pneumoniae %100 CAI (%0 HAI)"
  } else if (pat == "Staphylococcus aureus" && grp == "Meticillin (MRSA)") {
    esleme <- "dogrudan_kombinasyon_tahmini"; hai_dogrudan <- cas_mrsa$yuzde; hai_vaka <- cas_mrsa$yuzde; hai_ag <- cas_mrsa$yuzde
    ga_str  <- cas_mrsa$ga; sat_str <- paste0("PDF s.217 (s.216) L", cas_mrsa$satir)
    not_str <- "Cassini EARS-Net + PPS düzeltmeli MRSA HAI tahmini"
  } else if (grp == "Carbapenems" && pat %in% c("Escherichia coli", "Klebsiella pneumoniae")) {
    esleme <- "dogrudan_ilac_varsayimi"; hai_dogrudan <- 100; hai_vaka <- 100; hai_ag <- 100
    sat_str <- paste0("PDF s.217 (s.216) L", s_carb)
    not_str <- "Cassini varsayımı: karbapeneme dirençli tüm enfeksiyonlar %100 HAI"
  } else if (pat == "Klebsiella pneumoniae" && grp == "Third-generation cephalosporins") {
    esleme <- "dogrudan_kombinasyon_tahmini"; hai_dogrudan <- cas_kp3g$yuzde; hai_vaka <- cas_kp3g$yuzde; hai_ag <- cas_kp3g$yuzde
    ga_str  <- cas_kp3g$ga; sat_str <- paste0("PDF s.217 (s.216) L", cas_kp3g$satir)
    not_str <- "Cassini EARS-Net + PPS düzeltmeli 3GCRKP HAI tahmini"
  } else if (pat == "Escherichia coli" && grp == "Third-generation cephalosporins") {
    esleme <- "dogrudan_kombinasyon_tahmini"; hai_dogrudan <- cas_ec3g$yuzde; hai_vaka <- cas_ec3g$yuzde; hai_ag <- cas_ec3g$yuzde
    ga_str  <- cas_ec3g$ga; sat_str <- paste0("PDF s.217 (s.216) L", cas_ec3g$satir)
    not_str <- "Cassini EARS-Net + PPS düzeltmeli 3GCREC HAI tahmini"
  } else if (pat == "Klebsiella pneumoniae") {
    esleme <- "patojen_ortalamasi"; hai_dogrudan <- NA_real_; hai_vaka <- round(kp_ort_vaka, 2); hai_ag <- round(kp_ort_agirliksiz, 2)
    sat_str <- paste0("PDF s.217 (s.216) L", cas_kp3g$satir, " & L", s_carb, " + PMC6300481 Tablo 1")
    not_str <- "Cassini'de doğrudan yok; K. pneumoniae kombinasyonlarının (3GCRKP, CRKP, ColRKP) ortalaması"
  } else if (pat == "Escherichia coli") {
    esleme <- "patojen_ortalamasi"; hai_dogrudan <- NA_real_; hai_vaka <- round(ec_ort_vaka, 2); hai_ag <- round(ec_ort_agirliksiz, 2)
    sat_str <- paste0("PDF s.217 (s.216) L", cas_ec3g$satir, " & L", s_carb, " + PMC6300481 Tablo 1")
    not_str <- "Cassini'de doğrudan yok; E. coli kombinasyonlarının (3GCREC, CREC, ColREC) ortalaması"
  } else {
    esleme <- "siniflanmamis"
  }

  sinifla <- function(x) fifelse(is.na(x), "siniflanmamis", fifelse(x >= 50, "hastane_kaynakli", "toplum_agirlikli"))
  s_vaka <- sinifla(hai_vaka)
  s_ag   <- sinifla(hai_ag)
  s_dog  <- sinifla(hai_dogrudan)
  s_ana  <- switch(L4_EK_GRUP_KURALI,
                   vaka_agirlikli = s_vaka,
                   agirliksiz     = s_ag,
                   yalniz_dogrudan = s_dog,
                   stop("Geçersiz L4_EK_GRUP_KURALI: ", L4_EK_GRUP_KURALI))

  l3_kayit[[gi]] <- data.table(
    patojen                 = pat,
    grup                    = grp,
    esleme_turu             = esleme,
    hai_yuzde_dogrudan      = hai_dogrudan,
    hai_ga_95               = ga_str,
    hai_yuzde_vaka_agirlikli = hai_vaka,
    hai_yuzde_agirliksiz    = hai_ag,
    sinif_birincil          = s_ana,
    sinif_vaka_agirlikli    = s_vaka,
    sinif_agirliksiz        = s_ag,
    sinif_yalniz_dogrudan   = s_dog,
    aciklama                = not_str,
    kaynak_dosya            = "cassini/mmc1.pdf",
    kaynak_sayfa_ve_satir   = sat_str,
    # Kanıt türü (notlar/18 madde 3): Cassini'de yalnız 3 birleşim ölçülmüş veriden tahmin edilmiştir
    # (E. coli 3GC, K. pneumoniae 3GC, MRSA); diğerleri yazarların varsayımıdır (%100 ya da %0);
    # "patojen_ortalamasi" satırları ölçülmüş bir tahmin ile varsayımların ortalamasıdır.
    kanit_turu              = switch(esleme,
                                     dogrudan_kombinasyon_tahmini = "olcumden_tahmin",
                                     dogrudan_patojen_varsayimi   = "varsayim",
                                     dogrudan_ilac_varsayimi      = "varsayim",
                                     patojen_ortalamasi           = "turetilmis_olcum_ve_varsayim",
                                     NA_character_)
  )
}
l3 <- rbindlist(l3_kayit)
fwrite(l3, file.path(cikti, "03_hastane_baglantisi_sinifi.csv"))

# ==============================================================================
# 4. LİSTE 4 · ÜLKE–YIL COVID YÜKÜ (H2 · L5A ve Bölüm 8.1)
# ==============================================================================

# 4a. Eurostat demo_mexrt (C1) — ATLAS birincil (2020, 2021, 2022 takvim yılı Ocak–Aralık ortalaması)
c1_sat <- readLines(file.path(dis, "eurostat", "demo_mexrt.tsv"), warn = FALSE)
c1_hdr <- trimws(strsplit(c1_sat[1L], "\t", fixed = TRUE)[[1L]])
c1_bol <- strsplit(c1_sat[-1L], "\t", fixed = TRUE)
c1_mat <- do.call(rbind, c1_bol)
colnames(c1_mat) <- c1_hdr
c1_geo <- trimws(vapply(strsplit(c1_mat[, 1L], ",", fixed = TRUE), function(x) tail(x, 1L), character(1L)))

c1_kayit <- list()
c1_n <- 0L
for (ui in seq_len(nrow(ulke_sozluk))) {
  a2   <- ulke_sozluk$atlas2[ui]
  iso3 <- ulke_sozluk$iso3[ui]
  ri   <- which(c1_geo == a2)
  for (yr in c(2020L, 2021L, 2022L)) {
    c1_n <- c1_n + 1L
    if (length(ri) != 1L) {
      c1_kayit[[c1_n]] <- data.table(
        iso3 = iso3, atlas2 = a2, yil = yr,
        eurostat_asiri_olum_yuzde_ort = NA_real_, n_ay = 0L,
        durum = "bilinmiyor",
        kaynak_dosya = "eurostat/demo_mexrt.tsv", kaynak_satir = NA_integer_
      )
    } else {
      cols <- grep(paste0("^", yr, "-"), colnames(c1_mat), value = TRUE)
      ham_v <- trimws(c1_mat[ri, cols])
      # Eurostat bayraklarını (p, e, b, u vb.) temizle; ':' -> NA
      num_v <- suppressWarnings(as.numeric(sub("\\s*[a-zA-Z]+$", "", fifelse(ham_v == ":", NA_character_, ham_v))))
      n_ok  <- sum(!is.na(num_v))
      c1_kayit[[c1_n]] <- data.table(
        iso3 = iso3, atlas2 = a2, yil = yr,
        eurostat_asiri_olum_yuzde_ort = if (n_ok == 12L) mean(num_v) else NA_real_,
        n_ay = n_ok,
        durum = if (n_ok == 12L) "tam" else "bilinmiyor",
        kaynak_dosya = "eurostat/demo_mexrt.tsv", kaynak_satir = ri + 1L
      )
    }
  }
}
l4a <- rbindlist(c1_kayit)
fwrite(l4a, file.path(cikti, "04a_covid_yuku_eurostat.csv"))

# 4b. ECDC haftalık yoğun bakım yatışları (C2) — ATLAS duyarlılık (2020, 2021, 2022 yıllık toplam)
c2 <- fread(file.path(dis, "ecdc", "hosp_icu_admission_rates.csv"), encoding = "UTF-8")
setnames(c2, 1L, sub("^\ufeff", "", names(c2)[1L]))
c2[, kaynak_satir := .I + 1L]
c2_icu <- c2[indicator == "Weekly new ICU admissions per 100k"]
c2_icu[, yil := as.integer(substr(year_week, 1L, 4L))]
c2_icu <- merge(c2_icu, ulke_sozluk[, .(country = ad_en, iso3)], by = "country", all.x = TRUE)
if (anyNA(c2_icu$iso3)) stop("C2'de eşleşmeyen ülke adı: ", paste(unique(c2_icu[is.na(iso3)]$country), collapse = ", "))

c2_ozet <- c2_icu[yil %in% 2020:2022, .(
  ecdc_icu_100k_yillik_toplam = sum(value, na.rm = TRUE),
  n_hafta = sum(!is.na(value)),
  kaynak_satir_araligi = paste0(min(kaynak_satir), "-", max(kaynak_satir))
), by = .(iso3, yil)]

l4b <- CJ(iso3 = ulke_sozluk$iso3, yil = 2020:2022)
l4b <- merge(l4b, c2_ozet, by = c("iso3", "yil"), all.x = TRUE)
l4b[is.na(n_hafta), n_hafta := 0L]
l4b[, durum := fifelse(n_hafta == 0L, "bilinmiyor", fifelse(n_hafta < 50L, "kismi_yil", "tam"))]
l4b[, kaynak_dosya := "ecdc/hosp_icu_admission_rates.csv"]
fwrite(l4b, file.path(cikti, "04b_covid_yuku_ecdc_icu.csv"))

# 4c. DSÖ aşırı ölüm tahminleri (C4) — GLASS AB/AEA dışı tekrar kümesi (2020 ve 2021 yıllık P-skoru %, Bölüm 8.1)
#     Körlük: glass_hucre.csv'den YALNIZ tekrar ülkelerinin ISO3 listesi okunur (direnç veya N okunmaz).
glass_iso <- unique(fread(file.path(kok, "data", "derived", "glass_hucre.csv"),
                          select = c("iso3", "kullanim"))[kullanim == "tekrar"]$iso3)
glass_iso <- sort(glass_iso)

td <- tempfile("who_gem_")
dir.create(td)
unzip(file.path(dis, "who", "2023-05-19_covid-19_gem.zip"),
      files = "2023-05-19_covid-19_gem/WHO_COVID_Excess_Deaths_EstimatesByCountry.xlsx",
      exdir = td, overwrite = TRUE)
who_xlsx <- file.path(td, "2023-05-19_covid-19_gem", "WHO_COVID_Excess_Deaths_EstimatesByCountry.xlsx")

who_mo <- as.data.table(suppressMessages(read_excel(who_xlsx, sheet = "Deaths by year and month", skip = 12)))
who_mo[, kaynak_satir_ay := .I + 13L]
who_mo <- who_mo[!is.na(iso3) & year %in% c(2020, 2021)]
who_mo[, yil := as.integer(year)]

who_yr <- as.data.table(suppressMessages(read_excel(who_xlsx, sheet = "Deaths by year", skip = 7)))
who_yr[, kaynak_satir_yil := .I + 8L]
who_yr <- who_yr[!is.na(iso3) & year %in% c("2020", "2021")]
who_yr[, yil := as.integer(year)]

who_agg <- who_mo[, .(
  excess_mean_toplam   = sum(`excess.mean*`, na.rm = TRUE),
  expected_mean_toplam = sum(expected.mean, na.rm = TRUE),
  n_ay                 = sum(!is.na(`excess.mean*`) & !is.na(expected.mean)),
  tahmin_turu          = paste(sort(unique(type)), collapse = "/"),
  kaynak_satir_ay      = paste0(min(kaynak_satir_ay), "-", max(kaynak_satir_ay))
), by = .(iso3, yil)]
who_agg[, dso_p_skoru_yuzde := fifelse(n_ay == 12L & expected_mean_toplam > 0,
                                       100 * excess_mean_toplam / expected_mean_toplam, NA_real_)]

who_agg <- merge(
  who_agg,
  who_yr[, .(iso3, yil, excess_mean_yillik = `excess.mean*`,
             excess_low = `excess.low*`, excess_high = `excess.high*`,
             kaynak_satir_yil)],
  by = c("iso3", "yil"), all.x = TRUE
)
# Aylık toplam ile yıllık tablo tutarlılığı kontrolü
who_agg[, tutarlilik_farki := abs(excess_mean_toplam - excess_mean_yillik)]

l4c <- CJ(iso3 = glass_iso, yil = c(2020L, 2021L))
l4c <- merge(l4c, who_agg, by = c("iso3", "yil"), all.x = TRUE)
l4c[is.na(n_ay), n_ay := 0L]
l4c[, durum := fifelse(!is.na(dso_p_skoru_yuzde), "tam", "bilinmiyor")]
l4c[, `:=`(
  kaynak_dosya = "who/2023-05-19_covid-19_gem.zip::WHO_COVID_Excess_Deaths_EstimatesByCountry.xlsx",
  kaynak_sekme = "Deaths by year and month + Deaths by year"
)]
fwrite(l4c, file.path(cikti, "04c_covid_yuku_dso_glass.csv"))
unlink(td, recursive = TRUE)

# ==============================================================================
# 6. OTURUM, TOHUM, SHA-256 VE KÖRLÜK GÜNLÜĞÜ
# ==============================================================================
oturum_sat <- c(
  sprintf("Betik: scripts/06a_dis_listeler.R"),
  sprintf("Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("Tohum: %d", TOHUM),
  sprintf("SHA-256 doğrulanan dış dosya sayısı: %d", nrow(sha_tab)),
  sprintf("B1–B4 körlük denetiminden geçen metaveri sayfası sayısı: %d (0 direnç terimi)", korluk_sayac),
  "",
  "--- sessionInfo() ---",
  capture.output(sessionInfo())
)
writeLines(oturum_sat, file.path(cikti, "99_oturum_06a.txt"))

# Türetilmiş listelerin SHA-256 özetleri (06a2 denetim betiği okumadan önce bunları denetler)
csvler <- sort(list.files(cikti, pattern = "^0[0-9a-z_]+\\.csv$"))
writeLines(paste0(vapply(file.path(cikti, csvler), function(f) digest(file = f, algo = "sha256"), character(1L)),
                  "  ", csvler),
           file.path(cikti, "SHA256SUMS_turetilmis.txt"))
cat("Tamamlandı. Çıktılar:", cikti, "\n")
