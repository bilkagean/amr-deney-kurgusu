// suzgec_hizli2.cpp
// Uygulama notu U-03: R/suzgec_hizli.cpp ile birebir aynı algoritma ve kesin Binom(N, p) dağılımı;
// yalnız her parçacıkta kurulum tablosu hesaplayan std::binomial_distribution yerine kesin
// Hörmann (1993) BTRS + küçük Np kesin ters çevirme (BINV) ve hızlı xoshiro256++ üreteci kullanılır.
// Açık tohum (tohum = ana tohum + çekiliş no) ile tamamen tekrar üretilebilir ve iş parçacığı güvenlidir.
#include <Rcpp.h>
#include <cstdint>
#include <cmath>
#include <vector>
using namespace Rcpp;

struct Xoshiro256pp {
  uint64_t s[4];
  static inline uint64_t splitmix64(uint64_t &x) {
    uint64_t z = (x += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
  }
  explicit Xoshiro256pp(uint64_t seed) {
    uint64_t x = seed;
    for (int i = 0; i < 4; ++i) s[i] = splitmix64(x);
  }
  static inline uint64_t rotl(const uint64_t x, int k) { return (x << k) | (x >> (64 - k)); }
  inline uint64_t next() {
    const uint64_t result = rotl(s[0] + s[3], 23) + s[0];
    const uint64_t t = s[1] << 17;
    s[2] ^= s[0]; s[3] ^= s[1]; s[1] ^= s[2]; s[0] ^= s[3];
    s[2] ^= t; s[3] = rotl(s[3], 45);
    return result;
  }
  inline double u01() { return (next() >> 11) * 0x1.0p-53; }
  inline double u01_open() { return ((next() >> 11) + 0.5) * 0x1.0p-53; }

  bool has_spare = false;
  double spare = 0.0;
  inline double rnorm() {
    if (has_spare) { has_spare = false; return spare; }
    double u, v, r2;
    do {
      u = 2.0 * u01() - 1.0;
      v = 2.0 * u01() - 1.0;
      r2 = u * u + v * v;
    } while (r2 >= 1.0 || r2 == 0.0);
    double m = std::sqrt(-2.0 * std::log(r2) / r2);
    spare = v * m;
    has_spare = true;
    return u * m;
  }

  // Marsaglia-Tsang (2000) exact Gamma(alpha, scale = 1), alpha > 0
  inline double rgamma_unit(double alpha) {
    if (alpha < 1.0) {
      return rgamma_unit(alpha + 1.0) * std::pow(u01_open(), 1.0 / alpha);
    }
    const double d = alpha - 1.0 / 3.0;
    const double c = 1.0 / std::sqrt(9.0 * d);
    for (;;) {
      double x, v;
      do {
        x = rnorm();
        v = 1.0 + c * x;
      } while (v <= 0.0);
      v = v * v * v;
      const double u = u01_open();
      if (u < 1.0 - 0.0331 * (x * x) * (x * x)) return d * v;
      if (std::log(u) < 0.5 * x * x + d * (1.0 - v + std::log(v))) return d * v;
    }
  }

  // Exact Binomial(n, p): BINV for n*min(p,1-p) < 10, Hörmann (1993) BTRS for >= 10
  inline int rbinom_exact(int n, double p) {
    if (n <= 0 || p <= 0.0) return 0;
    if (p >= 1.0) return n;
    const bool flip = (p > 0.5);
    const double p0 = flip ? (1.0 - p) : p;
    const double q0 = 1.0 - p0;
    const double np = n * p0;
    int k = 0;

    if (np < 10.0) {
      const double s = p0 / q0;
      const double a = (n + 1) * s;
      double r = std::pow(q0, n);
      double u = u01();
      while (u > r && k < n) {
        u -= r;
        ++k;
        r *= (a / k - s);
      }
    } else {
      const double spq = std::sqrt(np * q0);
      const double b = 1.15 + 2.53 * spq;
      const double a = -0.0873 + 0.0248 * b + 0.01 * p0;
      const double c = np + 0.5;
      const double vr = 0.92 - 4.2 / b;
      const double urvr = 0.86 * vr;
      bool init_slow = false;
      double alpha = 0.0, lpq = 0.0, h = 0.0;
      int m = 0;
      for (;;) {
        double v = u01();
        if (v <= urvr) {
          const double u = v / vr - 0.43;
          k = static_cast<int>(std::floor((2.0 * a / (0.5 - std::fabs(u)) + b) * u + c));
          break;
        }
        double u;
        if (v >= vr) {
          u = u01() - 0.5;
        } else {
          u = v / vr - 0.93;
          u = ((u < 0.0) ? -0.5 : 0.5) - u;
          v = u01() * vr;
        }
        const double us = 0.5 - std::fabs(u);
        k = static_cast<int>(std::floor((2.0 * a / us + b) * u + c));
        if (k < 0 || k > n) continue;
        if (!init_slow) {
          alpha = (2.83 + 5.1 / b) * spq;
          lpq = std::log(p0 / q0);
          m = static_cast<int>(std::floor((n + 1) * p0));
          h = std::lgamma(m + 1.0) + std::lgamma(n - m + 1.0);
          init_slow = true;
        }
        v = v * alpha / (a / (us * us) + b);
        if (std::log(v) <= h - std::lgamma(k + 1.0) - std::lgamma(n - k + 1.0) + (k - m) * lpq) {
          break;
        }
      }
    }
    return flip ? (n - k) : k;
  }
};

static inline double log1p_exp_(double x) {
  return x > 0.0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x));
}

