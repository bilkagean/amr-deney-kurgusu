# scripts/24_makale_sekiller.R
# Makalenin B bölümü odaklı sürümü için şekiller (notlar/48). Hesap yapmaz: kayıtlı çıktıları okur ve çizer
# (Rapor 7, raporlar/rapor06/betik/sekiller.R ile aynı kaynak dosyalar). İnfografikteki sayılar makale metninden
# ve Rapor 6–7 çıktılarından alınmıştır; kaynakları satır yanında yazılıdır.
# Çıktı (git dışı): kaynak-paket/earsdeg/07_bolumB_odakli/sekiller/{en,tr}/sekil{1..4}.png
# Kullanım (depo kökünden): Rscript scripts/24_makale_sekiller.R
suppressMessages({ library(data.table); library(ggplot2); library(cowplot) })
set.seed(20261217)
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
O <- function(...) file.path(kok, "output", ...)

# Ham dosyaların SHA-256 denetimi (CLAUDE.md, R kılavuzu kural 1)
ham <- file.path(kok, "data", "raw")
sat <- readLines(file.path(ham, "SHA256SUMS.txt")); sat <- sat[nzchar(sat)]
for (s in sat) {
  h <- sub("\\s.*$", "", s); f <- sub("^\\S+\\s+\\*?", "", s)
  stopifnot(identical(tolower(h), tolower(sub("\\s.*$", "", system2("shasum", c("-a", "256", shQuote(file.path(ham, f))), stdout = TRUE)))))
}
cat("SHA-256 denetimi: ", length(sat), " ham dosya uyuyor\n", sep = "")

KOYU <- "#2C2C2A"; A_R <- "#4B44B8"; B_R <- "#1D9E75"; KIR <- "#B8412B"; GRI <- "grey55"
dev_png <- function(filename, width, height, ...) grDevices::quartz(file = filename, type = "png", width = width, height = height, dpi = 300, bg = "white")
kaydet <- function(p, yol, w, h) ggsave(yol, p, width = w, height = h, dpi = 300, device = dev_png)

