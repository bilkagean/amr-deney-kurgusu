# 13_h2.R
# H2 · COVID (ön kayıt Bölüm 8). Girdi: 09_suzgec_z.R çıktısı. Çıktı: output/13_h2/.
# Statü: doğrulayıcı (Holm ailesi beş test; Holm düzeltmesi aile adımında, 17_evren.R).
#
# Birincil model (Bölüm 8): y_sgt = α_s + λ_t + β · yoğunluk_it + β₂₂ · yoğunluk_i,2022 · 1[t = 2022] + γ · log N + ε
#   - yoğunluk_it = Eurostat aşırı ölüm yüzdesi (takvim yılı ortalaması), t ∈ {2020, 2021}; diğer yıllarda 0.
#   - Örneklem: doğrulama grubu, 2015–2025, Acinetobacter dahil; Eurostat'ta eksik ülke–yıllar çıkar (sayısı yazılır).
#   - Seri sabit etkisi (küme içi) + yıl kuklaları (küme dışı); ülke kümeli CR2 + Satterthwaite, Woodbury ve
#     clubSandwich birlikte (N-22 A). Yanıtlar: z² ve ampirik logit (dört R = 0 göstergesi hariç, kesinlik ağırlıklı).
#   - Raporlama ölçeği: 10 puan aşırı ölüm başına (z²: artış; logit: odds oranı = exp(10 β)).
# Karar kuralı (her yanıt için; hepsi):
#   1 β tek yönlü p (Holm aile adımında). log N'siz model ayrıca raporlanır.
#   2 Geri dönüş (4.7A): olay çalışması, Ē_i = 2020–2021 ortalama aşırı ölüm; Ē_i × yıl kuklaları, 2017–2025,
#     referans 2019; ortalama(φ_2023..2025) − ortalama(φ_2020, φ_2021) < 0, tek yönlü p < 0,05.
#   3 Dengeli panelde ve kompozisyon kovaryatlarıyla da koşul 1 (Bölüm 10; Holm aile adımında).
# İkincil ve duyarlılık: hastane × yoğunluk farkı (öngörü 2; ikincil, BH aile adımında); COVID dönemi 2020–2022
#   (çatal: 2022 aynı katsayıyla); ECDC yoğun bakım göstergesi (raporlayan ülkelerle; ölçeksiz, 4.8A).
# Ek ikincil/duyarlılık (kullanıcı kararı B, 17.12.2026): ortak nabız kesintili zaman serisi (yıl sabit etkisiz:
#   seri sabit etkisi + doğrusal zaman + 2020–2021 nabız + 2022 kuklası + log N); sınıflama duyarlılıkları (hastane
#   farkı yalnız doğrudan eşleşen 21 grupla ve ağırlıksız sınıfla; 03_hastane_baglantisi_sinifi.csv); GEE (logit
#   düzey: geepack, binom, ülke kümesi, değiştirilebilir korelasyon; seri ve yıl kuklaları; robust SH).
#
# Kullanım: Rscript scripts/13_h2.R [z_dosyasi] [cikti_klasoru]

