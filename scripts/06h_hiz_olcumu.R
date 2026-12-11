# 06h_hiz_olcumu.R
# Benzetimin süre ve maliyet tahmini için hız ölçümü (kullanıcının isteği, 10.12.2026).
# YALNIZ YAPAY VERİ: gerçek ATLAS/GLASS verisi okunmaz (yalnız ham verinin SHA-256'sı denetlenir).
#
# Ölçülenler (ön kaydın ayarlarıyla):
#   1. Temel modelin (stan/temel_model.stan) bir uyumu: 4 zincir × 1000 ısınma + 1000 örnek,
#      gerçek boyutta yapay eğitim verisinde (2005–2014). Zincir başına süre = çekirdek-saniye.
#   2. Parçacık süzgeci (Bölüm 5.2): 200 sonsal çekiliş × 1000 parçacık, 2005–2025, bütün seriler.
#      Süre önce az sayıda çekilişte ölçülür, 200'e doğrusal ölçeklenir.
#
# Kullanım: Rscript scripts/06h_hiz_olcumu.R <ulke_sayisi> <isinma> <ornek> <zincir> <suzgec_cekilis>
#   deneme: Rscript scripts/06h_hiz_olcumu.R 15 100 100 1 2
#   tam:    Rscript scripts/06h_hiz_olcumu.R 15 1000 1000 4 20

set.seed(20261215)
suppressMessages({ library(data.table); library(digest); library(cmdstanr); library(posterior); library(matrixStats); library(parallel) })

arg <- commandArgs(trailingOnly = TRUE)
I_ULKE  <- if (length(arg) >= 1) as.integer(arg[1]) else 15L
ISINMA  <- if (length(arg) >= 2) as.integer(arg[2]) else 1000L
ORNEK   <- if (length(arg) >= 3) as.integer(arg[3]) else 1000L
ZINCIR  <- if (length(arg) >= 4) as.integer(arg[4]) else 4L
SZ_CEK  <- if (length(arg) >= 5) as.integer(arg[5]) else 20L
MODEL   <- if (length(arg) >= 6) arg[6] else "temel_model"      # stan/<MODEL>.stan
SUZGEC  <- if (length(arg) >= 7) arg[7] else "R"                # R, cpp ya da hizli
INIT    <- if (length(arg) >= 8) as.numeric(arg[8]) else NULL   # başlangıç aralığı (yoksa Stan varsayılanı 2)
ADAPT   <- if (length(arg) >= 9) as.numeric(arg[9]) else 0.8    # adapt_delta
PARCACIK <- 1000L

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cik <- file.path(kok, "output", "06h_hiz_olcumu")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
etiket <- sprintf("%s_I%d_w%d_s%d_c%d_%s%s%s", MODEL, I_ULKE, ISINMA, ORNEK, ZINCIR, SUZGEC, if (is.null(INIT)) "" else paste0("_init", INIT),
                  if (ADAPT == 0.8) "" else paste0("_ad", ADAPT))

# ---- 1. Yapay veri (yapı ön kayıttaki gibi; değerler uydurma) ------------------------------
gruplar <- data.table(
  grup = c(sprintf("Acinetobacter_%d", 1:3), sprintf("Ecoli_%d", 1:5), sprintf("Kpneu_%d", 1:4),
           sprintf("Paer_%d", 1:5), sprintf("Efaecalis_%d", 1:3), sprintf("Efaecium_%d", 1:3),
           "MRSA", sprintf("Spneu_%d", 1:2)),
  tur = c(rep("Acinetobacter", 3), rep("Ecoli", 5), rep("Kpneu", 4), rep("Paer", 5),
          rep("Efaecalis", 3), rep("Efaecium", 3), "Saureus", rep("Spneu", 2)))
G <- nrow(gruplar)                                 # 26
gruplar[, gram_negatif := tur %in% c("Ecoli", "Kpneu", "Paer")]
gruplar[, bagli := tur == "Acinetobacter"]
gruplar[, free_idx := ifelse(bagli, 0L, cumsum(!bagli))]
YILLAR <- 2005:2025; EGITIM_SON <- 2014L

# Gerçek parametreler (uydurma, makul büyüklükte)
m_g <- rnorm(G, -1.5, 1); tau_g <- 1
delta_g <- rnorm(G, 0.02, 0.05); s_u <- 0.03; s_v <- 0.03
sig_eta <- exp(rnorm(G, log(0.15), 0.3)); sig_eps <- exp(rnorm(G, log(0.25), 0.3)); nu_g <- runif(G, 4, 10)
u_i <- rnorm(I_ULKE, 0, s_u)

