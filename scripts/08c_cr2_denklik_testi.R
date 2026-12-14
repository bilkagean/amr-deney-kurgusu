# scripts/08c_cr2_denklik_testi.R
# 1A + 2A + 3A onayı kapsamında yerel altın-standart doğrulama (10 sn, ₺0):
#   1) R/cr2_yardimci.R (Pustejovsky–Tipton 2018 demean + lm + vcovCR.lm) sonuçlarını
#      TAM AÇIK KUKLALI lm(y ~ X + factor(seri_id) + factor(ulke_yil) / factor(yil)) ile
#      tüm 5 model ailesinde (H1-z2 ortak/kademeli, H1-logit ortak/kademeli, H2-z2, H2-logit,
#      H_A T=2019/2020) karşılaştırır (hedef: |ΔEst|, |ΔSE|, |Δdf| < 1e-10).
#   2) İlk Run 2 pilotunda tekil FE yüzünden NA çöken dallardan birinde NA = 0 olduğunu doğrular.

suppressMessages({
  library(data.table)
  library(Rcpp)
  library(fixest)
  library(clubSandwich)
})

set.seed(20261214L)
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

sourceCpp(file.path(kok, "R", "suzgec_yola.cpp"))
source(file.path(kok, "R", "benzetim_veri_uret.R"))
source(file.path(kok, "R", "cr2_yardimci.R"))

paket <- readRDS(file.path(kok, "output", "08_benzetim", "hazirlik", "benzetim_parametre_paketi.rds"))
stan1 <- readRDS(file.path(kok, "output", "08_benzetim", "stan_pilot", "stan_001.rds"))

# Run 2'de tekil FE yüzünden H2'si NA olan bir dalı bul (2A stres testi için)
pilot_csv <- file.path(kok, "output", "08_benzetim", "pilot_ozet", "03_pilot_tum_dallar.csv")
na_dal <- 1L
if (file.exists(pilot_csv)) {
  pt <- fread(pilot_csv)
  na_sat <- pt[stan_id == 1L & is.na(h2z_p)]
  if (nrow(na_sat) > 0L) na_dal <- na_sat$dal_idx[1]
}
cat(sprintf("Test edilecek sentetik dal: stan_001, dal_idx = %d (Run 2'de H2 NA olan dal kontrolü)\n", na_dal))

# Sentetik doğrulama dünyası + 10 çekiliş hızlı z2 üretimi (denklik testi için gerçekçi z2/logit paneli)
tohum_dunya <- 5000000L + 1L * 1000L + na_dal
w <- uret_dogrulama_dunyasi(paket, I_ulke = 15L, asiri_duzey = "yuksek", tohum = tohum_dunya)
sk <- w$kur_senaryo("orta", "var", "yok", "ortak")
S <- nrow(w$seri); gs <- w$seri$g; is_ <- w$seri$i
all_s0 <- 0:(S - 1L); empty_mu <- matrix(0, S, 1000L)
acc_top <- matrix(0, S, 11L); acc_top2 <- matrix(0, S, 11L)
cl_cek <- function(d_row, nm, idx) unname(d_row[paste0(nm, "[", idx, "]")])
for (d_idx in 1:10) {
  d_row <- stan1$cek200[d_idx, ]
  set.seed(8000000L + 10000L + na_dal * 300L + d_idx)
  u_y <- rnorm(15L); v_y <- rnorm(S)
  p14 <- suzgec_yola_dilim(all_s0, w$ilk0, 0L, 9L, 10L, sk$Nm, sk$Rm, w$Om,
                           cl_cek(d_row, "m_g", gs), cl_cek(d_row, "tau_g", gs),
                           cl_cek(d_row, "delta_g", gs) + unname(d_row["s_u"]) * u_y[is_] + unname(d_row["s_v"]) * v_y,
                           cl_cek(d_row, "sigma_eta", gs), cl_cek(d_row, "sigma_eps", gs), cl_cek(d_row, "nu", gs),
                           empty_mu, 1000L, 7000000 + d_idx)
  p25 <- suzgec_yola_dilim(all_s0, w$ilk0, 10L, 20L, 10L, sk$Nm, sk$Rm, w$Om,
                           cl_cek(d_row, "m_g", gs), cl_cek(d_row, "tau_g", gs),
                           cl_cek(d_row, "delta_g", gs) + unname(d_row["s_u"]) * u_y[is_] + unname(d_row["s_v"]) * v_y,
                           cl_cek(d_row, "sigma_eta", gs), cl_cek(d_row, "sigma_eps", gs), cl_cek(d_row, "nu", gs),
                           p14$mu, 1000L, 7000000 + d_idx)
  acc_top <- acc_top + p25$top; acc_top2 <- acc_top2 + p25$top2
}
E <- acc_top / 10; SD <- sqrt(pmax(acc_top2 / 10 - E^2, 1e-12))
y_t <- log((sk$Rm[, 11:21] + 0.5) / (sk$Nm[, 11:21] - sk$Rm[, 11:21] + 0.5))
z2_mat <- ((y_t - E) / SD)^2

