# R/benzetim_veri_uret.R
# 8. adım benzetim (ön kayıt Bölüm 11; sapmalar S-08, S-09) ortak 21 yıllık yapay veri üreteci.
#
# Tasarım kuralları (S-08 + Claude ikinci gözü 6 kuralı):
#   1) Eğitim dönemi (2005–2014) tamamen temizdir: Standart, COVID, Kompozisyon ve Zamanlama
#      faktörleri YALNIZ test döneminde (2015–2025) uygulanır.
#   2) Doğrulama dünyası her dalda eğitim ülkelerinden TAMAMEN BAĞIMSIZ üretilir (yeni u_i,
#      yeni v_s, yeni mu_ilk, yeni N/eksiklik profili, yeni gürültü).
#   3) Zamanlama = "kademeli" geçişi 2019 kohortu için {2019, 2020, 2021}, 2020 kohortu için
#      {2020, 2021, 2022} yıllarına dağılır (yayın yılı öncesi geçiş olmaz; 2015–2018 dalı
#      Standart x Zamanlama boyunca birebir ortak kalır -> Yol A bit-birebir kesin).
#   4) Ham ATLAS/GLASS verisi ya da doğrulama ülkesi KULLANILMAZ; yalnız keşif 2005–2014 E1
#      parametre özetini, 06g logit SS'lerini ve kamuya açık Eurostat aşırı ölümünü içeren
#      benzetim_parametre_paketi.rds okunur.

YIL_BAS <- 2005L
YIL_EGIT_SON <- 2014L
YIL_TEST_BAS <- 2015L
YIL_SON <- 2025L
YILLAR <- YIL_BAS:YIL_SON
NYIL <- length(YILLAR)

