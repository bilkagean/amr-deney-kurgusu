# R/cr2_yardimci.R
# Sabit etkili doğrusal modellerde (H1: seri_id + ulke_yil, H2: seri_id + yil, H_A: seri_id)
# Bell–McCaffrey CR2 + Satterthwaite (Pustejovsky & Tipton 2018, JBES Teorem 1) kesin hesaplayıcısı.
#
# Uygulama notları:
#   - U-05 (14.12.2026): Tekil FE temizliği + küme-içi merkezleme + kanonik GLS (sqrt(w) ön-çarpımı).
#   - U-11 (16.12.2026, N-22 A): Kesin p x p Woodbury özdeğer ayrıştırması (yontem = "woodbury"):
#       * n_g x n_g (~250 x 250) yoğun (I - H_gg)^{-1/2} yerine p x p B_g = C' (X_g' X_g) C
#         özdeğer ayrıştırması (1 - lambda_k > 1e-12 Moore-Penrose eşiği, clubSandwich:::matrix_power
#         tol = -12 ile birebir).
#       * Göreli fark <= 1e-9, pilot dallarında %100 aynı ret kararları, rank-eksik / genelleştirilmiş
#         ters uç durumu testte doğrulanır (scripts/08c_cr2_denklik_testi.R).
#       * Gerçek doğrulama analizinde (10–13) yontem = "ikisi" ile Woodbury ve clubSandwich birlikte
#         koşar ve sayısal uyum raporlanır.
#   - D-07a B (16.12.2026): sunab_cr2_kesin(), k = -4, -3, -2 öncül yıllarının kaçının hesaplandığını
#     (pre_n, tam geçerliyse 3) döndürür; herhangi biri eksik veya NA ise max_pre_ci90 = NA_real_ olur.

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

# U-11: Kanonik GLS (Theta = I, W = I) tam-rank X (N x p), y (N) ve cluster için
# kesin p x p Woodbury CR2 varyans matrisi + Satterthwaite kontrast değerlendiricisi
woodbury_cr2_hesapla <- function(X, y, cluster, tol_eig = 1e-12) {
  p <- ncol(X)
  N <- nrow(X)
  cl_f <- droplevels(as.factor(cluster))
  J <- nlevels(cl_f)
  if (J < 2L) stop("Woodbury CR2 için en az 2 küme gerekli")

  # QR ile tam-rank sütun seçimi ve yüksek kararlılıklı OLS (lm() ile makine hassasiyetinde aynı)
  qr_x <- qr(X, LAPACK = FALSE)
  r_rank <- qr_x$rank
  if (r_rank < p) {
    keep_idx <- sort(qr_x$pivot[seq_len(r_rank)])
    X <- X[, keep_idx, drop = FALSE]
    p <- ncol(X)
    qr_x <- qr(X, LAPACK = FALSE)
  }

  beta <- qr.coef(qr_x, y)
  names(beta) <- colnames(X)
  resid <- as.numeric(y - X %*% beta)

  # M = (X' X)^{-1} ve C = t(chol(M))  (M = C %*% t(C))
  R_qr <- qr.R(qr_x)
  # Sütun permütasyonunu geri çöz
  inv_piv <- order(qr_x$pivot)
  R_inv <- backsolve(R_qr, diag(p))
  R_inv <- R_inv[inv_piv, , drop = FALSE]
  M <- tcrossprod(R_inv)
  # Simetri zorla ve C = t(chol(M))
  M <- 0.5 * (M + t(M))
  C_mat <- t(chol(M))

  cl_idx <- split(seq_len(N), cl_f)
  # Küme başına p x p B_g = C' (X_g' X_g) C özdeğer ayrıştırması
  #   S_g = Q diag( I(1 - lam > tol_eig) / sqrt(1 - lam) ) Q'
  #   M E_g e_g = C S_g C' (X_g' e_g)
  #   Satterthwaite için:
  #     H_g^T (c için) -> h_g = (B_g S_g) a,  burada a = C' c
  #     P_diag_g(c) - ||h_g||^2 = a' (S_g B_g S_g - B_g S_g^2 B_g) a
  #                             = a' Q diag( I(1 - lam > tol_eig) * lam ) Q' a
  meat_c <- matrix(0, p, p)
  BS_list <- vector("list", J)
  SBS_list <- vector("list", J)

  for (g in seq_len(J)) {
    idx <- cl_idx[[g]]
    Xg <- X[idx, , drop = FALSE]
    eg <- resid[idx]
    Zg <- crossprod(Xg)             # p x p
    rg <- as.numeric(crossprod(Xg, eg)) # p

    Bg <- crossprod(C_mat, Zg %*% C_mat)
    Bg <- 0.5 * (Bg + t(Bg))
    eig <- eigen(Bg, symmetric = TRUE)
    lam <- eig$values
    Q   <- eig$vectors

    # clubSandwich:::matrix_power(..., p = -1/2, tol = -12) ile birebir eşik: 1 - lam > 1e-12
    oml <- 1.0 - lam
    aktif <- oml > tol_eig
    d_S <- ifelse(aktif, 1.0 / sqrt(pmax(oml, tol_eig)), 0.0)
    # Sayısal negatif lam (~ -1e-16) kırpılır (H_gg PSD)
    lam_pos <- pmax(lam, 0.0)
    d_BS  <- ifelse(aktif, lam_pos / sqrt(pmax(oml, tol_eig)), 0.0)
    d_SBS <- ifelse(aktif, lam_pos / pmax(oml, tol_eig), 0.0)

    # S_g (C' r_g)
    Ctr <- as.numeric(crossprod(C_mat, rg))
    q_ctr <- as.numeric(crossprod(Q, Ctr))
    u_g <- as.numeric(Q %*% (d_S * q_ctr))
    meat_c <- meat_c + tcrossprod(u_g)

    # Satterthwaite matrisleri (p x p)
    BS_list[[g]]  <- Q %*% (d_BS * t(Q))
    SBS_list[[g]] <- Q %*% (d_SBS * t(Q))
  }

  V <- C_mat %*% meat_c %*% t(C_mat)
  V <- 0.5 * (V + t(V))
  rownames(V) <- colnames(V) <- colnames(X)

  list(
    beta = beta,
    vcov = V,
    C_mat = C_mat,
    BS_list = BS_list,
    SBS_list = SBS_list,
    J = J,
    n_obs = N,
    coef_names = colnames(X)
  )
}

