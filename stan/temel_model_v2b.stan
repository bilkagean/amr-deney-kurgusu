// temel_model_v2b.stan
// v2 ile AYNI MODEL; tek fark ölçek karışımı ağırlıklarının yazılışı:
//   lam_k = g_k / (nu_g / 2),  g_k ~ Gamma(nu_g / 2, 1)   <=>   lam_k ~ Gamma(nu_g / 2, nu_g / 2)
// (ölçek bağı merkezsizleştirildi; nu ile lam arasındaki huni azaltılır).
//
// AYNI MODEL (temel_model.stan, ön kayıt Bölüm 5.1), farklı hesaplanış:
//   1. Student-t geçici hata, normal–gama ölçek karışımı olarak yazılır:
//        eps_k | lam_k ~ Normal(0, sigma_eps_g^2 / lam_k),  lam_k ~ Gamma(nu_g / 2, nu_g / 2)
//      (lam integre edilince eps ~ Student-t(nu_g, 0, sigma_eps_g); ortak dağılım aynı).
//   2. Gözlemsiz hücrelerin theta'sı hiçbir şeye bağlı olmadığı için integre edilir (modelden düşer).
//   3. Her serinin (mu_st, v_s) ikilisi, theta ve lam'e koşullu olarak doğrusal-Gauss bir durum-uzay
//      modelidir; 2 boyutlu Kalman süzgeciyle analitik olarak integre edilir:
//        durum x_t = (mu_t, v_s);  mu_t = mu_t-1 + (delta_g + u_i) + v_s + eta_t,  v_s sabit
//        ilk yıl: mu ~ N(m_g, tau_g^2), v_s ~ N(0, s_v^2) (bağımsız)
//        gözlem:  theta_k = mu_t + e_k,  e_k ~ N(0, sigma_eps_g^2 / lam_k)
//   HMC'de kalan gizli değişkenler: gözlemli hücrelerin theta'sı ve lam'i, ülke sapmaları u_i.
//   Seri sapmaları v_s, generated quantities'te son eğitim yılının Gauss sonsalından çekilir
//   (v_raw = v_s / s_v; parçacık süzgeci bunu kullanır).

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
  // gözlemlerin seri ve zaman sırası (seri içinde artan zaman)
  array[S] int<lower=1> ob_bas;                 // serinin ilk gözleminin indeksi (1..K+1)
  array[S] int<lower=0> ob_n;                   // serinin gözlem sayısı
  array[K] int<lower=1> ob_t;                   // gözlemin seri içindeki zaman indeksi (1..T_s)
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
  vector[K] theta;                              // gözlemli hücrelerin logit oranı
  vector<lower=0>[K] g_lam;                     // lam_k = g_k / (nu/2)
}

transformed parameters {
  vector[G] sigma_eta;
  vector[G] sigma_eps;
  vector[G] nu;
  vector[K] lam;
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
    for (s in 1:S) {
      int j = ob_bas[s];
      int j_son = ob_bas[s] + ob_n[s] - 1;
      if (j <= j_son) lam[j:j_son] = g_lam[j:j_son] / (0.5 * nu[g_of[s]]);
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
    g_lam[j:j_son] ~ gamma(0.5 * nu[g], 1);
    for (t in 1:T_s[s]) {
      if (t > 1) {
        real n11 = P11 + 2 * P12 + P22 + q;
        real n12 = P12 + P22;
        a1 = a1 + a2 + c;
        P11 = n11;
        P12 = n12;
      }
      if (j <= j_son && ob_t[j] == t) {
        real f = P11 + se2 / lam[j];
        real v = theta[j] - a1;
        real k1 = P11 / f;
        real k2 = P12 / f;
        target += normal_lpdf(theta[j] | a1, sqrt(f));
        a1 += k1 * v;
        a2 += k2 * v;
        P22 -= P12 * P12 / f;
        P12 -= P11 * P12 / f;
        P11 -= P11 * P11 / f;
        j += 1;
      }
    }
  }
}

generated quantities {
  vector[S] v_raw;                              // seri sapması / s_v, eğitim sonu sonsalından
  {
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
          real f = P11 + se2 / lam[j];
          real v = theta[j] - a1;
          real k1 = P11 / f;
          real k2 = P12 / f;
          a1 += k1 * v;
          a2 += k2 * v;
          P22 -= P12 * P12 / f;
          P12 -= P11 * P12 / f;
          P11 -= P11 * P11 / f;
          j += 1;
        }
      }
      v_raw[s] = normal_rng(a2, sqrt(fmax(P22, 1e-12))) / s_v;
    }
  }
}
