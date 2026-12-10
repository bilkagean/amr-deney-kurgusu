# 07b_iyi_model.R
# 7. adım: "iyi model" kuralı (ön kayıt Bölüm 5.2–5.3; Ö-4A, Ö-5A). İç doğrulama dilimi: keşif grubu, 2015–2016.
# Dondurulmuş sonsal (07_temel_model.R) + parçacık süzgeci (200 sonsal çekiliş × 1000 parçacık, R/suzgec_iyi_model.cpp).
#   Tahmin dağılımı: seri s, yıl t için t − 1'e kadarki gözlemlere koşullu; ỹ = ampirik logit(R~), R~ ~ Binom(N_t, ·).
#   z = (y − E[ỹ]) / SD[ỹ]; %95 aralık = ỹ'nin %2,5 ve %97,5 nicelikleri; kapsama = y aralıkta.
# Dört şartın HEPSİ (Bölüm 5.3):
#   1. MASE < 1. Ölçek: naif tahminin (önceki yılın ampirik logiti) eğitim dönemindeki ortalama mutlak hatası.
#   2. Diebold-Mariano (HLN düzeltmeli), kare hata kaybı; kayıp farkının ortalaması ülke kümeli CR2 + Satterthwaite,
#      tek yönlü. Model hem naif tahminden hem seri başına doğrusal eğilimden anlamlı iyi (p < 0,05).
#   3. Mincer-Zarnowitz: y = a + b·ŷ; a = 0, b = 1 ortak hipotezi ülke kümeli CR2 (HTZ) ile reddedilmemeli.
#   4. %95 kapsama %93–97 içinde eşdeğer: TOST; %90 GA ülke kümesi bootstrap'ıyla. VE havuzlanmış Kupiec ile
#      Christoffersen testleri %5'te reddetmez (p ülke kümesi bootstrap'ıyla).
# Uygulama ayrıntıları (ön kaydın işlemselleştirmesi; raporda yazılır):
#   - Doğrusal eğilim: serinin t − 1'e kadarki gözlemli yıllarına OLS (en az 2 nokta), t'ye uzatma (genişleyen pencere).
#   - HLN: h = 1 için DM istatistiği √((n − 1)/n) ile çarpılır; serbestlik derecesi CR2–Satterthwaite.
#   - Kupiec bootstrap p'si: ülkeler yeniden örneklenir, kapsama oranı H0'a (0,95) ötelenir, LR_uc'nin dağılımı.
#   - Christoffersen: bağımsızlık testi, ihlal I = kapsam dışı; 2015 → 2016 geçişleri;
#     bootstrap p'si: Δ = π11 − π01'in ülke kümesi bootstrap dağılımı, H0'a ötelenmiş (iki yönlü).
#   - Kural olaylı ülke–yıllar dahil ve hariç raporlanır; karar "dahil" sürümüyle (Bölüm 5.3).

set.seed(20261218)
suppressMessages({ library(data.table); library(digest); library(clubSandwich); library(parallel); library(Rcpp) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"), file.path(kok, "data", "derived"))
sha_kontrol(file.path(kok, "output", "07_temel_model", "SHA256SUMS_07.txt"), file.path(kok, "output", "07_temel_model"))
sha_kontrol(file.path(kok, "data", "external", "turetilmis", "SHA256SUMS_olay.txt"), file.path(kok, "data", "external", "turetilmis"))
cik <- file.path(kok, "output", "07b_iyi_model"); dir.create(cik, showWarnings = FALSE, recursive = TRUE)
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

source(file.path(kok, "R", "veri_kesif.R"))
v <- hazirla_kesif(kok)
ds_ <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))
stopifnot(identical(ds_$seri$iso3, v$seri$iso3), identical(ds_$seri$g, v$seri$g))
dr <- ds_$cekilisler
YIL <- v$EGITIM_BAS:v$DILIM_SON; S <- nrow(v$seri)

