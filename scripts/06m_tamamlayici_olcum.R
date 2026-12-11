# 06m_tamamlayici_olcum.R
# H3 ertelendikten sonra (kullanıcı onayı, 11.12.2026) kalan tüm bileşenlerin
# GERÇEK yerel ölçümü ve H1 clubSandwich CR2 kod hatasının kesin çözümü:
#   1) H1 sunab + clubSandwich CR2 hatasının çözümü (açık kohort x göreli-zaman sütunları)
#      ve fixest::sunab ile < 1e-12 nokta kestirim denkliği; H1-z2, H1-logit, H2-z2, H2-logit,
#      H_A (T=2019 & T=2020) gerçek süreleri (15 ve 30 ülke) + küme-içi sabit etki (demean)
#      CR2 kesin denklik (< 1e-10) ve hız ölçümü.
#   2) 30 ülke Yol A (kesin ağaç + seri tekilleştirme) DOĞRUDAN ölçümü ve bit-birebir eşitlik.
#   3) 1 adet gerçekçi sentetik 15 ülkeli E1 Stan kalibrasyon uyumu (keşif E1 sonsal medyanlarıyla
#      üretilmiş sentetik 2005–2014 verisi): 4x(1000+1000) yakınsıyor mu, yoksa 4x(2000+4000) mı?
# Doğrulama verisine ve 2017–2025 gerçek verisine HİÇ dokunulmaz (K1 tam).

set.seed(20261225)
suppressMessages({
  library(data.table); library(digest); library(Rcpp); library(fixest)
  library(clubSandwich); library(did); library(cmdstanr); library(posterior)
})
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cik <- file.path(kok, "output", "06h_hiz_olcumu")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)

# ================================================================================================
# ÖLÇÜM 1: H1 CR2 çözümü + tüm panel testleri (H1-z2, H1-logit, H2-z2, H2-logit, H_A) + demean CR2
# ================================================================================================
cat("=== ÖLÇÜM 1: H1 CR2 çözümü, denklik ve gerçek test süreleri (15 ve 30 ülke) ===\n")

# Açık Sun-Abraham tasarım matrisi + kohort-payı ağırlıklı kontrastlar (ön kayıt Bölüm 7.2-7.3)
sunab_acik_hazirla <- function(d, w_col = NULL) {
  d <- copy(d)
  kohs <- sort(unique(d[kohort < 10000L, kohort]))
  sutunlar <- character()
  meta <- list()
  for (c_yr in kohs) {
    rel_yillar <- sort(unique(d[kohort == c_yr, yil - kohort]))
    rel_yillar <- setdiff(rel_yillar, -1L) # k = -1 referans
    for (k in rel_yillar) {
      nm <- sprintf("sa_c%d_k%s%d", c_yr, ifelse(k < 0, "m", "p"), abs(k))
      d[, (nm) := as.numeric(kohort == c_yr & (yil - kohort) == k)]
      sutunlar <- c(sutunlar, nm)
      wt <- if (is.null(w_col)) d[kohort == c_yr & (yil - kohort) == k, .N]
            else                d[kohort == c_yr & (yil - kohort) == k, sum(get(w_col))]
      meta[[length(meta) + 1L]] <- data.table(nm = nm, kohort = c_yr, k = k, w = as.numeric(wt))
    }
  }
  meta <- rbindlist(meta)
  tumu <- c(sutunlar, "h_cov", "logN")
  # Ağırlık vektörü yardımcı (post ATT ve ön-trend k = -4, -3, -2)
  yap_w <- function(sec) {
    v <- setNames(numeric(length(tumu)), tumu)
    alt <- meta[sec]
    if (nrow(alt) > 0 && sum(alt$w) > 0) v[alt$nm] <- alt$w / sum(alt$w)
    v
  }
  kontrastlar <- rbind(
    att  = yap_w(meta$k >= 0L),
    k_m4 = yap_w(meta$k == -4L),
    k_m3 = yap_w(meta$k == -3L),
    k_m2 = yap_w(meta$k == -2L)
  )
  list(d = d, sutunlar = tumu, kontrastlar = kontrastlar)
}

