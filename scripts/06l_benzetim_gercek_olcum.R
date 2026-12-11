# 06l_benzetim_gercek_olcum.R
# Sıfır-slop yerel ölçüm (kullanıcının onayı "tamam yap", 11.12.2026):
#   1) Kendi dondurulmus_sonsal.rds + keşif 2015–2016 verimizde 50 vs 100 vs 200 çekiliş farkı.
#   2) 15 ülkeli 1 yapay tekrarda (24 müdahale hücresi) Yol A (kesin ağaç + seri tekilleştirme)
#      vs saf 24-hücre koşusu: GERÇEK hızlanma çarpanı ve bit-birebir eşitlik testi.
#   3) 15 ve 30 ülkeli gerçek boyutlu yapay panellerde her istatistik testinin GERÇEK süresi:
#      H1 Sun-Abraham (fixest + clubSandwich CR2), TWFE, did::att_gt (CS), H2 (fixest + CR2),
#      H_A Panel Chow (fixest + CR2), H3 küresel binom GLMM (glmmTMB tam + boş LRT).
# Doğrulama verisine ve 2017–2025 gerçek verisine HİÇ dokunulmaz (K1 tam).

set.seed(20261221)
suppressMessages({
  library(data.table); library(digest); library(Rcpp); library(parallel)
  library(fixest); library(clubSandwich); library(did); library(glmmTMB)
})
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cik <- file.path(kok, "output", "06h_hiz_olcumu")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
sourceCpp(file.path(kok, "R", "suzgec_hizli2.cpp"))

# ================================================================================================
# ÖLÇÜM 1: Kendi dondurulmus_sonsal.rds + keşif 2015–2016 verisinde 50 vs 100 vs 200 çekiliş
# ================================================================================================
cat("=== ÖLÇÜM 1: Gerçek E1 sonsalında (keşif 2015–2016, 766 hücre) 50 vs 100 vs 200 çekiliş ===\n")
source(file.path(kok, "R", "veri_kesif.R"))
v <- hazirla_kesif(kok)
ds_ <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))
dr <- ds_$cekilisler
YIL <- v$EGITIM_BAS:v$DILIM_SON; S <- nrow(v$seri)
mat <- function(col) { m <- dcast(v$izgara, s ~ yil, value.var = col)[order(s)]; as.matrix(m[, -1]) }
Nm <- mat("N"); Rm <- mat("R"); Om <- mat("gozlendi") * 1L
Nm[is.na(Nm)] <- 1; Rm[is.na(Rm)] <- 0; Om[is.na(Om)] <- 0L
gs <- v$seri$g; is_ <- v$seri$i
ilk0 <- v$seri$ilk_yil - min(YIL); test0 <- match(2015L, YIL) - 1L

set.seed(20261218)
cek200 <- sort(sample(nrow(dr), 200))
tek_e1 <- function(k) {
  d <- setNames(as.numeric(dr[k, ]), colnames(dr))
  cl <- function(nm, idx) unname(d[paste0(nm, "[", idx, "]")])
  dsr <- cl("delta_g", gs) + unname(d["s_u"]) * cl("u_raw", is_) + unname(d["s_v"]) * cl("v_raw", seq_len(S))
  suzgec_hizli2(ilk0, test0, Nm, Rm, Om,
                cl("m_g", gs), cl("tau_g", gs), dsr, cl("sigma_eta", gs), cl("sigma_eps", gs), cl("nu", gs),
                1000L, 20261218 + k)
}
t0 <- Sys.time()
son200 <- mclapply(cek200, tek_e1, mc.cores = 4)
cat(sprintf("200 çekiliş (388 seri, 2005–2016, 4 çekirdek): %.1f sn\n", as.numeric(difftime(Sys.time(), t0, units = "secs"))))

