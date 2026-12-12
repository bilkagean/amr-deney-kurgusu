# 08a_sahte_veri_kontrolu.R
# Run 0:
#   1) K1 körlüğüne %100 sadık, 0 bayt ham ATLAS/GLASS hücresi içeren
#      output/08_benzetim/hazirlik/benzetim_parametre_paketi.rds dosyasını kurar.
#   2) R/benzetim_veri_uret.R (21 yıllık ortak üreteç) ile 50 yapay 15-ülke Avrupa
#      gerçeklemesi üretip, gerçek KEŞİF grubu (15 ülke, 2005–2016) betimselleriyle
#      yan yana karşılaştırır ("sahte vs gerçek keşif" kontrolü).
#   3) Yol A ağaç özdeşliklerini (2005–2014, 2015–2018, 20 non-H1 grubu, Standart=yok)
#      bit-birebir denetler.
# Doğrulama ülkelerine (15 ülke) ve 2017–2025 gerçek verisine HİÇ dokunulmaz (K1 tam).

set.seed(20261230)
suppressMessages({ library(data.table); library(digest) })

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    if (!nzchar(trimws(s))) next
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s)
    f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) {
      stop("SHA-256 uyuşmazlığı: ", f)
    }
  }
  cat("SHA-256 tamam:", basename(liste), "\n")
}

sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"), file.path(kok, "data", "derived"))
sha_kontrol(file.path(kok, "output", "03_bolme", "SHA256SUMS_bolme.txt"), file.path(kok, "output", "03_bolme"))
sha_kontrol(file.path(kok, "data", "external", "turetilmis", "SHA256SUMS_turetilmis.txt"),
            file.path(kok, "data", "external", "turetilmis"))

cik <- file.path(kok, "output", "08_benzetim")
haz <- file.path(cik, "hazirlik")
dir.create(haz, showWarnings = FALSE, recursive = TRUE)

# ----------------------------------------------------------------------------------------------
# 1. Yalnız keşif (2005–2016), dondurulmuş E1 sonsalı ve kilitli dış listeler
# ----------------------------------------------------------------------------------------------
source(file.path(kok, "R", "veri_kesif.R"))
v <- hazirla_kesif(kok)
ds <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))
dr <- ds$cekilisler

# Liste 3 (hastane sınıfı, birincil vaka-ağırlıklı)
l3 <- fread(file.path(kok, "data", "external", "turetilmis", "03_hastane_baglantisi_sinifi.csv"), encoding = "UTF-8")
# 06g logit etki büyüklükleri (keşif 2005–2016)
l06g <- fread(file.path(kok, "output", "06g_logit_etki", "01_logit_etki_buyuklukleri.csv"), encoding = "UTF-8")
# Liste 4a (kamuya açık Eurostat 2020–2022 aşırı ölüm)
eu_ham <- fread(file.path(kok, "data", "external", "turetilmis", "04a_covid_yuku_eurostat.csv"), encoding = "UTF-8")
eu_tam <- dcast(eu_ham[durum == "tam" & iso3 != "LIE"], iso3 ~ yil, value.var = "eurostat_asiri_olum_yuzde_ort")
setnames(eu_tam, c("2020", "2021", "2022"), c("e20", "e21", "e22"))
eu_tam <- eu_tam[!is.na(e20) & !is.na(e21) & !is.na(e22)]
stopifnot(nrow(eu_tam) >= 28L)
eu_ortanca_20_21 <- median(c(eu_tam$e20, eu_tam$e21))

