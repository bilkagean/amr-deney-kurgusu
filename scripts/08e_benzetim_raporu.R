# scripts/08e_benzetim_raporu.R
# 8. adım (Benzetim) eksiksiz istatistiksel raporu (S-08, S-09, S-10, U-10, U-11, U-12).
#
# Uygulanan kararlar:
#   - N-19 B / S-10 : Dondurulmuş 140 Stan listesi (katman başına tam 1.000 dal = 4.000 dal = 96.000 sonuç)
#   - N-20 A / A6-1 : Oran tahmincili küme-sağlam MCSE, iki yönlü bant 0,05 ± 2*sqrt(0,05*0,95*deff+/N),
#                     deff+ = max(1, deff); katman başına ICC/deff/R_eff; ICC > 0,05 sınırlılık bayrağı
#   - A6-2          : H_A için gerçek Holm (T = 2019, 2020) + kapsama < 0,93
#   - A6-3          : Boş/NA sonuçların açık sayımı (na.rm sessiz düşürme yok) + Holm FWER (4 ve 5 test)
#   - D-07a B       : p ve p + TOST gücü yan yana; eksik öncül yıl (pre_n < 3) 'TOST geçmedi' sayılır
#   - D-07b A / D-08 B' : Gerçekleşen Δz² ve Δlogit tablosu; z² gücü hem etiket hem gerçekleşen Δz² ile;
#                     Bölüm 4.3 kararı I_ulke = 15, diğer faktörler ortalaması, logit 'orta' / z² 'kucuk';
#                     ön kayıtlı küçük z² (0,17) -> 'ölçülmedi'
#   - N-05 A (L-01) : COVID var boş hücrelerinde I. tip hata üst bandı aşan yanıt H1 kararından çıkar
#   - N-06 (L-02)   : Güç yetmezse ön kayıt 4.3 aynen geçerlidir (önceden sapma kuralı yazılmaz)
#   - D-12 A (B5)   : Callaway–Sant'Anna düşen seri sayısı ve hata sayısı raporlanır
#   - D-13 A        : ATT ağırlık hedef farkı notu (z² hücre sayısı, logit WLS)
#   - D-18 C + S-10 : 4 katman x d=1..5 tablosu, 15'li katmanlarda d=1/d=2/d>=3 duyarlılığı, d>=3 hariç fark
#
# Kullanım:
#   Rscript scripts/08e_benzetim_raporu.R [raw_dir] [rap_dir]

suppressMessages(library(data.table))

set.seed(20261216L)
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

args <- commandArgs(trailingOnly = TRUE)
raw_dir <- if (length(args) >= 1L && nzchar(args[1])) args[1] else file.path(kok, "output", "08_benzetim", "ana_run4_raw")
rap_dir <- if (length(args) >= 2L && nzchar(args[2])) args[2] else file.path(kok, "output", "08_benzetim", "rapor")
dir.create(rap_dir, showWarnings = FALSE, recursive = TRUE)

manifest_yol <- file.path(kok, "output", "08_benzetim", "hazirlik", "stan_140_dondurulmus_liste.csv")
durum200_yol <- file.path(kok, "output", "08_benzetim", "stan_log_arsivi", "stan_200_durum_tablosu.csv")
manifest <- fread(manifest_yol)
durum200 <- fread(durum200_yol)

# 1. Dal dosyalarını yükle ve paket sürüm / tamlık kontrolü yap
dosyalar <- sort(list.files(raw_dir, pattern = "^dal_[0-9]{3}_[0-9]{2}\\.rds$", full.names = TRUE))
if (length(dosyalar) == 0L) stop("Run 4 dal çıktısı bulunamadı: ", raw_dir)
cat(sprintf("Yükleniyor: %d dal dosyası (%s)...\n", length(dosyalar), raw_dir))

yuk_ana <- vector("list", length(dosyalar))
pkg_set <- character()
cr2_set <- character()
for (i in seq_along(dosyalar)) {
  obj <- readRDS(dosyalar[i])
  yuk_ana[[i]] <- obj$ana
  if (!is.null(obj$pkg_surum)) {
    pkg_set <- union(pkg_set, paste(names(obj$pkg_surum), obj$pkg_surum, sep = "=", collapse = "; "))
  }
  if (!is.null(obj$cr2_yontem)) cr2_set <- union(cr2_set, as.character(obj$cr2_yontem))
}
ana <- rbindlist(yuk_ana, fill = TRUE)

# Dondurulmuş listeden geçen deneme (d) bilgisini ekle
ana <- merge(ana, manifest[, .(stan_id, gecen_deneme, kosul_ad)], by = "stan_id", all.x = TRUE)
if (any(is.na(ana$kosul_ad))) {
  ana[is.na(kosul_ad), kosul_ad := paste0(I_ulke, "-", asiri_duzey)]
}

cat(sprintf("Toplam satır: %d | Dal: %d | Benzersiz Stan: %d | Hücre: %d\n",
            nrow(ana), length(dosyalar), uniqueN(ana$stan_id),
            uniqueN(ana[, .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)])))