hesapla_z <- function(idx_sub) {
  sub <- son200[idx_sub]
  E <- Reduce(`+`, lapply(sub, `[[`, "top")) / length(sub)
  E2 <- Reduce(`+`, lapply(sub, `[[`, "top2")) / length(sub)
  tj <- which(YIL %in% 2015:2016)
  h <- rbindlist(lapply(tj, function(j) data.table(s = v$seri$s, yil = YIL[j], E = E[, j],
                                                   SD = sqrt(pmax(E2[, j] - E[, j]^2, 0)), ok = Om[, j] == 1L)))
  h <- h[ok == TRUE]
  h <- merge(h, v$izgara[, .(s, yil, N, R)], by = c("s", "yil"))
  h[, y := log((R + 0.5) / (N - R + 0.5))]
  h[, z := (y - E) / SD]
  h[, z2 := z^2]
  h[order(s, yil)]
}
z200 <- hesapla_z(1:200)
# 50 ve 100 çekilişi 5 farklı rastgele alt küme ile dene (tek şansa bağlı kalmasın)
set.seed(20261221)
cek_kars <- rbindlist(lapply(c(50L, 100L), function(D) {
  rbindlist(lapply(1:5, function(b) {
    zd <- hesapla_z(sample(200L, D))
    data.table(
      D = D, deneme = b,
      ort_z2_D = round(mean(zd$z2), 5),
      ort_z2_200 = round(mean(z200$z2), 5),
      fark_ort_z2 = round(mean(zd$z2) - mean(z200$z2), 5),
      kor_z = round(cor(zd$z, z200$z), 6),
      kor_z2 = round(cor(zd$z2, z200$z2), 6),
      medyan_SD_orani = round(median(zd$SD / z200$SD), 5),
      p95_abs_SD_fark_pct = round(100 * quantile(abs(zd$SD / z200$SD - 1), 0.95), 2)
    )
  }))
}))
print(cek_kars)
cat("\nÖzet (5 alt küme ortalaması / en büyük mutlak fark):\n")
print(cek_kars[, .(ort_fark_z2 = round(mean(fark_ort_z2), 5),
                   en_buyuk_abs_fark_z2 = round(max(abs(fark_ort_z2)), 5),
                   ort_kor_z2 = round(mean(kor_z2), 6),
                   ort_p95_SD_fark_pct = round(mean(p95_abs_SD_fark_pct), 2)), by = D])
fwrite(cek_kars, file.path(cik, "09_cekilis_50_100_200_farki.csv"))

# ================================================================================================
# ÖLÇÜM 2: Yol A (kesin ağaç + seri tekilleştirme) vs Saf 24 hücre (15 ülke, 2005–2025)
# ================================================================================================
cat("\n=== ÖLÇÜM 2: Yol A vs Saf 24 hücre (15 ülke, 2005–2025; bit-birebir eşitlik + hızlanma) ===\n")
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
      // Her (s, y) kendi kesin tohumunu alır -> ağaç paylaşımı ile saf koşu BİT-BİREBİR AYNI!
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

# 15 ülke × 26 grup = 390 seri, 21 yıl (2005–2025), 6 H1 grubu (g in 10:15)
set.seed(20261222)
I15 <- 15L; G26 <- 26L; S15 <- I15 * G26; nY <- 21L
g_of <- rep(1:G26, each = I15)
ilk15 <- ifelse(g_of <= 3L, 7L, 0L)
Nm15 <- matrix(pmin(pmax(round(exp(rnorm(S15 * nY, log(250), 1.0))), 5L), 20000L), S15, nY)
m15 <- rnorm(S15, -1.5, 1.2); tau15 <- runif(S15, 0.4, 1.2); ds15 <- rnorm(S15, 0.02, 0.06)
se15 <- runif(S15, 0.08, 0.35); sp15 <- runif(S15, 0.03, 0.25); nu15 <- runif(S15, 4, 25)
Rm15 <- matrix(0, S15, nY); Om15 <- matrix(1L, S15, nY)
for (s in seq_len(S15)) {
  mu <- m15[s]
  for (j in (ilk15[s]+1L):nY) {
    if (j > ilk15[s]+1L) mu <- mu + ds15[s] + rnorm(1, 0, se15[s])
    Rm15[s, j] <- rbinom(1, Nm15[s, j], plogis(mu + sp15[s] * rt(1, nu15[s])))
  }
}
h1_s <- which(g_of %in% c(10L, 12L, 15L, 16L, 19L, 20L)) - 1L  # 6 H1 müdahale grubu (0-indeksli)
non_h1_s <- setdiff(0:(S15 - 1L), h1_s)                         # 20 kontrol/diğer grup
all_s <- 0:(S15 - 1L); empty_mu <- matrix(0, S15, 1000L)

# 1 çekilişle Saf 24 hücre vs Yol A karşılaştır (birebir aynı tohum 999999)
t_saf <- system.time({
  saf_res <- lapply(1:24, function(c_id)
    suzgec_dilim(all_s, ilk15, 0L, 20L, 10L, Nm15, Rm15, Om15, m15, tau15, ds15, se15, sp15, nu15, empty_mu, 1000L, 999999))
})["elapsed"]

