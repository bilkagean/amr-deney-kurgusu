# 02_glass_temizlik.R
# Adım 2 (DENEY-KURGUSU.md): GLASS'ın yapısal standartlaştırması ve temizliği.
# - Ham dosya ilaç düzeyinde kalır (ülke × yıl × enfeksiyon türü × örnek × patojen × ilaç); grup değeri HESAPLANMAZ
#   (eşleme kuralı açık; "en dirençli ilaç" kuralı R'ye bakmayı gerektirir → kilitten sonra).
# - Hiçbir satır silinmez; her satır bir `kullanim` etiketi alır (tekrar / uyum / disarida_uk / disarida_kan_disi).
# - Tutarlılık kontrolleri (G1–G7) yalnız kuralı bozan hücre SAYISI olarak raporlanır.
# - KÖRLÜK: R ve %R yalnız G2–G4 kontrolleri için okunur; düzeyleri hiçbir biçimde özetlenmez; konsola ham satır yazılmaz.
# Kullanım (proje kökünden): Rscript scripts/02_glass_temizlik.R

TOHUM <- 20261209
set.seed(TOHUM)
suppressPackageStartupMessages({ library(data.table); library(digest) })

kok    <- getwd()
ham    <- file.path(kok, "data", "raw")
turet  <- file.path(kok, "data", "derived")
cikti  <- file.path(kok, "output", "02_glass_temizlik")
dir.create(turet, recursive = TRUE, showWarnings = FALSE)
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

# ---- A. SHA-256 kontrolü ve okuma -------------------------------------------------
sat <- readLines(file.path(ham, "SHA256SUMS.txt"))
for (s in sat) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(ham, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}

dosya <- file.path(ham, "GLASS_AMR_timeseries_all_2026-12-02.csv")
g <- fread(dosya, colClasses = "character", encoding = "UTF-8")
n_ham <- nrow(g)
beklenen_sutun <- c("InfectionType","Iso3","CountryTerritoryArea","WHORegionName","Year","Specimen",
                    "PathogenName","AbTargets","TotalSpecimenIsolates","InterpretableAST","Resistant","PercentResistant")
if (!identical(names(g), beklenen_sutun)) stop("Beklenmeyen sütunlar")
if (n_ham != 18814L) stop("Satır sayısı envanterden farklı: ", n_ham)

# ---- B. Ayrıştırma ----------------------------------------------------------------
setnames(g, c("InfectionType","Iso3","CountryTerritoryArea","WHORegionName","Year","Specimen",
              "PathogenName","AbTargets","TotalSpecimenIsolates","InterpretableAST","Resistant","PercentResistant"),
            c("enf_turu","iso3","ulke_adi","who_bolge","yil_ham","ornek","patojen","ilac",
              "N_toplam_ham","N_ham","R_ham","pct_ham"))
g[, yil := as.integer(yil_ham)]
for (v in c("N_toplam", "N", "R", "pct_R")) {
  kaynak <- c(N_toplam = "N_toplam_ham", N = "N_ham", R = "R_ham", pct_R = "pct_ham")[[v]]
  set(g, j = v, value = suppressWarnings(as.numeric(g[[kaynak]])))
}
cevrilemeyen <- data.table(
  sutun = c("yil", "N_toplam", "N", "R", "pct_R"),
  bos_ya_da_NA_ham = c(sum(!nzchar(g$yil_ham)), sum(!nzchar(g$N_toplam_ham)), sum(!nzchar(g$N_ham)),
                       sum(!nzchar(g$R_ham)), sum(!nzchar(g$pct_ham))),
  sayiya_cevrilemeyen = c(sum(is.na(g$yil)), sum(is.na(g$N_toplam)), sum(is.na(g$N)),
                          sum(is.na(g$R)), sum(is.na(g$pct_R))))
g[, ondalik := fifelse(grepl(".", pct_ham, fixed = TRUE), nchar(sub("^[^.]*\\.", "", pct_ham)), 0L)]
ondalik_dagilim <- g[, .(hucre = .N), by = ondalik][order(ondalik)]

