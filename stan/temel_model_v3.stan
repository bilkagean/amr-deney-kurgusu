// temel_model_v3.stan
// AYNI MODEL (temel_model.stan, ön kayıt Bölüm 5.1), farklı hesaplanış:
//   - Düzey yolu mu_st merkezli parametre; gözlemli hücrelerin theta'sı merkezli:
//       theta_k ~ Student-t(nu_g, mu_st, sigma_eps_g)   (ölçek karışımı YOK)
//   - Serinin kendi eğilim sapması v_s analitik olarak integre edilir. Seri içinde
//       e_t = mu_t - mu_t-1 - (delta_g + u_i) = v_s + eta_t,  eta_t ~ N(0, sigma_eta^2),  v_s ~ N(0, s_v^2)
//     olduğundan e ~ MVN(0, A I + B J), A = sigma_eta^2, B = s_v^2, J birler matrisi (n = T_s - 1).
//     Sherman–Morrison: log|Σ| = (n-1) log A + log(A + nB);  e'Σ^-1 e = (e'e - B (Σe)^2 / (A + nB)) / A.
//   - Gözlemsiz hücrelerin theta'sı integre edilir (modelden düşer).
//   - v_s generated quantities'te koşullu sonsalından çekilir:
//       v_s | e ~ N( B Σe / (A + nB),  A B / (A + nB) );   v_raw = v_s / s_v.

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
  array[K] int<lower=1, upper=G> ob_g;          // gözlemin grubu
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
  vector[L] mu;
  vector[K] theta;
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
  real B = square(s_v);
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

  for (s in 1:S) {
    int g = g_of[s];
    int a = pos[s];
    int T = T_s[s];
    mu[a] ~ normal(m_g[g], tau_g[g]);
    if (T > 1) {
      int n = T - 1;
      real A = square(sigma_eta[g]);
      vector[n] e = mu[(a + 1):(a + n)] - mu[a:(a + n - 1)] - (delta_g[g] + s_u * u_raw[i_of[s]]);
      real se = sum(e);
      target += -0.5 * ((n - 1) * log(A) + log(A + n * B) + (dot_self(e) - B * square(se) / (A + n * B)) / A);
    }
  }
  theta ~ student_t(nu[ob_g], mu[obs_idx], sigma_eps[ob_g]);
  R ~ binomial_logit(N, theta);
}

generated quantities {
  vector[S] v_raw;
  {
    real B = square(s_v);
    for (s in 1:S) {
      int g = g_of[s];
      int a = pos[s];
      int T = T_s[s];
      if (T > 1) {
        int n = T - 1;
        real A = square(sigma_eta[g]);
        real se = sum(mu[(a + 1):(a + n)] - mu[a:(a + n - 1)] - (delta_g[g] + s_u * u_raw[i_of[s]]));
        v_raw[s] = normal_rng(B * se / (A + n * B), sqrt(A * B / (A + n * B))) / s_v;
      } else {
        v_raw[s] = normal_rng(0, 1);
      }
    }
  }
}
