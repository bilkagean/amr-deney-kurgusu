# R/cr2_yardimci.R
# Sabit etkili doğrusal modellerde (H1: seri_id + ulke_yil, H2: seri_id + yil, H_A: seri_id)
# Bell–McCaffrey CR2 + Satterthwaite (Pustejovsky & Tipton 2018, JBES Teorem 1) kesin hesaplayıcısı.
#
# Neden gerekli (U-05):
#   1) clubSandwich 0.7.1 içinde vcovCR.fixest metodu yoktur; feols nesnesi doğrudan verildiğinde
#      vcovCR.default'a düşüp ham X ile sabit etkili bread'i karıştırır ve df'yi ~1,01'e çökertir.
#   2) Tekil sabit etki satırları (gözlem sayısı < 2) regresyon öncesi yinelemeli temizlenip
#      cluster vektörü aynı satırlara hizalanır (NA çökmesi = %0,0; β̂, SE ve df'ye etkisi tam 0).
#   3) Kesinlik ağırlıklı logit modellerinde (w_logit = 1 / Var(y_logit)) inverse_var = TRUE ile
#      çalışma varyansı Θ = W^{-1} olarak verilir (Pustejovsky–Tipton Teorem 1 tam denkliği).
#
# Hem 8. adım benzetiminde (cloud/modal_benzetim_isci.R) hem 10.–13. adım gerçek doğrulama
# analizlerinde aynı kesin yardımcı fonksiyon kullanılır.

suppressMessages({
  library(data.table)
  library(fixest)
  library(clubSandwich)
})

# Tekil sabit etki satırlarını (gözlem < 2) yinelemeli olarak temizle (β̂ ve artık katkısı tam 0)
tekil_fe_temizle <- function(dt, fe_sutunlar, gerekli_sutunlar = NULL) {
  d <- copy(dt)
  if (!is.null(gerekli_sutunlar)) {
    ok <- rep(TRUE, nrow(d))
    for (col in gerekli_sutunlar) {
      v <- d[[col]]
      ok <- ok & !is.na(v) & (if (is.numeric(v)) is.finite(v) else TRUE)
    }
    d <- d[ok]
  }
  repeat {
    n0 <- nrow(d)
    if (n0 == 0L) break
    for (fc in fe_sutunlar) {
      d[, .fe_cnt := .N, by = c(fc)]
      d <- d[.fe_cnt >= 2L]
      d[, .fe_cnt := NULL]
    }
    if (nrow(d) == n0) break
  }
  d
}

# Tek yönlü küme-içi sabit etki (seri_id) için kapalı form ağırlıklı/ağırlıksız merkezleme (1e-16 kesin)
tek_fe_merkezle <- function(mat, grp, w = NULL) {
  out <- mat
  g_id <- match(grp, unique(grp))
  if (is.null(w)) {
    cnt <- tabulate(g_id)
    for (j in seq_len(ncol(mat))) {
      m_g <- rowsum(mat[, j], g_id, reorder = FALSE)[, 1] / cnt
      out[, j] <- mat[, j] - m_g[g_id]
    }
  } else {
    sw <- rowsum(w, g_id, reorder = FALSE)[, 1]
    for (j in seq_len(ncol(mat))) {
      m_g <- rowsum(w * mat[, j], g_id, reorder = FALSE)[, 1] / sw
      out[, j] <- mat[, j] - m_g[g_id]
    }
  }
  out
}

