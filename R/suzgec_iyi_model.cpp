// suzgec_iyi_model.cpp
// R/suzgec_hizli.cpp ile aynı süzgeç; ek olarak test yıllarında gözlemli hücreler için tahmin dağılımının
// gözleme göre birikimli olasılıkları sayılır (ön kayıt 5.2: %95 tahmin aralığı ỹ'nin %2,5 ve %97,5 nicelikleri):
//   le = #{R~ <= R}, lt = #{R~ < R}  (aynı N'de ampirik logit R'ye göre monoton artan).
//   Çekilişler karıştırılınca F(y) = P(ỹ <= y), F(y-) = P(ỹ < y);
//   y >= q_0,025  <=>  F(y) >= 0,025;   y <= q_0,975  <=>  F(y-) < 0,975.
// Ön kayıt Bölüm 5.2'nin parçacık süzgeci, hızlı C++ sürümü. Algoritma R/suzgec.cpp ile aynı:
//   ilk yıl: mu ~ N(m_g, tau_g); sonraki yıllar: mu <- mu + delta_s + sigma_eta * N(0,1)
//   theta = mu + sigma_eps * t(nu)
//   test yıllarında: R~ ~ Binom(N, logit^-1 theta), y~ = ampirik logit; toplam ve kare toplamı
//   gözlem varsa: log ağırlık = R * theta - N * log(1 + exp(theta))  (binom log olabilirliği, sabit hariç;
//                 en büyük değer çıkarıldığı için R::dbinom ile birebir aynı ağırlıklar)
//                 sistematik yeniden örnekleme (mu)
// Farklar yalnız hesap aracında:
//   - Rastgele sayılar R'nin üreteci yerine std::mt19937_64 ile; tohum açıkça verilir
//     (tohum = ana tohum + çekiliş numarası), böylece paralel çalıştırmada da tekrar üretilebilir.
//   - Student-t: Z / sqrt(G / nu), G ~ Gamma(nu/2, ölçek 2) (ki-kare); binom: std::binomial_distribution.
#include <Rcpp.h>
#include <random>
#include <cmath>
#include <vector>
using namespace Rcpp;

static inline double log1p_exp_(double x) { return x > 0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x)); }

// [[Rcpp::export]]
List suzgec_iyi_model(IntegerVector ilk0, int test0, NumericMatrix Nm, NumericMatrix Rm, IntegerMatrix Om,
                  NumericVector m, NumericVector tau, NumericVector ds, NumericVector se,
                  NumericVector sp, NumericVector nu, int P, double tohum) {
  std::mt19937_64 rng(static_cast<unsigned long long>(tohum));
  std::normal_distribution<double> nrm(0.0, 1.0);
  std::uniform_real_distribution<double> unf(0.0, 1.0);
  const int S = Nm.nrow(), Y = Nm.ncol();
  NumericMatrix top(S, Y), top2(S, Y), le(S, Y), lt(S, Y);
  std::vector<double> mu(P), mu_yeni(P), th(P), w(P), cw(P);
  for (int s = 0; s < S; ++s) {
    std::gamma_distribution<double> kikare(0.5 * nu[s], 2.0);
    const double nu_s = nu[s];
    for (int y = ilk0[s]; y < Y; ++y) {
      if (y == ilk0[s]) {
        for (int k = 0; k < P; ++k) mu[k] = m[s] + tau[s] * nrm(rng);
      } else {
        for (int k = 0; k < P; ++k) mu[k] += ds[s] + se[s] * nrm(rng);
      }
      for (int k = 0; k < P; ++k) th[k] = mu[k] + sp[s] * nrm(rng) / std::sqrt(kikare(rng) / nu_s);
      const int N = static_cast<int>(Nm(s, y));
      if (y >= test0) {
        double a = 0.0, b = 0.0, cl = 0.0, ct = 0.0;
        for (int k = 0; k < P; ++k) {
          const double p = 1.0 / (1.0 + std::exp(-th[k]));
          std::binomial_distribution<int> bin(N, p);
          const double r = bin(rng);
          const double yt = std::log((r + 0.5) / (N - r + 0.5));
          a += yt; b += yt * yt;
          if (Om(s, y) == 1) { if (r <= Rm(s, y)) cl += 1.0; if (r < Rm(s, y)) ct += 1.0; }
        }
        top(s, y) = a / P; top2(s, y) = b / P; le(s, y) = cl / P; lt(s, y) = ct / P;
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
        double c = 0.0;
        for (int k = 0; k < P; ++k) { c += w[k] / toplam; cw[k] = c; }
        cw[P - 1] = 1.0;
        const double u0 = unf(rng) / P;
        int j = 0;
        for (int k = 0; k < P; ++k) {
          const double u = u0 + static_cast<double>(k) / P;
          while (j < P - 1 && cw[j] < u) ++j;
          mu_yeni[k] = mu[j];
        }
        mu.swap(mu_yeni);
      }
    }
  }
  return List::create(Named("top") = top, Named("top2") = top2, Named("le") = le, Named("lt") = lt);
}