# Woodbury CR2 nesnesi üzerinde K_mat (m x p) kontrastları için Est, SE, df_Satt, t, %90 GA hesapla
woodbury_kontrast <- function(wb, K_mat, level = 0.90) {
  if (is.null(dim(K_mat))) {
    K_mat <- matrix(K_mat, nrow = 1L, dimnames = list("c1", names(K_mat)))
  }
  m <- nrow(K_mat)
  J <- wb$J
  C_mat <- wb$C_mat
  BS_list <- wb$BS_list
  SBS_list <- wb$SBS_list

  est <- numeric(m)
  se  <- numeric(m)
  df  <- numeric(m)
  ci_l <- numeric(m)
  ci_u <- numeric(m)

  alpha_2 <- (1.0 - level) / 2.0
  for (r in seq_len(m)) {
    c_vec <- as.numeric(K_mat[r, wb$coef_names])
    est[r] <- sum(c_vec * wb$beta)
    var_r  <- as.numeric(crossprod(c_vec, wb$vcov %*% c_vec))
    se[r]  <- sqrt(max(var_r, 0.0))

    # a = C' c (p-vektör)
    a <- as.numeric(crossprod(C_mat, c_vec))
    # H_mat: p x J, sütun g = BS_g %*% a
    H_mat <- matrix(0.0, length(a), J)
    diag_G <- numeric(J)
    for (g in seq_len(J)) {
      H_mat[, g] <- as.numeric(BS_list[[g]] %*% a)
      diag_G[g]  <- as.numeric(crossprod(a, SBS_list[[g]] %*% a))
    }
    P_mat <- -crossprod(H_mat)
    diag(P_mat) <- diag(P_mat) + diag_G

    E_val <- sum(diag(P_mat))
    V_val <- 2.0 * sum(P_mat^2)
    df[r] <- if (V_val > 0) (2.0 * E_val^2 / V_val) else NA_real_

    if (is.finite(df[r]) && df[r] > 0 && is.finite(se[r])) {
      tcrit <- qt(1.0 - alpha_2, df = df[r])
      ci_l[r] <- est[r] - tcrit * se[r]
      ci_u[r] <- est[r] + tcrit * se[r]
    } else {
      ci_l[r] <- NA_real_
      ci_u[r] <- NA_real_
    }
  }

  data.frame(
    Coef = rownames(K_mat),
    Est = est,
    SE = se,
    df = df,
    CI_L = ci_l,
    CI_U = ci_u,
    stringsAsFactors = FALSE
  )
}

