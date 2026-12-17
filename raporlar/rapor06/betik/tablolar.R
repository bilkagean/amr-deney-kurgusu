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