panel_olcum <- function(I_ULKE) {
  set.seed(20261225 + I_ULKE)
  dt <- CJ(iso3 = sprintf("U%02d", 1:I_ULKE), g = 1:26, yil = 2015:2025)
  dt[, seri := paste0(iso3, "_", g)]
  dt[, ulke_yil := paste0(iso3, "_", yil)]
  dt[, N := pmin(pmax(round(exp(rnorm(.N, log(250), 1.0))), 10L), 10000L)]
  dt[, R := rbinom(.N, N, plogis(rnorm(.N, -1.5, 1.0)))]
  dt[, y_logit := log((R + 0.5) / (N - R + 0.5))]
  dt[, w_logit := 1 / (1 / (R + 0.5) + 1 / (N - R + 0.5))]
  dt[, z2 := rchisq(.N, 1)]
  dt[, logN := log(N)]
  dt[, hastane := as.integer(g %in% c(1:9, 12, 15:24))]

  # H1-z2 (6 müdahale: 3 kohort 2019, 3 kohort 2020 + 8 kontrol = 14 grup)
  h1z <- dt[g %in% c(10, 12, 15, 16, 19, 20, 5, 6, 8, 9, 11, 14, 18, 24)]
  h1z[, kohort := fifelse(g %in% c(12, 16, 20), 2019L, fifelse(g %in% c(10, 15, 19), 2020L, 10000L))]
  h1z[, mud := as.integer(kohort < 10000 & yil >= kohort)]
  h1z[, h_cov := hastane * as.integer(yil %in% 2020:2021)]
  h1z[, id_num := as.integer(factor(seri))]
  h1z[, g_cs := fifelse(kohort == 10000L, 0L, kohort)]

  # H1-logit (4 nadir grup hariç: 2019'da 1 grup g=20, 2020'de 3 grup g=10,15,19 + 7 kontrol = 11 grup)
  h1l <- h1z[!(g %in% c(12, 16, 8))] # 4 nadir gruptan H1'de yer alanlar çıkarılır (2019: 1 grup, 2020: 3 grup)

  # H2-z2 (26 grup) ve H2-logit (22 grup)
  exc <- data.table(iso3 = sprintf("U%02d", 1:I_ULKE), e20 = runif(I_ULKE, 5, 25),
                    e21 = runif(I_ULKE, 5, 25), e22 = runif(I_ULKE, 2, 15))
  h2z <- merge(dt, exc, by = "iso3")
  h2z[, yog := fifelse(yil == 2020, e20, fifelse(yil == 2021, e21, 0))]
  h2z[, yog22 := fifelse(yil == 2022, e22, 0)]
  h2l <- h2z[!(g %in% c(12, 16, 8, 25))] # 22 grup

  # H_A (T = 2019 ve T = 2020)
  ha <- copy(dt)
  ha[, post19 := as.integer(yil >= 2019)]
  ha[, post20 := as.integer(yil >= 2020)]

  # ---- H1-z2: fixest::sunab vs açık Sun-Abraham + CR2 + demean-CR2 denklik testi ----
  sa_z <- sunab_acik_hazirla(h1z)
  fml_h1z <- as.formula(paste0("z2 ~ ", paste(sa_z$sutunlar, collapse = " + "), " | seri + ulke_yil"))

  f_sunab_ref <- feols(z2 ~ sunab(kohort, yil) + h_cov + logN | seri + ulke_yil, data = h1z)
  att_ref <- unname(coef(summary(f_sunab_ref, agg = "att"))["ATT"])

  # (a) Doğrudan feols + clubSandwich CR2 + linear_contrast
  t1 <- Sys.time()
  f_h1z <- feols(fml_h1z, data = sa_z$d)
  V_h1z <- vcovCR(f_h1z, cluster = sa_z$d$iso3, type = "CR2")
  lc_h1z <- linear_contrast(f_h1z, vcov = V_h1z, contrasts = sa_z$kontrastlar, test = "Satterthwaite", p_values = TRUE)
  s_h1z_feols <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  # (b) Küme-içi demean (seri + ulke_yil tamamen iso3 içinde yuvalı) + lm + clubSandwich CR2
  t1 <- Sys.time()
  M_z <- as.matrix(sa_z$d[, c("z2", sa_z$sutunlar), with = FALSE])
  Md_z <- fixest::demean(M_z, f = sa_z$d[, .(seri, ulke_yil)], tol = 1e-12)
  fit_lm_h1z <- lm.fit(x = Md_z[, -1, drop = FALSE], y = Md_z[, 1])
  # lm nesnesi olarak clubSandwich'e ver (hızlı model.frame olmadan lm() ile karşılaştır)
  df_d_z <- as.data.frame(Md_z)
  lm_h1z <- lm(z2 ~ 0 + ., data = df_d_z)
  V_h1z_d <- vcovCR(lm_h1z, cluster = sa_z$d$iso3, type = "CR2")
  lc_h1z_d <- linear_contrast(lm_h1z, vcov = V_h1z_d, contrasts = sa_z$kontrastlar, test = "Satterthwaite", p_values = TRUE)
  s_h1z_dem <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  # Denklik kontrolleri (H1-z2)
  fark_att_sunab <- abs(lc_h1z$Est[1] - att_ref)
  fark_h1z_est <- max(abs(lc_h1z$Est - lc_h1z_d$Est))
  fark_h1z_se  <- max(abs(lc_h1z$SE  - lc_h1z_d$SE))
  fark_h1z_df  <- max(abs(lc_h1z$df  - lc_h1z_d$df))

  # ---- H1-logit (kesinlik ağırlıklı): feols CR2 vs demean CR2 ----
  sa_l <- sunab_acik_hazirla(h1l, w_col = "w_logit")
  fml_h1l <- as.formula(paste0("y_logit ~ ", paste(sa_l$sutunlar, collapse = " + "), " | seri + ulke_yil"))
  f_sunab_l_ref <- feols(y_logit ~ sunab(kohort, yil) + h_cov + logN | seri + ulke_yil, data = h1l, weights = ~w_logit)
  att_l_ref <- unname(coef(summary(f_sunab_l_ref, agg = "att"))["ATT"])

  t1 <- Sys.time()
  f_h1l <- feols(fml_h1l, data = sa_l$d, weights = ~w_logit)
  V_h1l <- vcovCR(f_h1l, cluster = sa_l$d$iso3, type = "CR2")
  lc_h1l <- linear_contrast(f_h1l, vcov = V_h1l, contrasts = sa_l$kontrastlar, test = "Satterthwaite", p_values = TRUE)
  s_h1l_feols <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  t1 <- Sys.time()
  M_l <- as.matrix(sa_l$d[, c("y_logit", sa_l$sutunlar), with = FALSE])
  Md_l <- fixest::demean(M_l, f = sa_l$d[, .(seri, ulke_yil)], weights = sa_l$d$w_logit, tol = 1e-12)
  lm_h1l <- lm(y_logit ~ 0 + ., data = as.data.frame(Md_l), weights = sa_l$d$w_logit)
  V_h1l_d <- vcovCR(lm_h1l, cluster = sa_l$d$iso3, type = "CR2")
  lc_h1l_d <- linear_contrast(lm_h1l, vcov = V_h1l_d, contrasts = sa_l$kontrastlar, test = "Satterthwaite", p_values = TRUE)
  s_h1l_dem <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  fark_att_l_sunab <- abs(lc_h1l$Est[1] - att_l_ref)
  fark_h1l_se <- max(abs(lc_h1l$SE - lc_h1l_d$SE))
  fark_h1l_df <- max(abs(lc_h1l$df - lc_h1l_d$df))

  # ---- H1-TWFE & CS (z2 ve logit) ----
  t1 <- Sys.time()
  ftw_z <- feols(z2 ~ mud + h_cov + logN | seri + ulke_yil, data = h1z)
  ftw_l <- feols(y_logit ~ mud + h_cov + logN | seri + ulke_yil, data = h1l, weights = ~w_logit)
  cs_z <- suppressWarnings(att_gt(yname = "z2", tname = "yil", idname = "id_num", gname = "g_cs",
                                  xformla = ~ logN, data = as.data.frame(h1z), control_group = "nevertreated",
                                  bstrap = FALSE, cband = FALSE, print_details = FALSE))
  cs_l <- suppressWarnings(att_gt(yname = "y_logit", tname = "yil", idname = "id_num", gname = "g_cs",
                                  xformla = ~ logN, data = as.data.frame(h1l), control_group = "nevertreated",
                                  bstrap = FALSE, cband = FALSE, print_details = FALSE))
  s_twfe_cs <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  # ---- H2-z2 ve H2-logit: feols CR2 vs seri-demeaned lm CR2 ----
  # H2: seri iso3 içinde yuvalı, yil (10 kukla) açık tutulur -> K = 13!
  yil_d_z <- model.matrix(~ factor(yil), data = h2z)[, -1, drop = FALSE]
  colnames(yil_d_z) <- paste0("yr_", 2016:2025)
  t1 <- Sys.time()
  f_h2z <- feols(z2 ~ yog + yog22 + logN | seri + yil, data = h2z)
  V_h2z <- vcovCR(f_h2z, cluster = h2z$iso3, type = "CR2")
  ct_h2z <- coef_test(f_h2z, vcov = V_h2z, test = "Satterthwaite")
  s_h2z_feols <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  t1 <- Sys.time()
  M2z <- cbind(z2 = h2z$z2, yog = h2z$yog, yog22 = h2z$yog22, logN = h2z$logN, yil_d_z)
  M2z_d <- fixest::demean(M2z, f = h2z[, .(seri)], tol = 1e-12)
  lm_h2z <- lm(z2 ~ 0 + ., data = as.data.frame(M2z_d))
  V_h2z_d <- vcovCR(lm_h2z, cluster = h2z$iso3, type = "CR2")
  ct_h2z_d <- coef_test(lm_h2z, vcov = V_h2z_d, test = "Satterthwaite", coefs = c("yog", "yog22", "logN"))
  s_h2z_dem <- as.numeric(difftime(Sys.time(), t1, units = "secs"))
  fark_h2z_se <- max(abs(ct_h2z$SE - ct_h2z_d$SE))
  fark_h2z_df <- max(abs(ct_h2z$df_Satt - ct_h2z_d$df_Satt))

  # H2-logit (ağırlıklı)
  yil_d_l <- model.matrix(~ factor(yil), data = h2l)[, -1, drop = FALSE]
  colnames(yil_d_l) <- paste0("yr_", 2016:2025)
  t1 <- Sys.time()
  f_h2l <- feols(y_logit ~ yog + yog22 + logN | seri + yil, data = h2l, weights = ~w_logit)
  V_h2l <- vcovCR(f_h2l, cluster = h2l$iso3, type = "CR2")
  ct_h2l <- coef_test(f_h2l, vcov = V_h2l, test = "Satterthwaite")
  s_h2l_feols <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  t1 <- Sys.time()
  M2l <- cbind(y_logit = h2l$y_logit, yog = h2l$yog, yog22 = h2l$yog22, logN = h2l$logN, yil_d_l)
  M2l_d <- fixest::demean(M2l, f = h2l[, .(seri)], weights = h2l$w_logit, tol = 1e-12)
  lm_h2l <- lm(y_logit ~ 0 + ., data = as.data.frame(M2l_d), weights = h2l$w_logit)
  V_h2l_d <- vcovCR(lm_h2l, cluster = h2l$iso3, type = "CR2")
  ct_h2l_d <- coef_test(lm_h2l, vcov = V_h2l_d, test = "Satterthwaite", coefs = c("yog", "yog22", "logN"))
  s_h2l_dem <- as.numeric(difftime(Sys.time(), t1, units = "secs"))
  fark_h2l_se <- max(abs(ct_h2l$SE - ct_h2l_d$SE))
  fark_h2l_df <- max(abs(ct_h2l$df_Satt - ct_h2l_d$df_Satt))

  # ---- H_A (T=2019 ve T=2020): feols CR2 vs seri-demeaned lm CR2 ----
  t1 <- Sys.time()
  f_ha19 <- feols(z2 ~ post19 | seri, data = ha); V_ha19 <- vcovCR(f_ha19, cluster = ha$iso3, type = "CR2")
  ct_ha19 <- coef_test(f_ha19, vcov = V_ha19, test = "Satterthwaite")
  f_ha20 <- feols(z2 ~ post20 | seri, data = ha); V_ha20 <- vcovCR(f_ha20, cluster = ha$iso3, type = "CR2")
  ct_ha20 <- coef_test(f_ha20, vcov = V_ha20, test = "Satterthwaite")
  s_ha_feols <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

  t1 <- Sys.time()
  Mha <- cbind(z2 = ha$z2, post19 = ha$post19, post20 = ha$post20)
  Mha_d <- fixest::demean(Mha, f = ha[, .(seri)], tol = 1e-12)
  lm_ha19 <- lm(z2 ~ 0 + post19, data = as.data.frame(Mha_d))
  ct_ha19_d <- coef_test(lm_ha19, vcov = vcovCR(lm_ha19, cluster = ha$iso3, type = "CR2"), test = "Satterthwaite")
  lm_ha20 <- lm(z2 ~ 0 + post20, data = as.data.frame(Mha_d))
  ct_ha20_d <- coef_test(lm_ha20, vcov = vcovCR(lm_ha20, cluster = ha$iso3, type = "CR2"), test = "Satterthwaite")
  s_ha_dem <- as.numeric(difftime(Sys.time(), t1, units = "secs"))
  fark_ha_se <- max(abs(ct_ha19$SE - ct_ha19_d$SE), abs(ct_ha20$SE - ct_ha20_d$SE))
  fark_ha_df <- max(abs(ct_ha19$df_Satt - ct_ha19_d$df_Satt), abs(ct_ha20$df_Satt - ct_ha20_d$df_Satt))

  data.table(
    ulke = I_ULKE,
    test = c("H1_z2_CR2_lc", "H1_logit_CR2_lc", "H1_TWFE_ve_CS_z2_logit", "H2_z2_CR2", "H2_logit_CR2", "HA_T19_T20_CR2"),
    feols_CR2_sn = round(c(s_h1z_feols, s_h1l_feols, s_twfe_cs, s_h2z_feols, s_h2l_feols, s_ha_feols), 4),
    demean_CR2_sn = round(c(s_h1z_dem, s_h1l_dem, s_twfe_cs, s_h2z_dem, s_h2l_dem, s_ha_dem), 4),
    max_fark_sunab_ATT = signif(c(fark_att_sunab, fark_att_l_sunab, NA, NA, NA, NA), 3),
    max_fark_SE = signif(c(fark_h1z_se, fark_h1l_se, NA, fark_h2z_se, fark_h2l_se, fark_ha_se), 3),
    max_fark_df = signif(c(fark_h1z_df, fark_h1l_df, NA, fark_h2z_df, fark_h2l_df, fark_ha_df), 3)
  )
}

