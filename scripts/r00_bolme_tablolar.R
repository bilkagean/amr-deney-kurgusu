# r00_bolme_tablolar.R
# Rapor 00 (rapor.pdf), "Ülke bölmesi" bölümü için LaTeX tablolarını üretir.
# Yeni kura yok: yalnız mühürlü output/03_bolme/k1_bolme.csv (SHA-256 denetlenir) ve
# atlas_seri.csv'nin yapısal sütunları (iso3, yil_sayisi) okunur. Direnç değeri okunmaz.
# Kullanım (proje kökünden): Rscript scripts/r00_bolme_tablolar.R

set.seed(20261208)
suppressPackageStartupMessages({ library(data.table); library(knitr); library(digest) })
kok   <- getwd()
turet <- file.path(kok, "data", "derived")
bdir  <- file.path(kok, "output", "03_bolme")
cikti <- file.path(kok, "raporlar", "rapor00", "tablolar")

# Mühür ve girdi denetimi
beklenen <- sub("\\s.*$", "", readLines(file.path(bdir, "SHA256SUMS_bolme.txt")))
if (digest(file = file.path(bdir, "k1_bolme.csv"), algo = "sha256") != beklenen) stop("k1_bolme.csv mühürle uyuşmuyor")
for (s in readLines(file.path(turet, "SHA256SUMS_atlas.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(turet, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}

b <- fread(file.path(bdir, "k1_bolme.csv"), encoding = "UTF-8")[yari != "bolme_disi"]
s <- fread(file.path(turet, "atlas_seri.csv"), select = c("iso3", "yil_sayisi"))
b <- merge(b, s[, .(seri = .N, seri_uzunluk_medyan = as.numeric(median(yil_sayisi))), by = iso3], by = "iso3")

tabaka_sirasi <- c("Batı büyük", "Batı küçük", "Orta büyük", "Orta küçük", "Doğu büyük", "Doğu küçük")
sayi <- function(x) formatC(x, format = "d", big.mark = ".", decimal.mark = ",")
yaz <- function(df, ad, baslik, etiket, hiza) {
  tx <- kable(df, format = "latex", booktabs = TRUE, align = strsplit(hiza, "")[[1]], escape = FALSE,
              caption = baslik, label = etiket, linesep = "")
  writeLines(tx, file.path(cikti, paste0(ad, ".tex")))
}

# Tablo 1: tabaka betimseli ve büyüklükleri
t1 <- b[, .(`Ülke` = .N, `Keşif` = sum(yari == "kesif"), `Doğrulama` = sum(yari == "dogrulama"),
            `N toplamı` = sum(N_egitim_2005_2016), `N medyanı` = as.numeric(median(N_egitim_2005_2016)),
            `N en küçük` = min(N_egitim_2005_2016), `N en büyük` = max(N_egitim_2005_2016),
            `Seri` = sum(seri), `Seri uzunluğu (medyan, yıl)` = as.numeric(median(seri_uzunluk_medyan))),
        by = .(Tabaka = tabaka)][order(match(Tabaka, tabaka_sirasi))]
top <- b[, .(Tabaka = "\\textbf{Toplam}", `Ülke` = .N, `Keşif` = sum(yari == "kesif"), `Doğrulama` = sum(yari == "dogrulama"),
             `N toplamı` = sum(N_egitim_2005_2016), `N medyanı` = as.numeric(median(N_egitim_2005_2016)),
             `N en küçük` = min(N_egitim_2005_2016), `N en büyük` = max(N_egitim_2005_2016),
             `Seri` = sum(seri), `Seri uzunluğu (medyan, yıl)` = as.numeric(median(seri_uzunluk_medyan)))]
t1 <- rbind(t1, top)
for (v in c("N toplamı", "N medyanı", "N en küçük", "N en büyük", "Seri")) set(t1, j = v, value = sayi(round(t1[[v]])))
t1[, `Seri uzunluğu (medyan, yıl)` := formatC(`Seri uzunluğu (medyan, yıl)`, format = "fg", decimal.mark = ",")]
yaz(t1, "t_tabaka_betimsel", "Tabakaların büyüklüğü ve yapısal betimsel değerleri (N: 2005--2016 toplam test edilen izolat)",
    "tabaka_betimsel", "lrrrrrrrrr")
f1 <- file.path(cikti, "t_tabaka_betimsel.tex")   # 10 sütun: sayfaya sığması için küçük yazı
writeLines(sub("\\centering", "\\centering\\footnotesize\\setlength{\\tabcolsep}{3.5pt}", readLines(f1), fixed = TRUE), f1)

# Tablo 2: grupların karşılaştırması
t2 <- b[, .(`Ülke` = .N, `N toplamı` = sum(N_egitim_2005_2016), `N medyanı` = as.numeric(median(N_egitim_2005_2016)),
            `Seri` = sum(seri), `Seri uzunluğu (medyan, yıl)` = as.numeric(median(seri_uzunluk_medyan))),
        by = .(Grup = fifelse(yari == "kesif", "Keşif", "Doğrulama"))][order(-Grup)]
for (v in c("N toplamı", "N medyanı", "Seri")) set(t2, j = v, value = sayi(round(t2[[v]])))
t2[, `Seri uzunluğu (medyan, yıl)` := formatC(`Seri uzunluğu (medyan, yıl)`, format = "fg", decimal.mark = ",")]
yaz(t2, "t_grup_denge", "Keşif ve doğrulama gruplarının yapısal karşılaştırması", "grup_denge", "lrrrrr")

# Tablo 3: tabakalardaki ülkeler ve grupları
b[, etiket := paste0(ulke, " (", sayi(N_egitim_2005_2016), ")")]
t3 <- b[order(match(tabaka, tabaka_sirasi), -N_egitim_2005_2016),
        .(`Keşif grubu` = paste(etiket[yari == "kesif"], collapse = ", "),
          `Doğrulama grubu` = paste(etiket[yari == "dogrulama"], collapse = ", ")),
        by = .(Tabaka = tabaka)]
tx <- kable(t3, format = "latex", booktabs = TRUE, align = c("l", ">{\\raggedright\\arraybackslash}p{6.2cm}", ">{\\raggedright\\arraybackslash}p{6.2cm}"), escape = FALSE,
            caption = "Tabakalardaki ülkeler ve düştükleri grup (parantez içinde 2005--2016 toplam N)",
            label = "tabaka_ulke", linesep = "\\addlinespace")
writeLines(tx, file.path(cikti, "t_tabaka_ulke.tex"))

print(t1); print(t2)
