# r01_rapor_tablolar.R
# Rapor 01 (betimsel rapor) için LaTeX tablolarını output/04_betimsel/ çıktılarından üretir.
# Yeni hesap yok; yalnız 04_betimsel.R çıktıları biçimlendirilir.
# Kullanım (proje kökünden): Rscript scripts/r01_rapor_tablolar.R

set.seed(20261209)
suppressPackageStartupMessages({ library(data.table); library(knitr) })
girdi <- file.path(getwd(), "output", "04_betimsel")
cikti <- file.path(getwd(), "raporlar", "rapor01", "tablolar")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

r   <- function(f) fread(file.path(girdi, f), encoding = "UTF-8")
sy  <- function(x, d = 0) formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ",")
yaz <- function(df, ad, baslik, etiket, hiza, kucuk = FALSE, ust = NULL) {
  tx <- kable(df, format = "latex", booktabs = TRUE, align = strsplit(hiza, "")[[1]], escape = FALSE,
              caption = baslik, label = etiket, linesep = "")
  if (kucuk) tx <- sub("\\centering", "\\centering\\footnotesize\\setlength{\\tabcolsep}{4pt}", tx, fixed = TRUE)
  # İsteğe bağlı üst başlık satırı (ör. sütun gruplarının dönemi)
  if (!is.null(ust)) tx <- sub("\\toprule", paste0("\\toprule\n", ust), tx, fixed = TRUE)
  # Sayfaya sığmayan geniş tablolar küçültülür (rapordaki \\sigdir komutu; dar tablolar büyütülmez)
  tx <- sub("\\begin{tabular}", "\\sigdir{\\begin{tabular}", tx, fixed = TRUE)
  tx <- sub("\\end{tabular}", "\\end{tabular}}", tx, fixed = TRUE)
  writeLines(tx, file.path(cikti, paste0(ad, ".tex")))
}
it <- function(x) gsub("^(Acinetobacter|E\\. faecalis|E\\. faecium|E\\. coli|K\\. pneumoniae|P\\. aeruginosa|S\\. aureus|S\\. pneumoniae)",
                       "\\\\emph{\\1}", x)

# T1 · Hücre başına N (bütün ülkeler, bütün yıllar)
t1 <- r("Y1a_N_grup.csv")[, .(Grup = it(grup_etiket), `Hücre` = sy(n), `Medyan` = sy(medyan, 1), `1. çeyrek` = sy(q1, 1),
                              `3. çeyrek` = sy(q3, 1), `En küçük` = sy(en_kucuk), `En büyük` = sy(en_buyuk), `Çarpıklık` = sy(carpiklik, 1))]
yaz(t1, "t1_N_grup", "Hücre başına test edilen izolat sayısı (N), patojen--ilaç grubuna göre (bütün ülkeler, 2000--2025)", "N_grup", "lrrrrrrr", TRUE)

# T2 · Seri yapısı (keşif / doğrulama / bölme dışı)
y4 <- r("Y4_seri_uzunlugu.csv")
t2 <- y4[, .(Seri = sum(seri), Kesintili = sum(kesintili), `Eğitimde 5 yıldan az (2005 başlangıcı)` = sum(egitimde_5_yildan_az_2005),
             `Eğitimde hiç yok` = sum(egitimde_hic_yok)), by = yari]
t2[, yari := c(kesif = "Keşif", dogrulama = "Doğrulama", bolme_disi = "Bölme dışı (Lihtenştayn)")[yari]]
setnames(t2, "yari", "Grup")
yaz(t2, "t2_seri", "Seri yapısı ve eğitim dönemindeki yıl sayısı", "seri", "lrrrr")

# T3 · Ülke toplam N'inde en büyük yıllık değişimler (yapısal)
t3 <- r("Y5b_en_buyuk_N_sicramalari.csv")[1:15, .(`Ülke` = iso3, Grup = c(kesif = "Keşif", dogrulama = "Doğrulama")[yari],
                                               `Yıllar` = paste0(yil0, "--", yil), `Önceki N` = sy(N0), `Sonraki N` = sy(toplam_N),
                                               `Kat` = sy(kat, 2))]
