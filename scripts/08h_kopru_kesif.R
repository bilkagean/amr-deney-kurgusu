# scripts/08h_kopru_kesif.R
# Köprü analizleri (D-03 A; Ç-04, Ç-05, Ç-06) ve makale kestiricilerinin keşif verisinde sınanması (Ç-13).
# YALNIZ keşif grubu, ≤ 2016 (R/veri_kesif.R hazirla_kesif, K1 kapısı). Doğrulama verisine dokunmaz.
# Tanımlar: revizyon planı İP-2 ve Ek B; makale yöntemi R/kopru_makale_yontemi.R. Sonuçlar makalenin
# sayılarıyla karşılaştırılmaz (CLAUDE.md kural 2); karşılaştırma Ç-23'te, B bölümü bittikten sonra.
# Çıktı: output/08h_kopru/  (B04, B05, B06, B13 + SHA256SUMS)
# Uygulama seçimleri (S-12'de kayda girer):
#   - Süzgeç: 07b ile aynı kurgu (dondurulmuş sonsal, 200 çekiliş × 1000 parçacık, parçacık tohumu 20261218 + k), 2005–2016 bütün yıllar.
#   - Ç-06 bantları p_öng = logit⁻¹(E) ile: <5, 5–10, 10–20, 20–35, 35–50, 50–70, ≥70; dönemler 2005–2014, 2015–2016.
#   - Ç-05 tek sabitli aralık: N tür başına keşif 2011–2014 (iki uç bu aralıkta, 1–3 yıl) kestirilir, 2015→2016'da sınanır.
#   - Ç-04: dondurulmuş sonsaldan her 8. çekiliş (2.000 çekiliş); h = 1, 2, 3, 5; seri–yıllar keşif 2005–2016,
#     makale dahil etme ölçütleri (iki yılda N ≥ 30; %5 ≤ p0 < %70).
#   - Güven aralıkları: ülke kümesi bootstrap, 2.000 yineleme, tohum 20261223.
set.seed(20261223L)
suppressMessages({ library(data.table); library(digest); library(parallel); library(Rcpp) })
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
cik <- file.path(kok, "output", "08h_kopru"); dir.create(cik, showWarnings = FALSE, recursive = TRUE)
source(file.path(kok, "R", "veri_kesif.R")); source(file.path(kok, "R", "kopru_makale_yontemi.R"))
B <- 2000L; TOHUM <- 20261223L

v <- hazirla_kesif(kok)                                    # keşif, ≤ 2016; körlük kapısı içeride
ds_ <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))
stopifnot(identical(ds_$seri$iso3, v$seri$iso3), identical(ds_$seri$g, v$seri$g))
dr <- ds_$cekilisler; YIL <- v$EGITIM_BAS:v$DILIM_SON; S <- nrow(v$seri)
dt <- merge(v$izgara[gozlendi == TRUE, .(s, iso3, g, yil, N, R)], v$gruplar[, .(g, patojen, grup)], by = "g")
dt[, seri := as.character(s)]
stopifnot(max(dt$yil) <= 2016L)