# Temizlenmiş veride küme-içi (nested) sabit etkileri merkezleyip lm() + clubSandwich CR2 kur
# - fe_nested: cluster (iso3) içinde tamamen yuvalanmış sabit etkiler (ör. c("seri_id", "ulke_yil") veya "seri_id")
# - fe_cross:  kümeler arası sabit etki (ör. H2 için "yil"); açık kukla olarak lm()'de tutulur (Pustejovsky-Tipton)
cr2_fe_fit <- function(dt, y_col, x_cols, fe_nested, cluster_col = "iso3",
                       fe_cross = NULL, w_col = NULL, tol = 1e-13) {
  tum_fe <- c(fe_nested, fe_cross)
  gerekli <- c(y_col, x_cols, tum_fe, cluster_col, w_col)
  d <- tekil_fe_temizle(dt, fe_sutunlar = tum_fe, gerekli_sutunlar = gerekli)
  if (!is.null(w_col)) {
    d <- d[get(w_col) > 0]
    d <- tekil_fe_temizle(d, fe_sutunlar = tum_fe)
  }
  if (nrow(d) < 10L || uniqueN(d[[cluster_col]]) < 3L) {
    stop("Tekil temizlik sonrası yetersiz gözlem/küme")
  }

  w <- if (is.null(w_col)) NULL else as.numeric(d[[w_col]])
  X_ana <- as.matrix(d[, ..x_cols])
  y_vec <- as.numeric(d[[y_col]])

  # Kümeler arası sabit etki varsa (H2'de yil), referans düzeyi dışındaki kuklaları ekle
  cross_cols <- character()
  if (!is.null(fe_cross)) {
    for (cc in fe_cross) {
      f_cc <- droplevels(as.factor(d[[cc]]))
      if (nlevels(f_cc) >= 2L) {
        mm <- model.matrix(~ f_cc)[, -1, drop = FALSE]
        colnames(mm) <- paste0(".cr_", cc, "_", seq_len(ncol(mm)))
        X_ana <- cbind(X_ana, mm)
        cross_cols <- c(cross_cols, colnames(mm))
      }
    }
  }

  M <- cbind(.y = y_vec, X_ana)

  # Küme-içi sabit etkileri merkezle
  if (length(fe_nested) == 1L) {
    M_dm <- tek_fe_merkezle(M, d[[fe_nested]], w = w)
  } else {
    fe_df <- as.data.frame(d[, ..fe_nested])
    M_dm <- if (is.null(w)) {
      fixest::demean(M, f = fe_df, nthreads = 1L, notes = FALSE,
                     iter = 5000L, tol = tol, na.rm = FALSE, as.matrix = TRUE)
    } else {
      fixest::demean(M, f = fe_df, weights = w, nthreads = 1L, notes = FALSE,
                     iter = 5000L, tol = tol, na.rm = FALSE, as.matrix = TRUE)
    }
  }

  y_dm <- M_dm[, 1]
  X_dm <- M_dm[, -1, drop = FALSE]

  # Sabit etkilerce tamamen yutulan (sıfır normlu) sütunları at
  col_norm <- sqrt(colSums(X_dm^2))
  aktif <- col_norm > 1e-10
  X_dm <- X_dm[, aktif, drop = FALSE]
  if (ncol(X_dm) == 0L) stop("Merkezleme sonrası aktif açıklayıcı kalmadı")

  # Kesinlik ağırlıklı (w_logit = 1/Var) modellerde sqrt(w) ile ön-çarpım (kanonik GLS: Var(e*) = I):
  # Pustejovsky & Tipton (2018, JBES Eq. 7) Teorem 1 gereği tam kuklalı GLS lm() ile 1e-15 birebir denk!
  if (!is.null(w)) {
    sw <- sqrt(w)
    y_dm <- y_dm * sw
    X_dm <- X_dm * sw
  }

  df_lm <- as.data.frame(X_dm)
  df_lm$.y <- y_dm
  fit <- lm(.y ~ . - 1, data = df_lm)

  # Tam doğrusal bağımlı (aliased) sütunlar varsa lm'den çıkarıp temiz tam-rank model kur
  b <- coef(fit)
  if (any(is.na(b))) {
    keep_nm <- names(b)[!is.na(b)]
    df_lm <- df_lm[, c(".y", keep_nm), drop = FALSE]
    fit <- lm(.y ~ . - 1, data = df_lm)
  }

  V <- clubSandwich::vcovCR(
    fit,
    cluster = d[[cluster_col]],
    type = "CR2",
    inverse_var = TRUE
  )
  list(fit = fit, vcov = V, data = d, cluster = d[[cluster_col]], n_obs = nrow(d))
}

