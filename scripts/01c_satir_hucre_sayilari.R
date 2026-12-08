# 01c_satir_hucre_sayilari.R
# Aşama 1: her dosyada ham satır, analiz hücresi, seri, ülke, yıl, patojen, ilaç sayıları
# ve payda (test edilen izolat) toplamı. Test YOK; sonuç değişkeni (R, %R) özetlenmez.
# Kullanım (proje kökünden): Rscript scripts/01c_satir_hucre_sayilari.R

set.seed(20261208)
suppressPackageStartupMessages(library(data.table))
ham   <- file.path(getwd(), "data", "raw")
cikti <- file.path(getwd(), "output", "01_yapisal_envanter")

# AB/AEA + UK (ISO3); GLASS ve ResistanceMap'te Avrupa kısmını ayırmak için
ab_aea <- c("AUT","BEL","BGR","HRV","CYP","CZE","DNK","EST","FIN","FRA","DEU","GRC",
            "HUN","IRL","ITA","LVA","LTU","LUX","MLT","NLD","POL","PRT","ROU","SVK",
            "SVN","ESP","SWE","ISL","LIE","NOR","GBR")

say <- function(kaynak, alt, dt, ulke, yil, patojen, ilac, ornek = NULL, payda) {
  hucre_anahtar <- c(ulke, yil, patojen, ilac, ornek)
  seri_anahtar  <- c(ulke, patojen, ilac, ornek)
  data.table(
    kaynak = kaynak, alt_kume = alt,
    satir = nrow(dt),
    hucre = uniqueN(dt, by = hucre_anahtar),
    seri = uniqueN(dt, by = seri_anahtar),
    ulke = uniqueN(dt[[ulke]]),
    yil = paste(range(as.integer(dt[[yil]])), collapse = "–"),
    ulke_yil = uniqueN(dt, by = c(ulke, yil)),
    patojen = uniqueN(dt[[patojen]]),
    ilac = uniqueN(dt[[ilac]]),
    payda_toplami = if (is.null(payda)) NA_real_ else sum(as.numeric(dt[[payda]]), na.rm = TRUE)
  )
}

sonuc <- list()

# ---- ATLAS: uzun biçim; bir hücre = Population × RegionCode × Time ----
a <- fread(file.path(ham, "atlas_official_2026-12-01.csv"), colClasses = "character")
a[, patojen := sub("\\|.*$", "", Population)]
a[, grup    := sub("^[^|]*\\|", "", Population)]
a[, tur := fifelse(grepl("Data quality", grup), "kalite",
           fifelse(grepl("^Combined", grup), "turetilmis", "tekil"))]
# Payda satırları (Total tested isolates); bastırma yalnız % satırlarında, sayımlar tam
an <- a[Indicator == "Total tested isolates"]
sonuc[[length(sonuc) + 1]] <- data.table(kaynak = "ATLAS", alt_kume = "ham (tüm gösterge satırları)",
  satir = nrow(a), hucre = uniqueN(a, by = c("Population", "RegionCode", "Time")),
  seri = uniqueN(a, by = c("Population", "RegionCode")), ulke = uniqueN(a$RegionCode),
  yil = paste(range(as.integer(a$Time)), collapse = "–"),
  ulke_yil = uniqueN(a, by = c("RegionCode", "Time")), patojen = uniqueN(a$patojen),
  ilac = uniqueN(a$grup), payda_toplami = NA_real_)
for (t in c("tekil", "turetilmis")) {
  sonuc[[length(sonuc) + 1]] <- say("ATLAS", paste0("N satırı olan hücreler: ", t), an[tur == t],
                                    "RegionCode", "Time", "patojen", "grup", payda = "NumValue")
}
sonuc[[length(sonuc) + 1]] <- say("ATLAS", "kalite (completeness) hücreleri", a[tur == "kalite"],
                                  "RegionCode", "Time", "patojen", "grup", payda = NULL)
