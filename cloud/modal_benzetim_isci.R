# cloud/modal_benzetim_isci.R
# Run 2 (Pilot: 10 Stan x 20 dal + 50 vs 200 çekiliş kontrolü) ve
# Run 4a–4b (Ana 96.000: 200 Stan x 20 dal x 24 senaryo) ortak Modal R işçisi.
#
# Tek bir konteyner görevi = 1 bağımsız doğrulama dalı (stan_id, dal_idx):
#   1) Stan kalıbının (stan_XXX.rds) ilk D=50 çekilişini yükler.
#   2) Eğitim ülkelerinden TAMAMEN BAĞIMSIZ 21 yıllık doğrulama dünyası üretir (S-08 Kural 4).
#   3) Yol A kesin dilim süzgeciyle (suzgec_yola.cpp, bit-birebir eşit) 20 benzersiz senaryonun
#      z^2 ve karışım %95 kapsama (f_obs) matrislerini hesaplar (Standart=yok kademeli eşlenir -> 24 hücre).
#   4) Her benzersiz senaryoda kesin feols + clubSandwich CR2 + Satterthwaite (H1-z2, H1-logit,
#      H1 TWFE + did::att_gt, H2-z2, H2-logit, H_A T=2019 & T=2020) çalıştırır (H3-B hariç).
#   5) pilot_50_200=1 ise ayrıca 2 kritik boş hücrede (Standart=yok, COVID=yok, Komp in {yok, var})
#      D=200 çekilişle aynı verileri koşup 50 vs 200 eşleştirilmiş test farklarını döndürür.

suppressMessages({
  library(data.table)
  library(Rcpp)
  library(fixest)
  library(clubSandwich)
  library(did)
})

setDTthreads(1L)
setFixest_nthreads(1L)

# Açık Sun-Abraham tasarım matrisi + kohort-payı ağırlıklı kontrastlar (ön kayıt Bölüm 7.2-7.3)
sunab_acik_hazirla <- function(d, w_col = NULL) {
  d <- copy(d)
  kohs <- sort(unique(d[kohort < 10000L, kohort]))
  sutunlar <- character()
  meta <- list()
  for (c_yr in kohs) {
    rel_yillar <- sort(unique(d[kohort == c_yr, yil - kohort]))
    rel_yillar <- setdiff(rel_yillar, -1L)
    for (k in rel_yillar) {
      nm <- sprintf("sa_c%d_k%s%d", c_yr, ifelse(k < 0, "m", "p"), abs(k))
      d[, (nm) := as.numeric(kohort == c_yr & (yil - kohort) == k)]
      sutunlar <- c(sutunlar, nm)
      wt <- if (is.null(w_col)) d[kohort == c_yr & (yil - kohort) == k, .N]
            else                d[kohort == c_yr & (yil - kohort) == k, sum(get(w_col))]
      meta[[length(meta) + 1L]] <- data.table(nm = nm, kohort = c_yr, k = k, w = as.numeric(wt))
    }
  }
  meta <- rbindlist(meta)
  tumu <- c(sutunlar, "h_cov", "logN")
  list(d = d, sutunlar = tumu, meta = meta)
}

sunab_cr2_calistir <- function(d, y_col, w_col = NULL) {
  sa <- sunab_acik_hazirla(d, w_col = w_col)
  fml <- as.formula(paste0(y_col, " ~ ", paste(sa$sutunlar, collapse = " + "), " | seri_id + ulke_yil"))
  f <- if (is.null(w_col)) feols(fml, data = sa$d, notes = FALSE)
       else                feols(fml, data = sa$d, weights = sa$d[[w_col]], notes = FALSE)

  b <- coef(f)
  keep <- names(b)[!is.na(b)]
  meta_k <- sa$meta[nm %in% keep]
  yap_w <- function(sec) {
    v <- setNames(numeric(length(keep)), keep)
    alt <- meta_k[sec]
    if (nrow(alt) > 0L && sum(alt$w) > 0) v[alt$nm] <- alt$w / sum(alt$w)
    v
  }
  K_list <- list(att = yap_w(meta_k$k >= 0L))
  for (kk in c(-4L, -3L, -2L)) {
    wk <- yap_w(meta_k$k == kk)
    if (sum(abs(wk)) > 0) K_list[[paste0("k_m", abs(kk))]] <- wk
  }
  K_mat <- do.call(rbind, K_list)
  V <- vcovCR(f, cluster = sa$d$iso3, type = "CR2")
  lc <- linear_contrast(f, vcov = V, contrasts = K_mat, level = 0.90, test = "Satterthwaite", p_values = TRUE)

  att_r <- lc[lc$Coef == "att", ]
  t_att <- att_r$Est / att_r$SE
  p_tek <- pt(t_att, df = att_r$df, lower.tail = FALSE)
  pre_r <- lc[lc$Coef != "att", ]
  max_pre_ci90 <- if (nrow(pre_r) > 0L) max(abs(c(pre_r$CI_L, pre_r$CI_U)), na.rm = TRUE) else NA_real_

  list(est = att_r$Est, se = att_r$SE, df = att_r$df, t = t_att, p_tek = p_tek, max_pre_ci90 = max_pre_ci90)
}

