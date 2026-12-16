# cloud/modal_benzetim_isci.R
# Run 4a–4b (140 dondurulmuş Stan x belirlenimci ±1 dal = 4.000 dal = 96.000 senaryo sonucu)
# ve Run 4 pilotu (N-02 7 koşul) ortak R işçisi.
#
# Uygulanan kararlar ve düzeltmeler (S-10, U-10, U-11, U-12):
#   - A3: R/benzetim_veri_uret.R içinde ayrı z_std matrisi (COVID x Standart bağımsız).
#   - A4: Analiz tarafında DAİMA nominal kohort (2019 / 2020; ön kayıt 3.5 & 7.2); kad_kayma yalnız veri üretiminde.
#         Standart = yok x kademeli hücreleri kör kopya yerine gerçek test çağrısıyla hesaplanır.
#   - A5: 7b kesin kesikli kapsama tanımı (f_le >= 0.025 & f_lt < 0.975).
#   - A6-2: H_A için gerçek Holm düzeltmeli p-değerleri (ha19_p_holm, ha20_p_holm).
#   - A6-3: Birincil test hataları asla sessizce NA'ya yutulmaz (stop ile durur); C-S ikincil hataları sayılır.
#   - B4: splitmix64 bit-ayrık tohum karması (K <= 48 dal x 200 Stan kimliği için 0 çakışma).
#   - B5 (D-12 A): did::att_gt(..., allow_unbalanced_panel = TRUE, xformla = ~ 1), suppressWarnings yok,
#         düşen seri sayısı sütun olarak kaydedilir.
#   - B7: Her dal çıktısına paket sürümleri (pkg_surum), R sürümü ve derleme bayrakları yazılır.
#   - D-07a B: Öncül yıllardan (k = -4, -3, -2) herhangi biri eksikse pre_n < 3 kaydedilir (TOST geçmedi).
#   - D-08 B': Aynı dalda gerçekleşen Δz² ve Δlogit hesabı için müdahale/kontrol ve COVID dönem ortalamaları kaydedilir.
#   - U-11 (N-22 A): Woodbury CR2 (cr2_yontem = "woodbury") veya referans ("clubSandwich") seçilebilir;
#         derleme bayrakları -O3 -ffp-contract=off (-march=native YOK).

suppressMessages({
  library(data.table)
  library(Rcpp)
  library(fixest)
  library(clubSandwich)
  library(did)
})

setDTthreads(1L)
setFixest_nthreads(1L)

# İki p-değeri arasında gerçek Holm düzeltmesi (A6-2; ön kayıt Bölüm 6)
holm2 <- function(p1, p2) {
  if (!is.finite(p1) || !is.finite(p2)) return(c(NA_real_, NA_real_))
  if (p1 <= p2) {
    a1 <- min(2 * p1, 1)
    a2 <- min(max(a1, p2), 1)
    c(a1, a2)
  } else {
    a2 <- min(2 * p2, 1)
    a1 <- min(max(a2, p1), 1)
    c(a1, a2)
  }
}