seri <- CJ(ulke = seq_len(I_ULKE), g = seq_len(G))
seri <- seri[runif(.N) < 0.95]                     # her ülke grupların ~%95'ini raporlar
seri[, ilk_yil := ifelse(gruplar$bagli[g], 2012L, 2005L)]
seri[, s := .I]; S <- nrow(seri)
seri[, v_s := rnorm(.N, 0, s_v)]
seri[, d_s := delta_g[g] + u_i[ulke] + v_s]
seri[, N_taban := pmax(5, round(rlnorm(.N, log(150), 1.2)))]

hucre <- seri[, .(yil = ilk_yil:2025), by = .(s, ulke, g, ilk_yil, d_s, N_taban)]
setorder(hucre, s, yil)
hucre[, mu := {
  m <- numeric(.N); m[1] <- rnorm(1, m_g[g[1]], tau_g)
  if (.N > 1) for (t in 2:.N) m[t] <- m[t - 1] + d_s[1] + rnorm(1, 0, sig_eta[g[1]])
  m }, by = s]
hucre[, theta := mu + sig_eps[g] * rt(.N, df = nu_g[g])]
hucre[, N := pmax(1L, as.integer(round(N_taban * exp(rnorm(.N, 0, 0.1)))))]
hucre[, R := rbinom(.N, N, plogis(theta))]
hucre[, gozlendi := runif(.N) > 0.03]              # %3 eksik hücre

# ---- 2. Stan verisi (eğitim: ilk yıl .. 2014) --------------------------------------------
egit <- hucre[yil <= EGITIM_SON]
egit[, l := .I]
T_s <- egit[, .N, by = s][order(s), N]
pos <- c(1L, head(cumsum(T_s), -1) + 1L)
ob <- egit[gozlendi == TRUE]
stan_veri <- list(
  S = S, G = G, I = I_ULKE, g_of = seri$g, i_of = seri$ulke, T_s = T_s, pos = pos, L = nrow(egit),
  K = nrow(ob), obs_idx = ob$l, R = ob$R, N = ob$N,
  G_free = sum(!gruplar$bagli), free_idx = gruplar$free_idx,
  G_gn = sum(gruplar$gram_negatif), gn_idx = gruplar[gram_negatif == TRUE, free_idx])
# v2 (Kalman) için gözlemlerin seri ve zaman sırası (öteki modeller bu alanları yok sayar)
ob_n <- ob[, .N, by = s][data.table(s = seq_len(S)), on = "s"][is.na(N), N := 0L][order(s), N]
stan_veri$ob_n <- ob_n
stan_veri$ob_bas <- as.integer(c(1L, head(cumsum(ob_n), -1) + 1L))
stan_veri$ob_t <- as.integer(ob$yil - ob$ilk_yil + 1L)
stan_veri$ob_g <- as.integer(ob$g)                  # v3, v5 için gözlemin grubu
# v5h ve e1 için ön koşullandırma sabitleri (veriden; dağılımı değiştirmez)
emp_se <- sqrt(1 / (ob$R + 0.5) + 1 / (ob$N - ob$R + 0.5))
stan_veri$theta_hat <- log((ob$R + 0.5) / (ob$N - ob$R + 0.5))
stan_veri$theta_se <- if (grepl("_e1", MODEL)) emp_se else pmin(emp_se, 0.5)
cat(sprintf("Yapay veri: %d ülke, %d seri, %d gizli durum, %d gözlem (eğitim)\n", I_ULKE, S, nrow(egit), nrow(ob)))

# ---- 3. Uyum ve süre ------------------------------------------------------------------------
mod <- cmdstan_model(file.path(kok, "stan", paste0(MODEL, ".stan")), quiet = TRUE,
                     stanc_options = if (MODEL %in% c("temel_model_v5h", "temel_model_e1")) list("O1") else list())
cikti_klasoru <- file.path(tempdir(), etiket); dir.create(cikti_klasoru, showWarnings = FALSE)
t0 <- Sys.time()
fit <- mod$sample(data = stan_veri, chains = ZINCIR, parallel_chains = ZINCIR,
                  iter_warmup = ISINMA, iter_sampling = ORNEK, seed = 20261215,
                  refresh = 0, show_messages = FALSE, output_dir = cikti_klasoru,
                  init = if (is.null(INIT)) NULL else INIT, adapt_delta = ADAPT)
duvar_sn <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
zt <- fit$time()$chains
csv_mb <- sum(file.size(fit$output_files())) / 1e6

