# R/h3_yardimci.R
# Üçüncü soru (H3, ayrışma) için ortak işlevler. AYNI işlevler hem körlük öncesi küçük benzetimde
# (scripts/08g_h3_kucuk_benzetim.R) hem gerçek doğrulama analizinde (14_h3.R) kullanılır.
# Dayanak: ön kayıt Bölüm 9; Paket 4 Karar 4.10 A ve 4.11 A; Rehber 02 s. 17–18;
# işlem ayrıntıları U1–U12: notlar/45-h3-uygulama-taslagi.md (kullanıcı onayı 16.12.2026; sapmalar.md S-09 Ek 2).

suppressPackageStartupMessages({
  library(data.table)
  library(glmmTMB)
})

H3_TEST_BAS <- 2017L   # test dönemi eğimi (t - 2016)+ ; ilk test yılı
H3_YIL_SON  <- 2025L

# ---------------------------------------------------------------------------------------------
# Panel: uzun biçim (ulke, g, seri, yil, R, N). Yalnız gözlenen ve N > 0 hücreler.
# ---------------------------------------------------------------------------------------------
h3_panel_hazirla <- function(dt) {
  stopifnot(all(c("ulke", "g", "seri", "yil", "R", "N") %in% names(dt)))
  d <- as.data.table(dt)[is.finite(N) & N > 0 & is.finite(R)]
  d[, t_test := pmax(yil - (H3_TEST_BAS - 1L), 0L)]
  d[, gy := factor(paste0(g, "_", yil))]
  d[, seri := factor(seri)]
  d[, obs := factor(seq_len(.N))]
  setorder(d, seri, yil)
  d[]
}

# ---------------------------------------------------------------------------------------------
# U1: Toplu test. LRT (seri test dönemi eğim varyansı = 0), 50:50 chi-kare karışımı.
# Karar 4.10 A: Holm düzeltmeli p < 0,05 VE eğim SS x 8 >= 0,1 logit (Holm sırası çağıran tarafta).
# ---------------------------------------------------------------------------------------------
h3_toplu_test <- function(d) {
  ctrl <- glmmTMBControl(parallel = 1L)
  m0 <- glmmTMB(cbind(R, N - R) ~ gy + (1 | seri) + (1 | obs),
                family = binomial, data = d, control = ctrl)
  m1 <- glmmTMB(cbind(R, N - R) ~ gy + (1 + t_test || seri) + (1 | obs),
                family = binomial, data = d, control = ctrl)
  ll0 <- as.numeric(logLik(m0)); ll1 <- as.numeric(logLik(m1))
  LR <- max(2 * (ll1 - ll0), 0)
  p  <- if (LR <= 0) 1 else 0.5 * pchisq(LR, df = 1, lower.tail = FALSE)
  vc <- VarCorr(m1)$cond$seri
  sd_egim <- sqrt(max(vc["t_test", "t_test"], 0))
  list(
    m0 = m0, m1 = m1,
    ozet = data.table(
      LR = LR, p = p, sd_egim = sd_egim, pratik = (sd_egim * 8 >= 0.1),
      yak0 = m0$fit$convergence, yak1 = m1$fit$convergence,
      hess0 = isTRUE(m0$sdr$pdHess), hess1 = isTRUE(m1$sdr$pdHess)
    )
  )
}

# ---------------------------------------------------------------------------------------------
# U3: Laney-ölçekli artıklar. Beklenen oran = ortak yörünge (grup x yıl sabit etkileri) + seri kesişimi
# (eğimsiz model m0; gözlem düzeyi etkisi hariç). z = (p - p_hat) / sqrt(p_hat (1 - p_hat) / N);
# sigma_z = seri içi, test öncesi (<= 2016) ardışık |fark| ortalaması / 1,128 (Laney p').
# Test öncesi nokta sayısı < 4 ise bütün serilerin sigma_z ortancası kullanılır.
# ---------------------------------------------------------------------------------------------
h3_laney_artik <- function(d, m0) {
  X <- model.matrix(~ gy, data = d)
  b <- fixef(m0)$cond
  stopifnot(identical(colnames(X), names(b)))
  re <- ranef(m0)$cond$seri
  u  <- re[as.character(d$seri), "(Intercept)"]
  eta <- as.vector(X %*% b) + u
  p_hat <- plogis(eta)
  out <- copy(d)
  out[, p_hat := p_hat]
  out[, z := (R / N - p_hat) / sqrt(p_hat * (1 - p_hat) / N)]
  sig <- out[yil < H3_TEST_BAS, .(n_on = .N,
                                  sig_z = if (.N >= 2L) mean(abs(diff(z))) / 1.128 else NA_real_), by = seri]
  ort <- median(sig[n_on >= 4L & is.finite(sig_z) & sig_z > 0, sig_z])
  sig[, sig_z := fifelse(n_on >= 4L & is.finite(sig_z) & sig_z > 0, sig_z, ort)]
  out <- merge(out, sig[, .(seri, sig_z)], by = "seri", all.x = TRUE)
  out[is.na(sig_z), sig_z := ort]
  out[, r := z / sig_z]
  setorder(out, seri, yil)
  out[]
}

