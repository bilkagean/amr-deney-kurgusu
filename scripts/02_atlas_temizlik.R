# 02_atlas_temizlik.R
# Adım 2 (DENEY-KURGUSU.md): ATLAS'ın standartlaştırılması ve temizliği.
# - Ham uzun biçimden hücre tablolarına (ülke × yıl × patojen × grup) dönüştürür.
# - Tutarlılık kontrollerini (T1–T8) yapar; hiçbir satır silinmez, kuralı bozan hücreler bayraklanır.
# - Çıktılarda direnç düzeyi (R, %R, I payı) özetlenmez; yalnız kuralı bozan hücre SAYILARI ve yapısal bilgi (N, yıl, seri) yazılır.
# Kullanım (proje kökünden): Rscript scripts/02_atlas_temizlik.R

TOHUM <- 20261209
set.seed(TOHUM)
suppressPackageStartupMessages({ library(data.table); library(digest) })

kok    <- getwd()
ham    <- file.path(kok, "data", "raw")
turet  <- file.path(kok, "data", "derived")
cikti  <- file.path(kok, "output", "02_atlas_temizlik")
dir.create(turet, recursive = TRUE, showWarnings = FALSE)
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

# ---- A. SHA-256 kontrolü -------------------------------------------------------
sat <- readLines(file.path(ham, "SHA256SUMS.txt"))
for (s in sat) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(ham, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}

a <- fread(file.path(ham, "atlas_official_2026-12-01.csv"), colClasses = "character", encoding = "UTF-8")
n_ham <- nrow(a)
beklenen_sutun <- c("HealthTopic","Population","Indicator","Unit","Time","RegionCode","RegionName","NumValue","TxtValue")
if (!identical(sort(names(a)), sort(beklenen_sutun))) stop("Beklenmeyen sütunlar: ", paste(names(a), collapse = ", "))
if (any(nzchar(a$TxtValue))) stop("TxtValue boş değil")
if (uniqueN(a$HealthTopic) != 1) stop("HealthTopic tek değer değil")

# ---- B. Ayrıştırma ve kodlama --------------------------------------------------
a[, Indicator := trimws(Indicator)]
gosterge_tab <- data.table(
  Indicator = c("Total tested isolates", "R - resistant isolates",
                "I - 'susceptible, increased exposure' isolates", "S - susceptible isolates",
                "R - resistant isolates, percentage", "Penicillin non-wild-type isolates, percentage",
                "Completeness age", "Completeness gender"),
  gosterge  = c("N", "R", "I", "S", "pct_R", "pnwt", "tam_yas", "tam_cins"))
if (!all(a$Indicator %in% gosterge_tab$Indicator))
  stop("Tanınmayan Indicator: ", paste(setdiff(unique(a$Indicator), gosterge_tab$Indicator), collapse = " | "))
a <- merge(a, gosterge_tab, by = "Indicator", sort = FALSE)

iso <- data.table(
  RegionCode = c("AT","BE","BG","HR","CY","CZ","DK","EE","FI","FR","DE","EL","HU","IE","IT","LV","LT",
                 "LU","MT","NL","PL","PT","RO","SK","SI","ES","SE","IS","LI","NO","UK"),
  iso3       = c("AUT","BEL","BGR","HRV","CYP","CZE","DNK","EST","FIN","FRA","DEU","GRC","HUN","IRL","ITA",
                 "LVA","LTU","LUX","MLT","NLD","POL","PRT","ROU","SVK","SVN","ESP","SWE","ISL","LIE","NOR","GBR"))
if (!all(a$RegionCode %in% iso$RegionCode))
  stop("Tanınmayan RegionCode: ", paste(setdiff(unique(a$RegionCode), iso$RegionCode), collapse = ", "))
a <- merge(a, iso, by = "RegionCode", sort = FALSE)