# ----------------------------------------------------------------------------------------------
# 1. Eğitim dönemi (2005–2014) sentetik Stan verisi üretici (4 eğitim koşulu: I x aşırı)
# ----------------------------------------------------------------------------------------------
uret_egitim_verisi <- function(paket, I_ulke, asiri_duzey = c("dusuk", "yuksek", "medyan"), tohum) {
  asiri_duzey <- match.arg(asiri_duzey)
  set.seed(as.integer(tohum))

  gr <- paket$gruplar
  G <- nrow(gr)
  par <- paket$par[[asiri_duzey]]
  prof <- paket$ulke_profilleri
  n_prof <- length(prof)

  # I_ulke adet anonim ülke N/eksiklik profili çek (15 için permütasyon, 30 için 2x permütasyon)
  sec_prof <- if (I_ulke <= n_prof) {
    sample.int(n_prof, I_ulke, replace = FALSE)
  } else {
    c(sample.int(n_prof, n_prof, replace = FALSE),
      sample.int(n_prof, I_ulke - n_prof, replace = TRUE))
  }

  # Ülke eğilim sapmaları u_i ~ N(0, s_u)
  u_i <- rnorm(I_ulke, 0, par$s_u)

  egit_yillar <- YIL_BAS:YIL_EGIT_SON
  n_ey <- length(egit_yillar)

  seri_list <- vector("list", I_ulke * G)
  ob_list   <- vector("list", I_ulke * G)
  s_say <- 0L

  for (ii in seq_len(I_ulke)) {
    pr <- prof[[sec_prof[ii]]]
    for (gg in seq_len(G)) {
      # İlk olası gözlem yılı (Acinetobacter >= 2012, diğerleri profilin ilk yılı)
      ilk_olasi <- pr$ilk_yil[gg]
      if (is.na(ilk_olasi) || ilk_olasi > YIL_EGIT_SON) ilk_olasi <- if (gr$bagli[gg]) 2012L else 2005L
      y_vec <- ilk_olasi:YIL_EGIT_SON
      ny <- length(y_vec)

      # Gözlemlilik göstergesi (eğitimde en az 1 gözlem garanti edilir)
      p_obs <- pr$obs_oran[gg]
      if (is.na(p_obs) || p_obs <= 0) p_obs <- 0.85
      goz <- rbinom(ny, 1L, p_obs) == 1L
      if (!any(goz)) goz[1L] <- TRUE
      # İlk gözlemli yıldan itibaren seri başlar (R/veri_kesif.R ile birebir aynı kural)
      ilk_idx <- which(goz)[1L]
      y_vec <- y_vec[ilk_idx:ny]
      goz   <- goz[ilk_idx:ny]
      ny    <- length(y_vec)

      # N sayımları (keşif ülke x grup logN profilinden)
      mu_lN <- pr$logN_ort[gg]; sd_lN <- pr$logN_ss[gg]
      if (is.na(mu_lN)) mu_lN <- paket$grup_logN_ort[gg]
      if (is.na(sd_lN) || sd_lN < 0.05) sd_lN <- paket$grup_logN_ss[gg]
      N_vec <- pmin(pmax(as.integer(round(exp(rnorm(ny, mu_lN, sd_lN)))), 5L), 50000L)

      # E1 durum-uzay dinamiği
      v_s  <- rnorm(1L, 0, par$s_v)
      ds_s <- par$delta_g[gg] + u_i[ii] + v_s
      mu <- numeric(ny)
      mu[1L] <- rnorm(1L, par$m_g[gg], par$tau_g[gg])
      if (ny > 1L) {
        for (t in 2:ny) mu[t] <- mu[t - 1L] + ds_s + rnorm(1L, 0, par$sigma_eta[gg])
      }
      th <- mu + par$sigma_eps[gg] * rt(ny, df = par$nu[gg])
      R_vec <- rbinom(ny, N_vec, plogis(th))

      s_say <- s_say + 1L
      seri_list[[s_say]] <- data.table::data.table(
        s = s_say, i = ii, g = gg, ilk_yil = y_vec[1L], T_s = ny
      )
      g_idx <- which(goz)
      ob_list[[s_say]] <- data.table::data.table(
        s = s_say, i = ii, g = gg, yil = y_vec[g_idx],
        ob_t = g_idx, N = N_vec[g_idx], R = R_vec[g_idx]
      )
    }
  }

  seri <- data.table::rbindlist(seri_list[seq_len(s_say)])
  ob   <- data.table::rbindlist(ob_list[seq_len(s_say)])
  data.table::setorder(ob, s, ob_t)

  ob_n <- ob[, .N, by = s][data.table::data.table(s = seri$s), on = "s"][is.na(N), N := 0L][order(s), N]
  ob_bas <- as.integer(c(1L, head(cumsum(ob_n), -1L) + 1L))

  stan_veri <- list(
    S = nrow(seri),
    G = as.integer(G),
    I = as.integer(I_ulke),
    g_of = as.integer(seri$g),
    i_of = as.integer(seri$i),
    T_s  = as.integer(seri$T_s),
    K = nrow(ob),
    R = as.integer(ob$R),
    N = as.integer(ob$N),
    ob_bas = ob_bas,
    ob_n   = as.integer(ob_n),
    ob_t   = as.integer(ob$ob_t),
    ob_g   = as.integer(ob$g),
    theta_hat = log((ob$R + 0.5) / (ob$N - ob$R + 0.5)),
    theta_se  = sqrt(1 / (ob$R + 0.5) + 1 / (ob$N - ob$R + 0.5)),
    G_free   = as.integer(sum(!gr$bagli)),
    free_idx = as.integer(gr$free_idx),
    G_gn     = as.integer(sum(gr$gram_negatif)),
    gn_idx   = as.integer(gr[gram_negatif == TRUE, free_idx])
  )

  list(stan_veri = stan_veri, seri = seri, ob = ob,
       I_ulke = I_ulke, asiri_duzey = asiri_duzey, tohum = tohum)
}