# A6-2: H_A için gerçek Holm (eski dosyalarda ha19_p_holm yoksa burada üret)
if (!("ha19_p_holm" %in% names(ana))) {
  pmin_ha <- pmin(ana$ha19_p, ana$ha20_p)
  ana[, ha19_p_holm := fifelse(ha19_p <= ha20_p, pmin(2 * ha19_p, 1), pmin(pmax(2 * pmin_ha, ha19_p), 1))]
  ana[, ha20_p_holm := fifelse(ha20_p <= ha19_p, pmin(2 * ha20_p, 1), pmin(pmax(2 * pmin_ha, ha20_p), 1))]
}
if (!("h1z_pre_n" %in% names(ana))) ana[, h1z_pre_n := fifelse(is.finite(h1z_pre_ci90), 3L, 0L)]
if (!("h1l_pre_n" %in% names(ana))) ana[, h1l_pre_n := fifelse(is.finite(h1l_pre_ci90), 3L, 0L)]

# Birincil testlerde NA sayımı (A6-3: sessizce atılmaz!)
birincil_p_sut <- c("h1z_p", "h1l_p", "h2z_p", "h2l_p", "ha19_p", "ha20_p")
na_sayim <- data.table(
  sutun = birincil_p_sut,
  toplam = nrow(ana),
  na_sayisi = vapply(birincil_p_sut, function(s) sum(!is.finite(ana[[s]])), integer(1)),
  na_orani = vapply(birincil_p_sut, function(s) mean(!is.finite(ana[[s]])), numeric(1))
)
fwrite(na_sayim, file.path(rap_dir, "00_na_ve_butunluk_denetimi.csv"))

# Karar göstergeleri:
#   - tek yönlü alfa = 0,05 ve Holm en katı basamak 0,05 / 5 = 0,01
#   - D-07a B: p + TOST (pre_n == 3 ve pre_ci90 < 0,17 z² / < 0,31 logit)
#   - A6-2: H_A gerçek Holm + kapsama < 0,93
#   - A6-3: Holm FWER (4 test ve 5-test tutarlı eşik)
ana[, `:=`(
  tost_h1z_ok = as.integer(h1z_pre_n == 3L & is.finite(h1z_pre_ci90) & h1z_pre_ci90 < 0.17),
  tost_h1l_ok = as.integer(h1l_pre_n == 3L & is.finite(h1l_pre_ci90) & h1l_pre_ci90 < 0.31),
  h1z_pre_eksik = as.integer(h1z_pre_n < 3L | !is.finite(h1z_pre_ci90)),
  h1l_pre_eksik = as.integer(h1l_pre_n < 3L | !is.finite(h1l_pre_ci90))
)]

ana[, `:=`(
  ret_h1z_05 = fifelse(is.finite(h1z_p), as.integer(h1z_p < 0.05), NA_integer_),
  ret_h1z_01 = fifelse(is.finite(h1z_p), as.integer(h1z_p < 0.01), NA_integer_),
  ret_h1z_05_tost = fifelse(is.finite(h1z_p), as.integer(h1z_p < 0.05 & tost_h1z_ok == 1L), NA_integer_),
  ret_h1z_01_tost = fifelse(is.finite(h1z_p), as.integer(h1z_p < 0.01 & tost_h1z_ok == 1L), NA_integer_),
  ret_h1l_05 = fifelse(is.finite(h1l_p), as.integer(h1l_p < 0.05), NA_integer_),
  ret_h1l_01 = fifelse(is.finite(h1l_p), as.integer(h1l_p < 0.01), NA_integer_),
  ret_h1l_05_tost = fifelse(is.finite(h1l_p), as.integer(h1l_p < 0.05 & tost_h1l_ok == 1L), NA_integer_),
  ret_h1l_01_tost = fifelse(is.finite(h1l_p), as.integer(h1l_p < 0.01 & tost_h1l_ok == 1L), NA_integer_),
  ret_h2z_05 = fifelse(is.finite(h2z_p), as.integer(h2z_p < 0.05), NA_integer_),
  ret_h2z_01 = fifelse(is.finite(h2z_p), as.integer(h2z_p < 0.01), NA_integer_),
  ret_h2l_05 = fifelse(is.finite(h2l_p), as.integer(h2l_p < 0.05), NA_integer_),
  ret_h2l_01 = fifelse(is.finite(h2l_p), as.integer(h2l_p < 0.01), NA_integer_),
  ret_ha_05  = fifelse(
    is.finite(ha19_p_holm) & is.finite(ha20_p_holm) & is.finite(kaps19) & is.finite(kaps20),
    as.integer((ha19_p_holm < 0.05 & kaps19 < 0.93) | (ha20_p_holm < 0.05 & kaps20 < 0.93)),
    NA_integer_
  )
)]