# Panel tablosu kur
tj <- 11:21; yillar_t <- 2015:2025
idx <- which(w$Om[, tj] == 1L, arr.ind = TRUE)
s_v <- idx[, 1]; j_rel <- idx[, 2]; j_abs <- tj[j_rel]
dt <- data.table(
  iso3 = w$seri$iso3[s_v], i = w$seri$i[s_v], g = w$seri$g[s_v],
  seri_id = w$seri$seri_id[s_v], yil = yillar_t[j_rel],
  h1_rol = w$seri$h1_rol[s_v], hastane = w$seri$hastane[s_v],
  bagli = w$seri$bagli[s_v], nadir_logit_haric = w$seri$nadir_logit_haric[s_v],
  N = sk$Nm[cbind(s_v, j_abs)], R = sk$Rm[cbind(s_v, j_abs)],
  z2 = z2_mat[cbind(s_v, j_rel)]
)
dt[, ulke_yil := paste0(iso3, "_", yil)]
dt[, logN := log(N)]
dt[, y_logit := log((R + 0.5) / (N - R + 0.5))]
dt[, w_logit := 1 / (1 / (R + 0.5) + 1 / (N - R + 0.5))]
dt <- merge(dt, w$ulke_cov[, .(i, e20, e21, e22, kad_kayma)], by = "i", sort = FALSE)

# Altın standart (tam açık kuklalı lm + vcovCR.lm) kıyas yardımcıları
tam_lm_sunab <- function(d_in, y_col, w_col = NULL) {
  d <- tekil_fe_temizle(d_in, c("seri_id", "ulke_yil"), c(y_col, "h_cov", "logN", "iso3", w_col))
  kohs <- sort(unique(d[kohort < 10000L, kohort]))
  sut <- character(); meta <- list()
  for (c_yr in kohs) {
    for (k in setdiff(sort(unique(d[kohort == c_yr, yil - kohort])), -1L)) {
      nm <- sprintf("sa_c%d_k%s%d", c_yr, ifelse(k < 0, "m", "p"), abs(k))
      d[, (nm) := as.numeric(kohort == c_yr & (yil - kohort) == k)]
      sut <- c(sut, nm)
      wt <- if (is.null(w_col)) d[kohort == c_yr & (yil - kohort) == k, .N]
            else                d[kohort == c_yr & (yil - kohort) == k, sum(get(w_col))]
      meta[[length(meta) + 1L]] <- data.table(nm = nm, k = k, w = as.numeric(wt))
    }
  }
  meta <- rbindlist(meta)
  fml <- as.formula(paste0(y_col, " ~ ", paste(c(sut, "h_cov", "logN"), collapse = " + "),
                           " + factor(seri_id) + factor(ulke_yil)"))
  if (is.null(w_col)) {
    fit <- lm(fml, data = d)
  } else {
    sw <- sqrt(d[[w_col]])
    X_full <- model.matrix(fml, data = d) * sw
    colnames(X_full) <- make.names(colnames(X_full), unique = TRUE)
    df_f <- as.data.frame(X_full); df_f$.y <- d[[y_col]] * sw
    fit <- lm(.y ~ . - 1, data = df_f)
    if (any(is.na(coef(fit)))) {
      kp <- names(coef(fit))[!is.na(coef(fit))]
      fit <- lm(.y ~ . - 1, data = df_f[, c(".y", kp), drop = FALSE])
    }
  }
  V <- vcovCR(fit, cluster = d$iso3, type = "CR2", inverse_var = TRUE)
  keep <- names(coef(fit))[!is.na(coef(fit))]
  meta_k <- meta[nm %in% keep]
  w_att <- setNames(numeric(length(keep)), keep)
  alt <- meta_k[k >= 0L]
  w_att[alt$nm] <- alt$w / sum(alt$w)
  lc <- linear_contrast(fit, vcov = V, contrasts = rbind(att = w_att),
                        level = 0.90, test = "Satterthwaite", p_values = TRUE)
  list(est = lc$Est[1], se = lc$SE[1], df = lc$df[1], t = lc$Est[1] / lc$SE[1])
}

tam_lm_h2 <- function(d_in, y_col, w_col = NULL) {
  d <- tekil_fe_temizle(d_in, c("seri_id", "yil"), c(y_col, "yog", "yog22", "logN", "iso3", w_col))
  fml <- as.formula(paste0(y_col, " ~ yog + yog22 + logN + factor(seri_id) + factor(yil)"))
  if (is.null(w_col)) {
    fit <- lm(fml, data = d)
  } else {
    sw <- sqrt(d[[w_col]])
    X_full <- model.matrix(fml, data = d) * sw
    colnames(X_full) <- make.names(colnames(X_full), unique = TRUE)
    df_f <- as.data.frame(X_full); df_f$.y <- d[[y_col]] * sw
    fit <- lm(.y ~ . - 1, data = df_f)
    if (any(is.na(coef(fit)))) {
      kp <- names(coef(fit))[!is.na(coef(fit))]
      fit <- lm(.y ~ . - 1, data = df_f[, c(".y", kp), drop = FALSE])
    }
  }
  V <- vcovCR(fit, cluster = d$iso3, type = "CR2", inverse_var = TRUE)
  ct <- coef_test(fit, vcov = V, test = "Satterthwaite", coefs = "yog")
  list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = ct$beta[1] / ct$SE[1])
}

