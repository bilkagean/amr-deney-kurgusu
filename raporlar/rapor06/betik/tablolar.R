# raporlar/rapor06/betik/tablolar.R
# Rapor 7'nin açıklayıcı tablolarını çıktı dosyalarından üretir (LaTeX parçaları: raporlar/rapor06/tablolar/*.tex).
# Hiçbir hesap yapmaz; yalnız okur, yuvarlar ve biçimler. Her tablonun altına kaynak dosya yazılır.
# Kullanım (depo kökünden): Rscript raporlar/rapor06/betik/tablolar.R
suppressMessages(library(data.table))
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
O <- function(...) file.path(kok, "output", ...)
cik <- file.path(kok, "raporlar", "rapor06", "tablolar"); dir.create(cik, showWarnings = FALSE, recursive = TRUE)

esc <- function(x) { x <- gsub("\\\\", "\\\\textbackslash{}", x); x <- gsub("([&%#_$])", "\\\\\\1", x); gsub("~", "\\\\textasciitilde{}", x) }
sayi <- function(x, d = 2) {
  if (is.logical(x)) return(ifelse(is.na(x), "---", ifelse(x, "evet", "hayır")))
  if (!is.numeric(x)) return(ifelse(is.na(x) | x == "", "---", esc(as.character(x))))
  out <- ifelse(is.na(x), "---", formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ","))
  out
}
p_bic <- function(p) ifelse(is.na(p), "---", ifelse(p < 0.001, "$<$0,001", formatC(p, format = "f", digits = 3, decimal.mark = ",")))
# tablo: dt (karakter sütunlar hazır), başlıklar, genişlikler (cm), başlık, kaynak, okunuş
tablo <- function(ad, dt, bas, gen, baslik, kaynak, okunus = NULL, boyut = "\\footnotesize") {
  stopifnot(ncol(dt) == length(bas), length(bas) == length(gen))
  bos <- 16.3 - 0.42 * length(gen); if (sum(gen) > bos) gen <- round(gen * bos / sum(gen), 2)   # sayfaya sığdır
  sp <- paste0(">{\\raggedright\\arraybackslash}p{", gen, "cm}", collapse = "")
  sat <- apply(as.matrix(dt), 1, function(r) paste(r, collapse = " & "))
  tx <- c(sprintf("{%s\\begin{longtable}{%s}", boyut, sp),
          sprintf("\\caption{%s\\label{t:%s}}\\\\", baslik, ad),
          "\\toprule", paste(paste0("\\textbf{", bas, "}"), collapse = " & "), "\\\\ \\midrule\\endhead",
          paste0(sat, " \\\\"), "\\bottomrule\\end{longtable}}",
          sprintf("\\vspace{-0.6em}{\\footnotesize\\textit{Kaynak:} \\dosya{%s}%s}\\par\\medskip", esc(kaynak),
                  if (is.null(okunus)) "" else paste0(" \\textit{Okunuşu:} ", okunus)))
  writeLines(tx, file.path(cik, paste0(ad, ".tex")))
}

# ---------------- Veri ve tasarım ----------------
b <- fread(O("03_bolme", "k1_bolme.csv"))
tablo("t01_bolme", b[order(yari, bolge, -N_egitim_2005_2016), .(esc(ulke), iso3, esc(bolge), esc(buyukluk), sayi(N_egitim_2005_2016, 0),
                     fcase(yari == "kesif", "keşif", yari == "dogrulama", "doğrulama", default = "bölme dışı"), esc(atama))],
      c("Ülke", "Kod", "Bölge", "Büyüklük", "İzolat 2005--16", "Yarı", "Atama"), c(2.6, 1.0, 1.6, 1.6, 2.0, 1.8, 5.4),
      "Ülke bölmesi (K1): 15 keşif, 15 doğrulama ülkesi", "output/03_bolme/k1_bolme.csv",
      "Kura bölge ve büyüklüğe göre tabakalıydı; değişkenliğe göre değil (Bölüm 6.2).")
y1 <- fread(O("04_betimsel", "Y1a_N_grup.csv"))
tablo("t02_grup_N", y1[, .(esc(patojen), esc(grup), sayi(n, 0), sayi(medyan, 0), paste0(sayi(q1, 0), "--", sayi(q3, 0)), sayi(en_buyuk, 0))],
      c("Tür", "Antimikrobiyal grup", "Hücre", "Medyan N", "Çeyrekler arası", "En büyük"), c(3.6, 4.2, 1.3, 1.6, 2.4, 1.6),
      "Grup başına yıllık test edilen izolat sayısı (bütün ülkeler, bütün yıllar; Rapor 2)", "output/04_betimsel/Y1a_N_grup.csv",
      "Bir hücre = bir ülke, bir grup, bir yıl. N: o yıl test edilen izolat sayısı.")
y3 <- fread(O("04_betimsel", "Y1c_N_ulke.csv"))
tablo("t03_ulke_N", y3[order(yari, -medyan), .(iso3, fifelse(yari == "kesif", "keşif", fifelse(yari == "dogrulama", "doğrulama", "dışarıda")), sayi(n, 0), sayi(medyan, 0), paste0(sayi(q1, 0), "--", sayi(q3, 0)))],
      c("Ülke", "Yarı", "Hücre", "Medyan N", "Çeyrekler arası"), c(1.4, 2.0, 1.4, 1.8, 2.6),
      "Ülke başına yıllık test edilen izolat sayısı (Rapor 2)", "output/04_betimsel/Y1c_N_ulke.csv")

# ---------------- Model ----------------
iy <- fread(O("07b_iyi_model", "02_iyi_model_kurali.csv"))
tablo("t04_iyi_model", iy[, .(esc(etiket), sayi(hucre, 0), sayi(MASE, 3), p_bic(DM_naif_p), p_bic(DM_egilim_p), p_bic(MZ_p), sayi(100 * kapsama, 1),
                               paste0(sayi(100 * kapsama_ga90_alt, 1), "--", sayi(100 * kapsama_ga90_ust, 1)))],
      c("Sürüm", "Hücre", "MASE", "DM naif $p$", "DM eğilim $p$", "MZ $p$", "Kapsama \\%", "\\%90 GA"), c(3.0, 1.2, 1.2, 1.6, 1.8, 1.4, 1.6, 2.0),
      "``İyi model'' sınavı: keşif grubu, iç doğrulama dilimi 2015--2016 (Rapor 5)", "output/07b_iyi_model/02_iyi_model_kurali.csv",
      "MASE $<1$: naif tahminden iyi. DM: Diebold--Mariano (HLN). MZ: Mincer--Zarnowitz. Kapsama hedefi \\%93--97.")

# ---------------- Benzetim ----------------
l01 <- fread(O("08_benzetim", "rapor", "09a_l01_covid_tip1_karari.csv"))
tablo("t05_l01", l01[, .(sayi(I_ulke, 0), fifelse(test == "ret_h1z_05", "H1-$z^2$", "H1-logit"), sayi(100 * ort_tip1, 1), sayi(100 * ort_bant_ust, 1), paste0(bandi_asan_hucre, " / ", toplam_hucre), sayi(l01_tetiklendi))],
      c("Ülke sayısı", "Test", "Ort. I. tip hata \\%", "Bant üstü sınırı \\%", "Bandı aşan hücre", "L-01 tetiklendi"), c(1.8, 2.0, 2.4, 2.4, 2.4, 2.2),
      "Benzetim: COVID içeren boş (etkisiz) hücrelerde H1'in I. tip hatası", "output/08_benzetim/rapor/09a_l01_covid_tip1_karari.csv",
      "Gerçek etki sıfırken testin yanlış alarm oranı; hedef \\%5. Bu sonuç H1'i veri açılmadan keşifsele aldırdı (S-11).")
gk <- fread(O("08_benzetim", "rapor", "09b_bolum43_guc_karari.csv"))
tablo("t06_guc", gk[, .(esc(hipotez), sayi(100 * ort_guc, 1), esc(not), sayi(gecti_80))],
      c("Test", "Güç \\%", "Not", "\\%80'i geçti"), c(4.6, 1.6, 6.4, 2.0),
      "Benzetim: ön kayıtlı karar hücrelerinde güç", "output/08_benzetim/rapor/09b_bolum43_guc_karari.csv")
hb <- fread(O("08_benzetim", "h3_rapor", "02_toplu_test_basvuru.csv"))
tablo("t07_h3_benzetim", hb[, .(sayi(kosul, 0), esc(asiri), esc(covid), esc(kompozisyon), sayi(LR_ort, 0), sayi(LR_q95, 0), sayi(sd_ort, 3), sayi(sd_q95, 3))],
      c("Koşul", "Aşırı yayılım", "COVID", "Kompozisyon", "LR ort.", "LR \\%95", "Eğim SS ort.", "Eğim SS \\%95"), c(1.2, 1.9, 1.4, 2.0, 1.7, 1.7, 2.0, 2.0),
      "H3 benzetimi: ayrışmasız 1.600 dünyada toplu test (koşul başına 200)", "output/08_benzetim/h3_rapor/02_toplu_test_basvuru.csv",
      "Gerçek ayrışma yokken bile LR 1.000--2.000 arasında: asimptotik $\\chi^2$ testi her dünyada alarm verir. Karar kuralı bu dağılıma göre ayarlandı.")