# A6-3: Holm FWER göstergeleri (her satırda 4 birincil test için)
holm_fwer_satir <- function(p1, p2, p3, p4, m_aile = 4L, alfa = 0.05) {
  n <- length(p1)
  out <- rep(NA_integer_, n)
  ok <- is.finite(p1) & is.finite(p2) & is.finite(p3) & is.finite(p4)
  if (!any(ok)) return(out)
  M <- cbind(p1[ok], p2[ok], p3[ok], p4[ok])
  pmin_row <- do.call(pmin, as.data.frame(M))
  # En küçük p < alfa / m_aile ise ailede en az 1 Holm reddi kesindir (step-down Holm eşdeğeri!)
  out[ok] <- as.integer(pmin_row < (alfa / m_aile))
  out
}
ana[, fwer_holm4_05 := holm_fwer_satir(h1z_p, h1l_p, h2z_p, h2l_p, m_aile = 4L, alfa = 0.05)]
ana[, fwer_holm5_05 := holm_fwer_satir(h1z_p, h1l_p, h2z_p, h2l_p, m_aile = 5L, alfa = 0.05)]

# ----------------------------------------------------------------------------------------------
# N-20 A: Oran tahmincili küme-sağlam MCSE, deff, deff+ = max(1, deff), iki yönlü bant, ICC, R_eff
# ----------------------------------------------------------------------------------------------
kume_ozet_n20 <- function(x, grp, alfa0 = 0.05) {
  n_top <- length(x)
  ok <- is.finite(x)
  n_na <- n_top - sum(ok)
  x <- x[ok]; grp <- factor(grp[ok])
  n <- length(x); M <- nlevels(grp)
  if (M < 2L || n < 4L) {
    return(list(n_top = n_top, n = n, n_na = n_na, M = M,
                ort = NA_real_, mcse_oran = NA_real_, mcse_basit = NA_real_,
                icc = NA_real_, deff = NA_real_, deff_arti = NA_real_,
                reff = NA_real_, bant_yari = NA_real_, bant_alt = NA_real_, bant_ust = NA_real_))
  }
  ni <- as.numeric(table(grp))
  Yi <- as.numeric(tapply(x, grp, sum))
  gi <- Yi / ni
  p_hat <- sum(Yi) / n

  # Oran tahmincisi küme varyansı: Var_oran(p_hat) = (M / (M - 1)) * sum((Yi - ni * p_hat)^2) / n^2
  var_oran <- (M / (M - 1)) * sum((Yi - ni * p_hat)^2) / (n^2)
  mcse_oran <- sqrt(max(var_oran, 0))
  mcse_basit <- sd(x) / sqrt(n)

  # Tek yönlü rastgele etkiler ANOVA ICC (eşit olmayan küme boyutu için kesin k0)
  MSB <- sum(ni * (gi - p_hat)^2) / (M - 1)
  MSW <- sum((x - gi[grp])^2) / (n - M)
  k0  <- (n - sum(ni^2) / n) / (M - 1)
  s2_b <- max((MSB - MSW) / k0, 0)
  s2_w <- max(MSW, 1e-12)
  icc  <- s2_b / (s2_b + s2_w)

  # Tasarım etkisi (deff): küme varyansı / basit binom varyansı; p_hat = 0 veya 1 ise ANOVA deff'e düşer
  var_binom <- p_hat * (1 - p_hat) / n
  deff <- if (var_binom > 1e-12) var_oran / var_binom else (1 + (k0 - 1) * icc)
  deff_arti <- max(1.0, deff)
  reff <- n / deff_arti

  # N-20 A iki yönlü bant: alfa0 ± 2 * sqrt(alfa0 * (1 - alfa0) * deff+ / n)
  bant_yari <- 2.0 * sqrt(alfa0 * (1.0 - alfa0) * deff_arti / n)
  list(
    n_top = n_top, n = n, n_na = n_na, M = M,
    ort = p_hat, mcse_oran = mcse_oran, mcse_basit = mcse_basit,
    icc = icc, deff = deff, deff_arti = deff_arti, reff = reff,
    bant_yari = bant_yari, bant_alt = alfa0 - bant_yari, bant_ust = alfa0 + bant_yari
  )
}

hucre_ozetle <- function(dt, test_sutunlar, bant_ekle = TRUE) {
  rbindlist(lapply(test_sutunlar, function(col) {
    dt[, {
      o <- kume_ozet_n20(get(col), stan_id)
      res <- .(
        test = col, n_top = o$n_top, n = o$n, n_na = o$n_na, M = o$M,
        oran = round(o$ort, 4),
        mcse_oran = round(o$mcse_oran, 4),
        mcse_basit = round(o$mcse_basit, 4),
        icc = round(o$icc, 4),
        deff = round(o$deff, 3),
        deff_arti = round(o$deff_arti, 3),
        reff = round(o$reff, 1),
        icc_uyari_05 = (!is.na(o$icc) & o$icc > 0.05)
      )
      if (bant_ekle) {
        res <- c(res, .(
          bant_alt = round(o$bant_alt, 4),
          bant_ust = round(o$bant_ust, 4),
          bant_icinde = (!is.na(o$ort) & o$ort >= o$bant_alt & o$ort <= o$bant_ust),
          bant_ustunde = (!is.na(o$ort) & o$ort > o$bant_ust),
          bant_altinda = (!is.na(o$ort) & o$ort < o$bant_alt)
        ))
      }
      res
    }, by = .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)]
  }))
}

