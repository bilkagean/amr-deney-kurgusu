// temel_model_e1_ham.stan
// temel_model_e1.stan ile AYNI MODEL ve AYNI ÖNSELLER (S-06), ancak dönüşümsüz referans yazılış
// (Kalman yok, z_lam yok, theta_z yok; v0 iskeleti). Yalnız 4 ülkelik sonsal denklik kontrolü (v_raw dahil) için.

data {
  int<lower=1> S;
  int<lower=1> G;
  int<lower=1> I;
  array[S] int<lower=1, upper=G> g_of;
  array[S] int<lower=1, upper=I> i_of;
  array[S] int<lower=1> T_s;
  array[S] int<lower=1> pos;
  int<lower=1> L;
  int<lower=0> K;
  array[K] int<lower=1, upper=L> obs_idx;
  array[K] int<lower=0> R;
  array[K] int<lower=1> N;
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
  vector[S] v_raw;
  real<lower=0> S_bar;
  real<lower=0> omega_S;
  real mu_rho;
  real<lower=0> omega_rho;
  vector[G_free] lS_raw;
  vector[G_free] rho_raw;
  vector<lower=2>[G_free] nu_free;
  vector[S] mu0_raw;
  vector[L] eta_raw;
  vector[L] eps_raw;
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
  vector[L] theta;
  m_g ~ normal(0, 2.5);
  tau_g ~ normal(0, 2.5);
  delta_g ~ normal(0, 0.5);
  s_u ~ normal(0, 0.25);
  s_v ~ normal(0, 0.25);
  u_raw ~ std_normal();
  v_raw ~ std_normal();
  S_bar ~ normal(0, 1);
  omega_S ~ normal(0, 0.5);
  mu_rho ~ normal(0, 2.5);
  omega_rho ~ normal(0, 1);
  lS_raw ~ std_normal();
  rho_raw ~ std_normal();
  nu_free ~ gamma(2, 0.1);
  mu0_raw ~ std_normal();
  eta_raw ~ std_normal();

  for (s in 1:S) {
    int g = g_of[s];
    int a = pos[s];
    int b = pos[s] + T_s[s] - 1;
    real d = delta_g[g] + s_u * u_raw[i_of[s]] + s_v * v_raw[s];
    vector[T_s[s]] mu;
    mu[1] = m_g[g] + tau_g[g] * mu0_raw[s];
    for (t in 2:T_s[s])
      mu[t] = mu[t - 1] + d + sigma_eta[g] * eta_raw[a + t - 1];
    eps_raw[a:b] ~ student_t(nu[g], 0, 1);
    theta[a:b] = mu + sigma_eps[g] * eps_raw[a:b];
  }
  R ~ binomial_logit(N, theta[obs_idx]);
}
