# scripts/08d_temsil_kontrolu.R
# N-21 A (16.12.2026, kullanıcı onayıyla): 200 sentetik 2005–2014 eğitim verisinin
# temsil ve seçilim kontrolü (S-10 sınırlılık eki).
#
# Yalnız sentetik veri üretir (benzetim_parametre_paketi.rds + stan_gorev_listesi.csv tohumları).
# Ham ATLAS/GLASS verisine veya K1 doğrulama verisine HİÇ dokunmaz.

set.seed(20261216L)

suppressPackageStartupMessages({
  library(data.table)
})

source("R/benzetim_veri_uret.R")

paket  <- readRDS("output/08_benzetim/hazirlik/benzetim_parametre_paketi.rds")
gorev  <- fread("output/08_benzetim/hazirlik/stan_gorev_listesi.csv")
durum  <- fread("output/08_benzetim/stan_log_arsivi/stan_200_durum_tablosu.csv")
dondur <- fread("output/08_benzetim/hazirlik/stan_140_dondurulmus_liste.csv")

stopifnot(nrow(gorev) == 200L, nrow(durum) == 200L, nrow(dondur) == 140L)

ozetle_egitim <- function(ev) {
  ob <- copy(ev$ob)
  ob[, theta_hat := log((R + 0.5) / (N - R + 0.5))]
  ob[, theta_se2 := 1 / (R + 0.5) + 1 / (N - R + 0.5)]
  setorder(ob, s, ob_t)

  # Seri içi varyans ve yıldan yıla fark tabanlı aşırı yayılım ölçüsü
  seri_oz <- ob[, {
    if (.N >= 2L) {
      dth <- diff(theta_hat)
      dse2 <- theta_se2[-1L] + theta_se2[-.N]
      .(
        v_ici = var(theta_hat),
        se2_ort = mean(theta_se2),
        fark_v = mean(dth^2),
        fark_orani = mean(dth^2 / dse2)
      )
    } else {
      .(v_ici = NA_real_, se2_ort = mean(theta_se2), fark_v = NA_real_, fark_orani = NA_real_)
    }
  }, by = s]

  list(
    n_gozlem = nrow(ob),
    ortanca_N = as.numeric(median(ob$N)),
    sifir_orani = mean(ob$R == 0L),
    uc_orani = mean(ob$R == 0L | ob$R == ob$N),
    logit_var_genel = var(ob$theta_hat),
    logit_var_seri_ici = mean(seri_oz$v_ici, na.rm = TRUE),
    fark_kare_ort = mean(seri_oz$fark_v, na.rm = TRUE),
    asiri_yayilim_orani = mean(seri_oz$v_ici / seri_oz$se2_ort, na.rm = TRUE),
    fark_asiri_yayilim = mean(seri_oz$fark_orani, na.rm = TRUE)
  )
}

# 1) 200 özgün eğitim verisini tohumdan yeniden üret ve özetle
detay_list <- vector("list", nrow(gorev))
for (k in seq_len(nrow(gorev))) {
  r <- gorev[k]
  sid <- r$stan_id
  d_row <- durum[stan_id == sid]
  f_row <- dondur[stan_id == sid]

  ev <- uret_egitim_verisi(paket, r$I_ulke, r$asiri_duzey, r$tohum_egitim)
  oz <- ozetle_egitim(ev)

  alt_grup <- if (nrow(f_row) == 1L) {
    if (f_row$gecen_deneme == 1L) "ozgun_gecen_d1"
    else if (f_row$gecen_deneme == 2L) "ozgun_gecen_d2"
    else "ozgun_red_yeni_tohum_d3p"
  } else if (d_row$durum_sinifi == "IDARI_SANSURLU_BASLAMADI_VEYA_D1_YARIM") {
    "baslamayan_veya_d1_yarim"
  } else {
    "ust_basamakta_kesilen"
  }

  ana_grup <- if (alt_grup %in% c("ozgun_gecen_d1", "ozgun_gecen_d2")) {
    "tamamlanan_ozgun"
  } else if (alt_grup %in% c("ozgun_red_yeni_tohum_d3p", "ust_basamakta_kesilen")) {
    "kesilen_veya_degisen"
  } else {
    "baslamayan"
  }

  detay_list[[k]] <- data.table(
    veri_tipi = "ozgun_200",
    stan_id = sid,
    kosul_ad = paste0(r$I_ulke, "-", r$asiri_duzey),
    I_ulke = r$I_ulke,
    asiri_duzey = r$asiri_duzey,
    m_idx = r$m_idx,
    tohum_egitim = r$tohum_egitim,
    durum_sinifi = d_row$durum_sinifi,
    gecen_deneme = if (nrow(f_row) == 1L) f_row$gecen_deneme else NA_integer_,
    alt_grup = alt_grup,
    ana_grup = ana_grup,
    n_gozlem = oz$n_gozlem,
    ortanca_N = oz$ortanca_N,
    sifir_orani = oz$sifir_orani,
    uc_orani = oz$uc_orani,
    logit_var_genel = oz$logit_var_genel,
    logit_var_seri_ici = oz$logit_var_seri_ici,
    fark_kare_ort = oz$fark_kare_ort,
    asiri_yayilim_orani = oz$asiri_yayilim_orani,
    fark_asiri_yayilim = oz$fark_asiri_yayilim
  )
}