# 2. I. Tip Hata Tablosu + Holm FWER (A6-1, A6-2, A6-3, N-20 A)
t1_h1 <- hucre_ozetle(ana[standart == "yok"], c("ret_h1z_05", "ret_h1l_05"), bant_ekle = TRUE)
t1_h2 <- hucre_ozetle(ana[covid == "yok"],    c("ret_h2z_05", "ret_h2l_05"), bant_ekle = TRUE)
t1_ha <- hucre_ozetle(ana[standart == "yok" & covid == "yok"],
                      c("ret_ha_05", "fwer_holm4_05", "fwer_holm5_05"), bant_ekle = TRUE)
tip1_dt <- rbindlist(list(t1_h1, t1_h2, t1_ha), use.names = TRUE)
fwrite(tip1_dt, file.path(rap_dir, "01_tip1_hata_ve_icc.csv"))

# 3. Güç Tablosu: p ve p + TOST yan yana (D-07a B) + eksik öncül yıl sayısı
guc_h1 <- hucre_ozetle(ana[standart != "yok"],
                       c("ret_h1z_05", "ret_h1z_01", "ret_h1z_05_tost", "ret_h1z_01_tost",
                         "ret_h1l_05", "ret_h1l_01", "ret_h1l_05_tost", "ret_h1l_01_tost"),
                       bant_ekle = FALSE)
guc_h2 <- hucre_ozetle(ana[covid == "var"],
                       c("ret_h2z_05", "ret_h2z_01", "ret_h2l_05", "ret_h2l_01"),
                       bant_ekle = FALSE)
guc_dt <- rbindlist(list(guc_h1, guc_h2), use.names = TRUE)

# Eksik öncül yıl özeti (D-07a B)
pre_eksik_oz <- ana[, .(
  n_satir = .N,
  h1z_pre_eksik_say = sum(h1z_pre_eksik, na.rm = TRUE),
  h1l_pre_eksik_say = sum(h1l_pre_eksik, na.rm = TRUE),
  h1z_tost_gecen_oran = round(mean(tost_h1z_ok, na.rm = TRUE), 4),
  h1l_tost_gecen_oran = round(mean(tost_h1l_ok, na.rm = TRUE), 4)
), by = .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)]
fwrite(pre_eksik_oz, file.path(rap_dir, "02b_oncul_tost_denetimi.csv"))

# 4. Gerçekleşen Δz² ve Δlogit Tablosu (D-08 B' — aynı dalda eşleştirilmiş fark)
gercek_etki_dt <- data.table()
if (all(c("h1z_mud_ort_z2", "h1l_mud_ort_y", "h2_cov_ort_z2") %in% names(ana))) {
  # H1: standart in {kucuk, orta} vs aynı dalda standart == "yok"
  baz_h1 <- ana[standart == "yok", .(
    stan_id, dal_idx, kompozisyon, covid, zamanlama,
    z2_mud_0 = h1z_mud_ort_z2, z2_kon_0 = h1z_kon_ort_z2, z2_gerc_0 = h1z_mud_gercek_ort_z2,
    yl_mud_0 = h1l_mud_ort_y,  yl_kon_0 = h1l_kon_ort_y,  yl_wls_0 = h1l_mud_wls_ort_y
  )]
  m_h1 <- merge(ana[standart != "yok"], baz_h1,
                by = c("stan_id", "dal_idx", "kompozisyon", "covid", "zamanlama"), all.x = TRUE)
  ge_h1 <- m_h1[, .(
    n = .N,
    gercek_dz2_mud = round(mean(h1z_mud_ort_z2 - z2_mud_0, na.rm = TRUE), 4),
    gercek_dz2_did = round(mean((h1z_mud_ort_z2 - h1z_kon_ort_z2) - (z2_mud_0 - z2_kon_0), na.rm = TRUE), 4),
    gercek_dz2_etkin_pencere = round(mean(h1z_mud_gercek_ort_z2 - z2_gerc_0, na.rm = TRUE), 4),
    gercek_dlogit_mud = round(mean(h1l_mud_ort_y - yl_mud_0, na.rm = TRUE), 4),
    gercek_dlogit_wls = round(mean(h1l_mud_wls_ort_y - yl_wls_0, na.rm = TRUE), 4)
  ), by = .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)]
  ge_h1[, tur := "H1_standart"]

  # H2: covid == "var" vs aynı dalda covid == "yok"
  baz_h2 <- ana[covid == "yok", .(
    stan_id, dal_idx, standart, kompozisyon, zamanlama,
    cov_z2_0 = h2_cov_ort_z2, cov_yl_0 = h2_cov_ort_y
  )]
  m_h2 <- merge(ana[covid == "var"], baz_h2,
                by = c("stan_id", "dal_idx", "standart", "kompozisyon", "zamanlama"), all.x = TRUE)
  ge_h2 <- m_h2[, .(
    n = .N,
    gercek_dz2_mud = round(mean(h2_cov_ort_z2 - cov_z2_0, na.rm = TRUE), 4),
    gercek_dz2_did = NA_real_,
    gercek_dz2_etkin_pencere = NA_real_,
    gercek_dlogit_mud = round(mean(h2_cov_ort_y - cov_yl_0, na.rm = TRUE), 4),
    gercek_dlogit_wls = NA_real_
  ), by = .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)]
  ge_h2[, tur := "H2_covid"]

  gercek_etki_dt <- rbindlist(list(ge_h1, ge_h2), use.names = TRUE)
  fwrite(gercek_etki_dt, file.path(rap_dir, "06_gerceklesen_etki_tablosu.csv"))

  # D-08 B': Güç tablosuna gerçekleşen Δz² ve Δlogit sütunlarını ekle (z² gücü hem etiket hem gerçekleşen etkiyle)
  guc_dt <- merge(guc_dt,
                  ge_h1[, .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama,
                            gercek_dz2_h1 = gercek_dz2_mud, gercek_dlogit_h1 = gercek_dlogit_mud)],
                  by = c("I_ulke", "asiri_duzey", "standart", "covid", "kompozisyon", "zamanlama"),
                  all.x = TRUE)
}
fwrite(guc_dt, file.path(rap_dir, "02_guc_tablosu.csv"))