t_yola <- system.time({
  # 2005–2014: 1 kez (y = 0..9)
  p14 <- suzgec_dilim(all_s, ilk15, 0L, 9L, 10L, Nm15, Rm15, Om15, m15, tau15, ds15, se15, sp15, nu15, empty_mu, 1000L, 999999)
  # 2015–2018: 2 kez (Kompozisyon yok/var; y = 10..13)
  p18 <- lapply(1:2, function(k)
    suzgec_dilim(all_s, ilk15, 10L, 13L, 10L, Nm15, Rm15, Om15, m15, tau15, ds15, se15, sp15, nu15, p14$mu, 1000L, 999999))
  # 2019–2025 (y = 14..20): 20 kontrol grubu için 4 kez (Komp x COVID), 6 H1 grubu için 20 kez
  p25_ctrl <- lapply(1:4, function(k) {
    mu0 <- p18[[((k - 1L) %% 2L) + 1L]]$mu[non_h1_s + 1L, , drop = FALSE]
    suzgec_dilim(non_h1_s, ilk15, 14L, 20L, 10L, Nm15, Rm15, Om15, m15, tau15, ds15, se15, sp15, nu15, mu0, 1000L, 999999)
  })
  p25_h1 <- lapply(1:20, function(k) {
    mu0 <- p18[[((k - 1L) %% 2L) + 1L]]$mu[h1_s + 1L, , drop = FALSE]
    suzgec_dilim(h1_s, ilk15, 14L, 20L, 10L, Nm15, Rm15, Om15, m15, tau15, ds15, se15, sp15, nu15, mu0, 1000L, 999999)
  })
})["elapsed"]

# Bit-birebir eşitlik kontrolü (hücre 1'in 2015–2025 E ve E2 matrisi)
E_saf <- saf_res[[1]]$top[, 11:21]
E_yola <- matrix(0, S15, 11)
E_yola[, 1:4] <- p18[[1]]$top
E_yola[non_h1_s + 1L, 5:11] <- p25_ctrl[[1]]$top
E_yola[h1_s + 1L, 5:11] <- p25_h1[[1]]$top
max_bit_fark <- max(abs(E_saf - E_yola))
cat(sprintf("Saf 24 hücre (1 çekiliş): %.3f sn | Yol A (1 çekiliş): %.3f sn | GERÇEK hızlanma: %.2fx\n",
            t_saf, t_yola, t_saf / t_yola))
cat(sprintf("Saf vs Yol A en büyük mutlak fark (4.290 hücre): %.3e (0 ise bit-birebir eşit!)\n", max_bit_fark))
stopifnot(max_bit_fark == 0)