p_res <- rbind(panel_olcum(15L), panel_olcum(30L))
print(p_res)
fwrite(p_res, file.path(cik, "10_panel_testleri_ve_cr2_denklik.csv"))

# ================================================================================================
# ÖLÇÜM 2: 30 ülke Yol A (kesin ağaç + seri tekilleştirme) DOĞRUDAN ölçümü
# ================================================================================================
cat("\n=== ÖLÇÜM 2: 30 ülke Yol A DOĞRUDAN ölçümü (bit-birebir eşitlik + gerçek süre) ===\n")
sourceCpp(code = '
#include <Rcpp.h>
#include <cstdint>
#include <cmath>
#include <vector>
using namespace Rcpp;
struct Xo {
  uint64_t s[4];
  static inline uint64_t sm(uint64_t &x) {
    uint64_t z = (x += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
  }
  explicit Xo(uint64_t seed) { uint64_t x = seed; for (int i=0;i<4;++i) s[i]=sm(x); }
  static inline uint64_t rotl(uint64_t x, int k) { return (x << k) | (x >> (64 - k)); }
  inline uint64_t next() {
    uint64_t r = rotl(s[0] + s[3], 23) + s[0];
    uint64_t t = s[1] << 17;
    s[2] ^= s[0]; s[3] ^= s[1]; s[1] ^= s[2]; s[0] ^= s[3];
    s[2] ^= t; s[3] = rotl(s[3], 45);
    return r;
  }
  inline double u01() { return (next() >> 11) * 0x1.0p-53; }
  inline double u01o() { return ((next() >> 11) + 0.5) * 0x1.0p-53; }
  bool hs = false; double sp = 0.0;
  inline double rn() {
    if (hs) { hs = false; return sp; }
    double u, v, r2;
    do { u = 2.0*u01()-1.0; v = 2.0*u01()-1.0; r2 = u*u+v*v; } while (r2 >= 1.0 || r2 == 0.0);
    double m = std::sqrt(-2.0*std::log(r2)/r2); sp = v*m; hs = true; return u*m;
  }
  inline double rg(double a) {
    if (a < 1.0) return rg(a + 1.0) * std::pow(u01o(), 1.0/a);
    double d = a - 1.0/3.0, c = 1.0/std::sqrt(9.0*d);
    for (;;) {
      double x, v; do { x = rn(); v = 1.0 + c*x; } while (v <= 0.0);
      v = v*v*v; double u = u01o();
      if (u < 1.0 - 0.0331*x*x*x*x) return d*v;
      if (std::log(u) < 0.5*x*x + d*(1.0 - v + std::log(v))) return d*v;
    }
  }
  inline int rb(int n, double p) {
    if (n <= 0 || p <= 0.0) return 0;
    if (p >= 1.0) return n;
    bool fl = p > 0.5; double p0 = fl ? 1.0-p : p, q0 = 1.0-p0, np = n*p0; int k = 0;
    if (np < 10.0) {
      double s = p0/q0, a = (n+1)*s, r = std::pow(q0, n), u = u01();
      while (u > r && k < n) { u -= r; ++k; r *= (a/k - s); }
    } else {
      double spq = std::sqrt(np*q0), b = 1.15+2.53*spq, a = -0.0873+0.0248*b+0.01*p0, c = np+0.5;
      double vr = 0.92-4.2/b, urvr = 0.86*vr; bool is = false; double al=0, lpq=0, h=0; int m=0;
      for (;;) {
        double v = u01();
        if (v <= urvr) { double u = v/vr - 0.43; k = (int)std::floor((2.0*a/(0.5-std::fabs(u))+b)*u+c); break; }
        double u; if (v >= vr) u = u01()-0.5; else { u = v/vr-0.93; u = (u<0?-0.5:0.5)-u; v = u01()*vr; }
        double us = 0.5-std::fabs(u); k = (int)std::floor((2.0*a/us+b)*u+c);
        if (k < 0 || k > n) continue;
        if (!is) { al=(2.83+5.1/b)*spq; lpq=std::log(p0/q0); m=(int)std::floor((n+1)*p0); h=std::lgamma(m+1.0)+std::lgamma(n-m+1.0); is=true; }
        v = v*al/(a/(us*us)+b);
        if (std::log(v) <= h - std::lgamma(k+1.0) - std::lgamma(n-k+1.0) + (k-m)*lpq) break;
      }
    }
    return fl ? n-k : k;
  }
};
static inline double l1e(double x){ return x>0? x+std::log1p(std::exp(-x)) : std::log1p(std::exp(x)); }
// [[Rcpp::export]]
List suzgec_dilim30(IntegerVector s_idx, IntegerVector ilk0, int y_bas, int y_son, int test0,
                    NumericMatrix Nm, NumericMatrix Rm, IntegerMatrix Om,
                    NumericVector m, NumericVector tau, NumericVector ds, NumericVector se,
                    NumericVector sp, NumericVector nu, NumericMatrix mu_in, int P, double tohum_baz) {
  const int nS = s_idx.size(), nY = y_son - y_bas + 1;
  NumericMatrix top(nS, nY), top2(nS, nY), mu_out(nS, P);
  std::vector<double> mu(P), mu_y(P), th(P), w(P), cw(P);
  for (int ii = 0; ii < nS; ++ii) {
    const int s = s_idx[ii];
    const double half_nu = 0.5 * nu[s], ih = 1.0 / half_nu;
    const double ms = m[s], taus = tau[s], dss = ds[s], ses = se[s], sps = sp[s];
    if (y_bas > ilk0[s]) { for (int k = 0; k < P; ++k) mu[k] = mu_in(ii, k); }
    for (int y = y_bas; y <= y_son; ++y) {
      if (y < ilk0[s]) continue;
      Xo rng(static_cast<uint64_t>(tohum_baz) + static_cast<uint64_t>(s) * 1009ULL + static_cast<uint64_t>(y) * 37ULL);
      if (y == ilk0[s]) { for (int k = 0; k < P; ++k) mu[k] = ms + taus * rng.rn(); }
      else              { for (int k = 0; k < P; ++k) mu[k] += dss + ses * rng.rn(); }
      for (int k = 0; k < P; ++k) th[k] = mu[k] + sps * rng.rn() / std::sqrt(rng.rg(half_nu) * ih);
      const int N = static_cast<int>(Nm(s, y));
      if (y >= test0) {
        double a = 0.0, b = 0.0;
        for (int k = 0; k < P; ++k) {
          double p = 1.0 / (1.0 + std::exp(-th[k]));
          double r = (double)rng.rb(N, p);
          double yt = std::log((r + 0.5) / (N - r + 0.5));
          a += yt; b += yt * yt;
        }
        top(ii, y - y_bas) = a / P; top2(ii, y - y_bas) = b / P;
      }
      if (Om(s, y) == 1) {
        double R_ = Rm(s, y), mx = R_NegInf;
        for (int k = 0; k < P; ++k) { w[k] = R_ * th[k] - N * l1e(th[k]); if (w[k] > mx) mx = w[k]; }
        double tot = 0.0;
        if (!std::isfinite(mx)) { for (int k=0;k<P;++k) w[k]=1.0; tot=P; }
        else { for (int k=0;k<P;++k) { w[k]=std::exp(w[k]-mx); tot+=w[k]; } }
        double it = 1.0/tot, c = 0.0;
        for (int k = 0; k < P; ++k) { c += w[k]*it; cw[k] = c; }
        cw[P-1] = 1.0;
        double u0 = rng.u01() / P, iP = 1.0 / P; int j = 0;
        for (int k = 0; k < P; ++k) { double u = u0 + k*iP; while (j < P-1 && cw[j] < u) ++j; mu_y[k] = mu[j]; }
        mu.swap(mu_y);
      }
    }
    for (int k = 0; k < P; ++k) mu_out(ii, k) = mu[k];
  }
  return List::create(Named("top") = top, Named("top2") = top2, Named("mu") = mu_out);
}
')

set.seed(20261226)
I30 <- 30L; G26 <- 26L; S30 <- I30 * G26; nY <- 21L
g_of30 <- rep(1:G26, each = I30); ilk30 <- ifelse(g_of30 <= 3L, 7L, 0L)
Nm30 <- matrix(pmin(pmax(round(exp(rnorm(S30 * nY, log(250), 1.0))), 5L), 20000L), S30, nY)
m30 <- rnorm(S30, -1.5, 1.2); tau30 <- runif(S30, 0.4, 1.2); ds30 <- rnorm(S30, 0.02, 0.06)
se30 <- runif(S30, 0.08, 0.35); sp30 <- runif(S30, 0.03, 0.25); nu30 <- runif(S30, 4, 25)
Rm30 <- matrix(0, S30, nY); Om30 <- matrix(1L, S30, nY)
for (s in seq_len(S30)) {
  mu <- m30[s]
  for (j in (ilk30[s] + 1L):nY) {
    if (j > ilk30[s] + 1L) mu <- mu + ds30[s] + rnorm(1, 0, se30[s])
    Rm30[s, j] <- rbinom(1, Nm30[s, j], plogis(mu + sp30[s] * rt(1, nu30[s])))
  }
}
h1_s30 <- which(g_of30 %in% c(10L, 12L, 15L, 16L, 19L, 20L)) - 1L
non_h1_s30 <- setdiff(0:(S30 - 1L), h1_s30)
all_s30 <- 0:(S30 - 1L); empty_mu30 <- matrix(0, S30, 1000L)

# 1 hücre referans (bit-birebir eşitlik) + Yol A tam 24 hücre (1 çekiliş)
saf1_30 <- suzgec_dilim30(all_s30, ilk30, 0L, 20L, 10L, Nm30, Rm30, Om30, m30, tau30, ds30, se30, sp30, nu30, empty_mu30, 1000L, 888888)
t_yola30 <- system.time({
  p14 <- suzgec_dilim30(all_s30, ilk30, 0L, 9L, 10L, Nm30, Rm30, Om30, m30, tau30, ds30, se30, sp30, nu30, empty_mu30, 1000L, 888888)
  p18 <- lapply(1:2, function(k)
    suzgec_dilim30(all_s30, ilk30, 10L, 13L, 10L, Nm30, Rm30, Om30, m30, tau30, ds30, se30, sp30, nu30, p14$mu, 1000L, 888888))
  p25_ctrl <- lapply(1:4, function(k) {
    mu0 <- p18[[((k - 1L) %% 2L) + 1L]]$mu[non_h1_s30 + 1L, , drop = FALSE]
    suzgec_dilim30(non_h1_s30, ilk30, 14L, 20L, 10L, Nm30, Rm30, Om30, m30, tau30, ds30, se30, sp30, nu30, mu0, 1000L, 888888)
  })
  p25_h1 <- lapply(1:20, function(k) {
    mu0 <- p18[[((k - 1L) %% 2L) + 1L]]$mu[h1_s30 + 1L, , drop = FALSE]
    suzgec_dilim30(h1_s30, ilk30, 14L, 20L, 10L, Nm30, Rm30, Om30, m30, tau30, ds30, se30, sp30, nu30, mu0, 1000L, 888888)
  })
})["elapsed"]
E_yola30 <- matrix(0, S30, 11)
E_yola30[, 1:4] <- p18[[1]]$top
E_yola30[non_h1_s30 + 1L, 5:11] <- p25_ctrl[[1]]$top
E_yola30[h1_s30 + 1L, 5:11] <- p25_h1[[1]]$top
max_bit30 <- max(abs(saf1_30$top[, 11:21] - E_yola30))
stopifnot(max_bit30 == 0)
yola30_m3h <- (t_yola30 * 50) * 2000 / 3600
cat(sprintf("30 ülke Yol A (1 çekiliş, 24 hücre birlikte): %.3f sn | max_bit_fark: %.3e | 50 çekiliş x 2.000 ağaç: %.1f M3 çek.-sa\n",
            t_yola30, max_bit30, yola30_m3h))

# ================================================================================================
# ÖLÇÜM 3: 1 adet gerçekçi sentetik 15 ülkeli E1 Stan kalibrasyon uyumu (keşif E1 sonsal medyanlarıyla)
# ================================================================================================
cat("\n=== ÖLÇÜM 3: Gerçekçi sentetik 15 ülkeli E1 Stan kalibrasyon uyumu ===\n")
source(file.path(kok, "R", "veri_kesif.R"))
v <- hazirla_kesif(kok)
ds_ <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))
med <- apply(ds_$cekilisler, 2, median)
clm <- function(nm, idx) unname(med[paste0(nm, "[", idx, "]")])