# ---- Süzgeç (07b ile aynı) ------------------------------------------------------------------------
mat <- function(col) { m <- dcast(v$izgara, s ~ yil, value.var = col)[order(s)]; as.matrix(m[, -1]) }
Nm <- mat("N"); Rm <- mat("R"); Om <- mat("gozlendi") * 1L
Nm[is.na(Nm)] <- 1; Rm[is.na(Rm)] <- 0; Om[is.na(Om)] <- 0L
sourceCpp(file.path(kok, "R", "suzgec_iyi_model.cpp"))
gs <- v$seri$g; is_ <- v$seri$i
set.seed(20261218L); cek_id <- sort(sample(nrow(dr), 200))
tek <- function(k) {
  d <- setNames(as.numeric(dr[k, ]), colnames(dr)); cl <- function(nm, idx) unname(d[paste0(nm, "[", idx, "]")])
  dsr <- cl("delta_g", gs) + unname(d["s_u"]) * cl("u_raw", is_) + unname(d["s_v"]) * cl("v_raw", seq_len(S))
  suzgec_iyi_model(v$seri$ilk_yil - min(YIL), match(2015L, YIL) - 1L, Nm, Rm, Om,
                   cl("m_g", gs), cl("tau_g", gs), dsr, cl("sigma_eta", gs), cl("sigma_eps", gs), cl("nu", gs),
                   1000L, 20261218 + k)
}
sonuc <- mclapply(cek_id, tek, mc.cores = 4)
ort <- function(nm) Reduce(`+`, lapply(sonuc, `[[`, nm)) / length(sonuc)
E <- ort("top"); E2 <- ort("top2"); Fle <- ort("le"); Flt <- ort("lt")
h <- rbindlist(lapply(seq_along(YIL), function(j) data.table(s = v$seri$s, yil = YIL[j], E = E[, j],
  SD = sqrt(pmax(E2[, j] - E[, j]^2, 0)), Fle = Fle[, j], Flt = Flt[, j])))
h <- merge(h, dt, by = c("s", "yil"))
h <- merge(h, v$seri[, .(s, ilk_yil)], by = "s")[yil > ilk_yil]
h[, `:=`(y = log((R + 0.5) / (N - R + 0.5)))][, `:=`(z = (y - E) / SD, p_ong = plogis(E))]
n_sonsuz <- h[!is.finite(z) | !is.finite(log(p_ong * (1 - p_ong))), .N]   # SD = 0 ya da p_öng uçta: dışarıda, sayısı raporlanır
h <- h[is.finite(z) & is.finite(log(p_ong * (1 - p_ong)))]
h[, `:=`(z2 = z^2, kapsandi = Fle >= 0.025 & Flt < 0.975, donem = fifelse(yil <= 2014L, "2005-2014", "2015-2016"))]
h[, bant := cut(100 * p_ong, c(-Inf, 5, 10, 20, 35, 50, 70, Inf), right = FALSE,
                labels = c("<5", "5-10", "10-20", "20-35", "35-50", "50-70", ">=70"))]

# ---- Ç-06: düzeye göre kalibrasyon -----------------------------------------------------------------
b06 <- h[, .(hucre = .N, ort_z2 = mean(z2), medyan_z2 = median(z2), kapsama = mean(kapsandi)), by = .(donem, bant)][order(donem, bant)]
bs06 <- ulke_bootstrap(h[, .(iso3, seri, donem, bant, kapsandi)], function(x)
  x[CJ(donem = c("2005-2014", "2015-2016"), bant = levels(h$bant)), on = .(donem, bant), mean(kapsandi), by = .EACHI]$V1, B, TOHUM)
kom <- CJ(donem = c("2005-2014", "2015-2016"), bant = levels(h$bant))
kom[, `:=`(ga_alt = apply(bs06, 2, function(v) ga(v)[1]), ga_ust = apply(bs06, 2, function(v) ga(v)[2]))]
b06 <- merge(b06, kom, by = c("donem", "bant"), all.x = TRUE)
egim <- function(x) {                                       # grup içi eğim; tek grup kalırsa grup terimi düşer
  if (nrow(x) < 3L) return(NA_real_)
  f <- if (uniqueN(x$g) >= 2L) z2 ~ log(p_ong * (1 - p_ong)) + factor(g) else z2 ~ log(p_ong * (1 - p_ong))
  unname(coef(lm(f, data = x))[2])
}
for (dn in c("2005-2014", "2015-2016")) {
  hd <- h[donem == dn]; e0 <- egim(hd)
  eb <- ulke_bootstrap(hd[, .(iso3, seri, g, z2, p_ong)], function(x) egim(x), B, TOHUM)
  b06 <- rbind(b06, data.table(donem = dn, bant = "grup_ici_egim_dz2_dlnpq", hucre = nrow(hd), ort_z2 = e0,
                               medyan_z2 = NA_real_, kapsama = NA_real_, ga_alt = ga(eb)[1], ga_ust = ga(eb)[2]))
}
b06 <- rbind(b06, data.table(donem = "tum", bant = "disarida_sonsuz_z_hucre", hucre = n_sonsuz), fill = TRUE)
fwrite(b06, file.path(cik, "B06_duzeye_gore_kalibrasyon.csv"))

