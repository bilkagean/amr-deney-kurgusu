# 06f_amr_liste1_kontrol.R
# 6e öncesi: Liste 1'in (standart değişikliğinden etkilenen gruplar) AMR paketiyle bağımsız çapraz kontrolü.
# Ön kayıt Bölüm 3.5 ("AMR paketiyle Liste 1'in ek bağımsız kontrolü kilitten önce yapılır.
# Uyuşmazlıkta EUCAST tablosu esastır."); kullanıcı onayı: notlar/29, E1 (10.12.2026).
#
# Okunan tek veriler (direnç verisi YOK):
#   AMR::clinical_breakpoints (AMR 3.1.0; EUCAST 2014–2025 kırılma noktaları)
#   data/external/turetilmis/01a_atlas_grup_ilac_esleme.csv          (grup -> ilaç kodları)
#   data/external/turetilmis/01_standart_etkilenen_gruplar_yillik.csv (Liste 1, grup × yıl)
#   data/external/turetilmis/01c_eucast_sayisal_kirilma_noktalari.csv (EUCAST tablolarından okunan sayılar)
# ATLAS ve GLASS dosyaları açılmaz; yalnız SHA-256'ları denetlenir.
#
# Yöntem:
#   1. Her patojen için AMR'nin taksonomisinden soy hattı kurulur (tür, cins, aile, takım).
#      Her ilaç ve EUCAST yılı için en özgül düzeydeki MIC (ve disk) kırılma noktası seçilir.
#   2. Yalnız sistemik / kan dolaşımı için geçerli satırlar alınır: idrar yolu (uti), topikal, oral,
#      menenjit, pnömoni ve endokardit satırları dışarıda. Tarama testleri (FOX, GEH) için "Screen" alınır.
#      Seçilen satırın "site" değeri çıktıya yazılır.
#   3. Yıl t için grup düzeyinde "MIC kırılma noktası değişti" = grubun ilaçlarından en az birinin S ya da R
#      değeri t − 1'e göre farklı (sayı ↔ NA geçişi dahil). İlaç listesi t ≤ 2019 için ilaclar_2019,
#      t ≥ 2020 için ilaclar_2020 (EARS-Net 2020 grup tanımı).
#   4. Liste 1'in mic_genel sütunuyla karşılaştırılır. Uyuşmazlıklar ilaç ayrıntısıyla listelenir.
#   5. Ek: 01c'deki sayısal değerlerle AMR değerlerinin birebir karşılaştırması (yalnız tek satırlı,
#      sayısal hücreler).
# AMR'nin göremedikleri: EARS-Net grup tanımı değişikliği, ATU ve yorum satırları, endikasyon notları.
# Bu yüzden karşılaştırma yalnız MIC (ve ayrıca disk) değişikliği üzerinedir.

set.seed(20261213)
suppressMessages({ library(data.table); library(digest); library(AMR) })

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
tur <- file.path(kok, "data", "external", "turetilmis")
cik <- file.path(kok, "output", "06f_amr_kontrol")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)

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

# ---- 1. Girdiler ----------------------------------------------------------------------------
esl <- fread(file.path(tur, "01a_atlas_grup_ilac_esleme.csv"), encoding = "UTF-8")
l1y <- fread(file.path(tur, "01_standart_etkilenen_gruplar_yillik.csv"), encoding = "UTF-8")
num <- fread(file.path(tur, "01c_eucast_sayisal_kirilma_noktalari.csv"), encoding = "UTF-8",
             colClasses = "character")

cb <- as.data.table(AMR::clinical_breakpoints)
cb <- cb[grepl("^EUCAST 20(1[4-9]|2[0-5])$", guideline) & type == "human"]
cb[, yil := as.integer(sub("EUCAST ", "", guideline))]
cb[, mo := as.character(mo)]; cb[, ab := as.character(ab)]

# ---- 2. Soy hatları ---------------------------------------------------------------------
soy_hatti <- function(ad) {
  ad2 <- sub(" spp\\.$", "", ad)
  adaylar <- c(ad2, mo_genus(ad2, language = NULL), mo_family(ad2, language = NULL), mo_order(ad2, language = NULL))
  unique(as.character(suppressMessages(suppressWarnings(as.mo(unique(adaylar), language = NULL)))))
}
patojenler <- unique(esl$patojen)
soy <- setNames(lapply(patojenler, soy_hatti), patojenler)