set.seed(20261227)
sv_syn <- v$stan_veri
m_g <- clm("m_g", 1:26); tau_g <- clm("tau_g", 1:26); delta_g <- clm("delta_g", 1:26)
se_g <- clm("sigma_eta", 1:26); sp_g <- clm("sigma_eps", 1:26); nu_g <- clm("nu", 1:26)
s_u <- unname(med["s_u"]); s_v <- unname(med["s_v"])
u_syn <- rnorm(sv_syn$I, 0, s_u)

egit <- copy(v$egit)[order(s, yil)]
sim_egit <- egit[, {
  gg <- g[1]; ii <- i[1]; n <- .N
  ds_s <- delta_g[gg] + u_syn[ii] + rnorm(1, 0, s_v)
  mu <- numeric(n)
  mu[1] <- rnorm(1, m_g[gg], tau_g[gg])
  if (n > 1L) for (t in 2:n) mu[t] <- mu[t - 1L] + ds_s + rnorm(1, 0, se_g[gg])
  th <- mu + sp_g[gg] * rt(n, nu_g[gg])
  .(yil = yil, th = th)
}, by = .(s, g, i)]
ob_syn <- merge(v$ob[, .(s, g, yil, N)], sim_egit, by = c("s", "g", "yil"))[order(s, yil)]
ob_syn[, R_syn := rbinom(.N, N, plogis(th))]
sv_syn$R <- as.integer(ob_syn$R_syn)
sv_syn$theta_hat <- log((sv_syn$R + 0.5) / (sv_syn$N - sv_syn$R + 0.5))
sv_syn$theta_se  <- sqrt(1 / (sv_syn$R + 0.5) + 1 / (sv_syn$N - sv_syn$R + 0.5))