# 2) Yeni tohumla (d >= 3) geçen 18 uyumun gerçek geçen verisini de ölç (karşılaştırma için)
yeni_df <- dondur[gecen_deneme >= 3L]
yeni_list <- vector("list", nrow(yeni_df))
for (k in seq_len(nrow(yeni_df))) {
  r <- yeni_df[k]
  ev <- uret_egitim_verisi(paket, r$I_ulke, r$asiri_duzey, r$tohum_egitim_gecen)
  oz <- ozetle_egitim(ev)
  yeni_list[[k]] <- data.table(
    veri_tipi = "yeni_tohum_gecen_18",
    stan_id = r$stan_id,
    kosul_ad = r$kosul_ad,
    I_ulke = r$I_ulke,
    asiri_duzey = r$asiri_duzey,
    m_idx = r$m_idx,
    tohum_egitim = r$tohum_egitim_gecen,
    durum_sinifi = "TAMAMLANDI",
    gecen_deneme = r$gecen_deneme,
    alt_grup = "yeni_tohum_gecen",
    ana_grup = "yeni_tohum_gecen",
    n_gozlem = oz$n_gozlem,
    ortanca_N = oz$ortanca_N,
    sifir_orani = oz$sifir_orani,
    uc_orani = oz$uc_orani,
    logit_var_genel = oz$logit_var_genel,
    logit_var_seri_ici = oz$logit_var_seri_ici,
    fark_kare_ort = oz$fark_kare_ort,
    asiri_yayilim_orani = oz$asiri_yayilim_orani,
    fark_asiri_yayilim = oz$fark_asiri_yayilim
  )
}

detay <- rbindlist(c(detay_list, yeni_list))
fwrite(detay, "output/08_benzetim/hazirlik/03_n21_temsil_200_detay.csv")

# 3) Katman x ana_grup özetleri + istatistiksel karşılaştırma (Kruskal-Wallis & Wilcoxon)
ozgun <- detay[veri_tipi == "ozgun_200"]
# Ayrıca Run 4'e gerçekten giren 140 veri seti (122 özgün + 18 yeni tohum) vs 60 girmeyen (özgün)
run4_140 <- rbindlist(list(
  ozgun[ana_grup == "tamamlanan_ozgun"],
  detay[veri_tipi == "yeni_tohum_gecen_18"]
))
run4_140[, run4_etiket := "run4_140_giren"]
girmeyen_60 <- ozgun[!(stan_id %in% dondur$stan_id)]
girmeyen_60[, run4_etiket := "run4_disi_60"]

metrikler <- c("asiri_yayilim_orani", "fark_asiri_yayilim", "logit_var_seri_ici",
               "logit_var_genel", "sifir_orani", "uc_orani", "ortanca_N")