a[, c("patojen", "grup") := tstrsplit(Population, "|", fixed = TRUE)]
if (anyNA(a$grup)) stop("Population 'patojen|grup' biçiminde değil")
a[, tur := fifelse(grup == "Data quality", "veri_kalitesi",
           fifelse(startsWith(grup, "Combined resistance"), "birlesik", "tekil"))]
a[, yil := as.integer(Time)]
if (anyNA(a$yil)) stop("Time tamsayıya çevrilemedi")

a[, bastirildi := NumValue == "-"]
a[, deger := suppressWarnings(as.numeric(NumValue))]
if (any(is.na(a$deger) & !a$bastirildi)) stop("Sayıya çevrilemeyen NumValue var ('-' dışında)")
# Ondalık basamak sayısı (T3 toleransı için)
a[, ondalik := fifelse(grepl(".", NumValue, fixed = TRUE), nchar(sub("^[^.]*\\.", "", NumValue)), 0L)]

# Gösterge birimi tutarlı mı?
birim <- unique(a[, .(gosterge, Unit)])
if (anyDuplicated(birim$gosterge)) stop("Bir göstergede birden çok birim var")

# Anahtar tekilliği (hücre × gösterge)
anahtar <- c("iso3", "yil", "patojen", "grup")
if (anyDuplicated(a, by = c(anahtar, "gosterge"))) stop("Hücre × gösterge yinelenen satır var")

# ---- C. Hücre tablolarına dönüştürme ------------------------------------------
genis <- function(d) {
  v <- dcast(d, iso3 + yil + patojen + grup ~ gosterge, value.var = "deger")
  b <- dcast(d[gosterge %in% c("pct_R", "pnwt", "tam_yas", "tam_cins")],
             iso3 + yil + patojen + grup ~ gosterge, value.var = "bastirildi", fill = NA)
  if (ncol(b) > 4) {
    setnames(b, setdiff(names(b), anahtar), paste0("bastirilmis_", setdiff(names(b), anahtar)))
    v <- merge(v, b, by = anahtar, all.x = TRUE)
  }
  v
}
hucre   <- genis(a[tur == "tekil"])
birlesik <- genis(a[tur == "birlesik"])
kalite  <- genis(a[tur == "veri_kalitesi"])
# pct_R ondalık basamakları (yalnız T3 için, çıktıya yazılmaz)
ond <- a[tur == "tekil" & gosterge == "pct_R" & !bastirildi, .(iso3, yil, patojen, grup, ondalik)]
pnwt_ond <- a[tur == "tekil" & gosterge == "pnwt" & !bastirildi, .(iso3, yil, patojen, grup, ondalik)]

# Satır denkliği: her ham satır tam bir hücre × göstergeye düşmeli
denklik <- data.table(
  tablo = c("tekil (atlas_hucre)", "birlesik (atlas_birlesik)", "veri_kalitesi (atlas_veri_kalitesi)", "TOPLAM"),
  ham_satir = c(a[tur == "tekil", .N], a[tur == "birlesik", .N], a[tur == "veri_kalitesi", .N], nrow(a)),
  hucre = c(nrow(hucre), nrow(birlesik), nrow(kalite), nrow(hucre) + nrow(birlesik) + nrow(kalite)))
dolu <- function(d) sum(!is.na(as.matrix(d[, intersect(names(d), gosterge_tab$gosterge), with = FALSE])))  # sayısal değeri olan göstergeler
bastirilan <- function(d) sum(as.matrix(d[, grep("^bastirilmis_", names(d), value = TRUE), with = FALSE]), na.rm = TRUE)
gh <- c(dolu(hucre) + bastirilan(hucre), dolu(birlesik) + bastirilan(birlesik), dolu(kalite) + bastirilan(kalite))
denklik[, gosterge_hucresi := c(gh, sum(gh))]
if (nrow(a) != n_ham || denklik$gosterge_hucresi[4] != n_ham) stop("Satır denkliği tutmuyor")