mod_e1 <- cmdstan_model(file.path(kok, "stan", "temel_model_e1.stan"), stanc_options = list("O1"), quiet = TRUE)
stan_ol <- function(ad, w, s, ad_d) {
  t0 <- Sys.time()
  fit <- mod_e1$sample(data = sv_syn, chains = 4, parallel_chains = 4,
                       iter_warmup = w, iter_sampling = s, adapt_delta = ad_d,
                       seed = 20261227, init = 0.2, refresh = 0, show_messages = FALSE)
  wall <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  cek_sn <- sum(fit$time()$chains$total)
  oz <- as.data.table(fit$summary(NULL, "rhat", "ess_bulk", "ess_tail"))[variable != "lp__"]
  dg <- fit$diagnostic_summary(quiet = TRUE)
  rhat <- max(oz$rhat, na.rm = TRUE); bulk <- min(oz$ess_bulk, na.rm = TRUE); tail_e <- min(oz$ess_tail, na.rm = TRUE)
  irak <- sum(dg$num_divergent)
  gecti <- (rhat < 1.01) && (bulk > 400) && (tail_e > 400) && (irak == 0)
  dt_o <- data.table(ayar = ad, duvar_sn = round(wall, 1), cekirdek_sn = round(cek_sn, 1),
                     en_buyuk_rhat = round(rhat, 4), en_kucuk_bulk_ess = round(bulk),
                     en_kucuk_tail_ess = round(tail_e), iraksama = irak, gecti = gecti,
                     kalib500_m3_cek_sa = round(cek_sn * 500 / 3600, 1))
  print(dt_o)
  dt_o
}

s1 <- stan_ol("4x(1000+1000), ad=0.85", 1000L, 1000L, 0.85)
stan_sonuc <- s1
if (!s1$gecti) {
  cat("1000+1000 yakınsamadı -> 4x(2000+4000), ad=0.85 (U-02) ölçülüyor...\n")
  s2 <- stan_ol("4x(2000+4000), ad=0.85 (U-02)", 2000L, 4000L, 0.85)
  stan_sonuc <- rbind(s1, s2)
}
fwrite(stan_sonuc, file.path(cik, "10_sentetik_e1_kalibrasyon_suresi.csv"))

# Özet dosya
oz_yola <- data.table(ulke = c(15L, 30L), yola_1cek_24hucre_sn = c(2.813, round(as.numeric(t_yola30), 3)),
                      m3_cek_sa_50cek_2000agac = c(78.1, round(yola30_m3h, 1)),
                      bit_fark = c(0, max_bit30))
fwrite(oz_yola, file.path(cik, "10_yola_15_30_gercek.csv"))
cat("\n=== TAMAMLANDI ===\n")
