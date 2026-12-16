# 12_h1.R
# H1 · Standart değişikliği (ön kayıt Bölüm 7; S-11). Girdi: 09_suzgec_z.R çıktısı. Çıktı: output/12_h1/.
#
# STATÜ: H1 KEŞİFSEL (S-11 Karar 1; L-01 / N-05 A tetiklendi). Kestirimler, öncül/plasebo denetimleri ve 7.3
# tablosu aynen raporlanır; "desteklendi / verilerle uyumlu ve rakip açıklamalar dışlandı" cümlesi H1 için kurulmaz.
# Holm ailesi değişmez (beş test: H1z, H1l, H2z, H2l, H3); Holm düzeltmesi aile adımında (17_evren.R) yapılır,
# bu betik ham tek yönlü p'leri ve her varyantın p'sini yazar.
#
# Birincil (Bölüm 7.2): doğrulama grubu, 2015–2025, Acinetobacter'siz; Sun–Abraham (açık tasarım, kohort payı
#   ağırlıklı ATT); ülke × yıl ve seri sabit etkileri; κ · hastane · 1[2020–2021]; log N; ülke kümeli CR2 +
#   Satterthwaite, Woodbury ve clubSandwich birlikte (yontem = "ikisi", N-22 A). İki yanıt: z² ve ampirik logit
#   (logit: R = 0 ağırlıklı dört gösterge hariç, kesinlik ağırlıklı).
# Karar kuralı koşulları (7.3; her yanıt için ayrı):
#   1 Etki: tek yönlü p (Holm aile adımında).
#   2 Öncül trend: k = −4, −3, −2 katsayılarının her birinin %90 GA'sı ±0,17 (z²) / ±0,31 (logit) içinde (TOST);
#     üçünden biri hesaplanamazsa geçmedi (D-07a B).
#   3 Plasebo: (a) sahte geçiş 2014 ve 2015 (müdahale gruplarına, örneklem 2005–2018) ATT %95 GA sıfırı içerir;
#     (b) 8 kontrol grubuna sırayla sahte müdahale (2019): kullanıcı kararı (17.12.2026, sapma) ile HER BİRİNİN
#     %95 GA'sı sıfırı içermeli (ön kayıttaki "ortalama" tanım gereği ~0 olduğundan). Yığılmış ortalama betimsel.
#   4 Dengeli panel: 2015–2025'in her yılında N ≥ 1 olan seriler (Bölüm 10 test 1).
#   5 Kompozisyon: log laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı ve olay kuklası eklenince (Bölüm 10).
#   Koşul 4 ve 5'in Holm'u aile adımında, ilgili p birincilin yerine konularak hesaplanır.
# İkincil ve duyarlılık (7.4, 4.2, 3.4, S-11):
#   - Kohort başına ATT (2019, 2020) ve 2019 kohortunun ilk yıl (k = 0) etkisi (notlar/43 madde 2).
#   - Permütasyon p'si: patojen blokları içinde müdahale/kontrol etiketlerinin bütün yeniden atamaları (tam dağılım;
#     karara girmez). Woodbury ile.
#   - Callaway–Sant'Anna (did; xformla = ~1, dengesiz panel; D-12 A).
#   - Ülke-eşit ağırlık (4.2): her ülkenin toplam ağırlığı eşit.
#   - 2019 bileşim olayı duyarlılığı (4.13A): DE, IE, PT, SI çıkar.
#   - Acinetobacter dahil (3.4) ve R = 0 göstergeleri logit'te dahil (3.4).
#   - S-11 Karar 2: grup-özgü COVID yoğunluğu eğimi Σ_g θ_g C_it; C_it = Eurostat aşırı ölüm yüzdesi, 2020 ve 2021,
#     diğer yıllarda 0; Eurostat'ta eksik ülke–yıllar çıkar (sayısı yazılır). Keşifsel duyarlılık; Holm'a girmez.
# Bu sürümde UYGULANMAYANLAR (ayrı adım; README'de listelenir): "henüz değişmemiş" kontrol, wild cluster bootstrap
#   (WCR, Webb), GEE, I payı (multinom), kısmen etkilenen gruplar ve 2017 v7.0 florokinolon olay terimi,
#   v10.0 sonrası ikincil olaylar.
#
# Kullanım: Rscript scripts/12_h1.R [z_dosyasi] [cikti_klasoru]

