// R/suzgec_yola.cpp
// U-03 + U-10 (A5, B4) + U-11 (-O3 -ffp-contract=off, -march=native YOK) Yol A kesin dilim parçacık süzgeci:
//   - Hörmann (1993) BTRS + küçük Np kesin ters çevirme (BINV) Binom(N, p)
//   - xoshiro256++ PRNG; B4: bit-ayrık 48-bit (tag, stan_id, dal_idx, d_idx, s, y) -> splitmix64 bire-bir
//     karma tohumu -> K <= 48 dal x 200 Stan kimliği x D <= 200 çekiliş x S <= 4095 seri x Y <= 63 yıl
//     uzayında MATEMATİKSEL OLARAK 0 ÇAKIŞMA ve Yol A ağaç paylaşımı ile BİT-BİREBİR EŞİTLİK.
//   - A5: 7b (scripts/07b_iyi_model.R, R/suzgec_iyi_model.cpp) ile birebir aynı kesikli kapsama bileşenleri:
//     le = #{R~ <= R_obs} / P  ve  lt = #{R~ < R_obs} / P;
//     çekiliş ortalamaları Fle >= 0.025 && Flt < 0.975 <-> %95 öngörü aralığında kapsandı.
//   - D-10 B: doğrulama serilerinin (u_i, v_s) eğilim sapmaları R tarafında her çekilişte önselden çekilir,
//     süzgeçte yalnız düzey (mu) süzülür (ön kayıt Bölüm 5.2 lafzıyla birebir).

#include <Rcpp.h>
#include <cstdint>
#include <cmath>
#include <vector>
#include <unordered_set>
using namespace Rcpp;

static inline uint64_t splitmix64_hash(uint64_t x) {
  x += 0x9e3779b97f4a7c15ULL;
  x = (x ^ (x >> 30)) * 0xbf58476d1ce4e5b9ULL;
  x = (x ^ (x >> 27)) * 0x94d049bb133111ebULL;
  return x ^ (x >> 31);
}

static inline uint64_t tohum_karma_u64(uint64_t tag, uint64_t stan_id, uint64_t dal_idx,
                                       uint64_t d_idx, uint64_t s, uint64_t y) {
  // Bit-ayrık paketleme (toplam 48 bit <= 64 bit):
  //   tag:     4 bit  (0..15)
  //   stan_id: 9 bit  (0..511; gerçek 1..200)
  //   dal_idx: 8 bit  (0..255; gerçek 1..48)
  //   d_idx:   9 bit  (0..511; gerçek 1..200)
  //   s:       12 bit (0..4095; gerçek 0..779)
  //   y:       6 bit  (0..63; gerçek 0..20)
  uint64_t key = ((tag & 0xFULL) << 44)
               | ((stan_id & 0x1FFULL) << 35)
               | ((dal_idx & 0xFFULL) << 27)
               | ((d_idx & 0x1FFULL) << 18)
               | ((s & 0xFFFULL) << 6)
               | (y & 0x3FULL);
  return splitmix64_hash(key);
}

