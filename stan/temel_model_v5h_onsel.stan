// temel_model_v5h_onsel.stan
// temel_model_v5h.stan ile AYNI; yalnız önsel duyarlılığı için (ön kayıt 5.1: "bütün ölçekler ×0,5 ve ×2")
// bütün önsel ölçekleri veri olarak verilen onsel_k ile çarpılır. onsel_k = 1 ana modeldir.
// nu ~ Gamma(2, 0.1): ölçek 1/0.1; ölçek ×k demek oran 0.1/k.
//
// v5-sade ile AYNI MODEL ve aynı yazılış; yalnız hesap dokunuşları (hiçbiri dağılımı değiştirmez):
//   1. a log a - lgamma(a), mu_L, s_L grup başına (26) bir kez hesaplanır, gözlemlere indekslenir.
//   2. Kalman olabilirliği normal_lpdf yerine -0.5 (log f + v^2 / f) (sabit -0.5 log 2pi düşer).
//   3. theta veriden ön koşullandırılır: theta = theta_hat + theta_se .* theta_z
//      (theta_hat ampirik logit, theta_se = min(binom SH, 0.5); sabitler veriden, Jakobiyen sabit).
//   4. lam ve theta model bloğunda yerel (çıktıya yazılmaz); generated quantities'te yeniden hesaplanır.
//   Derleme: stanc --O1.
// AYNI MODEL (temel_model.stan, ön kayıt Bölüm 5.1). v2 ile aynı hesaplanış (Kalman ile (mu, v_s) integre,
// Student-t normal–gama ölçek karışımı), tek fark ölçek karışımı ağırlıklarının yazılışı:
//   lam_k ~ Gamma(a, a), a = nu_g / 2.  y_k = log lam_k'nın kesin yoğunluğu:
//     log p(y) = a log a - lgamma(a) + a y - a exp(y)
//   Konum ve ölçek ayrılarak standartlaştırılır (doğrusal değişken dönüşümü, Jakobiyen log s_L):
//     y_k = mu_L(a) + s_L(a) * z_k,   mu_L(a) = -1/(2a) - 1/(12 a^2)            (≈ E[y] = digamma(a) - log a)
//                                     s_L(a)  = sqrt(1/a + 1/(2a^2) + 1/(6a^3)) (≈ SD[y] = sqrt(trigamma(a)))
//     log p(z_k) = log p(y_k) + log s_L(a)      (kesin; mu_L ve s_L'nin yaklaşık olması dağılımı değiştirmez)
// Ek: Kalman güncellemesinde P11 <- P11 * r / f (r = sigma_eps^2 / lam), P11 - P11^2/f'nin sayısal olarak
//     her zaman pozitif eşdeğeri.

data {
  int<lower=1> S;
  real<lower=0> onsel_k;
  int<lower=1> G;
  int<lower=1> I;
  array[S] int<lower=1, upper=G> g_of;
  array[S] int<lower=1, upper=I> i_of;
  array[S] int<lower=1> T_s;
  int<lower=0> K;
  array[K] int<lower=0> R;
  array[K] int<lower=1> N;
  array[S] int<lower=1> ob_bas;
  array[S] int<lower=0> ob_n;
  array[K] int<lower=1> ob_t;
  array[K] int<lower=1, upper=G> ob_g;
  vector[K] theta_hat;
  vector<lower=0>[K] theta_se;
  int<lower=1> G_free;
  array[G] int<lower=0, upper=G_free> free_idx;
  int<lower=1> G_gn;
  array[G_gn] int<lower=1, upper=G_free> gn_idx;
}

parameters {
  vector[G] m_g;
  vector<lower=0>[G] tau_g;
  vector[G] delta_g;
  real<lower=0> s_u;
  real<lower=0> s_v;
  vector[I] u_raw;
  real<lower=0> sigma_eta_bar;
  real<lower=0> sigma_eps_bar;
  real<lower=0> omega_eta;
  real<lower=0> omega_eps;
  vector[G_free] lse_raw;
  vector[G_free] lsp_raw;
  vector<lower=2>[G_free] nu_free;
  vector[K] theta_z;                            // ön koşullandırılmış theta
  vector[K] z_lam;                              // standartlaştırılmış log lam
}

transformed parameters {
  vector[G] sigma_eta;
  vector[G] sigma_eps;
  vector[G] nu;
  {
    vector[G_free] lse = log(sigma_eta_bar) + omega_eta * lse_raw;
    vector[G_free] lsp = log(sigma_eps_bar) + omega_eps * lsp_raw;
    vector[G_free] lnu = log(nu_free);
    real lse_gn = mean(lse[gn_idx]);
    real lsp_gn = mean(lsp[gn_idx]);
    real lnu_gn = mean(lnu[gn_idx]);
    for (g in 1:G) {
      if (free_idx[g] > 0) {
        sigma_eta[g] = exp(lse[free_idx[g]]);
        sigma_eps[g] = exp(lsp[free_idx[g]]);
        nu[g] = nu_free[free_idx[g]];
      } else {
        sigma_eta[g] = exp(lse_gn);
        sigma_eps[g] = exp(lsp_gn);
        nu[g] = exp(lnu_gn);
      }
    }
  }
}