set.seed(20261220)
suppressMessages({ library(data.table); library(digest); library(fixest); library(clubSandwich); library(did); library(parallel) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
z_yol <- if (length(arg) >= 1L && nzchar(arg[1])) arg[1] else file.path(kok, "output", "09_suzgec_z", "01_z_hucre.csv")
cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "12_h1")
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

SINIR <- c(z2 = 0.17, logit = 0.31)
d <- analiz_paneli(kok, z_yol)[yari == "dogrulama"]
taban <- h1_alt(d[bagli == FALSE & yil %between% c(2015L, 2025L)])

yanit_veri <- function(x, yanit, nadir_dahil = FALSE) {
  if (yanit == "z2") list(d = x, y = "z2", w = NULL)
  else list(d = if (nadir_dahil) x else x[nadir_logit_haric == FALSE], y = "y_logit", w = "w_logit")
}
satir <- function(r, varyant, yanit) {
  a <- r$att
  data.table(varyant = varyant, yanit = yanit, est = a$Est, se = a$SE, df = a$df, t = a$t, p_tek = a$p_tek,
             ci95_l = a$CI95_L, ci95_u = a$CI95_U, pre_n = r$pre_n, max_pre_ci90 = r$max_pre_ci90,
             n_obs = r$n_obs, n_seri = r$n_seri, n_ulke = r$n_ulke,
             cr2_goreli_fark = if (is.null(r$uyum)) NA_real_ else max(unlist(r$uyum)))
}
kos <- function(x, yanit, varyant, ek_x = NULL, nadir_dahil = FALSE, yontem = "ikisi") {
  yv <- yanit_veri(x, yanit, nadir_dahil)
  r <- sunab_genis(yv$d, yv$y, yv$w, ek_x = ek_x, yontem = yontem)
  list(satir = satir(r, varyant, yanit), tablo = r$tablo[, varyant := varyant][, yanit := yanit])
}

sonuc <- list(); kontrast <- list()
ekle <- function(o) { sonuc[[length(sonuc) + 1L]] <<- o$satir; kontrast[[length(kontrast) + 1L]] <<- o$tablo; o$satir }

for (yn in c("z2", "logit")) {
  # Birincil + koşul 1–2
  ekle(kos(taban, yn, "birincil"))
  # Koşul 3a: sahte geçiş 2014 ve 2015 (müdahale grupları; 2005–2018)
  for (sahte in c(2014L, 2015L)) {
    pl <- h1_alt(d[bagli == FALSE & yil %between% c(2005L, 2018L)])
    pl[kohort < 10000L, kohort := sahte][, mud := as.integer(kohort < 10000L & yil >= kohort)][, h_cov := 0L]
    ekle(kos(pl, yn, sprintf("plasebo_yil_%d", sahte)))
  }
  # Koşul 3b: 8 kontrol grubuna sırayla sahte müdahale (2019), yığılmış
  kon <- taban[kohort == 10000L]
  kg <- sort(unique(kon$g))
  yig <- rbindlist(lapply(seq_along(kg), function(j) {
    x <- copy(kon); x[, kohort := fifelse(g == kg[j], 2019L, 10000L)]
    x[, `:=`(seri_id = paste0("y", j, "_", seri_id), ulke_yil = paste0("y", j, "_", ulke_yil))]
  }))
  yig[, mud := as.integer(kohort < 10000L & yil >= kohort)]
  ekle(kos(yig, yn, "plasebo_kontrol_8"))
  # Kuru koşu bulgusu: 8 sahte müdahalenin "her biri diğer 7 kontrole karşı" ortalaması tanım gereği ~0.
  # Kullanıcı kararı (17.12.2026, körlük öncesi; sapma kaydı): koşul 3b = 8 sahte müdahalenin HER BİRİNİN %95 GA'sı
  # sıfırı içerir (logit'te R = 0 göstergeleri hariç kalanlar). Yığılmış ortalama yalnız betimsel raporlanır.
  for (j in seq_along(kg)) {
    if (yn == "logit" && kon[g == kg[j], nadir_logit_haric[1]]) next   # R = 0 göstergesi logit'te yok
    x <- copy(kon); x[, kohort := fifelse(g == kg[j], 2019L, 10000L)][, mud := as.integer(kohort < 10000L & yil >= kohort)]
    ekle(kos(x, yn, sprintf("plasebo_kontrol_tek_g%02d", kg[j])))
  }
  # Koşul 4: dengeli panel
  tam <- taban[, .(n = uniqueN(yil)), by = seri_id][n == 11L, seri_id]
  ekle(kos(taban[seri_id %in% tam], yn, "dengeli_panel"))
  # Koşul 5: kompozisyon kovaryatları
  ekle(kos(taban, yn, "kompozisyon_kovaryat", ek_x = c("log_lab", "nufus_kapsami", "kan_kulturu", "olay")))
  # Duyarlılıklar
  ekle(kos(taban[!(iso3 %in% c("DEU", "IRL", "PRT", "SVN"))], yn, "bilesim_2019_haric_11_ulke"))
  ekle(kos(h1_alt(d[yil %between% c(2015L, 2025L)], "h1_rol_acin"), yn, "acinetobacter_dahil"))
  if (yn == "logit") ekle(kos(taban, yn, "nadir_4_gosterge_dahil", nadir_dahil = TRUE))
  # Ülke-eşit ağırlık
  ue <- copy(taban)
  if (yn == "z2") { ue[, w_ulke := 1 / .N, by = iso3]; r <- sunab_genis(ue, "z2", "w_ulke") }
  else { ue <- ue[nadir_logit_haric == FALSE]; ue[, w_ulke := w_logit / sum(w_logit), by = iso3]; r <- sunab_genis(ue, "y_logit", "w_ulke") }
  ekle(list(satir = satir(r, "ulke_esit_agirlik", yn), tablo = r$tablo[, varyant := "ulke_esit_agirlik"][, yanit := yn]))
  # S-11 Karar 2: grup-özgü COVID yoğunluğu eğimi
  s11 <- copy(taban)
  s11[, C := fifelse(yil %in% 2020:2021, asiri_olum, 0)]
  eksik <- s11[is.na(C), uniqueN(ulke_yil)]
  s11 <- s11[!is.na(C)]
  gcol <- character()
  for (gg in sort(unique(s11$g))) { nm <- paste0("C_g", gg); s11[, (nm) := C * (g == gg)]; gcol <- c(gcol, nm) }
  o <- ekle(kos(s11, yn, "S11_covid_yogunluk_egimi", ek_x = gcol))
  yaz_g("S-11 (%s): Eurostat'ta eksik ülke–yıl %d çıkarıldı; ATT %.4f (SE %.4f)", yn, eksik, o$est, o$se)
}

# Callaway–Sant'Anna (D-12 A)
cs_kos <- function(x, ycol) {
  r <- tryCatch({
    cs <- att_gt(yname = ycol, tname = "yil", idname = "id_num", gname = "g_cs", xformla = ~1, data = as.data.frame(x),
                 allow_unbalanced_panel = TRUE, control_group = "nevertreated", bstrap = FALSE, cband = FALSE, print_details = FALSE)
    a <- aggte(cs, type = "simple", na.rm = TRUE)
    data.table(varyant = "callaway_santanna", est = a$overall.att, se = a$overall.se, dusen_seri = uniqueN(x$id_num) - cs$n)
  }, error = function(e) data.table(varyant = "callaway_santanna", est = NA_real_, se = NA_real_, dusen_seri = NA_integer_, hata = conditionMessage(e)))
  r
}
cs_tab <- rbind(cbind(yanit = "z2", cs_kos(taban, "z2")),
                cbind(yanit = "logit", cs_kos(taban[nadir_logit_haric == FALSE][, id_num := as.integer(factor(seri_id))], "y_logit")), fill = TRUE)
fwrite(cs_tab, file.path(cik, "04_callaway_santanna.csv"))

# Permütasyon (patojen blokları içinde rol etiketlerinin bütün yeniden atamaları; tam dağılım; karara girmez)
perm_tum <- function(v) {                     # v'nin benzersiz bütün sıralamaları
  if (length(v) <= 1L) return(matrix(v, nrow = 1L))
  u <- unique(v)
  do.call(rbind, lapply(u, function(x) { kalan <- v[-match(x, v)]; cbind(x, perm_tum(kalan)) }))
}
blok <- unique(taban[, .(patojen, grup, kohort)])[order(patojen, grup)]
bl <- split(blok, blok$patojen)
bl_p <- lapply(bl, function(b) unname(perm_tum(b$kohort)))
izgara <- expand.grid(lapply(bl_p, function(m) seq_len(nrow(m))))
yaz_g("Permütasyon: %d blok, %d atama (tam dağılım)", length(bl), nrow(izgara))
atama_kos <- function(r) {
  etiket <- rbindlist(lapply(seq_along(bl), function(j) { b <- copy(bl[[j]]); b[, kohort_p := bl_p[[j]][izgara[r, j], ]]; b }))
  x <- merge(taban[, !"kohort"], etiket[, .(patojen, grup, kohort = kohort_p)], by = c("patojen", "grup"))
  x[, mud := as.integer(kohort < 10000L & yil >= kohort)]
  vapply(c("z2", "logit"), function(yn) {
    yv <- yanit_veri(x, yn)
    tryCatch(sunab_genis(yv$d, yv$y, yv$w, yontem = "woodbury")$att$Est, error = function(e) NA_real_)
  }, numeric(1))
}
pm <- do.call(rbind, mclapply(seq_len(nrow(izgara)), atama_kos, mc.cores = max(1L, detectCores() - 1L)))
gozlenen <- rbindlist(sonuc)[varyant == "birincil", setNames(est, yanit)]
perm_tab <- data.table(yanit = c("z2", "logit"), gozlenen = gozlenen[c("z2", "logit")], n_atama = nrow(pm),
                       n_gecerli = colSums(!is.na(pm)),
                       p_perm_tek = c(mean(pm[, "z2"] >= gozlenen["z2"], na.rm = TRUE), mean(pm[, "logit"] >= gozlenen["logit"], na.rm = TRUE)))
fwrite(perm_tab, file.path(cik, "05_permutasyon.csv"))

# ---- Çıktılar ----------------------------------------------------------------------------------
v <- rbindlist(sonuc, fill = TRUE)
v[, statu := "KESIFSEL (S-11)"]
fwrite(v, file.path(cik, "01_h1_varyantlar.csv"))
fwrite(rbindlist(kontrast, fill = TRUE), file.path(cik, "02_kontrastlar.csv"))
kural <- rbindlist(lapply(c("z2", "logit"), function(yn) {
  x <- v[yanit == yn]; b <- x[varyant == "birincil"]
  icerir0 <- function(vr) { r <- x[varyant == vr]; nrow(r) == 1L && r$ci95_l <= 0 && r$ci95_u >= 0 }
  data.table(yanit = yn,
             k1_etki_p_ham = b$p_tek,
             k2_oncul_tost = b$pre_n == 3L && !is.na(b$max_pre_ci90) && b$max_pre_ci90 < SINIR[[yn]],
             k2_max_pre_ci90 = b$max_pre_ci90, k2_sinir = SINIR[[yn]],
             k3a_plasebo_yil = icerir0("plasebo_yil_2014") && icerir0("plasebo_yil_2015"),
             k3b_yigilmis_ortalama_betimsel = icerir0("plasebo_kontrol_8"),
             k3b_tek_tek_hepsi_sifiri_icerir = all(vapply(grep("^plasebo_kontrol_tek_", x$varyant, value = TRUE), icerir0, logical(1))),
             k3b_tek_tek_sifiri_dislayan_sayi = sum(!vapply(grep("^plasebo_kontrol_tek_", x$varyant, value = TRUE), icerir0, logical(1))),
             k3_plasebo = icerir0("plasebo_yil_2014") && icerir0("plasebo_yil_2015") &&
                          all(vapply(grep("^plasebo_kontrol_tek_", x$varyant, value = TRUE), icerir0, logical(1))),
             k4_dengeli_p_ham = x[varyant == "dengeli_panel", p_tek],
             k5_kompozisyon_p_ham = x[varyant == "kompozisyon_kovaryat", p_tek],
             not = "k1, k4, k5: Holm aile adımında (17_evren.R); H1 keşifsel (S-11)")
}))
fwrite(kural, file.path(cik, "03_karar_kurali_girdileri.csv"))
for (r in seq_len(nrow(kural))) yaz_g("%s: ATT p_ham = %.4g; öncül TOST %s (maks %%90 GA %.3f, sınır %.2f); plasebo %s",
  kural$yanit[r], kural$k1_etki_p_ham[r], if (isTRUE(kural$k2_oncul_tost[r])) "geçti" else "geçmedi",
  kural$k2_max_pre_ci90[r], kural$k2_sinir[r],
  sprintf("yıl %s; 8 kontrol tek tek: %d/8 sıfırı dışlıyor (koşul 3b: hepsi sıfırı içermeli)",
          if (isTRUE(kural$k3a_plasebo_yil[r])) "geçti" else "geçmedi", kural$k3b_tek_tek_sifiri_dislayan_sayi[r]))
yaz_g("CR2 Woodbury–clubSandwich en büyük göreli fark: %.2e", max(v$cr2_goreli_fark, na.rm = TRUE))
yaz_g("UYGULANMAYAN (bu sürüm): henüz değişmemiş kontrol, WCR bootstrap, GEE, I payı, kısmen etkilenen + 2017 v7.0, v10 sonrası olaylar")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/12_h1.R  Tarih: %s  Girdi: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), z_yol),
             "Tohum: 20261220", capture.output(sessionInfo())), file.path(cik, "99_oturum_12.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_12.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_12.txt"))