# ---- C. Kullanım etiketi ve bayraklar -------------------------------------------
ab_aea <- c("AUT","BEL","BGR","HRV","CYP","CZE","DNK","EST","FIN","FRA","DEU","GRC","HUN","IRL","ITA",
            "LVA","LTU","LUX","MLT","NLD","POL","PRT","ROU","SVK","SVN","ESP","SWE",   # AB-27
            "ISL","LIE","NOR")                                                          # AEA
g[, ab_aea := iso3 %in% ab_aea]
g[, kan := ornek == "BLOOD"]
g[, kullanim := fifelse(!kan, "disarida_kan_disi",
                fifelse(iso3 == "GBR" & yil >= 2020, "disarida_uk",
                fifelse(ab_aea | iso3 == "GBR", "uyum", "tekrar")))]
g[, sdg := enf_turu == "SDG"]
g[, sdg_ecoli_3gc := sdg & patojen == "Escherichia coli" & ilac == "Third-generation cephalosporins"]

# ---- D. İlaç → ATLAS grubu eşleme (aday; birincil kural 5. adımda) ----------------
esle <- rbindlist(list(
  data.table(patojen = "Escherichia coli",        ilac = c("Ciprofloxacin","Levofloxacin"),             atlas_grup = "Fluoroquinolones"),
  data.table(patojen = "Escherichia coli",        ilac = c("Cefotaxime","Ceftriaxone","Ceftazidime"),   atlas_grup = "Third-generation cephalosporins"),
  data.table(patojen = "Escherichia coli",        ilac = c("Imipenem","Meropenem"),                     atlas_grup = "Carbapenems"),
  data.table(patojen = "Klebsiella pneumoniae",   ilac = c("Ciprofloxacin","Levofloxacin"),             atlas_grup = "Fluoroquinolones"),
  data.table(patojen = "Klebsiella pneumoniae",   ilac = c("Cefotaxime","Ceftriaxone","Ceftazidime"),   atlas_grup = "Third-generation cephalosporins"),
  data.table(patojen = "Klebsiella pneumoniae",   ilac = c("Imipenem","Meropenem"),                     atlas_grup = "Carbapenems"),
  data.table(patojen = "Acinetobacter spp.",      ilac = c("Imipenem","Meropenem"),                     atlas_grup = "Carbapenems"),
  data.table(patojen = "Acinetobacter spp.",      ilac = "Gentamicin",                                  atlas_grup = "Aminoglycosides"),
  data.table(patojen = "Acinetobacter spp.",      ilac = c("Ciprofloxacin","Levofloxacin"),             atlas_grup = "Fluoroquinolones"),
  data.table(patojen = "Staphylococcus aureus",   ilac = "Methicillin resistance",                      atlas_grup = "Meticillin (MRSA)"),
  data.table(patojen = "Streptococcus pneumoniae", ilac = "Penicillin G",                               atlas_grup = "Penicillins")))
# ATLAS grup adları gerçekten var mı? (yalnız patojen ve grup sütunları okunur)
atlas_gruplar <- unique(fread(file.path(turet, "atlas_hucre.csv"), select = c("patojen", "grup")))
eksik <- fsetdiff(esle[, .(patojen, grup = atlas_grup)], atlas_gruplar[, .(patojen, grup)])
if (nrow(eksik) > 0) stop("Eşleme tablosundaki ATLAS grubu ATLAS'ta yok")

g <- merge(g, esle, by = c("patojen", "ilac"), all.x = TRUE, sort = FALSE)
g[!kan | sdg_ecoli_3gc, atlas_grup := NA_character_]   # kan dışı ve E. coli SDG satırı eşlenmez
atlas_patojen <- unique(atlas_gruplar$patojen)
g[, esleme_durumu := fifelse(!kan, "kan disi (kullanilmaz)",
                     fifelse(sdg_ecoli_3gc, "SDG E. coli 3GC: tek ilac satirlariyla birlikte sayilmaz",
                     fifelse(!is.na(atlas_grup), "eslendi (payda karsilastirmasindaki 21 cift)",
                     fifelse(!patojen %in% atlas_patojen, "patojen ATLAS'ta yok",
                             "eslenmedi: 5. adimda karar"))))]