# ---------------- z ve kalibrasyon ----------------
z2 <- fread(O("09_suzgec_z", "02_ozet_yari_donem.csv")); zb <- fread(O("09b_d10b_duyarlilik", "02_ozet_yari_donem.csv"))
z2 <- merge(z2, zb[, .(yari, donem, z2_b = z2_ort, kap_b = kapsama)], by = c("yari", "donem"))
tablo("t08_z_ozet", z2[, .(fifelse(yari == "kesif", "keşif", "doğrulama"), fcase(donem == "egitim", "eğitim 2005--14", donem == "ic_dilim", "iç dilim 2015--16", default = "test 2017--25"),
                           sayi(hucre, 0), sayi(z2_ort, 3), sayi(100 * kapsama, 1), sayi(z_ort, 3), sayi(z2_b, 3), sayi(100 * kap_b, 1))],
      c("Yarı", "Dönem", "Hücre", "Ort. $z^2$", "Kapsama \\%", "Ort. $z$", "$z^2$ (S-20)", "Kapsama (S-20)"), c(1.8, 2.8, 1.2, 1.5, 1.7, 1.4, 1.7, 2.0),
      "Bir adım ileri tahmin hataları: yarı ve döneme göre", "output/09_suzgec_z/02_ozet_yari_donem.csv; output/09b_d10b_duyarlilik/",
      "Kalibre modelde ort. $z^2\\approx1$, kapsama $\\approx$\\%95. Doğrulamada $z^2<1$ ve kapsama $>$\\%95: aralıklar gereğinden geniş. S-20 sütunları: D-10 B duyarlılığı (sonuç değişmiyor).")
zy <- fread(O("09_suzgec_z", "03_dogrulama_yil.csv")); hy <- fread(O("11_bozulma", "04_yil_ozeti.csv"))
zy <- merge(zy, hy[, .(yil, h_hucre = hucre, h_z2 = z2_ort, h_kap = kapsama)], by = "yil", all.x = TRUE)
tablo("t09_z_yil", zy[, .(yil, sayi(hucre, 0), sayi(z2_ort, 3), sayi(100 * kapsama, 1), sayi(h_hucre, 0), sayi(h_z2, 3), sayi(100 * h_kap, 1))],
      c("Yıl", "Hücre (tümü)", "Ort. $z^2$", "Kapsama \\%", "Hücre (H\\textsubscript{A})", "Ort. $z^2$", "Kapsama \\%"), c(1.2, 2.0, 1.8, 1.8, 2.2, 1.8, 1.8),
      "Doğrulama ülkelerinde yıllara göre tahmin hatası", "output/09_suzgec_z/03_dogrulama_yil.csv; output/11_bozulma/04_yil_ozeti.csv",
      "İlk üç sütun bütün gruplar; son üç sütun H\\textsubscript{A} örneklemi (\\textit{Acinetobacter}'siz, 2015--2025). 2020 en yüksek yıl; sonra düşüyor.")

# ---------------- H_A ----------------
ch <- fread(O("11_bozulma", "01_chow_birincil.csv")); zt <- fread(O("11_bozulma", "02_zamanlama_betimsel.csv")); fl <- fread(O("11_bozulma", "03_florokinolon_2017.csv"))
tablo("t10_ha_chow", ch[, .(T, sayi(est, 3), sayi(se, 3), p_bic(p_tek), p_bic(p_holm), sayi(100 * kapsama_once, 1), sayi(100 * kapsama_sonra, 1), sayi(bozuldu_T))],
      c("$T$", "$\\beta_T$", "SH", "$p$ (tek)", "Holm $p$", "Kapsama önce \\%", "Kapsama sonra \\%", "Bozuldu"), c(1.0, 1.4, 1.2, 1.6, 1.6, 2.4, 2.4, 1.6),
      "H\\textsubscript{A} birincil: panel Chow öngörü testi", "output/11_bozulma/01_chow_birincil.csv",
      "``Bozuldu'' için Holm $p<0{,}05$ ve kapsama $<$\\%93 birlikte gerekir.")
tablo("t11_ha_zaman", rbind(zt[, .(T = as.character(T), kume = "bütün gruplar", sayi(est, 3), p_bic(p_tek), sayi(100 * kapsama_sonra, 1))],
                            fl[, .(T = as.character(T), kume = esc(kume), sayi(est, 3), p_bic(p_tek), sayi(100 * kapsama_sonra, 1))]),
      c("$T$", "Küme", "$\\beta_T$", "$p$ (tek)", "Kapsama sonra \\%"), c(1.2, 4.6, 1.6, 1.8, 2.6),
      "H\\textsubscript{A} betimsel: bütün aday başlangıç yılları ve 2017 florokinolon kuralı", "output/11_bozulma/02_zamanlama_betimsel.csv; 03_florokinolon_2017.csv",
      "Hiçbir yılda Holm öncesi bile \\%5 altında bozulma yok; 2017 florokinolon kuralı sonuç değiştirmiyor.")
sw <- fread(O("11_bozulma", "05_sup_wald.csv")); gr <- fread(O("11_bozulma", "06_giacomini_rossi.csv")); cr <- fread(O("11_bozulma", "08_christoffersen_yil_bootstrap.csv")); vb <- fread(O("11_bozulma", "09_varyans_bileseni_lrt.csv"))
tablo("t12_ha_ikincil", data.table(
  c("sup-Wald (yıl veriden)", "Giacomini--Rossi dalgalanma", "Christoffersen (yıl bootstrap)", "Varyans bileşeni LRT (yıl)"),
  c(sprintf("%s; en büyük $T=%d$", sayi(sw$sup_wald, 2), sw$yil_en_buyuk), sprintf("en büyük $|GR|$ = %s (2021); bütün yıllarda negatif", sayi(max(abs(gr$GR), na.rm = TRUE), 2)),
    sprintf("LR %s", sayi(cr$LR_ind, 2)), sprintf("LR %s; yıl SS %s", sayi(vb$LR, 2), sayi(vb$yil_sd, 3))),
  c(p_bic(sw$p_bootstrap), "kritik değer 3,01", p_bic(cr$p_bootstrap_yil), p_bic(vb$p_karisim)),
  c("kırılma gösterilemedi", "model naif tahminden \\textbf{daha iyi}; 2017--2022 pencerelerinde anlamlı, 2023--2025'te değil", "kapsama ihlalleri kümelenmiyor", "yıllar arasında ortak sapma var (2020)")),
  c("Test", "İstatistik", "$p$", "Yorum"), c(3.6, 5.0, 2.0, 5.0),
  "H\\textsubscript{A} ikincil testleri (karara girmez)", "output/11_bozulma/05--09",
  "Giacomini--Rossi kayıp farkı = model hatası $-$ naif (geçen yıl) hatası; negatif değer modelin daha iyi olduğunu gösterir. Betik çıktısındaki ``göreli performans değişti'' etiketi bu yönü belirtmez.")
tablo("t13_ha_gr", gr[!is.na(GR), .(yil, sayi(L, 3), sayi(kayan, 3), sayi(GR, 2))],
      c("Yıl", "Yıllık kayıp farkı", "3 yıllık kayan ort.", "GR istatistiği"), c(1.4, 3.0, 3.0, 2.6),
      "Giacomini--Rossi: modelin naif tahmine göre üstünlüğü, yıllara göre", "output/11_bozulma/06_giacomini_rossi.csv",
      "Her satır o yılda biten üç yıllık pencere. $|GR|>3{,}01$: \\%5'te anlamlı fark. Model bütün pencerelerde naiften iyi; fark 2017--2022 pencerelerinde anlamlı, 2023--2025'te anlamlı değil.")

# ---------------- H1 ----------------
h1 <- fread(O("12_h1", "01_h1_varyantlar.csv"))
h1[, ad := fcase(varyant == "birincil", "Birincil", varyant == "dengeli_panel", "Dengeli panel", varyant == "kompozisyon_kovaryat", "Kompozisyon kovaryatlı",
                 varyant == "acinetobacter_dahil", "Acinetobacter dahil", varyant == "bilesim_2019_haric_11_ulke", "2019 bileşim olaylı 11 ülke hariç",
                 varyant == "ulke_esit_agirlik", "Ülkeler eşit ağırlıklı", varyant == "nadir_4_gosterge_dahil", "Nadir 4 gösterge dahil",
                 varyant == "S11_covid_yogunluk_egimi", "S-11: COVID yoğunluk eğimli", varyant == "plasebo_yil_2014", "Plasebo: sahte yıl 2014",
                 varyant == "plasebo_yil_2015", "Plasebo: sahte yıl 2015", varyant == "plasebo_kontrol_8", "Plasebo: 8 kontrol ortalaması",
                 default = paste0("Plasebo: kontrol ", sub("plasebo_kontrol_tek_", "", varyant)))]
h1[, sira := fifelse(varyant == "birincil", 0L, fifelse(grepl("plasebo", varyant), 2L, 1L))]
tablo("t14_h1", h1[order(sira, ad, -xtfrm(yanit)), .(esc(ad), fifelse(yanit == "z2", "$z^2$", "logit"), sayi(est, 3), paste0(sayi(ci95_l, 3), " -- ", sayi(ci95_u, 3)), p_bic(p_tek), sayi(n_obs, 0))],
      c("Model", "Yanıt", "ATT", "\\%95 GA", "$p$ (tek)", "Gözlem"), c(5.4, 1.2, 1.5, 3.4, 1.6, 1.4),
      "H1 (standart değişikliği; keşifsel): bütün model sürümleri", "output/12_h1/01_h1_varyantlar.csv",
      "ATT: etkilenen gruplarda değişiklik sonrası ortalama etki (Sun--Abraham). Hipotez $>0$; logit kestirimleri her sürümde negatif. Plasebo satırlarında GA'nın sıfırı içermesi beklenir.")