# ---- D. Tutarlılık kontrolleri (tekil hücreler) --------------------------------
h <- hucre
for (g in c("N", "R", "I", "S", "pct_R", "pnwt")) if (!g %in% names(h)) h[, (g) := NA_real_]
tamsayi_degil <- function(x) !is.na(x) & abs(x - round(x)) > 1e-9

# T1: sayım geçerliliği
h[, t1_negatif   := (N < 0 | R < 0 | I < 0 | S < 0) %in% TRUE]
h[, t1_tamsayi   := tamsayi_degil(N) | tamsayi_degil(R) | tamsayi_degil(I) | tamsayi_degil(S)]
h[, t1_asim      := (R > N | I > N | S > N) %in% TRUE]
h[, tutarsiz_sayim := t1_negatif | t1_tamsayi | t1_asim]
# T2: R + I + S = N
h[, ris_var := !is.na(R) & !is.na(I) & !is.na(S) & !is.na(N)]
h[, tutarsiz_ris := ris_var & abs(R + I + S - N) > 1e-9]
# T3: %R = 100 R / N, yayımlanan hassasiyette.
# Tanı (ilk çalıştırma): ATLAS yüzdeleri 9 ondalıkla yazıyor ama değerler yuvarlanmamış, ~1e-8 hassasiyette
# KESİLMİŞ; fark (pct_R − 100R/N) her hücrede (−1e-8, 0] aralığında. Tolerans bu yüzden bir basamak geniş:
# 10^(−(ondalık − 1)).
h <- merge(h, ond, by = anahtar, all.x = TRUE)
h[, t3_bakilabilir := !is.na(pct_R) & !is.na(R) & !is.na(N) & N > 0]
h[, tutarsiz_pct := t3_bakilabilir & abs(pct_R - 100 * R / N) > 10^(-(ondalik - 1)) + 1e-12]
h[, ondalik := NULL]
# T5: N = 0
h[, n_sifir := (N == 0) %in% TRUE]
# Bayraklar
h[, bastirilmis_pct := bastirilmis_pct_R %in% TRUE]
h[, tanim_pnwt := !is.na(pnwt) | (bastirilmis_pnwt %in% TRUE)]
h[, si_yok := is.na(I) & is.na(S)]

# T8: seri yapısı (ülke × patojen × grup); "var" = N değeri olan yıl
seri <- h[!is.na(N), .(ilk_yil = min(yil), son_yil = max(yil), yil_sayisi = .N), by = .(iso3, patojen, grup)]
seri[, aralik := son_yil - ilk_yil + 1L]
seri[, bos_yil := aralik - yil_sayisi]
seri[, seri_kesintili := bos_yil > 0]
bos_liste <- h[!is.na(N), .(yillar = list(sort(yil))), by = .(iso3, patojen, grup)]
bos_liste[, bos_yillar := vapply(yillar, function(y) {
  b <- setdiff(seq(min(y), max(y)), y); if (length(b)) paste(b, collapse = " ") else "" }, "")]
seri <- merge(seri, bos_liste[, .(iso3, patojen, grup, bos_yillar)], by = c("iso3", "patojen", "grup"))
h <- merge(h, seri[, .(iso3, patojen, grup, seri_kesintili)], by = c("iso3", "patojen", "grup"), all.x = TRUE)
h[is.na(seri_kesintili), seri_kesintili := FALSE]

# ---- Rapor tabloları (yalnız sayımlar ve yapısal bilgi) ------------------------
bayraklar <- c("tutarsiz_sayim", "tutarsiz_ris", "tutarsiz_pct", "n_sifir", "bastirilmis_pct",
               "tanim_pnwt", "si_yok", "seri_kesintili")