# Temizlenmiş veride küme-içi (nested) sabit etkileri merkezleyip CR2 kur
# yontem:
#   - "woodbury"     : U-11 kesin p x p Woodbury CR2 (Run 4 varsayılanı)
#   - "clubSandwich" : U-05 referans lm() + clubSandwich::vcovCR
#   - "ikisi"        : N-22 A gerçek analiz (10–13): ikisi birlikte koşar, göreli uyum kontrol edilir
cr2_fe_fit <- function(dt, y_col, x_cols, fe_nested, cluster_col = "iso3",
                       fe_cross = NULL, w_col = NULL, tol = 1e-13,
                       yontem = c("woodbury", "clubSandwich", "ikisi")) {
  yontem <- match.arg(yontem)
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
  if (!is.null(fe_cross)) {
    for (cc in fe_cross) {
      f_cc <- droplevels(as.factor(d[[cc]]))
      if (nlevels(f_cc) >= 2L) {
        mm <- model.matrix(~ f_cc)[, -1, drop = FALSE]
        colnames(mm) <- paste0(".cr_", cc, "_", seq_len(ncol(mm)))
        X_ana <- cbind(X_ana, mm)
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

  # Kesinlik ağırlıklı (w_logit = 1/Var) modellerde sqrt(w) ile ön-çarpım (kanonik GLS: Var(e*) = I)
  if (!is.null(w)) {
    sw <- sqrt(w)
    y_dm <- y_dm * sw
    X_dm <- X_dm * sw
  }

  cl_vec <- d[[cluster_col]]

  # Tam doğrusal bağımlı (aliased) sütunları temizle (iki yöntem de aynı sütun kümesini görsün)
  qr0 <- qr(X_dm, LAPACK = FALSE)
  if (qr0$rank < ncol(X_dm)) {
    keep_idx <- sort(qr0$pivot[seq_len(qr0$rank)])
    X_dm <- X_dm[, keep_idx, drop = FALSE]
  }

  wb <- NULL; fit <- NULL; V_cs <- NULL
  if (yontem %in% c("woodbury", "ikisi")) {
    wb <- woodbury_cr2_hesapla(X_dm, y_dm, cl_vec)
  }
  if (yontem %in% c("clubSandwich", "ikisi")) {
    df_lm <- as.data.frame(X_dm)
    df_lm$.y <- y_dm
    fit <- lm(.y ~ . - 1, data = df_lm)
    b <- coef(fit)
    if (any(is.na(b))) {
      keep_nm <- names(b)[!is.na(b)]
      df_lm <- df_lm[, c(".y", keep_nm), drop = FALSE]
      fit <- lm(.y ~ . - 1, data = df_lm)
    }
    V_cs <- clubSandwich::vcovCR(fit, cluster = cl_vec, type = "CR2", inverse_var = TRUE)
  }

  keep_names <- if (!is.null(wb)) wb$coef_names else names(coef(fit))
  list(
    yontem = yontem,
    wb = wb,
    fit = fit,
    vcov = if (!is.null(V_cs)) V_cs else wb$vcov,
    vcov_wb = if (!is.null(wb)) wb$vcov else NULL,
    vcov_cs = V_cs,
    coef_names = keep_names,
    data = d,
    cluster = cl_vec,
    n_obs = nrow(d)
  )
}

# Ortak kontrast değerlendiricisi (yontem = "woodbury" / "clubSandwich" / "ikisi")
cr2_kontrast_degerlendir <- function(res, K_mat, level = 0.90) {
  lc_wb <- if (!is.null(res$wb)) woodbury_kontrast(res$wb, K_mat, level = level) else NULL
  lc_cs <- NULL
  if (!is.null(res$fit)) {
    lc_raw <- clubSandwich::linear_contrast(res$fit, vcov = res$vcov_cs, contrasts = K_mat,
                                            level = level, test = "Satterthwaite", p_values = TRUE)
    lc_cs <- data.frame(
      Coef = as.character(lc_raw$Coef),
      Est = as.numeric(lc_raw$Est),
      SE = as.numeric(lc_raw$SE),
      df = as.numeric(lc_raw$df),
      CI_L = as.numeric(lc_raw$CI_L),
      CI_U = as.numeric(lc_raw$CI_U),
      stringsAsFactors = FALSE
    )
  }

  if (res$yontem == "ikisi") {
    rel_fark <- function(a, b) max(abs(a - b) / pmax(abs(b), 1e-12), na.rm = TRUE)
    uyum <- list(
      goreli_est = rel_fark(lc_wb$Est, lc_cs$Est),
      goreli_se  = rel_fark(lc_wb$SE,  lc_cs$SE),
      goreli_df  = rel_fark(lc_wb$df,  lc_cs$df)
    )
    if (max(uyum$goreli_est, uyum$goreli_se, uyum$goreli_df) > 1e-9) {
      warning(sprintf("N-22 A UYARI: Woodbury vs clubSandwich göreli fark > 1e-9 (est=%.2e, se=%.2e, df=%.2e)",
                      uyum$goreli_est, uyum$goreli_se, uyum$goreli_df))
    }
    attr(lc_wb, "cs_karsilastirma") <- lc_cs
    attr(lc_wb, "uyum") <- uyum
    return(lc_wb)
  }
  if (res$yontem == "woodbury") lc_wb else lc_cs
}

# H1: Sun-Abraham açık tasarım matrisi + kohort-payı ağırlıklı kontrastlar + kesin CR2/Satterthwaite
sunab_cr2_kesin <- function(d, y_col, w_col = NULL, yontem = "woodbury") {
  d <- copy(d)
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
                    cluster_col = "iso3", fe_cross = NULL, w_col = w_col, yontem = yontem)
  keep <- res$coef_names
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
  lc <- cr2_kontrast_degerlendir(res, K_mat, level = 0.90)

  att_r <- lc[lc$Coef == "att", ]
  t_att <- att_r$Est / att_r$SE
  p_tek <- pt(t_att, df = att_r$df, lower.tail = FALSE)

  # D-07a B: 3 öncül yılın (k = -4, -3, -2) tamamı sonlu hesaplanmalı; biri bile eksikse TOST geçmedi!
  pre_r <- lc[lc$Coef != "att", ]
  pre_ok <- is.finite(pre_r$CI_L) & is.finite(pre_r$CI_U)
  pre_n <- sum(pre_ok)
  max_pre_ci90 <- if (pre_n == 3L) max(abs(c(pre_r$CI_L[pre_ok], pre_r$CI_U[pre_ok]))) else NA_real_

  list(est = att_r$Est, se = att_r$SE, df = att_r$df, t = t_att,
       p_tek = p_tek, max_pre_ci90 = max_pre_ci90, pre_n = as.integer(pre_n),
       n_obs = res$n_obs, uyum = attr(lc, "uyum"))
}

# H2: seri_id (küme içi) + yil (küme dışı, açık kukla) -> kesin CR2/Satterthwaite
h2_cr2_kesin <- function(d, y_col, w_col = NULL, yontem = "woodbury") {
  res <- cr2_fe_fit(d, y_col = y_col, x_cols = c("yog", "yog22", "logN"),
                    fe_nested = "seri_id", cluster_col = "iso3",
                    fe_cross = "yil", w_col = w_col, yontem = yontem)
  keep <- res$coef_names
  v <- setNames(numeric(length(keep)), keep)
  v["yog"] <- 1.0
  K_mat <- rbind(yog = v)
  lc <- cr2_kontrast_degerlendir(res, K_mat, level = 0.95)
  t2 <- lc$Est[1] / lc$SE[1]
  list(est = lc$Est[1], se = lc$SE[1], df = lc$df[1], t = t2,
       p_tek = pt(t2, df = lc$df[1], lower.tail = FALSE),
       n_obs = res$n_obs, uyum = attr(lc, "uyum"))
}

# H_A: seri_id (küme içi) -> kesin CR2/Satterthwaite
ha_cr2_kesin <- function(d, post_col, yontem = "woodbury") {
  res <- cr2_fe_fit(d, y_col = "z2", x_cols = post_col,
                    fe_nested = "seri_id", cluster_col = "iso3",
                    fe_cross = NULL, w_col = NULL, yontem = yontem)
  keep <- res$coef_names
  v <- setNames(numeric(length(keep)), keep)
  v[post_col] <- 1.0
  K_mat <- rbind(post = v)
  lc <- cr2_kontrast_degerlendir(res, K_mat, level = 0.95)
  tt <- lc$Est[1] / lc$SE[1]
  list(est = lc$Est[1], se = lc$SE[1], df = lc$df[1], t = tt,
       p_tek = pt(tt, df = lc$df[1], lower.tail = FALSE),
       n_obs = res$n_obs, uyum = attr(lc, "uyum"))
}
