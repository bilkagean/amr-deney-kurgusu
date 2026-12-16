# 18_kesifsel_tahmin.R
# Ön kayıt Bölüm 16: keşifsel 2026 ve 2027 tahmini. Hiçbir teste, aileye ya da karara girmez. Bütün doğrulayıcı
# sonuçlar (11–17) raporlandıktan SONRA çalıştırılır. Çıktı: output/18_kesifsel_tahmin/.
#
# Model seçimi (Bölüm 16, önceden yazılı): H_A reddedilmediyse dondurulmuş temel model (parametreler değişmez;
#   düzeyler 2025'e kadar süzülür). H_A reddedildiyse aynı yapı bütün ülkelerin 2015–2025 verisiyle yeniden kestirilir.
#   BU SÜRÜM YALNIZ BİRİNCİ YOLU UYGULAR; H_A reddedildiyse betik durur (yeniden kestirim ayrı adım, Stan).
# Seriler: bütün ülkeler (Birleşik Krallık ve Lihtenştayn hariç) × grup; 2025 son gözlem yılı.
# Tahmin: 200 sonsal çekiliş × 1000 parçacıklı süzgecin 2025 sonu düzey parçacıklarından (R/suzgec_yola.cpp, mu çıktısı)
#   1 ve 2 adım ileri: μ_t = μ_{t−1} + δ_s + σ_η ε; θ_t = μ_t + σ_ε · t(ν); gerçek oran = logit⁻¹ θ;
#   raporlanacak oran = R~/N, R~ ~ Binom(N_2025, logit⁻¹ θ). D-10 B önsel çekilişleri 09 ile aynı tohumla.
# İşlemsel ayrıntılar (ön kayıtta tanımlanmamış; raporda yazılır):
#   - 2025 referansı: gerçek oran için 2025 düzeyinin süzülmüş parçacıkları üzerinden θ_2025 = μ_2025 + σ_ε · t(ν)
#     (aynı parçacık), raporlanacak oran için gözlenen R_2025 / N_2025.
#   - Çekiliş başına 50 parçacık alt örneklenir (200 × 50 = 10 000 örnek / seri).
# Çıktılar: seri başına 2026–2027 medyan ve %95 aralık, 2025'e göre fark (yüzde puanı) ve odds oranı, artış olasılığı;
#   grup başına Avrupa özeti (2025 N ağırlıklı ve ülke eşit ağırlıklı); yorum kuralı ≥ 0,90 artacak / ≤ 0,10 azalacak.
# Çıktılar üretildikleri gün SHA-256 ile saklanır (sonradan değerlendirme için).
#
# Kullanım: KORLUK_ACILIS_ONAY=evet Rscript scripts/18_kesifsel_tahmin.R   |   Rscript scripts/18_kesifsel_tahmin.R <sentetik_hucre.csv> <cikti> <ha_karar_dosyasi>