# H1: Sun-Abraham açık tasarım matrisi + kohort-payı ağırlıklı kontrastlar + kesin CR2/Satterthwaite
sunab_cr2_kesin <- function(d, y_col, w_col = NULL) {
  d <- copy(d)
  # Önce tekil sabit etkileri temizle ki ağırlık (kohort payı) gerçek tahmin örnekleminden hesaplansın
  d <- tekil_fe_temizle(d, fe_sutunlar = c("seri_id", "ulke_yil"),
                        gerekli_sutunlar = c(y_col, "h_cov", "logN", "iso3", w_col))
  if (!is.null(w_col)) {
    d <- d[get(w_col) > 0]
    d <- tekil_fe_temizle(d, fe_sutunlar = c("seri_id", "ulke_yil"))
  }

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
  x_tumu <- c(sutunlar, "h_cov", "logN")

  res <- cr2_fe_fit(d, y_col = y_col, x_cols = x_tumu,
                    fe_nested = c("seri_id", "ulke_yil"),
                    cluster_col = "iso3", fe_cross = NULL, w_col = w_col)
  keep <- names(coef(res$fit))
  meta_k <- meta[nm %in% keep]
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
  lc <- clubSandwich::linear_contrast(res$fit, vcov = res$vcov, contrasts = K_mat,
                                      level = 0.90, test = "Satterthwaite", p_values = TRUE)
  att_r <- lc[lc$Coef == "att", ]
  t_att <- att_r$Est / att_r$SE
  p_tek <- pt(t_att, df = att_r$df, lower.tail = FALSE)
  pre_r <- lc[lc$Coef != "att", ]
  max_pre_ci90 <- if (nrow(pre_r) > 0L) max(abs(c(pre_r$CI_L, pre_r$CI_U)), na.rm = TRUE) else NA_real_

  list(est = att_r$Est, se = att_r$SE, df = att_r$df, t = t_att,
       p_tek = p_tek, max_pre_ci90 = max_pre_ci90, n_obs = res$n_obs)
}

# H2: seri_id (küme içi) + yil (küme dışı, açık kukla) -> kesin CR2/Satterthwaite
h2_cr2_kesin <- function(d, y_col, w_col = NULL) {
  res <- cr2_fe_fit(d, y_col = y_col, x_cols = c("yog", "yog22", "logN"),
                    fe_nested = "seri_id", cluster_col = "iso3",
                    fe_cross = "yil", w_col = w_col)
  ct <- clubSandwich::coef_test(res$fit, vcov = res$vcov, test = "Satterthwaite", coefs = "yog")
  t2 <- ct$beta[1] / ct$SE[1]
  list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = t2,
       p_tek = pt(t2, df = ct$df_Satt[1], lower.tail = FALSE), n_obs = res$n_obs)
}

# H_A: seri_id (küme içi) -> kesin CR2/Satterthwaite
ha_cr2_kesin <- function(d, post_col) {
  res <- cr2_fe_fit(d, y_col = "z2", x_cols = post_col,
                    fe_nested = "seri_id", cluster_col = "iso3",
                    fe_cross = NULL, w_col = NULL)
  ct <- clubSandwich::coef_test(res$fit, vcov = res$vcov, test = "Satterthwaite", coefs = post_col)
  tt <- ct$beta[1] / ct$SE[1]
  list(est = ct$beta[1], se = ct$SE[1], df = ct$df_Satt[1], t = tt,
       p_tek = pt(tt, df = ct$df_Satt[1], lower.tail = FALSE), n_obs = res$n_obs)
}