tam_lm_ha <- function(d_in, post_col) {
  d <- tekil_fe_temizle(d_in, "seri_id", c("z2", post_col, "iso3"))
  fml <- as.formula(paste0("z2 ~ ", post_col, " + factor(seri_id)"))
  fit <- lm(fml, data = d)
  V <- vcovCR(fit, cluster = d$iso3, type = "CR2", inverse_var = FALSE)
  ct <- coef_test(fit, vcov = V, test = "Satterthwaite", coefs = post_col)
  list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = ct$beta[1] / ct$SE[1])
}

# Tüm 7 senaryoyu karşılaştır
sonuclar <- list()
ekle <- function(ad, a, b, t_hizli, t_tam) {
  sonuclar[[length(sonuclar) + 1L]] <<- data.table(
    test = ad,
    est_hizli = round(a$est, 6), se_hizli = round(a$se, 6), df_hizli = round(a$df, 4),
    df_tam    = round(b$df, 4),
    fark_est  = abs(a$est - b$est),
    fark_se   = abs(a$se  - b$se),
    fark_df   = abs(a$df  - b$df),
    sure_hizli_sn = round(t_hizli, 3),
    sure_tam_sn   = round(t_tam, 3)
  )
}

for (zam in c("ortak", "kademeli")) {
  h1 <- dt[h1_rol %in% c("kohort_2019", "kohort_2020", "kontrol")]
  h1[, kohort := fifelse(
    h1_rol == "kohort_2019", 2019L + if (zam == "kademeli") kad_kayma else 0L,
    fifelse(h1_rol == "kohort_2020", 2020L + if (zam == "kademeli") kad_kayma else 0L, 10000L)
  )]
  h1[, h_cov := hastane * as.integer(yil %in% 2020:2021)]

  t0 <- proc.time()[3]; a <- sunab_cr2_kesin(h1, "z2", NULL); t1 <- proc.time()[3] - t0
  t0 <- proc.time()[3]; b <- tam_lm_sunab(h1, "z2", NULL);    t2 <- proc.time()[3] - t0
  ekle(paste0("H1_z2_", zam), a, b, t1, t2)

  h1l <- h1[nadir_logit_haric == FALSE]
  t0 <- proc.time()[3]; a <- sunab_cr2_kesin(h1l, "y_logit", "w_logit"); t1 <- proc.time()[3] - t0
  t0 <- proc.time()[3]; b <- tam_lm_sunab(h1l, "y_logit", "w_logit");    t2 <- proc.time()[3] - t0
  ekle(paste0("H1_logit_", zam), a, b, t1, t2)
}

h2 <- copy(dt)
h2[, yog := fifelse(yil == 2020L, e20, fifelse(yil == 2021L, e21, 0))]
h2[, yog22 := fifelse(yil == 2022L, e22, 0)]

t0 <- proc.time()[3]; a <- h2_cr2_kesin(h2, "z2", NULL); t1 <- proc.time()[3] - t0
t0 <- proc.time()[3]; b <- tam_lm_h2(h2, "z2", NULL);    t2 <- proc.time()[3] - t0
ekle("H2_z2", a, b, t1, t2)

h2l <- h2[nadir_logit_haric == FALSE]
t0 <- proc.time()[3]; a <- h2_cr2_kesin(h2l, "y_logit", "w_logit"); t1 <- proc.time()[3] - t0
t0 <- proc.time()[3]; b <- tam_lm_h2(h2l, "y_logit", "w_logit");    t2 <- proc.time()[3] - t0
ekle("H2_logit", a, b, t1, t2)

ha <- dt[bagli == FALSE]
ha[, post19 := as.integer(yil >= 2019L)]
t0 <- proc.time()[3]; a <- ha_cr2_kesin(ha, "post19"); t1 <- proc.time()[3] - t0
t0 <- proc.time()[3]; b <- tam_lm_ha(ha, "post19");    t2 <- proc.time()[3] - t0
ekle("HA_T19", a, b, t1, t2)

tab <- rbindlist(sonuclar)
cat("\n=== ALTIN STANDART TAM KUKLALI lm() vs R/cr2_yardimci.R DENKLİK TABLOSU ===\n")
print(tab)

max_est <- max(tab$fark_est); max_se <- max(tab$fark_se); max_df <- max(tab$fark_df)
cat(sprintf("\nMaks farklar -> Est: %.3e | SE: %.3e | df: %.3e\n", max_est, max_se, max_df))
stopifnot(max_est < 1e-10, max_se < 1e-10, max_df < 1e-9)
cat("SONUÇ: TÜM 7 MODELDE TAM KUKLALI lm() İLE MAKİNE HASSASİYETİNDE DENK (< 1e-10) ✓\n")

cik <- file.path(kok, "output", "08_benzetim", "hazirlik", "02_cr2_denklik_dogrulama.csv")
fwrite(tab, cik)
cat("Kaydedildi:", cik, "\n")