# ---------------------------------------------------------------------------------------------
# U4: Seri başına Bayesçi tek değişim noktası (test döneminde). r_t ~ N(delta * 1[t >= tau], 1),
# tau ∈ {2017..2024} düz önsel, delta ~ N(0, 1). Kapalı form: m = #(t >= tau), S = toplam r;
# marjinal olabilirlik ∝ (m+1)^(-1/2) exp(S^2 / (2(m+1))); delta | tau ~ N(S/(m+1), 1/(m+1)).
# ---------------------------------------------------------------------------------------------
h3_degisim_noktasi <- function(yil, r) {
  ok <- yil >= H3_TEST_BAS & is.finite(r)
  y <- yil[ok]; x <- r[ok]
  adaylar <- intersect(H3_TEST_BAS:(H3_YIL_SON - 1L), y)
  if (length(adaylar) == 0L) return(list(tau = NA_integer_, z = NA_real_, yon = NA_integer_))
  lml <- vapply(adaylar, function(tau) {
    m <- sum(y >= tau); S <- sum(x[y >= tau])
    -0.5 * log(m + 1) + S^2 / (2 * (m + 1))
  }, numeric(1))
  tau <- adaylar[which.max(lml)]
  m <- sum(y >= tau); S <- sum(x[y >= tau])
  zb <- S / sqrt(m + 1)
  list(tau = tau, z = zb, yon = as.integer(sign(zb)))
}

# ---------------------------------------------------------------------------------------------
# U2, U5–U8: Tek tek işaretleme (keşifsel). Izgara: q x k.
#   p_egim  : EB eğim (m1 koşullu kipi) / koşullu SS -> iki yönlü normal p
#   p_kir   : değişim noktası z -> iki yönlü normal p
#   p_seri  : min(1, 2 * min(p_egim, p_kir))  (U5)  -> seriler arasında BY, q
#   t       : kırılma yolunda tau; eğim yolunda artığın eğim yönünde ilk kez |r| > 2 olduğu test yılı (U6)
#   kalıcılık k: t+1..t+k yıllarının hepsi gözlenmiş, aynı yönde ve |r| > 2; t + k > 2025 -> değerlendirilemez (U7)
#   metaveri: ülkenin (t-1, t, t+1) yıllarından birinde olay -> kompozisyon adayı (U8)
# olay_dt: (ulke, yil) satırları; yoksa NULL.
# ---------------------------------------------------------------------------------------------
h3_isaretle <- function(art, m1, q_izgara = c(0.01, 0.05, 0.10), k_izgara = c(2L, 3L), olay_dt = NULL) {
  re <- as.data.table(as.data.frame(ranef(m1, condVar = TRUE)))
  eg <- re[component == "cond" & grpvar == "seri" & term == "t_test",
           .(seri = as.character(grp), egim = condval, egim_sd = condsd)]
  eg[, p_egim := 2 * pnorm(-abs(egim / egim_sd))]
  dn <- art[, {
    s <- h3_degisim_noktasi(yil, r)
    .(tau = s$tau, z_kir = s$z, yon_kir = s$yon)
  }, by = seri]
  dn[, seri := as.character(seri)]
  dn[, p_kir := fifelse(is.finite(z_kir), 2 * pnorm(-abs(z_kir)), 1)]
  sr <- merge(eg, dn, by = "seri", all = TRUE)
  sr[is.na(p_egim), p_egim := 1]
  sr[, p_seri := pmin(1, 2 * pmin(p_egim, p_kir))]
  sr[, yol := fifelse(p_kir < p_egim, "kirilma", "egim")]
  sr[, yon := fifelse(yol == "kirilma", yon_kir, as.integer(sign(egim)))]
  sr[, p_by := p.adjust(p_seri, method = "BY")]

  # İşaret yılı t
  a <- copy(art); a[, seri := as.character(seri)]
  sr[, t_isaret := NA_integer_]
  for (i in seq_len(nrow(sr))) {
    if (sr$yol[i] == "kirilma") {
      sr$t_isaret[i] <- sr$tau[i]
    } else {
      ai <- a[seri == sr$seri[i] & yil >= H3_TEST_BAS]
      h <- ai[sign(r) == sr$yon[i] & abs(r) > 2, yil]
      sr$t_isaret[i] <- if (length(h)) min(h) else NA_integer_
    }
  }
  ulke_of <- unique(a[, .(seri, ulke)])
  sr <- merge(sr, ulke_of, by = "seri", all.x = TRUE)

  kalici <- function(seri_i, t, yon, k) {
    if (is.na(t) || is.na(yon)) return("yok")
    if (t + k > H3_YIL_SON) return("degerlendirilemez")
    ai <- a[seri == seri_i & yil %in% (t + seq_len(k))]
    if (nrow(ai) < k) return("yok")
    if (all(sign(ai$r) == yon & abs(ai$r) > 2)) "var" else "yok"
  }
  meta <- function(ulke_i, t) {
    if (is.null(olay_dt) || is.na(t)) return(FALSE)
    nrow(olay_dt[ulke == ulke_i & yil %in% (t + (-1L):1L)]) > 0L
  }
  sr[, meta_olay := mapply(meta, ulke, t_isaret)]

  sonuc <- rbindlist(lapply(q_izgara, function(q) rbindlist(lapply(k_izgara, function(k) {
    isaret <- sr[p_by <= q]
    if (nrow(isaret)) {
      isaret[, kal := mapply(kalici, seri, t_isaret, yon, MoreArgs = list(k = k))]
    } else {
      isaret[, kal := character()]
    }
    data.table(
      q = q, k = k, n_seri = nrow(sr),
      n_isaret = nrow(isaret),
      n_kalici = sum(isaret$kal == "var"),
      n_degerlendirilemez = sum(isaret$kal == "degerlendirilemez"),
      n_aday = sum(isaret$kal == "var" & !isaret$meta_olay),   # U8 birincil: raporda "ayrışma adayı" olacak
      n_komp_aday = sum(isaret$kal == "var" & isaret$meta_olay)
    )
  }))))
  list(seri_tablo = sr, izgara = sonuc)
}
