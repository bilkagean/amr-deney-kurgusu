// temel_model_v5.stan  (v5-sade)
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
  vector[K] theta;
  vector[K] z_lam;                              // standartlaştırılmış log lam
}

transformed parameters {
  vector[G] sigma_eta;
  vector[G] sigma_eps;
  vector[G] nu;
  vector[K] lam;
  vector[K] y_lam;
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
    {
      vector[K] a = 0.5 * nu[ob_g];
      vector[K] muL = -0.5 ./ a - 1.0 ./ (12 * square(a));
      vector[K] sL = sqrt(1.0 ./ a + 0.5 ./ square(a) + 1.0 ./ (6 * a .* square(a)));
      y_lam = muL + sL .* z_lam;
      lam = exp(y_lam);
    }
  }
}

model {
  m_g ~ normal(0, 2.5);
  tau_g ~ normal(0, 2.5);
  delta_g ~ normal(0, 0.5);
  s_u ~ normal(0, 0.25);
  s_v ~ normal(0, 0.25);
  u_raw ~ std_normal();
  sigma_eta_bar ~ normal(0, 1);
  sigma_eps_bar ~ normal(0, 1);
  omega_eta ~ normal(0, 0.5);
  omega_eps ~ normal(0, 0.5);
  lse_raw ~ std_normal();
  lsp_raw ~ std_normal();
  nu_free ~ gamma(2, 0.1);

  {   // z_lam'ın kesin yoğunluğu: log Gamma(a, a) yoğunluğu y üzerinde + Jakobiyen log s_L
    vector[K] a = 0.5 * nu[ob_g];
    vector[K] sL = sqrt(1.0 ./ a + 0.5 ./ square(a) + 1.0 ./ (6 * a .* square(a)));
    target += sum(a .* log(a) - lgamma(a) + a .* y_lam - a .* lam + log(sL));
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
        target += normal_lpdf(theta[j] | a1, sqrt(f));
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