site_sirasi <- c(NA, "Non-meningitis", "Intravenous", "Intravenous, Non-meningitis",
                 "Non-meningitis, Non-endocarditis", "Intravenous, Non-meningitis, Non-endocarditis",
                 "Non-endocarditis", "Non-pneumonia", "Parenteral", "Other infections")
tarama_ilaclari <- c("FOX", "GEH")

kirilma_sec <- function(pat, ab_kod, y, yontem) {
  d <- cb[ab == ab_kod & yil == y & method == yontem & uti == FALSE]
  izinli <- if (ab_kod %in% tarama_ilaclari) c(site_sirasi, "Screen") else site_sirasi
  d <- d[(is.na(site) & NA %in% izinli) | site %in% izinli[!is.na(izinli)]]
  for (m in soy[[pat]]) {
    dm <- d[mo == m]
    if (nrow(dm) > 0) {
      dm[, sira := match(ifelse(is.na(site), "NA_", site), ifelse(is.na(izinli), "NA_", izinli))]
      dm <- dm[order(sira)][1]
      return(data.table(mo_duzeyi = m, site = dm$site, S = dm$breakpoint_S, R = dm$breakpoint_R))
    }
  }
  data.table(mo_duzeyi = NA_character_, site = NA_character_, S = NA_real_, R = NA_real_)
}

ilaclar <- function(x) trimws(strsplit(x, ",")[[1]])

# ---- 3. İlaç × yıl kırılma noktaları ----------------------------------------------------
satirlar <- list()
for (i in seq_len(nrow(esl))) {
  pat <- esl$patojen[i]; grp <- esl$grup[i]
  tum_ilac <- unique(c(ilaclar(esl$ilaclar_2019[i]), ilaclar(esl$ilaclar_2020[i])))
  for (ab_kod in tum_ilac) for (y in 2014:2025) {
    m <- kirilma_sec(pat, ab_kod, y, "MIC"); dk <- kirilma_sec(pat, ab_kod, y, "DISK")
    satirlar[[length(satirlar) + 1]] <- data.table(patojen = pat, grup = grp, ilac = ab_kod, yil = y,
      mic_mo_duzeyi = m$mo_duzeyi, mic_site = m$site, mic_S = m$S, mic_R = m$R,
      disk_S = dk$S, disk_R = dk$R)
  }
}
kn <- rbindlist(satirlar)
setorder(kn, patojen, grup, ilac, yil)
esit <- function(a, b) (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & a == b)
kn[, `:=`(mic_degisti  = !(esit(mic_S,  shift(mic_S))  & esit(mic_R,  shift(mic_R))),
          disk_degisti = !(esit(disk_S, shift(disk_S)) & esit(disk_R, shift(disk_R)))),
   by = .(patojen, grup, ilac)]
kn <- kn[yil >= 2015]
fwrite(kn, file.path(cik, "01_ilac_yil_kirilma_noktalari_amr.csv"))

# ---- 4. Grup × yıl karşılaştırması ----------------------------------------------------------
grp_yil <- rbindlist(lapply(seq_len(nrow(esl)), function(i) {
  pat <- esl$patojen[i]; grp <- esl$grup[i]
  rbindlist(lapply(2015:2025, function(y) {
    ilac_y <- if (y <= 2019) ilaclar(esl$ilaclar_2019[i]) else ilaclar(esl$ilaclar_2020[i])
    d <- kn[patojen == pat & grup == grp & yil == y & ilac %in% ilac_y]
    data.table(patojen = pat, grup = grp, yil = y,
               amr_mic_degisti = any(d$mic_degisti), amr_disk_degisti = any(d$disk_degisti),
               amr_mic_degisen_ilaclar = paste(d[mic_degisti == TRUE, ilac], collapse = " "),
               amr_kayip_mic = paste(d[is.na(mic_mo_duzeyi), ilac], collapse = " "))
  }))
}))
kar <- merge(grp_yil, l1y[, .(patojen, grup, yil, l1_mic_genel = as.logical(mic_genel),
                              l1_mic_yalniz_endikasyon = as.logical(mic_yalniz_endikasyon),
                              l1_yalniz_zon = as.logical(yalniz_zon), l1_sinif = sinif_L1A,
                              l1_ears_tanim_olayi = as.logical(ears_tanim_olayi),
                              l1_degisiklik_ozeti = degisiklik_ozeti)],
             by = c("patojen", "grup", "yil"), all = TRUE)