k1 <- fread(O("12_h1", "03_karar_kurali_girdileri.csv")); k17 <- fread(O("17_evren", "02_h1_kural.csv"))
tablo("t15_h1_kural", data.table(c("1 Etki (Holm $p<0{,}05$)", "2 Öncül TOST", "3a Plasebo yıl", "3b 8 kontrolün her biri sıfırı içerir", "4 Dengeli panel (Holm)", "5 Kompozisyon (Holm)", "Karar"),
      c(sprintf("Holm %s %s", sayi(k17[yanit == "z2", k1_holm_p], 2), "\\no"), sprintf("en geniş GA %s $>$ 0,17 \\no", sayi(k1[yanit == "z2", k2_max_pre_ci90], 3)), "\\ok", "0/8 dışlıyor \\ok", "\\no", "\\no", "sağlanmadı"),
      c(sprintf("Holm %s %s", sayi(k17[yanit == "logit", k1_holm_p], 2), "\\no"), sprintf("en geniş GA %s $<$ 0,31 \\ok", sayi(k1[yanit == "logit", k2_max_pre_ci90], 3)), "\\ok", "1/8 dışlıyor \\no", "\\no", "\\no", "sağlanmadı")),
      c("Koşul (ön kayıt 7.3)", "$z^2$", "Logit"), c(6.0, 4.6, 4.6),
      "H1 karar kuralının koşulları", "output/12_h1/03_karar_kurali_girdileri.csv; output/17_evren/02_h1_kural.csv")

# ---------------- H2 ----------------
h2 <- fread(O("13_h2", "01_h2_varyantlar.csv"))
h2[, ad := fcase(varyant == "birincil", "Birincil", varyant == "birincil_2022_katsayisi", "Birincil: 2022 katsayısı", varyant == "logN_siz", "log N'siz",
                 varyant == "dengeli_panel", "Dengeli panel", varyant == "kompozisyon_kovaryat", "Kompozisyon kovaryatlı", varyant == "donem_2020_2022", "COVID dönemi 2020--22",
                 varyant == "ecdc_yogun_bakim", "ECDC yoğun bakım göstergesi", varyant == "geri_donus", "Geri dönüş (2023--25 $-$ 2020--21)", varyant == "duyarlilik_GEE_logit", "GEE (logit)",
                 varyant == "ikincil_hastane_farki", "İkincil: hastane $-$ diğer", varyant == "ikincil_hastane_farki_agirliksiz_sinif", "İkincil: hastane farkı, ağırlıksız",
                 varyant == "ikincil_hastane_farki_yalniz_dogrudan_21", "İkincil: hastane farkı, doğrudan 21", varyant == "ikincil_ortak_nabiz_ITS", "İkincil: ortak nabız (ITS)", default = varyant)]
h2[, sira := fifelse(varyant == "birincil", 0L, fifelse(grepl("ikincil", varyant), 2L, 1L))]
h2[, olc := fifelse(yanit == "logit" & !grepl("ITS|geri", varyant), sprintf("OR %s (%s--%s)", sayi(exp(10 * est), 3), sayi(exp(10 * ci95_l), 3), sayi(exp(10 * ci95_u), 3)), sprintf("%s (%s -- %s)", sayi(10 * est, 3), sayi(10 * ci95_l, 3), sayi(10 * ci95_u, 3)))]
h2[grepl("ITS|geri", varyant), olc := sprintf("%s (%s -- %s)", sayi(est, 3), sayi(ci95_l, 3), sayi(ci95_u, 3))]
tablo("t16_h2", h2[order(sira, ad, -xtfrm(yanit)), .(esc(ad), fifelse(yanit == "z2", "$z^2$", "logit"), olc, p_bic(p_tek), sayi(n_obs, 0))],
      c("Model", "Yanıt", "Etki (\\%95 GA)", "$p$ (tek)", "Gözlem"), c(6.0, 1.2, 4.6, 1.6, 1.4),
      "H2 (COVID): bütün model sürümleri", "output/13_h2/01_h2_varyantlar.csv",
      "Etki 10 puan aşırı ölüm başına: $z^2$ için artış, logit için odds oranı (OR). ITS ve geri dönüş satırları kendi ölçeklerinde. İkincil satırların BH düzeltmesi Tablo~\\ref{t:t21_bh}'de.")

# ---------------- H3 ----------------
mc <- fread(O("14_h3", "02_monte_carlo_kosul.csv")); hb2 <- hb[, .(kosul, asiri, covid, kompozisyon)]
mc <- merge(mc, hb2, by = "kosul")
tablo("t17_h3_mc", mc[, .(sayi(kosul, 0), esc(asiri), esc(covid), esc(kompozisyon), sayi(n_buyuk_esit, 0), p_bic(p_mc), sayi(sd_ortanca, 3))],
      c("Koşul", "Aşırı yayılım", "COVID", "Kompozisyon", "LR$_{null}\\ge$ gözlenen", "Monte Carlo $p$", "Eğim SS ortanca"), c(1.2, 2.0, 1.4, 2.0, 2.6, 2.2, 2.4),
      "H3: gözlenen LR (1.855,9) ve eğim SS (0,078) ile ayrışmasız benzetim dünyalarının karşılaştırması", "output/14_h3/02_monte_carlo_kosul.csv",
      "Karar kuralı sekiz koşulun en büyük $p$'sini alır (0,647). Gözlenen eğim SS'si bütün koşulların ortancasından küçük.")
tt <- fread(O("14_h3", "03_tek_tek_isaretler.csv"))
ad <- tt[sinif != "gecici"]
tablo("t18_h3_aday", ad[order(ulke, patojen, grup), .(ulke, esc(patojen), esc(grup), t_isaret, fifelse(yon > 0, "artış", "düşüş"), esc(yol), esc(gsub("_", " ", sinif)))],
      c("Ülke", "Tür", "Grup", "Yıl", "Yön", "Yol", "Sınıf"), c(1.0, 3.4, 3.6, 1.0, 1.2, 1.6, 3.4),
      sprintf("H3 tek tek (keşifsel; q = 0,01, k = 3): işaretlenen %d seriden geçici olmayan %d seri; sayılan aday = epidemiyolojik (%d) + tanım (%d) = %d; kompozisyon adayı %d; kalıcılık değerlendirilemez %d", nrow(tt), nrow(ad), tt[sinif=="epidemiyolojik_aday",.N], tt[sinif=="tanim_adayi",.N], tt[sinif %in% c("epidemiyolojik_aday","tanim_adayi"),.N], tt[sinif=="kompozisyon_adayi",.N], tt[sinif=="kalicilik_degerlendirilemez",.N]), "output/14_h3/03_tek_tek_isaretler.csv",
      "Ayrışmasız benzetim dünyasında aynı kuralla beklenen aday sayısının ortancası 20--33 (koşula göre); gözlenen sayı bunun altında. Adaylar ayrışma kanıtı değildir.")

# ---------------- Kompozisyon, Holm, BH ----------------
hd <- fread(O("15_kompozisyon", "03_hd_karari.csv"))
tablo("t19_hd", hd[, .(hipotez, fifelse(yanit == "z2", "$z^2$", "logit"), sayi(dengeli_sifiri_dislar), sayi(kovaryat_sifiri_dislar), esc(karar), paste0(sayi(jackknife_en_kucuk, 3), " -- ", sayi(jackknife_en_buyuk, 3)))],
      c("Hipotez", "Yanıt", "Dengeli GA sıfırı dışlar", "Kovaryatlı GA sıfırı dışlar", "Karar", "Bir ülke dışarıda aralığı"), c(1.4, 1.2, 2.4, 2.4, 4.0, 3.2),
      "H\\textsubscript{D}: kompozisyon rakip açıklaması", "output/15_kompozisyon/03_hd_karari.csv")
hm <- fread(O("17_evren", "01_holm_ailesi.csv"))
tablo("t20_holm", hm[, .(esc(test), p_bic(p_ham), p_bic(p_holm))], c("Test", "Ham $p$ (tek yönlü)", "Holm $p$"), c(4.0, 3.4, 2.6),
      "Birincil Holm ailesi (5 test, $\\alpha=0{,}05$)", "output/17_evren/01_holm_ailesi.csv")
bh <- fread(O("17c_ikincil_bh", "01_ikincil_bh.csv"))
tablo("t21_bh", bh[, .(esc(hipotez), esc(gsub("ikincil_", "", test)), fifelse(yanit == "z2", "$z^2$", "logit"), sayi(est, 4), p_bic(p_tek), p_bic(q_BH))],
      c("Hipotez", "Test", "Yanıt", "Kestirim", "$p$", "BH $q$"), c(2.4, 5.4, 1.2, 1.8, 1.6, 1.6),
      "İkincil aile: Benjamini--Hochberg (12 test; S-21)", "output/17c_ikincil_bh/01_ikincil_bh.csv",
      "Kestirimler 1 puan aşırı ölüm başına (H2) ya da kohort ATT'si (H1). Aile körlük sonrası, $p$'lere bakılmadan kural olarak tanımlandı.")

# ---------------- GLASS ve uyum ----------------
g2 <- fread(O("16_glass_tekrar", "01_h2_glass_ve_atlas.csv")); ta <- fread(O("16_glass_tekrar", "03_tekrar_ailesi.csv"))
tablo("t22_glass_h2", g2[, .(esc(kaynak), sayi(est, 3), sayi(se, 3), p_bic(p_tek), sayi(n_obs, 0), sayi(n_ulke, 0))],
      c("Kaynak", "$\\beta$", "SH", "$p$ (tek)", "Gözlem", "Ülke"), c(5.0, 1.6, 1.4, 1.8, 1.6, 1.2),
      "GLASS tekrarı, H2 (2018--2024)", "output/16_glass_tekrar/01_h2_glass_ve_atlas.csv")
