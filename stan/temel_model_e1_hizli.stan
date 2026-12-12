// temel_model_e1_hizli.stan
// temel_model_e1.stan ile MATEMATİKSEL OLARAK BİREBİR AYNI model (sıfır sapma).
// Yalnız iki mikro-temizlik:
//   1) Grup sabitleri ca[g] + log(sLg[g]) K=3.245 kez indekslenmek yerine
//      grup gözlem sayıları n_obs_g[G] ile 26 çarpım olarak toplanır.
//   2) a_k .* y - a_k .* lam döngü/vektörleştirme sadeleştirilir.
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

transformed data {
  vector[G] n_obs_g = rep_vector(0.0, G);
  for (k in 1:K) {
    n_obs_g[ob_g[k]] += 1.0;
  }
}

parameters {
  vector[G] m_g;
  vector<lower=0>[G] tau_g;
  vector[G] delta_g;
  real<lower=0> s_u;
  real<lower=0> s_v;
  vector[I] u_raw;
  real<lower=0> S_bar;
  real<lower=0> omega_S;
  real mu_rho;
  real<lower=0> omega_rho;
  vector[G_free] lS_raw;
  vector[G_free] rho_raw;
  vector<lower=2>[G_free] nu_free;
  vector[K] theta_z;
  vector[K] z_lam;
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
  {
    vector[G] ag = 0.5 * nu;
    vector[G] inv_ag = inv(ag);
    vector[G] inv_ag2 = square(inv_ag);
    vector[G] ca = ag .* log(ag) - lgamma(ag);
    vector[G] muLg = -0.5 * inv_ag - (1.0 / 12.0) * inv_ag2;
    vector[G] sLg = sqrt(inv_ag + 0.5 * inv_ag2 + (1.0 / 6.0) * inv_ag .* inv_ag2);
    vector[K] y = muLg[ob_g] + sLg[ob_g] .* z_lam;
    lam = exp(y);
    target += dot_product(n_obs_g, ca + log(sLg)) + dot_product(ag[ob_g], y - lam);
  }

  R ~ binomial_logit(N, theta);

  {
    vector[G] q_g = square(sigma_eta);
    vector[G] se2_g = square(sigma_eps);
    vector[G] tau2_g = square(tau_g);
    real sv2 = square(s_v);
    vector[I] su_u = s_u * u_raw;
    for (s in 1:S) {
      int g = g_of[s];
      real c = delta_g[g] + su_u[i_of[s]];
      real q = q_g[g];
      real se2 = se2_g[g];
      real a1 = m_g[g];
      real a2 = 0;
      real P11 = tau2_g[g];
      real P12 = 0;
      real P22 = sv2;
      int j = ob_bas[s];
      int j_son = j + ob_n[s] - 1;
      for (t in 1:T_s[s]) {
        if (t > 1) {
          P11 += 2 * P12 + P22 + q;
          P12 += P22;
          a1 += a2 + c;
        }
        if (j <= j_son && ob_t[j] == t) {
          real r = se2 / lam[j];
          real f = P11 + r;
          real inv_f = 1.0 / f;
          real v = theta[j] - a1;
          target += -0.5 * (log(f) + v * v * inv_f);
          a1 += P11 * inv_f * v;
          a2 += P12 * inv_f * v;
          P22 -= P12 * P12 * inv_f;
          real r_inv_f = r * inv_f;
          P12 *= r_inv_f;
          P11 *= r_inv_f;
          j += 1;
        }
      }
    }
  }
}

generated quantities {
  vector[S] v_raw;
  {
    vector[K] theta = theta_hat + theta_se .* theta_z;
    vector[K] lam;
    {
      vector[G] ag = 0.5 * nu;
      vector[G] inv_ag = inv(ag);
      vector[G] inv_ag2 = square(inv_ag);
      vector[G] muLg = -0.5 * inv_ag - (1.0 / 12.0) * inv_ag2;
      vector[G] sLg = sqrt(inv_ag + 0.5 * inv_ag2 + (1.0 / 6.0) * inv_ag .* inv_ag2);
      lam = exp(muLg[ob_g] + sLg[ob_g] .* z_lam);
    }
    vector[G] q_g = square(sigma_eta);
    vector[G] se2_g = square(sigma_eps);
    vector[G] tau2_g = square(tau_g);
    real sv2 = square(s_v);
    vector[I] su_u = s_u * u_raw;
    for (s in 1:S) {
      int g = g_of[s];
      real c = delta_g[g] + su_u[i_of[s]];
      real q = q_g[g];
      real se2 = se2_g[g];
      real a1 = m_g[g];
      real a2 = 0;
      real P11 = tau2_g[g];
      real P12 = 0;
      real P22 = sv2;
      int j = ob_bas[s];
      int j_son = j + ob_n[s] - 1;
      for (t in 1:T_s[s]) {
        if (t > 1) {
          P11 += 2 * P12 + P22 + q;
          P12 += P22;
          a1 += a2 + c;
        }
        if (j <= j_son && ob_t[j] == t) {
          real r = se2 / lam[j];
          real f = P11 + r;
          real inv_f = 1.0 / f;
          real v = theta[j] - a1;
          a1 += P11 * inv_f * v;
          a2 += P12 * inv_f * v;
          P22 -= P12 * P12 * inv_f;
          real r_inv_f = r * inv_f;
          P12 *= r_inv_f;
          P11 *= r_inv_f;
          j += 1;
        }
      }
      v_raw[s] = normal_rng(a2, sqrt(fmax(P22, 1e-12))) / s_v;
    }
  }
}