# ---- E. Kontroller -----------------------------------------------------------------
anahtar <- c("iso3", "yil", "enf_turu", "ornek", "patojen", "ilac")
g1_yinelenen <- sum(duplicated(g, by = anahtar))
g1_iso_ad    <- g[, uniqueN(ulke_adi), by = iso3][V1 > 1, .N] + g[, uniqueN(iso3), by = ulke_adi][V1 > 1, .N]
g1_iso_bolge <- g[, uniqueN(who_bolge), by = iso3][V1 > 1, .N]
g1_yil_disi  <- g[is.na(yil) | yil < 2018 | yil > 2024, .N]
enf_ornek    <- g[, .(satir = .N), by = .(enf_turu, ornek)][order(enf_turu)]
g1_enf_ornek <- enf_ornek[!(enf_turu == ornek | (enf_turu == "SDG" & ornek == "BLOOD")), sum(satir)]

tamsayi_degil <- function(x) !is.na(x) & abs(x - round(x)) > 1e-9
g[, g2_negatif   := (N_toplam < 0 | N < 0 | R < 0) %in% TRUE]
g[, g2_tamsayi   := tamsayi_degil(N_toplam) | tamsayi_degil(N) | tamsayi_degil(R)]
g[, g2_R_asim    := (R > N) %in% TRUE]
g[, g2_N_asim    := (N > N_toplam) %in% TRUE]
g[, tutarsiz_sayim := g2_negatif | g2_tamsayi | g2_R_asim | g2_N_asim]

# G3: %R = 100 R / N. Kesme ve yuvarlama ikisini de kapsayan dar tolerans: son basamağın bir birimi.
g[, g3_bakilabilir := (N > 0 & !is.na(R) & !is.na(pct_R)) %in% TRUE]
g[, g3_fark := fifelse(g3_bakilabilir, pct_R - 100 * R / N, NA_real_)]
g[, tutarsiz_pct := g3_bakilabilir & abs(g3_fark) > 10^(-ondalik) + 1e-9]
# Tanı (yalnız farkın büyüklüğü; düzey değil)
g3_fark_ozet <- g[g3_bakilabilir == TRUE, .(
  hucre = .N, en_kucuk_fark = min(g3_fark), en_buyuk_fark = max(g3_fark),
  fark_sifir = sum(g3_fark == 0), fark_negatif = sum(g3_fark < 0), fark_pozitif = sum(g3_fark > 0),
  abs_fark_gt_1e9 = sum(abs(g3_fark) > 1e-9), abs_fark_gt_1e6 = sum(abs(g3_fark) > 1e-6),
  abs_fark_gt_0.01 = sum(abs(g3_fark) > 0.01))]

# G4: N = 0
g[, n_sifir := (N == 0) %in% TRUE]
g4 <- g[n_sifir == TRUE, .(hucre = .N), by = .(kullanim,
        pct_yazimi = fifelse(!nzchar(pct_ham), "bos",
                     fifelse(is.na(pct_R), paste0("sayi disi: ", pct_ham),
                     fifelse(pct_R == 0, "0", "sifir disi sayi"))),
        R_sifir = (R == 0) %in% TRUE)][order(kullanim)]

# G5: N_toplam aynı ülke × yıl × enfeksiyon türü × örnek × patojen içinde sabit mi
g5 <- g[, .(farkli_N_toplam = uniqueN(N_toplam), ilac_sayisi = .N), by = .(iso3, yil, enf_turu, ornek, patojen)]
g5_ozet <- data.table(
  olcu = c("ülke × yıl × enf. türü × örnek × patojen grubu", "  N_toplam tek değer", "  N_toplam birden çok değer"),
  sayi = c(nrow(g5), g5[farkli_N_toplam == 1, .N], g5[farkli_N_toplam > 1, .N]))