L <- list(
  en = list(
    dec = ".", big = ",",
    # Şekil 1 · infografik
    i_bas = "Two-part design: discovery in all countries, replication in held-out countries",
    i_a = "PART A · all countries", i_b = "PART B · held-out countries", i_c = "FINDINGS AFTER 2017",
    i_a1 = "30 countries\n25 organism–antimicrobial groups\nEARS-Net, 2000–2025",
    i_a2 = "Hypotheses time-stamped;\nconstants frozen on data up to 2017",
    i_a3 = "65.5%", i_a3t = "of later changes inside\nbinomial 95% intervals",
    i_a4 = "94.9%", i_a4t = "inside intervals that allow\none constant per organism",
    i_b1 = "31 countries split 15/15\nwith a fixed seed",
    i_b2 = "Analyst blind to held-out countries\nuntil the code was locked",
    i_b3 = "State-space model fitted on the\ndiscovery half, 2005–2014, and frozen",
    i_b4 = "8 replication rules\n5 pre-registered tests",
    r = c("5 of 8 replication rules met",
          "Frozen model held through the pandemic\n(95% intervals covered 97.6%; no break)",
          "Pandemic effect not confirmed\nby the pre-specified test",
          "Hospital bacteria: resistance rose with\npandemic burden (secondary analysis)",
          "2020 change in laboratory standards could\nnot be separated from the pandemic",
          "No country shown to drift from\nthe common European trend"),
    r_et = c("held", "held", "not shown", "secondary", "not separable", "not shown"),
    i_alt = "Year-to-year change is several times larger than sampling error. Intervals for change should allow for it,\nand crisis and reporting conditions should be recorded with the data.",
    # Şekil 2
    z2 = "Mean squared standardised error", kap = "Coverage of 95% intervals (%)", test = "test period",
    cus_y = "Cumulative sum of (z² − 1)", yil = NULL,
    # Şekil 3
    h1_bas = "A  2020 change in standards\n    (H1, exploratory)", h2_bas = "B  Pandemic burden (H2), per 10\n    percentage points of excess mortality",
    h3_bas = "C  Divergence between countries (H3)",
    h1_ad = c(k_m4 = "pre-period, 4 years before", k_m3 = "pre-period, 3 years before", k_m2 = "pre-period, 2 years before",
              att = "average effect", att_k2019 = "2019 cohort", att_k2020 = "2020 cohort", ilk_yil_2019 = "2019 first year"),
    h2_ad = c(birincil = "primary", logN_siz = "without log N", dengeli_panel = "balanced panel", kompozisyon_kovaryat = "composition covariates",
              ecdc_yogun_bakim = "ECDC intensive care", ikincil_hastane_farki = "hospital vs other (secondary)",
              ikincil_hastane_farki_yalniz_dogrudan_21 = "hospital vs other, alt. class 1 (secondary)",
              ikincil_hastane_farki_agirliksiz_sinif = "hospital vs other, alt. class 2 (secondary)", duyarlilik_GEE_logit = "GEE"),
    z2y = "change in z²", ory = "odds ratio", tah = "estimate (95% CI)",
    h3_lr = "likelihood ratio", h3_sd = "SD of country slopes",
    h3_x = "1,600 datasets simulated without divergence; red: observed", sayi = "datasets",
    # Şekil 4
    kesif = "discovery countries (B)", dogr = "held-out countries (B)", tum = "all 30 countries (A)",
    once = "up to 2017", sonra = "2017 and later", beta = "exponent β of p(1 − p)"
  ),
  tr = list(
    dec = ",", big = ".",
    i_bas = "İki bölümlü tasarım: bütün ülkelerde keşif, ayrılmış ülkelerde tekrar",
    i_a = "A BÖLÜMÜ · bütün ülkeler", i_b = "B BÖLÜMÜ · ayrılmış ülkeler", i_c = "2017 SONRASI BULGULAR",
    i_a1 = "30 ülke\n25 tür–antimikrobiyal grubu\nEARS-Net, 2000–2025",
    i_a2 = "Hipotezler zaman damgalı;\nsabitler 2017'ye kadarki veriyle donduruldu",
    i_a3 = "%65,5", i_a3t = "sonraki değişimlerin binom\n%95 aralıkları içinde kalanı",
    i_a4 = "%94,9", i_a4t = "tür başına bir sabit ekleyen\naralıklar içinde kalanı",
    i_b1 = "31 ülke sabit tohumla\n15/15 bölündü",
    i_b2 = "Analist, kod kilitlenene kadar\nayrılmış ülkelere kördü",
    i_b3 = "Durum-uzay modeli keşif yarısında\n2005–2014 verisiyle kuruldu ve donduruldu",
    i_b4 = "8 tekrar kuralı\n5 ön kayıtlı sınama",
    r = c("8 tekrar kuralından 5'i sağlandı",
          "Dondurulan model pandemi boyunca tuttu\n(%95 aralıklar %97,6 kapsadı; kırılma yok)",
          "Pandemi etkisi önceden belirlenen\nsınamayla doğrulanmadı",
          "Hastane bakterileri: direnç pandemi yüküyle\ndaha çok arttı (ikincil analiz)",
          "2020 laboratuvar standardı değişikliği\npandemiden ayrılamadı",
          "Ortak Avrupa eğiliminden ayrışan\nülke gösterilemedi"),
    r_et = c("tuttu", "tuttu", "gösterilemedi", "ikincil", "ayrılamadı", "gösterilemedi"),
    i_alt = "Yıldan yıla değişim, örnekleme hatasının birkaç katıdır. Değişim aralıkları bunu hesaba katmalı;\nkriz ve raporlama koşulları veriyle birlikte kaydedilmeli.",
    z2 = "Ortalama kare standart hata", kap = "%95 aralıkların kapsaması (%)", test = "sınama dönemi",
    cus_y = "(z² − 1) birikimli toplamı", yil = NULL,
    h1_bas = "A  2020 standart değişikliği\n    (H1, keşifsel)", h2_bas = "B  Pandemi yükü (H2), 10 puan\n    aşırı ölüm başına",
    h3_bas = "C  Ülkeler arası ayrışma (H3)",
    h1_ad = c(k_m4 = "öncül dönem, 4 yıl önce", k_m3 = "öncül dönem, 3 yıl önce", k_m2 = "öncül dönem, 2 yıl önce",
              att = "ortalama etki", att_k2019 = "2019 kohortu", att_k2020 = "2020 kohortu", ilk_yil_2019 = "2019 ilk yıl"),
    h2_ad = c(birincil = "birincil", logN_siz = "log N olmadan", dengeli_panel = "dengeli panel", kompozisyon_kovaryat = "kompozisyon kovaryatları",
              ecdc_yogun_bakim = "ECDC yoğun bakım", ikincil_hastane_farki = "hastane / diğer (ikincil)",
              ikincil_hastane_farki_yalniz_dogrudan_21 = "hastane / diğer, 2. sınıflama (ikincil)",
              ikincil_hastane_farki_agirliksiz_sinif = "hastane / diğer, 3. sınıflama (ikincil)", duyarlilik_GEE_logit = "GEE"),
    z2y = "z² değişimi", ory = "odds oranı", tah = "kestirim (%95 GA)",
    h3_lr = "olabilirlik oranı", h3_sd = "ülke eğimlerinin SS'si",
    h3_x = "ayrışmasız benzetilmiş 1.600 veri; kırmızı: gözlenen", sayi = "veri sayısı",
    kesif = "keşif ülkeleri (B)", dogr = "ayrılmış ülkeler (B)", tum = "30 ülkenin tümü (A)",
    once = "2017'ye kadar", sonra = "2017 ve sonrası", beta = "p(1 − p) üssü β"
  )
)

