# raporlar/rapor06/betik/sekiller.R
# Rapor 7'nin grafiklerini çıktı dosyalarından üretir (raporlar/rapor06/sekiller/*.pdf). Hesap yapmaz; yalnız okur ve çizer.
# Kullanım (depo kökünden): Rscript raporlar/rapor06/betik/sekiller.R
suppressMessages({ library(data.table); library(ggplot2) })
set.seed(1)
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
O <- function(...) file.path(kok, "output", ...)
# Cairo yok (XQuartz kurulu değil); macOS Quartz PDF sürücüsü kullanılır (Unicode destekli).
cik <- file.path(kok, "raporlar", "rapor06", "sekiller"); dir.create(cik, showWarnings = FALSE, recursive = TRUE)
tema <- theme_minimal(base_size = 10, base_family = "Helvetica") +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom", strip.text = element_text(face = "bold"))
renk <- c("keşif" = "#4B44B8", "doğrulama" = "#1D9E75")
kaydet <- function(p, ad, w = 6.5, h = 4) ggsave(file.path(cik, paste0(ad, ".pdf")), p, width = w, height = h, device = function(filename, width, height, ...) grDevices::quartz(file = filename, type = "pdf", width = width, height = height))
virgul <- function(x) format(x, decimal.mark = ",", big.mark = ".", trim = TRUE)

# f01 yıllara göre z² ve kapsama (doğrulama)
zy <- fread(O("09_suzgec_z", "03_dogrulama_yil.csv"))
d1 <- melt(zy[, .(yil, `Ortalama z²` = z2_ort, `%95 kapsama` = 100 * kapsama)], id.vars = "yil")
ref <- data.table(variable = c("Ortalama z²", "%95 kapsama"), y = c(1, 95))
p <- ggplot(d1, aes(yil, value)) + geom_hline(data = ref, aes(yintercept = y), linetype = 2, colour = "grey50") +
  annotate("rect", xmin = 2016.5, xmax = 2025.5, ymin = -Inf, ymax = Inf, alpha = 0.06) +
  geom_line(colour = renk["doğrulama"]) + geom_point(colour = renk["doğrulama"]) +
  facet_wrap(~variable, scales = "free_y", ncol = 1) + scale_x_continuous(breaks = seq(2006, 2025, 2)) +
  scale_y_continuous(labels = virgul) + labs(x = NULL, y = NULL) + tema
kaydet(p, "f01-yil-z2-kapsama", h = 4.6)

# f02 z dağılımı yarı ve döneme göre
zh <- fread(O("09_suzgec_z", "01_z_hucre.csv"), select = c("yari", "donem", "z"))
zh[, yari := fifelse(yari == "kesif", "keşif", "doğrulama")]
zh[, donem := factor(fcase(donem == "egitim", "eğitim 2005-14", donem == "ic_dilim", "iç dilim 2015-16", default = "test 2017-25"), levels = c("eğitim 2005-14", "iç dilim 2015-16", "test 2017-25"))]
zh <- zh[is.finite(z) & abs(z) < 6]
p <- ggplot(zh, aes(z, colour = yari)) + stat_function(fun = dnorm, colour = "grey40", linetype = 2) + geom_density(adjust = 1.2) +
  facet_wrap(~donem) + scale_colour_manual(values = renk, name = NULL) + labs(x = "z (standartlaştırılmış tahmin hatası)", y = "yoğunluk") + tema
kaydet(p, "f02-z-dagilim", h = 3.4)

# f03 H1 kontrastları
ko <- fread(O("12_h1", "02_kontrastlar.csv"))[varyant == "birincil"]
ko[, ad := factor(fcase(Coef == "k_m4", "öncül k=-4", Coef == "k_m3", "öncül k=-3", Coef == "k_m2", "öncül k=-2", Coef == "att", "ATT (birincil)",
                        Coef == "att_k2019", "ATT 2019 kohortu", Coef == "att_k2020", "ATT 2020 kohortu", Coef == "ilk_yil_2019", "2019 ilk yıl"),
                  levels = rev(c("öncül k=-4", "öncül k=-3", "öncül k=-2", "ATT (birincil)", "ATT 2019 kohortu", "ATT 2020 kohortu", "2019 ilk yıl")))]
ko[, yanit := fifelse(yanit == "z2", "z²", "logit")]
p <- ggplot(ko[!is.na(ad)], aes(Est, ad)) + geom_vline(xintercept = 0, colour = "grey50") +
  geom_errorbarh(aes(xmin = CI95_L, xmax = CI95_U), height = 0.2) + geom_point() + facet_wrap(~yanit, scales = "free_x") +
  scale_x_continuous(labels = virgul) + labs(x = "kestirim (%95 GA)", y = NULL) + tema
kaydet(p, "f03-h1-kontrast", h = 3.4)

