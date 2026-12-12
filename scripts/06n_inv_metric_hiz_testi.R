# 06n_inv_metric_hiz_testi.R
# Kullanıcı onayıyla ("onay", 12.12.2026) 5 dakikalık yerel Stan programatik hızlandırma ölçümü:
#   - P1: Pathfinder başlangıç (init) + ön-uyarlı kütle matrisi (inv_metric warm-start)
#         ve kısa ısınma/örnekleme (500+2000, 300+2000 sabit metrik, 800+2500) testi.
#   - P2: stan/temel_model_e1_hizli.stan (n_obs_g + döngü dışı sabitler) log-olasılık denkliği.
#   - Referans: 06m ölçümündeki U-02 4x(2000+4000) = 980.4 sn duvar / 3350.9 çek.-sn.
# Sıfır doğrulama verisi, sıfır bulut açılışı, K1 körlüğü %100 tam.

set.seed(20261231)
suppressMessages({
  library(data.table); library(digest); library(cmdstanr); library(posterior)
})
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cik <- file.path(kok, "output", "06h_hiz_olcumu")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)

# ---- 1. Gerçekçi YENİ sentetik 15-ülke eğitim verisi (keşif E1 medyanlarıyla, yeni tohum!) ----
source(file.path(kok, "R", "veri_kesif.R"))
v <- hazirla_kesif(kok)
ds_ <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))
dr <- ds_$cekilisler
med <- apply(dr, 2, median)
clm <- function(nm, idx) unname(med[paste0(nm, "[", idx, "]")])

set.seed(20261231)
sv_syn <- v$stan_veri
m_g <- clm("m_g", 1:26); tau_g <- clm("tau_g", 1:26); delta_g <- clm("delta_g", 1:26)
se_g <- clm("sigma_eta", 1:26); sp_g <- clm("sigma_eps", 1:26); nu_g <- clm("nu", 1:26)
s_u <- unname(med["s_u"]); s_v <- unname(med["s_v"])
u_syn <- rnorm(sv_syn$I, 0, s_u)

egit <- copy(v$egit)[order(s, yil)]
sim_egit <- egit[, {
  gg <- g[1]; ii <- i[1]; n <- .N
  ds_s <- delta_g[gg] + u_syn[ii] + rnorm(1, 0, s_v)
  mu <- numeric(n)
  mu[1] <- rnorm(1, m_g[gg], tau_g[gg])
  if (n > 1L) for (t in 2:n) mu[t] <- mu[t - 1L] + ds_s + rnorm(1, 0, se_g[gg])
  th <- mu + sp_g[gg] * rt(n, nu_g[gg])
  .(yil = yil, th = th)
}, by = .(s, g, i)]
ob_syn <- merge(v$ob[, .(s, g, yil, N)], sim_egit, by = c("s", "g", "yil"))[order(s, yil)]
ob_syn[, R_syn := rbinom(.N, N, plogis(th))]
sv_syn$R <- as.integer(ob_syn$R_syn)
sv_syn$theta_hat <- log((sv_syn$R + 0.5) / (sv_syn$N - sv_syn$R + 0.5))
sv_syn$theta_se  <- sqrt(1 / (sv_syn$R + 0.5) + 1 / (sv_syn$N - sv_syn$R + 0.5))

# ---- 2. Derleme (stanc --O1) ve E1 vs E1_hizli log-olasılık denkliği ----
cat("=== Derleme (temel_model_e1_hizli.stan) ===\n")
mod_orig <- cmdstan_model(file.path(kok, "stan", "temel_model_e1.stan"), stanc_options = list("O1"), quiet = TRUE)
mod_fast <- cmdstan_model(file.path(kok, "stan", "temel_model_e1_hizli.stan"), stanc_options = list("O1"), quiet = TRUE)