# SDG satırının N_toplam'ı aynı ülke-yıl-patojenin BLOOD satırlarıyla aynı mı
sdg_nt  <- unique(g[sdg == TRUE, .(iso3, yil, patojen, N_toplam_sdg = N_toplam)])
kan_nt  <- unique(g[enf_turu == "BLOOD", .(iso3, yil, patojen, N_toplam_kan = N_toplam)])
sdg_kar <- merge(sdg_nt, kan_nt, by = c("iso3", "yil", "patojen"), all.x = TRUE)
g5_sdg  <- sdg_kar[, .(sdg_ulke_yil = .N, kan_satiri_yok = sum(is.na(N_toplam_kan)),
                       N_toplam_ayni = sum(N_toplam_sdg == N_toplam_kan, na.rm = TRUE),
                       N_toplam_farkli = sum(N_toplam_sdg != N_toplam_kan, na.rm = TRUE)), by = patojen]

# SDG satırlarının yanında tek ilaç satırları
ec_sdg <- g[sdg_ecoli_3gc == TRUE, .(iso3, yil, kullanim)]
ec_tek <- g[enf_turu == "BLOOD" & patojen == "Escherichia coli" & ilac %in% c("Cefotaxime","Ceftriaxone","Ceftazidime"),
            .(tek_ilac = .N), by = .(iso3, yil)]
ec_kar <- merge(ec_sdg, ec_tek, by = c("iso3", "yil"), all.x = TRUE)
ec_kar[is.na(tek_ilac), tek_ilac := 0L]
sdg_ecoli <- ec_kar[, .(ulke_yil = .N), by = .(kullanim, ayni_ulke_yilda_tek_ilac_satiri = tek_ilac)][order(kullanim, ayni_ulke_yilda_tek_ilac_satiri)]
sa_sdg <- g[sdg == TRUE & patojen == "Staphylococcus aureus", .(iso3, yil, kullanim)]
sa_oks <- g[enf_turu == "BLOOD" & patojen == "Staphylococcus aureus", .(kan_satiri = .N, ilaclar = paste(sort(unique(ilac)), collapse = "+")), by = .(iso3, yil)]
sa_kar <- merge(sa_sdg, sa_oks, by = c("iso3", "yil"), all.x = TRUE)
sdg_saureus <- sa_kar[, .(ulke_yil = .N), by = .(kullanim, ayni_ulke_yilda_kan_ilaclari = fifelse(is.na(ilaclar), "yok", ilaclar))][order(kullanim)]

# G6: N bantları (yalnız kan)
bant <- function(x) cut(x, c(-Inf, 0, 9, 19, 29, Inf), labels = c("0", "1-9", "10-19", "20-29", "30+"))
g6 <- dcast(g[kan == TRUE, .(hucre = .N), by = .(kullanim, N_bandi = bant(N))],
            N_bandi ~ kullanim, value.var = "hucre", fill = 0)
g6_eslenen <- dcast(g[!is.na(atlas_grup), .(hucre = .N), by = .(kullanim, N_bandi = bant(N))],
                    N_bandi ~ kullanim, value.var = "hucre", fill = 0)

# G7: seri yapısı (kan; ülke × enf. türü × patojen × ilaç)
seri <- g[kan == TRUE, .(ilk_yil = min(yil), son_yil = max(yil), yil_sayisi = uniqueN(yil),
                         yillar = list(sort(unique(yil)))),
          by = .(kullanim, iso3, enf_turu, patojen, ilac, atlas_grup)]
seri[, bos_yil := son_yil - ilk_yil + 1L - yil_sayisi]
seri[, bos_yillar := vapply(seq_len(.N), function(i) {
  b <- setdiff(ilk_yil[i]:son_yil[i], yillar[[i]]); if (length(b)) paste(b, collapse = " ") else "" }, "")]