kontrol_ozet <- data.table(
  kontrol = c("T1 sayım geçersiz (negatif / tamsayı değil / R,I,S > N)", "  T1a negatif", "  T1b tamsayı değil",
              "  T1c R, I ya da S > N",
              "T2 R + I + S != N", "  T2 bakılabilen hücre (R, I, S, N dolu)",
              "T3 %R != 100 R/N (yayımlanan hassasiyette)", "  T3 bakılabilen hücre",
              "T5 N = 0", "  T5 N = 0 iken R > 0",
              "T4 %R bastırılmış ('-')", "T6 PNWT hücresi", "  T6 PNWT hücresinde %R de var",
              "T7 I ve S yok", "  T7 yalnız biri (I ya da S) var",
              "T8 kesintili seri (hücre)", "T8 seri sayısı", "T8 kesintili seri sayısı"),
  hucre = c(sum(h$tutarsiz_sayim), sum(h$t1_negatif), sum(h$t1_tamsayi), sum(h$t1_asim),
            sum(h$tutarsiz_ris), sum(h$ris_var),
            sum(h$tutarsiz_pct), sum(h$t3_bakilabilir),
            sum(h$n_sifir), sum(h$n_sifir & (h$R > 0) %in% TRUE),
            sum(h$bastirilmis_pct), sum(h$tanim_pnwt), sum(h$tanim_pnwt & !is.na(h$pct_R)),
            sum(h$si_yok), sum(xor(is.na(h$I), is.na(h$S))),
            sum(h$seri_kesintili), nrow(seri), sum(seri$seri_kesintili)))

bayrak_grup <- h[, c(list(hucre = .N), lapply(.SD, sum)), by = .(patojen, grup), .SDcols = bayraklar][order(patojen, grup)]
bayrak_yil <- h[, c(list(hucre = .N), lapply(.SD, sum)), by = yil, .SDcols = bayraklar][order(yil)]
bayrak_ulke <- h[, c(list(hucre = .N), lapply(.SD, sum)), by = iso3, .SDcols = bayraklar][order(iso3)]

# T4: bastırma ile N ilişkisi (yalnız N)
t4 <- h[!is.na(pct_R) | bastirilmis_pct, .(hucre = .N), by = .(
  bastirilmis_pct,
  N_bandi = cut(N, c(-Inf, 0, 9, 19, 29, Inf), labels = c("0", "1-9", "10-19", "20-29", "30+")))][order(bastirilmis_pct, N_bandi)]
t4_sinir <- data.table(
  olcu = c("bastırılmış hücrelerde en büyük N", "bastırılmamış hücrelerde en küçük N",
           "bastırılmış ve N >= 20", "bastırılmamış ve N < 20"),
  deger = c(h[bastirilmis_pct == TRUE, max(N, na.rm = TRUE)], h[!is.na(pct_R), min(N, na.rm = TRUE)],
            h[bastirilmis_pct == TRUE & N >= 20, .N], h[!is.na(pct_R) & N < 20, .N]))

# T6: PNWT hücreleri nerede; PNWT = 100 R / N mi? (yalnız sayım)
h_p <- merge(h[tanim_pnwt == TRUE], pnwt_ond, by = anahtar, all.x = TRUE)
tol <- function(o) 10^(-(o - 1)) + 1e-12
h_p[, pnwt_esit_RN  := (!is.na(pnwt) & !is.na(R) & N > 0 & abs(pnwt - 100 * R / N) <= tol(ondalik)) %in% TRUE]
h_p[, pnwt_esit_RIN := (!is.na(pnwt) & !is.na(R) & !is.na(I) & N > 0 & abs(pnwt - 100 * (R + I) / N) <= tol(ondalik)) %in% TRUE]
t6 <- h_p[, .(hucre = .N, ilk_yil = min(yil), son_yil = max(yil), ulke = uniqueN(iso3),
              pnwt_bastirilmis = sum(bastirilmis_pnwt %in% TRUE),
              pnwt_esit_100R_N = sum(pnwt_esit_RN), pnwt_esit_100RI_N = sum(pnwt_esit_RIN),
              pnwt_ikisine_de_esit_degil = sum(!pnwt_esit_RN & !pnwt_esit_RIN & !is.na(pnwt)),
              I_yok = sum(is.na(I))),
          by = .(patojen, grup)]