ozet_satirlar <- list()
idx_o <- 0L
for (kos in sort(unique(ozgun$kosul_ad))) {
  sub <- ozgun[kosul_ad == kos]
  sub_r4 <- run4_140[kosul_ad == kos]
  sub_dis <- girmeyen_60[kosul_ad == kos]

  for (m in metrikler) {
    v_tam <- sub[ana_grup == "tamamlanan_ozgun", get(m)]
    v_kes <- sub[ana_grup == "kesilen_veya_degisen", get(m)]
    v_bas <- sub[ana_grup == "baslamayan", get(m)]
    v_r4  <- sub_r4[, get(m)]
    v_tum <- sub[, get(m)]

    # 3-grup Kruskal-Wallis (en az 2 boş olmayan grup varsa)
    g_cnt <- table(sub$ana_grup)
    p_kw <- if (sum(g_cnt > 0) >= 2L) {
      suppressWarnings(kruskal.test(sub[[m]] ~ factor(sub$ana_grup))$p.value)
    } else NA_real_

    # Tamamlanan özgün vs kesilen/değişen (Wilcoxon)
    p_tam_vs_kes <- if (length(v_tam) >= 2L && length(v_kes) >= 2L) {
      suppressWarnings(wilcox.test(v_tam, v_kes)$p.value)
    } else NA_real_

    # Run 4'e girenler (140) vs Run 4 dışı 60 (Wilcoxon)
    v_dis <- sub_dis[, get(m)]
    p_r4_vs_dis <- if (length(v_r4) >= 2L && length(v_dis) >= 2L) {
      suppressWarnings(wilcox.test(v_r4, v_dis)$p.value)
    } else NA_real_

    # Göreli fark: (Run 4 giren ortalama - 50 özgün tümü ortalama) / 50 özgün SS
    smd_r4_vs_50 <- (mean(v_r4) - mean(v_tum)) / sd(v_tum)

    idx_o <- idx_o + 1L
    ozet_satirlar[[idx_o]] <- data.table(
      kosul_ad = kos,
      metrik = m,
      n_tamamlanan_ozgun = length(v_tam),
      n_kesilen_degisen = length(v_kes),
      n_baslamayan = length(v_bas),
      n_run4_giren = length(v_r4),
      ort_tum50 = mean(v_tum),
      ss_tum50 = sd(v_tum),
      ort_tamamlanan_ozgun = mean(v_tam),
      ort_kesilen_degisen = if (length(v_kes) > 0) mean(v_kes) else NA_real_,
      ort_baslamayan = if (length(v_bas) > 0) mean(v_bas) else NA_real_,
      ort_run4_giren = mean(v_r4),
      smd_run4_vs_50 = smd_r4_vs_50,
      p_kw_3grup = p_kw,
      p_wilcox_ozgun_vs_kes = p_tam_vs_kes,
      p_wilcox_run4_vs_dis = p_r4_vs_dis
    )
  }
}

ozet <- rbindlist(ozet_satirlar)
fwrite(ozet, "output/08_benzetim/hazirlik/03_n21_temsil_ozet.csv")

cat("=== N-21 A: 200 SENTETIK EGITIM VERISI TEMSIL KONTROLU ===\n")
cat(sprintf("Tohum: 20261216 | R: %s | data.table: %s\n\n",
            R.version.string, as.character(packageVersion("data.table"))))

cat("Katman x alt_grup sayilari (200 ozgun veri):\n")
print(table(ozgun$kosul_ad, ozgun$alt_grup))
cat("\nKatman x ana_grup sayilari (200 ozgun veri):\n")
print(table(ozgun$kosul_ad, ozgun$ana_grup))

cat("\nTemel metrikler (asiri_yayilim_orani, logit_var_seri_ici, sifir_orani):\n")
kisa <- ozet[metrik %in% c("asiri_yayilim_orani", "fark_asiri_yayilim", "logit_var_seri_ici", "sifir_orani")]
print(kisa[, .(
  kosul_ad, metrik,
  tum50 = round(ort_tum50, 4),
  ozgun = round(ort_tamamlanan_ozgun, 4),
  kes = round(ort_kesilen_degisen, 4),
  basl = round(ort_baslamayan, 4),
  r4 = round(ort_run4_giren, 4),
  smd = round(smd_run4_vs_50, 3),
  p_kw = round(p_kw_3grup, 3),
  p_ok = round(p_wilcox_ozgun_vs_kes, 3),
  p_r4d = round(p_wilcox_run4_vs_dis, 3)
)], nrows = 100)