struct Xo {
  uint64_t s[4];
  static inline uint64_t sm(uint64_t &x) {
    uint64_t z = (x += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
  }
  explicit Xo(uint64_t seed) {
    uint64_t x = seed;
    for (int i = 0; i < 4; ++i) s[i] = sm(x);
  }
  static inline uint64_t rotl(uint64_t x, int k) { return (x << k) | (x >> (64 - k)); }
  inline uint64_t next() {
    uint64_t r = rotl(s[0] + s[3], 23) + s[0];
    uint64_t t = s[1] << 17;
    s[2] ^= s[0]; s[3] ^= s[1]; s[1] ^= s[2]; s[0] ^= s[3];
    s[2] ^= t; s[3] = rotl(s[3], 45);
    return r;
  }
  inline double u01()  { return (next() >> 11) * 0x1.0p-53; }
  inline double u01o() { return ((next() >> 11) + 0.5) * 0x1.0p-53; }
  bool hs = false; double sp = 0.0;
  inline double rn() {
    if (hs) { hs = false; return sp; }
    double u, v, r2;
    do { u = 2.0 * u01() - 1.0; v = 2.0 * u01() - 1.0; r2 = u * u + v * v; }
    while (r2 >= 1.0 || r2 == 0.0);
    double m = std::sqrt(-2.0 * std::log(r2) / r2);
    sp = v * m; hs = true; return u * m;
  }
  inline double rg(double a) {
    if (a < 1.0) return rg(a + 1.0) * std::pow(u01o(), 1.0 / a);
    double d = a - 1.0 / 3.0, c = 1.0 / std::sqrt(9.0 * d);
    for (;;) {
      double x, v;
      do { x = rn(); v = 1.0 + c * x; } while (v <= 0.0);
      v = v * v * v;
      double u = u01o();
      if (u < 1.0 - 0.0331 * x * x * x * x) return d * v;
      if (std::log(u) < 0.5 * x * x + d * (1.0 - v + std::log(v))) return d * v;
    }
  }
  inline int rb(int n, double p) {
    if (n <= 0 || p <= 0.0) return 0;
    if (p >= 1.0) return n;
    bool fl = p > 0.5;
    double p0 = fl ? 1.0 - p : p, q0 = 1.0 - p0, np = n * p0;
    int k = 0;
    if (np < 10.0) {
      double s = p0 / q0, a = (n + 1) * s, r = std::pow(q0, n), u = u01();
      while (u > r && k < n) { u -= r; ++k; r *= (a / k - s); }
    } else {
      double spq = std::sqrt(np * q0);
      double b = 1.15 + 2.53 * spq;
      double a = -0.0873 + 0.0248 * b + 0.01 * p0;
      double c = np + 0.5;
      double vr = 0.92 - 4.2 / b;
      double urvr = 0.86 * vr;
      bool is = false; double al = 0, lpq = 0, h = 0; int m = 0;
      for (;;) {
        double v = u01();
        if (v <= urvr) {
          double u = v / vr - 0.43;
          k = (int)std::floor((2.0 * a / (0.5 - std::fabs(u)) + b) * u + c);
          break;
        }
        double u;
        if (v >= vr) {
          u = u01() - 0.5;
        } else {
          u = v / vr - 0.93;
          u = (u < 0 ? -0.5 : 0.5) - u;
          v = u01() * vr;
        }
        double us = 0.5 - std::fabs(u);
        k = (int)std::floor((2.0 * a / us + b) * u + c);
        if (k < 0 || k > n) continue;
        if (!is) {
          al = (2.83 + 5.1 / b) * spq;
          lpq = std::log(p0 / q0);
          m = (int)std::floor((n + 1) * p0);
          h = std::lgamma(m + 1.0) + std::lgamma(n - m + 1.0);
          is = true;
        }
        v = v * al / (a / (us * us) + b);
        if (std::log(v) <= h - std::lgamma(k + 1.0) - std::lgamma(n - k + 1.0) + (k - m) * lpq) break;
      }
    }
    return fl ? n - k : k;
  }
};

static inline double l1e(double x) {
  return x > 0.0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x));
}