t6_yil <- h_p[, .N, by = yil][order(yil)]

# T7: I ve S yok hücreleri nerede
t7 <- h[si_yok == TRUE, .(hucre = .N, ilk_yil = min(yil), son_yil = max(yil), ulke = uniqueN(iso3)), by = .(patojen, grup)][order(patojen, grup)]
t7_yil <- h[si_yok == TRUE, .N, by = yil][order(yil)]

# T8: seri uzunluğu dağılımı
seri_uzunluk <- seri[, .N, by = yil_sayisi][order(yil_sayisi)]
setnames(seri_uzunluk, c("yil_sayisi", "seri"))

# ---- F. Çıktılar ----------------------------------------------------------------
setcolorder(h, c(anahtar))
atlas_hucre <- h[, c(anahtar, "N", "R", "I", "S", "pct_R", "pnwt", bayraklar), with = FALSE]
setorderv(atlas_hucre, anahtar)
setorderv(birlesik, anahtar); setorderv(kalite, anahtar)
fwrite(atlas_hucre, file.path(turet, "atlas_hucre.csv"))
fwrite(birlesik,    file.path(turet, "atlas_birlesik.csv"))
fwrite(kalite,      file.path(turet, "atlas_veri_kalitesi.csv"))
fwrite(seri[order(iso3, patojen, grup)], file.path(turet, "atlas_seri.csv"))
ozet_sha <- sapply(c("atlas_hucre.csv", "atlas_birlesik.csv", "atlas_veri_kalitesi.csv", "atlas_seri.csv"),
                   function(f) digest(file = file.path(turet, f), algo = "sha256"))
writeLines(paste0(ozet_sha, "  ", names(ozet_sha)), file.path(turet, "SHA256SUMS_atlas.txt"))

fwrite(denklik,      file.path(cikti, "01_satir_denkligi.csv"))
fwrite(kontrol_ozet, file.path(cikti, "02_kontrol_ozeti.csv"))
fwrite(bayrak_grup,  file.path(cikti, "03_bayrak_patojen_grup.csv"))
fwrite(bayrak_yil,   file.path(cikti, "04_bayrak_yil.csv"))
fwrite(bayrak_ulke,  file.path(cikti, "05_bayrak_ulke.csv"))
fwrite(t4,           file.path(cikti, "06_T4_bastirma_N_bandi.csv"))
fwrite(t4_sinir,     file.path(cikti, "06_T4_bastirma_sinir.csv"))
fwrite(t6,           file.path(cikti, "07_T6_pnwt.csv"))
fwrite(t6_yil,       file.path(cikti, "07_T6_pnwt_yil.csv"))
fwrite(t7,           file.path(cikti, "08_T7_si_yok.csv"))
fwrite(t7_yil,       file.path(cikti, "08_T7_si_yok_yil.csv"))
fwrite(seri_uzunluk, file.path(cikti, "09_T8_seri_uzunluk.csv"))
fwrite(seri[seri_kesintili == TRUE][order(iso3, patojen, grup)], file.path(cikti, "09_T8_kesintili_seriler.csv"))
fwrite(birim,        file.path(cikti, "10_gosterge_birim.csv"))