ust_hiyer <- if (grepl("_e1", MODEL)) c("S_bar", "omega_S", "mu_rho", "omega_rho") else c("sigma_eta_bar", "sigma_eps_bar", "omega_eta", "omega_eps")
ust <- c(ust_hiyer, "s_u", "s_v", "delta_g", "m_g", "tau_g", "sigma_eta", "sigma_eps", "nu")
ozet_ust <- fit$summary(variables = ust, "rhat", "ess_bulk", "ess_tail")
diag <- fit$diagnostic_summary(quiet = TRUE)
# Parametre ailelerine göre teşhis (yakınsama sorununun yeri)
oz <- as.data.table(fit$summary(NULL, "rhat", "ess_bulk", "ess_tail"))
oz[, aile := sub("\\[.*$", "", variable)]
aile_ozet <- oz[aile != "lp__", .(n = .N, en_buyuk_rhat = round(max(rhat, na.rm = TRUE), 4),
                                  en_kucuk_ess_bulk = round(min(ess_bulk, na.rm = TRUE)),
                                  en_kucuk_ess_tail = round(min(ess_tail, na.rm = TRUE))), by = aile]
aile_ozet[, etiket := etiket]
tum_rhat <- max(oz[aile != "lp__", rhat], na.rm = TRUE)
tum_ess_bulk <- min(oz[aile != "lp__", ess_bulk], na.rm = TRUE)
tum_ess_tail <- min(oz[aile != "lp__", ess_tail], na.rm = TRUE)
fwrite(aile_ozet, file.path(cik, "02_aile_teshisi.csv"), append = file.exists(file.path(cik, "02_aile_teshisi.csv")))
print(aile_ozet)
# Üst parametrelerin sonsal özeti ve gerçek değerleri (yazılışlar arası denklik kontrolü için)
ust2 <- c(ust_hiyer, "s_u", "s_v", "sigma_eta", "sigma_eps", "nu", "m_g", "tau_g", "delta_g")
uo <- as.data.table(fit$summary(variables = ust2, "mean", "sd", "mcse_mean", "rhat", "ess_bulk"))
uo[, gidx := suppressWarnings(as.integer(sub("^.*\\[([0-9]+)\\]$", "\\1", variable)))]
uo[, aile := sub("\\[.*$", "", variable)]
uo[, gercek := NA_real_]
uo[aile == "s_u", gercek := s_u]; uo[aile == "s_v", gercek := s_v]
uo[aile == "sigma_eta", gercek := sig_eta[gidx]]
uo[aile == "sigma_eps", gercek := sig_eps[gidx]]
uo[aile == "nu", gercek := nu_g[gidx]]
uo[aile == "m_g", gercek := m_g[gidx]]
uo[aile == "tau_g", gercek := tau_g]
uo[aile == "delta_g", gercek := delta_g[gidx]]
uo[, bagli_grup := !is.na(gidx) & gidx %in% which(gruplar$bagli)]   # Acinetobacter: modelde bağlı, veride serbest üretildi
uo[, etiket := etiket]
fwrite(uo, file.path(cik, "04_ust_parametre_ozeti.csv"), append = file.exists(file.path(cik, "04_ust_parametre_ozeti.csv")))
# Denklik kontrolü 2 (notlar/32 Bölüm 8): ortalama, SS, %5 ve %95 nicelikleri ve MCSE'leri; üst parametreler ve v_raw
ozet2 <- function(vars) as.data.table(fit$summary(variables = vars, mean = mean, sd = sd, mcse_mean = mcse_mean,
  q05 = ~quantile(.x, 0.05), q95 = ~quantile(.x, 0.95),
  mcse_q05 = ~mcse_quantile(.x, 0.05), mcse_q95 = ~mcse_quantile(.x, 0.95), rhat = rhat, ess_bulk = ess_bulk))
uo2 <- merge(ozet2(ust2), uo[, .(variable, aile, gidx, gercek, bagli_grup)], by = "variable")
uo2[, etiket := etiket]
fwrite(uo2, file.path(cik, "04b_ust_parametre_ozeti.csv"), append = file.exists(file.path(cik, "04b_ust_parametre_ozeti.csv")))
vo <- ozet2("v_raw")[, etiket := etiket]
fwrite(vo, file.path(cik, "06_vraw_ozeti.csv"), append = file.exists(file.path(cik, "06_vraw_ozeti.csv")))
ss <- fit$sampler_diagnostics(format = "draws_df")
ort_derinlik <- mean(ss$treedepth__); ort_adim <- mean(ss$n_leapfrog__); ort_adim_boyu <- mean(ss$stepsize__)

