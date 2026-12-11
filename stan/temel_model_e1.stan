// temel_model_e1.stan
// Sapma S-06 (notlar/35; Bölüm 5.4 model düzeltme döngüsü, 1. deneme):
//   Grup varyans hiyerarşisi bağımsız (log sigma_eta, log sigma_eps) yerine
//   toplam oynaklık S_g ve kalıcı varyans payı rho_g olarak yazılır:
//     log S_g      ~ Normal(log S_bar, omega_S)        S_bar ~ N+(0, 1), omega_S ~ N+(0, 0.5)
//     logit(rho_g) ~ Normal(mu_rho, omega_rho)         mu_rho ~ N(0, 2.5), omega_rho ~ N+(0, 1)
//     sigma_eta_g  = S_g * sqrt(rho_g),   sigma_eps_g = S_g * sqrt(1 - rho_g)
//   Acinetobacter: sigma_eta, sigma_eps, nu = Gram-negatif grupların geometrik ortalaması (Bölüm 5.1 ile aynı).
//   Diğer bütün denklemler, önseller ve hesap motoru (v5h: 2x2 Kalman + log-standartlaştırılmış z_lam +
//   veriden ön koşullandırılmış theta_z) temel_model_v5h.stan ile birebir aynıdır.
//   Derleme: stanc --O1.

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
  real<lower=0> S_bar;                          // toplam oynaklık üst ölçeği
  real<lower=0> omega_S;                        // gruplar arası log S_g yayılımı
  real mu_rho;                                  // logit(kalıcı varyans payı) üst ortalaması
  real<lower=0> omega_rho;                      // gruplar arası logit(rho_g) yayılımı
  vector[G_free] lS_raw;                        // log S_g merkezsiz
  vector[G_free] rho_raw;                       // logit(rho_g) merkezsiz
  vector<lower=2>[G_free] nu_free;
  vector[K] theta_z;                            // ön koşullandırılmış theta
  vector[K] z_lam;                              // standartlaştırılmış log lam
}

transformed parameters {
  vector[G] sigma_eta;
  vector[G] sigma_eps;
  vector[G] nu;
  vector[G] S_g;
  vector[G] rho_g;
  {
    vector[G_free] lS = log(S_bar) + omega_S * lS_raw;
    vector[G_free] eta_rho = mu_rho + omega_rho * rho_raw;
    vector[G_free] lse = lS - 0.5 * log1p_exp(-eta_rho);
    vector[G_free] lsp = lS - 0.5 * log1p_exp(eta_rho);
    vector[G_free] lnu = log(nu_free);
    real lse_gn = mean(lse[gn_idx]);
    real lsp_gn = mean(lsp[gn_idx]);
    real lnu_gn = mean(lnu[gn_idx]);
    for (g in 1:G) {
      if (free_idx[g] > 0) {
        int idx = free_idx[g];
        sigma_eta[g] = exp(lse[idx]);
        sigma_eps[g] = exp(lsp[idx]);
        nu[g] = nu_free[idx];
        S_g[g] = exp(lS[idx]);
        rho_g[g] = inv_logit(eta_rho[idx]);
      } else {
        sigma_eta[g] = exp(lse_gn);
        sigma_eps[g] = exp(lsp_gn);
        nu[g] = exp(lnu_gn);
        S_g[g] = hypot(sigma_eta[g], sigma_eps[g]);
        rho_g[g] = square(sigma_eta[g]) / (square(sigma_eta[g]) + square(sigma_eps[g]));
      }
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
  S_bar ~ normal(0, 1);
  omega_S ~ normal(0, 0.5);
  mu_rho ~ normal(0, 2.5);
  omega_rho ~ normal(0, 1);
  lS_raw ~ std_normal();
  rho_raw ~ std_normal();
  nu_free ~ gamma(2, 0.1);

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