tablo("t23_glass_aile", ta[, .(esc(test), p_bic(p_ham), p_bic(p_holm), esc(karar), p_bic(etkilesim_p), sayi(I2, 2))],
      c("Test", "Ham $p$", "Holm $p$", "Sınıf", "Etkileşim $p$", "$I^2$"), c(2.4, 1.6, 1.6, 6.0, 2.0, 1.2),
      "GLASS tekrar ailesi", "output/16_glass_tekrar/03_tekrar_ailesi.csv", "GLASS H3 asimptotik; benzetim ayarı yok, keşifsel okunur.")
us <- fread(O("10_uyum_revizyon", "03_uyum_grup_siniflari.csv"))
tablo("t24_uyum", us[, .(esc(patojen), esc(grup), sayi(n, 0), sayi(ulke, 0), sayi(ort_d, 3), paste0(sayi(ga90_l, 3), " -- ", sayi(ga90_u, 3)), esc(gsub("_", " ", sinif)))],
      c("Tür", "Grup", "Hücre", "Ülke", "Ort. fark", "\\%90 GA", "Sınıf"), c(3.2, 3.4, 1.2, 1.0, 1.5, 2.6, 3.4),
      "GLASS--ATLAS uyumu, grup başına (genel: 1.002 hücre, fark 0,009, eşdeğer; Lin CCC 0,976)", "output/10_uyum_revizyon/03_uyum_grup_siniflari.csv",
      "Fark: logit(GLASS) $-$ logit(ATLAS); eşdeğerlik sınırı $\\pm0{,}1$.")

# ---------------- Ek-1 ----------------
e1 <- fread(O("14b_ek1", "Ç15_ek1_k_testleri.csv"))
e1 <- e1[!olcu %like% "christoffersen|kupiec|woodbury|theta_p"]
tablo("t25_ek1", e1[order(kural, grup), .(kural, fifelse(grup == "kesif", "keşif", "doğrulama"), esc(gsub("_", " ", olcu)), sayi(deger, 3),
                                         fifelse(is.na(ga_alt), "---", paste0(sayi(ga_alt, 3), " -- ", sayi(ga_ust, 3))), sayi(n, 0), sayi(kural_saglandi))],
      c("Kural", "Grup", "Ölçü", "Değer", "GA", "n", "Sağlandı"), c(1.0, 1.7, 5.2, 1.4, 2.8, 1.3, 1.6),
      "Ek-1: keşif bulgularının yinelenmesi, bütün ölçüler", "output/14b_ek1/Ç15_ek1_k_testleri.csv",
      "Karar doğrulama satırlarındadır; keşif satırları ikincil. Eşikler Bölüm~\\ref{sec:ikincil}'deki tabloda.")

# ---------------- Tahmin ----------------
tg <- fread(O("18_kesifsel_tahmin", "02_grup_avrupa_ozeti.csv"))
tablo("t26_tahmin", tg[order(patojen, grup), .(esc(patojen), esc(grup), sayi(n_ulke, 0), sprintf("%s (%s--%s)", sayi(100 * izolat_agirlikli_2027_med, 1), sayi(100 * izolat_agirlikli_2027_l, 1), sayi(100 * izolat_agirlikli_2027_u, 1)),
                                         sayi(izolat_agirlikli_artis_olasiligi, 2), sayi(ulke_esit_artis_olasiligi, 2), sprintf("%d/%d/%d", artan, azalan, belirsiz))],
      c("Tür", "Grup", "Ülke", "2027 Avrupa \\% (\\%95)", "Artış ol. (izolat)", "Artış ol. (ülke eşit)", "Artan/azalan/belirsiz ülke"), c(3.0, 3.4, 1.0, 2.8, 1.6, 1.6, 2.2),
      "Keşifsel 2027 tahmini: grup başına Avrupa özeti", "output/18_kesifsel_tahmin/02_grup_avrupa_ozeti.csv",
      "Artış olasılığı: P(2027 $>$ 2025). Ülke düzeyinde hiçbir seri \\%90 eşiğine ulaşmadı; Avrupa ortalamasında bazı gruplar ulaşıyor (betimsel, karara girmez).")

# ---------------- Post hoc ----------------
ph <- fread(O("21_s22_r_yeniden_uretim", "01_sabit_aktarimi.csv")); s22 <- jsonlite_ok <- NULL
tablo("t27_s23", ph[, .(esc(analiz), sayi(sd_z, 3), sayi(100 * kapsama, 1), sayi(n, 0), sayi(n_dusen, 0))],
      c("Analiz", "SS($z$)", "Kapsama \\%", "n", "Kestirilemeyen"), c(7.2, 1.6, 1.8, 1.4, 2.2),
      "K3 tanısı (post hoc, S-23): sabitlerin ülke grupları arasında aktarımı", "output/21_s22_r_yeniden_uretim/01_sabit_aktarimi.csv",
      "Hedef: SS 0,85--1,20, kapsama \\%91--97. ``Kestirilemeyen'': sabiti negatif çıkan türün (\\textit{S.~pneumoniae}) değişimleri.")
fy <- fread(O("19_posthoc_kalibrasyon", "02_ulke_phi.csv"))
tablo("t28_phi", fy[order(yari, phi_2011_16), .(iso3, fifelse(yari == "kesif", "keşif", "doğrulama"), sayi(phi_2011_16, 2), sayi(n_2011_16, 0), sayi(phi_2017_25, 2), sayi(n_2017_25, 0))],
      c("Ülke", "Yarı", "$\\varphi$ 2011--16", "n", "$\\varphi$ 2017--25", "n"), c(1.4, 2.0, 2.4, 1.4, 2.4, 1.4),
      "Ülke başına fazla değişkenlik oranı $\\varphi$ (post hoc, S-22)", "output/19_posthoc_kalibrasyon/02_ulke_phi.csv",
      "$\\varphi$: havuzlanmış sabitlere göre gözlenen fazla varyans; 1 = ortalama. Negatif: örneklemenin ötesinde değişkenlik ölçülmüyor. Python ile hesaplandı (Claude Duet).")
md <- fread(O("21_s22_r_yeniden_uretim", "04_h2_mde.csv"))
md[, kest := fifelse(yanit == "logit", sprintf("OR %s (%s--%s)", sayi(est10_OR, 3), sayi(ga_l10_OR, 3), sayi(ga_u10_OR, 3)), sprintf("%s (%s -- %s)", sayi(est10, 3), sayi(ga_l10, 3), sayi(ga_u10, 3)))]
md[, mde := fifelse(yanit == "logit", paste0("OR ", sayi(mde10_OR, 3)), sayi(mde10, 3))]
tablo("t29_mde", md[order(varyant, yanit, -alfa_tek), .(esc(varyant), fifelse(yanit == "z2", "$z^2$", "logit"), sayi(alfa_tek, 2), kest, mde)],
      c("Model", "Yanıt", "$\\alpha$ (tek)", "Kestirim, 10 puan (\\%95 GA)", "\\%80 güçle MDE"), c(4.0, 1.2, 1.4, 5.0, 2.6),
      "H2: saptanabilir en küçük etki (post hoc, S-22/S-23)", "output/21_s22_r_yeniden_uretim/04_h2_mde.csv")

# ---------------- Ç-23 ----------------
c23 <- fread(O("22_c23", "B23_yeniden_hesap.csv"))[!is.na(makale_degeri)]
tablo("t30_c23", c23[, .(esc(gsub("_", " ", sayi_adi)), sayi(makale_degeri, 2), sayi(R_degeri, 3), sayi(fark, 3), esc(tolerans_turu), esc(sonuc))],
      c("Sayı", "Makale", "R", "Fark", "Tolerans", "Sonuç"), c(5.6, 1.8, 1.8, 1.6, 2.6, 1.6),
      "Ç-23: makale sayılarının bağımsız yeniden hesabı (S-24)", "output/22_c23/B23_yeniden_hesap.csv")
cat("Tablolar yazıldı:", length(list.files(cik)), "\n")

# =====================================================================================================
# Ek tablolar (kullanıcı isteği: bütün çıktılar). Uzun tablolar \scriptsize.
# =====================================================================================================
S <- "\\scriptsize"
# ---- Ek A: temel model ----
yk <- fread(O("07_temel_model", "02_yakinsama.csv"))
tablo("e01_yakinsama", yk[, .(esc(deneme), sayi(sure_sn, 0), sayi(en_buyuk_rhat, 4), sayi(en_kucuk_ess_bulk, 0), sayi(en_kucuk_ess_tail, 0), sayi(iraksama, 0), sayi(gecti))],
      c("Deneme", "Süre (sn)", "En büyük $\\hat R$", "En küçük bulk-ESS", "En küçük tail-ESS", "Iraksama", "Geçti"), c(4.6, 1.4, 1.8, 2.0, 2.0, 1.4, 1.2),
      "Temel model (E1): yakınsama merdiveni", "output/07_temel_model/02_yakinsama.csv", "Ön kayıt kuralı: $\\hat R<1{,}01$, ESS $\\ge400$, ıraksama 0.")