# ---- Süzgeç ------------------------------------------------------------------------------------
mat <- function(col) { m <- dcast(v$izgara, s ~ yil, value.var = col)[order(s)]; m <- as.matrix(m[, -1]); m }
Nm <- mat("N"); Rm <- mat("R"); Om <- mat("gozlendi") * 1L
Nm[is.na(Nm)] <- 1; Rm[is.na(Rm)] <- 0; Om[is.na(Om)] <- 0L
stopifnot(ncol(Nm) == length(YIL))
sourceCpp(file.path(kok, "R", "suzgec_iyi_model.cpp"))
gs <- v$seri$g; is_ <- v$seri$i
cek_id <- sort(sample(nrow(dr), 200))
tek <- function(k) {
  d <- setNames(as.numeric(dr[k, ]), colnames(dr))
  cl <- function(nm, idx) unname(d[paste0(nm, "[", idx, "]")])
  dsr <- cl("delta_g", gs) + unname(d["s_u"]) * cl("u_raw", is_) + unname(d["s_v"]) * cl("v_raw", seq_len(S))
  suzgec_iyi_model(v$seri$ilk_yil - min(YIL), match(2015L, YIL) - 1L, Nm, Rm, Om,
                   cl("m_g", gs), cl("tau_g", gs), dsr, cl("sigma_eta", gs), cl("sigma_eps", gs), cl("nu", gs),
                   1000L, 20261218 + k)
}
t0 <- Sys.time()
sonuc <- mclapply(cek_id, tek, mc.cores = 4)
yaz_g("Süzgeç: 200 çekiliş × 1000 parçacık, %d seri, %.0f sn", S, as.numeric(difftime(Sys.time(), t0, units = "secs")))
ort <- function(nm) Reduce(`+`, lapply(sonuc, `[[`, nm)) / length(sonuc)
E <- ort("top"); E2 <- ort("top2"); Fle <- ort("le"); Flt <- ort("lt")

# ---- Hücre düzeyi ----------------------------------------------------------------------------
tj <- which(YIL %in% 2015:2016)
h <- rbindlist(lapply(tj, function(j) data.table(s = v$seri$s, yil = YIL[j], E = E[, j], SD = sqrt(pmax(E2[, j] - E[, j]^2, 0)),
                                                Fle = Fle[, j], Flt = Flt[, j], gozlendi = Om[, j] == 1L)))
h <- h[gozlendi == TRUE]
h <- merge(h, v$izgara[, .(s, yil, iso3, g, N, R)], by = c("s", "yil"))
h[, y := log((R + 0.5) / (N - R + 0.5))]
h[, z := (y - E) / SD]
h[, kapsandi := Fle >= 0.025 & Flt < 0.975]
el <- function(x) log((x$R + 0.5) / (x$N - x$R + 0.5))
gz <- v$izgara[gozlendi == TRUE][, y := el(.SD)]
h[, naif := gz[.(h$s, h$yil - 1L), on = .(s, yil), y]]
egilim <- function(ss, t) {
  x <- gz[s == ss & yil < t]
  if (nrow(x) < 2) return(NA_real_)
  b <- coef(lm(y ~ yil, data = x)); unname(b[1] + b[2] * t)
}
h[, egilim := mapply(egilim, s, yil)]
h <- merge(h, v$gruplar[, .(g, patojen, grup)], by = "g")
olay <- fread(file.path(kok, "data", "external", "turetilmis", "06_olay_listesi.csv"))[yari == "kesif", .(iso3, yil)]
h[, olayli := paste(iso3, yil) %chin% paste(olay$iso3, olay$yil)]
fwrite(h[order(iso3, g, yil)], file.path(cik, "01_hucre_tahminleri.csv"))

# Naif tahminin eğitim dönemindeki ortalama mutlak hatası (MASE ölçeği)
gz_e <- gz[yil <= v$EGITIM_SON][order(s, yil)][, `:=`(dy = y - shift(y), ard = yil - shift(yil) == 1), by = s]
olcek <- gz_e[ard == TRUE, mean(abs(dy))]