# 26 ATLAS grubunun açık birebir Türkçe-İngilizce eşlemesi (sıfır tahmini indeks!)
esleme <- data.table(
  patojen = c(
    rep("Acinetobacter spp.", 3),
    rep("Enterococcus faecalis", 3),
    rep("Enterococcus faecium", 3),
    rep("Escherichia coli", 5),
    rep("Klebsiella pneumoniae", 4),
    rep("Pseudomonas aeruginosa", 5),
    "Staphylococcus aureus",
    rep("Streptococcus pneumoniae", 2)
  ),
  grup = c(
    "Aminoglycosides", "Carbapenems", "Fluoroquinolones",
    "Aminopenicillins", "High-level gentamicin", "Vancomycin",
    "Aminopenicillins", "High-level gentamicin", "Vancomycin",
    "Aminoglycosides", "Aminopenicillins", "Carbapenems", "Fluoroquinolones", "Third-generation cephalosporins",
    "Aminoglycosides", "Carbapenems", "Fluoroquinolones", "Third-generation cephalosporins",
    "Aminoglycosides", "Carbapenems", "Ceftazidime", "Fluoroquinolones", "PiperacillinTazobactam",
    "Meticillin (MRSA)",
    "Macrolides", "Penicillins"
  ),
  gosterge_tr = c(
    "Acinetobacter – Aminoglikozitler", "Acinetobacter – Karbapenemler", "Acinetobacter – Florokinolonlar",
    "E. faecalis – Aminopenisilinler", "E. faecalis – Yüksek düzey gentamisin", "E. faecalis – Vankomisin",
    "E. faecium – Aminopenisilinler", "E. faecium – Yüksek düzey gentamisin", "E. faecium – Vankomisin",
    "E. coli – Aminoglikozitler", "E. coli – Aminopenisilinler", "E. coli – Karbapenemler",
    "E. coli – Florokinolonlar", "E. coli – 3. kuşak sefalosporinler",
    "K. pneumoniae – Aminoglikozitler", "K. pneumoniae – Karbapenemler",
    "K. pneumoniae – Florokinolonlar", "K. pneumoniae – 3. kuşak sefalosporinler",
    "P. aeruginosa – Aminoglikozitler", "P. aeruginosa – Karbapenemler", "P. aeruginosa – Seftazidim",
    "P. aeruginosa – Florokinolonlar", "P. aeruginosa – Piperasilin-tazobaktam",
    "S. aureus – MRSA",
    "S. pneumoniae – Makrolidler", "S. pneumoniae – Penisilinler"
  )
)

gr <- copy(v$gruplar)
gr <- merge(gr, l3[, .(patojen, grup, hastane = as.integer(sinif_birincil == "hastane_kaynakli"))],
            by = c("patojen", "grup"), sort = FALSE)
gr <- merge(gr, esleme, by = c("patojen", "grup"), sort = FALSE)
gr <- merge(gr, l06g[, .(gosterge_tr = gosterge, ss_logit, kucuk_logit, orta_logit, kompozisyon_kayma_logit)],
            by = "gosterge_tr", sort = FALSE)
setorder(gr, g)
stopifnot(nrow(gr) == 26L, !any(is.na(gr$hastane)), !any(is.na(gr$ss_logit)))

# Ön kayıt Bölüm 7.1 H1 rolleri ve Bölüm 3.4 nadir logit hariç 4 gösterge
gr[, h1_rol := "diger"]
gr[grup == "Carbapenems" & patojen %in% c("Escherichia coli", "Klebsiella pneumoniae", "Pseudomonas aeruginosa"),
   h1_rol := "kohort_2019"]
gr[grup == "Aminoglycosides" & patojen %in% c("Escherichia coli", "Klebsiella pneumoniae", "Pseudomonas aeruginosa"),
   h1_rol := "kohort_2020"]
gr[(patojen == "Enterococcus faecalis"  & grup %in% c("High-level gentamicin", "Vancomycin")) |
   (patojen == "Enterococcus faecium"   & grup %in% c("High-level gentamicin", "Vancomycin")) |
   (patojen == "Escherichia coli"       & grup %in% c("Aminopenicillins", "Third-generation cephalosporins")) |
   (patojen == "Klebsiella pneumoniae"  & grup == "Third-generation cephalosporins") |
   (patojen == "Staphylococcus aureus"  & grup == "Meticillin (MRSA)"),
   h1_rol := "kontrol"]

gr[, nadir_logit_haric := (
  (patojen %in% c("Escherichia coli", "Klebsiella pneumoniae") & grup == "Carbapenems") |
  (patojen %in% c("Enterococcus faecalis", "Enterococcus faecium") & grup == "Vancomycin")
)]

stopifnot(
  sum(gr$h1_rol == "kohort_2019") == 3L,
  sum(gr$h1_rol == "kohort_2020") == 3L,
  sum(gr$h1_rol == "kontrol") == 8L,
  sum(gr$nadir_logit_haric) == 4L,
  sum(gr$hastane == 1L) == 20L
)
fwrite(gr, file.path(cik, "00_grup_tablosu.csv"))