# 5. TWFE vs Sun-Abraham vs Callaway-Sant'Anna (D-12 A: düşen seri ve hata sayıları dahil)
twfe_dt <- ana[, .(
  n = .N,
  sa_z2_ort   = round(mean(h1z_est,  na.rm = TRUE), 4),
  twfe_z2_ort = round(mean(h1z_twfe, na.rm = TRUE), 4),
  cs_z2_ort   = round(mean(h1z_cs,   na.rm = TRUE), 4),
  fark_twfe_sa_z2 = round(mean(h1z_twfe - h1z_est, na.rm = TRUE), 4),
  sa_l_ort    = round(mean(h1l_est,  na.rm = TRUE), 4),
  twfe_l_ort  = round(mean(h1l_twfe, na.rm = TRUE), 4),
  cs_l_ort    = round(mean(h1l_cs,   na.rm = TRUE), 4),
  fark_twfe_sa_l  = round(mean(h1l_twfe - h1l_est, na.rm = TRUE), 4),
  na_sa_z2    = sum(!is.finite(h1z_est)),
  na_cs_z2    = sum(!is.finite(h1z_cs)),
  cs_z2_ort_dusen_seri = if ("h1z_cs_dusen_seri" %in% names(ana)) round(mean(h1z_cs_dusen_seri, na.rm = TRUE), 2) else NA_real_,
  cs_l_ort_dusen_seri  = if ("h1l_cs_dusen_seri" %in% names(ana)) round(mean(h1l_cs_dusen_seri, na.rm = TRUE), 2) else NA_real_
), by = .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama)]
fwrite(twfe_dt, file.path(rap_dir, "03_twfe_vs_sa_cs.csv"))

# 6. Stan yakınsama tablosu: 4 eğitim koşulu x d = 1..5 (D-18 C + S-10)
durum200[, kosul_ad := paste0(I_ulke, "-", asiri_duzey)]
yak_tab <- merge(
  durum200[, .(
    hedef_M = .N,
    tamamlanan = sum(durum_sinifi == "TAMAMLANDI"),
    sansurlu_baslamadi = sum(durum_sinifi == "IDARI_SANSURLU_BASLAMADI_VEYA_D1_YARIM"),
    kesilen_div0 = sum(durum_sinifi == "UST_BASAMAKTA_IDARI_KESILDI_DIV0"),
    kesilen_div_poz = sum(durum_sinifi == "UST_BASAMAKTA_IDARI_KESILDI_DIV_POZITIF"),
    kalici_basarisiz = sum(durum_sinifi == "TUM_MERDIVEN_TUKENDI")
  ), by = kosul_ad],
  manifest[, .(
    d1 = sum(gecen_deneme == 1L),
    d2 = sum(gecen_deneme == 2L),
    d3 = sum(gecen_deneme == 3L),
    d4 = sum(gecen_deneme == 4L),
    d5 = sum(gecen_deneme == 5L),
    ozgun_tohum = sum(gecen_deneme <= 2L),
    yeni_tohum = sum(gecen_deneme >= 3L),
    toplam_dal = sum(n_dal)
  ), by = kosul_ad],
  by = "kosul_ad", all = TRUE
)
fwrite(yak_tab, file.path(rap_dir, "04_stan_yakinsama_ozeti.csv"))

# 7. Duyarlılık: 15'li katmanlarda d=1 / d=2 / d>=3 ayrı ve tüm tablolarda d>=3 hariç fark (D-18 C + S-10)
ana[, deneme_grubu := fifelse(gecen_deneme == 1L, "d1", fifelse(gecen_deneme == 2L, "d2", "d3_arti"))]
duy_15 <- ana[I_ulke == 15L & standart == "yok", .(
  n = .N,
  M = uniqueN(stan_id),
  h1z_tip1 = round(mean(ret_h1z_05, na.rm = TRUE), 4),
  h1l_tip1 = round(mean(ret_h1l_05, na.rm = TRUE), 4),
  ort_z2   = round(mean(ort_z2, na.rm = TRUE), 4)
), by = .(kosul_ad, covid, deneme_grubu)]