set.seed(20261221)
suppressMessages({ library(data.table); library(digest); library(fixest); library(clubSandwich); library(geepack) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
z_yol <- if (length(arg) >= 1L && nzchar(arg[1])) arg[1] else file.path(kok, "output", "09_suzgec_z", "01_z_hucre.csv")
cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "13_h2")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_kontrol(file.path(kok, "data", "external", "turetilmis", "SHA256SUMS_turetilmis.txt"), file.path(kok, "data", "external", "turetilmis"))
z_sha <- file.path(dirname(z_yol), "SHA256SUMS_09.txt"); if (file.exists(z_sha)) sha_kontrol(z_sha, dirname(z_yol))
source(file.path(kok, "R", "cr2_yardimci.R")); source(file.path(kok, "R", "analiz_ortak.R"))
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

d <- analiz_paneli(kok, z_yol)[yari == "dogrulama" & yil %between% c(2015L, 2025L)]
ce <- covid_yogunlugu(kok)
ecdc <- fread(file.path(kok, "data", "external", "turetilmis", "04b_covid_yuku_ecdc_icu.csv"))[
  , .(iso3, yil, icu = fifelse(n_hafta >= 40L, ecdc_icu_100k_yillik_toplam, NA_real_))]
ort_e <- ce[yil %in% 2020:2021, .(E_bar = mean(asiri_olum)), by = iso3]          # NA kalırsa ülke olay çalışmasından çıkar
d <- merge(d, ort_e, by = "iso3", all.x = TRUE)
d <- merge(d, ecdc, by = c("iso3", "yil"), all.x = TRUE)
d[, yog := fifelse(yil %in% 2020:2021, asiri_olum, 0)]
d[, yog22 := fifelse(yil == 2022L, asiri_olum, 0)]
d[, yog_2022dahil := fifelse(yil %in% 2020:2022, asiri_olum, 0)]
d[, yog_icu := fifelse(yil %in% 2020:2021, icu, 0)]
d[, yog_hastane := yog * hastane]
sn <- fread(file.path(kok, "data", "external", "turetilmis", "03_hastane_baglantisi_sinifi.csv"))[
  , .(patojen, grup, h_dogrudan = fcase(sinif_yalniz_dogrudan == "hastane_kaynakli", 1L, sinif_yalniz_dogrudan == "toplum_agirlikli", 0L, default = NA_integer_),
      h_agirliksiz = as.integer(sinif_agirliksiz == "hastane_kaynakli"))]
d <- merge(d, sn, by = c("patojen", "grup"), all.x = TRUE)
d[, `:=`(yog_h_dogrudan = yog * h_dogrudan, yog_h_agirliksiz = yog * h_agirliksiz)]
d[, `:=`(nabiz = as.integer(yil %in% 2020:2021), k2022 = as.integer(yil == 2022L), zaman = yil - 2015L)]
eksik <- d[yil %in% 2020:2022 & is.na(asiri_olum), uniqueN(ulke_yil)]
yaz_g("Eurostat'ta eksik ülke–yıl (2020–2022): %d (birincilden çıkar)", eksik)

yanit_d <- function(x, yn) if (yn == "z2") list(d = x, y = "z2", w = NULL) else list(d = x[nadir_logit_haric == FALSE], y = "y_logit", w = "w_logit")
fit_k <- function(x, yn, x_cols, kontrast, varyant, level = 0.95, alt_kuyruk = FALSE, fe_cross = "yil") {
  yv <- yanit_d(x, yn)
  res <- cr2_fe_fit(yv$d, y_col = yv$y, x_cols = x_cols, fe_nested = "seri_id", cluster_col = "iso3",
                    fe_cross = fe_cross, w_col = yv$w, yontem = "ikisi")
  v <- setNames(numeric(length(res$coef_names)), res$coef_names)
  v[names(kontrast)] <- kontrast
  lc0 <- cr2_kontrast_degerlendir(res, rbind(k = v), level = level); uy <- attr(lc0, "uyum")
  t <- lc0$Est[1] / lc0$SE[1]
  data.table(varyant = varyant, yanit = yn, est = lc0$Est[1], se = lc0$SE[1], df = lc0$df[1], t = t,
             p_tek = pt(t, lc0$df[1], lower.tail = alt_kuyruk),
             ci95_l = lc0$Est[1] - qt(.975, lc0$df[1]) * lc0$SE[1], ci95_u = lc0$Est[1] + qt(.975, lc0$df[1]) * lc0$SE[1],
             n_obs = res$n_obs, n_ulke = uniqueN(res$data$iso3), cr2_goreli_fark = if (is.null(uy)) NA_real_ else max(unlist(uy)))
}

sonuc <- list(); ek <- function(x) { sonuc[[length(sonuc) + 1L]] <<- x; x }
for (yn in c("z2", "logit")) {
  ek(fit_k(d, yn, c("yog", "yog22", "logN"), c(yog = 1), "birincil"))
  ek(fit_k(d, yn, c("yog", "yog22", "logN"), c(yog22 = 1), "birincil_2022_katsayisi"))
  ek(fit_k(d, yn, c("yog", "yog22"), c(yog = 1), "logN_siz"))
  tam <- d[, .(n = uniqueN(yil)), by = seri_id][n == 11L, seri_id]
  ek(fit_k(d[seri_id %in% tam], yn, c("yog", "yog22", "logN"), c(yog = 1), "dengeli_panel"))
  ek(fit_k(d, yn, c("yog", "yog22", "logN", "log_lab", "nufus_kapsami", "kan_kulturu", "olay"), c(yog = 1), "kompozisyon_kovaryat"))
  ek(fit_k(d, yn, c("yog_2022dahil", "logN"), c(yog_2022dahil = 1), "donem_2020_2022"))
  ek(fit_k(d[!is.na(icu) | !(yil %in% 2020:2021)][iso3 %in% d[!is.na(icu), unique(iso3)]], yn,
           c("yog_icu", "logN"), c(yog_icu = 1), "ecdc_yogun_bakim"))
  ek(fit_k(d, yn, c("yog", "yog_hastane", "yog22", "logN"), c(yog_hastane = 1), "ikincil_hastane_farki"))
  # Sınıflama duyarlılıkları (ikincil hastane farkı; 4.9A)
  ek(fit_k(d[!is.na(h_dogrudan)], yn, c("yog", "yog_h_dogrudan", "yog22", "logN"), c(yog_h_dogrudan = 1), "ikincil_hastane_farki_yalniz_dogrudan_21"))
  ek(fit_k(d, yn, c("yog", "yog_h_agirliksiz", "yog22", "logN"), c(yog_h_agirliksiz = 1), "ikincil_hastane_farki_agirliksiz_sinif"))
  # Ortak nabız: yıl sabit etkisiz kesintili zaman serisi (ikincil)
  ek(fit_k(d, yn, c("zaman", "nabiz", "k2022", "logN"), c(nabiz = 1), "ikincil_ortak_nabiz_ITS", fe_cross = NULL))
  # Geri dönüş (koşul 2): olay çalışması 2017–2025, referans 2019
  oc <- d[yil %between% c(2017L, 2025L) & !is.na(E_bar)]
  yil_c <- character()
  for (yy in setdiff(2017:2025, 2019L)) { nm <- paste0("ev_", yy); oc[, (nm) := E_bar * (yil == yy)]; yil_c <- c(yil_c, nm) }
  kon <- c(setNames(rep(1 / 3, 3), paste0("ev_", 2023:2025)), setNames(rep(-1 / 2, 2), paste0("ev_", 2020:2021)))
  ek(fit_k(oc, yn, c(yil_c, "logN"), kon, "geri_donus", alt_kuyruk = TRUE))
}
# GEE duyarlılığı (logit düzey; Bölüm 8 duyarlılık)
gd <- d[nadir_logit_haric == FALSE & !is.na(yog)][order(iso3, seri_id, yil)]
gee <- tryCatch({
  m <- geeglm(cbind(R, N - R) ~ yog + yog22 + logN + factor(seri_id) + factor(yil), family = binomial,
              id = factor(iso3), corstr = "exchangeable", data = gd)
  cf <- summary(m)$coefficients["yog", ]
  data.table(varyant = "duyarlilik_GEE_logit", yanit = "logit", est = cf[["Estimate"]], se = cf[["Std.err"]], df = NA_real_,
             t = cf[["Estimate"]] / cf[["Std.err"]], p_tek = pnorm(cf[["Estimate"]] / cf[["Std.err"]], lower.tail = FALSE),
             ci95_l = cf[["Estimate"]] - 1.96 * cf[["Std.err"]], ci95_u = cf[["Estimate"]] + 1.96 * cf[["Std.err"]],
             n_obs = nrow(gd), n_ulke = uniqueN(gd$iso3), cr2_goreli_fark = NA_real_)
}, error = function(e) { yaz_g("GEE hata: %s", conditionMessage(e)); NULL })
if (!is.null(gee)) ek(gee)
v <- rbindlist(sonuc, fill = TRUE)
v[varyant %in% c("birincil", "logN_siz", "dengeli_panel", "kompozisyon_kovaryat", "donem_2020_2022", "ecdc_yogun_bakim", "duyarlilik_GEE_logit"),
  `:=`(etki_10puan = fifelse(yanit == "z2", 10 * est, exp(10 * est)),
       etki_olcegi = fifelse(yanit == "z2", "10 puan aşırı ölüm başına z² artışı", "10 puan aşırı ölüm başına odds oranı"))]
fwrite(v, file.path(cik, "01_h2_varyantlar.csv"))
kural <- v[, .(k1_etki_p_ham = p_tek[varyant == "birincil"],
               k2_geri_donus_p = p_tek[varyant == "geri_donus"],
               k2_geri_donus = p_tek[varyant == "geri_donus"] < 0.05,
               k3_dengeli_p_ham = p_tek[varyant == "dengeli_panel"],
               k3_kompozisyon_p_ham = p_tek[varyant == "kompozisyon_kovaryat"],
               not = "k1, k3: Holm aile adımında (17_evren.R)"), by = yanit]
fwrite(kural, file.path(cik, "02_karar_kurali_girdileri.csv"))
for (r in seq_len(nrow(kural))) yaz_g("%s: β p_ham = %.4g; geri dönüş p = %.4g (%s)", kural$yanit[r], kural$k1_etki_p_ham[r],
                                      kural$k2_geri_donus_p[r], if (isTRUE(kural$k2_geri_donus[r])) "sağlandı" else "sağlanmadı")
yaz_g("CR2 Woodbury–clubSandwich en büyük göreli fark: %.2e", max(v$cr2_goreli_fark, na.rm = TRUE))
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/13_h2.R  Tarih: %s  Girdi: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), z_yol),
             "Tohum: 20261221", capture.output(sessionInfo())), file.path(cik, "99_oturum_13.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_13.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_13.txt"))