for (dil in names(L)) {
  T <- L[[dil]]
  cik <- file.path(kok, "kaynak-paket", "earsdeg", "07_bolumB_odakli", "sekiller", dil); dir.create(cik, showWarnings = FALSE, recursive = TRUE)
  sayi <- function(x) format(x, decimal.mark = T$dec, big.mark = T$big, trim = TRUE)
  tema <- theme_minimal(base_size = 9, base_family = "Helvetica") +
    theme(panel.grid.minor = element_blank(), legend.position = "bottom", strip.text = element_text(face = "bold"),
          plot.title = element_text(size = 9, face = "bold"), plot.title.position = "plot")

  # ---- Şekil 1: infografik. Sayılar: makale Tablo 1–2 (A), output/14b_ek1 (K kuralları), output/11_bozulma (kapsama),
  #      output/17_evren (Holm), output/13_h2 ve 17c_ikincil_bh (ikincil), output/14_h3 (H3).
  kutu <- function(x0, x1, y0, y1, renk, dolgu = 0.08) annotate("rect", xmin = x0, xmax = x1, ymin = y0, ymax = y1, fill = renk, alpha = dolgu, colour = renk, linewidth = 0.4)
  yaz <- function(x, y, t, ...) annotate("text", x = x, y = y, label = t, family = "Helvetica", lineheight = 0.95, ...)
  et_renk <- c(B_R, B_R, GRI, "#BA7517", GRI, GRI)
  p1 <- ggplot() + xlim(0, 30) + ylim(0, 20) + theme_void() +
    yaz(15, 19.3, T$i_bas, size = 4.1, fontface = "bold", colour = KOYU) +
    kutu(0.3, 9.6, 3.2, 18.2, A_R) + kutu(10.2, 19.5, 3.2, 18.2, B_R) + kutu(20.1, 29.7, 3.2, 18.2, KOYU, 0.03) +
    yaz(4.95, 17.4, T$i_a, size = 3.2, fontface = "bold", colour = A_R) +
    yaz(14.85, 17.4, T$i_b, size = 3.2, fontface = "bold", colour = B_R) +
    yaz(24.9, 17.4, T$i_c, size = 3.2, fontface = "bold", colour = KOYU) +
    yaz(4.95, 15.4, T$i_a1, size = 2.6, colour = KOYU) + yaz(4.95, 12.9, T$i_a2, size = 2.6, colour = KOYU) +
    yaz(4.95, 10.3, T$i_a3, size = 7, fontface = "bold", colour = GRI) + yaz(4.95, 8.8, T$i_a3t, size = 2.4, colour = KOYU) +
    yaz(4.95, 6.6, T$i_a4, size = 7, fontface = "bold", colour = A_R) + yaz(4.95, 5.1, T$i_a4t, size = 2.4, colour = KOYU) +
    yaz(14.85, 15.4, T$i_b1, size = 2.6, colour = KOYU) + yaz(14.85, 12.6, T$i_b2, size = 2.6, colour = KOYU) +
    yaz(14.85, 9.8, T$i_b3, size = 2.6, colour = KOYU) + yaz(14.85, 6.6, T$i_b4, size = 3.4, fontface = "bold", colour = B_R) +
    annotate("segment", x = 9.65, xend = 10.15, y = 10.7, yend = 10.7, arrow = arrow(length = unit(1.6, "mm")), colour = KOYU) +
    annotate("segment", x = 19.55, xend = 20.05, y = 10.7, yend = 10.7, arrow = arrow(length = unit(1.6, "mm")), colour = KOYU)
  ys <- seq(15.6, 4.6, length.out = 6)
  for (k in 1:6) {
    p1 <- p1 + annotate("point", x = 20.8, y = ys[k], size = 2.6, colour = et_renk[k]) +
      yaz(21.4, ys[k], T$r[k], size = 2.35, hjust = 0, colour = KOYU) +
      yaz(29.5, ys[k] + 0.75, T$r_et[k], size = 2.1, hjust = 1, fontface = "italic", colour = et_renk[k])
  }
  p1 <- p1 + annotate("rect", xmin = 0.3, xmax = 29.7, ymin = 0.2, ymax = 2.7, fill = KOYU, alpha = 0.9) +
    yaz(15, 1.45, T$i_alt, size = 2.7, colour = "white")
  kaydet(p1, file.path(cik, "sekil1.png"), 7.5, 5)

  # ---- Şekil 2: ayrılmış ülkelerde yıllara göre kalibrasyon ve CUSUM
  zy <- fread(O("09_suzgec_z", "03_dogrulama_yil.csv"))
  golge <- annotate("rect", xmin = 2016.5, xmax = 2025.5, ymin = -Inf, ymax = Inf, alpha = 0.07)
  pa <- ggplot(zy, aes(yil, z2_ort)) + golge + geom_hline(yintercept = 1, linetype = 2, colour = GRI) +
    geom_line(colour = B_R) + geom_point(colour = B_R, size = 1.3) + scale_x_continuous(breaks = seq(2006, 2026, 4)) +
    scale_y_continuous(labels = sayi) + labs(x = NULL, y = NULL, title = paste0("A  ", T$z2)) + tema
  pb <- ggplot(zy, aes(yil, 100 * kapsama)) + golge + geom_hline(yintercept = 95, linetype = 2, colour = GRI) +
    geom_line(colour = B_R) + geom_point(colour = B_R, size = 1.3) + scale_x_continuous(breaks = seq(2006, 2026, 4)) +
    scale_y_continuous(labels = sayi, limits = c(90, 100)) + labs(x = NULL, y = NULL, title = paste0("B  ", T$kap)) + tema
  cu <- fread(O("11_bozulma", "07_cusum.csv"))
  pc <- ggplot(cu, aes(yil)) + geom_ribbon(aes(ymin = bant_alt, ymax = bant_ust), alpha = 0.15) +
    geom_line(aes(y = birikimli), colour = B_R) + geom_point(aes(y = birikimli), colour = B_R, size = 1.3) +
    geom_hline(yintercept = 0, linetype = 2, colour = GRI) + scale_x_continuous(breaks = seq(2015, 2025, 5)) +
    scale_y_continuous(labels = sayi) + labs(x = NULL, y = NULL, title = paste0("C  ", T$cus_y)) + tema
  kaydet(plot_grid(pa, pb, pc, nrow = 1, rel_widths = c(1, 1, 0.8)), file.path(cik, "sekil2.png"), 7.5, 2.8)

  # ---- Şekil 3: H1, H2, H3
  ko <- fread(O("12_h1", "02_kontrastlar.csv"))[varyant == "birincil"]
  ko[, ad := factor(T$h1_ad[Coef], levels = rev(T$h1_ad))]
  ko[, yanit := fifelse(yanit == "z2", "z²", "logit")]
  p3a <- ggplot(ko, aes(Est, ad)) + geom_vline(xintercept = 0, colour = GRI) +
    geom_errorbarh(aes(xmin = CI95_L, xmax = CI95_U), height = 0.2) + geom_point(size = 1.3) + facet_wrap(~yanit, scales = "free_x") +
    scale_x_continuous(labels = sayi, n.breaks = 4) + labs(x = T$tah, y = NULL, title = T$h1_bas) + tema
  h2 <- fread(O("13_h2", "01_h2_varyantlar.csv"))[varyant %in% names(T$h2_ad)]
  h2[, `:=`(e = 10 * est, l = 10 * ci95_l, u = 10 * ci95_u)]
  h2[yanit == "logit", `:=`(e = exp(e), l = exp(l), u = exp(u))]
  h2[, yanit := factor(fifelse(yanit == "z2", T$z2y, T$ory), levels = c(T$z2y, T$ory))]
  h2[, ad := factor(T$h2_ad[varyant], levels = rev(T$h2_ad))]
  ref2 <- data.table(yanit = c(T$z2y, T$ory), x = c(0, 1))
  p3b <- ggplot(h2, aes(e, ad)) + geom_vline(data = ref2, aes(xintercept = x), colour = GRI) +
    geom_errorbarh(aes(xmin = l, xmax = u, colour = grepl("ikincil", varyant)), height = 0.2) +
    geom_point(aes(colour = grepl("ikincil", varyant)), size = 1.3) +
    scale_colour_manual(values = c(`FALSE` = KOYU, `TRUE` = "#BA7517"), guide = "none") +
    facet_wrap(~yanit, scales = "free_x") + scale_x_continuous(labels = sayi, n.breaks = 4) + labs(x = T$tah, y = NULL, title = T$h2_bas) + tema +
    theme(panel.spacing.x = unit(5, "mm"))
  b <- readRDS(O("08_benzetim", "h3_rapor", "h3_basvuru_dagilimlari.rds"))$toplu
  tt <- fread(O("14_h3", "01_toplu_test.csv"))
  bl <- melt(b[, .(LR, sd_egim)], measure.vars = c("LR", "sd_egim"))
  bl[, variable := fifelse(variable == "LR", T$h3_lr, T$h3_sd)]
  ob <- data.table(variable = c(T$h3_lr, T$h3_sd), x = c(tt$LR, tt$sd_egim))
  p3c <- ggplot(bl, aes(value)) + geom_histogram(bins = 40, fill = "grey75") +
    geom_vline(data = ob, aes(xintercept = x), colour = KIR, linewidth = 0.8) + facet_wrap(~variable, scales = "free") +
    scale_x_continuous(labels = sayi) + labs(x = T$h3_x, y = T$sayi, title = T$h3_bas) + tema
  ust <- plot_grid(p3a, p3b, nrow = 1, rel_widths = c(0.85, 1.15))
  kaydet(plot_grid(ust, p3c, ncol = 1, rel_heights = c(1.15, 0.85)), file.path(cik, "sekil3.png"), 7.5, 6)

  # ---- Şekil 4: β önce ve sonra (A: makale, 30 ülke; B: keşif ve ayrılmış ülkeler, output/14b_ek1)
  e1 <- fread(O("14b_ek1", "Ç15_ek1_k_testleri.csv"))[olcu %in% c("beta_once", "beta_sonra")]
  e1[, `:=`(grup = fifelse(grup == "kesif", T$kesif, T$dogr), donem = fifelse(olcu == "beta_once", T$once, T$sonra))]
  mk <- data.table(grup = T$tum, donem = c(T$once, T$sonra), deger = c(0.952, 2.097))  # makale Bulgular (Ç-23 ile doğrulandı)
  e1 <- rbind(e1[, .(grup, donem, deger)], mk)
  e1[, donem := factor(donem, levels = c(T$once, T$sonra))]
  e1[, grup := factor(grup, levels = c(T$tum, T$kesif, T$dogr))]
  rk <- setNames(c("grey30", A_R, B_R), c(T$tum, T$kesif, T$dogr))
  p4 <- ggplot(e1, aes(donem, deger, colour = grup, group = grup)) + geom_hline(yintercept = c(1, 2), linetype = 3, colour = GRI) +
    geom_line() + geom_point(size = 2.3) + scale_colour_manual(values = rk, name = NULL) +
    scale_y_continuous(labels = sayi) + labs(x = NULL, y = T$beta) + tema + guides(colour = guide_legend(nrow = 2))
  kaydet(p4, file.path(cik, "sekil4.png"), 4.2, 3.2)
  cat(dil, ": 4 şekil yazıldı\n")
}
writeLines(capture.output(sessionInfo()), file.path(kok, "kaynak-paket", "earsdeg", "07_bolumB_odakli", "sekiller", "oturum.txt"))