duy_15_guc <- ana[I_ulke == 15L & standart != "yok", .(
  n = .N,
  M = uniqueN(stan_id),
  h1z_guc01 = round(mean(ret_h1z_01, na.rm = TRUE), 4),
  h1l_guc01 = round(mean(ret_h1l_01, na.rm = TRUE), 4),
  h1l_guc01_tost = round(mean(ret_h1l_01_tost, na.rm = TRUE), 4)
), by = .(kosul_ad, standart, deneme_grubu)]

# d >= 3 hariç ana tablo karşılaştırması (tüm 140 vs d <= 2 olan 122 uyum)
ana_d12 <- ana[gecen_deneme <= 2L]
t1_h1_d12 <- hucre_ozetle(ana_d12[standart == "yok"], c("ret_h1z_05", "ret_h1l_05"), bant_ekle = FALSE)
t1_h2_d12 <- hucre_ozetle(ana_d12[covid == "yok"],    c("ret_h2z_05", "ret_h2l_05"), bant_ekle = FALSE)
t1_kars <- merge(
  tip1_dt[test %in% c("ret_h1z_05", "ret_h1l_05", "ret_h2z_05", "ret_h2l_05"),
          .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama, test, oran_tum = oran)],
  rbindlist(list(t1_h1_d12, t1_h2_d12))[, .(I_ulke, asiri_duzey, standart, covid, kompozisyon, zamanlama, test, oran_d12 = oran)],
  by = c("I_ulke", "asiri_duzey", "standart", "covid", "kompozisyon", "zamanlama", "test"), all = TRUE
)
t1_kars[, mutlak_fark := round(abs(oran_tum - oran_d12), 4)]
fwrite(duy_15, file.path(rap_dir, "07a_duyarlilik_15ulke_d1_d2_d3_tip1.csv"))
fwrite(duy_15_guc, file.path(rap_dir, "07b_duyarlilik_15ulke_d1_d2_d3_guc.csv"))
fwrite(t1_kars, file.path(rap_dir, "07c_duyarlilik_d3_haric_tip1_fark.csv"))

# 8. Katman başına ICC, deff ve R_eff özeti (N-20 A)
katman_icc <- tip1_dt[, .(
  n_hucre_test = .N,
  maks_icc = round(max(icc, na.rm = TRUE), 4),
  medyan_icc = round(median(icc, na.rm = TRUE), 4),
  icc_05_asan_say = sum(icc_uyari_05, na.rm = TRUE),
  maks_deff = round(max(deff, na.rm = TRUE), 3),
  min_reff = round(min(reff, na.rm = TRUE), 1)
), by = .(I_ulke, asiri_duzey)]
fwrite(katman_icc, file.path(rap_dir, "08_katman_icc_deff.csv"))

# 9. Karar Kuralları Değerlendirmesi: L-01 (N-05 A) ve Bölüm 4.3 (D-07b A + D-08 B' + N-06)
# L-01 (N-05 A): COVID var boş hücrelerinin ortalamasında H1 I. tip hatası iki yönlü bandın üstünde mi?
l01_oz <- tip1_dt[test %in% c("ret_h1z_05", "ret_h1l_05") & covid == "var", .(
  ort_tip1 = round(mean(oran, na.rm = TRUE), 4),
  ort_bant_ust = round(mean(bant_ust, na.rm = TRUE), 4),
  bandi_asan_hucre = sum(bant_ustunde, na.rm = TRUE),
  toplam_hucre = .N,
  l01_tetiklendi = mean(oran, na.rm = TRUE) > mean(bant_ust, na.rm = TRUE)
), by = .(I_ulke, test)]
fwrite(l01_oz, file.path(rap_dir, "09a_l01_covid_tip1_karari.csv"))

l01_15 <- l01_oz[I_ulke == 15L]
z2_l01_asti <- any(l01_15[test == "ret_h1z_05", l01_tetiklendi])
lg_l01_asti <- any(l01_15[test == "ret_h1l_05", l01_tetiklendi])
l01_karar_metin <- if (z2_l01_asti && lg_l01_asti) {
  "İKİ YANIT DA BANDI AŞTI -> H1 raporlanır ancak 'keşifsel' etiketlenir (N-05 A)."
} else if (z2_l01_asti) {
  "H1-z² COVID var boş hücrelerinde üst bandı aştı -> H1-z² H1 kararından çıkar, H1-logit karar verir (N-05 A)."
} else if (lg_l01_asti) {
  "H1-logit COVID var boş hücrelerinde üst bandı aştı -> H1-logit H1 kararından çıkar, H1-z² karar verir (N-05 A)."
} else {
  "İki birincil yanıt da COVID var boş hücrelerinde bandın içinde -> H1 kararı her iki yanıtla verilir (N-05 A)."
}

