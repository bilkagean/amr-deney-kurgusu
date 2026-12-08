# r00_rapor_tablolar.R
# Rapor 00 (rapor.pdf) için LaTeX tablolarını output/00_payda/ çıktılarından üretir.
# Yeni hesap yok; yalnız 00_glass_atlas_payda.R çıktıları biçimlendirilir.
# Kullanım (proje kökünden): Rscript scripts/r00_rapor_tablolar.R

set.seed(20261208)
suppressPackageStartupMessages({ library(data.table); library(knitr) })
girdi <- file.path(getwd(), "output", "00_payda")
cikti <- file.path(getwd(), "raporlar", "rapor00", "tablolar")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

tr <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")
yaz <- function(df, ad, baslik, etiket, hiza) {
  tx <- kable(df, format = "latex", booktabs = TRUE, align = hiza, escape = TRUE,
              caption = baslik, label = etiket, linesep = "")
  writeLines(tx, file.path(cikti, paste0(ad, ".tex")))
}

grup_tr <- c(
  "Acinetobacter spp.|Aminoglycosides"                     = "Acinetobacter -- Aminoglikozitler",
  "Acinetobacter spp.|Carbapenems"                         = "Acinetobacter -- Karbapenemler",
  "Acinetobacter spp.|Fluoroquinolones"                    = "Acinetobacter -- Florokinolonlar",
  "Escherichia coli|Carbapenems"                           = "E. coli -- Karbapenemler",
  "Escherichia coli|Fluoroquinolones"                      = "E. coli -- Florokinolonlar",
  "Escherichia coli|Third-generation cephalosporins"       = "E. coli -- 3. kuşak sefalosporinler",
  "Klebsiella pneumoniae|Carbapenems"                      = "K. pneumoniae -- Karbapenemler",
  "Klebsiella pneumoniae|Fluoroquinolones"                 = "K. pneumoniae -- Florokinolonlar",
  "Klebsiella pneumoniae|Third-generation cephalosporins"  = "K. pneumoniae -- 3. kuşak sefalosporinler",
  "Staphylococcus aureus|Meticillin (MRSA)"                = "S. aureus -- MRSA",
  "Streptococcus pneumoniae|Penicillins"                   = "S. pneumoniae -- Penisilinler")

# Tablo: eşleme
e <- fread(file.path(girdi, "01_esleme.csv"))
e <- e[, .(`GLASS ilaçları` = paste(ilac, collapse = ", ")), by = atlas]
e[, `ATLAS grubu` := grup_tr[atlas]]
yaz(e[, .(`ATLAS grubu`, `GLASS ilaçları`)], "t_esleme",
    "ATLAS grupları ile GLASS ilaçlarının eşlemesi", "esleme", "ll")

# Tablo: kapsam
k <- readLines(file.path(girdi, "04_kapsam.txt"))
k <- data.table(ad = sub(":.*", "", k), n = as.integer(sub(".*: ", "", k)))
ad_tr <- c(atlas_hucre = "ATLAS'ta eşlenebilir hücre (ülke × yıl × grup)",
           glass_hucre_grup = "GLASS'ta karşılığı olan hücre",
           eslesen_grup = "Eşleşen hücre",
           yalniz_atlasta = "Yalnız ATLAS'ta",
           yalniz_glassta = "Yalnız GLASS'ta (tamamı GBR 2020--2024)")
yaz(data.table(Kalem = ad_tr[k$ad], Hücre = k$n), "t_kapsam",
    "Eşleştirmenin kapsamı (AB/AEA + UK, kan, 2018--2024)", "kapsam", "lr")

# Tablo: oran sınıfları
s <- fread(file.path(girdi, "05_ozet_sinif.csv"))
sinif_tr <- c("tam esit" = "Tam eşit", "0.95-1 (GLASS biraz kucuk)" = "0,95--1 (GLASS biraz küçük)",
              "<0.95" = "0,95'ten küçük", "1-1.05 (GLASS biraz buyuk)" = "1--1,05 (GLASS biraz büyük)",
              ">1.05" = "1,05'ten büyük")
s <- s[match(names(sinif_tr), sinif)]
yaz(s[, .(`GLASS / ATLAS paydası` = sinif_tr[sinif], Hücre = N, Pay = paste0("%", tr(100 * pay, 1)))],
    "t_sinif", "Payda oranının dağılımı (n = 1169)", "sinif", "lrr")

# Tablo: grup bazında
p <- fread(file.path(girdi, "06_ozet_patojen_grup.csv"))
yaz(p[, .(Grup = grup_tr[atlas], Hücre = hucre, `Tam eşit` = tam_esit,
          Medyan = tr(medyan_oran), `%10` = tr(q10), `%90` = tr(q90))],
    "t_grup", "Grup bazında payda oranı (GLASS / ATLAS)", "grup", "lrrrrr")

# Tablo: ülke bazında
u <- fread(file.path(girdi, "07_ozet_ulke.csv"))
yaz(u[, .(Ülke = iso3, Hücre = hucre, `Tam eşit` = tam_esit, Medyan = tr(medyan_oran),
          `En küçük` = tr(min_oran), `En büyük` = tr(max_oran))],
    "t_ulke", "Ülke bazında payda oranı (GLASS / ATLAS)", "ulke", "lrrrrr")

# Tablo: yıl bazında
y <- fread(file.path(girdi, "08_ozet_yil.csv"))
yaz(y[, .(Yıl = yil, Hücre = hucre, `Tam eşit` = tam_esit, Medyan = tr(medyan_oran))],
    "t_yil", "Yıl bazında payda oranı (GLASS / ATLAS)", "yil", "rrrr")

# Tablo: oran > 1,05 olan hücrelerin ülkeleri
g <- fread(file.path(girdi, "03_grup_duzeyi_eslesme.csv"))
b <- g[oran > 1.05, .N, by = iso3][order(-N)]
yaz(b[, .(Ülke = iso3, Hücre = N)], "t_buyuk",
    "GLASS paydasının ATLAS'tan büyük olduğu hücreler (oran > 1,05)", "buyuk", "lr")

cat("Tablolar:", cikti, "\n")
