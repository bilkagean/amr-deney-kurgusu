# 00_glass_atlas_payda.R
# Yan deney (kurgudan bağımsız): GLASS'ın AB/AEA verisi ATLAS (EARS-Net) ile aynı
# izolat havuzundan mı geliyor? Yalnız PAYDALAR karşılaştırılır:
#   ATLAS "Total tested isolates" (grup, kan + BOS)  vs  GLASS InterpretableAST (tek ilaç, kan).
# Sonuç değişkeni (R, %R) okunmaz ve yazılmaz.
# Kullanım (proje kökünden): Rscript scripts/00_glass_atlas_payda.R

set.seed(20261208)
suppressPackageStartupMessages({ library(data.table); library(digest) })
ham   <- file.path(getwd(), "data", "raw")
cikti <- file.path(getwd(), "output", "00_payda")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

# SHA-256 kontrolü
sat <- readLines(file.path(ham, "SHA256SUMS.txt"))
for (s in sat) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(ham, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}

iso <- data.table(
  iso2 = c("AT","BE","BG","HR","CY","CZ","DK","EE","FI","FR","DE","EL","HU","IE","IT","LV","LT",
           "LU","MT","NL","PL","PT","RO","SK","SI","ES","SE","IS","LI","NO","UK"),
  iso3 = c("AUT","BEL","BGR","HRV","CYP","CZE","DNK","EST","FIN","FRA","DEU","GRC","HUN","IRL","ITA",
           "LVA","LTU","LUX","MLT","NLD","POL","PRT","ROU","SVK","SVN","ESP","SWE","ISL","LIE","NOR","GBR"))

# Eşleme: ATLAS grubu <-> GLASS ilaçları (EARS-Net Tablo 9 ve GLASS Tablo 7.2'deki ortak ilaçlar)
esle <- rbindlist(list(
  data.table(atlas = "Escherichia coli|Fluoroquinolones",                 glass_pat = "Escherichia coli",         ilac = c("Ciprofloxacin","Levofloxacin")),
  data.table(atlas = "Escherichia coli|Third-generation cephalosporins",  glass_pat = "Escherichia coli",         ilac = c("Cefotaxime","Ceftriaxone","Ceftazidime")),
  data.table(atlas = "Escherichia coli|Carbapenems",                      glass_pat = "Escherichia coli",         ilac = c("Imipenem","Meropenem")),
  data.table(atlas = "Klebsiella pneumoniae|Fluoroquinolones",            glass_pat = "Klebsiella pneumoniae",    ilac = c("Ciprofloxacin","Levofloxacin")),
  data.table(atlas = "Klebsiella pneumoniae|Third-generation cephalosporins", glass_pat = "Klebsiella pneumoniae", ilac = c("Cefotaxime","Ceftriaxone","Ceftazidime")),
  data.table(atlas = "Klebsiella pneumoniae|Carbapenems",                 glass_pat = "Klebsiella pneumoniae",    ilac = c("Imipenem","Meropenem")),
  data.table(atlas = "Acinetobacter spp.|Carbapenems",                    glass_pat = "Acinetobacter spp.",       ilac = c("Imipenem","Meropenem")),
  data.table(atlas = "Acinetobacter spp.|Aminoglycosides",                glass_pat = "Acinetobacter spp.",       ilac = c("Gentamicin")),
  data.table(atlas = "Acinetobacter spp.|Fluoroquinolones",               glass_pat = "Acinetobacter spp.",       ilac = c("Ciprofloxacin","Levofloxacin")),
  data.table(atlas = "Staphylococcus aureus|Meticillin (MRSA)",           glass_pat = "Staphylococcus aureus",    ilac = c("Methicillin resistance")),
  data.table(atlas = "Streptococcus pneumoniae|Penicillins",              glass_pat = "Streptococcus pneumoniae", ilac = c("Penicillin G"))
))
fwrite(esle, file.path(cikti, "01_esleme.csv"))