# ---- 4. Parçacık süzgeci (Bölüm 5.2) --------------------------------------------------------
dr <- fit$draws(variables = c("m_g", "tau_g", "delta_g", "s_u", "s_v", "u_raw", "v_raw",
                              "sigma_eta", "sigma_eps", "nu"), format = "draws_matrix")
cek_id <- sample(nrow(dr), min(SZ_CEK, nrow(dr)))

tum <- hucre[, .(s, g, ulke, yil, N, R, gozlendi)]
Nm <- dcast(tum, s ~ yil, value.var = "N")[order(s)]; Nm <- as.matrix(Nm[, -1])
Rm <- dcast(tum, s ~ yil, value.var = "R")[order(s)]; Rm <- as.matrix(Rm[, -1])
Om <- dcast(tum, s ~ yil, value.var = "gozlendi")[order(s)]; Om <- as.matrix(Om[, -1])
Om[is.na(Om)] <- FALSE
ilk <- seri$ilk_yil; gs <- seri$g; is_ <- seri$ulke
emp_logit <- function(R, N) log((R + 0.5) / (N - R + 0.5))

suzgec_tek <- function(k) {
  d <- setNames(as.numeric(dr[k, ]), colnames(dr))
  col <- function(nm, idx) unname(d[paste0(nm, "[", idx, "]")])
  ds <- col("delta_g", gs) + unname(d["s_u"]) * col("u_raw", is_) + unname(d["s_v"]) * col("v_raw", seq_len(S))
  se <- col("sigma_eta", gs); sp <- col("sigma_eps", gs); nu <- col("nu", gs)
  mu <- matrix(NA_real_, S, PARCACIK)
  top <- matrix(0, S, length(YILLAR)); top2 <- top
  for (j in seq_along(YILLAR)) {
    y <- YILLAR[j]
    bas <- which(ilk == y)
    if (length(bas)) mu[bas, ] <- rnorm(length(bas) * PARCACIK, col("m_g", gs[bas]), col("tau_g", gs[bas]))
    ak <- which(ilk < y)
    if (length(ak)) mu[ak, ] <- mu[ak, ] + ds[ak] + se[ak] * matrix(rnorm(length(ak) * PARCACIK), length(ak))
    act <- which(ilk <= y)
    th <- mu[act, , drop = FALSE] + sp[act] * matrix(rt(length(act) * PARCACIK, df = rep(nu[act], PARCACIK)), length(act))
    p <- plogis(th); Nj <- Nm[act, j]
    if (y >= 2015) {                               # tahmin dağılımı (bir adım ileri)
      Rt <- matrix(rbinom(length(p), rep(Nj, PARCACIK), p), length(act))
      yt <- emp_logit(Rt, Nj)
      top[act, j] <- rowMeans(yt); top2[act, j] <- rowMeans(yt^2)
    }
    gz <- which(Om[act, j]); if (!length(gz)) next
    a <- act[gz]
    w <- matrix(dbinom(rep(Rm[a, j], PARCACIK), rep(Nm[a, j], PARCACIK), p[gz, , drop = FALSE], log = TRUE), length(a))
    mx <- rowMaxs(w); mx[!is.finite(mx)] <- 0
    w <- exp(w - mx); w[!is.finite(w)] <- 0
    bos <- rowSums(w) == 0; if (any(bos)) w[bos, ] <- 1     # bütün parçacıklar olanaksızsa eşit ağırlık
    cw <- rowCumsums(w); cw <- cw / cw[, PARCACIK]          # son sütun tam 1: satırlar arası sıra korunur
    nr <- length(a)
    off <- (seq_len(nr) - 1)
    U <- as.vector(t((runif(nr) + matrix(0:(PARCACIK - 1), nr, PARCACIK, byrow = TRUE)) / PARCACIK + off))
    C <- as.vector(t(cw + off))
    idx <- findInterval(U, C, left.open = TRUE) + 1L
    kol <- pmin(pmax(idx - rep(off, each = PARCACIK) * PARCACIK, 1L), PARCACIK)
    mu[a, ] <- matrix(mu[cbind(rep(a, each = PARCACIK), kol)], nr, PARCACIK, byrow = TRUE)
  }
  list(top = top, top2 = top2)
}