yaz(t3, "t3_N_sicrama", "Ülkenin toplam test edilen izolat sayısında yıldan yıla en büyük 15 değişim (bütün ülkeler, bütün yıllar)", "N_sicrama", "llrrrr")

# T4 · GLASS yapısal (yıl başına)
t4 <- r("Y7b_GLASS_yil.csv")[, .(`Küme` = fifelse(kullanim == "tekrar", "Tekrar (AB/AEA dışı)", "Uyum (AB/AEA + UK)"), `Yıl` = yil,
                                 `Ülke` = ulke, `Hücre` = sy(hucre), `N medyanı` = sy(medyan, 1))]
yaz(t4, "t4_glass", "GLASS kan verisi: yıl başına ülke, hücre ve N medyanı (direnç değeri yok)", "glass", "lrrrr")

# T5 · Direnç oranının dağılımı (keşif, 2000--2016)
d1 <- r("D1a_dagilim_gosterge_donem.csv")[donem == "2000–2016"]
p  <- d1[olcek == "p (R/N)"]; lg <- d1[olcek == "ampirik logit"]
d2 <- r("D2_sifir_bir_hucreler.csv")
t5 <- merge(p[, .(gosterge, n, havuzlanmis_p, ortalama, medyan, ss, carpiklik, fazla_basiklik)],
            lg[, .(gosterge, logit_ss = ss, logit_carp = carpiklik)], by = "gosterge", sort = FALSE)
t5 <- merge(t5, d2[, .(gosterge, p_sifir)], by = "gosterge", sort = FALSE)
t5 <- t5[, .(`Gösterge` = it(gosterge), `Hücre` = n, `Havuz. \\%` = sy(100 * havuzlanmis_p, 1), `Ort. \\%` = sy(100 * ortalama, 1),
             `Medyan \\%` = sy(100 * medyan, 1), `SS \\%` = sy(100 * ss, 1), `Çarp.` = sy(carpiklik, 2), `Basık.` = sy(fazla_basiklik, 2),
             `Logit SS` = sy(logit_ss, 2), `Logit çarp.` = sy(logit_carp, 2), `R = 0` = p_sifir)]
yaz(t5, "t5_dagilim", "Direnç oranının dağılımı: keşif grubu, 2000--2016", "dagilim", "lrrrrrrrrrr", TRUE)

# T6 · Varyans ve aşırı yayılım (keşif)
d3 <- r("D3_seri_ici_seriler_arasi_varyans.csv")
d5 <- r("D5a_asiri_yayilim_gosterge.csv")[donem == "2005–2016"]
d5b <- r("D5b_asiri_yayilim_seri_dagilimi.csv")
t6 <- merge(d3[, .(gosterge, seriler_arasi_varyans, seri_ici_varyans_ort, seri_ici_gozlenen_bolu_beklenen)],
            d5[, .(gosterge, degisim, asiri_yayilim_orani, z2_medyan, abs_z_1_96_ustu_oran)], by = "gosterge", all.x = TRUE, sort = FALSE)
t6 <- merge(t6, d5b[, .(gosterge, seri_medyan = medyan)], by = "gosterge", all.x = TRUE, sort = FALSE)
t6 <- t6[, .(`Gösterge` = it(gosterge), `Arası var.` = sy(seriler_arasi_varyans, 2), `İçi var.` = sy(seri_ici_varyans_ort, 2),
             `İçi / binom*` = sy(seri_ici_gozlenen_bolu_beklenen, 1), `Değişim` = degisim,
             `Ort. $z^2$` = sy(asiri_yayilim_orani, 1), `Medyan $z^2$` = sy(z2_medyan, 2),
             `Ort./medyan` = sy(asiri_yayilim_orani / z2_medyan, 1),
             `$|z|>1{,}96$` = sy(abs_z_1_96_ustu_oran, 2),
             `Seri $z^2$ medyanı` = fifelse(is.na(seri_medyan), "--", sy(seri_medyan, 1)))]