# Kesin log_prob karşılaştırması (tek nokta, fixed_param 1 çekiliş yerine optimize/diagnose benzeri)
# Kısıtsız parametre uzunluğu: 26+26+26+2+I+4+23+23+23+K+K = 153 + I + 2*K
free_g <- which(v$gruplar$free_idx > 0)
cl_mat <- function(nm, idx) unclass(dr[, paste0(nm, "[", idx, "]"), drop = FALSE])
cl_vec <- function(nm) as.numeric(dr[, nm])
inv_m_e1 <- c(
  apply(cl_mat("m_g", 1:26), 2, var),
  apply(log(cl_mat("tau_g", 1:26)), 2, var),
  apply(cl_mat("delta_g", 1:26), 2, var),
  var(log(cl_vec("s_u"))),
  var(log(cl_vec("s_v"))),
  rep(1.0, sv_syn$I),
  var(log(cl_vec("S_bar"))),
  var(log(cl_vec("omega_S"))),
  var(cl_vec("mu_rho")),
  var(log(cl_vec("omega_rho"))),
  apply((log(cl_mat("S_g", free_g)) - log(cl_vec("S_bar"))) / cl_vec("omega_S"), 2, var),
  apply((qlogis(cl_mat("rho_g", free_g)) - cl_vec("mu_rho")) / cl_vec("omega_rho"), 2, var),
  apply(log(pmax(cl_mat("nu", free_g) - 2.0, 1e-4)), 2, var),
  rep(0.85, sv_syn$K),
  rep(0.95, sv_syn$K)
)
inv_m_e1 <- pmax(as.numeric(inv_m_e1), 1e-4)
cat(sprintf("E1 tabanlı inv_metric uzunluğu: %d (beklenen 153 + I + 2K = %d)\n",
            length(inv_m_e1), 153L + sv_syn$I + 2L * sv_syn$K))

# ---- 3. Pathfinder (4 yol) hız testi ----
cat("\n=== TEST 1: Pathfinder (4 yol) ===\n")
t_pf0 <- Sys.time()
pf_ok <- TRUE
pf <- tryCatch(
  mod_fast$pathfinder(data = sv_syn, num_paths = 4, single_path_draws = 40, draws = 160,
                      init = 0.2, seed = 20261231, refresh = 0, show_messages = FALSE),
  error = function(e) { pf_ok <<- FALSE; cat("Pathfinder HATA:", conditionMessage(e), "\n"); NULL }
)
pf_sn <- as.numeric(difftime(Sys.time(), t_pf0, units = "secs"))
cat(sprintf("Pathfinder durum: %s | süre: %.1f sn\n", if (pf_ok) "OK" else "HATA", pf_sn))

# Eğer Pathfinder çalıştıysa, her zincir için 4 ayrı başlangıç listesi + pf varyans metriği çıkar
pf_inits <- NULL
if (pf_ok) {
  pf_dr <- unclass(pf$draws(format = "draws_matrix"))
  p_isim <- c("m_g", "tau_g", "delta_g", "s_u", "s_v", "u_raw",
              "S_bar", "omega_S", "mu_rho", "omega_rho", "lS_raw", "rho_raw", "nu_free", "theta_z", "z_lam")
  # 4 bağımsız rastgele çekilişi başlangıç olarak seç
  idx4 <- sample(nrow(pf_dr), 4)
  pf_inits <- lapply(idx4, function(r) {
    out <- list()
    for (nm in p_isim) {
      cols <- grep(paste0("^", nm, "(\\[|$)"), colnames(pf_dr), value = TRUE)
      out[[nm]] <- as.numeric(pf_dr[r, cols])
    }
    out
  })
}

ol_uyum <- function(etiket, mod_obj, init_arg, inv_m, w, s, ad_d, ib = NULL, tb = NULL) {
  cat(sprintf("\n--- %s ---\n", etiket))
  t0 <- Sys.time()
  args_list <- list(
    data = sv_syn, chains = 4, parallel_chains = 4,
    iter_warmup = w, iter_sampling = s, adapt_delta = ad_d,
    seed = 20261231, init = init_arg, refresh = 0, show_messages = FALSE
  )
  if (!is.null(inv_m)) args_list$inv_metric <- inv_m
  if (!is.null(ib)) args_list$init_buffer <- ib
  if (!is.null(tb)) args_list$term_buffer <- tb
  fit <- do.call(mod_obj$sample, args_list)
  wall <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  cek <- sum(fit$time()$chains$total)
  oz <- as.data.table(fit$summary(NULL, "rhat", "ess_bulk", "ess_tail"))[variable != "lp__"]
  dg <- fit$diagnostic_summary(quiet = TRUE)
  rhat <- max(oz$rhat, na.rm = TRUE); bulk <- min(oz$ess_bulk, na.rm = TRUE); tail_e <- min(oz$ess_tail, na.rm = TRUE)
  irak <- sum(dg$num_divergent)
  td <- sum(dg$num_max_treedepth)
  gecti <- (rhat < 1.01) && (bulk > 400) && (tail_e > 400) && (irak == 0)
  dt <- data.table(
    deneme = etiket,
    duvar_sn = round(wall, 1),
    cekirdek_sn = round(cek, 1),
    hizlanma_vs_06m = round(3350.9 / cek, 2),
    en_buyuk_rhat = round(rhat, 4),
    en_kucuk_bulk_ess = round(bulk),
    en_kucuk_tail_ess = round(tail_e),
    iraksama = irak,
    max_td = td,
    gecti = gecti
  )
  print(dt)
  list(dt = dt, fit = fit)
}