# Tekil hücrelerden S ve I'si de olanlar
si <- a[tur == "tekil" & Indicator == "S - susceptible isolates", .(Population, RegionCode, Time)]
sonuc[[length(sonuc) + 1]] <- say("ATLAS", "tekil hücreler: S ve I de var", an[tur == "tekil"][si, on = .(Population, RegionCode, Time), nomatch = 0],
                                  "RegionCode", "Time", "patojen", "grup", payda = "NumValue")
sonuc[[length(sonuc) + 1]] <- say("ATLAS", "tekil hücreler: 2005–2025", an[tur == "tekil" & as.integer(Time) >= 2005],
                                  "RegionCode", "Time", "patojen", "grup", payda = "NumValue")

# ---- GLASS yeni ----
g <- fread(file.path(ham, "GLASS_AMR_timeseries_all_2026-12-02.csv"), colClasses = "character")
g[, avrupa := Iso3 %in% ab_aea]
sonuc[[length(sonuc) + 1]] <- say("GLASS yeni", "ham", g, "Iso3", "Year", "PathogenName", "AbTargets", "Specimen", "InterpretableAST")
gs <- g[InfectionType != "SDG"]
sonuc[[length(sonuc) + 1]] <- say("GLASS yeni", "SDG kopyaları hariç", gs, "Iso3", "Year", "PathogenName", "AbTargets", "Specimen", "InterpretableAST")
sonuc[[length(sonuc) + 1]] <- say("GLASS yeni", "SDG hariç, AB/AEA dışı", gs[avrupa == FALSE], "Iso3", "Year", "PathogenName", "AbTargets", "Specimen", "InterpretableAST")
sonuc[[length(sonuc) + 1]] <- say("GLASS yeni", "SDG hariç, AB/AEA dışı, yalnız kan", gs[avrupa == FALSE & Specimen == "BLOOD"], "Iso3", "Year", "PathogenName", "AbTargets", "Specimen", "InterpretableAST")
sonuc[[length(sonuc) + 1]] <- say("GLASS yeni", "SDG hariç, AB/AEA, yalnız kan", gs[avrupa == TRUE & Specimen == "BLOOD"], "Iso3", "Year", "PathogenName", "AbTargets", "Specimen", "InterpretableAST")

# ---- GLASS eski ----
o <- fread(file.path(ham, "dis-veriler/compiled_WHO_GLASS_2022.csv"), colClasses = "character")
sonuc[[length(sonuc) + 1]] <- say("GLASS eski", "ham", o, "Iso3", "Year", "PathogenName", "AbTargets", "Specimen", "InterpretableAST")

# ---- ResistanceMap ----
r <- fread(file.path(ham, "dis-veriler/resistmap_data.csv"), colClasses = "character")
sonuc[[length(sonuc) + 1]] <- say("ResistanceMap", "ham", r, "ISO3", "year", "Organism", "Antimicrobial", payda = "IsolatesTested")
sonuc[[length(sonuc) + 1]] <- say("ResistanceMap", "AB/AEA", r[ISO3 %in% ab_aea], "ISO3", "year", "Organism", "Antimicrobial", payda = "IsolatesTested")

# ---- Emons ----
e <- fread(file.path(ham, "dis-veriler/summary_AMR_filtered.csv"), colClasses = "character")
sonuc[[length(sonuc) + 1]] <- say("Emons", "ham (yatan hasta)", e, "Country", "Year", "Pathogen", "Antibiotic", payda = "N")

# ---- drroutine ----
env <- new.env(); load(file.path(ham, "dis-veriler/drroutine.rda"), envir = env)
d <- as.data.table(env$drroutine)
sonuc[[length(sonuc) + 1]] <- data.table(kaynak = "drroutine (TB)", alt_kume = "ham",
  satir = nrow(d), hucre = NA_integer_, seri = NA_integer_, ulke = uniqueN(d$iso3),
  yil = paste(range(d$year, na.rm = TRUE), collapse = "–"),
  ulke_yil = uniqueN(d, by = c("iso3", "year")), patojen = 1L, ilac = NA_integer_, payda_toplami = NA_real_)

tablo <- rbindlist(sonuc, fill = TRUE)
fwrite(tablo, file.path(cikti, "05_satir_hucre_sayilari.csv"))
print(tablo)