# ---- Dört şart ---------------------------------------------------------------------------------
B <- 9999L
kural <- function(hh, etiket) {
  r <- list(etiket = etiket, hucre = nrow(hh), ulke = uniqueN(hh$iso3))
  # 1. MASE
  r$MASE <- mean(abs(hh$y - hh$E)) / olcek
  # 2. Diebold-Mariano (HLN), CR2 + Satterthwaite, tek yönlü (model daha iyi: ortalama d < 0)
  dm <- function(bench) {
    x <- hh[!is.na(get(bench))]
    x[, d := (y - E)^2 - (y - get(bench))^2]
    f <- lm(d ~ 1, data = x)
    ct <- coef_test(f, vcov = "CR2", cluster = x$iso3, test = "Satterthwaite")
    n <- nrow(x); t_hln <- ct$tstat * sqrt((n - 1) / n)
    list(n = n, ort_d = mean(x$d), t = t_hln, df = ct$df_Satt, p = pt(t_hln, ct$df_Satt))
  }
  a <- dm("naif"); b <- dm("egilim")
  r$DM_naif_n <- a$n; r$DM_naif_ort_d <- a$ort_d; r$DM_naif_t <- a$t; r$DM_naif_df <- a$df; r$DM_naif_p <- a$p
  r$DM_egilim_n <- b$n; r$DM_egilim_ort_d <- b$ort_d; r$DM_egilim_t <- b$t; r$DM_egilim_df <- b$df; r$DM_egilim_p <- b$p
  # 3. Mincer-Zarnowitz: (y − ŷ) = a + (b − 1)·ŷ; iki katsayı birlikte 0
  f <- lm(I(y - E) ~ E, data = hh)
  mz <- Wald_test(f, constraints = constrain_zero(1:2), vcov = "CR2", cluster = hh$iso3, test = "HTZ")
  r$MZ_a <- unname(coef(f)[1]); r$MZ_b <- unname(coef(f)[2] + 1); r$MZ_p <- mz$p_val
  # 4. Kapsama: TOST (%90 GA ülke kümesi bootstrap'ı), Kupiec, Christoffersen
  ulk <- unique(hh$iso3); hit <- hh[, .(x = sum(kapsandi), n = .N), by = iso3]
  p_hat <- sum(hit$x) / sum(hit$n)
  bs <- replicate(B, { u <- sample(ulk, replace = TRUE); hb <- hit[.(u), on = "iso3"]; c(sum(hb$x), sum(hb$n)) })
  p_bs <- bs[1, ] / bs[2, ]
  r$kapsama <- p_hat; r$kapsama_ga90_alt <- quantile(p_bs, .05); r$kapsama_ga90_ust <- quantile(p_bs, .95)
  r$TOST_esdeger <- r$kapsama_ga90_alt >= 0.93 && r$kapsama_ga90_ust <= 0.97
  lr_uc <- function(p, n, p0 = 0.95) { x <- p * n; p <- min(max(p, 1e-12), 1 - 1e-12)
    -2 * (x * log(p0) + (n - x) * log(1 - p0) - x * log(p) - (n - x) * log(1 - p)) }
  lr_obs <- lr_uc(p_hat, sum(hit$n))
  lr_bs <- mapply(function(pb, nb) lr_uc(pb - p_hat + 0.95, nb), p_bs, bs[2, ])
  r$Kupiec_LR <- lr_obs; r$Kupiec_p_bootstrap <- mean(lr_bs >= lr_obs); r$Kupiec_p_asimptotik <- pchisq(lr_obs, 1, lower.tail = FALSE)
  ci <- dcast(hh[, .(iso3, s, yil, I = as.integer(!kapsandi))], iso3 + s ~ yil, value.var = "I")
  setnames(ci, c("iso3", "s", "y15", "y16")); ci <- ci[!is.na(y15) & !is.na(y16)]
  gecis <- function(x) { n01 <- sum(x$y15 == 0 & x$y16 == 1); n00 <- sum(x$y15 == 0 & x$y16 == 0)
    n11 <- sum(x$y15 == 1 & x$y16 == 1); n10 <- sum(x$y15 == 1 & x$y16 == 0)
    p01 <- if (n00 + n01 > 0) n01 / (n00 + n01) else NA; p11 <- if (n10 + n11 > 0) n11 / (n10 + n11) else NA
    list(n = c(n00 = n00, n01 = n01, n10 = n10, n11 = n11), d = p11 - p01) }
  g0 <- gecis(ci); n <- g0$n
  pi_ <- (n["n01"] + n["n11"]) / sum(n); p01 <- n["n01"] / (n["n00"] + n["n01"]); p11 <- n["n11"] / (n["n10"] + n["n11"])
  ll <- function(k, p) if (k == 0) 0 else k * log(p)
  lr_ind <- -2 * (ll(n["n00"] + n["n10"], 1 - pi_) + ll(n["n01"] + n["n11"], pi_) -
                  ll(n["n00"], 1 - p01) - ll(n["n01"], p01) - ll(n["n10"], 1 - p11) - ll(n["n11"], p11))
  d_bs <- replicate(B, { u <- sample(unique(ci$iso3), replace = TRUE); gecis(ci[.(u), on = "iso3", allow.cartesian = TRUE])$d })
  d_bs <- d_bs[is.finite(d_bs)]
  r$Christoffersen_gecis_n <- sum(n); r$Christoffersen_n11 <- unname(n["n11"])
  r$Christoffersen_fark <- unname(g0$d); r$Christoffersen_LR_ind <- unname(lr_ind)
  r$Christoffersen_p_asimptotik <- unname(pchisq(lr_ind, 1, lower.tail = FALSE))
  r$Christoffersen_p_bootstrap <- if (is.finite(g0$d)) mean(abs(d_bs - g0$d) >= abs(g0$d)) else NA_real_
  # Karar
  r$sart1_MASE <- r$MASE < 1
  r$sart2_DM <- r$DM_naif_p < 0.05 && r$DM_egilim_p < 0.05
  r$sart3_MZ <- r$MZ_p >= 0.05
  r$sart4_kapsama <- r$TOST_esdeger && r$Kupiec_p_bootstrap >= 0.05 &&
                     (is.na(r$Christoffersen_p_bootstrap) || r$Christoffersen_p_bootstrap >= 0.05)
  r$IYI_MODEL <- r$sart1_MASE && r$sart2_DM && r$sart3_MZ && r$sart4_kapsama
  as.data.table(lapply(r, function(x) if (is.numeric(x)) unname(x) else x))
}
sonuc_k <- rbind(kural(h, "dahil (karar)"), kural(h[olayli == FALSE], "olaylı ülke–yıllar hariç"))
fwrite(sonuc_k, file.path(cik, "02_iyi_model_kurali.csv"))