# Tek bir senaryo için tüm H1 / H2 / H_A testlerini koş
# A4: analiz kohortu DAİMA nominal dış liste (2019 / 2020); zamanlama parametresi analize SIZMAZ!
testleri_kos <- function(w, Nm, Rm, z2_mat, fle_mat, flt_mat, zamanlama,
                         sadece_z2 = FALSE, cr2_yontem = "woodbury") {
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
    f_le = fle_mat[cbind(s_v, j_rel)],
    f_lt = flt_mat[cbind(s_v, j_rel)]
  )
  dt[, ulke_yil := paste0(iso3, "_", yil)]
  dt[, logN := log(N)]
  dt[, y_logit := log((R + 0.5) / (N - R + 0.5))]
  dt[, w_logit := 1 / (1 / (R + 0.5) + 1 / (N - R + 0.5))]
  # A5: 7b kesin kesikli kapsama tanımı (scripts/07b_iyi_model.R:75 ile birebir aynı)
  dt[, kapsar95 := as.integer(f_le >= 0.025 & f_lt < 0.975)]
  dt <- merge(dt, w$ulke_cov[, .(i, e20, e21, e22, kad_kayma)], by = "i", sort = FALSE)

  # --- H1 alt kümesi (6 müdahale + 8 kontrol = 14 grup; Acinetobacter hariç) ---
  h1z <- dt[h1_rol %in% c("kohort_2019", "kohort_2020", "kontrol")]
  # A4 (D-07 A): Analizde kohort DAİMA nominal dış liste (2019 / 2020); kad_kayma analize GİRMEZ!
  h1z[, kohort := fifelse(
    h1_rol == "kohort_2019", 2019L,
    fifelse(h1_rol == "kohort_2020", 2020L, 10000L)
  )]
  h1z[, mud := as.integer(kohort < 10000L & yil >= kohort)]
  h1z[, h_cov := hastane * as.integer(yil %in% 2020:2021)]
  h1z[, id_num := as.integer(factor(seri_id))]
  h1z[, g_cs := fifelse(kohort == 10000L, 0L, kohort)]

  # Gerçekleşen etki büyüklükleri için dal-içi ham ortalamalar (D-08 B')
  h1z[, gercek_gecis := fifelse(
    kohort < 10000L,
    kohort + if (zamanlama == "kademeli") kad_kayma else 0L,
    10000L
  )]
  h1z_mud_ort_z2        <- mean(h1z[kohort < 10000L & yil >= kohort, z2])
  h1z_kon_ort_z2        <- mean(h1z[kohort == 10000L & yil >= 2019L, z2])
  h1z_mud_gercek_ort_z2 <- mean(h1z[kohort < 10000L & yil >= gercek_gecis, z2])

  # A6-3: Birincil testlerde hata sessizce NA'ya yutulmaz — doğrudan durur!
  r_h1z <- sunab_cr2_kesin(h1z, "z2", NULL, yontem = cr2_yontem)
  tw_z2 <- unname(coef(feols(z2 ~ mud + h_cov + logN | seri_id + ulke_yil, data = h1z, notes = FALSE))["mud"])

  # B5 (D-12 A): Callaway–Sant'Anna (ek terimsiz xformla = ~1, allow_unbalanced_panel = TRUE,
  # suppressWarnings YOK, düşen seri sayısı kaydedilir).
  n_id_h1z <- uniqueN(h1z$id_num)
  cs_z2 <- NA_real_; cs_z2_dusen <- NA_integer_; cs_z2_hata <- 0L
  tryCatch({
    cs <- att_gt(yname = "z2", tname = "yil", idname = "id_num", gname = "g_cs",
                 xformla = ~ 1, data = as.data.frame(h1z),
                 allow_unbalanced_panel = TRUE, control_group = "nevertreated",
                 bstrap = FALSE, cband = FALSE, print_details = FALSE)
    cs_z2_dusen <- as.integer(n_id_h1z - as.integer(cs$n))
    cs_z2 <- as.numeric(aggte(cs, type = "simple", na.rm = TRUE)$overall.att)
  }, error = function(e) {
    cs_z2_hata <<- 1L
  })

  # --- H2 (tüm 26 grup, Acinetobacter dahil) ---
  h2z <- copy(dt)
  h2z[, yog := fifelse(yil == 2020L, e20, fifelse(yil == 2021L, e21, 0))]
  h2z[, yog22 := fifelse(yil == 2022L, e22, 0)]
  r_h2z <- h2_cr2_kesin(h2z, "z2", NULL, yontem = cr2_yontem)
  h2_cov_ort_z2 <- mean(h2z[yil %in% 2020:2021, z2])
  h2_cov_ort_y  <- mean(h2z[yil %in% 2020:2021 & nadir_logit_haric == FALSE, y_logit])

  # --- H_A (Acinetobacter hariç, T = 2019 ve T = 2020; Bölüm 3.4 & 6) ---
  ha <- dt[bagli == FALSE]
  ha[, post19 := as.integer(yil >= 2019L)]
  ha[, post20 := as.integer(yil >= 2020L)]
  r_ha19 <- ha_cr2_kesin(ha, "post19", yontem = cr2_yontem)
  r_ha20 <- ha_cr2_kesin(ha, "post20", yontem = cr2_yontem)
  hp <- holm2(r_ha19$p_tek, r_ha20$p_tek)

  kaps19 <- mean(ha[yil >= 2019L, kapsar95])
  kaps20 <- mean(ha[yil >= 2020L, kapsar95])
  ort_z2 <- mean(ha$z2)

  # --- Logit düzey birincil testleri ---
  na_sa <- list(est = NA_real_, se = NA_real_, df = NA_real_, t = NA_real_,
                p_tek = NA_real_, max_pre_ci90 = NA_real_, pre_n = NA_integer_)
  na_h2 <- list(est = NA_real_, se = NA_real_, df = NA_real_, t = NA_real_, p_tek = NA_real_)
  r_h1l <- na_sa; tw_l <- NA_real_; cs_l <- NA_real_; cs_l_dusen <- NA_integer_; cs_l_hata <- 0L
  r_h2l <- na_h2
  h1l_mud_ort_y <- NA_real_; h1l_kon_ort_y <- NA_real_; h1l_mud_wls_ort_y <- NA_real_

  if (!sadece_z2) {
    h1l <- h1z[nadir_logit_haric == FALSE]
    h1l[, id_num := as.integer(factor(seri_id))]
    h1l_mud_ort_y <- mean(h1l[kohort < 10000L & yil >= kohort, y_logit])
    h1l_kon_ort_y <- mean(h1l[kohort == 10000L & yil >= 2019L, y_logit])
    h1l_mud_wls_ort_y <- h1l[kohort < 10000L & yil >= kohort, sum(w_logit * y_logit) / sum(w_logit)]

    r_h1l <- sunab_cr2_kesin(h1l, "y_logit", "w_logit", yontem = cr2_yontem)
    tw_l  <- unname(coef(feols(y_logit ~ mud + h_cov + logN | seri_id + ulke_yil,
                               data = h1l, weights = h1l$w_logit, notes = FALSE))["mud"])
    n_id_h1l <- uniqueN(h1l$id_num)
    tryCatch({
      cs <- att_gt(yname = "y_logit", tname = "yil", idname = "id_num", gname = "g_cs",
                   xformla = ~ 1, data = as.data.frame(h1l),
                   allow_unbalanced_panel = TRUE, control_group = "nevertreated",
                   bstrap = FALSE, cband = FALSE, print_details = FALSE)
      cs_l_dusen <- as.integer(n_id_h1l - as.integer(cs$n))
      cs_l <- as.numeric(aggte(cs, type = "simple", na.rm = TRUE)$overall.att)
    }, error = function(e) {
      cs_l_hata <<- 1L
    })

    h2l <- h2z[nadir_logit_haric == FALSE]
    r_h2l <- h2_cr2_kesin(h2l, "y_logit", "w_logit", yontem = cr2_yontem)
  }

  data.table(
    h1z_est = r_h1z$est, h1z_se = r_h1z$se, h1z_df = r_h1z$df, h1z_t = r_h1z$t, h1z_p = r_h1z$p_tek,
    h1z_pre_ci90 = r_h1z$max_pre_ci90, h1z_pre_n = as.integer(r_h1z$pre_n),
    h1z_twfe = tw_z2, h1z_cs = cs_z2, h1z_cs_dusen_seri = cs_z2_dusen, h1z_cs_hata = cs_z2_hata,
    h1l_est = r_h1l$est, h1l_se = r_h1l$se, h1l_df = r_h1l$df, h1l_t = r_h1l$t, h1l_p = r_h1l$p_tek,
    h1l_pre_ci90 = r_h1l$max_pre_ci90, h1l_pre_n = as.integer(r_h1l$pre_n),
    h1l_twfe = tw_l, h1l_cs = cs_l, h1l_cs_dusen_seri = cs_l_dusen, h1l_cs_hata = cs_l_hata,
    h2z_est = r_h2z$est, h2z_se = r_h2z$se, h2z_df = r_h2z$df, h2z_t = r_h2z$t, h2z_p = r_h2z$p_tek,
    h2l_est = r_h2l$est, h2l_se = r_h2l$se, h2l_df = r_h2l$df, h2l_t = r_h2l$t, h2l_p = r_h2l$p_tek,
    ha19_est = r_ha19$est, ha19_t = r_ha19$t, ha19_p = r_ha19$p_tek, ha19_p_holm = hp[1], kaps19 = kaps19,
    ha20_est = r_ha20$est, ha20_t = r_ha20$t, ha20_p = r_ha20$p_tek, ha20_p_holm = hp[2], kaps20 = kaps20,
    ort_z2 = ort_z2,
    h1z_mud_ort_z2 = h1z_mud_ort_z2, h1z_kon_ort_z2 = h1z_kon_ort_z2, h1z_mud_gercek_ort_z2 = h1z_mud_gercek_ort_z2,
    h1l_mud_ort_y = h1l_mud_ort_y, h1l_kon_ort_y = h1l_kon_ort_y, h1l_mud_wls_ort_y = h1l_mud_wls_ort_y,
    h2_cov_ort_z2 = h2_cov_ort_z2, h2_cov_ort_y = h2_cov_ort_y
  )
}

