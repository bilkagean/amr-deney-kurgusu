# scripts/14b_ek1_k_testleri.R  (Ç-15; D-02 A)
# Ek-1: keşif bölümünün (A) bulgularının doğrulama grubunda yinelenmesi — K1–K6. "Ön kayıtlı tekrar" ailesi;
# birincil Holm ailesine girmez; kurallar ayrı ayrı raporlanır. Her kural keşif grubunda da hesaplanır (ikincil).
# Tanımlar ve eşikler: revizyon planı Ek A (yalnız yöntem ve kilitli eşikler); kestiriciler R/kopru_makale_yontemi.R.
#
# Kullanım:
#   KORLUK_ACILIS_ONAY=evet Rscript scripts/14b_ek1_k_testleri.R              # gerçek veri (09'dan sonra, 10–18 zinciri içinde)
#   Rscript scripts/14b_ek1_k_testleri.R <hucre.csv> <z_hucre.csv> <cikti>   # kuru koşu (sentetik; atlas_hucre ve 09 biçimi)
# Uygulama seçimleri (S-12'de kayda girer):
#   - Dönemler (makale): "2017'ye kadar" = iki ucu ≤ 2017; "2017 ve sonrası" = başlangıç yılı ≥ 2017.
#   - K2, K3: değişimler iki ucu 2017–2025, 1–6 yıl. K3 sabitleri: keşif grubu, iki ucu 2011–2016, 1–3 yıl (ikincil: 2005–2016).
#   - K4b: β, Gauss en çok olabilirlik, tür sabitleri, 1–3 yıl; iki dönem aynı bootstrap ülke örneklemiyle.
#   - K4c: z²_st = α_s + λ_t + θ O_st 1[t ≥ 2017] + κ O_st; O = p_öng ∈ [%35, %70); CR2 + Satterthwaite (Woodbury ve
#     clubSandwich birlikte, N-22 A), tek yönlü. Doğrulama grubu, 2005–2025 (09 z'leri).
#   - K1: kapsama ve TOST (%90 GA, ülke bootstrap); Kupiec ve Christoffersen (bootstrap p). Karar sürümü olaylı
#     ülke–yıllar hariç (S-07); dahil sürümü yan yana.
#   - K5: üç yıllık ölçünlenmiş değişim, iki uçta n ≥ 200, 0,03 ≤ p0 ≤ 0,97, iki ucu 2017–2025 ve başlangıç ≥ 2017;
#     karar ölçüsü havuzlanmış korelasyon (15 ülkede çift başına ≥ 80 gözlem karşılanmıyor; S-12, kullanıcı kararı B).
#   - K6: 2013–2017 ki-kare eğilim (beş yıl gözlenmiş), 2017 → 2022 yön.
#   - Bootstrap: 2.000 yineleme, ülke kümesi, tohum 20261224; nokta kestirimi kurala göre karar, GA raporlanır
#     (K1, K4a, K4b'de GA kuralın parçasıdır).
set.seed(20261224L)
suppressMessages({ library(data.table); library(digest) })
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
source(file.path(kok, "R", "kopru_makale_yontemi.R")); source(file.path(kok, "R", "cr2_yardimci.R"))
arg <- commandArgs(trailingOnly = TRUE); SENTETIK <- length(arg) >= 2L
B <- 2000L; TOHUM <- 20261224L

if (SENTETIK) {
  hucre_yol <- arg[1]; z_yol <- arg[2]; cik <- if (length(arg) >= 3L) arg[3] else file.path(kok, "output", "14b_ek1_sentetik")
  olay <- data.table(iso3 = character(), yil = integer())
} else {
  if (!identical(Sys.getenv("KORLUK_ACILIS_ONAY"), "evet")) stop("Gerçek veri için KORLUK_ACILIS_ONAY=evet gerekli (N-08 A).")
  hucre_yol <- file.path(kok, "data", "derived", "atlas_hucre.csv")
  z_yol <- file.path(kok, "output", "09_suzgec_z", "01_z_hucre.csv")
  stopifnot(file.exists(z_yol))
  cik <- file.path(kok, "output", "14b_ek1")
  olay <- fread(file.path(kok, "data", "external", "turetilmis", "06_olay_listesi.csv"))[, .(iso3, yil)]
}
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
bolme <- fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"))[yari %in% c("kesif", "dogrulama"), .(iso3, yari)]
hc <- fread(hucre_yol, select = c("iso3", "yil", "patojen", "grup", "N", "R"))[iso3 %in% bolme$iso3 & yil %between% c(2005L, 2025L)]
hc <- merge(hc, bolme, by = "iso3")[, seri := paste(iso3, patojen, grup, sep = " | ")]
zh <- fread(z_yol)
zh[, `:=`(seri = paste(iso3, patojen, grup, sep = " | "), p_ong = plogis(E))]

