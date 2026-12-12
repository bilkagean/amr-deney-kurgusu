# cloud/modal_pilot.R
# Modal uzerinde 15 ve 30 ulkeli 100% YAPAY VERI hiz/RAM/maliyet pilot olcumu.
# Hicbir gercek ATLAS/GLASS verisi okunmaz (K1 korlugu tam).
# Kullanim: Rscript /app/modal_pilot.R 15   (veya 30)

args <- commandArgs(trailingOnly = TRUE)
I_ULKE <- if (length(args) >= 1L) as.integer(args[1]) else 15L
stopifnot(I_ULKE %in% c(15L, 30L))

suppressMessages({
  library(data.table)
  library(Rcpp)
  library(fixest)
  library(clubSandwich)
  library(did)
  library(parallel)
})

setDTthreads(1L)
setFixest_nthreads(1L)

# --- Sistem bilgisi ---
cpu_model <- tryCatch({
  x <- grep("^model name", readLines("/proc/cpuinfo", warn = FALSE), value = TRUE)
  if (length(x) > 0) trimws(sub("^[^:]+:\\s*", "", x[1])) else "unknown"
}, error = function(e) "unknown")

nproc_val <- tryCatch(as.integer(system("nproc", intern = TRUE)), error = function(e) NA_integer_)

get_peak_rss_mb <- function() {
  tryCatch({
    x <- grep("^VmHWM:", readLines("/proc/self/status", warn = FALSE), value = TRUE)
    if (length(x) > 0) as.numeric(gsub("[^0-9]", "", x[1])) / 1024 else NA_real_
  }, error = function(e) NA_real_)
}