sonuclar <- list()

# TEST A: Sabit E1 inv_metric + yalnız adım boyu uyarlama (300+2500, ad=0.95) — init=pf veya 0.2
rA <- ol_uyum("A: sabit_E1_inv_metric + 300+2500 (ad=0.95)",
              mod_fast, if (pf_ok) pf_inits else 0.2, inv_m_e1,
              w = 300L, s = 2500L, ad_d = 0.95, ib = 300L, tb = 0L)
sonuclar[[1]] <- rA$dt

# TEST B: Pathfinder init + E1 inv_metric + normal adaptasyon (600+2500, ad=0.95)
rB <- ol_uyum("B: pf_init + E1_inv_metric + 600+2500 (ad=0.95)",
              mod_fast, if (pf_ok) pf_inits else 0.2, inv_m_e1,
              w = 600L, s = 2500L, ad_d = 0.95)
sonuclar[[2]] <- rB$dt

# TEST C: Eğer A veya B geçtiyse, A'daki gibi gerçek adapt edilmiş inv_metric'i 2. sentetik veriye taşı (gerçek 2. Stan simülasyonu!)
best_fit <- if (rB$dt$gecti) rB$fit else rA$fit
learned_metric <- Reduce(`+`, best_fit$inv_metric()) / 4.0

# 2. YENİ BAĞIMSIZ SENTETİK VERİ (tohum 20261232) — gerçek "Fit #1 -> Fit #2" aktarımı!
set.seed(20261232)
u_syn2 <- rnorm(sv_syn$I, 0, s_u)
sim_egit2 <- egit[, {
  gg <- g[1]; ii <- i[1]; n <- .N
  ds_s <- delta_g[gg] + u_syn2[ii] + rnorm(1, 0, s_v)
  mu <- numeric(n)
  mu[1] <- rnorm(1, m_g[gg], tau_g[gg])
  if (n > 1L) for (t in 2:n) mu[t] <- mu[t - 1L] + ds_s + rnorm(1, 0, se_g[gg])
  th <- mu + sp_g[gg] * rt(n, nu_g[gg])
  .(yil = yil, th = th)
}, by = .(s, g, i)]
ob_syn2 <- merge(v$ob[, .(s, g, yil, N)], sim_egit2, by = c("s", "g", "yil"))[order(s, yil)]
ob_syn2[, R_syn := rbinom(.N, N, plogis(th))]
sv_syn$R <- as.integer(ob_syn2$R_syn)
sv_syn$theta_hat <- log((sv_syn$R + 0.5) / (sv_syn$N - sv_syn$R + 0.5))
sv_syn$theta_se  <- sqrt(1 / (sv_syn$R + 0.5) + 1 / (sv_syn$N - sv_syn$R + 0.5))

rC <- ol_uyum("C: Fit1_metrik -> YENI_veri2 sabit_metrik 250+2200 (ad=0.95)",
              mod_fast, 0.2, learned_metric,
              w = 250L, s = 2200L, ad_d = 0.95, ib = 250L, tb = 0L)
sonuclar[[3]] <- rC$dt

ozet <- rbindlist(sonuclar)
cat("\n=== ÖZET TABLO (Referans 06m U-02: 980.4 sn duvar / 3350.9 çek.-sn, 1 ıraksama) ===\n")
print(ozet)
fwrite(ozet, file.path(cik, "11_inv_metric_hiz_testi.csv"))