# Bölüm 4.3 Güç Kararı (D-07b A + D-08 B'): I_ulke = 15, diğer faktörler üzerinden ortalama;
# logit -> 'orta', z² -> 'kucuk' (+0.45 ≈ 0.42 ön kayıt orta etki); küçük z² (0.17) = 'ölçülmedi'.
guc_43 <- data.table(
  hipotez = c("H1-logit (orta, p<0.01)", "H1-logit (orta, p<0.01+TOST)",
              "H1-z² (küçük ≈ 0,42 orta, p<0.01)", "H1-z² (küçük ≈ 0,42 orta, p<0.01+TOST)",
              "H1-z² (ön kayıt küçük 0,17)",
              "H2-logit (COVID var, p<0.01)", "H2-z² (COVID var, p<0.01)"),
  ort_guc = c(
    mean(guc_dt[I_ulke == 15L & standart == "orta"  & test == "ret_h1l_01", oran], na.rm = TRUE),
    mean(guc_dt[I_ulke == 15L & standart == "orta"  & test == "ret_h1l_01_tost", oran], na.rm = TRUE),
    mean(guc_dt[I_ulke == 15L & standart == "kucuk" & test == "ret_h1z_01", oran], na.rm = TRUE),
    mean(guc_dt[I_ulke == 15L & standart == "kucuk" & test == "ret_h1z_01_tost", oran], na.rm = TRUE),
    NA_real_,
    mean(guc_dt[I_ulke == 15L & covid == "var"      & test == "ret_h2l_01", oran], na.rm = TRUE),
    mean(guc_dt[I_ulke == 15L & covid == "var"      & test == "ret_h2z_01", oran], na.rm = TRUE)
  ),
  not = c(
    "4.3 birincil karar hücresi (D-07b A)", "D-07a B ek bilgi (p+TOST)",
    "D-08 B' eşlemesi (gerçekleşen Δz² ≈ +0,45)", "D-07a B + D-08 B'",
    "ölçülmedi (D-08 B')",
    "4.3 birincil karar hücresi (D-07b A)", "4.3 birincil karar hücresi (D-07b A)"
  )
)
guc_43[, gecti_80 := fifelse(is.finite(ort_guc), ort_guc >= 0.80, NA)]
fwrite(guc_43, file.path(rap_dir, "09b_bolum43_guc_karari.csv"))

h1_43_ok <- max(guc_43$ort_guc[c(1, 3)], na.rm = TRUE) >= 0.80
h2_43_ok <- max(guc_43$ort_guc[c(6, 7)], na.rm = TRUE) >= 0.80
bolum43_metin <- if (isTRUE(h1_43_ok) && isTRUE(h2_43_ok)) {
  "SAĞLANDI: Hem H1 hem H2 için en az bir birincil yanıtta orta etkiye karşı güç >= 0,80 (Bölüm 4.3 tetiklenmedi)."
} else {
  "SAĞLANMADI: Ön kayıt Bölüm 4.3 (N-06) uyarınca körlük açılmadan kullanıcıya sorulur."
}

# 10. Özet Markdown Raporu (05_benzetim_ozet.md)
# standart = yok hücrelerinde 'kademeli' ve 'ortak' zamanlama tasarım gereği aynı veri ve aynı testtir
# (A4: analiz kohortu nominal); çift sayımı önlemek için özet yalnız 'ortak' satırlarını sayar (S-11 Ek not 1).
t1_bos_temiz4 <- tip1_dt[standart == "yok" & covid == "yok" & kompozisyon == "yok" & zamanlama == "ortak" &
                         test %in% c("ret_h1z_05", "ret_h1l_05", "ret_h2z_05", "ret_h2l_05")]
t1_bos_komp4  <- tip1_dt[standart == "yok" & covid == "yok" & kompozisyon == "var" & zamanlama == "ortak" &
                         test %in% c("ret_h1z_05", "ret_h1l_05", "ret_h2z_05", "ret_h2l_05")]