# ----------------------------------------------------------------------------------------------
# 2. Keşif E1 sonsalından düşük (q25), medyan (q50) ve yüksek (q75) aşırı yayılım parametreleri
# ----------------------------------------------------------------------------------------------
q_al <- function(nm, idx, p) {
  sapply(idx, function(k) unname(quantile(dr[, paste0(nm, "[", k, "]")], probs = p, names = FALSE)))
}
q_tek <- function(nm, p) unname(quantile(dr[, nm], probs = p, names = FALSE))

# Grup başına medyan binom logit varyansı (yalnız keşif 2005–2014'ten)
ob_eg <- copy(v$ob)
ob_eg[, bvar := 1 / (R + 0.5) + 1 / (N - R + 0.5)]
med_bvar_g <- ob_eg[, .(mv = median(bvar)), by = g][order(g), mv]

kur_par <- function(p_asiri) {
  se_g <- q_al("sigma_eta", 1:26, p_asiri)
  sp_g <- q_al("sigma_eps", 1:26, p_asiri)
  nu_g <- q_al("nu", 1:26, 0.50)
  # 1-adım ileri temel tahmin varyansı (kalibreli z^2 şok ölçeği için)
  v_pred <- se_g^2 + sp_g^2 * (nu_g / pmax(nu_g - 2.0, 0.5)) + med_bvar_g
  list(
    m_g       = q_al("m_g", 1:26, 0.50),
    tau_g     = q_al("tau_g", 1:26, 0.50),
    delta_g   = q_al("delta_g", 1:26, 0.50),
    s_u       = q_tek("s_u", 0.50),
    s_v       = q_tek("s_v", 0.50),
    sigma_eta = se_g,
    sigma_eps = sp_g,
    nu        = nu_g,
    v_pred_g  = v_pred
  )
}

par_liste <- list(
  dusuk  = kur_par(0.25),
  medyan = kur_par(0.50),
  yuksek = kur_par(0.75)
)

# Anonim keşif 2005–2014 ülke N ve eksiklik profilleri (0 ülke adı, 0 R değeri!)
eg_izg <- v$izgara[yil <= 2014L]
grup_logN <- eg_izg[gozlendi == TRUE, .(ort = mean(log(N)), ss = pmax(sd(log(N)), 0.15)), by = g][order(g)]
ulkeler_k <- sort(unique(v$seri$i))
ulke_profilleri <- lapply(seq_along(ulkeler_k), function(k_idx) {
  ii <- ulkeler_k[k_idx]
  sub <- eg_izg[i == ii]
  ilk_v <- integer(26L); obs_v <- numeric(26L); lN_ort <- numeric(26L); lN_ss <- numeric(26L)
  for (gg in 1:26) {
    sg <- sub[g == gg]
    if (nrow(sg) == 0L || !any(sg$gozlendi)) {
      ilk_v[gg] <- if (gr$bagli[gg]) 2012L else 2005L
      obs_v[gg] <- 0.85
      lN_ort[gg] <- grup_logN$ort[gg]
      lN_ss[gg]  <- grup_logN$ss[gg]
    } else {
      ilk_v[gg] <- min(sg[gozlendi == TRUE, yil])
      obs_v[gg] <- mean(sg$gozlendi)
      lns <- log(sg[gozlendi == TRUE, N])
      lN_ort[gg] <- mean(lns)
      lN_ss[gg]  <- if (length(lns) >= 3L && sd(lns) > 0.05) sd(lns) else grup_logN$ss[gg]
    }
  }
  list(profil_id = k_idx, ilk_yil = ilk_v, obs_oran = obs_v, logN_ort = lN_ort, logN_ss = lN_ss)
})