# f04 H2 orman grafiği (10 puan aşırı ölüm başına)
h2 <- fread(O("13_h2", "01_h2_varyantlar.csv"))[!grepl("ITS|geri_donus|2022", varyant)]
h2[, `:=`(e = 10 * est, l = 10 * ci95_l, u = 10 * ci95_u)]
h2[yanit == "logit", `:=`(e = exp(e), l = exp(l), u = exp(u))]
h2[, yanit := fifelse(yanit == "z2", "z² artışı", "odds oranı")]
h2[, ad := gsub("_", " ", varyant)]
ref2 <- data.table(yanit = c("z² artışı", "odds oranı"), x = c(0, 1))
p <- ggplot(h2, aes(e, reorder(ad, e))) + geom_vline(data = ref2, aes(xintercept = x), colour = "grey50") +
  geom_errorbarh(aes(xmin = l, xmax = u), height = 0.2) + geom_point(aes(shape = grepl("ikincil", varyant))) +
  scale_shape_manual(values = c(16, 1), labels = c("birincil / duyarlılık", "ikincil"), name = NULL) +
  facet_wrap(~yanit, scales = "free_x") + scale_x_continuous(labels = virgul) + labs(x = "10 puan aşırı ölüm başına etki (%95 GA)", y = NULL) + tema
kaydet(p, "f04-h2-orman", h = 4.4)

# f05 H3 boş dağılımlar ve gözlenen değer
b <- readRDS(O("08_benzetim", "h3_rapor", "h3_basvuru_dagilimlari.rds"))$toplu
tt <- fread(O("14_h3", "01_toplu_test.csv"))
bl <- melt(b[, .(kosul = paste("koşul", kosul), LR, `eğim SS` = sd_egim)], id.vars = "kosul")
ob <- data.table(variable = c("LR", "eğim SS"), x = c(tt$LR, tt$sd_egim))
p <- ggplot(bl, aes(value)) + geom_blank(data = data.table(variable = "eğim SS", value = 0.070)) + geom_histogram(bins = 30, fill = "grey70") + geom_vline(data = ob, aes(xintercept = x), colour = "#B8412B", linewidth = 0.8) +
  facet_grid(kosul ~ variable, scales = "free") + scale_x_continuous(labels = virgul) + labs(x = "ayrışmasız benzetim dünyaları (koşul başına 200); kırmızı: gözlenen", y = NULL) +
  tema + theme(strip.text.y = element_text(angle = 0, size = 7), axis.text.y = element_blank())
kaydet(p, "f05-h3-bos-dagilim", h = 7)

# f06 benzetim I. tip hata
t1 <- fread(O("08_benzetim", "rapor", "01_tip1_hata_ve_icc.csv"))
t1[, test := factor(test, levels = c("ret_ha_05", "ret_h1z_05", "ret_h1l_05", "ret_h2z_05", "ret_h2l_05", "fwer_holm4_05", "fwer_holm5_05"),
                    labels = c("HA", "H1-z²", "H1-logit", "H2-z²", "H2-logit", "Holm-4", "Holm-5"))]
p <- ggplot(t1, aes(test, 100 * oran, colour = covid)) + geom_hline(yintercept = 5, linetype = 2) +
  geom_jitter(width = 0.2, height = 0, size = 1.4, alpha = 0.8) + facet_wrap(~paste(I_ulke, "ülke")) +
  scale_colour_manual(values = c(var = "#B8412B", yok = "#4B44B8"), name = "COVID") + labs(x = NULL, y = "I. tip hata (%)") + tema
kaydet(p, "f06-benzetim-tip1", h = 3.6)

# f07 ülke başına fazla değişkenlik
ph <- fread(O("19_posthoc_kalibrasyon", "02_ulke_phi.csv"))[, yari := fifelse(yari == "kesif", "keşif", "doğrulama")]
p <- ggplot(ph, aes(phi_2011_16, reorder(iso3, phi_2011_16), fill = yari)) + geom_col() + geom_vline(xintercept = 1, linetype = 2) +
  scale_fill_manual(values = renk, name = NULL) + scale_x_continuous(labels = virgul) + labs(x = "phi, 2011-2016 (1 = havuz ortalaması)", y = NULL) + tema +
  theme(axis.text.y = element_text(size = 7))
kaydet(p, "f07-ulke-phi", h = 5)

# f08 200 rastgele bölünme
rb <- fread(O("21_s22_r_yeniden_uretim", "02_rastgele_bolunmeler.csv"))
rl <- melt(rb[, .(bolunme, `sabitler öbür yarıdan` = sd_z, `kendi sabitleri` = kendi_sd_z)], id.vars = "bolunme")
p <- ggplot(rl, aes(value, fill = variable)) + annotate("rect", xmin = 0.85, xmax = 1.20, ymin = -Inf, ymax = Inf, alpha = 0.08) +
  geom_histogram(bins = 30, alpha = 0.7, position = "identity") + geom_vline(xintercept = 0.820, colour = "#B8412B", linewidth = 0.8) +
  scale_fill_manual(values = c("#4B44B8", "#1D9E75"), name = NULL) + scale_x_continuous(labels = virgul) +
  labs(x = "SS(z); gölge: hedef 0,85-1,20; kırmızı: ön kayıtlı bölünme (0,82)", y = "bölünme sayısı") + tema