at <- fread(O("07_temel_model", "03_aile_teshisi.csv"))
tablo("e02_aile", at[, .(esc(aile), sayi(n, 0), sayi(en_buyuk_rhat, 4), sayi(en_kucuk_ess_bulk, 0), sayi(en_kucuk_ess_tail, 0))],
      c("Parametre ailesi", "Değişken", "En büyük $\\hat R$", "En küçük bulk-ESS", "En küçük tail-ESS"), c(3.6, 1.6, 2.4, 2.6, 2.6),
      "Temel model: parametre ailesi başına yakınsama", "output/07_temel_model/03_aile_teshisi.csv")
up <- fread(O("07_temel_model", "04_ust_parametreler.csv"))
tablo("e03_ust", up[, .(esc(variable), esc(fifelse(is.na(patojen) | patojen == "", "", paste(patojen, grup, sep = " | "))), sayi(mean, 3), sayi(sd, 3), paste0(sayi(`5%`, 3), " -- ", sayi(`95%`, 3)), sayi(rhat, 3), sayi(ess_bulk, 0))],
      c("Parametre", "Grup", "Ortalama", "SS", "\\%90 aralık", "$\\hat R$", "ESS"), c(2.4, 5.4, 1.4, 1.2, 2.6, 1.2, 1.2),
      "Temel model: dondurulmuş sonsalın bütün parametreleri", "output/07_temel_model/04_ust_parametreler.csv",
      "$S_g$: grubun toplam oynaklığı; $\\rho_g$: kalıcı pay; $\\delta_g$: ortalama eğilim; $s_u$, $s_v$: ülke ve seri eğilim sapmalarının SS'si; $\\nu_g$: Student-t serbestlik derecesi.", boyut = S)
od <- fread(O("07_temel_model", "05_onsel_duyarliligi.csv"))
tablo("e04_onsel", od[, .(esc(variable), sayi(mean_0_5, 3), sayi(mean_1, 3), sayi(mean_2, 3), sayi(fark_05_sd, 2), sayi(fark_2_sd, 2))],
      c("Parametre", "Ort. ($k=0{,}5$)", "Ort. ($k=1$)", "Ort. ($k=2$)", "Fark/SS ($0{,}5$)", "Fark/SS ($2$)"), c(3.0, 2.2, 2.2, 2.2, 2.4, 2.2),
      "Temel model: önsel ölçeğine duyarlılık (önsel SS'leri 0,5 ve 2 katı)", "output/07_temel_model/05_onsel_duyarliligi.csv",
      "Fark/SS: ortalamadaki değişimin sonsal SS'sine oranı; $|\\cdot|<0{,}5$ duyarsız sayılır.", boyut = S)
gb <- fread(O("07b_iyi_model", "03_grup_basina.csv"))
tablo("e05_iyi_grup", gb[, .(esc(patojen), esc(grup), sayi(hucre, 0), sayi(MASE, 3), sayi(100 * kapsama, 1), sayi(z2_ort, 3), sayi(ort_hata, 3))],
      c("Tür", "Grup", "Hücre", "MASE", "Kapsama \\%", "Ort. $z^2$", "Ort. hata"), c(3.4, 4.0, 1.2, 1.4, 1.8, 1.6, 1.6),
      "``İyi model'' sınavı, grup başına (keşif, 2015--2016)", "output/07b_iyi_model/03_grup_basina.csv")

# ---- Ek B: benzetim ----
nb <- fread(O("08_benzetim", "rapor", "00_na_ve_butunluk_denetimi.csv"))
tablo("e06_butunluk", nb[, .(esc(sutun), sayi(toplam, 0), sayi(na_sayisi, 0), sayi(na_orani, 4))], c("Sütun", "Toplam", "Boş", "Oran"), c(4, 3, 2, 2),
      "Run 4: bütünlük denetimi (96.000 senaryo sonucu)", "output/08_benzetim/rapor/00_na_ve_butunluk_denetimi.csv")
sy <- fread(O("08_benzetim", "rapor", "04_stan_yakinsama_ozeti.csv"))
tablo("e07_stan", sy[, .(esc(kosul_ad), hedef_M, tamamlanan, sansurlu_baslamadi, kesilen_div0 + kesilen_div_poz, kalici_basarisiz, paste(d1, d2, d3, d4, d5, sep = "/"), toplam_dal)],
      c("Katman", "Hedef", "Tamamlanan", "Başlamadı", "Iraksama kesilen", "Kalıcı başarısız", "Deneme 1--5", "Dal"), c(1.8, 1.2, 1.8, 1.6, 2.0, 1.8, 2.0, 1.2),
      "Run 4: sentetik dünyalarda Stan uyumları (140 dondurulmuş sonsal)", "output/08_benzetim/rapor/04_stan_yakinsama_ozeti.csv")
kc <- fread(O("08_benzetim", "rapor", "08_katman_icc_deff.csv"))
tablo("e08_icc", kc[, .(I_ulke, esc(asiri_duzey), n_hucre_test, sayi(maks_icc, 4), sayi(medyan_icc, 4), icc_05_asan_say, sayi(maks_deff, 2), sayi(min_reff, 0))],
      c("Ülke", "Aşırı yayılım", "Hücre$\\times$test", "Maks. ICC", "Medyan ICC", "ICC$>$0,05", "Maks. DEFF", "Min. etkin $n$"), c(1.0, 2.0, 2.0, 1.6, 1.6, 1.6, 1.6, 1.8),
      "Run 4: aynı Stan sonsalını paylaşan dalların kümelenmesi (Monte Carlo hatası)", "output/08_benzetim/rapor/08_katman_icc_deff.csv")
t1 <- fread(O("08_benzetim", "rapor", "01_tip1_hata_ve_icc.csv"))
tlab <- function(x) c(ret_h1z_05 = "H1-$z^2$", ret_h1l_05 = "H1-logit", ret_h2z_05 = "H2-$z^2$", ret_h2l_05 = "H2-logit", ret_ha_05 = "H\\textsubscript{A}", fwer_holm4_05 = "Holm-4", fwer_holm5_05 = "Holm-5")[x]
tablo("e09_tip1", t1[order(test, I_ulke, asiri_duzey, covid, kompozisyon, zamanlama), .(tlab(test), I_ulke, esc(asiri_duzey), esc(covid), esc(kompozisyon), esc(zamanlama), sayi(100 * oran, 1), paste0(sayi(100 * bant_alt, 1), "--", sayi(100 * bant_ust, 1)), fifelse(bant_ustunde, "üstünde", fifelse(bant_altinda, "altında", "içinde")))],
      c("Test", "Ülke", "Aşırı", "COVID", "Kompoz.", "Zamanlama", "I. tip \\%", "Bant \\%", "Durum"), c(1.4, 0.9, 1.2, 1.2, 1.3, 1.6, 1.4, 1.8, 1.4),
      "Run 4: bütün etkisiz (boş) hücrelerde I. tip hata", "output/08_benzetim/rapor/01_tip1_hata_ve_icc.csv",
      "Her hücre 1.000 sentetik dünya. Bant: Monte Carlo hatası dahil \\%5'in kabul aralığı.", boyut = S)
gc_ <- fread(O("08_benzetim", "rapor", "02_guc_tablosu.csv"))
go <- gc_[, .(hucre = .N, ort = mean(oran), en_kucuk = min(oran), en_buyuk = max(oran)), by = .(test, I_ulke, standart)][order(test, I_ulke, standart)]
tablo("e10_guc_ozet", go[, .(tlab(test), I_ulke, esc(standart), hucre, sayi(100 * ort, 1), paste0(sayi(100 * en_kucuk, 1), "--", sayi(100 * en_buyuk, 1)))],
      c("Test", "Ülke", "Etki büyüklüğü", "Hücre", "Ort. güç \\%", "Aralık \\%"), c(1.8, 1.2, 2.6, 1.4, 2.0, 2.6),
      "Run 4: güç, test $\\times$ ülke sayısı $\\times$ etki büyüklüğü özeti (704 hücrenin tamamı CSV ekinde)", "output/08_benzetim/rapor/02_guc_tablosu.csv", boyut = S)
ot <- fread(O("08_benzetim", "rapor", "02b_oncul_tost_denetimi.csv"))
tablo("e11_tost", ot[order(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama), .(I_ulke, esc(asiri_duzey), esc(standart), esc(covid), esc(kompozisyon), esc(zamanlama), sayi(100 * h1z_tost_gecen_oran, 1), sayi(100 * h1l_tost_gecen_oran, 1))],
      c("Ülke", "Aşırı", "Standart", "COVID", "Kompoz.", "Zamanlama", "TOST geçen $z^2$ \\%", "TOST geçen logit \\%"), c(1.0, 1.4, 1.4, 1.2, 1.4, 1.8, 2.2, 2.2),
      "Run 4: H1 öncül eşdeğerlik (TOST) koşulunun geçme oranı", "output/08_benzetim/rapor/02b_oncul_tost_denetimi.csv", boyut = S)
tw <- fread(O("08_benzetim", "rapor", "03_twfe_vs_sa_cs.csv"))
tablo("e12_twfe", tw[order(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama), .(I_ulke, esc(asiri_duzey), esc(standart), esc(covid), esc(kompozisyon), esc(zamanlama), sayi(sa_z2_ort, 3), sayi(twfe_z2_ort, 3), sayi(cs_z2_ort, 3), sayi(sa_l_ort, 3), sayi(twfe_l_ort, 3), sayi(cs_l_ort, 3))],
      c("Ülke", "Aşırı", "Standart", "COVID", "Komp.", "Zaman.", "SA $z^2$", "TWFE $z^2$", "CS $z^2$", "SA logit", "TWFE logit", "CS logit"), c(0.8, 1.1, 1.2, 1.0, 1.0, 1.3, 1.1, 1.2, 1.1, 1.2, 1.3, 1.2),
      "Run 4: H1 kestiricilerinin karşılaştırması (Sun--Abraham, TWFE, Callaway--Sant'Anna; ortalama kestirim)", "output/08_benzetim/rapor/03_twfe_vs_sa_cs.csv", boyut = S)