# ATLAS paydası
a <- fread(file.path(ham, "atlas_official_2026-12-01.csv"), colClasses = "character")
a <- a[Indicator == "Total tested isolates" & Population %in% unique(esle$atlas)]
a <- merge(a, iso, by.x = "RegionCode", by.y = "iso2")
a <- a[as.integer(Time) %between% c(2018, 2024),
       .(iso3, yil = as.integer(Time), atlas = Population, N_atlas = as.numeric(NumValue))]

# GLASS paydası (yalnız kan; S. aureus yalnız SDG altında olduğundan SDG satırları dahil, Specimen = BLOOD)
g <- fread(file.path(ham, "GLASS_AMR_timeseries_all_2026-12-02.csv"), colClasses = "character")
g <- g[Specimen == "BLOOD" & Iso3 %in% iso$iso3,
       .(iso3 = Iso3, yil = as.integer(Year), glass_pat = PathogenName, ilac = AbTargets,
         N_glass = as.numeric(InterpretableAST))]
g <- merge(g, esle, by = c("glass_pat", "ilac"))

# İlaç düzeyi eşleşme
il <- merge(g, a, by = c("iso3", "yil", "atlas"))
il[, oran := N_glass / N_atlas]
fwrite(il, file.path(cikti, "02_ilac_duzeyi_eslesme.csv"))

# Grup düzeyi: GLASS'ta gruptaki en büyük ilaç paydası (gruptaki en çok test edilen ilaç)
gr <- il[, .(N_glass_max = max(N_glass), ilac_sayisi = .N, N_atlas = N_atlas[1]), by = .(iso3, yil, atlas)]
gr[, oran := N_glass_max / N_atlas]
gr[, sinif := fcase(N_glass_max == N_atlas, "tam esit",
                    oran >= 0.95 & oran <= 1, "0.95-1 (GLASS biraz kucuk)",
                    oran > 1 & oran <= 1.05, "1-1.05 (GLASS biraz buyuk)",
                    oran < 0.95, "<0.95",
                    oran > 1.05, ">1.05")]
fwrite(gr, file.path(cikti, "03_grup_duzeyi_eslesme.csv"))

# Kapsam: eşleşebilecek ama eşleşmeyen hücreler
kapsam <- list(
  atlas_hucre = nrow(a),
  glass_hucre_grup = uniqueN(g[, .(iso3, yil, atlas)]),
  eslesen_grup = nrow(gr),
  yalniz_atlasta = nrow(fsetdiff(a[, .(iso3, yil, atlas)], gr[, .(iso3, yil, atlas)])),
  yalniz_glassta = nrow(fsetdiff(unique(g[, .(iso3, yil, atlas)]), gr[, .(iso3, yil, atlas)]))
)
writeLines(paste(names(kapsam), unlist(kapsam), sep = ": "), file.path(cikti, "04_kapsam.txt"))

ozet_sinif <- gr[, .N, by = sinif][order(-N)][, pay := round(N / sum(N), 3)]
ozet_patojen <- gr[, .(hucre = .N, tam_esit = sum(N_glass_max == N_atlas),
                       medyan_oran = round(median(oran), 3),
                       q10 = round(quantile(oran, .1), 3), q90 = round(quantile(oran, .9), 3)),
                   by = atlas][order(atlas)]
ozet_ulke <- gr[, .(hucre = .N, tam_esit = sum(N_glass_max == N_atlas),
                    medyan_oran = round(median(oran), 3),
                    min_oran = round(min(oran), 3), max_oran = round(max(oran), 3)), by = iso3][order(iso3)]
ozet_yil <- gr[, .(hucre = .N, tam_esit = sum(N_glass_max == N_atlas),
                   medyan_oran = round(median(oran), 3)), by = yil][order(yil)]
fwrite(ozet_sinif,   file.path(cikti, "05_ozet_sinif.csv"))
fwrite(ozet_patojen, file.path(cikti, "06_ozet_patojen_grup.csv"))
fwrite(ozet_ulke,    file.path(cikti, "07_ozet_ulke.csv"))
fwrite(ozet_yil,     file.path(cikti, "08_ozet_yil.csv"))
writeLines(c("Tohum: 20261208", capture.output(sessionInfo())), file.path(cikti, "99_oturum.txt"))

print(kapsam); print(ozet_sinif); print(ozet_patojen); print(ozet_ulke); print(ozet_yil)
