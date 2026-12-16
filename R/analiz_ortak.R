# R/analiz_ortak.R
# 10–13 doğrulayıcı analiz betiklerinin ortak veri hazırlığı ve H1 için genişletilmiş Sun–Abraham sarmalayıcısı.
# R/cr2_yardimci.R'yi değiştirmez; onun cr2_fe_fit() ve cr2_kontrast_degerlendir() işlevlerini çağırır.
#
# Ön kayıt kaynakları:
#   - Seri rolleri (Bölüm 7.1): 2019 kohortu E. coli / K. pneumoniae / P. aeruginosa karbapenem; 2020 kohortu aynı
#     üç patojenin aminoglikozitleri (NL ve DE E. coli aminoglikozit hariç); 8 kontrol grubu. Rol tanımı
#     scripts/08a_sahte_veri_kontrolu.R ile birebir aynı (benzetimde kullanılan roller).
#   - Hastane sınıfı: Liste 3, sinif_birincil (3.5). R = 0 ağırlıklı dört gösterge logit birincilinden çıkar (3.4).
#   - COVID yoğunluğu: Liste 4a, Eurostat aşırı ölüm yüzdesi takvim yılı ortalaması (Bölüm 8); eksik ülke–yıl NA.
#   - Metaveri kovaryatları (Bölüm 10, test 3): log laboratuvar sayısı (patojene özgü), nüfus kapsamı (%),
#     kan kültürü / 1000 hasta-günü. Liste 5, en yüksek öncelikli (oncelik en küçük) değer.
#   - Olay kuklası (Bölüm 10, test 4): Ek C olay listesi (06_olay_listesi.csv); standart olayları (E3) girmez.
#   - Ampirik logit ve kesinlik ağırlığı: Bölüm 3.3 madde 6 ve 7.2.
#   - Kapsama: A5 kesikli tanımı (09_suzgec_z.R'den gelir).

suppressMessages({ library(data.table) })

slug <- function(x) gsub("[^a-z0-9]+", "_", gsub("\\.", "", tolower(x)))

seri_rolleri <- function(kok) {
  tur <- file.path(kok, "data", "external", "turetilmis")
  gr <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))$gruplar
  gr <- copy(gr)
  l3 <- fread(file.path(tur, "03_hastane_baglantisi_sinifi.csv"))
  gr <- merge(gr, l3[, .(patojen, grup, hastane = as.integer(sinif_birincil == "hastane_kaynakli"))],
              by = c("patojen", "grup"), sort = FALSE)
  gr[, h1_rol := "diger"]
  gn3 <- c("Escherichia coli", "Klebsiella pneumoniae", "Pseudomonas aeruginosa")
  gr[grup == "Carbapenems" & patojen %in% gn3, h1_rol := "kohort_2019"]
  gr[grup == "Aminoglycosides" & patojen %in% gn3, h1_rol := "kohort_2020"]
  gr[(patojen == "Enterococcus faecalis" & grup %in% c("High-level gentamicin", "Vancomycin")) |
     (patojen == "Enterococcus faecium"  & grup %in% c("High-level gentamicin", "Vancomycin")) |
     (patojen == "Escherichia coli"      & grup %in% c("Aminopenicillins", "Third-generation cephalosporins")) |
     (patojen == "Klebsiella pneumoniae" & grup == "Third-generation cephalosporins") |
     (patojen == "Staphylococcus aureus" & grup == "Meticillin (MRSA)"), h1_rol := "kontrol"]
  # Duyarlılık rolü (3.4): Acinetobacter karbapenem 2019, aminoglikozit 2020 (Liste 1 birincil etkilenen yılları)
  gr[, h1_rol_acin := h1_rol]
  gr[patojen == "Acinetobacter spp." & grup == "Carbapenems", h1_rol_acin := "kohort_2019"]
  gr[patojen == "Acinetobacter spp." & grup == "Aminoglycosides", h1_rol_acin := "kohort_2020"]
  gr[, nadir_logit_haric := (patojen %in% c("Escherichia coli", "Klebsiella pneumoniae") & grup == "Carbapenems") |
                            (patojen %in% c("Enterococcus faecalis", "Enterococcus faecium") & grup == "Vancomycin")]
  gr[, bagli := patojen == "Acinetobacter spp."]
  gr[, pat_slug := slug(patojen)]
  stopifnot(nrow(gr) == 26L, sum(gr$h1_rol == "kohort_2019") == 3L, sum(gr$h1_rol == "kohort_2020") == 3L,
            sum(gr$h1_rol == "kontrol") == 8L, sum(gr$nadir_logit_haric) == 4L, sum(gr$hastane) == 20L)
  gr[order(g)]
}