paket <- list(
  olusturma_tarihi = as.character(Sys.time()),
  kaynak = "Keşif 2005–2014 E1 sonsalı (07_temel_model) + 06g + Liste 3 + Eurostat 04a; 0 bayt ham/doğrulama verisi",
  gruplar = gr,
  par = par_liste,
  grup_logN_ort = grup_logN$ort,
  grup_logN_ss  = grup_logN$ss,
  ulke_profilleri = ulke_profilleri,
  eurostat_havuz = eu_tam[, .(e20, e21, e22)],  # ülke adları çıkarılmış anonim havuz
  eurostat_ortanca_20_21 = eu_ortanca_20_21
)
saveRDS(paket, file.path(haz, "benzetim_parametre_paketi.rds"))
cat(sprintf("Parametre paketi kaydedildi: %s (%.1f KB; 0 bayt ham/doğrulama verisi)\n",
            file.path(haz, "benzetim_parametre_paketi.rds"),
            file.info(file.path(haz, "benzetim_parametre_paketi.rds"))$size / 1024))

# ----------------------------------------------------------------------------------------------
# 3. Sahte vs Gerçek Keşif (15 ülke, 2005–2016) karşılaştırma tablosu (50 yapay gerçekleme)
# ----------------------------------------------------------------------------------------------
source(file.path(kok, "R", "benzetim_veri_uret.R"))

ozet_metrik <- function(tab) {
  # tab: s, g, yil, N, R (yalnız gözlenenler, 2005–2016)
  d <- copy(tab)[order(s, yil)]
  d[, oran := R / N]
  d[, y := log((R + 0.5) / (N - R + 0.5))]
  d[, y_prev := shift(y), by = s]
  d[, ard := (yil - shift(yil)) == 1L, by = s]
  d[, dy := y - y_prev]
  ard_d <- d[ard == TRUE]
  grup_ss <- ard_d[, .(ss = sd(dy)), by = g]
  data.table(
    n_hucre = nrow(d),
    direnc_medyan_pct = 100 * median(d$oran),
    direnc_q25_pct    = 100 * quantile(d$oran, 0.25),
    direnc_q75_pct    = 100 * quantile(d$oran, 0.75),
    sifir_R_pct       = 100 * mean(d$R == 0L),
    tam_R_pct         = 100 * mean(d$R == d$N),
    N_medyan          = median(d$N),
    N_iqr             = IQR(d$N),
    yillik_dlogit_ss_medyan = median(grup_ss$ss, na.rm = TRUE),
    buyuk_sicrama_1.5_pct   = 100 * mean(abs(ard_d$dy) > 1.5),
    otokor_lag1             = cor(ard_d$y, ard_d$y_prev)
  )
}

gercek_kesif <- ozet_metrik(v$izgara[gozlendi == TRUE & yil <= 2016L, .(s, g, yil, N, R)])
gercek_kesif[, kaynak := "Gerçek Keşif (15 ülke, 2005–2016)"]

sahte_ozet_al <- function(duzey, B = 50L, tohum_baz) {
  res <- rbindlist(lapply(seq_len(B), function(b) {
    w <- uret_dogrulama_dunyasi(paket, I_ulke = 15L, asiri_duzey = duzey, tohum = tohum_baz + b)
    sen <- w$kur_senaryo("yok", "yok", "yok", "ortak")
    j_16 <- which(YILLAR <= 2016L)
    idx <- which(w$Om[, j_16] == 1L, arr.ind = TRUE)
    tab <- data.table(
      s = idx[, 1],
      g = w$seri$g[idx[, 1]],
      yil = YILLAR[j_16[idx[, 2]]],
      N = sen$Nm[cbind(idx[, 1], j_16[idx[, 2]])],
      R = sen$Rm[cbind(idx[, 1], j_16[idx[, 2]])]
    )
    ozet_metrik(tab)
  }))
  med <- res[, lapply(.SD, median)]
  med[, kaynak := sprintf("Sahte · %s (50 gerçekleme medyanı)", duzey)]
  list(med = med, ham = res)
}

s_med <- sahte_ozet_al("medyan", 50L, 810000L)
s_dus <- sahte_ozet_al("dusuk",  50L, 820000L)
s_yuk <- sahte_ozet_al("yuksek", 50L, 830000L)

kars <- rbind(gercek_kesif, s_med$med, s_dus$med, s_yuk$med)
setcolorder(kars, "kaynak")
num_cols <- setdiff(names(kars), "kaynak")
kars[, (num_cols) := lapply(.SD, function(x) round(x, 3)), .SDcols = num_cols]
print(kars)
fwrite(kars, file.path(cik, "00_sahte_vs_gercek_kesif.csv"))

