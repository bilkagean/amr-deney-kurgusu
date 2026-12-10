// temel_model_v4.stan
// AYNI MODEL (temel_model.stan, ön kayıt Bölüm 5.1), farklı hesaplanış (v1 + seri eğiliminin integrasyonu).
//   Seri içinde artışlar e_t = mu_t - mu_t-1 - (delta_g + u_i) = v_s + eta_t  (t = 2..T, n = T - 1).
//   Normal dağılımda artışların ortalaması ebar ile ortalamadan sapmaları bağımsızdır:
//     ebar = v_s + mean(eta) ~ N(0, s_v^2 + sigma_eta^2 / n)
//     e_t - ebar = sigma_eta * (z_t - zbar),  z_t ~ N(0, 1)
//   v_s ile mean(eta) arasındaki bölüşüm veriden bağımsızdır ve integre edilir; merkezsiz yazım:
//     ebar = sqrt(s_v^2 + sigma_eta^2 / n) * d_raw_s,  d_raw_s ~ N(0, 1).
//   theta (gözlemli ve gözlemsiz bütün hücreler) v1'deki gibi merkezli Student-t; ölçek karışımı YOK.
//   v_s generated quantities'te koşullu sonsalından çekilir:
//     v_s | ebar ~ N( B / (B + A/n) * ebar,  B (A/n) / (B + A/n) ),  A = sigma_eta^2, B = s_v^2.
//
// AYNI MODEL, farklı parametreleme: theta_st merkezli (doğrudan parametre); eps_st = theta_st - mu_st.
// Binom gözlem theta'yı doğrudan bilgilendirdiği için (N büyükken) merkezli theta örnekleyiciye daha uygun olabilir.
// Ortak dağılım temel_model.stan ile birebir aynıdır.
//
// Ön kayıt Bölüm 5.1 (Ö-1A, Ö-2A): hiyerarşik binom yerel düzey modeli, eğilim terimli,
// Student-t geçici hatalı, varyanslar patojen–grup başına ve hiyerarşik.
//
//   R_st ~ Binom(N_st, logit^-1(theta_st))
//   theta_st = mu_st + eps_st,           eps_st ~ Student-t(nu_g, 0, sigma_eps_g)
//   mu_st    = mu_s,t-1 + delta_s + eta_st,  eta_st ~ Normal(0, sigma_eta_g)
//   delta_s  = delta_g + u_i + v_s,     u_i ~ Normal(0, s_u), v_s ~ Normal(0, s_v)
//   mu_s,ilk ~ Normal(m_g, tau_g)
//   log sigma_eta_g ~ Normal(log sigma_eta_bar, omega_eta); log sigma_eps_g ~ Normal(log sigma_eps_bar, omega_eps)
//   Acinetobacter grupları: sigma_eta, sigma_eps ve nu = Gram-negatif grupların log ölçekteki ortalaması.
//
// Parametreleme: eğilim, başlangıç düzeyi, eta, eps ve grup varyansları merkezsiz (non-centered).
// Gizli durumlar serilerin ilk gözlenen yılından eğitim döneminin sonuna kadar; eksik yıllar
// durum denkleminde taşınır (gözlem yok).

data {
  int<lower=1> S;                          // seri sayısı
  int<lower=1> G;                          // grup sayısı (26)
  int<lower=1> I;                          // ülke sayısı
  array[S] int<lower=1, upper=G> g_of;     // serinin grubu
  array[S] int<lower=1, upper=I> i_of;     // serinin ülkesi
  array[S] int<lower=1> T_s;               // serinin gizli durum uzunluğu (ilk yıl .. son eğitim yılı)
  array[S] int<lower=1> pos;               // serinin gizli vektördeki başlangıç indeksi
  int<lower=1> L;                          // toplam gizli durum sayısı
  int<lower=0> K;                          // gözlem (hücre) sayısı
  array[K] int<lower=1, upper=L> obs_idx;  // gözlemin gizli indeksi
  array[K] int<lower=0> R;
  array[K] int<lower=1> N;
  int<lower=1> G_free;                     // varyansları serbest kestirilen grup sayısı
  array[G] int<lower=0, upper=G_free> free_idx;  // 0 = Acinetobacter (bağlı)
  int<lower=1> G_gn;                       // Gram-negatif serbest grup sayısı
  array[G_gn] int<lower=1, upper=G_free> gn_idx; // bunların serbest indeksi
}

parameters {
  vector[G] m_g;
  vector<lower=0>[G] tau_g;
  vector[G] delta_g;
  real<lower=0> s_u;
  real<lower=0> s_v;
  vector[I] u_raw;
  vector[S] d_raw;                         // serinin ortalama artışı, merkezsiz
  real<lower=0> sigma_eta_bar;
  real<lower=0> sigma_eps_bar;
  real<lower=0> omega_eta;
  real<lower=0> omega_eps;
  vector[G_free] lse_raw;                  // log sigma_eta, merkezsiz
  vector[G_free] lsp_raw;                  // log sigma_eps, merkezsiz
  vector<lower=2>[G_free] nu_free;
  vector[S] mu0_raw;
  vector[L] eta_raw;                       // her serinin ilk elemanı kullanılmaz (N(0,1) önseli alır)
  vector[L] theta;                         // merkezli: theta_st ~ Student-t(nu_g, mu_st, sigma_eps_g)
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
  // önseller (Ö-2A)
  m_g ~ normal(0, 2.5);
  tau_g ~ normal(0, 2.5);
  delta_g ~ normal(0, 0.5);
  s_u ~ normal(0, 0.25);
  s_v ~ normal(0, 0.25);
  u_raw ~ std_normal();
  d_raw ~ std_normal();
  sigma_eta_bar ~ normal(0, 1);
  sigma_eps_bar ~ normal(0, 1);
  omega_eta ~ normal(0, 0.5);
  omega_eps ~ normal(0, 0.5);
  lse_raw ~ std_normal();
  lsp_raw ~ std_normal();
  nu_free ~ gamma(2, 0.1);                 // nu > 2 alt sınırıyla kesilmiş; sabit kesme payı
  mu0_raw ~ std_normal();
  eta_raw ~ std_normal();

  for (s in 1:S) {
    int g = g_of[s];
    int a = pos[s];
    int b = pos[s] + T_s[s] - 1;
    int n = T_s[s] - 1;
    real c = delta_g[g] + s_u * u_raw[i_of[s]];
    vector[T_s[s]] mu;
    mu[1] = m_g[g] + tau_g[g] * mu0_raw[s];
    if (n > 0) {
      real ebar = sqrt(square(s_v) + square(sigma_eta[g]) / n) * d_raw[s];
      real zbar = mean(eta_raw[(a + 1):b]);
      for (t in 2:T_s[s])
        mu[t] = mu[t - 1] + c + ebar + sigma_eta[g] * (eta_raw[a + t - 1] - zbar);
    }
    theta[a:b] ~ student_t(nu[g], mu, sigma_eps[g]);
  }
  R ~ binomial_logit(N, theta[obs_idx]);
}

generated quantities {
  vector[S] v_raw;
  {
    real B = square(s_v);
    for (s in 1:S) {
      int n = T_s[s] - 1;
      if (n > 0) {
        real A = square(sigma_eta[g_of[s]]);
        real ebar = sqrt(B + A / n) * d_raw[s];
        v_raw[s] = normal_rng(B / (B + A / n) * ebar, sqrt(B * (A / n) / (B + A / n))) / s_v;
      } else {
        v_raw[s] = normal_rng(0, 1);
      }
    }
  }
}