# Veri sözlüğü
sozluk <- c(
  "# ATLAS türetilmiş tablolar · veri sözlüğü",
  "",
  paste0("Üreten betik: `scripts/02_atlas_temizlik.R` · Tohum: ", TOHUM, " · Kaynak: `data/raw/atlas_official_2026-12-01.csv` (SHA-256 doğrulandı)"),
  "",
  "## Tablolar",
  "| Dosya | Satır birimi | Rol |",
  "|---|---|---|",
  "| `atlas_hucre.csv` | ülke × yıl × patojen × tekil grup | Ana analiz tablosu |",
  "| `atlas_birlesik.csv` | ülke × yıl × patojen × birleşik direnç grubu | Ayrı; tekil grupların izolatlarından türetilir, ana analize girmez (karar: Ek C, C2) |",
  "| `atlas_veri_kalitesi.csv` | ülke × yıl × patojen (grup = Data quality) | Metaveri: yaş ve cinsiyet tamlığı (%); H_D kovaryat adayı |",
  "| `atlas_seri.csv` | ülke × patojen × tekil grup | Seri yapısı: ilk ve son yıl, yıl sayısı, boş yıllar |",
  "",
  "## Sütunlar",
  "| Sütun | Anlam | Ham karşılığı |",
  "|---|---|---|",
  "| `iso3` | Ülke, ISO 3166-1 alfa-3 (EL → GRC, UK → GBR, diğerleri ISO2 → ISO3) | `RegionCode` |",
  "| `yil` | Yıl | `Time` |",
  "| `patojen`, `grup` | `Population` alanının '|' ile bölünmüş iki parçası | `Population` |",
  "| `N` | Test edilen izolat sayısı | Total tested isolates |",
  "| `R` | Dirençli izolat sayısı | R - resistant isolates |",
  "| `I` | 'Duyarlı, artırılmış maruziyet' izolat sayısı | I - 'susceptible, increased exposure' isolates |",
  "| `S` | Duyarlı izolat sayısı | S - susceptible isolates |",
  "| `pct_R` | Yayımlanan %R; bastırılmışsa NA | R - resistant isolates, percentage |",
  "| `pnwt` | Penisilin non-wild-type yüzdesi (yalnız S. pneumoniae penisilin); bastırılmamış her hücrede 100 (R + I) / N'e eşit (T6) | Penicillin non-wild-type isolates, percentage |",
  "| `tam_yas`, `tam_cins` | Yaş ve cinsiyet bilgisinin tamlığı (%) | Completeness age / gender |",
  "| `bastirilmis_*` | İlgili yüzde '-' ile bastırılmış | NumValue = '-' |",
  "",
  "## Bayraklar (`atlas_hucre.csv`; hiçbir satır silinmedi)",
  "| Bayrak | Tanım |",
  "|---|---|",
  "| `tutarsiz_sayim` | T1: N, R, I ya da S negatif, tamsayı değil, ya da R, I, S > N |",
  "| `tutarsiz_ris` | T2: R, I, S, N dolu ve R + I + S != N |",
  "| `tutarsiz_pct` | T3: N > 0 ve |%R − 100 R/N| > 10^−(ondalık−1). ATLAS yüzdeleri 9 ondalıkla yazılır ama ~1e-8 hassasiyette kesilmiştir (yuvarlanmamış); fark (−1e-8, 0] aralığındadır |",
  "| `n_sifir` | T5: N = 0 |",
  "| `bastirilmis_pct` | T4: yayımlanan %R '-' |",
  "| `tanim_pnwt` | T6: hücrede %R yerine PNWT var (farklı tanım) |",
  "| `si_yok` | T7: I ve S ikisi de yok |",
  "| `seri_kesintili` | T8: serinin ilk ve son yılı arasında boş yıl var |",
  "",
  "Atılan sütunlar: `HealthTopic` (tek değer), `TxtValue` (tamamen boş), `RegionName` (iso3 ile aynı bilgi), `Unit` (göstergeyle belirli; `output/02_atlas_temizlik/10_gosterge_birim.csv`).")
writeLines(sozluk, file.path(turet, "sozluk_atlas.md"))

writeLines(c(paste("Tohum:", TOHUM), paste("Tarih:", format(Sys.time(), "%Y-%m-%d %H:%M")),
             paste("Ham satır:", n_ham), capture.output(sessionInfo())),
           file.path(cikti, "99_oturum.txt"))

# Konsola yalnız sayımlar
print(denklik); print(kontrol_ozet); print(t4_sinir); print(t4); print(t6); print(t7); print(seri_uzunluk)