set.seed(20261226)
suppressMessages({ library(data.table); library(digest); library(parallel); library(Rcpp) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
SENTETIK <- length(arg) >= 1L && nzchar(arg[1])
if (SENTETIK) {
  hucre_yol <- normalizePath(arg[1]); cik <- arg[2]; ha_yol <- arg[3]
  D <- as.integer(Sys.getenv("H09_D", "200")); P <- as.integer(Sys.getenv("H09_P", "1000"))
} else {
  if (!identical(Sys.getenv("KORLUK_ACILIS_ONAY"), "evet")) stop("KORLUK_ACILIS_ONAY=evet gerekli")
  hucre_yol <- file.path(kok, "data", "derived", "atlas_hucre.csv"); cik <- file.path(kok, "output", "18_kesifsel_tahmin")
  ha_yol <- file.path(kok, "output", "11_bozulma", "01_chow_birincil.csv"); D <- 200L; P <- 1000L
}
ha <- fread(ha_yol)
if (any(ha$bozuldu_T)) stop("H_A reddedildi: Bölüm 16'ya göre model 2015–2025 verisiyle yeniden kestirilmeli (bu sürümde yok). Kullanıcıya sorulacak.")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

ds_ <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds")); dr <- ds_$cekilisler; gruplar <- ds_$gruplar
bolme <- fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"), encoding = "UTF-8")[yari %in% c("kesif", "dogrulama") & iso3 != "GBR", .(iso3, yari)]
YIL <- 2005:2025
d <- fread(hucre_yol, select = c("iso3", "yil", "patojen", "grup", "N", "R"))[iso3 %in% bolme$iso3 & yil %in% YIL]
d <- merge(d, gruplar[, .(patojen, grup, g)], by = c("patojen", "grup"))
d[, gozlendi := !is.na(R) & !is.na(N) & N >= 1L & R >= 0L & R <= N]
ilk <- d[gozlendi == TRUE, .(ilk_yil = min(yil)), by = .(iso3, g)]
son <- d[gozlendi == TRUE & yil == 2025L, .(iso3, g, N25 = N, R25 = R)]
seri <- merge(merge(ilk, bolme, by = "iso3"), son, by = c("iso3", "g"))[order(iso3, g)][, s := .I]   # 2025'te gözlemi olan seriler
S <- nrow(seri)
seri[, s_egitim := ds_$seri[seri, on = .(iso3, g), x.s]][, i_egitim := match(iso3, ds_$ulkeler)]
ulkeler <- sort(unique(seri$iso3)); seri[, i := match(iso3, ulkeler)]
iz <- merge(CJ(s = seri$s, yil = YIL), seri[, .(s, iso3, g)], by = "s")
iz <- merge(iz, d[, .(iso3, g, yil, N, R, gozlendi)], by = c("iso3", "g", "yil"), all.x = TRUE)[is.na(gozlendi), gozlendi := FALSE]
mat <- function(col, dolgu) { m <- as.matrix(dcast(iz, s ~ yil, value.var = col)[order(s)][, -1]); m[is.na(m)] <- dolgu; storage.mode(m) <- "integer"; m }
Nm <- mat("N", 1L); Rm <- mat("R", 0L); Om <- mat("gozlendi", 0L); Nm[Om == 0L] <- 1L; Rm[Om == 0L] <- 0L

Sys.setenv(PKG_CXXFLAGS = "-O3 -ffp-contract=off"); sourceCpp(file.path(kok, "R", "suzgec_yola.cpp"))
cek_id <- sort(sample(nrow(dr), D)); gs <- seri$g; egitimde <- !is.na(seri$s_egitim)
K_ALT <- min(50L, P)
tek <- function(k) {
  dd <- setNames(as.numeric(dr[cek_id[k], ]), colnames(dr)); cl <- function(nm, idx) unname(dd[paste0(nm, "[", idx, "]")])
  set.seed(90000000L + k); u <- rnorm(length(ulkeler))[seri$i]; v <- rnorm(S)
  ke <- egitimde & !is.na(seri$i_egitim); u[ke] <- cl("u_raw", seri$i_egitim[ke]); v[ke] <- cl("v_raw", seri$s_egitim[ke])
  dsr <- cl("delta_g", gs) + unname(dd["s_u"]) * u + unname(dd["s_v"]) * v
  se <- cl("sigma_eta", gs); sp <- cl("sigma_eps", gs); nu <- cl("nu", gs)
  f <- suzgec_yola_dilim(seq_len(S) - 1L, seri$ilk_yil - 2005L, 0L, length(YIL) - 1L, length(YIL) - 1L,
                         Nm, Rm, Om, cl("m_g", gs), cl("tau_g", gs), dsr, se, sp, nu, matrix(0, S, P), P, 0L, 0L, as.integer(k))
  set.seed(91000000L + k)
  mu <- f$mu[, sample(P, K_ALT), drop = FALSE]
  tt <- function() matrix(rt(S * K_ALT, rep(nu, K_ALT)), S) * sp
  th25 <- mu + tt()
  mu26 <- mu + dsr + se * matrix(rnorm(S * K_ALT), S); th26 <- mu26 + tt()
  mu27 <- mu26 + dsr + se * matrix(rnorm(S * K_ALT), S); th27 <- mu27 + tt()
  rr <- function(th) matrix(rbinom(S * K_ALT, rep(seri$N25, K_ALT), plogis(th)), S) / seri$N25
  list(p25 = plogis(th25), p26 = plogis(th26), p27 = plogis(th27), r26 = rr(th26), r27 = rr(th27))
}
t0 <- Sys.time(); sn <- mclapply(seq_len(D), tek, mc.cores = max(1L, detectCores() - 1L))
yaz_g("Süzgeç + tahmin: %d çekiliş × %d parçacık (%d alt örnek), %d seri, %.0f sn", D, P, K_ALT, S, as.numeric(difftime(Sys.time(), t0, units = "secs")))
birles <- function(nm) do.call(cbind, lapply(sn, `[[`, nm))
p25 <- birles("p25"); p26 <- birles("p26"); p27 <- birles("p27"); r26 <- birles("r26"); r27 <- birles("r27")
q <- function(m, a) apply(m, 1, quantile, a)
lo <- function(x) log(x / (1 - x))
gozlenen25 <- seri$R25 / seri$N25
out <- data.table(seri[, .(iso3, yari, g, N25, R25)],
  gercek_2026_med = q(p26, .5), gercek_2026_l = q(p26, .025), gercek_2026_u = q(p26, .975),
  gercek_2027_med = q(p27, .5), gercek_2027_l = q(p27, .025), gercek_2027_u = q(p27, .975),
  rapor_2026_med = q(r26, .5), rapor_2026_l = q(r26, .025), rapor_2026_u = q(r26, .975),
  rapor_2027_med = q(r27, .5), rapor_2027_l = q(r27, .025), rapor_2027_u = q(r27, .975),
  fark27_ypuan_med = 100 * q(p27 - p25, .5), fark27_ypuan_l = 100 * q(p27 - p25, .025), fark27_ypuan_u = 100 * q(p27 - p25, .975),
  or27_med = exp(q(lo(p27) - lo(p25), .5)), or27_l = exp(q(lo(p27) - lo(p25), .025)), or27_u = exp(q(lo(p27) - lo(p25), .975)),
  artis_olasiligi = rowMeans(p27 > p25), gozlenen_2025 = gozlenen25)
out[, yorum := fcase(artis_olasiligi >= 0.90, "artacak", artis_olasiligi <= 0.10, "azalacak", default = "belirsiz")]
out <- merge(out, gruplar[, .(g, patojen, grup)], by = "g")
fwrite(out[order(patojen, grup, iso3)], file.path(cik, "01_seri_tahminleri.csv"))
# Grup başına Avrupa özeti
grp <- rbindlist(lapply(sort(unique(seri$g)), function(gg) {
  ix <- which(seri$g == gg); w <- seri$N25[ix] / sum(seri$N25[ix])
  a25i <- colSums(p25[ix, , drop = FALSE] * w); a27i <- colSums(p27[ix, , drop = FALSE] * w)
  a25e <- colMeans(p25[ix, , drop = FALSE]); a27e <- colMeans(p27[ix, , drop = FALSE])
  data.table(g = gg, n_ulke = length(ix),
    izolat_agirlikli_2027_med = median(a27i), izolat_agirlikli_2027_l = quantile(a27i, .025), izolat_agirlikli_2027_u = quantile(a27i, .975),
    izolat_agirlikli_artis_olasiligi = mean(a27i > a25i),
    ulke_esit_2027_med = median(a27e), ulke_esit_2027_l = quantile(a27e, .025), ulke_esit_2027_u = quantile(a27e, .975),
    ulke_esit_artis_olasiligi = mean(a27e > a25e),
    artan = sum(out[g == gg, yorum == "artacak"]), azalan = sum(out[g == gg, yorum == "azalacak"]), belirsiz = sum(out[g == gg, yorum == "belirsiz"]))
}))
grp <- merge(grp, gruplar[, .(g, patojen, grup)], by = "g")[order(-izolat_agirlikli_artis_olasiligi)]
fwrite(grp, file.path(cik, "02_grup_avrupa_ozeti.csv"))
yaz_g("Seri: %d; artacak %d, azalacak %d, belirsiz %d", S, out[yorum == "artacak", .N], out[yorum == "azalacak", .N], out[yorum == "belirsiz", .N])
yaz_g("Sınırlılık: model yalnız geçmişteki değişkenliği taşır; 2026–2027'de gelebilecek yeni standart ya da laboratuvar ağı değişikliğini bilemez.")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/18_kesifsel_tahmin.R  Tarih: %s  Veri: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), if (SENTETIK) paste("SENTETİK", hucre_yol) else "gerçek"),
             "Tohum: 20261226 (çekiliş seçimi); D-10 B: 90000000 + k; tahmin: 91000000 + k", capture.output(sessionInfo())), file.path(cik, "99_oturum_18.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_18.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar), file.path(cik, "SHA256SUMS_18.txt"))