kural_hesapla <- function(yari_sec) {
  d <- hc[yari == yari_sec]; z <- zh[yari == yari_sec]; sat <- list()
  ek <- function(kural, olcu, deger, ga_alt = NA_real_, ga_ust = NA_real_, n = NA_integer_, sonuc = NA) {
    sat[[length(sat) + 1L]] <<- data.table(grup = yari_sec, kural, olcu, deger, ga_alt, ga_ust, n, kural_saglandi = sonuc)
  }
  # K1 — E1 %95 tahmin aralığı kapsaması, 2015–2016
  for (surum in c("olayli_haric_KARAR", "dahil")) {
    k1 <- z[yil %in% 2015:2016]
    if (surum == "olayli_haric_KARAR") k1 <- k1[!paste(iso3, yil) %chin% paste(olay$iso3, olay$yil)]
    hit <- k1[, .(x = sum(kapsandi), n = .N), by = iso3]; p <- sum(hit$x) / sum(hit$n)
    set.seed(TOHUM); bs <- replicate(B, { u <- sample(hit$iso3, replace = TRUE); hb <- hit[.(u), on = "iso3"]; sum(hb$x) / sum(hb$n) })
    lr_uc <- function(p, n, p0 = 0.95) { x <- p * n; p <- min(max(p, 1e-12), 1 - 1e-12)
      -2 * (x * log(p0) + (n - x) * log(1 - p0) - x * log(p) - (n - x) * log(1 - p)) }
    kup <- mean(mapply(function(pb) lr_uc(pb - p + 0.95, sum(hit$n)), bs) >= lr_uc(p, sum(hit$n)))
    ci <- dcast(k1[, .(iso3, seri, yil, I = as.integer(!kapsandi))], iso3 + seri ~ yil, value.var = "I")
    setnames(ci, c("iso3", "seri", "a", "b")); ci <- ci[!is.na(a) & !is.na(b)]
    fark <- function(x) { p01 <- x[a == 0, mean(b == 1)]; p11 <- x[a == 1, mean(b == 1)]; p11 - p01 }
    f0 <- fark(ci); set.seed(TOHUM)
    fb <- replicate(B, { u <- sample(unique(ci$iso3), replace = TRUE); fark(ci[.(u), on = "iso3", allow.cartesian = TRUE]) })
    chr <- if (is.finite(f0)) mean(abs(fb[is.finite(fb)] - f0) >= abs(f0)) else NA_real_
    tost <- quantile(bs, .05) >= 0.93 && quantile(bs, .95) <= 0.97
    ek("K1", paste0("kapsama_", surum), p, quantile(bs, .05), quantile(bs, .95), sum(hit$n),
       if (surum == "olayli_haric_KARAR") tost && kup >= 0.05 && (is.na(chr) || chr >= 0.05) else NA)
    ek("K1", paste0("ort_z2_", surum), mean(k1$z2), n = nrow(k1)); ek("K1", paste0("kupiec_p_", surum), kup)
    ek("K1", paste0("christoffersen_p_", surum), chr)
  }
  # K2 — binom kapsaması, iki ucu 2017–2025, 1–6 yıl
  x2 <- degisimler(d, 1:6, 2017L, 2025L); k2 <- binom_kapsama(x2)
  b2 <- ulke_bootstrap(x2, binom_kapsama, B, TOHUM)
  ek("K2", "binom_kapsama", k2, ga(b2)[1], ga(b2)[2], nrow(x2), k2 < 0.75)
  # K3 — tek sabitli aralık; sabitler keşif grubu 2011–2016 (1–3 yıl); ikincil 2005–2016
  for (pen in list(c(2011L, 2016L, 1L), c(2005L, 2016L, 0L))) {
    Nk <- N_moment(degisimler(hc[yari == "kesif"], 1:3, pen[1], pen[2]))
    m3 <- tek_sabit_z(x2, Nk); o3 <- tek_sabit_ozet(m3)
    b3 <- ulke_bootstrap(m3, function(x) unlist(tek_sabit_ozet(x)[1:2]), B, TOHUM)
    et <- sprintf("sabitler_%d_%d", pen[1], pen[2]); karar <- pen[3] == 1L
    ek("K3", paste0("sd_z_", et), o3$sd_z, ga(b3[, 1])[1], ga(b3[, 1])[2], o3$n,
       if (karar) o3$sd_z >= 0.85 && o3$sd_z <= 1.20 && o3$kapsama >= 0.91 && o3$kapsama <= 0.97 else NA)
    ek("K3", paste0("kapsama_", et), o3$kapsama, ga(b3[, 2])[1], ga(b3[, 2])[2], o3$n)
    if (karar) {
      # K4a — kapsama: düşük (%5–<20) eksi yüksek (%35–<70)
      fk <- function(x) x[p0 < 0.20, mean(abs(z) <= 1.96)] - x[p0 >= 0.35, mean(abs(z) <= 1.96)]
      b4 <- ulke_bootstrap(m3, fk, B, TOHUM); f4 <- fk(m3)
      ek("K4a", "kapsama_farki_dusuk_eksi_yuksek", f4, ga(b4)[1], ga(b4)[2], nrow(m3), f4 > 0 && ga(b4)[1] > 0)
    }
  }
  # K4b — β: 2017 ve sonrası eksi 2017'ye kadar (aynı ülke örneklemi)
  xa <- degisimler(d, 1:3, 2005L, 2017L); xb <- degisimler(d, 1:3, 2017L, 2025L, t0_min = 2017L)
  xab <- rbind(xa[, per := "once"], xb[, per := "sonra"])
  fb4 <- function(x) beta_ml(x[per == "sonra"])$beta - beta_ml(x[per == "once"])$beta
  f4b <- fb4(xab); bb <- ulke_bootstrap(xab, fb4, B, TOHUM)
  ek("K4b", "beta_farki_sonra_eksi_once", f4b, ga(bb)[1], ga(bb)[2], nrow(xab), f4b >= 0.5 && ga(bb)[1] > 0)
  ek("K4b", "beta_once", beta_ml(xab[per == "once"])$beta, n = nrow(xa)); ek("K4b", "beta_sonra", beta_ml(xab[per == "sonra"])$beta, n = nrow(xb))
  # K4c — E1 z²: (orta düzey × 2017–2025) etkileşimi
  z4 <- copy(z)[, `:=`(O = as.numeric(p_ong >= 0.35 & p_ong < 0.70), s_id = seri)][, Opost := O * (yil >= 2017L)]
  f <- cr2_fe_fit(z4, y_col = "z2", x_cols = c("Opost", "O"), fe_nested = "s_id", fe_cross = "yil", cluster_col = "iso3", yontem = "ikisi")
  K <- matrix(as.numeric(f$coef_names == "Opost"), nrow = 1, dimnames = list("theta", f$coef_names)); lc <- cr2_kontrast_degerlendir(f, K, level = 0.90)
  t4 <- lc$Est / lc$SE; p4 <- pt(t4, lc$df, lower.tail = FALSE)
  ek("K4c", "theta", lc$Est, lc$CI_L, lc$CI_U, f$n_obs, lc$Est > 0 && p4 < 0.05)
  ek("K4c", "theta_p_tek_yonlu", p4); ek("K4c", "woodbury_clubSandwich_goreli_fark_est", attr(lc, "uyum")$goreli_est)
  # K5 — birlikte hareket
  bh <- birlikte_hareket(d, 2017L, 2025L, t0_min = 2017L)
  b5 <- ulke_bootstrap(d, function(x) { r <- birlikte_hareket(x, 2017L, 2025L, t0_min = 2017L); c(r$tur_ici, r$turler_arasi) }, B, TOHUM)
  ek("K5", "tur_ici_korelasyon_havuz", bh$tur_ici, ga(b5[, 1])[1], ga(b5[, 1])[2], bh$n_tur_ici,
     bh$tur_ici >= 0.35 && bh$turler_arasi <= 0.15)
  ek("K5", "turler_arasi_korelasyon_havuz", bh$turler_arasi, ga(b5[, 2])[1], ga(b5[, 2])[2], bh$n_turler_arasi)
  # K6 — anlamlı eğilimden sonra aynı yön
  ey <- egilim_sonraki_yon(d, 2013:2017, 2022L)
  b6 <- ulke_bootstrap(d, function(x) egilim_sonraki_yon(x, 2013:2017, 2022L)$uyum, B, TOHUM)
  ek("K6", "uyum_2017_2022", ey$uyum, ga(b6)[1], ga(b6)[2], ey$n_anlamli, ey$uyum <= 0.62)
  ek("K6", "taban_orani", ey$taban, n = ey$n_seri); ek("K6", "uyum_anlamsiz_egilim", ey$uyum_anlamsiz)
  rbindlist(sat)
}

sonuc <- rbind(kural_hesapla("dogrulama"), kural_hesapla("kesif"))
sonuc[, statu := fifelse(grup == "dogrulama", "Ek-1 kuralı (ön kayıtlı tekrar; Holm dışı)", "keşif grubu (ikincil)")]
fwrite(sonuc, file.path(cik, "Ç15_ek1_k_testleri.csv"))
print(sonuc[grup == "dogrulama" & !is.na(kural_saglandi), .(kural, olcu, deger, ga_alt, ga_ust, kural_saglandi)])
writeLines(c(paste("R/kopru_makale_yontemi.R", digest(file = file.path(kok, "R", "kopru_makale_yontemi.R"), algo = "sha256")),
             paste("scripts/14b_ek1_k_testleri.R", digest(file = file.path(kok, "scripts", "14b_ek1_k_testleri.R"), algo = "sha256"))),
           file.path(cik, "betik_sha256.txt"))
writeLines(capture.output(sessionInfo()), file.path(cik, "99_oturum_14b.txt"))