kar[, uyum := fifelse(amr_mic_degisti == l1_mic_genel,
                      fifelse(l1_mic_genel, "ikisi de değişti", "ikisi de değişmedi"),
                      fifelse(l1_mic_genel, "yalnız Liste 1 değişti", "yalnız AMR değişti"))]
setorder(kar, patojen, grup, yil)
fwrite(kar, file.path(cik, "02_grup_yil_karsilastirma.csv"))

uyus <- kar[uyum %in% c("yalnız Liste 1 değişti", "yalnız AMR değişti")]
ayrinti <- merge(uyus[, .(patojen, grup, yil, uyum)],
                 kn[, .(patojen, grup, yil, ilac, mic_mo_duzeyi, mic_site, mic_S, mic_R, mic_degisti)],
                 by = c("patojen", "grup", "yil"))
onceki <- kn[, .(patojen, grup, ilac, yil = yil + 1L, onceki_S = mic_S, onceki_R = mic_R)]
ayrinti <- merge(ayrinti, onceki, by = c("patojen", "grup", "ilac", "yil"), all.x = TRUE)
fwrite(merge(uyus, ayrinti[, .(patojen, grup, yil, ilac, mic_site, onceki_S, onceki_R, mic_S, mic_R, mic_degisti)],
             by = c("patojen", "grup", "yil"), allow.cartesian = TRUE),
       file.path(cik, "03_uyusmazliklar.csv"))

# ---- 5. Sayısal karşılaştırma (01c ↔ AMR) -----------------------------------------------
aile_temsilci <- c(Enterobacterales = "Escherichia coli", Pseudomonas = "Pseudomonas aeruginosa",
                   Acinetobacter = "Acinetobacter spp.", Enterococcus = "Enterococcus faecalis",
                   Staphylococcus = "Staphylococcus aureus", `S.pneumoniae` = "Streptococcus pneumoniae")
num[, yil := as.integer(yil)]
num1 <- num[, if (.N == 1) .SD, by = .(yil, eucast_aile, ilac_kodu)]
num1 <- num1[eucast_aile %in% names(aile_temsilci) &
             grepl("^[0-9.]+$", mic_S_temiz) & grepl("^[0-9.]+$", mic_R_temiz)]
sayisal <- rbindlist(lapply(seq_len(nrow(num1)), function(i) {
  r <- num1[i]; m <- kirilma_sec(aile_temsilci[[r$eucast_aile]], r$ilac_kodu, r$yil, "MIC")
  data.table(yil = r$yil, eucast_aile = r$eucast_aile, ilac = r$ilac_kodu, satir_etiketi = r$satir_etiketi,
             liste_S = as.numeric(r$mic_S_temiz), liste_R = as.numeric(r$mic_R_temiz),
             amr_site = m$site, amr_S = m$S, amr_R = m$R)
}))
sayisal[, ayni := esit(liste_S, amr_S) & esit(liste_R, amr_R)]
fwrite(sayisal, file.path(cik, "04_sayisal_karsilastirma.csv"))

# ---- 6. Özet ve oturum ------------------------------------------------------------------
ozet <- c(
  sprintf("Grup × yıl hücresi: %d (26 grup × 2015–2025)", nrow(kar)),
  capture.output(print(kar[, .N, by = uyum][order(-N)])),
  sprintf("AMR'de kırılma noktası bulunamayan ilaç × yıl: %d", kn[is.na(mic_mo_duzeyi), .N]),
  sprintf("Sayısal karşılaştırma: %d satır, birebir aynı %d (%%%.1f)", nrow(sayisal), sayisal[ayni == TRUE, .N],
          100 * sayisal[, mean(ayni)])
)
writeLines(ozet, file.path(cik, "00_ozet.txt")); cat(ozet, sep = "\n")

writeLines(c(sprintf("Betik: scripts/06f_amr_liste1_kontrol.R  Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M")),
             "Tohum: 20261213", capture.output(sessionInfo())), file.path(cik, "99_oturum_06f.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_06f.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""),
                   dosyalar), file.path(cik, "SHA256SUMS_06f.txt"))