yaz(t6, "t6_varyans", "Seri içi ve seriler arası varyans (logit; 2000--2016) ve yıllar arası değişimin aşırı yayılım ölçüleri (2005--2016): keşif grubu", "varyans", "lrrrrrrrrr", TRUE,
    ust = " & \\multicolumn{3}{c}{\\textbf{2000--2016}: seriler (logit)} & \\multicolumn{6}{c}{\\textbf{2005--2016}: ardışık yıl değişimleri (bütün hücreler)}\\\\\n\\cmidrule(lr){2-4}\\cmidrule(lr){5-10}")

# T6b · N ≥ 30 alt sınırıyla aşırı yayılım ve toplamsal ölçüler (keşif)
n30 <- r("D5a_N30_asiri_yayilim_gosterge.csv")[donem == "2005–2016"]
d5d <- r("D5d_logit_degisim_fazla_varyans.csv")[donem == "2005–2016" & alt_sinir == "N>=30"]
t6b <- merge(n30[, .(gosterge, degisim, asiri_yayilim_orani, z2_medyan, ort_bolu_medyan, abs_z_1_96_ustu_oran)],
             d3[, .(gosterge, fazla_med = seri_ici_fazla_varyans_medyan)], by = "gosterge", sort = FALSE)
t6b <- merge(t6b, d5d[, .(gosterge, fazla_degisim = fazla_varyans)], by = "gosterge", sort = FALSE)
t6b <- t6b[order(match(gosterge, d3$gosterge))]
t6b <- t6b[, .(`Gösterge` = it(gosterge), `Seri içi fazla var.` = sy(fazla_med, 2), `Değişim` = degisim, `Ort. $z^2$` = sy(asiri_yayilim_orani, 1),
               `Medyan $z^2$` = sy(z2_medyan, 2), `Ort./medyan` = sy(ort_bolu_medyan, 1),
               `$|z|>1{,}96$` = sy(abs_z_1_96_ustu_oran, 2), `Yıllık değişim fazla var.` = sy(fazla_degisim, 2))]
yaz(t6b, "t6b_N30", "Aşırı yayılım ölçüleri ``iki yılda da N $\\geq$ 30'' alt sınırıyla ve gruplar arasında karşılaştırılabilir toplamsal ölçüler: keşif grubu", "N30", "lrrrrrrr", TRUE,
    ust = " & \\multicolumn{1}{c}{\\textbf{2000--2016}} & \\multicolumn{6}{c}{\\textbf{2005--2016}: ardışık yıl değişimleri, iki yılda da N $\\geq$ 30}\\\\\n\\cmidrule(lr){2-2}\\cmidrule(lr){3-8}")

# T7 · En büyük standartlaştırılmış yıllar arası değişimler (keşif, 2000--2016)
t7 <- r("D7_en_buyuk_standart_degisimler.csv")[1:15, .(`Ülke` = iso3, `Gösterge` = it(gosterge), `Yıllar` = paste0(yil0, "--", yil),
                                                     `N (önce / sonra)` = paste0(sy(N0), " / ", sy(N)),
                                                     `Oran \\% (önce / sonra)` = paste0(sy(100 * p0, 1), " / ", sy(100 * p, 1)), `$z$` = sy(z, 1))]
yaz(t7, "t7_aykiri", "Kendi binom hatasına göre en büyük 15 yıllar arası değişim (keşif grubu, 2000--2016)", "aykiri", "lllrrr", TRUE)

# T8 · I payı (keşif, 2000--2016)
d6 <- r("D6_I_S_payi.csv")
t8 <- d6[, .(Yil = .N, I_ort = mean(I_pay_ort), I_min = min(I_pay_ort), I_max = max(I_pay_ort)), by = gosterge][order(-I_ort)]
t8 <- t8[, .(`Gösterge` = it(gosterge), `Yıl` = Yil, `I payı ort. \\%` = sy(100 * I_ort, 1), `Yıllık en küçük \\%` = sy(100 * I_min, 1),
             `Yıllık en büyük \\%` = sy(100 * I_max, 1))]
yaz(t8, "t8_I_payi", "Artırılmış maruziyette duyarlı (I) payı: keşif grubu, 2000--2016 (I'nın tanımlı olduğu gruplar)", "I_payi", "lrrrr", TRUE)
cat("Tablolar yazıldı:", length(list.files(cikti)), "\n")