// [[Rcpp::export]]
IntegerVector test_rbinom_hizli2(int reps, int n, double p, double tohum) {
  Xoshiro256pp rng(static_cast<uint64_t>(tohum));
  IntegerVector out(reps);
  for (int i = 0; i < reps; ++i) out[i] = rng.rbinom_exact(n, p);
  return out;
}

// [[Rcpp::export]]
List suzgec_hizli2(IntegerVector ilk0, int test0, NumericMatrix Nm, NumericMatrix Rm, IntegerMatrix Om,
                   NumericVector m, NumericVector tau, NumericVector ds, NumericVector se,
                   NumericVector sp, NumericVector nu, int P, double tohum) {
  Xoshiro256pp rng(static_cast<uint64_t>(tohum));
  const int S = Nm.nrow(), Y = Nm.ncol();
  NumericMatrix top(S, Y), top2(S, Y);
  std::vector<double> mu(P), mu_yeni(P), th(P), w(P), cw(P);

  for (int s = 0; s < S; ++s) {
    const double nu_s = nu[s];
    const double half_nu = 0.5 * nu_s;
    const double inv_half_nu = 1.0 / half_nu;
    const double ms = m[s], taus = tau[s], dss = ds[s], ses = se[s], sps = sp[s];

    for (int y = ilk0[s]; y < Y; ++y) {
      if (y == ilk0[s]) {
        for (int k = 0; k < P; ++k) mu[k] = ms + taus * rng.rnorm();
      } else {
        for (int k = 0; k < P; ++k) mu[k] += dss + ses * rng.rnorm();
      }
      for (int k = 0; k < P; ++k) {
        // Student-t(nu): Z / sqrt(Chi2(nu)/nu) = Z / sqrt(Gamma(nu/2, 1) / (nu/2))
        const double g = rng.rgamma_unit(half_nu);
        th[k] = mu[k] + sps * rng.rnorm() / std::sqrt(g * inv_half_nu);
      }
      const int N = static_cast<int>(Nm(s, y));
      if (y >= test0) {
        double a = 0.0, b = 0.0;
        for (int k = 0; k < P; ++k) {
          const double p = 1.0 / (1.0 + std::exp(-th[k]));
          const double r = static_cast<double>(rng.rbinom_exact(N, p));
          const double yt = std::log((r + 0.5) / (N - r + 0.5));
          a += yt; b += yt * yt;
        }
        top(s, y) = a / P;
        top2(s, y) = b / P;
      }
      if (Om(s, y) == 1) {
        const double R_ = Rm(s, y);
        double mx = R_NegInf;
        for (int k = 0; k < P; ++k) {
          w[k] = R_ * th[k] - N * log1p_exp_(th[k]);
          if (w[k] > mx) mx = w[k];
        }
        double toplam = 0.0;
        if (!std::isfinite(mx)) {
          for (int k = 0; k < P; ++k) w[k] = 1.0;
          toplam = P;
        } else {
          for (int k = 0; k < P; ++k) { w[k] = std::exp(w[k] - mx); toplam += w[k]; }
        }
        const double inv_top = 1.0 / toplam;
        double c = 0.0;
        for (int k = 0; k < P; ++k) { c += w[k] * inv_top; cw[k] = c; }
        cw[P - 1] = 1.0;
        const double u0 = rng.u01() / P;
        const double inv_P = 1.0 / P;
        int j = 0;
        for (int k = 0; k < P; ++k) {
          const double u = u0 + k * inv_P;
          while (j < P - 1 && cw[j] < u) ++j;
          mu_yeni[k] = mu[j];
        }
        mu.swap(mu_yeni);
      }
    }
  }
  return List::create(Named("top") = top, Named("top2") = top2);
}