# 50 medyan gerçeklemenin %5–%95 bandı (gerçek keşif bunun içinde mi?)
bant <- rbindlist(lapply(num_cols, function(col) {
  vals <- s_med$ham[[col]]
  gval <- gercek_kesif[[col]]
  data.table(
    metrik = col,
    gercek_kesif = round(gval, 3),
    sahte_medyan_q05 = round(quantile(vals, 0.05), 3),
    sahte_medyan_q50 = round(median(vals), 3),
    sahte_medyan_q95 = round(quantile(vals, 0.95), 3),
    aralik_icinde = (gval >= quantile(vals, 0.05) && gval <= quantile(vals, 0.95))
  )
}))
cat("\n--- Gerçek keşif vs 50 medyan sahte gerçekleme (%5–%95 bandı) ---\n")
print(bant)
fwrite(bant, file.path(cik, "00_sahte_gercek_bant_kontrolu.csv"))

# ----------------------------------------------------------------------------------------------
# 4. Yol A ağaç özdeşliği birim testi (bit-birebir eşitlik)
# ----------------------------------------------------------------------------------------------
w0 <- uret_dogrulama_dunyasi(paket, I_ulke = 15L, asiri_duzey = "yuksek", tohum = 900001L)
s_yok_o <- w0$kur_senaryo("yok",  "yok", "yok", "ortak")
s_yok_k <- w0$kur_senaryo("yok",  "yok", "yok", "kademeli")
s_ort_o <- w0$kur_senaryo("orta", "var", "var", "ortak")
s_ort_k <- w0$kur_senaryo("orta", "var", "var", "kademeli")
s_kuc_o <- w0$kur_senaryo("kucuk","var", "var", "ortak")

# (a) Standart=yok iken ortak ve kademeli BİREBİR AYNI olmalı
stopifnot(identical(s_yok_o$Rm, s_yok_k$Rm), identical(s_yok_o$Nm, s_yok_k$Nm))
# (b) 2005–2014 (j=1..10) tüm senaryolarda BİREBİR AYNI olmalı (Kural 1!)
stopifnot(identical(s_yok_o$Rm[, 1:10], s_ort_o$Rm[, 1:10]),
          identical(s_yok_o$Nm[, 1:10], s_ort_o$Nm[, 1:10]),
          identical(s_yok_o$Rm[, 1:10], s_ort_k$Rm[, 1:10]))
# (c) 2015–2018 (j=11..14) aynı Kompozisyon altında Standart x Zamanlama'dan BAĞIMSIZ olmalı!
stopifnot(identical(s_ort_o$Rm[, 11:14], s_ort_k$Rm[, 11:14]),
          identical(s_ort_o$Rm[, 11:14], s_kuc_o$Rm[, 11:14]))
# (d) 2019–2025 (j=15..21) 20 non-H1 grubu aynı (Komp, COVID) altında Standart x Zamanlama'dan BAĞIMSIZ!
nh1 <- w0$non_h1_s0 + 1L
stopifnot(identical(s_ort_o$Rm[nh1, 15:21], s_ort_k$Rm[nh1, 15:21]),
          identical(s_ort_o$Rm[nh1, 15:21], s_kuc_o$Rm[nh1, 15:21]))
# (e) Eğitim verisi üreticisi kontrolü (15 ve 30 ülke)
eg15 <- uret_egitim_verisi(paket, 15L, "yuksek", 700001L)
eg30 <- uret_egitim_verisi(paket, 30L, "dusuk",  700002L)
stopifnot(eg15$stan_veri$I == 15L, eg15$stan_veri$G == 26L, eg15$stan_veri$K > 2500L,
          eg30$stan_veri$I == 30L, eg30$stan_veri$G == 26L, eg30$stan_veri$K > 5000L)
cat("\nYOL A AĞAÇ ÖZDEŞLİK VE EĞİTİM ÜRETECİ TESTLERİ: 5/5 GEÇTİ ✓\n")

# Oturum kaydı
writeLines(c(
  paste("Tarih:", Sys.time()),
  "Betik: scripts/08a_sahte_veri_kontrolu.R | Tohum: 20261230",
  capture.output(sessionInfo())
), file.path(cik, "99_oturum_08a.txt"))