suzgec_tek_R <- suzgec_tek
dogrulama <- NULL
if (SUZGEC %in% c("cpp", "hizli")) {
  if (SUZGEC == "cpp") Rcpp::sourceCpp(file.path(kok, "R", "suzgec.cpp")) else Rcpp::sourceCpp(file.path(kok, "R", "suzgec_hizli.cpp"))
  suzgec_tek <- function(k) {
    d <- setNames(as.numeric(dr[k, ]), colnames(dr))
    col <- function(nm, idx) unname(d[paste0(nm, "[", idx, "]")])
    ds <- col("delta_g", gs) + unname(d["s_u"]) * col("u_raw", is_) + unname(d["s_v"]) * col("v_raw", seq_len(S))
    argl <- list(ilk - min(YILLAR), match(2015L, YILLAR) - 1L, Nm, Rm, Om * 1L,
                 col("m_g", gs), col("tau_g", gs), ds, col("sigma_eta", gs), col("sigma_eps", gs), col("nu", gs),
                 PARCACIK)
    if (SUZGEC == "hizli") do.call(suzgec_hizli, c(argl, list(20261215 + k))) else do.call(suzgec_cpp, argl)
  }
}
if (SUZGEC %in% c("cpp", "hizli")) {              # C++ ile R sürümünün aynı dağılımı verdiğinin denetimi
  a <- suzgec_tek_R(cek_id[1]); b <- suzgec_tek(cek_id[1])
  tj <- which(YILLAR >= 2015)
  E_a <- a$top[, tj]; E_b <- b$top[, tj]
  SD_a <- sqrt(pmax(a$top2[, tj] - E_a^2, 0)); SD_b <- sqrt(pmax(b$top2[, tj] - E_b^2, 0))
  ok <- is.finite(E_a) & is.finite(E_b) & SD_a > 0
  dogrulama <- data.table(korelasyon_E = cor(E_a[ok], E_b[ok]), korelasyon_SD = cor(SD_a[ok], SD_b[ok]),
                          ort_fark_E_SD_cinsinden = mean((E_b[ok] - E_a[ok]) / SD_a[ok]),
                          ort_SD_orani = mean(SD_b[ok] / SD_a[ok]), hucre = sum(ok))
  print(dogrulama)
  fwrite(cbind(etiket = etiket, dogrulama), file.path(cik, "03_suzgec_cpp_dogrulama.csv"),
         append = file.exists(file.path(cik, "03_suzgec_cpp_dogrulama.csv")))
}
cekirdek <- min(4L, detectCores(logical = FALSE))
t1 <- Sys.time(); invisible(suzgec_tek(cek_id[1])); tek_cekilis_sn <- as.numeric(difftime(Sys.time(), t1, units = "secs"))
t2 <- Sys.time(); invisible(mclapply(cek_id, suzgec_tek, mc.cores = cekirdek))
paralel_sn <- as.numeric(difftime(Sys.time(), t2, units = "secs"))

# ---- 5. Sonuç -------------------------------------------------------------------------------
sonuc <- data.table(
  etiket = etiket, ulke = I_ULKE, seri = S, gizli = nrow(egit), gozlem = nrow(ob),
  isinma = ISINMA, ornek = ORNEK, zincir = ZINCIR,
  uyum_duvar_sn = round(duvar_sn, 1),
  zincir_sn_ort = round(mean(zt$total), 1), zincir_sn_en_buyuk = round(max(zt$total), 1),
  uyum_cekirdek_sn = round(sum(zt$total), 1),
  csv_mb = round(csv_mb, 1), model = MODEL, suzgec = SUZGEC,
  ort_agac_derinligi = round(ort_derinlik, 2), ort_sicrama = round(ort_adim), ort_adim_boyu = round(ort_adim_boyu, 4),
  iraksama = sum(diag$num_divergent),
  tum_en_buyuk_rhat = round(tum_rhat, 4), tum_en_kucuk_ess_bulk = round(tum_ess_bulk), tum_en_kucuk_ess_tail = round(tum_ess_tail), en_buyuk_rhat = round(max(ozet_ust$rhat, na.rm = TRUE), 4),
  en_kucuk_ess_bulk = round(min(ozet_ust$ess_bulk, na.rm = TRUE)),
  suzgec_tek_cekilis_sn = round(tek_cekilis_sn, 2),
  suzgec_200_cekilis_cekirdek_sn = round(200 * tek_cekilis_sn, 1),
  suzgec_paralel_cekilis = length(cek_id), suzgec_paralel_cekirdek = cekirdek,
  suzgec_paralel_sn = round(paralel_sn, 1))
print(t(sonuc))
dosya <- file.path(cik, "01_olcumler.csv")
fwrite(sonuc, dosya, append = file.exists(dosya))
writeLines(c(sprintf("Betik: scripts/06h_hiz_olcumu.R  Tarih: %s  Etiket: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), etiket),
             "Tohum: 20261215", "YALNIZ YAPAY VERİ", capture.output(sessionInfo())),
           file.path(cik, sprintf("99_oturum_%s.txt", etiket)))
unlink(cikti_klasoru, recursive = TRUE)