seri[, seri_kesintili := bos_yil > 0]
seri[, yillar := NULL]
g <- merge(g, seri[, .(kullanim, iso3, enf_turu, patojen, ilac, seri_kesintili)],
           by = c("kullanim", "iso3", "enf_turu", "patojen", "ilac"), all.x = TRUE, sort = FALSE)
g[is.na(seri_kesintili), seri_kesintili := FALSE]
seri_uzunluk <- dcast(seri[, .N, by = .(kullanim, yil_sayisi)], yil_sayisi ~ kullanim, value.var = "N", fill = 0)
seri_uzunluk_eslenen <- dcast(seri[!is.na(atlas_grup), .N, by = .(kullanim, yil_sayisi)], yil_sayisi ~ kullanim, value.var = "N", fill = 0)

# Kapsam (yapısal)
kullanim_ozet <- g[, .(satir = .N, ulke = uniqueN(iso3), ilk_yil = min(yil), son_yil = max(yil)), by = kullanim][order(kullanim)]
ulke_yil <- dcast(unique(g[kan == TRUE, .(kullanim, iso3, yil)])[, .N, by = .(kullanim, yil)], yil ~ kullanim, value.var = "N", fill = 0)
uyum_ulkeleri <- unique(g[kullanim == "uyum", .(iso3, ulke_adi)])[order(iso3)]
ab_aea_glassta_yok <- setdiff(ab_aea, g$iso3)
esleme_tablosu <- g[kan == TRUE, .(satir = .N, tekrar = sum(kullanim == "tekrar"), uyum = sum(kullanim == "uyum"),
                                   disarida_uk = sum(kullanim == "disarida_uk")),
                    by = .(patojen, ilac, enf_turu, atlas_grup, esleme_durumu)][order(patojen, ilac)]

# Satır denkliği
denklik <- data.table(olcu = c("ham satır", "temiz tablo satırı", "kullanım etiketleri toplamı"),
                      sayi = c(n_ham, nrow(g), sum(kullanim_ozet$satir)))
if (length(unique(denklik$sayi)) != 1) stop("Satır denkliği bozuldu")

kontrol_ozet <- data.table(
  kontrol = c("G1 anahtar yinelenen satır", "G1 ISO3 ↔ ülke adı bire bir değil", "G1 ISO3 → DSÖ bölgesi bire bir değil",
              "G1 yıl 2018–2024 dışında", "G1 beklenmeyen enfeksiyon türü × örnek",
              "G2 sayım geçersiz (toplam)", "  G2a negatif", "  G2b tamsayı değil", "  G2c R > N", "  G2d N > N_toplam",
              "G3 %R != 100 R/N (son basamağın bir birimi)", "  G3 bakılabilen hücre",
              "G4 N = 0", "G5 N_toplam patojen içinde birden çok değer (grup)",
              "G7 kesintili seri (kan)", "G7 seri sayısı (kan)"),
  sayi = c(g1_yinelenen, g1_iso_ad, g1_iso_bolge, g1_yil_disi, g1_enf_ornek,
           sum(g$tutarsiz_sayim), sum(g$g2_negatif), sum(g$g2_tamsayi), sum(g$g2_R_asim), sum(g$g2_N_asim),
           sum(g$tutarsiz_pct), sum(g$g3_bakilabilir),
           sum(g$n_sifir), g5[farkli_N_toplam > 1, .N],
           sum(seri$seri_kesintili), nrow(seri)))
bayrak_kullanim <- g[, .(satir = .N, tutarsiz_sayim = sum(tutarsiz_sayim), tutarsiz_pct = sum(tutarsiz_pct),
                         n_sifir = sum(n_sifir), seri_kesintili = sum(seri_kesintili)), by = kullanim][order(kullanim)]

# ---- F. Çıktılar --------------------------------------------------------------------
glass_hucre <- g[, .(iso3, ulke_adi, who_bolge, yil, enf_turu, ornek, patojen, ilac,
                     N_toplam, N, R, pct_R, ab_aea, kullanim, sdg, sdg_ecoli_3gc, atlas_grup, esleme_durumu,
                     tutarsiz_sayim, tutarsiz_pct, n_sifir, seri_kesintili)]