# ---- Ç-05: 2015 → 2016 iç doğrulama ------------------------------------------------------------------
x56 <- degisimler(dt, 1L, 2015L, 2016L)                    # makale dahil etme ölçütleri
x56 <- merge(x56, dt[yil == 2015, .(seri, y0 = log((R + 0.5) / (N - R + 0.5)), v0 = 1 / (R + 0.5) + 1 / (N - R + 0.5))], by = "seri")
x56 <- merge(x56, dt[yil == 2016, .(seri, y1 = log((R + 0.5) / (N - R + 0.5)), v1 = 1 / (R + 0.5) + 1 / (N - R + 0.5))], by = "seri")
x56 <- merge(x56, h[yil == 2016, .(seri, z_e1 = z, kap_e1 = kapsandi)], by = "seri", all.x = TRUE)
Nk <- N_moment(degisimler(dt, 1:3, 2011L, 2014L))
x56 <- tek_sabit_z(x56, Nk)
x56[, `:=`(z_b = (y1 - y0) / sqrt(v0 + v1))]
oz05 <- function(x) c(binom = mean(abs(x$z_b) <= 1.96), e1 = mean(x$kap_e1, na.rm = TRUE), tek = mean(abs(x$z) <= 1.96))
bs05 <- ulke_bootstrap(x56, oz05, B, TOHUM)
b05 <- data.table(altkume = "keşif 2015->2016, makale ölçütleri", aralik_turu = c("binom", "E1", "tek_sabit"),
                  n = c(nrow(x56), sum(!is.na(x56$kap_e1)), nrow(x56)), kapsama = oz05(x56),
                  ga_alt = apply(bs05, 2, function(v) ga(v)[1]), ga_ust = apply(bs05, 2, function(v) ga(v)[2]),
                  ort_z2 = c(mean(x56$z_b^2), mean(x56$z_e1^2, na.rm = TRUE), mean(x56$z^2)),
                  varyans_orani = c(sum((x56$y1 - x56$y0)^2) / sum(x56$v0 + x56$v1), NA_real_, NA_real_))
fwrite(b05, file.path(cik, "B05_ic_dogrulama_kapsama.csv"))

# ---- Ç-04: ima edilen N ------------------------------------------------------------------------------
x04 <- degisimler(dt, c(1L, 2L, 3L, 5L), 2005L, 2016L)
x04 <- merge(x04, unique(dt[, .(seri, g)]), by = "seri")
cid <- seq(8L, nrow(dr), by = 8L)
G <- nrow(v$gruplar)
pick <- function(k, nm) unname(dr[k, paste0(nm, "[", seq_len(G), "]")])
duzeyler <- c(list(tumu = list(duzey = "tumu", ad = "tumu", f = rep(TRUE, nrow(x04)))),
              lapply(sort(unique(x04$patojen)), function(o) list(duzey = "organizma", ad = o, f = x04$patojen == o)),
              lapply(sort(unique(x04$g)), function(gg) list(duzey = "grup", ad = paste(v$gruplar[g == gg, patojen], v$gruplar[g == gg, grup], sep = " | "), f = x04$g == gg)))