t1_ha_bos     <- tip1_dt[test == "ret_ha_05"]
md <- c(
  "# 8. Adım (Benzetim) Özet Raporu",
  "",
  sprintf("- **Üretim tarihi:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("- **Kaynak betik:** `scripts/08e_benzetim_raporu.R` (tohum `20261216`)"),
  sprintf("- **Veri kapsamı:** `%d` dal / `%d` hücre-tekrar (`%d` dondurulmuş Stan kalıbı; tam tasarım `96.000`)",
          length(dosyalar), nrow(ana), uniqueN(ana$stan_id)),
  sprintf("- **CR2 yöntemi (`U-11`):** `%s` | **Paket sürümleri (`B7`):** `%s`",
          paste(cr2_set, collapse = ", "),
          if (length(pkg_set) > 0L) pkg_set[1] else "bilinmiyor"),
  sprintf("- **Birincil test NA sayısı (`A6-3`):** `%d` / `%d`",
          sum(na_sayim$na_sayisi), nrow(ana) * length(birincil_p_sut)),
  "",
  "## 1. I. Tip Hata, İki Yönlü `N-20 A` Bandı ve Holm FWER",
  sprintf("- Temiz küresel boş hücrelerde (`standart = yok`, `covid = yok`, `kompozisyon = yok`; 4 birincil test): `%d` benzersiz hücre (zamanlama boş hücrede çift sayılmaz) | İki yönlü `N-20 A` bandının dışında kalan: **`%d`**",
          nrow(t1_bos_temiz4), sum(!t1_bos_temiz4$bant_icinde, na.rm = TRUE)),
  sprintf("- Kompozisyon varken (`standart = yok`, `covid = yok`, `kompozisyon = var`; 4 birincil test): `%d` benzersiz hücre | Bandın dışında kalan: **`%d`**",
          nrow(t1_bos_komp4), sum(!t1_bos_komp4$bant_icinde, na.rm = TRUE)),
  sprintf("- `H_A` bileşik kuralı (Holm + kapsama < %%93; `standart = yok, covid = yok`): maks yanlış alarm = **`%.4f`**",
          if (nrow(t1_ha_bos) > 0L) max(t1_ha_bos$oran, na.rm = TRUE) else NA_real_),
  sprintf("- En büyük `ICC`: **`%.4f`** | `ICC > 0,05` satır sayısı: **`%d`** (`S-10`: yeni Stan yapılmaz, sınırlılık olarak raporlanır)",
          max(tip1_dt$icc, na.rm = TRUE), sum(tip1_dt$icc_uyari_05, na.rm = TRUE)),
  sprintf("- En küçük `R_eff` (`N / deff+`): **`%.1f`** | Maks `deff`: **`%.3f`**",
          min(tip1_dt$reff, na.rm = TRUE), max(tip1_dt$deff, na.rm = TRUE)),
  sprintf("- Küresel boş hücrelerde ortalama 4-test Holm FWER (`α = 0,05`): **`%.4f`** | 5-test tutarlı Holm FWER: **`%.4f`**",
          mean(tip1_dt[test == "fwer_holm4_05", oran], na.rm = TRUE),
          mean(tip1_dt[test == "fwer_holm5_05", oran], na.rm = TRUE)),
  "",
  "## 2. `L-01` (`N-05 A`) COVID Sızıntısı Kararı",
  sprintf("- **Karar:** %s", l01_karar_metin),
  "- *`D-08 B'` Notu:* Yapay veri üretecinde COVID hücrelerinde gerçekleşen $\\Delta z^2$ etkisi ön kayıttaki değerden büyüktür (`06_gerceklesen_etki_tablosu.csv`).",
  "",
  "## 3. Bölüm 4.3 Güç Kararı (`D-07a B`, `D-07b A`, `D-08 B'`, `N-06`)",
  sprintf("- **Karar:** %s", bolum43_metin),
  sprintf("- `I = 15` ortalama güçler (`α = 0,01`): `H1-logit (orta)` = **`%.3f`** (`p+TOST`: `%.3f`) | `H1-z² (küçük ≈ 0,42)` = **`%.3f`** (`p+TOST`: `%.3f`) | `H1-z² (ön kayıt küçük 0,17)` = **ölçülmedi** | `H2-logit` = **`%.3f`** | `H2-z²` = **`%.3f`**",
          guc_43$ort_guc[1], guc_43$ort_guc[2], guc_43$ort_guc[3], guc_43$ort_guc[4],
          guc_43$ort_guc[6], guc_43$ort_guc[7]),
  sprintf("- Eksik öncül yıl (`k = -4,-3,-2` herhangi biri NA -> TOST geçmedi, `D-07a B`): `H1-z²` = `%d` satır, `H1-logit` = `%d` satır.",
          sum(ana$h1z_pre_eksik, na.rm = TRUE), sum(ana$h1l_pre_eksik, na.rm = TRUE)),
  "",
  "## 4. ATT Ağırlıkları (`D-13 A`) ve `d >= 3` Duyarlılığı (`D-18 C` + `S-10`)",
  "- **`D-13 A` Ağırlık Notu:** `H1-z²` ATT hücre sayısıyla, `H1-logit` ATT kesinlik (WLS) ağırlığıyla hesaplanmıştır (ön kayıt Bölüm 7.2); ülke-eşit ağırlıklı duyarlılık gerçek doğrulamada ayrıca raporlanır.",
  sprintf("- **`D-18 C` Duyarlılık (`d >= 3` hariç `122` özgün Stan vs tüm `140` Stan):** I. tip hata hücrelerindeki en büyük mutlak fark = **`%.4f`** (`07c_duyarlilik_d3_haric_tip1_fark.csv`).",
          if (nrow(t1_kars) > 0L) max(t1_kars$mutlak_fark, na.rm = TRUE) else NA_real_),
  "- **`H3` Notu (`S-09` + `D-14 A`):** `H3` küresel GLMM ve `(q, k)` ayarı ayrı küçük benzetimde (`8 boş hücre × 200 tekrar`) yürütülür; `H3` gücü ölçülmez.",
  "",
  "> **K1 Körlük ve İkinci Göz Notu (`N-07`):** Bu raporun tamamı sentetik verilerle üretilmiştir; doğrulama grubu (15 ülke) ve 2017–2025 verisi hâlâ kapalıdır. Körlük öncesi ikinci gözden geçirme Kaplan tarafından yapılır; sorumlu yazar sonradan gözden geçirir."
)
writeLines(md, file.path(rap_dir, "05_benzetim_ozet.md"))

sink(file.path(rap_dir, "99_oturum_08e.txt"))
cat("Tohum: 20261216\n")
cat("raw_dir:", raw_dir, "\n")
cat("Dondurulmuş manifest:", manifest_yol, "\n\n")
print(sessionInfo())
sink()

cat("\n=== 8. ADIM RAPORU TAMAMLANDI ===\n")
cat(paste(md, collapse = "\n"), "\n")