setorderv(glass_hucre, c("iso3", "yil", "enf_turu", "patojen", "ilac"))
fwrite(glass_hucre, file.path(turet, "glass_hucre.csv"))
fwrite(seri[order(kullanim, iso3, patojen, ilac)], file.path(turet, "glass_seri.csv"))
ozet_sha <- sapply(c("glass_hucre.csv", "glass_seri.csv"), function(f) digest(file = file.path(turet, f), algo = "sha256"))
writeLines(paste0(ozet_sha, "  ", names(ozet_sha)), file.path(turet, "SHA256SUMS_glass.txt"))

fwrite(denklik,              file.path(cikti, "01_satir_denkligi.csv"))
fwrite(kullanim_ozet,        file.path(cikti, "02_kullanim_ozeti.csv"))
fwrite(kontrol_ozet,         file.path(cikti, "03_kontrol_ozeti.csv"))
fwrite(bayrak_kullanim,      file.path(cikti, "04_bayrak_kullanim.csv"))
fwrite(cevrilemeyen,         file.path(cikti, "05_sayi_donusumu.csv"))
fwrite(ondalik_dagilim,      file.path(cikti, "05_pct_ondalik_dagilimi.csv"))
fwrite(g3_fark_ozet,         file.path(cikti, "06_G3_fark_buyuklugu.csv"))
fwrite(g4,                   file.path(cikti, "07_G4_N_sifir.csv"))
fwrite(g5_ozet,              file.path(cikti, "08_G5_N_toplam.csv"))
fwrite(g5_sdg,               file.path(cikti, "08_G5_sdg_N_toplam.csv"))
fwrite(sdg_ecoli,            file.path(cikti, "09_sdg_ecoli_tek_ilac.csv"))
fwrite(sdg_saureus,          file.path(cikti, "09_sdg_saureus_kan_satirlari.csv"))
fwrite(g6,                   file.path(cikti, "10_G6_N_bandi_kan.csv"))
fwrite(g6_eslenen,           file.path(cikti, "10_G6_N_bandi_eslenen.csv"))
fwrite(seri_uzunluk,         file.path(cikti, "11_G7_seri_uzunluk.csv"))
fwrite(seri_uzunluk_eslenen, file.path(cikti, "11_G7_seri_uzunluk_eslenen.csv"))
fwrite(seri[seri_kesintili == TRUE][order(kullanim, iso3, patojen, ilac)], file.path(cikti, "11_G7_kesintili_seriler.csv"))
fwrite(ulke_yil,             file.path(cikti, "12_yil_basina_ulke_kan.csv"))
fwrite(uyum_ulkeleri,        file.path(cikti, "12_uyum_ulkeleri.csv"))
writeLines(ab_aea_glassta_yok, file.path(cikti, "12_glassta_olmayan_ab_aea.txt"))
fwrite(esleme_tablosu,       file.path(cikti, "13_ilac_grup_esleme_tablosu.csv"))
fwrite(enf_ornek,            file.path(cikti, "14_enf_turu_ornek.csv"))
writeLines(c(paste("Tohum:", TOHUM), paste("Tarih:", format(Sys.time(), "%Y-%m-%d %H:%M")),
             paste("Ham satır:", n_ham), capture.output(sessionInfo())),
           file.path(cikti, "99_oturum.txt"))

# Konsola yalnız sayımlar (R ve %R düzeyi yazılmaz)
print(denklik); print(kullanim_ozet); print(kontrol_ozet); print(cevrilemeyen); print(ondalik_dagilim)
print(g3_fark_ozet); print(g4); print(g5_ozet); print(g5_sdg); print(sdg_ecoli); print(sdg_saureus)
print(g6); print(g6_eslenen); print(seri_uzunluk); print(seri_uzunluk_eslenen); print(ulke_yil)
print(uyum_ulkeleri); print(ab_aea_glassta_yok); print(esleme_tablosu, nrows = 200)