# ================================================================================================
# ÖLÇÜM 3: Gerçek boyutlu yapay panellerde TÜM İSTATİSTİK TESTLERİNİN gerçek süreleri (15 & 30 ülke)
# ================================================================================================
cat("\n=== ÖLÇÜM 3: Tüm istatistik testlerinin GERÇEK süreleri (15 ve 30 ülke) ===\n")
test_olcum <- function(I_ULKE) {
  set.seed(20261223 + I_ULKE)
  # 2015–2025 test paneli (11 yıl × 26 grup × I_ULKE) + 2005–2025 H3 paneli (21 yıl × 23 grup × I_ULKE)
  dt <- CJ(iso3 = sprintf("U%02d", 1:I_ULKE), g = 1:26, yil = 2005:2025)
  dt <- dt[!(g <= 3 & yil < 2012)]
  dt[, seri := paste0(iso3, "_", g)]
  dt[, ulke_yil := paste0(iso3, "_", yil)]
  dt[, N := pmin(pmax(round(exp(rnorm(.N, log(250), 1.0))), 10L), 10000L)]
  dt[, R := rbinom(.N, N, plogis(rnorm(.N, -1.5, 1.0)))]
  dt[, y_logit := log((R + 0.5) / (N - R + 0.5))]
  dt[, w_logit := 1 / (1 / (R + 0.5) + 1 / (N - R + 0.5))]
  dt[, z2 := rchisq(.N, 1)]
  dt[, logN := log(N)]
  dt[, hastane := as.integer(g %in% c(1:9, 12, 15:24))]
  # H1 birincil alt küme (2015–2025): 6 müdahale (3 kohort 2019, 3 kohort 2020) + 8 kontrol = 14 grup
  h1 <- dt[yil >= 2015 & g %in% c(10, 12, 15, 16, 19, 20, 5, 6, 8, 9, 11, 14, 18, 24)]
  h1[, kohort := fifelse(g %in% c(12, 16, 20), 2019L, fifelse(g %in% c(10, 15, 19), 2020L, 10000L))]
  h1[, mud := as.integer(kohort < 10000 & yil >= kohort)]
  h1[, h_cov := hastane * as.integer(yil %in% 2020:2021)]
  h1[, id_num := as.integer(factor(seri))]
  h1[, g_cs := fifelse(kohort == 10000L, 0L, kohort)]

  # H2 panel (2015–2025, tüm 26 grup)
  h2 <- dt[yil >= 2015]
  exc <- data.table(iso3 = sprintf("U%02d", 1:I_ULKE), e20 = runif(I_ULKE, 5, 25), e21 = runif(I_ULKE, 5, 25), e22 = runif(I_ULKE, 2, 15))
  h2 <- merge(h2, exc, by = "iso3")
  h2[, yog := fifelse(yil == 2020, e20, fifelse(yil == 2021, e21, 0))]
  h2[, yog22 := fifelse(yil == 2022, e22, 0)]

  # H_A panel (2015–2025)
  ha <- dt[yil >= 2015][, post19 := as.integer(yil >= 2019)]

  # H3 panel (2005–2025, Acinetobacter hariç 23 grup)
  h3 <- dt[g >= 4]
  h3[, t_test := pmax(yil - 2016L, 0L)]
  h3[, gy := factor(paste0(g, "_", yil))]
  h3[, obs := factor(seq_len(.N))]

  ol <- function(ad, expr) {
    t1 <- Sys.time()
    durum <- "OK"
    tryCatch(force(expr), error = function(e) { durum <<- paste("HATA:", conditionMessage(e)) })
    sn <- as.numeric(difftime(Sys.time(), t1, units = "secs"))
    data.table(ulke = I_ULKE, test = ad, sure_sn = round(sn, 4), durum = durum)
  }

  rbind(
    ol("H1_feols_sunab", { f_h1 <<- feols(z2 ~ sunab(kohort, yil) + h_cov + logN | seri + ulke_yil, data = h1) }),
    ol("H1_clubSandwich_CR2_on_fixest", { V <- vcovCR(f_h1, cluster = h1$iso3, type = "CR2"); ct <- coef_test(f_h1, vcov = V, test = "Satterthwaite") }),
    ol("H1_TWFE_feols", { f_tw <- feols(z2 ~ mud + h_cov + logN | seri + ulke_yil, data = h1) }),
    ol("H1_CS_did_att_gt", { cs <- suppressWarnings(att_gt(yname = "z2", tname = "yil", idname = "id_num", gname = "g_cs",
                                                           xformla = ~ logN, data = as.data.frame(h1), control_group = "nevertreated",
                                                           bstrap = FALSE, cband = FALSE, print_details = FALSE)) }),
    ol("H2_feols_z2", { f_h2 <<- feols(z2 ~ yog + yog22 + logN | seri + yil, data = h2) }),
    ol("H2_clubSandwich_CR2_on_fixest", { V2 <- vcovCR(f_h2, cluster = h2$iso3, type = "CR2"); ct2 <- coef_test(f_h2, vcov = V2, test = "Satterthwaite") }),
    ol("HA_feols_Chow_CR2", { f_ha <- feols(z2 ~ post19 | seri, data = ha); Vha <- vcovCR(f_ha, cluster = ha$iso3, type = "CR2") }),
    ol("H3_glmmTMB_bos_LRT0", { m0 <- glmmTMB(cbind(R, N - R) ~ gy + (1 | seri) + (1 | obs), family = binomial, data = h3) }),
    ol("H3_glmmTMB_tam_LRT1", { m1 <- glmmTMB(cbind(R, N - R) ~ gy + (1 + t_test || seri) + (1 | obs), family = binomial, data = h3) })
  )
}

t_res <- rbind(test_olcum(15L), test_olcum(30L))
print(t_res)
fwrite(t_res, file.path(cik, "09_test_gercek_sureleri.csv"))

# 96.000 tekrar için GERÇEK ölçülmüş toplam saat hesabı (Yol A + gerçek test süreleri)
yola_15_50 <- t_yola * 50 # 15 ülke 24 hücre birlikte (50 çekiliş) -> hücre başına / 24
cat(sprintf("\n--- GERÇEK ÖLÇÜLMÜŞ TOPLAM YÜK HESABI (M3 çekirdek-saat) ---\n"))
cat(sprintf("Yol A süzgeç (15 ülke, 24 hücre birlikte, 50 çekiliş): %.1f sn -> 1.000 tekrar × 2 aşırı yayılım = %.1f M3 çek.-sa\n",
            yola_15_50, yola_15_50 * 2000 / 3600))
cat(sprintf("Yol A süzgeç (15 + 30 ülke birlikte, 30 ülke ≈ 2,1x): toplam ~%.0f M3 çek.-sa\n",
            (yola_15_50 * 2000 / 3600) * 3.1))
for (u in c(15L, 30L)) {
  sub <- t_res[ulke == u & durum == "OK"]
  h12 <- sum(sub[grepl("^H1|^H2|^HA", test), sure_sn])
  h3t <- sum(sub[grepl("^H3", test), sure_sn])
  cat(sprintf("Test süreleri (%d ülke, 1 tekrar): H1+H2+HA+CS = %.3f sn (48.000 tekrar = %.1f çek.-sa) | H3 glmmTMB (LRT0+1) = %.3f sn (48.000 tekrar = %.1f çek.-sa)\n",
              u, h12, h12 * 48000 / 3600, h3t, h3t * 48000 / 3600))
}