r04 <- rbindlist(mclapply(cid, function(k) {
  cek <- list(sigma_eta = pick(k, "sigma_eta"), sigma_eps = pick(k, "sigma_eps"), nu = pick(k, "nu"),
              delta = pick(k, "delta_g"), s_u = unname(dr[k, "s_u"]), s_v = unname(dr[k, "s_v"]))
  rbindlist(lapply(duzeyler, function(dz) rbindlist(lapply(c(1L, 2L, 3L, 5L), function(hh) {
    xx <- x04[dz$f & x04$h == hh]
    if (!nrow(xx)) return(NULL)
    data.table(duzey = dz$duzey, ad = dz$ad, h = hh, cek = k,
               N_E = ima_edilen_N(cek, xx, TRUE), N_H = ima_edilen_N(cek, xx, FALSE))
  }))))
}, mc.cores = 4))
b04 <- rbind(
  r04[, .(N_medyan = median(N_E, na.rm = TRUE), N_q025 = quantile(N_E, .025, na.rm = TRUE), N_q975 = quantile(N_E, .975, na.rm = TRUE), egilim_dahil = "E", cekilis_sayisi = .N), by = .(duzey, ad, h)],
  r04[, .(N_medyan = median(N_H, na.rm = TRUE), N_q025 = quantile(N_H, .025, na.rm = TRUE), N_q975 = quantile(N_H, .975, na.rm = TRUE), egilim_dahil = "H", cekilis_sayisi = .N), by = .(duzey, ad, h)])
fwrite(b04[order(duzey, ad, egilim_dahil, h)], file.path(cik, "B04_ima_edilen_N.csv"))

# ---- Ç-13: makale kestiricilerinin keşif ≤ 2016 sınaması ------------------------------------------------
x13 <- degisimler(dt, 1:3, 2005L, 2016L); Nt <- N_moment(x13, by = NULL); No <- N_moment(degisimler(dt, 1:3, 2011L, 2016L))
xb6 <- degisimler(dt, 1:6, 2011L, 2016L)
bg <- beta_ml(x13); bt <- beta_ml(x13, student_t = TRUE)
bh <- birlikte_hareket(dt, 2005L, 2016L)
ey <- egilim_sonraki_yon(dt, 2007:2011, 2016L)
b13 <- rbind(
  data.table(olcu = "N_moment_tumu_2005_2016_h1_3", deger = Nt$N, n = Nt$degisim),
  No[, .(olcu = paste0("N_moment_tur_2011_2016_h1_3: ", patojen), deger = N, n = degisim)],
  data.table(olcu = c("binom_kapsama_2011_2016_h1_6", "beta_gauss_2005_2016_h1_3", "beta_studentt_2005_2016_h1_3",
                      "studentt_nu", "birlikte_hareket_tur_ici", "birlikte_hareket_turler_arasi",
                      "egilim_2007_2011_sonraki_yon_2016_uyum", "egilim_taban_orani", "egilim_uyum_anlamsiz"),
             deger = c(binom_kapsama(xb6), bg$beta, bt$beta, bt$nu, bh$tur_ici, bh$turler_arasi, ey$uyum, ey$taban, ey$uyum_anlamsiz),
             n = c(nrow(xb6), nrow(x13), nrow(x13), nrow(x13), bh$n_tur_ici, bh$n_turler_arasi, ey$n_anlamli, ey$n_seri, ey$n_seri)))
b13[, durum := fifelse(is.finite(deger), "hesaplandi", "HESAPLANAMADI")]
fwrite(b13, file.path(cik, "B13_kopru_test.csv"))
sha_betik <- digest(file = file.path(kok, "R", "kopru_makale_yontemi.R"), algo = "sha256")
writeLines(c(paste("R/kopru_makale_yontemi.R", sha_betik), paste("scripts/08h_kopru_kesif.R", digest(file = file.path(kok, "scripts", "08h_kopru_kesif.R"), algo = "sha256"))),
           file.path(cik, "B13_betik_sha256.txt"))
fs <- list.files(cik, pattern = "^B", full.names = TRUE)
writeLines(paste(sapply(fs, digest, file = TRUE, algo = "sha256"), basename(fs)), file.path(cik, "SHA256SUMS_08h.txt"))
writeLines(capture.output(sessionInfo()), file.path(cik, "99_oturum_08h.txt"))
cat("08h tamam:", paste(basename(fs), collapse = ", "), "\n")