kaydet(p, "f08-bolunmeler", h = 3.4)

# f09 Ek-1 β önce/sonra
e1 <- fread(O("14b_ek1", "Ç15_ek1_k_testleri.csv"))[olcu %in% c("beta_once", "beta_sonra")]
e1[, `:=`(grup = fifelse(grup == "kesif", "keşif", "doğrulama"), donem = fifelse(olcu == "beta_once", "2017'ye kadar", "2017 ve sonrası"))]
mk <- data.table(grup = "makale (30 ülke)", donem = c("2017'ye kadar", "2017 ve sonrası"), deger = c(0.952, 2.097))
e1 <- rbind(e1[, .(grup, donem, deger)], mk)
e1[, donem := factor(donem, levels = c("2017'ye kadar", "2017 ve sonrası"))]
p <- ggplot(e1, aes(donem, deger, colour = grup, group = grup)) + geom_hline(yintercept = c(1, 2), linetype = 3, colour = "grey50") +
  geom_line() + geom_point(size = 2.5) + scale_colour_manual(values = c(renk, "makale (30 ülke)" = "grey30"), name = NULL) +
  scale_y_continuous(labels = virgul) + labs(x = NULL, y = "β (p(1-p) üssü)") + tema
kaydet(p, "f09-beta", w = 5, h = 3.4)

# f10 2027 Avrupa tahmini
tg <- fread(O("18_kesifsel_tahmin", "02_grup_avrupa_ozeti.csv"))
tg[, ad := paste(sub(" spp\\.", "", patojen), "-", grup)]
p <- ggplot(tg, aes(100 * izolat_agirlikli_2027_med, reorder(ad, izolat_agirlikli_2027_med), colour = izolat_agirlikli_artis_olasiligi >= 0.9)) +
  geom_errorbarh(aes(xmin = 100 * izolat_agirlikli_2027_l, xmax = 100 * izolat_agirlikli_2027_u), height = 0.2) + geom_point() +
  scale_colour_manual(values = c(`TRUE` = "#B8412B", `FALSE` = "grey30"), labels = c(`TRUE` = "artış olasılığı >= 0,90", `FALSE` = "belirsiz"), name = NULL) +
  scale_x_continuous(labels = virgul) + labs(x = "2027 Avrupa direnç yüzdesi, izolat ağırlıklı (%95 aralık)", y = NULL) + tema + theme(axis.text.y = element_text(size = 7))
kaydet(p, "f10-tahmin-2027", h = 5.4)

# f11 Bland-Altman
ub <- fread(O("10_uyum_revizyon", "01_uyum_birlesimleri.csv")); ba <- fread(O("10_uyum_revizyon", "04_bland_altman_lin.csv"))
p <- ggplot(ub, aes((l_g + l_a) / 2, d)) + geom_point(size = 0.8, alpha = 0.4) +
  geom_hline(yintercept = c(ba$ort_fark, ba$loa_alt, ba$loa_ust), linetype = c(1, 2, 2), colour = "#B8412B") +
  geom_hline(yintercept = c(-0.1, 0.1), linetype = 3) + scale_x_continuous(labels = virgul) + scale_y_continuous(labels = virgul) +
  labs(x = "ortalama logit (GLASS, ATLAS)", y = "fark: logit GLASS - logit ATLAS") + tema
kaydet(p, "f11-bland-altman", h = 3.6)

# f12 CUSUM ve f13 Giacomini-Rossi
cu <- fread(O("11_bozulma", "07_cusum.csv"))
p <- ggplot(cu, aes(yil)) + geom_ribbon(aes(ymin = bant_alt, ymax = bant_ust), alpha = 0.15) + geom_line(aes(y = birikimli)) + geom_point(aes(y = birikimli)) +
  geom_hline(yintercept = 0, linetype = 2) + scale_x_continuous(breaks = 2015:2025) + scale_y_continuous(labels = virgul) +
  labs(x = NULL, y = "birikimli toplam(z² - 1)") + tema
kaydet(p, "f12-cusum", w = 5.5, h = 3.2)
gr <- fread(O("11_bozulma", "06_giacomini_rossi.csv"))[!is.na(GR)]
p <- ggplot(gr, aes(yil, GR)) + geom_hline(yintercept = c(-3.012, 3.012), linetype = 2, colour = "#B8412B") + geom_hline(yintercept = 0) +
  geom_line() + geom_point() + scale_x_continuous(breaks = 2017:2025) + scale_y_continuous(labels = virgul) +
  labs(x = "üç yıllık pencerenin son yılı", y = "GR (negatif: model naiften iyi)") + tema
kaydet(p, "f13-giacomini-rossi", w = 5.5, h = 3.2)
cat("Şekiller yazıldı:", length(list.files(cik)), "\n")