// [[Rcpp::export]]
List suzgec_yola_dilim(IntegerVector s_idx, IntegerVector ilk0,
                       int y_bas, int y_son, int test0,
                       IntegerMatrix Nm, IntegerMatrix Rm, IntegerMatrix Om,
                       NumericVector m, NumericVector tau, NumericVector ds,
                       NumericVector se, NumericVector sp, NumericVector nu,
                       NumericMatrix mu_in, int P,
                       int stan_id, int dal_idx, int d_idx) {
  if (stan_id < 0 || stan_id > 511) Rcpp::stop("stan_id aralık dışı [0, 511]");
  if (dal_idx < 0 || dal_idx > 255) Rcpp::stop("dal_idx aralık dışı [0, 255]");
  if (d_idx   < 0 || d_idx   > 511) Rcpp::stop("d_idx aralık dışı [0, 511]");
  if (y_bas   < 0 || y_son   > 63)  Rcpp::stop("y aralığı [0, 63] dışında");

  const int nS = s_idx.size();
  const int nY = y_son - y_bas + 1;
  NumericMatrix top(nS, nY), top2(nS, nY), le_mat(nS, nY), lt_mat(nS, nY), mu_out(nS, P);
  std::vector<double> mu(P), mu_y(P), th(P), w(P), cw(P);

  for (int ii = 0; ii < nS; ++ii) {
    const int s = s_idx[ii];
    if (s < 0 || s > 4095) Rcpp::stop("s aralık dışı [0, 4095]");
    const double half_nu = 0.5 * nu[s], ih = 1.0 / half_nu;
    const double ms = m[s], taus = tau[s], dss = ds[s], ses = se[s], sps = sp[s];
    if (y_bas > ilk0[s]) {
      for (int k = 0; k < P; ++k) mu[k] = mu_in(ii, k);
    }
    for (int y = y_bas; y <= y_son; ++y) {
      if (y < ilk0[s]) continue;
      Xo rng(tohum_karma_u64(1ULL,
                             static_cast<uint64_t>(stan_id),
                             static_cast<uint64_t>(dal_idx),
                             static_cast<uint64_t>(d_idx),
                             static_cast<uint64_t>(s),
                             static_cast<uint64_t>(y)));
      if (y == ilk0[s]) {
        for (int k = 0; k < P; ++k) mu[k] = ms + taus * rng.rn();
      } else {
        for (int k = 0; k < P; ++k) mu[k] += dss + ses * rng.rn();
      }
      for (int k = 0; k < P; ++k) {
        th[k] = mu[k] + sps * rng.rn() / std::sqrt(rng.rg(half_nu) * ih);
      }
      const int N = Nm(s, y);
      const int R_obs = Rm(s, y);
      if (y >= test0) {
        double a = 0.0, b = 0.0, c_le = 0.0, c_lt = 0.0;
        for (int k = 0; k < P; ++k) {
          double p = 1.0 / (1.0 + std::exp(-th[k]));
          int r = rng.rb(N, p);
          double yt = std::log((r + 0.5) / (N - r + 0.5));
          a += yt;
          b += yt * yt;
          if (r <= R_obs) c_le += 1.0;
          if (r <  R_obs) c_lt += 1.0;
        }
        top(ii, y - y_bas)    = a / P;
        top2(ii, y - y_bas)   = b / P;
        le_mat(ii, y - y_bas) = c_le / P;
        lt_mat(ii, y - y_bas) = c_lt / P;
      }
      if (Om(s, y) == 1) {
        double R_ = static_cast<double>(R_obs);
        double mx = R_NegInf;
        for (int k = 0; k < P; ++k) {
          w[k] = R_ * th[k] - N * l1e(th[k]);
          if (w[k] > mx) mx = w[k];
        }
        double tot = 0.0;
        if (!std::isfinite(mx)) {
          for (int k = 0; k < P; ++k) w[k] = 1.0;
          tot = P;
        } else {
          for (int k = 0; k < P; ++k) { w[k] = std::exp(w[k] - mx); tot += w[k]; }
        }
        double it = 1.0 / tot, c = 0.0;
        for (int k = 0; k < P; ++k) { c += w[k] * it; cw[k] = c; }
        cw[P - 1] = 1.0;
        double u0 = rng.u01() / P, iP = 1.0 / P;
        int j = 0;
        for (int k = 0; k < P; ++k) {
          double u = u0 + k * iP;
          while (j < P - 1 && cw[j] < u) ++j;
          mu_y[k] = mu[j];
        }
        mu.swap(mu_y);
      }
    }
    for (int k = 0; k < P; ++k) mu_out(ii, k) = mu[k];
  }

  return List::create(
    Named("top")  = top,
    Named("top2") = top2,
    Named("le")   = le_mat,
    Named("lt")   = lt_mat,
    Named("mu")   = mu_out
  );
}

// B4 / N-02 Koşul 7 doğrulama yardımcısı: verilen boyut aralığında tohum çakışması sayar
// [[Rcpp::export]]
List tohum_cakisma_testi(int n_stan, int n_dal, int n_d, int n_s, int n_y) {
  if (n_stan > 511 || n_dal > 255 || n_d > 511 || n_s > 4096 || n_y > 64) {
    Rcpp::stop("Bit paketleme sınırları aşıldı!");
  }
  const uint64_t toplam = static_cast<uint64_t>(n_stan) * n_dal * n_d * n_s * n_y;
  std::unordered_set<uint64_t> gorulen;
  gorulen.reserve(static_cast<size_t>(std::min<uint64_t>(toplam, 2000000ULL)));
  uint64_t cakisma = 0;
  for (int sid = 1; sid <= n_stan; ++sid) {
    for (int dal = 1; dal <= n_dal; ++dal) {
      for (int d = 1; d <= n_d; ++d) {
        for (int s = 0; s < n_s; ++s) {
          for (int y = 0; y < n_y; ++y) {
            uint64_t h = tohum_karma_u64(1ULL, sid, dal, d, s, y);
            if (!gorulen.insert(h).second) ++cakisma;
          }
        }
      }
    }
  }
  return List::create(
    Named("toplam")   = static_cast<double>(toplam),
    Named("benzersiz") = static_cast<double>(gorulen.size()),
    Named("cakisma")  = static_cast<double>(cakisma)
  );
}