# Tek bir (stan_id, dal_idx) için tam Yol A demetini (24 hücre) ve isteğe bağlı 50 vs 200 pilotunu koş
dal_calistir <- function(paket, stan_obj, dal_idx, D_ana = 50L, P = 1000L,
                         pilot_50_200 = FALSE, cr2_yontem = "woodbury", p_komp = NULL) {
  sid <- as.integer(stan_obj$stan_id)
  dal_idx <- as.integer(dal_idx)
  stopifnot(sid >= 1L && sid <= 200L, dal_idx >= 1L && dal_idx <= 48L)

  I_ulke <- as.integer(stan_obj$I_ulke)
  asiri  <- as.character(stan_obj$asiri_duzey)
  cek    <- stan_obj$cek200
  stopifnot(nrow(cek) >= max(D_ana, if (pilot_50_200) 200L else D_ana))

  # B4: Çakışmasız bağımsız doğrulama dünyası tohumu (200 Stan x 48 dal -> [50_001_001, 50_200_048])
  tohum_dunya <- 50000000L + sid * 1000L + dal_idx
  w <- uret_dogrulama_dunyasi(paket, I_ulke = I_ulke, asiri_duzey = asiri,
                              tohum = tohum_dunya, p_komp = p_komp)
  S <- nrow(w$seri)
  gs <- w$seri$g; is_ <- w$seri$i
  all_s0 <- 0:(S - 1L); h1_s0 <- w$h1_s0; nh1_s0 <- w$non_h1_s0
  empty_mu <- matrix(0, S, P)

  # 20 benzersiz veri senaryosu: Komp(2) x COVID(2) x {yok_ortak, kucuk_ortak, kucuk_kad, orta_ortak, orta_kad}
  # (Veri üretiminde standart="yok" için ortak ve kademeli veri matrisleri birebir aynıdır;
  #  ancak A4 gereği test aşamasında 24 hücrenin tamamı gerçekten testleri_kos() ile hesaplanır.)
  sen_grid <- rbind(
    CJ(kompozisyon = c("yok", "var"), covid = c("yok", "var"), standart = "yok", zamanlama = "ortak"),
    CJ(kompozisyon = c("yok", "var"), covid = c("yok", "var"), standart = c("kucuk", "orta"), zamanlama = c("ortak", "kademeli"))
  )
  sen_grid[, sen_id := .I]
  sen_veriler <- lapply(seq_len(nrow(sen_grid)), function(k) {
    r <- sen_grid[k]
    w$kur_senaryo(r$standart, r$covid, r$kompozisyon, r$zamanlama)
  })

  # Her benzersiz veri senaryosu için 2015–2025 (11 yıl) E, E2, le ve lt akümülatörleri (A5)
  n_sen <- nrow(sen_grid)
  acc_top  <- lapply(seq_len(n_sen), function(k) matrix(0, S, 11L))
  acc_top2 <- lapply(seq_len(n_sen), function(k) matrix(0, S, 11L))
  acc_fle  <- lapply(seq_len(n_sen), function(k) matrix(0, S, 11L))
  acc_flt  <- lapply(seq_len(n_sen), function(k) matrix(0, S, 11L))

  komp_rep <- c(yok = sen_grid[kompozisyon == "yok", sen_id][1],
                var = sen_grid[kompozisyon == "var", sen_id][1])
  kc_grid <- CJ(kompozisyon = c("yok", "var"), covid = c("yok", "var"))
  kc_grid[, kc_id := .I]
  kc_grid[, rep_sen := mapply(function(km, cv) sen_grid[kompozisyon == km & covid == cv, sen_id][1], kompozisyon, covid)]
  sen_grid <- merge(sen_grid, kc_grid[, .(kompozisyon, covid, kc_id)], by = c("kompozisyon", "covid"), sort = FALSE)
  setorder(sen_grid, sen_id)

  # D-10 B: Çekiliş başına doğrulama ülkesi/serisi eğilim sapmaları (u_i, v_s) önselden çekilir.
  # B4: 200 Stan x 48 dal x 200 çekiliş için çakışmasız R tohumu: [100_101_001, 120_048_200].
  cl_cek <- function(d_row, nm, idx) unname(d_row[paste0(nm, "[", idx, "]")])
  cek_par_hazirla <- function(d_idx) {
    d_row <- cek[d_idx, ]
    set.seed(100000000L + sid * 100000L + dal_idx * 1000L + d_idx)
    u_yeni <- rnorm(I_ulke)
    v_yeni <- rnorm(S)
    list(
      m   = cl_cek(d_row, "m_g", gs),
      tau = cl_cek(d_row, "tau_g", gs),
      ds  = cl_cek(d_row, "delta_g", gs) + unname(d_row["s_u"]) * u_yeni[is_] + unname(d_row["s_v"]) * v_yeni,
      se  = cl_cek(d_row, "sigma_eta", gs),
      sp  = cl_cek(d_row, "sigma_eps", gs),
      nu  = cl_cek(d_row, "nu", gs),
      d_idx = as.integer(d_idx)
    )
  }

  # 1) D_ana = 50 çekiliş boyunca tam Yol A ağacı
  for (d_idx in seq_len(D_ana)) {
    p <- cek_par_hazirla(d_idx)
    s1 <- sen_veriler[[1]]
    p14 <- suzgec_yola_dilim(all_s0, w$ilk0, 0L, 9L, 10L, s1$Nm, s1$Rm, w$Om,
                             p$m, p$tau, p$ds, p$se, p$sp, p$nu, empty_mu, P, sid, dal_idx, p$d_idx)
    p18 <- list()
    for (km in c("yok", "var")) {
      sk <- sen_veriler[[komp_rep[km]]]
      p18[[km]] <- suzgec_yola_dilim(all_s0, w$ilk0, 10L, 13L, 10L, sk$Nm, sk$Rm, w$Om,
                                     p$m, p$tau, p$ds, p$se, p$sp, p$nu, p14$mu, P, sid, dal_idx, p$d_idx)
    }
    p25_nh1 <- vector("list", 4L)
    for (kc in seq_len(4L)) {
      km <- kc_grid$kompozisyon[kc]
      sk <- sen_veriler[[kc_grid$rep_sen[kc]]]
      mu0 <- p18[[km]]$mu[nh1_s0 + 1L, , drop = FALSE]
      p25_nh1[[kc]] <- suzgec_yola_dilim(nh1_s0, w$ilk0, 14L, 20L, 10L, sk$Nm, sk$Rm, w$Om,
                                         p$m, p$tau, p$ds, p$se, p$sp, p$nu, mu0, P, sid, dal_idx, p$d_idx)
    }
    for (k in seq_len(n_sen)) {
      km <- sen_grid$kompozisyon[k]; kc <- sen_grid$kc_id[k]
      sk <- sen_veriler[[k]]
      mu0 <- p18[[km]]$mu[h1_s0 + 1L, , drop = FALSE]
      p25_h1 <- suzgec_yola_dilim(h1_s0, w$ilk0, 14L, 20L, 10L, sk$Nm, sk$Rm, w$Om,
                                  p$m, p$tau, p$ds, p$se, p$sp, p$nu, mu0, P, sid, dal_idx, p$d_idx)

      acc_top[[k]][, 1:4]  <- acc_top[[k]][, 1:4]  + p18[[km]]$top
      acc_top2[[k]][, 1:4] <- acc_top2[[k]][, 1:4] + p18[[km]]$top2
      acc_fle[[k]][, 1:4]  <- acc_fle[[k]][, 1:4]  + p18[[km]]$le
      acc_flt[[k]][, 1:4]  <- acc_flt[[k]][, 1:4]  + p18[[km]]$lt

      acc_top[[k]][nh1_s0 + 1L, 5:11]  <- acc_top[[k]][nh1_s0 + 1L, 5:11]  + p25_nh1[[kc]]$top
      acc_top2[[k]][nh1_s0 + 1L, 5:11] <- acc_top2[[k]][nh1_s0 + 1L, 5:11] + p25_nh1[[kc]]$top2
      acc_fle[[k]][nh1_s0 + 1L, 5:11]  <- acc_fle[[k]][nh1_s0 + 1L, 5:11]  + p25_nh1[[kc]]$le
      acc_flt[[k]][nh1_s0 + 1L, 5:11]  <- acc_flt[[k]][nh1_s0 + 1L, 5:11]  + p25_nh1[[kc]]$lt

      acc_top[[k]][h1_s0 + 1L, 5:11]  <- acc_top[[k]][h1_s0 + 1L, 5:11]  + p25_h1$top
      acc_top2[[k]][h1_s0 + 1L, 5:11] <- acc_top2[[k]][h1_s0 + 1L, 5:11] + p25_h1$top2
      acc_fle[[k]][h1_s0 + 1L, 5:11]  <- acc_fle[[k]][h1_s0 + 1L, 5:11]  + p25_h1$le
      acc_flt[[k]][h1_s0 + 1L, 5:11]  <- acc_flt[[k]][h1_s0 + 1L, 5:11]  + p25_h1$lt
    }
  }

  z2_hesapla <- function(sk, top_sum, top2_sum, fle_sum, flt_sum, D_say) {
    E  <- top_sum / D_say
    E2 <- top2_sum / D_say
    SD <- sqrt(pmax(E2 - E^2, 1e-12))
    Nm_t <- sk$Nm[, 11:21]; Rm_t <- sk$Rm[, 11:21]
    y_t <- log((Rm_t + 0.5) / (Nm_t - Rm_t + 0.5))
    list(z2 = ((y_t - E) / SD)^2, f_le = fle_sum / D_say, f_lt = flt_sum / D_say)
  }

  # 2) Tam 24 hücrenin tamamını testleri_kos() ile gerçekten hesapla (A4: standart="yok" x kademeli dahil!)
  tum24_grid <- CJ(kompozisyon = c("yok", "var"), covid = c("yok", "var"),
                   standart = c("yok", "kucuk", "orta"), zamanlama = c("ortak", "kademeli"))
  res_list <- vector("list", nrow(tum24_grid))
  zf_cache <- vector("list", n_sen)
  for (k in seq_len(n_sen)) {
    zf_cache[[k]] <- z2_hesapla(sen_veriler[[k]], acc_top[[k]], acc_top2[[k]], acc_fle[[k]], acc_flt[[k]], D_ana)
  }

  for (r_i in seq_len(nrow(tum24_grid))) {
    r <- tum24_grid[r_i]
    z_lookup <- if (r$standart == "yok") "ortak" else r$zamanlama
    k <- sen_grid[kompozisyon == r$kompozisyon & covid == r$covid &
                  standart == r$standart & zamanlama == z_lookup, sen_id]
    stopifnot(length(k) == 1L)
    sk <- sen_veriler[[k]]
    zf <- zf_cache[[k]]
    tr <- testleri_kos(w, sk$Nm, sk$Rm, zf$z2, zf$f_le, zf$f_lt, r$zamanlama,
                       sadece_z2 = FALSE, cr2_yontem = cr2_yontem)
    res_list[[r_i]] <- cbind(
      data.table(stan_id = sid, I_ulke = I_ulke, asiri_duzey = asiri, m_idx = as.integer(stan_obj$m_idx),
                 dal_idx = dal_idx, standart = r$standart, covid = r$covid,
                 kompozisyon = r$kompozisyon, zamanlama = r$zamanlama, D = as.integer(D_ana)),
      tr
    )
  }
  ana_dt <- rbindlist(res_list)

  # 3) Opsiyonel Pilot: 2 kritik boş hücrede D=200 eşleştirilmiş kontrol
  kars_50_200 <- NULL
  if (pilot_50_200) {
    bos_ids <- sen_grid[standart == "yok" & covid == "yok", sen_id]
    acc200_top  <- acc_top[bos_ids]
    acc200_top2 <- acc_top2[bos_ids]
    acc200_fle  <- acc_fle[bos_ids]
    acc200_flt  <- acc_flt[bos_ids]
    for (d_idx in (D_ana + 1L):200L) {
      p <- cek_par_hazirla(d_idx)
      s1 <- sen_veriler[[bos_ids[1]]]
      p14 <- suzgec_yola_dilim(all_s0, w$ilk0, 0L, 9L, 10L, s1$Nm, s1$Rm, w$Om,
                               p$m, p$tau, p$ds, p$se, p$sp, p$nu, empty_mu, P, sid, dal_idx, p$d_idx)
      for (b_i in seq_along(bos_ids)) {
        sk <- sen_veriler[[bos_ids[b_i]]]
        p25 <- suzgec_yola_dilim(all_s0, w$ilk0, 10L, 20L, 10L, sk$Nm, sk$Rm, w$Om,
                                 p$m, p$tau, p$ds, p$se, p$sp, p$nu, p14$mu, P, sid, dal_idx, p$d_idx)
        acc200_top[[b_i]]  <- acc200_top[[b_i]]  + p25$top
        acc200_top2[[b_i]] <- acc200_top2[[b_i]] + p25$top2
        acc200_fle[[b_i]]  <- acc200_fle[[b_i]]  + p25$le
        acc200_flt[[b_i]]  <- acc200_flt[[b_i]]  + p25$lt
      }
    }
    kars_50_200 <- rbindlist(lapply(seq_along(bos_ids), function(b_i) {
      k <- bos_ids[b_i]; r <- sen_grid[k]; sk <- sen_veriler[[k]]
      zf200 <- z2_hesapla(sk, acc200_top[[b_i]], acc200_top2[[b_i]], acc200_fle[[b_i]], acc200_flt[[b_i]], 200L)
      tr200 <- testleri_kos(w, sk$Nm, sk$Rm, zf200$z2, zf200$f_le, zf200$f_lt, "ortak",
                            sadece_z2 = TRUE, cr2_yontem = cr2_yontem)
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

  pkg_list <- c("data.table", "Rcpp", "fixest", "clubSandwich", "did")
  pkg_surum <- setNames(vapply(pkg_list, function(x) as.character(packageVersion(x)), ""), pkg_list)

  list(
    ana = ana_dt,
    kars_50_200 = kars_50_200,
    tohum_dunya = tohum_dunya,
    p_komp = w$p_komp,
    cr2_yontem = cr2_yontem,
    pkg_surum = pkg_surum
  )
}

# CLI giriş noktası (konteyner / bulut işçisi doğrudan çağırır)
if (!interactive()) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) >= 7L) {
    cpp_yol    <- args[1]
    uret_yol   <- args[2]
    paket_yol  <- args[3]
    stan_yol   <- args[4]
    dal_idx    <- as.integer(args[5])
    pilot_flag <- as.integer(args[6]) == 1L
    out_rds    <- args[7]
    cr2_yontem <- if (length(args) >= 8L && nzchar(args[8])) args[8] else "woodbury"
    p_komp_arg <- if (length(args) >= 9L && nzchar(args[9])) as.numeric(args[9]) else NULL

    # U-11 (N-22 A): Taşınabilir derleme bayrakları (-O3 -ffp-contract=off, -march=native YOK)
    Sys.setenv(PKG_CXXFLAGS = "-O3 -ffp-contract=off")
    sourceCpp(cpp_yol)
    source(uret_yol)
    cr2_aday <- c(file.path(dirname(uret_yol), "cr2_yardimci.R"), "/app/cr2_yardimci.R", "R/cr2_yardimci.R")
    cr2_yol  <- cr2_aday[file.exists(cr2_aday)][1]
    if (is.na(cr2_yol)) stop("cr2_yardimci.R bulunamadı!")
    source(cr2_yol)
    paket <- readRDS(paket_yol)
    stan_obj <- readRDS(stan_yol)

    t0 <- Sys.time()
    son <- dal_calistir(paket, stan_obj, dal_idx = dal_idx, D_ana = 50L, P = 1000L,
                        pilot_50_200 = pilot_flag, cr2_yontem = cr2_yontem, p_komp = p_komp_arg)
    sure_sn <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
    son$sure_sn <- sure_sn
    son$r_surum <- R.version.string
    son$derleme_bayrak <- Sys.getenv("PKG_CXXFLAGS")
    saveRDS(son, out_rds, compress = "xz")
    cat(sprintf("OK|stan=%d|dal=%d|pilot=%d|cr2=%s|sure=%.2f\n",
                stan_obj$stan_id, dal_idx, as.integer(pilot_flag), cr2_yontem, sure_sn))
  }
}