covid_yogunlugu <- function(kok) {
  e <- fread(file.path(kok, "data", "external", "turetilmis", "04a_covid_yuku_eurostat.csv"))
  e[, .(iso3, yil, asiri_olum = eurostat_asiri_olum_yuzde_ort)]
}

metaveri_kovaryat <- function(kok) {
  m <- fread(file.path(kok, "data", "external", "turetilmis", "05_metaveri_ecdc.csv"))
  m <- m[!is.na(deger)][order(oncelik)][, .SD[1], by = .(iso3, yil, ag, degisken)]
  lab <- m[ag == "genel" & grepl("^lab_sayisi_", degisken),
           .(iso3, yil, pat_slug = sub("^lab_sayisi_", "", degisken), log_lab = log(pmax(as.numeric(deger), 1)))]
  kap <- m[ag == "genel" & degisken == "nufus_kapsami_yuzde", .(iso3, yil, nufus_kapsami = as.numeric(deger))]
  kan <- m[ag == "genel" & degisken == "kan_kulturu_1000_hasta_gunu", .(iso3, yil, kan_kulturu = as.numeric(deger))]
  list(lab = lab, kap = kap, kan = kan)
}

olay_kuklasi <- function(kok, gr) {
  o <- fread(file.path(kok, "data", "external", "turetilmis", "06_olay_listesi.csv"))
  pat <- unique(gr$pat_slug)
  # Kapsam: patojen adı -> o patojen; "ag:s_pneumoniae" -> S. pneumoniae; "ag:diger_turler" -> diğerleri;
  # diğer bütün kapsamlar (ag:genel, ülke düzeyi) -> bütün patojenler
  rbindlist(lapply(seq_len(nrow(o)), function(r) {
    k <- o$kapsam[r]
    hedef <- if (k %in% pat) k else if (k == "ag:s_pneumoniae") "streptococcus_pneumoniae"
             else if (k == "ag:diger_turler") setdiff(pat, "streptococcus_pneumoniae") else pat
    data.table(iso3 = o$iso3[r], yil = o$yil[r], pat_slug = hedef, olay_turu = o$olay_turu[r])
  }))[, .(olay = 1L, olay_turleri = paste(sort(unique(olay_turu)), collapse = ";")), by = .(iso3, yil, pat_slug)]
}

# z dosyasından (09_suzgec_z.R çıktısı) analiz paneli
analiz_paneli <- function(kok, z_yol) {
  z <- fread(z_yol)
  gr <- seri_rolleri(kok)
  d <- merge(z, gr[, .(g, h1_rol, h1_rol_acin, hastane, nadir_logit_haric, bagli, pat_slug)], by = "g")
  d[, seri_id := paste(iso3, g, sep = "_")]
  d[, ulke_yil := paste(iso3, yil, sep = "_")]
  d[, logN := log(N)]
  d[, y_logit := y]
  d[, w_logit := 1 / (1 / (R + 0.5) + 1 / (N - R + 0.5))]
  d[, kapsar95 := as.integer(kapsandi)]
  ce <- covid_yogunlugu(kok)
  d <- merge(d, ce, by = c("iso3", "yil"), all.x = TRUE)
  mk <- metaveri_kovaryat(kok)
  d <- merge(d, mk$lab, by = c("iso3", "yil", "pat_slug"), all.x = TRUE)
  d <- merge(d, mk$kap, by = c("iso3", "yil"), all.x = TRUE)
  d <- merge(d, mk$kan, by = c("iso3", "yil"), all.x = TRUE)
  ok <- olay_kuklasi(kok, gr)
  d <- merge(d, ok, by = c("iso3", "yil", "pat_slug"), all.x = TRUE)
  d[is.na(olay), `:=`(olay = 0L, olay_turleri = "")]
  d[order(iso3, g, yil)]
}

# H1 alt kümesi (Bölüm 7.1): roller, NL/DE E. coli aminoglikozit hariç, kohort ve müdahale kuklası
h1_alt <- function(d, rol_sutun = "h1_rol") {
  x <- d[get(rol_sutun) %in% c("kohort_2019", "kohort_2020", "kontrol")]
  x <- x[!(iso3 %in% c("NLD", "DEU") & patojen == "Escherichia coli" & grup == "Aminoglycosides")]
  x[, kohort := fifelse(get(rol_sutun) == "kohort_2019", 2019L, fifelse(get(rol_sutun) == "kohort_2020", 2020L, 10000L))]
  x[, mud := as.integer(kohort < 10000L & yil >= kohort)]
  x[, h_cov := hastane * as.integer(yil %in% 2020:2021)]
  x[, id_num := as.integer(factor(seri_id))]
  x[, g_cs := fifelse(kohort == 10000L, 0L, kohort)]
  x
}