# Tek bir benzersiz veri dünyasında tüm H1 / H2 / H_A testlerini koş
testleri_kos <- function(w, Nm, Rm, z2_mat, fobs_mat, zamanlama, sadece_z2 = FALSE) {
  S <- nrow(w$seri)
  tj <- 11:21 # 2015–2025 (1-indeksli sütunlar)
  yillar_t <- 2015:2025

  # Test paneli tablosu (yalnız gözlenen hücreler)
  idx <- which(w$Om[, tj] == 1L, arr.ind = TRUE)
  s_v <- idx[, 1]; j_rel <- idx[, 2]; j_abs <- tj[j_rel]
  dt <- data.table(
    s = s_v,
    iso3 = w$seri$iso3[s_v],
    i = w$seri$i[s_v],
    g = w$seri$g[s_v],
    seri_id = w$seri$seri_id[s_v],
    yil = yillar_t[j_rel],
    h1_rol = w$seri$h1_rol[s_v],
    hastane = w$seri$hastane[s_v],
    bagli = w$seri$bagli[s_v],
    nadir_logit_haric = w$seri$nadir_logit_haric[s_v],
    N = Nm[cbind(s_v, j_abs)],
    R = Rm[cbind(s_v, j_abs)],
    z2 = z2_mat[cbind(s_v, j_rel)],
    f_obs = fobs_mat[cbind(s_v, j_rel)]
  )
  dt[, ulke_yil := paste0(iso3, "_", yil)]
  dt[, logN := log(N)]
  dt[, y_logit := log((R + 0.5) / (N - R + 0.5))]
  dt[, w_logit := 1 / (1 / (R + 0.5) + 1 / (N - R + 0.5))]
  dt[, kapsar95 := as.integer(f_obs >= 0.025 & f_obs <= 0.975)]
  dt <- merge(dt, w$ulke_cov[, .(i, e20, e21, e22, kad_kayma)], by = "i", sort = FALSE)

  # --- H1 alt kümesi (6 müdahale + 8 kontrol = 14 grup; Acinetobacter hariç) ---
  h1z <- dt[h1_rol %in% c("kohort_2019", "kohort_2020", "kontrol")]
  h1z[, kohort := fifelse(
    h1_rol == "kohort_2019", 2019L + if (zamanlama == "kademeli") kad_kayma else 0L,
    fifelse(h1_rol == "kohort_2020", 2020L + if (zamanlama == "kademeli") kad_kayma else 0L, 10000L)
  )]
  h1z[, mud := as.integer(kohort < 10000L & yil >= kohort)]
  h1z[, h_cov := hastane * as.integer(yil %in% 2020:2021)]
  h1z[, id_num := as.integer(factor(seri_id))]
  h1z[, g_cs := fifelse(kohort == 10000L, 0L, kohort)]

  guvenli <- function(expr, fallback) {
    tryCatch(expr, error = function(e) fallback)
  }
  na_sa <- list(est = NA_real_, se = NA_real_, df = NA_real_, t = NA_real_, p_tek = NA_real_, max_pre_ci90 = NA_real_)
  na_h2 <- list(est = NA_real_, se = NA_real_, df = NA_real_, t = NA_real_, p_tek = NA_real_)

  r_h1z <- guvenli(sunab_cr2_calistir(h1z, "z2", NULL), na_sa)
  tw_z2 <- guvenli(unname(coef(feols(z2 ~ mud + h_cov + logN | seri_id + ulke_yil, data = h1z, notes = FALSE))["mud"]), NA_real_)
  cs_z2 <- guvenli({
    cs <- suppressWarnings(att_gt(yname = "z2", tname = "yil", idname = "id_num", gname = "g_cs",
                                  xformla = ~ logN, data = as.data.frame(h1z), control_group = "nevertreated",
                                  bstrap = FALSE, cband = FALSE, print_details = FALSE))
    aggte(cs, type = "simple", na.rm = TRUE)$overall.att
  }, NA_real_)

  # --- H2 (tüm 26 grup, Acinetobacter dahil) ---
  h2z <- copy(dt)
  h2z[, yog := fifelse(yil == 2020L, e20, fifelse(yil == 2021L, e21, 0))]
  h2z[, yog22 := fifelse(yil == 2022L, e22, 0)]
  r_h2z <- guvenli({
    f2 <- feols(z2 ~ yog + yog22 + logN | seri_id + yil, data = h2z, notes = FALSE)
    V2 <- vcovCR(f2, cluster = h2z$iso3, type = "CR2")
    ct <- coef_test(f2, vcov = V2, test = "Satterthwaite", coefs = "yog")
    t2 <- ct$beta[1] / ct$SE[1]
    list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = t2,
         p_tek = pt(t2, df = ct$df_Satt[1], lower.tail = FALSE))
  }, na_h2)

  # --- H_A (Acinetobacter hariç, T = 2019 ve T = 2020; Bölüm 3.4 & 6) ---
  ha <- dt[bagli == FALSE]
  ha[, post19 := as.integer(yil >= 2019L)]
  ha[, post20 := as.integer(yil >= 2020L)]
  r_ha19 <- guvenli({
    f <- feols(z2 ~ post19 | seri_id, data = ha, notes = FALSE)
    ct <- coef_test(f, vcov = vcovCR(f, cluster = ha$iso3, type = "CR2"), test = "Satterthwaite")
    tt <- ct$beta[1] / ct$SE[1]
    list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = tt, p_tek = pt(tt, df = ct$df_Satt[1], lower.tail = FALSE))
  }, na_h2)
  r_ha20 <- guvenli({
    f <- feols(z2 ~ post20 | seri_id, data = ha, notes = FALSE)
    ct <- coef_test(f, vcov = vcovCR(f, cluster = ha$iso3, type = "CR2"), test = "Satterthwaite")
    tt <- ct$beta[1] / ct$SE[1]
    list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = tt, p_tek = pt(tt, df = ct$df_Satt[1], lower.tail = FALSE))
  }, na_h2)

  kaps19 <- mean(ha[yil >= 2019L, kapsar95], na.rm = TRUE)
  kaps20 <- mean(ha[yil >= 2020L, kapsar95], na.rm = TRUE)
  ort_z2 <- mean(ha$z2, na.rm = TRUE)

  # --- Logit düzey birincil testleri (yalnız 50-çekiliş ana koşuda; 50/200 karşılaştırmasında z2 değişir, logit aynıdır) ---
  r_h1l <- na_sa; tw_l <- NA_real_; cs_l <- NA_real_; r_h2l <- na_h2
  if (!sadece_z2) {
    h1l <- h1z[nadir_logit_haric == FALSE]
    r_h1l <- guvenli(sunab_cr2_calistir(h1l, "y_logit", "w_logit"), na_sa)
    tw_l  <- guvenli(unname(coef(feols(y_logit ~ mud + h_cov + logN | seri_id + ulke_yil,
                                       data = h1l, weights = h1l$w_logit, notes = FALSE))["mud"]), NA_real_)
    cs_l  <- guvenli({
      cs <- suppressWarnings(att_gt(yname = "y_logit", tname = "yil", idname = "id_num", gname = "g_cs",
                                    xformla = ~ logN, data = as.data.frame(h1l), control_group = "nevertreated",
                                    bstrap = FALSE, cband = FALSE, print_details = FALSE))
      aggte(cs, type = "simple", na.rm = TRUE)$overall.att
    }, NA_real_)

    h2l <- h2z[nadir_logit_haric == FALSE]
    r_h2l <- guvenli({
      f2l <- feols(y_logit ~ yog + yog22 + logN | seri_id + yil, data = h2l, weights = h2l$w_logit, notes = FALSE)
      V2l <- vcovCR(f2l, cluster = h2l$iso3, type = "CR2")
      ct <- coef_test(f2l, vcov = V2l, test = "Satterthwaite", coefs = "yog")
      t2l <- ct$beta[1] / ct$SE[1]
      list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = t2l,
           p_tek = pt(t2l, df = ct$df_Satt[1], lower.tail = FALSE))
    }, na_h2)
  }

  data.table(
    h1z_est = r_h1z$est, h1z_se = r_h1z$se, h1z_df = r_h1z$df, h1z_t = r_h1z$t, h1z_p = r_h1z$p_tek, h1z_pre_ci90 = r_h1z$max_pre_ci90,
    h1z_twfe = tw_z2, h1z_cs = cs_z2,
    h1l_est = r_h1l$est, h1l_se = r_h1l$se, h1l_df = r_h1l$df, h1l_t = r_h1l$t, h1l_p = r_h1l$p_tek, h1l_pre_ci90 = r_h1l$max_pre_ci90,
    h1l_twfe = tw_l, h1l_cs = cs_l,
    h2z_est = r_h2z$est, h2z_se = r_h2z$se, h2z_df = r_h2z$df, h2z_t = r_h2z$t, h2z_p = r_h2z$p_tek,
    h2l_est = r_h2l$est, h2l_se = r_h2l$se, h2l_df = r_h2l$df, h2l_t = r_h2l$t, h2l_p = r_h2l$p_tek,
    ha19_est = r_ha19$est, ha19_t = r_ha19$t, ha19_p = r_ha19$p_tek, kaps19 = kaps19,
    ha20_est = r_ha20$est, ha20_t = r_ha20$t, ha20_p = r_ha20$p_tek, kaps20 = kaps20,
    ort_z2 = ort_z2
  )
}

