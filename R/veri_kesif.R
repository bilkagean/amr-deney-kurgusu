# veri_kesif.R
# 7. adımın ortak veri hazırlığı (07_temel_model.R ve 07b_iyi_model.R aynı fonksiyonu kullanır).
# Yalnız keşif grubu ve 2016'ya kadarki yıllar okunur (K1; ön kayıt Bölüm 2, 4; sapma S-04).
# Okunur okunmaz süzülür; körlük denetimi başarısızsa durur.
#
# Ön kayıt kuralları:
#   - Birim: seri = ülke × ATLAS grubu (26 grup). Gözlem: R ve N sayımları (3.2).
#   - Küçük ve bastırılmış hücreler sayımlarıyla kalır (3.3, madde 1). R ya da N eksikse hücre gözlemsiz sayılır.
#   - S. pneumoniae penisilin: R / N birincil (3.2).
#   - Acinetobacter: temel modelde; σ_η, σ_ε ve ν Gram-negatif grupların log ortalamasına bağlı (5.1).
#   - Birleşik Krallık eğitimde keşif grubunun tam üyesi (3.4).
#   - Model yalnız 2005–2014 ile kestirilir (5.1); 2015–2016 iç doğrulama dilimi (5.3).

hazirla_kesif <- function(kok, EGITIM_BAS = 2005L, EGITIM_SON = 2014L, DILIM_SON = 2016L) {
  bolme <- data.table::fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"), encoding = "UTF-8")
  kesif <- bolme[yari == "kesif", iso3]
  if (length(kesif) != 15L) stop("Keşif grubu 15 ülke değil")
  d <- data.table::fread(file.path(kok, "data", "derived", "atlas_hucre.csv"),
                         select = c("iso3", "yil", "patojen", "grup", "N", "R"))[iso3 %in% kesif & yil <= DILIM_SON]
  invisible(gc())
  if (!all(d$iso3 %in% kesif) || max(d$yil) > DILIM_SON) stop("KÖRLÜK: keşif dışı ülke ya da 2016 sonrası yıl")
  d <- d[yil >= EGITIM_BAS]

  # Gruplar (26) ve bağlı yapı
  gruplar <- unique(d[, .(patojen, grup)])[order(patojen, grup)]
  if (nrow(gruplar) != 26L) stop("Grup sayısı 26 değil: ", nrow(gruplar))
  gruplar[, g := .I]
  gruplar[, bagli := patojen == "Acinetobacter spp."]
  gruplar[, gram_negatif := patojen %in% c("Escherichia coli", "Klebsiella pneumoniae", "Pseudomonas aeruginosa")]
  gruplar[, free_idx := ifelse(bagli, 0L, cumsum(!bagli))]
  d <- merge(d, gruplar[, .(patojen, grup, g)], by = c("patojen", "grup"))
  d[, gozlendi := !is.na(R) & !is.na(N) & N >= 1L & R >= 0L & R <= N]

  # Seriler: eğitim döneminde en az bir gözlemi olan ülke × grup; ilk yıl = ilk gözlemli eğitim yılı
  ilk <- d[gozlendi == TRUE & yil <= EGITIM_SON, .(ilk_yil = min(yil)), by = .(iso3, g)]
  ulkeler <- sort(unique(ilk$iso3))
  seri <- ilk[order(iso3, g)][, s := .I]
  seri[, i := match(iso3, ulkeler)]
  disarida <- d[gozlendi == TRUE, .N, by = .(iso3, g)][!seri, on = .(iso3, g)]   # yalnız 2015–2016'da gözlemi olan seriler

  # Hücre ızgarası: her seri için ilk yıldan 2016'ya kadar
  izgara <- seri[, .(yil = ilk_yil:DILIM_SON), by = .(s, iso3, g, i, ilk_yil)]
  izgara <- merge(izgara, d[, .(iso3, g, yil, N, R, gozlendi)], by = c("iso3", "g", "yil"), all.x = TRUE)
  izgara[is.na(gozlendi), gozlendi := FALSE]
  data.table::setorder(izgara, s, yil)

  # Stan verisi (temel_model_v5h.stan): yalnız eğitim yılları
  egit <- izgara[yil <= EGITIM_SON]
  T_s <- egit[, .N, by = s][order(s), N]
  ob <- egit[gozlendi == TRUE]
  ob_n <- ob[, .N, by = s][data.table::data.table(s = seri$s), on = "s"][is.na(N), N := 0L][order(s), N]
  stan_veri <- list(
    S = nrow(seri), G = 26L, I = length(ulkeler), g_of = seri$g, i_of = seri$i, T_s = T_s,
    K = nrow(ob), R = as.integer(ob$R), N = as.integer(ob$N),
    ob_bas = as.integer(c(1L, head(cumsum(ob_n), -1) + 1L)), ob_n = as.integer(ob_n),
    ob_t = as.integer(ob$yil - ob$ilk_yil + 1L), ob_g = as.integer(ob$g),
    theta_hat = log((ob$R + 0.5) / (ob$N - ob$R + 0.5)),
    theta_se = pmin(sqrt(1 / (ob$R + 0.5) + 1 / (ob$N - ob$R + 0.5)), 0.5),
    G_free = sum(!gruplar$bagli), free_idx = gruplar$free_idx,
    G_gn = sum(gruplar$gram_negatif), gn_idx = gruplar[gram_negatif == TRUE, free_idx])
  list(gruplar = gruplar, seri = seri, ulkeler = ulkeler, izgara = izgara, egit = egit, ob = ob,
       stan_veri = stan_veri, disarida = disarida, kesif = kesif,
       EGITIM_BAS = EGITIM_BAS, EGITIM_SON = EGITIM_SON, DILIM_SON = DILIM_SON)
}