# ----------------------------------------------------------------------------------------------
# 2. Bağımsız 21 yıllık (2005–2025) doğrulama dünyası + 24 senaryolu Yol A müdahale matrisleri
# ----------------------------------------------------------------------------------------------
uret_dogrulama_dunyasi <- function(paket, I_ulke, asiri_duzey = c("dusuk", "yuksek", "medyan"), tohum, p_komp = NULL) {
  asiri_duzey <- match.arg(asiri_duzey)
  set.seed(as.integer(tohum))
  if (is.null(p_komp)) {
    # D-11 A (16.12.2026): Keşif 2005–2014 O7 (ülke × patojen × yıl toplam N) oranı = 68 / 868
    p_komp <- if (!is.null(paket$p_komp) && is.finite(paket$p_komp)) as.numeric(paket$p_komp) else (68 / 868)
  }

  gr <- paket$gruplar
  G <- nrow(gr)
  par <- paket$par[[asiri_duzey]]
  prof <- paket$ulke_profilleri
  n_prof <- length(prof)

  # Eğitimden TAMAMEN BAĞIMSIZ ülke profilleri, Eurostat COVID profilleri ve rastgele etkiler
  sec_prof <- if (I_ulke <= n_prof) {
    sample.int(n_prof, I_ulke, replace = FALSE)
  } else {
    c(sample.int(n_prof, n_prof, replace = FALSE),
      sample.int(n_prof, I_ulke - n_prof, replace = TRUE))
  }

  eu <- paket$eurostat_havuz
  sec_eu <- if (I_ulke <= nrow(eu)) {
    sample.int(nrow(eu), I_ulke, replace = FALSE)
  } else {
    c(sample.int(nrow(eu), nrow(eu), replace = FALSE),
      sample.int(nrow(eu), I_ulke - nrow(eu), replace = TRUE))
  }
  ulke_cov <- data.table::data.table(
    i = seq_len(I_ulke),
    iso3 = sprintf("V%02d", seq_len(I_ulke)),
    e20 = eu$e20[sec_eu],
    e21 = eu$e21[sec_eu],
    e22 = eu$e22[sec_eu],
    # Kademeli geçiş gecikmesi: {0, 1, 2} yıl -> 2019 kohortu {2019,2020,2021}, 2020 kohortu {2020,2021,2022}
    kad_kayma = rep(0:2, length.out = I_ulke)[sample.int(I_ulke)]
  )
  ortanca_cov <- paket$eurostat_ortanca_20_21

  S <- I_ulke * G
  seri <- data.table::CJ(i = seq_len(I_ulke), g = seq_len(G))
  data.table::setorder(seri, i, g)
  seri[, s := .I]
  seri[, iso3 := ulke_cov$iso3[i]]
  seri[, seri_id := paste0(iso3, "_", g)]
  seri[, h1_rol := gr$h1_rol[g]]
  seri[, hastane := gr$hastane[g]]
  seri[, bagli := gr$bagli[g]]
  seri[, nadir_logit_haric := gr$nadir_logit_haric[g]]

  u_i <- rnorm(I_ulke, 0, par$s_u)
  v_s <- rnorm(S, 0, par$s_v)

  Nm_base <- matrix(1L, S, NYIL)
  Om      <- matrix(0L, S, NYIL)
  ilk0    <- integer(S)
  mu_base <- matrix(NA_real_, S, NYIL)
  th_base <- matrix(NA_real_, S, NYIL)
  # Ortak rastgele sayılar (CRN): tüm 24 dalda aynı taban gürültüsü + ortak standart normal şoklar
  u_binom <- matrix(runif(S * NYIL), S, NYIL)
  z_shock <- matrix(rnorm(S * NYIL), S, NYIL)

  for (s in seq_len(S)) {
    ii <- seri$i[s]; gg <- seri$g[s]
    pr <- prof[[sec_prof[ii]]]
    ilk_olasi <- pr$ilk_yil[gg]
    if (is.na(ilk_olasi) || ilk_olasi > YIL_EGIT_SON) ilk_olasi <- if (gr$bagli[gg]) 2012L else 2005L
    j_bas <- match(ilk_olasi, YILLAR)

    p_obs <- pr$obs_oran[gg]
    if (is.na(p_obs) || p_obs <= 0) p_obs <- 0.88
    goz <- rbinom(NYIL - j_bas + 1L, 1L, p_obs) == 1L
    if (!any(goz[seq_len(YIL_EGIT_SON - ilk_olasi + 1L)])) goz[1L] <- TRUE
    j_ilk <- j_bas + which(goz)[1L] - 1L
    ilk0[s] <- j_ilk - 1L  # 0-indeksli (C++ suzgec için)
    Om[s, j_ilk:NYIL] <- as.integer(goz[(j_ilk - j_bas + 1L):length(goz)])

    mu_lN <- pr$logN_ort[gg]; sd_lN <- pr$logN_ss[gg]
    if (is.na(mu_lN)) mu_lN <- paket$grup_logN_ort[gg]
    if (is.na(sd_lN) || sd_lN < 0.05) sd_lN <- paket$grup_logN_ss[gg]
    Nm_base[s, j_ilk:NYIL] <- pmin(pmax(as.integer(round(exp(rnorm(NYIL - j_ilk + 1L, mu_lN, sd_lN)))), 5L), 50000L)

    ds_s <- par$delta_g[gg] + u_i[ii] + v_s[s]
    mu_base[s, j_ilk] <- rnorm(1L, par$m_g[gg], par$tau_g[gg])
    if (j_ilk < NYIL) {
      for (j in (j_ilk + 1L):NYIL) {
        mu_base[s, j] <- mu_base[s, j - 1L] + ds_s + rnorm(1L, 0, par$sigma_eta[gg])
      }
    }
    th_base[s, j_ilk:NYIL] <- mu_base[s, j_ilk:NYIL] + par$sigma_eps[gg] * rt(NYIL - j_ilk + 1L, df = par$nu[gg])
  }

  # Kompozisyon olayları (YALNIZ 2015–2025, Kural 1: eğitim dönemi 2005–2014'e hiç dokunmaz!)
  # Ülke x yıl düzeyinde p_komp (D-11 A: keşif 2005–2014 O7 oranı) olasılıkla olay; N iki katına ya da yarıya, theta +- 2*SS_g kayar
  test_j <- which(YILLAR >= YIL_TEST_BAS) # j = 11..21
  komp_olay <- matrix(0L, I_ulke, NYIL)
  komp_yon  <- matrix(0L, I_ulke, NYIL)
  komp_Ncar <- matrix(1.0, I_ulke, NYIL)
  for (ii in seq_len(I_ulke)) {
    ol <- rbinom(length(test_j), 1L, p_komp)
    komp_olay[ii, test_j] <- ol
    komp_yon[ii, test_j]  <- ifelse(ol == 1L, sample(c(-1L, 1L), length(test_j), replace = TRUE), 0L)
    komp_Ncar[ii, test_j] <- ifelse(ol == 1L, sample(c(0.5, 2.0), length(test_j), replace = TRUE), 1.0)
  }

  # A3 (D-07 A / U-10): Standart değişikliği için COVID şokundan (z_shock) BAĞIMSIZ standart normal şok matrisi.
  # Mevcut dünyaların (standart = "yok") bit-düzeyinde korunması için fonksiyonun en sonunda çekilir.
  z_std <- matrix(rnorm(S * NYIL), S, NYIL)

  # Grup başına tahmin varyansı (kalibreli z^2 şok ölçeği için: +0.17 -> %93, +0.42 -> %90)
  v_pred_g <- par$v_pred_g

  # Verilen müdahale kombinasyonu için kesin (Nm, Rm) matris çifti kur (CRN ile qbinom)
  kur_senaryo <- function(standart = c("yok", "kucuk", "orta"),
                          covid = c("yok", "var"),
                          kompozisyon = c("yok", "var"),
                          zamanlama = c("ortak", "kademeli")) {
    standart    <- match.arg(standart)
    covid       <- match.arg(covid)
    kompozisyon <- match.arg(kompozisyon)
    zamanlama   <- match.arg(zamanlama)

    Nm <- Nm_base
    th <- th_base

    # 1) Kompozisyon olayı (2015–2025)
    if (kompozisyon == "var") {
      for (s in seq_len(S)) {
        ii <- seri$i[s]; gg <- seri$g[s]
        js <- which(komp_olay[ii, ] == 1L & Om[s, ] == 1L)
        if (length(js) > 0L) {
          Nm[s, js] <- pmin(pmax(as.integer(round(Nm[s, js] * komp_Ncar[ii, js])), 5L), 50000L)
          th[s, js] <- th[s, js] + komp_yon[ii, js] * gr$kompozisyon_kayma_logit[gg]
        }
      }
    }

    # 2) COVID nabzı (2020–2021 doğrusal doz, 2022–2025 geri dönüş; tüm 26 grup)
    if (covid == "var") {
      j20 <- match(2020L, YILLAR); j21 <- match(2021L, YILLAR)
      for (s in seq_len(S)) {
        ii <- seri$i[s]; gg <- seri$g[s]
        d20 <- max(ulke_cov$e20[ii] / ortanca_cov, 0)
        d21 <- max(ulke_cov$e21[ii] / ortanca_cov, 0)
        if (!is.na(th[s, j20])) {
          th[s, j20] <- th[s, j20] + d20 * gr$orta_logit[gg] +
            sqrt(d20 * 0.42 * v_pred_g[gg]) * z_shock[s, j20]
        }
        if (!is.na(th[s, j21])) {
          th[s, j21] <- th[s, j21] + d21 * gr$orta_logit[gg] +
            sqrt(d21 * 0.42 * v_pred_g[gg]) * z_shock[s, j21]
        }
      }
    }

    # 3) Standart değişikliği (yalnız 6 H1 müdahale grubunda: 3 kohort 2019 + 3 kohort 2020)
    if (standart != "yok") {
      dz2 <- if (standart == "kucuk") 0.17 else 0.42
      h1_idx <- which(seri$h1_rol %in% c("kohort_2019", "kohort_2020"))
      for (s in h1_idx) {
        ii <- seri$i[s]; gg <- seri$g[s]
        baz_yil <- if (seri$h1_rol[s] == "kohort_2019") 2019L else 2020L
        gecis_yil <- baz_yil + if (zamanlama == "kademeli") ulke_cov$kad_kayma[ii] else 0L
        d_logit <- if (standart == "kucuk") gr$kucuk_logit[gg] else gr$orta_logit[gg]
        js <- which(YILLAR >= gecis_yil & !is.na(th[s, ]))
        if (length(js) > 0L) {
          th[s, js] <- th[s, js] + d_logit + sqrt(dz2 * v_pred_g[gg]) * z_std[s, js]
        }
      }
    }

    # Ortak u_binom ile kesin Binom sayımları (aynı (Nm, th) olan hücrelerde bit-birebir eşit R!)
    Rm <- matrix(0L, S, NYIL)
    ok <- !is.na(th)
    Rm[ok] <- as.integer(qbinom(u_binom[ok], size = Nm[ok], prob = plogis(th[ok])))
    list(Nm = Nm, Rm = Rm, th = th)
  }

  list(
    seri = seri, ulke_cov = ulke_cov, ilk0 = ilk0, Om = Om,
    Nm_base = Nm_base, th_base = th_base, kur_senaryo = kur_senaryo,
    h1_s0 = which(seri$h1_rol %in% c("kohort_2019", "kohort_2020")) - 1L,
    non_h1_s0 = which(!(seri$h1_rol %in% c("kohort_2019", "kohort_2020"))) - 1L,
    p_komp = p_komp,
    # S-09 Ek 2 (U12, 16.12.2026): H3 metaveri elemesi için ülke x yıl kompozisyon olayı matrisi.
    # Yalnız döndürülür; rastgele sayı sırası değişmez (Run 4 dünyaları bit-birebir aynı kalır).
    komp_olay = komp_olay
  )
}