# Tek bir (stan_id, dal_idx) için tam Yol A demetini (24 hücre) ve isteğe bağlı 50 vs 200 pilotunu koş
dal_calistir <- function(paket, stan_obj, dal_idx, D_ana = 50L, P = 1000L, pilot_50_200 = FALSE) {
  sid <- stan_obj$stan_id
  I_ulke <- stan_obj$I_ulke
  asiri  <- stan_obj$asiri_duzey
  cek    <- stan_obj$cek200
  stopifnot(nrow(cek) >= max(D_ana, if (pilot_50_200) 200L else D_ana))

  # Bağımsız doğrulama dünyası (eğitim tohumlarından ayrık uzay: 5_000_000+)
  tohum_dunya <- 5000000L + sid * 1000L + dal_idx
  w <- uret_dogrulama_dunyasi(paket, I_ulke = I_ulke, asiri_duzey = asiri, tohum = tohum_dunya)
  S <- nrow(w$seri)
  gs <- w$seri$g; is_ <- w$seri$i
  all_s0 <- 0:(S - 1L); h1_s0 <- w$h1_s0; nh1_s0 <- w$non_h1_s0
  empty_mu <- matrix(0, S, P)

  # 20 benzersiz senaryoyu oluştur: Komp(2) x COVID(2) x {yok_ortak, kucuk_ortak, kucuk_kad, orta_ortak, orta_kad}
  sen_grid <- rbind(
    CJ(kompozisyon = c("yok", "var"), covid = c("yok", "var"), standart = "yok", zamanlama = "ortak"),
    CJ(kompozisyon = c("yok", "var"), covid = c("yok", "var"), standart = c("kucuk", "orta"), zamanlama = c("ortak", "kademeli"))
  )
  sen_grid[, sen_id := .I]
  sen_veriler <- lapply(seq_len(nrow(sen_grid)), function(k) {
    r <- sen_grid[k]
    w$kur_senaryo(r$standart, r$covid, r$kompozisyon, r$zamanlama)
  })

  # Her benzersiz senaryo için 2015–2025 (11 yıl) E, E2 ve f_obs akümülatörleri
  n_sen <- nrow(sen_grid)
  acc_top  <- lapply(seq_len(n_sen), function(k) matrix(0, S, 11L))
  acc_top2 <- lapply(seq_len(n_sen), function(k) matrix(0, S, 11L))
  acc_fobs <- lapply(seq_len(n_sen), function(k) matrix(0, S, 11L))

  # Temsili ağaç dalları:
  #   - 2005–2014 (y=0..9): 1 kez (sen_id = 1 ile aynı)
  #   - 2015–2018 (y=10..13): 2 kez (Komp yok -> ilk yok senaryosu, Komp var -> ilk var senaryosu)
  #   - 2019–2025 (y=14..20) non-H1 (20 grup): 4 kez (Komp x COVID)
  #   - 2019–2025 (y=14..20) H1 (6 grup): 20 kez (tüm benzersiz senaryolar)
  komp_rep <- c(yok = sen_grid[kompozisyon == "yok", sen_id][1],
                var = sen_grid[kompozisyon == "var", sen_id][1])
  kc_grid <- CJ(kompozisyon = c("yok", "var"), covid = c("yok", "var"))
  kc_grid[, kc_id := .I]
  kc_grid[, rep_sen := mapply(function(km, cv) sen_grid[kompozisyon == km & covid == cv, sen_id][1], kompozisyon, covid)]
  sen_grid <- merge(sen_grid, kc_grid[, .(kompozisyon, covid, kc_id)], by = c("kompozisyon", "covid"), sort = FALSE)
  setorder(sen_grid, sen_id)

  # Çekiliş başına yeni bağımsız doğrulama ülkesi/serisi eğilim sapmaları (Bayesçi dış örneklem öngörüsü)
  cl_cek <- function(d_row, nm, idx) unname(d_row[paste0(nm, "[", idx, "]")])
  tohum_suz_baz <- 7000000L + sid * 10000L + dal_idx * 300L

  # Yardımcı: belirli çekiliş d için parametre vektörleri hazırla
  cek_par_hazirla <- function(d_idx) {
    d_row <- cek[d_idx, ]
    set.seed(8000000L + sid * 10000L + dal_idx * 300L + d_idx)
    u_yeni <- rnorm(I_ulke)
    v_yeni <- rnorm(S)
    list(
      m   = cl_cek(d_row, "m_g", gs),
      tau = cl_cek(d_row, "tau_g", gs),
      ds  = cl_cek(d_row, "delta_g", gs) + unname(d_row["s_u"]) * u_yeni[is_] + unname(d_row["s_v"]) * v_yeni,
      se  = cl_cek(d_row, "sigma_eta", gs),
      sp  = cl_cek(d_row, "sigma_eps", gs),
      nu  = cl_cek(d_row, "nu", gs),
      tohum = as.numeric(tohum_suz_baz + d_idx)
    )
  }

  # 1) D_ana = 50 çekiliş boyunca tam Yol A ağacı
  for (d_idx in seq_len(D_ana)) {
    p <- cek_par_hazirla(d_idx)
    # 2005–2014 (1x)
    s1 <- sen_veriler[[1]]
    p14 <- suzgec_yola_dilim(all_s0, w$ilk0, 0L, 9L, 10L, s1$Nm, s1$Rm, w$Om,
                             p$m, p$tau, p$ds, p$se, p$sp, p$nu, empty_mu, P, p$tohum)
    # 2015–2018 (2x: komp yok/var)
    p18 <- list()
    for (km in c("yok", "var")) {
      sk <- sen_veriler[[komp_rep[km]]]
      p18[[km]] <- suzgec_yola_dilim(all_s0, w$ilk0, 10L, 13L, 10L, sk$Nm, sk$Rm, w$Om,
                                     p$m, p$tau, p$ds, p$se, p$sp, p$nu, p14$mu, P, p$tohum)
    }
    # 2019–2025 non-H1 (4x: komp x covid)
    p25_nh1 <- vector("list", 4L)
    for (kc in seq_len(4L)) {
      km <- kc_grid$kompozisyon[kc]
      sk <- sen_veriler[[kc_grid$rep_sen[kc]]]
      mu0 <- p18[[km]]$mu[nh1_s0 + 1L, , drop = FALSE]
      p25_nh1[[kc]] <- suzgec_yola_dilim(nh1_s0, w$ilk0, 14L, 20L, 10L, sk$Nm, sk$Rm, w$Om,
                                         p$m, p$tau, p$ds, p$se, p$sp, p$nu, mu0, P, p$tohum)
    }
    # 2019–2025 H1 (20x) + akümülatörlere ekle
    for (k in seq_len(n_sen)) {
      km <- sen_grid$kompozisyon[k]; kc <- sen_grid$kc_id[k]
      sk <- sen_veriler[[k]]
      mu0 <- p18[[km]]$mu[h1_s0 + 1L, , drop = FALSE]
      p25_h1 <- suzgec_yola_dilim(h1_s0, w$ilk0, 14L, 20L, 10L, sk$Nm, sk$Rm, w$Om,
                                  p$m, p$tau, p$ds, p$se, p$sp, p$nu, mu0, P, p$tohum)
      acc_top[[k]][, 1:4]  <- acc_top[[k]][, 1:4]  + p18[[km]]$top
      acc_top2[[k]][, 1:4] <- acc_top2[[k]][, 1:4] + p18[[km]]$top2
      acc_fobs[[k]][, 1:4] <- acc_fobs[[k]][, 1:4] + p18[[km]]$f_obs

      acc_top[[k]][nh1_s0 + 1L, 5:11]  <- acc_top[[k]][nh1_s0 + 1L, 5:11]  + p25_nh1[[kc]]$top
      acc_top2[[k]][nh1_s0 + 1L, 5:11] <- acc_top2[[k]][nh1_s0 + 1L, 5:11] + p25_nh1[[kc]]$top2
      acc_fobs[[k]][nh1_s0 + 1L, 5:11] <- acc_fobs[[k]][nh1_s0 + 1L, 5:11] + p25_nh1[[kc]]$f_obs

      acc_top[[k]][h1_s0 + 1L, 5:11]  <- acc_top[[k]][h1_s0 + 1L, 5:11]  + p25_h1$top
      acc_top2[[k]][h1_s0 + 1L, 5:11] <- acc_top2[[k]][h1_s0 + 1L, 5:11] + p25_h1$top2
      acc_fobs[[k]][h1_s0 + 1L, 5:11] <- acc_fobs[[k]][h1_s0 + 1L, 5:11] + p25_h1$f_obs
    }
  }

  # Yardımcı: akümülatörden z2 matrisi hesapla
  z2_hesapla <- function(sk, top_sum, top2_sum, fobs_sum, D_say) {
    E  <- top_sum / D_say
    E2 <- top2_sum / D_say
    SD <- sqrt(pmax(E2 - E^2, 1e-12))
    Nm_t <- sk$Nm[, 11:21]; Rm_t <- sk$Rm[, 11:21]
    y_t <- log((Rm_t + 0.5) / (Nm_t - Rm_t + 0.5))
    list(z2 = ((y_t - E) / SD)^2, f_obs = fobs_sum / D_say)
  }

  # 2) 20 benzersiz senaryoda tüm testleri koş -> 24 hücreye genişlet (Standart=yok kademeli kopya)
  res_list <- vector("list", n_sen)
  for (k in seq_len(n_sen)) {
    r <- sen_grid[k]; sk <- sen_veriler[[k]]
    zf <- z2_hesapla(sk, acc_top[[k]], acc_top2[[k]], acc_fobs[[k]], D_ana)
    tr <- testleri_kos(w, sk$Nm, sk$Rm, zf$z2, zf$f_obs, r$zamanlama, sadece_z2 = FALSE)
    res_list[[k]] <- cbind(
      data.table(stan_id = sid, I_ulke = I_ulke, asiri_duzey = asiri, m_idx = stan_obj$m_idx,
                 dal_idx = dal_idx, standart = r$standart, covid = r$covid,
                 kompozisyon = r$kompozisyon, zamanlama = r$zamanlama, D = D_ana),
      tr
    )
  }
  ana_dt <- rbindlist(res_list)
  # Standart = yok iken zamanlama = kademeli birebir ortak ile aynı (20 -> 24 hücre)
  kopya_kad <- copy(ana_dt[standart == "yok"])
  kopya_kad[, zamanlama := "kademeli"]
  ana_dt <- rbind(ana_dt, kopya_kad)

  # 3) Opsiyonel Run 2 Pilot: 2 kritik boş hücrede (Standart=yok, COVID=yok, Komp in {yok, var}) D=200 eşleştirilmiş kontrol
  kars_50_200 <- NULL
  if (pilot_50_200) {
    bos_ids <- sen_grid[standart == "yok" & covid == "yok", sen_id]
    acc200_top  <- acc_top[bos_ids]
    acc200_top2 <- acc_top2[bos_ids]
    acc200_fobs <- acc_fobs[bos_ids]
    for (d_idx in (D_ana + 1L):200L) {
      p <- cek_par_hazirla(d_idx)
      s1 <- sen_veriler[[bos_ids[1]]]
      p14 <- suzgec_yola_dilim(all_s0, w$ilk0, 0L, 9L, 10L, s1$Nm, s1$Rm, w$Om,
                               p$m, p$tau, p$ds, p$se, p$sp, p$nu, empty_mu, P, p$tohum)
      for (b_i in seq_along(bos_ids)) {
        sk <- sen_veriler[[bos_ids[b_i]]]
        p25 <- suzgec_yola_dilim(all_s0, w$ilk0, 10L, 20L, 10L, sk$Nm, sk$Rm, w$Om,
                                 p$m, p$tau, p$ds, p$se, p$sp, p$nu, p14$mu, P, p$tohum)
        acc200_top[[b_i]]  <- acc200_top[[b_i]]  + p25$top
        acc200_top2[[b_i]] <- acc200_top2[[b_i]] + p25$top2
        acc200_fobs[[b_i]] <- acc200_fobs[[b_i]] + p25$f_obs
      }
    }
    kars_50_200 <- rbindlist(lapply(seq_along(bos_ids), function(b_i) {
      k <- bos_ids[b_i]; r <- sen_grid[k]; sk <- sen_veriler[[k]]
      zf200 <- z2_hesapla(sk, acc200_top[[b_i]], acc200_top2[[b_i]], acc200_fobs[[b_i]], 200L)
      tr200 <- testleri_kos(w, sk$Nm, sk$Rm, zf200$z2, zf200$f_obs, "ortak", sadece_z2 = TRUE)
      tr50  <- ana_dt[standart == "yok" & covid == "yok" & kompozisyon == r$kompozisyon & zamanlama == "ortak"]
      data.table(
        stan_id = sid, dal_idx = dal_idx, kompozisyon = r$kompozisyon,
        h1z_est_50 = tr50$h1z_est, h1z_est_200 = tr200$h1z_est,
        h1z_t_50   = tr50$h1z_t,   h1z_t_200   = tr200$h1z_t,
        h1z_p_50   = tr50$h1z_p,   h1z_p_200   = tr200$h1z_p,
        h2z_est_50 = tr50$h2z_est, h2z_est_200 = tr200$h2z_est,
        h2z_t_50   = tr50$h2z_t,   h2z_t_200   = tr200$h2z_t,
        h2z_p_50   = tr50$h2z_p,   h2z_p_200   = tr200$h2z_p,
        ha19_t_50  = tr50$ha19_t,  ha19_t_200  = tr200$ha19_t,
        ha19_p_50  = tr50$ha19_p,  ha19_p_200  = tr200$ha19_p,
        ort_z2_50  = tr50$ort_z2,  ort_z2_200  = tr200$ort_z2,
        kaps19_50  = tr50$kaps19,  kaps19_200  = tr200$kaps19
      )
    }))
  }

  list(ana = ana_dt, kars_50_200 = kars_50_200)
}

# CLI giriş noktası (Modal konteyneri doğrudan çağırır)
if (!interactive()) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) >= 7L) {
    cpp_yol   <- args[1]
    uret_yol  <- args[2]
    paket_yol <- args[3]
    stan_yol  <- args[4]
    dal_idx   <- as.integer(args[5])
    pilot_flag <- as.integer(args[6]) == 1L
    out_rds   <- args[7]

    sourceCpp(cpp_yol)
    source(uret_yol)
    paket <- readRDS(paket_yol)
    stan_obj <- readRDS(stan_yol)

    t0 <- Sys.time()
    son <- dal_calistir(paket, stan_obj, dal_idx = dal_idx, D_ana = 50L, P = 1000L, pilot_50_200 = pilot_flag)
    sure_sn <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
    son$sure_sn <- sure_sn
    son$r_surum <- R.version.string
    saveRDS(son, out_rds, compress = "xz")
    cat(sprintf("OK|stan=%d|dal=%d|pilot=%d|sure=%.2f\n",
                stan_obj$stan_id, dal_idx, as.integer(pilot_flag), sure_sn))
  }
}