model {
  m_g ~ normal(0, 2.5 * onsel_k);
  tau_g ~ normal(0, 2.5 * onsel_k);
  delta_g ~ normal(0, 0.5 * onsel_k);
  s_u ~ normal(0, 0.25 * onsel_k);
  s_v ~ normal(0, 0.25 * onsel_k);
  u_raw ~ std_normal();
  sigma_eta_bar ~ normal(0, 1 * onsel_k);
  sigma_eps_bar ~ normal(0, 1 * onsel_k);
  omega_eta ~ normal(0, 0.5 * onsel_k);
  omega_eps ~ normal(0, 0.5 * onsel_k);
  lse_raw ~ std_normal();
  lsp_raw ~ std_normal();
  nu_free ~ gamma(2, 0.1 / onsel_k);

  vector[K] theta = theta_hat + theta_se .* theta_z;
  vector[K] lam;
  {   // z_lam'ın kesin yoğunluğu; grup düzeyindeki sabitler bir kez
    vector[G] ag = 0.5 * nu;
    vector[G] ca = ag .* log(ag) - lgamma(ag);
    vector[G] muLg = -0.5 ./ ag - 1.0 ./ (12 * square(ag));
    vector[G] sLg = sqrt(1.0 ./ ag + 0.5 ./ square(ag) + 1.0 ./ (6 * ag .* square(ag)));
    vector[K] a = ag[ob_g];
    vector[K] y = muLg[ob_g] + sLg[ob_g] .* z_lam;
    lam = exp(y);
    target += sum(ca[ob_g] + a .* y - a .* lam + log(sLg[ob_g]));
  }

  R ~ binomial_logit(N, theta);

  for (s in 1:S) {
    int g = g_of[s];
    real c = delta_g[g] + s_u * u_raw[i_of[s]];
    real q = square(sigma_eta[g]);
    real se2 = square(sigma_eps[g]);
    real a1 = m_g[g];
    real a2 = 0;
    real P11 = square(tau_g[g]);
    real P12 = 0;
    real P22 = square(s_v);
    int j = ob_bas[s];
    int j_son = ob_bas[s] + ob_n[s] - 1;
    for (t in 1:T_s[s]) {
      if (t > 1) {
        real n11 = P11 + 2 * P12 + P22 + q;
        real n12 = P12 + P22;
        a1 = a1 + a2 + c;
        P11 = n11;
        P12 = n12;
      }
      if (j <= j_son && ob_t[j] == t) {
        real r = se2 / lam[j];
        real f = P11 + r;
        real v = theta[j] - a1;
        real k1 = P11 / f;
        real k2 = P12 / f;
        target += -0.5 * (log(f) + v * v / f);
        a1 += k1 * v;
        a2 += k2 * v;
        P22 -= P12 * P12 / f;
        P12 = P12 * r / f;
        P11 = P11 * r / f;
        j += 1;
      }
    }
  }
}

generated quantities {
  vector[S] v_raw;
  {                                             // yerel: theta ve lam çıktıya yazılmaz
  vector[K] theta = theta_hat + theta_se .* theta_z;
  vector[K] lam;
  {
    vector[G] ag = 0.5 * nu;
    vector[G] muLg = -0.5 ./ ag - 1.0 ./ (12 * square(ag));
    vector[G] sLg = sqrt(1.0 ./ ag + 0.5 ./ square(ag) + 1.0 ./ (6 * ag .* square(ag)));
    lam = exp(muLg[ob_g] + sLg[ob_g] .* z_lam);
  }
  for (s in 1:S) {
    int g = g_of[s];
    real c = delta_g[g] + s_u * u_raw[i_of[s]];
    real q = square(sigma_eta[g]);
    real se2 = square(sigma_eps[g]);
    real a1 = m_g[g];
    real a2 = 0;
    real P11 = square(tau_g[g]);
    real P12 = 0;
    real P22 = square(s_v);
    int j = ob_bas[s];
    int j_son = ob_bas[s] + ob_n[s] - 1;
    for (t in 1:T_s[s]) {
      if (t > 1) {
        real n11 = P11 + 2 * P12 + P22 + q;
        real n12 = P12 + P22;
        a1 = a1 + a2 + c;
        P11 = n11;
        P12 = n12;
      }
      if (j <= j_son && ob_t[j] == t) {
        real r = se2 / lam[j];
        real f = P11 + r;
        real v = theta[j] - a1;
        a1 += P11 / f * v;
        a2 += P12 / f * v;
        P22 -= P12 * P12 / f;
        P12 = P12 * r / f;
        P11 = P11 * r / f;
        j += 1;
      }
    }
    v_raw[s] = normal_rng(a2, sqrt(fmax(P22, 1e-12))) / s_v;
  }
  }
}