# --- 1. Yol A C++ suzgec (scripts/06m_tamamlayici_olcum.R ile birebir ayni) ---
t_cpp0 <- Sys.time()
Sys.setenv(PKG_CXXFLAGS = "-O3")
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
List suzgec_dilim(IntegerVector s_idx, IntegerVector ilk0, int y_bas, int y_son, int test0,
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
cpp_derleme_sn <- as.numeric(difftime(Sys.time(), t_cpp0, units = "secs"))

# --- 2. Yapay veri uretimi (15 veya 30 ulke) ---
set.seed(20261226L + I_ULKE)
G26 <- 26L; S_N <- I_ULKE * G26; nY <- 21L
g_of <- rep(1:G26, each = I_ULKE)
ilk0 <- ifelse(g_of <= 3L, 7L, 0L)
Nm <- matrix(pmin(pmax(round(exp(rnorm(S_N * nY, log(250), 1.0))), 5L), 20000L), S_N, nY)
mv <- rnorm(S_N, -1.5, 1.2); tauv <- runif(S_N, 0.4, 1.2); dsv <- rnorm(S_N, 0.02, 0.06)
sev <- runif(S_N, 0.08, 0.35); spv <- runif(S_N, 0.03, 0.25); nuv <- runif(S_N, 4, 25)
Rm <- matrix(0, S_N, nY); Om <- matrix(1L, S_N, nY)
for (s in seq_len(S_N)) {
  mu <- mv[s]
  for (j in (ilk0[s] + 1L):nY) {
    if (j > ilk0[s] + 1L) mu <- mu + dsv[s] + rnorm(1, 0, sev[s])
    Rm[s, j] <- rbinom(1, Nm[s, j], plogis(mu + spv[s] * rt(1, nuv[s])))
  }
}
h1_s <- which(g_of %in% c(10L, 12L, 15L, 16L, 19L, 20L)) - 1L
non_h1_s <- setdiff(0:(S_N - 1L), h1_s)
all_s <- 0:(S_N - 1L)
empty_mu <- matrix(0, S_N, 1000L)

# Bit-birebir esitlik dogrulamasi (1 cekilis)
saf1 <- suzgec_dilim(all_s, ilk0, 0L, 20L, 10L, Nm, Rm, Om, mv, tauv, dsv, sev, spv, nuv, empty_mu, 1000L, 888888)
yola_tek_cekilis <- function(seed_val) {
  p14 <- suzgec_dilim(all_s, ilk0, 0L, 9L, 10L, Nm, Rm, Om, mv, tauv, dsv, sev, spv, nuv, empty_mu, 1000L, seed_val)
  p18 <- lapply(1:2, function(k)
    suzgec_dilim(all_s, ilk0, 10L, 13L, 10L, Nm, Rm, Om, mv, tauv, dsv, sev, spv, nuv, p14$mu, 1000L, seed_val))
  p25_ctrl <- lapply(1:4, function(k) {
    mu0 <- p18[[((k - 1L) %% 2L) + 1L]]$mu[non_h1_s + 1L, , drop = FALSE]
    suzgec_dilim(non_h1_s, ilk0, 14L, 20L, 10L, Nm, Rm, Om, mv, tauv, dsv, sev, spv, nuv, mu0, 1000L, seed_val)
  })
  p25_h1 <- lapply(1:20, function(k) {
    mu0 <- p18[[((k - 1L) %% 2L) + 1L]]$mu[h1_s + 1L, , drop = FALSE]
    suzgec_dilim(h1_s, ilk0, 14L, 20L, 10L, Nm, Rm, Om, mv, tauv, dsv, sev, spv, nuv, mu0, 1000L, seed_val)
  })
  list(p18 = p18, p25_ctrl = p25_ctrl, p25_h1 = p25_h1)
}
res_chk <- yola_tek_cekilis(888888)
E_chk <- matrix(0, S_N, 11)
E_chk[, 1:4] <- res_chk$p18[[1]]$top
E_chk[non_h1_s + 1L, 5:11] <- res_chk$p25_ctrl[[1]]$top
E_chk[h1_s + 1L, 5:11] <- res_chk$p25_h1[[1]]$top
max_bit_fark <- max(abs(saf1$top[, 11:21] - E_chk))
stopifnot(max_bit_fark == 0)

# --- 3. Panel testleri (06m ile birebir ayni kesin feols + clubSandwich CR2) ---
sunab_acik_hazirla <- function(d, w_col = NULL) {
  d <- copy(d)
  kohs <- sort(unique(d[kohort < 10000L, kohort]))
  sutunlar <- character(); meta <- list()
  for (c_yr in kohs) {
    rel_yillar <- setdiff(sort(unique(d[kohort == c_yr, yil - kohort])), -1L)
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
  yap_w <- function(sec) {
    v <- setNames(numeric(length(tumu)), tumu)
    alt <- meta[sec]
    if (nrow(alt) > 0 && sum(alt$w) > 0) v[alt$nm] <- alt$w / sum(alt$w)
    v
  }
  list(d = d, sutunlar = tumu, kontrastlar = rbind(
    att = yap_w(meta$k >= 0L), k_m4 = yap_w(meta$k == -4L),
    k_m3 = yap_w(meta$k == -3L), k_m2 = yap_w(meta$k == -2L)
  ))
}

panel_bir_tekrar <- function(seed_val) {
  set.seed(seed_val)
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

  h1z <- dt[g %in% c(10, 12, 15, 16, 19, 20, 5, 6, 8, 9, 11, 14, 18, 24)]
  h1z[, kohort := fifelse(g %in% c(12, 16, 20), 2019L, fifelse(g %in% c(10, 15, 19), 2020L, 10000L))]
  h1z[, mud := as.integer(kohort < 10000 & yil >= kohort)]
  h1z[, h_cov := hastane * as.integer(yil %in% 2020:2021)]
  h1z[, id_num := as.integer(factor(seri))]
  h1z[, g_cs := fifelse(kohort == 10000L, 0L, kohort)]
  h1l <- h1z[!(g %in% c(12, 16, 8))]

  exc <- data.table(iso3 = sprintf("U%02d", 1:I_ULKE), e20 = runif(I_ULKE, 5, 25),
                    e21 = runif(I_ULKE, 5, 25), e22 = runif(I_ULKE, 2, 15))
  h2z <- merge(dt, exc, by = "iso3")
  h2z[, yog := fifelse(yil == 2020, e20, fifelse(yil == 2021, e21, 0))]
  h2z[, yog22 := fifelse(yil == 2022, e22, 0)]
  h2l <- h2z[!(g %in% c(12, 16, 8, 25))]

  ha <- copy(dt)
  ha[, post19 := as.integer(yil >= 2019)]
  ha[, post20 := as.integer(yil >= 2020)]

  sa_z <- sunab_acik_hazirla(h1z)
  fml_h1z <- as.formula(paste0("z2 ~ ", paste(sa_z$sutunlar, collapse = " + "), " | seri + ulke_yil"))
  f_h1z <- feols(fml_h1z, data = sa_z$d)
  V_h1z <- vcovCR(f_h1z, cluster = sa_z$d$iso3, type = "CR2")
  lc_h1z <- linear_contrast(f_h1z, vcov = V_h1z, contrasts = sa_z$kontrastlar, test = "Satterthwaite", p_values = TRUE)

  sa_l <- sunab_acik_hazirla(h1l, w_col = "w_logit")
  fml_h1l <- as.formula(paste0("y_logit ~ ", paste(sa_l$sutunlar, collapse = " + "), " | seri + ulke_yil"))
  f_h1l <- feols(fml_h1l, data = sa_l$d, weights = ~w_logit)
  V_h1l <- vcovCR(f_h1l, cluster = sa_l$d$iso3, type = "CR2")
  lc_h1l <- linear_contrast(f_h1l, vcov = V_h1l, contrasts = sa_l$kontrastlar, test = "Satterthwaite", p_values = TRUE)

  ftw_z <- feols(z2 ~ mud + h_cov + logN | seri + ulke_yil, data = h1z)
  ftw_l <- feols(y_logit ~ mud + h_cov + logN | seri + ulke_yil, data = h1l, weights = ~w_logit)
  cs_z <- suppressWarnings(att_gt(yname = "z2", tname = "yil", idname = "id_num", gname = "g_cs",
                                  xformla = ~ logN, data = as.data.frame(h1z), control_group = "nevertreated",
                                  bstrap = FALSE, cband = FALSE, print_details = FALSE))
  cs_l <- suppressWarnings(att_gt(yname = "y_logit", tname = "yil", idname = "id_num", gname = "g_cs",
                                  xformla = ~ logN, data = as.data.frame(h1l), control_group = "nevertreated",
                                  bstrap = FALSE, cband = FALSE, print_details = FALSE))

  f_h2z <- feols(z2 ~ yog + yog22 + logN | seri + yil, data = h2z)
  ct_h2z <- coef_test(f_h2z, vcov = vcovCR(f_h2z, cluster = h2z$iso3, type = "CR2"), test = "Satterthwaite")
  f_h2l <- feols(y_logit ~ yog + yog22 + logN | seri + yil, data = h2l, weights = ~w_logit)
  ct_h2l <- coef_test(f_h2l, vcov = vcovCR(f_h2l, cluster = h2l$iso3, type = "CR2"), test = "Satterthwaite")

  f_ha19 <- feols(z2 ~ post19 | seri, data = ha)
  ct_ha19 <- coef_test(f_ha19, vcov = vcovCR(f_ha19, cluster = ha$iso3, type = "CR2"), test = "Satterthwaite")
  f_ha20 <- feols(z2 ~ post20 | seri, data = ha)
  ct_ha20 <- coef_test(f_ha20, vcov = vcovCR(f_ha20, cluster = ha$iso3, type = "CR2"), test = "Satterthwaite")

  lc_h1z$Est[1] + lc_h1l$Est[1] + ct_h2z$beta[1] + ct_h2l$beta[1] + ct_ha19$beta[1] + ct_ha20$beta[1]
}

# --- 4. OLÇÜM A: Tek is parcaciginda 1 TAM Yol A demeti (50 cekilis + 20 panel tekrari) ---
t1 <- Sys.time()
for (d_idx in 1:50) yola_tek_cekilis(900000 + d_idx)
yola_50_sn <- as.numeric(difftime(Sys.time(), t1, units = "secs"))

t2 <- Sys.time()
s_pan <- 0
for (p_idx in 1:20) s_pan <- s_pan + panel_bir_tekrar(20261230L + I_ULKE * 100L + p_idx)
panel_20_sn <- as.numeric(difftime(Sys.time(), t2, units = "secs"))

demet_tek_sn <- yola_50_sn + panel_20_sn

# --- 5. OLÇÜM B: 1 fiziksel cekirdek (2 vCPU) uzerinde 2 isci paralel verimi ---
# 2 isci x (10 cekilis + 4 panel tekrari) = 2 x 1/5 tam demet
t3 <- Sys.time()
mc_out <- mclapply(1:2, function(w_id) {
  setDTthreads(1L); setFixest_nthreads(1L)
  for (d_idx in 1:10) yola_tek_cekilis(950000 + w_id * 100 + d_idx)
  acc <- 0
  for (p_idx in 1:4) acc <- acc + panel_bir_tekrar(20261300L + I_ULKE * 100L + w_id * 10L + p_idx)
  acc
}, mc.cores = 2L)
paralel_2x_besdebir_sn <- as.numeric(difftime(Sys.time(), t3, units = "secs"))
# 2 paralel isciyle 1 tam demet basina dusen duvar suresi (5 kat / 2 isci = 2.5 kat)
demet_2isci_efektif_sn <- paralel_2x_besdebir_sn * 2.5
ht_verimi <- demet_tek_sn / demet_2isci_efektif_sn

peak_rss_mb <- get_peak_rss_mb()

# Tek satir JSON benzeri CSV cikti (Python tarafinda dogrudan okunur)
out_line <- sprintf(
  "RESULT_CSV|%d|%s|%d|%.2f|%.3e|%.3f|%.3f|%.3f|%.3f|%.3f|%.3f|%.1f",
  I_ULKE, gsub("\\|", " ", cpu_model), nproc_val, cpp_derleme_sn, max_bit_fark,
  yola_50_sn, panel_20_sn, demet_tek_sn, paralel_2x_besdebir_sn,
  demet_2isci_efektif_sn, ht_verimi, peak_rss_mb
)
cat(out_line, "\n")