ge <- fread(O("08_benzetim", "rapor", "06_gerceklesen_etki_tablosu.csv"))
tablo("e13_gerceklesen", ge[order(tur, I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama), .(esc(tur), I_ulke, esc(asiri_duzey), esc(standart), esc(covid), esc(kompozisyon), esc(zamanlama), sayi(gercek_dz2_mud, 3), sayi(gercek_dz2_etkin_pencere, 3), sayi(gercek_dlogit_mud, 3))],
      c("Tür", "Ülke", "Aşırı", "Etki", "COVID", "Komp.", "Zaman.", "$\\Delta z^2$", "$\\Delta z^2$ (pencere)", "$\\Delta$logit"), c(2.0, 0.8, 1.1, 1.1, 1.0, 1.0, 1.3, 1.3, 1.8, 1.3),
      "Run 4: sentetik dünyalarda gerçekleşen etki büyüklükleri", "output/08_benzetim/rapor/06_gerceklesen_etki_tablosu.csv", boyut = S)
d7a <- fread(O("08_benzetim", "rapor", "07a_duyarlilik_15ulke_d1_d2_d3_tip1.csv")); d7b <- fread(O("08_benzetim", "rapor", "07b_duyarlilik_15ulke_d1_d2_d3_guc.csv"))
tablo("e14_d123_tip1", d7a[, .(esc(kosul_ad), esc(covid), esc(deneme_grubu), sayi(n, 0), M, sayi(100 * h1z_tip1, 1), sayi(100 * h1l_tip1, 1), sayi(ort_z2, 3))],
      c("Katman", "COVID", "Deneme grubu", "Dünya", "Stan", "H1-$z^2$ I. tip \\%", "H1-logit I. tip \\%", "Ort. $z^2$"), c(1.8, 1.2, 2.0, 1.2, 1.0, 2.2, 2.2, 1.6),
      "Run 4: Stan deneme grubuna (d1--d3) göre I. tip hata duyarlılığı, 15 ülke", "output/08_benzetim/rapor/07a_duyarlilik_15ulke_d1_d2_d3_tip1.csv")
tablo("e15_d123_guc", d7b[, .(esc(kosul_ad), esc(standart), esc(deneme_grubu), sayi(n, 0), M, sayi(100 * h1z_guc01, 1), sayi(100 * h1l_guc01, 1), sayi(100 * h1l_guc01_tost, 1))],
      c("Katman", "Etki", "Deneme grubu", "Dünya", "Stan", "H1-$z^2$ güç \\%", "H1-logit güç \\%", "Logit + TOST \\%"), c(1.8, 1.2, 2.0, 1.2, 1.0, 2.0, 2.2, 2.2),
      "Run 4: Stan deneme grubuna göre güç duyarlılığı, 15 ülke ($p<0{,}01$)", "output/08_benzetim/rapor/07b_duyarlilik_15ulke_d1_d2_d3_guc.csv")
d7c <- fread(O("08_benzetim", "rapor", "07c_duyarlilik_d3_haric_tip1_fark.csv"))
tablo("e16_d3", d7c[, .(hucre = .N, ort = mean(mutlak_fark), maks = max(mutlak_fark)), by = test][, .(tlab(test), hucre, sayi(100 * ort, 2), sayi(100 * maks, 2))],
      c("Test", "Hücre", "Ort. mutlak fark (puan)", "En büyük fark (puan)"), c(2.4, 1.6, 4.0, 4.0),
      "Run 4: üçüncü deneme grubu dışarıda bırakılınca I. tip hatadaki değişim (160 hücrenin özeti)", "output/08_benzetim/rapor/07c_duyarlilik_d3_haric_tip1_fark.csv")
hbl <- fread(O("08_benzetim", "h3_rapor", "00_bulut_yerel_karsilastirma.csv"))
tablo("e17_h3_bulut", hbl[, .(esc(dosya), sayi(LR_bulut, 2), sayi(LR_yerel, 2), formatC(LR_goreli_fark, format = "e", digits = 1), sayi(izgara_ayni), aday_bulut_q01k3, aday_yerel_q01k3)],
      c("Dünya", "LR bulut", "LR Mac", "Göreli fark", "Izgara aynı", "Aday bulut", "Aday Mac"), c(2.6, 1.8, 1.8, 1.8, 1.6, 1.6, 1.6),
      "H3 benzetimi: bulut ve Mac sonuçlarının karşılaştırması (her koşuldan bir dünya)", "output/08_benzetim/h3_rapor/00_bulut_yerel_karsilastirma.csv")
iz <- fread(O("08_benzetim", "h3_rapor", "03_isaret_sayisi_izgara.csv"))
tablo("e18_h3_izgara", iz[order(q, k, kosul), .(sayi(q, 2), k, kosul, esc(asiri), esc(covid), esc(kompozisyon), sayi(aday_ort, 0), paste0(aday_q05, "--", aday_q95), aday_maks, sayi(100 * dunya_basina_alarm, 0))],
      c("$q$", "$k$", "Koşul", "Aşırı", "COVID", "Komp.", "Ort. aday", "\\%5--95", "Maks.", "Alarm \\%"), c(1.0, 0.6, 1.0, 1.2, 1.2, 1.2, 1.4, 1.6, 1.0, 1.4),
      "H3 benzetimi: ayrışmasız dünyada tek tek işaret sayısı ($q$, $k$ ızgarası)", "output/08_benzetim/h3_rapor/03_isaret_sayisi_izgara.csv",
      "Alarm: dünya başına en az bir aday. Eski kural (en duyarlı birleşim, alarm $\\le$\\%5) hiçbir yerde sağlanamadı; bu yüzden karma kural seçildi (S-09 Ek 3).", boyut = S)

# ---- Ek C: köprü analizleri (keşif verisi, körlük öncesi) ----
b4 <- fread(O("08h_kopru", "B04_ima_edilen_N.csv"))
tablo("e19_ima_N", b4[order(duzey != "tumu", duzey != "organizma", ad, egilim_dahil, h), .(esc(duzey), esc(ad), h, fifelse(egilim_dahil == "E", "evet", "hayır"), sayi(N_medyan, 1), paste0(sayi(N_q025, 1), " -- ", sayi(N_q975, 1)))],
      c("Düzey", "Ad", "$h$", "Eğilim dahil", "İma edilen $N$", "\\%95 aralık"), c(1.6, 6.4, 0.6, 1.6, 2.0, 2.8),
      "Köprü (Ç-04): durum-uzay modelinin ima ettiği makale sabiti $N$ (keşif, 2005--2016; 2.000 sonsal çekiliş)", "output/08h_kopru/B04_ima_edilen_N.csv",
      "Modelin varyans parametrelerinden makalenin yalın modeli $\\mathrm{Var}(d)=s+p_0q_0h/N$ biçimine çeviri. Makaledeki kestirimle (keşifte 86) karşılaştırılır.", boyut = S)
b5 <- fread(O("08h_kopru", "B05_ic_dogrulama_kapsama.csv"))
tablo("e20_ic_dog", b5[, .(esc(altkume), esc(aralik_turu), n, sayi(100 * kapsama, 1), paste0(sayi(100 * ga_alt, 1), "--", sayi(100 * ga_ust, 1)), sayi(ort_z2, 3))],
      c("Alt küme", "Aralık türü", "n", "Kapsama \\%", "\\%95 GA", "Ort. $z^2$"), c(5.0, 2.0, 1.0, 1.8, 2.2, 1.6),
      "Köprü (Ç-05): keşif grubunda 2015$\\to$2016 değişimlerinde üç aralık türü", "output/08h_kopru/B05_ic_dogrulama_kapsama.csv")
b6 <- fread(O("08h_kopru", "B06_duzeye_gore_kalibrasyon.csv"))
tablo("e21_duzey", b6[, .(esc(donem), esc(bant), hucre, sayi(ort_z2, 3), sayi(medyan_z2, 3), sayi(100 * kapsama, 1), paste0(sayi(100 * ga_alt, 1), "--", sayi(100 * ga_ust, 1)))],
      c("Dönem", "Bant \\%", "Hücre", "Ort. $z^2$", "Medyan $z^2$", "Kapsama \\%", "\\%95 GA"), c(2.0, 1.6, 1.4, 1.8, 1.8, 1.8, 2.2),
      "Köprü (Ç-06): durum-uzay modelinin direnç düzeyine göre kalibrasyonu (keşif)", "output/08h_kopru/B06_duzeye_gore_kalibrasyon.csv")
b13 <- fread(O("08h_kopru", "B13_kopru_test.csv"))
tablo("e22_kopru_test", b13[, .(esc(gsub("_", " ", olcu)), sayi(deger, 3), sayi(n, 0), esc(durum))], c("Ölçü", "Değer", "n", "Durum"), c(8.0, 2.0, 1.6, 2.2),
      "Ç-13: makale kestiricilerinin keşif verisinde (2016'ya kadar) sınanması", "output/08h_kopru/B13_kopru_test.csv")

