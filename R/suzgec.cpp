// suzgec.cpp
// Ön kayıt Bölüm 5.2'nin parçacık süzgeci (bir sonsal çekiliş için), C++ sürümü.
// R sürümüyle (scripts/06h_hiz_olcumu.R, suzgec_tek) aynı algoritma:
//   her seri için, ilk yıldan son yıla:
//     ilk yıl: mu ~ N(m_g, tau_g); sonraki yıllar: mu <- mu + delta_s + sigma_eta * N(0,1)
//     theta = mu + sigma_eps * t(nu)
//     test yıllarında (>= test0): R~ ~ Binom(N, logit^-1 theta); y~ = ampirik logit; toplam ve kare toplamı
//     gözlem varsa: ağırlık = Binom(R | N, logit^-1 theta); sistematik yeniden örnekleme (mu)
// R'nin rastgele sayı üreteci kullanılır (set.seed ile tekrar üretilebilir).
#include <Rcpp.h>
#include <cmath>
#include <vector>
using namespace Rcpp;

// [[Rcpp::export]]
List suzgec_cpp(IntegerVector ilk0, int test0, NumericMatrix Nm, NumericMatrix Rm, IntegerMatrix Om,
                NumericVector m, NumericVector tau, NumericVector ds, NumericVector se,
                NumericVector sp, NumericVector nu, int P) {
  RNGScope scope;
  const int S = Nm.nrow(), Y = Nm.ncol();
  NumericMatrix top(S, Y), top2(S, Y);
  std::vector<double> mu(P), mu_yeni(P), th(P), w(P), cw(P);
  for (int s = 0; s < S; ++s) {
    for (int y = ilk0[s]; y < Y; ++y) {
      if (y == ilk0[s]) {
        for (int k = 0; k < P; ++k) mu[k] = R::rnorm(m[s], tau[s]);
      } else {
        for (int k = 0; k < P; ++k) mu[k] += ds[s] + se[s] * R::norm_rand();
      }
      for (int k = 0; k < P; ++k) th[k] = mu[k] + sp[s] * R::rt(nu[s]);
      const double N = Nm(s, y);
      if (y >= test0) {
        double a = 0.0, b = 0.0;
        for (int k = 0; k < P; ++k) {
          const double p = 1.0 / (1.0 + std::exp(-th[k]));
          const double r = R::rbinom(N, p);
          const double yt = std::log((r + 0.5) / (N - r + 0.5));
          a += yt; b += yt * yt;
        }
        top(s, y) = a / P; top2(s, y) = b / P;
      }
      if (Om(s, y) == 1) {
        const double R_ = Rm(s, y);
        double mx = R_NegInf;
        for (int k = 0; k < P; ++k) {
          const double p = 1.0 / (1.0 + std::exp(-th[k]));
          w[k] = R::dbinom(R_, N, p, 1);
          if (w[k] > mx) mx = w[k];
        }
        double toplam = 0.0;
        if (!std::isfinite(mx)) {                      // bütün parçacıklar olanaksızsa eşit ağırlık
          for (int k = 0; k < P; ++k) w[k] = 1.0;
          toplam = P;
        } else {
          for (int k = 0; k < P; ++k) { w[k] = std::exp(w[k] - mx); if (!std::isfinite(w[k])) w[k] = 0.0; toplam += w[k]; }
        }
        double c = 0.0;
        for (int k = 0; k < P; ++k) { c += w[k] / toplam; cw[k] = c; }
        cw[P - 1] = 1.0;
        const double u0 = R::unif_rand() / P;
        int j = 0;
        for (int k = 0; k < P; ++k) {                  // sistematik yeniden örnekleme
          const double u = u0 + static_cast<double>(k) / P;
          while (j < P - 1 && cw[j] < u) ++j;
          mu_yeni[k] = mu[j];
        }
        mu.swap(mu_yeni);
      }
    }
  }
  return List::create(Named("top") = top, Named("top2") = top2);
}