grup_k <- h[, .(hucre = .N, MASE = mean(abs(y - E)) / olcek, kapsama = mean(kapsandi), z2_ort = mean(z^2),
                ort_hata = mean(y - E)), by = .(patojen, grup)][order(patojen, grup)]
fwrite(grup_k, file.path(cik, "03_grup_basina.csv"))

k <- sonuc_k[1]
yaz_g("Hücre: %d (2015–2016, keşif), ülke: %d; MASE ölçeği (naif, eğitim) %.3f", k$hucre, k$ulke, olcek)
yaz_g("1. MASE = %.3f -> %s", k$MASE, if (k$sart1_MASE) "sağlandı" else "SAĞLANMADI")
yaz_g("2. DM (HLN, CR2): naife karşı t = %.2f, df = %.1f, p = %.4f; doğrusal eğilime karşı t = %.2f, df = %.1f, p = %.4f -> %s",
      k$DM_naif_t, k$DM_naif_df, k$DM_naif_p, k$DM_egilim_t, k$DM_egilim_df, k$DM_egilim_p, if (k$sart2_DM) "sağlandı" else "SAĞLANMADI")
yaz_g("3. Mincer-Zarnowitz: a = %.3f, b = %.3f, ortak test p = %.4f -> %s", k$MZ_a, k$MZ_b, k$MZ_p, if (k$sart3_MZ) "sağlandı" else "SAĞLANMADI")
yaz_g("4. Kapsama %.3f (%%90 GA %.3f–%.3f; TOST %s); Kupiec p = %.4f (bootstrap), Christoffersen p = %.4f (bootstrap) -> %s",
      k$kapsama, k$kapsama_ga90_alt, k$kapsama_ga90_ust, if (k$TOST_esdeger) "eşdeğer" else "eşdeğer değil",
      k$Kupiec_p_bootstrap, k$Christoffersen_p_bootstrap, if (k$sart4_kapsama) "sağlandı" else "SAĞLANMADI")
yaz_g("İYİ MODEL (dahil sürümü, karar): %s", if (k$IYI_MODEL) "EVET" else "HAYIR")
k2 <- sonuc_k[2]
yaz_g("Olaylı ülke–yıllar hariç (%d hücre): MASE %.3f, DM p %.4f / %.4f, MZ p %.4f, kapsama %.3f -> %s",
      k2$hucre, k2$MASE, k2$DM_naif_p, k2$DM_egilim_p, k2$MZ_p, k2$kapsama, if (k2$IYI_MODEL) "EVET" else "HAYIR")
yaz_g("Ortalama z² = %.3f (model doğruyken 1)", mean(h$z^2))
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/07b_iyi_model.R  Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M")),
             "Tohum: 20261218 (süzgeç: 20261218 + çekiliş no)", capture.output(sessionInfo())), file.path(cik, "99_oturum_07b.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_07b.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_07b.txt"))