# ---- Ek D: H_A, H1, H3 ayrıntıları ----
cu <- fread(O("11_bozulma", "07_cusum.csv"))
tablo("e23_cusum", cu[, .(yil, n, sayi(toplam, 1), sayi(birikimli, 1), paste0(sayi(bant_alt, 1), " -- ", sayi(bant_ust, 1)))],
      c("Yıl", "Hücre", "$\\Sigma(z^2-1)$", "Birikimli", "\\%95 bandı"), c(1.2, 1.4, 2.4, 2.4, 3.6),
      "H\\textsubscript{A}: CUSUM (doğrulama, 2015--2025)", "output/11_bozulma/07_cusum.csv", "Birikimli toplam negatif ve bandın altında: $z^2$ sürekli 1'in altında (aralıklar geniş); yukarı doğru bir kırılma yok.")
ko <- fread(O("12_h1", "02_kontrastlar.csv"))
tablo("e24_kontrast", ko[order(varyant != "birincil", varyant, -xtfrm(yanit)), .(esc(varyant), fifelse(yanit == "z2", "$z^2$", "logit"), esc(Coef), sayi(Est, 3), paste0(sayi(CI95_L, 3), " -- ", sayi(CI95_U, 3)), p_bic(p_tek))],
      c("Model", "Yanıt", "Katsayı", "Kestirim", "\\%95 GA", "$p$ (tek)"), c(4.4, 1.2, 2.6, 1.6, 3.2, 1.6),
      "H1: bütün kontrastlar (ATT, kohortlar, ilk yıl, öncül katsayılar $k=-4,-3,-2$)", "output/12_h1/02_kontrastlar.csv", boyut = S)
cs <- fread(O("12_h1", "04_callaway_santanna.csv")); pe <- fread(O("12_h1", "05_permutasyon.csv"))
tablo("e25_cs_perm", data.table(c("Callaway--Sant'Anna $z^2$", "Callaway--Sant'Anna logit", "Permütasyon $z^2$", "Permütasyon logit"),
      c(sayi(cs$est[1], 3), sayi(cs$est[2], 3), sayi(pe$gozlenen[1], 3), sayi(pe$gozlenen[2], 3)),
      c(sayi(cs$se[1], 3), sayi(cs$se[2], 3), sprintf("%d atama", pe$n_atama[1]), sprintf("%d atama", pe$n_atama[2])),
      c("---", "---", p_bic(pe$p_perm_tek[1]), p_bic(pe$p_perm_tek[2]))),
      c("Analiz", "Kestirim", "SH / atama", "$p$ (tek)"), c(5.0, 2.4, 3.0, 2.4),
      "H1: Callaway--Sant'Anna kestirimi ve patojen blokları içinde tam permütasyon", "output/12_h1/04_callaway_santanna.csv; 05_permutasyon.csv")
ac <- fread(O("14_h3", "04_aday_sayisi_ayrismasiz_karsilastirma.csv"))
tablo("e26_aday_karsi", ac[, .(esc(gsub("_", " ", kosul)), gercek_veride_aday, sayi(ortanca, 0), fifelse(is.na(p05), paste0("\\%95: ", sayi(p95, 0)), paste0(sayi(p05, 0), "--", sayi(p95, 0))), sayi(ortalama, 1))],
      c("Koşul", "Gerçek veride aday", "Ayrışmasız ortanca", "\\%5--95", "Ortalama"), c(1.4, 3.0, 3.0, 2.4, 2.0),
      "H3: gerçek verideki aday sayısı ile ayrışmasız benzetim dünyaları", "output/14_h3/04_aday_sayisi_ayrismasiz_karsilastirma.csv")
nc <- fread(O("20_posthoc_etki_buyuklugu", "02_h3_null_karsilastirma.csv"))
tablo("e27_h3_null", nc[, .(kosul, sayi(sd_min, 4), sayi(sd_q05, 4), sayi(sd_ort, 4), sayi(sd_obs, 4), sayi(LR_q95, 0), sayi(LR_obs, 0), LR_ge_obs)],
      c("Koşul", "SS en küçük", "SS \\%5", "SS ortanca", "SS gözlenen", "LR \\%95", "LR gözlenen", "LR$\\ge$göz."), c(1.2, 1.8, 1.6, 1.8, 1.8, 1.6, 1.8, 1.6),
      "H3: gözlenen eğim SS'si ve LR ile boş dağılımların uçları (post hoc, S-22)", "output/20_posthoc_etki_buyuklugu/02_h3_null_karsilastirma.csv")
hk <- fread(O("17_evren", "05_hipotez_kararlari.csv"))
tablo("e28_kararlar", hk[, .(esc(hipotez), esc(statu), esc(sonuc), esc(ek))], c("Hipotez", "Statü", "Sonuç", "Not"), c(1.6, 3.6, 5.0, 5.0),
      "Hipotez kararları (17\\_evren)", "output/17_evren/05_hipotez_kararlari.csv")

# ---- Ek E: kompozisyon ----
oj <- fread(O("15_kompozisyon", "02_olay_disarida_ve_jackknife.csv"))
tablo("e29_jackknife", oj[, .(hipotez, fifelse(yanit == "z2", "$z^2$", "logit"), esc(gsub("_", " ", varyant)), sayi(est, 3), paste0(sayi(ci95_l, 3), " -- ", sayi(ci95_u, 3)), p_bic(p_tek))],
      c("Hipotez", "Yanıt", "Sürüm", "Kestirim", "\\%95 GA", "$p$ (tek)"), c(1.4, 1.2, 4.6, 1.8, 3.4, 1.6),
      "H\\textsubscript{D}: olaylı ülke--yıllar dışarıda ve bir ülke dışarıda (jackknife)", "output/15_kompozisyon/02_olay_disarida_ve_jackknife.csv", boyut = S)
nk <- fread(O("15_kompozisyon", "01_atlas_N_kurali_olaylari.csv"))
tablo("e30_N_olay", nk[order(iso3, patojen, yil), .(iso3, esc(patojen), yil, onceki_yil, sayi(N_top, 0), sayi(oran, 2))],
      c("Ülke", "Tür", "Yıl", "Önceki yıl", "Toplam N", "Oran"), c(1.2, 4.4, 1.2, 1.8, 2.0, 1.6),
      "H\\textsubscript{D}: ATLAS N kuralı olayları (ülke $\\times$ tür toplam N'i önceki yılın en az 2 katı ya da en çok yarısı)", "output/15_kompozisyon/01_atlas_N_kurali_olaylari.csv", boyut = S)

# ---- Ek F: uyum, post hoc ----
gt <- fread(O("10_uyum_revizyon", "02_uyum_genel_tost.csv")); rt <- fread(O("10_uyum_revizyon", "06_revizyon_tost.csv")); ba <- fread(O("10_uyum_revizyon", "04_bland_altman_lin.csv")); ry <- fread(O("10_uyum_revizyon", "07_revizyon_farkli_kayit_yillari.csv"))
tablo("e31_uyum_genel", data.table(c("Uyum (GLASS AB/AEA $\\leftrightarrow$ ATLAS)", "Revizyon (eski $\\leftrightarrow$ yeni GLASS)", "Bland--Altman uyum sınırları", "Lin uyum korelasyonu", "Revizyonda farklı kayıtlar"),
      c(sprintf("%s hücre, %s ülke", sayi(gt$n, 0), gt$ulke), sprintf("%s kayıt, %s ülke", sayi(rt$n, 0), rt$ulke), "---", "---", paste(sprintf("%d: %d", ry$yil, ry$N), collapse = "; ")),
      c(sprintf("%s (%s -- %s)", sayi(gt$ort_d, 3), sayi(gt$ga90_l, 3), sayi(gt$ga90_u, 3)), sprintf("%s (%s -- %s)", sayi(rt$ort_d, 4), sayi(rt$ga90_l, 4), sayi(rt$ga90_u, 4)),
        sprintf("%s -- %s", sayi(ba$loa_alt, 3), sayi(ba$loa_ust, 3)), sayi(ba$lin_ccc, 3), "---"),
      c(sayi(gt$esdeger), sayi(rt$esdeger), "---", "---", "---")),
      c("Denetim", "Kapsam", "Ort. fark (\\%90 GA) / değer", "Eşdeğer"), c(5.0, 3.2, 4.6, 1.6),
      "Ölçüm denetimleri: genel sonuçlar", "output/10_uyum_revizyon/02, 04, 06, 07")
ts_ <- fread(O("19_posthoc_kalibrasyon", "01_tur_sabitleri_yari_donem.csv"))
tablo("e32_tur_sabit", ts_[, .(esc(patojen), sayi(kesif_2011_16, 1), sayi(dogr_2011_16, 1), sayi(kesif_2017_25, 1), sayi(dogr_2017_25, 1))],
      c("Tür", "Keşif 2011--16", "Doğrulama 2011--16", "Keşif 2017--25", "Doğrulama 2017--25"), c(4.0, 2.6, 3.0, 2.6, 3.0),
      "Post hoc (S-22): tür başına makale sabiti $N$, yarı ve döneme göre", "output/19_posthoc_kalibrasyon/01_tur_sabitleri_yari_donem.csv",
      "Küçük $N$ = büyük fazla değişkenlik. Negatif değer: örneklemenin ötesinde değişkenlik ölçülmüyor (kestirilemez). Python (Claude Duet).")