# Genişletilmiş Sun–Abraham (R/cr2_yardimci.R::sunab_cr2_kesin ile aynı tasarım ve kontrastlar) +
#   ek_x: ek kovaryat sütunları (kompozisyon, S-11 COVID eğimleri);
#   ek kontrastlar: kohort başına ATT, 2019 kohortunun ilk yıl (k = 0) etkisi.
sunab_genis <- function(d, y_col, w_col = NULL, ek_x = NULL, yontem = "ikisi", level_pre = 0.90) {
  d <- copy(d)
  d <- tekil_fe_temizle(d, fe_sutunlar = c("seri_id", "ulke_yil"),
                        gerekli_sutunlar = c(y_col, "h_cov", "logN", "iso3", w_col, ek_x))
  if (!is.null(w_col)) { d <- d[get(w_col) > 0]; d <- tekil_fe_temizle(d, fe_sutunlar = c("seri_id", "ulke_yil")) }
  kohs <- sort(unique(d[kohort < 10000L, kohort]))
  sutunlar <- character(); meta <- list()
  for (c_yr in kohs) {
    for (k in setdiff(sort(unique(d[kohort == c_yr, yil - kohort])), -1L)) {
      nm <- sprintf("sa_c%d_k%s%d", c_yr, ifelse(k < 0, "m", "p"), abs(k))
      d[, (nm) := as.numeric(kohort == c_yr & (yil - kohort) == k)]
      sutunlar <- c(sutunlar, nm)
      wt <- if (is.null(w_col)) d[kohort == c_yr & (yil - kohort) == k, .N] else d[kohort == c_yr & (yil - kohort) == k, sum(get(w_col))]
      meta[[length(meta) + 1L]] <- data.table(nm = nm, kohort = c_yr, k = k, w = as.numeric(wt))
    }
  }
  meta <- rbindlist(meta)
  res <- cr2_fe_fit(d, y_col = y_col, x_cols = c(sutunlar, "h_cov", "logN", ek_x),
                    fe_nested = c("seri_id", "ulke_yil"), cluster_col = "iso3", fe_cross = NULL, w_col = w_col, yontem = yontem)
  keep <- res$coef_names; mk <- meta[nm %in% keep]
  yap_w <- function(sec) { v <- setNames(numeric(length(keep)), keep); a <- mk[sec]
    if (nrow(a) > 0L && sum(a$w) > 0) v[a$nm] <- a$w / sum(a$w); v }
  K <- list(att = yap_w(mk$k >= 0L))
  for (c_yr in kohs) K[[paste0("att_k", c_yr)]] <- yap_w(mk$kohort == c_yr & mk$k >= 0L)
  if (2019L %in% kohs) K[["ilk_yil_2019"]] <- yap_w(mk$kohort == 2019L & mk$k == 0L)
  for (kk in c(-4L, -3L, -2L)) K[[paste0("k_m", abs(kk))]] <- yap_w(mk$k == kk)
  K <- K[vapply(K, function(v) sum(abs(v)) > 0, logical(1))]
  Km <- do.call(rbind, K)
  lc0 <- cr2_kontrast_degerlendir(res, Km, level = level_pre); uyum <- attr(lc0, "uyum")
  lc <- as.data.table(lc0)
  lc[, t := Est / SE][, p_tek := pt(t, df, lower.tail = FALSE)]
  lc[, `:=`(CI95_L = Est - qt(0.975, df) * SE, CI95_U = Est + qt(0.975, df) * SE)]
  pre <- lc[grepl("^k_m", Coef)]
  pre_n <- sum(is.finite(pre$CI_L) & is.finite(pre$CI_U))
  list(tablo = lc, att = lc[Coef == "att"], pre_n = pre_n,
       max_pre_ci90 = if (pre_n == 3L) max(abs(c(pre$CI_L, pre$CI_U))) else NA_real_,
       n_obs = res$n_obs, n_seri = uniqueN(res$data$seri_id), n_ulke = uniqueN(res$data$iso3),
       uyum = uyum)
}