cv <- fread(O("19_posthoc_kalibrasyon", "04_cv_ozet.csv"))
tablo("e33_cv", cv[, .(esc(gsub("_", " ", yontem)), sayi(sd_ort, 3), paste0(sayi(sd_q05, 3), "--", sayi(sd_q95, 3)), sayi(100 * kap_ort, 1), paste0(sayi(100 * kap_q05, 1), "--", sayi(100 * kap_q95, 1)), sayi(100 * sd_085_120, 0))],
      c("Yöntem", "Ort. SS", "SS \\%5--95", "Ort. kapsama \\%", "Kapsama \\%5--95", "SS 0,85--1,20 \\%"), c(3.4, 1.6, 2.4, 2.2, 2.6, 2.4),
      "Post hoc (S-22): 200 rastgele 15/15 bölünmede sabit aktarımı ve düzeltme denemeleri", "output/19_posthoc_kalibrasyon/04_cv_ozet.csv",
      "Python (Claude Duet); negatif sabitler S-23'teki gibi çıkarılmadı. R yeniden üretimi Tablo~\\ref{t:t27_s23}.")
eu <- fread(O("19_posthoc_kalibrasyon", "05_E1_ulke.csv"))
eu <- dcast(eu, iso3 ~ per, value.var = c("kapsama", "z2", "n"))
tablo("e34_E1_ulke", eu[order(z2_2015_16), .(iso3, sayi(100 * kapsama_2015_16, 1), sayi(z2_2015_16, 3), n_2015_16, sayi(100 * kapsama_2017_25, 1), sayi(z2_2017_25, 3), n_2017_25)],
      c("Ülke", "Kapsama 15--16 \\%", "$z^2$ 15--16", "n", "Kapsama 17--25 \\%", "$z^2$ 17--25", "n"), c(1.2, 2.4, 1.8, 1.0, 2.4, 1.8, 1.2),
      "Durum-uzay modeli: doğrulama ülkesi başına kapsama ve $z^2$", "output/19_posthoc_kalibrasyon/05_E1_ulke.csv", "Kaynak veri 09'un hücre dosyası; ülke özeti Python (Claude Duet).")
cat("Ek tablolar yazıldı\n")

# =====================================================================================================
# Net etki büyüklükleri (betimsel) ve H3 işaretlerinin raporlama olaylarıyla çakışması (kullanıcı isteği, 17.12.2026)
# =====================================================================================================
ch <- fread(O("11_bozulma", "01_chow_birincil.csv")); h1v <- fread(O("12_h1", "01_h1_varyantlar.csv")); h2v <- fread(O("13_h2", "01_h2_varyantlar.csv"))
tt3 <- fread(O("14_h3", "01_toplu_test.csv")); zy3 <- fread(O("09_suzgec_z", "03_dogrulama_yil.csv"))
g <- function(d, v, y) d[varyant == v & yanit == y]
ga_ <- function(e, l, u, d = 3) sprintf("%s (%s -- %s)", sayi(e, d), sayi(l, d), sayi(u, d))
or_ <- function(e, l, u, k = 1) sprintf("OR %s (%s--%s)", sayi(exp(k * e), 2), sayi(exp(k * l), 2), sayi(exp(k * u), 2))
r <- list(
 c("Bozulma (H\\textsubscript{A})", "2019 sonrası $z^2$ artışı", sprintf("%s (SH %s)", sayi(ch[T == 2019, est], 3), sayi(ch[T == 2019, se], 3)), "birincil", "yok denecek kadar küçük; kapsama yine \\%97,6"),
 c("Bozulma (H\\textsubscript{A})", "2020 sonrası $z^2$ artışı", sprintf("%s (SH %s)", sayi(ch[T == 2020, est], 3), sayi(ch[T == 2020, se], 3)), "birincil", "sıfıra çok yakın"),
 c("Standart (H1)", "Etkilenen gruplarda $z^2$ (ATT)", ga_(g(h1v, "birincil", "z2")$est, g(h1v, "birincil", "z2")$ci95_l, g(h1v, "birincil", "z2")$ci95_u), "birincil (keşifsel)", "sıfır civarında"),
 c("Standart (H1)", "Etkilenen gruplarda direnç düzeyi (ATT, logit)", paste(ga_(g(h1v, "birincil", "logit")$est, g(h1v, "birincil", "logit")$ci95_l, g(h1v, "birincil", "logit")$ci95_u), ";", or_(g(h1v, "birincil", "logit")$est, g(h1v, "birincil", "logit")$ci95_l, g(h1v, "birincil", "logit")$ci95_u)), "birincil (keşifsel)", "beklenenin tersi: küçük, tutarlı düşüş"),
 c("COVID (H2)", "10 puan aşırı ölüm başına $z^2$", ga_(10 * g(h2v, "birincil", "z2")$est, 10 * g(h2v, "birincil", "z2")$ci95_l, 10 * g(h2v, "birincil", "z2")$ci95_u), "birincil", "doz--yanıt yok"),
 c("COVID (H2)", "10 puan aşırı ölüm başına direnç", or_(g(h2v, "birincil", "logit")$est, g(h2v, "birincil", "logit")$ci95_l, g(h2v, "birincil", "logit")$ci95_u, 10), "birincil", "küçük artış yönünde, aralık 1'i içeriyor"),
 c("COVID (H2)", "2020--21 ortak sıçrama, $z^2$", ga_(g(h2v, "ikincil_ortak_nabiz_ITS", "z2")$est, g(h2v, "ikincil_ortak_nabiz_ITS", "z2")$ci95_l, g(h2v, "ikincil_ortak_nabiz_ITS", "z2")$ci95_u), "ikincil (BH $q=0{,}016$)", "bütün ülkelerde tek seferlik artış"),
 c("COVID (H2)", "2020--21 ortak değişim, direnç düzeyi (logit)", ga_(g(h2v, "ikincil_ortak_nabiz_ITS", "logit")$est, g(h2v, "ikincil_ortak_nabiz_ITS", "logit")$ci95_l, g(h2v, "ikincil_ortak_nabiz_ITS", "logit")$ci95_u), "ikincil", "direnç düzeyi biraz düştü"),
 c("COVID (H2)", "Hastane kaynaklı $-$ diğer patojenler, 10 puan başına", or_(g(h2v, "ikincil_hastane_farki", "logit")$est, g(h2v, "ikincil_hastane_farki", "logit")$ci95_l, g(h2v, "ikincil_hastane_farki", "logit")$ci95_u, 10), "ikincil (BH $q=0{,}016$)", "hastane patojenlerinde seçici artış"),
 c("COVID (betimsel)", "Yıllık ort. $z^2$, doğrulama: 2019 / 2020 / 2021 / 2022--25", sprintf("%s / %s / %s / %s--%s", sayi(zy3[yil == 2019, z2_ort], 2), sayi(zy3[yil == 2020, z2_ort], 2), sayi(zy3[yil == 2021, z2_ort], 2), sayi(min(zy3[yil >= 2022, z2_ort]), 2), sayi(max(zy3[yil >= 2022, z2_ort]), 2)), "betimsel", "2020 zirve, sonra iniş"),
 c("Ayrışma (H3)", "Seri eğimlerinin SS'si (logit/yıl)", sprintf("%s (ayrışmasız benzetim ortancası %s; fazla SS 0)", sayi(tt3$sd_egim, 3), sayi(tt3$sd_null_ortanca_temkinli, 3)), "birincil", "ayrışmasız dünyadan bile az yayılım"))
tablo("t31_net_etki", rbindlist(lapply(r, as.list)), c("Konu", "Ölçü", "Kestirim (\\%95 GA)", "Statü", "Betimsel okuma"), c(2.4, 4.4, 4.0, 2.2, 3.4),
      "Net etki büyüklükleri: her konunun nokta kestirimi ve aralığı (betimsel özet)", "output/11_bozulma, 12_h1, 13_h2, 14_h3, 09_suzgec_z",
      "Bu tablo karar değil, büyüklük özetidir. Karar kuralları ve $p$ değerleri Bölüm~\\ref{sec:sonuc}'te. OR: odds oranı.")
tt <- fread(O("14_h3", "03_tek_tek_isaretler.csv"))
su <- tt[, .(toplam = .N, gecici = sum(sinif == "gecici"), kompoz = sum(sinif == "kompozisyon_adayi"), degerlendirilemez = sum(sinif == "kalicilik_degerlendirilemez"),
             tanim = sum(sinif == "tanim_adayi"), epid = sum(sinif == "epidemiyolojik_aday"), meta = sum(meta_olay)), by = ulke][order(-toplam)]
su <- rbind(su, su[, .(ulke = "Toplam", toplam = sum(toplam), gecici = sum(gecici), kompoz = sum(kompoz), degerlendirilemez = sum(degerlendirilemez), tanim = sum(tanim), epid = sum(epid), meta = sum(meta))])
tablo("t32_h3_raporlama", su[, .(ulke, toplam, gecici, kompoz, degerlendirilemez, tanim, epid, sprintf("%d (\\%%%s)", meta, sayi(100 * meta / toplam, 0)))],
      c("Ülke", "İşaretlenen seri", "Geçici", "Kompozisyon adayı", "Kalıcılık değerlendirilemez", "Tanım adayı", "Epidemiyolojik aday", "Raporlama olayıyla çakışan"), c(1.4, 1.8, 1.4, 2.2, 2.6, 1.6, 2.2, 2.6),
      "H3 tek tek işaretler: ülke başına sınıflar ve raporlama/kompozisyon olaylarıyla çakışma (betimsel)", "output/14_h3/03_tek_tek_isaretler.csv",
      "Raporlama olayı: işaretin başlangıç yılı $t$ için $t-1$, $t$, $t+1$'de olay listesinde (laboratuvar sayısı, kapsama, N sıçraması, bileşim) bir olay. Sayım ön kayıtlı sınıflamadan okunur; test değildir.")
cat("Ek iki tablo yazıldı\n")
