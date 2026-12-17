# 09b_d10b_duyarlilik.R
# S-20: KEŞİFSEL DUYARLILIK (veri görüldükten sonra; doğrulayıcı kararları değiştirmez). 09_suzgec_z.R'nin kopyası; tek fark:
#   doğrulama serilerinin toplam eğilimi (δ_s + s_u·u + s_v·v) önselden değil, serinin kendi 2005–2016 verisinden
#   yaklaşık normal koşullu sonsal ile çekilir (aşağıda 'S-20'). 2017–2025 verisi kestirimde kullanılmaz.
#   Kullanım: aynı (KORLUK_ACILIS_ONAY=evet; ya da <sentetik_hucre.csv> <cikti_klasoru>).
# --- 09_suzgec_z.R başlığı (aynen) ---
# Ön kayıt Bölüm 14 adım 4: doğrulama verisinin açılması. Bütün seriler (keşif + doğrulama), 2005–2025, için
# bir adım ileri tahmin dağılımı, z ve %95 kapsama (Bölüm 5.2). Doğrulama grubunun ve 2017–2025'in direnç
# değerleri ilk kez bu betikte okunur.
#
# Ön kayıt kuralları (Bölüm 5.2; Ö-3A, Ö-4A):
#   - Parametreler keşif grubunun 2005–2014 sonsalından (output/07_temel_model/dondurulmus_sonsal.rds) alınır,
#     değişmez. Her serinin düzeyi (mu) kendi gözlemleriyle süzülür (genişleyen pencere).
#   - 200 sonsal çekiliş × 1000 parçacık; çekilişlerin karışımı.
#   - ỹ = ampirik logit(R~), R~ ~ Binom(N_t, logit⁻¹ θ); z = (y − E[ỹ]) / SD[ỹ], y = log((R + 0,5)/(N − R + 0,5)).
#   - %95 tahmin aralığı: ỹ'nin %2,5 ve %97,5 nicelikleri; kesikli tanım (A5, U-10; 07b ile aynı):
#     kapsandı <=> F(y) >= 0,025 ve F(y−) < 0,975.
#   - D-10 B (U-10): eğitimde bulunmayan serilerin (doğrulama serileri ve eğitimde gözlemi olmayan keşif serileri)
#     eğilim sapmaları u_i, v_s her çekilişte önselden (s_u, s_v o çekilişin değerleri) çekilir; eğitimde bulunan
#     keşif serileri kendi sonsal u_raw, v_raw değerlerini kullanır. Süzgeçte yalnız düzey süzülür.
#   - Süzgeç kodu: R/suzgec_yola.cpp (Run 4 ile aynı; -O3 -ffp-contract=off). Tohum karması: stan_id = 0,
#     dal_idx = 0 (benzetimdeki 1..200 / 1..48 kimlikleriyle çakışmaz), d_idx = çekiliş sırası 1..200.
#   - Lihtenştayn bölme dışı (3.4); Birleşik Krallık'ın z'leri hesaplanır, kullanım kuralı (yalnız 2017–2019)
#     sonraki betiklerdedir.
#
# Kullanım:
#   KORLUK_ACILIS_ONAY=evet Rscript scripts/09_suzgec_z.R             # gerçek veri (kullanıcının açık onayıyla)
#   Rscript scripts/09_suzgec_z.R <sentetik_hucre.csv> <cikti_klasoru>  # kuru koşu (atlas_hucre.csv biçiminde)
# Gerçek veri yolu ancak ortam değişkeni KORLUK_ACILIS_ONAY=evet ise açılır (K1; ön kayıt Bölüm 14, N-08 A).

set.seed(20261219)
suppressMessages({ library(data.table); library(digest); library(parallel); library(Rcpp) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
SENTETIK <- length(arg) >= 1L && nzchar(arg[1])

sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
  cat("SHA-256 tamam:", basename(liste), "\n")
}
sha_kontrol(file.path(kok, "output", "07_temel_model", "SHA256SUMS_07.txt"), file.path(kok, "output", "07_temel_model"))
sha_kontrol(file.path(kok, "output", "03_bolme", "SHA256SUMS_bolme.txt"), file.path(kok, "output", "03_bolme"))

if (SENTETIK) {
  hucre_yol <- normalizePath(arg[1])
  cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "09b_d10b_sentetik")
  cat("KURU KOŞU (sentetik):", hucre_yol, "\n")
} else {
  if (!identical(Sys.getenv("KORLUK_ACILIS_ONAY"), "evet"))
    stop("Körlük açılışı için KORLUK_ACILIS_ONAY=evet gerekli (kullanıcının o anki açık onayı; N-08 A).")
  sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
  sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"), file.path(kok, "data", "derived"))
  hucre_yol <- file.path(kok, "data", "derived", "atlas_hucre.csv")
  cik <- file.path(kok, "output", "09b_d10b_duyarlilik")
}
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

YIL_BAS <- 2005L; YIL_SON <- 2025L; YIL <- YIL_BAS:YIL_SON
D <- 200L; P <- 1000L
if (SENTETIK) {                                            # yalnız kuru koşuda küçültülebilir
  D <- as.integer(Sys.getenv("H09_D", "200")); P <- as.integer(Sys.getenv("H09_P", "1000"))
}

# ---- Veri ------------------------------------------------------------------------------------
ds_ <- readRDS(file.path(kok, "output", "07_temel_model", "dondurulmus_sonsal.rds"))
dr <- ds_$cekilisler; gruplar <- ds_$gruplar
bolme <- fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"), encoding = "UTF-8")[yari %in% c("kesif", "dogrulama"), .(iso3, yari)]
stopifnot(nrow(bolme) == 30L)
d <- fread(hucre_yol, select = c("iso3", "yil", "patojen", "grup", "N", "R"))[iso3 %in% bolme$iso3 & yil %between% c(YIL_BAS, YIL_SON)]
d <- merge(d, gruplar[, .(patojen, grup, g)], by = c("patojen", "grup"))
d[, gozlendi := !is.na(R) & !is.na(N) & N >= 1L & R >= 0L & R <= N]

ilk <- d[gozlendi == TRUE, .(ilk_yil = min(yil)), by = .(iso3, g)]
seri <- merge(ilk, bolme, by = "iso3")[order(iso3, g)][, s := .I]
S <- nrow(seri)
# Eğitimde bulunan seriler (dondurulmuş sonsaldaki sıra) ve ülkeler
seri[, s_egitim := ds_$seri[seri, on = .(iso3, g), x.s]]
seri[, i_egitim := match(iso3, ds_$ulkeler)]
ulkeler <- sort(unique(seri$iso3)); seri[, i := match(iso3, ulkeler)]
stopifnot(all(is.na(seri$s_egitim) | seri$yari == "kesif"))
yaz_g("Seri: %d (keşif %d, doğrulama %d); eğitimde bulunan %d", S, seri[yari == "kesif", .N], seri[yari == "dogrulama", .N],
      seri[!is.na(s_egitim), .N])

izgara <- CJ(s = seri$s, yil = YIL)
izgara <- merge(izgara, seri[, .(s, iso3, g)], by = "s")
izgara <- merge(izgara, d[, .(iso3, g, yil, N, R, gozlendi)], by = c("iso3", "g", "yil"), all.x = TRUE)
izgara[is.na(gozlendi), gozlendi := FALSE]
mat <- function(col, dolgu) {
  m <- as.matrix(dcast(izgara, s ~ yil, value.var = col)[order(s)][, -1])
  m[is.na(m)] <- dolgu; storage.mode(m) <- "integer"; m
}
Nm <- mat("N", 1L); Rm <- mat("R", 0L); Om <- mat("gozlendi", 0L)
Nm[Om == 0L] <- 1L; Rm[Om == 0L] <- 0L
stopifnot(ncol(Nm) == length(YIL))

# ---- Süzgeç ----------------------------------------------------------------------------------
Sys.setenv(PKG_CXXFLAGS = "-O3 -ffp-contract=off")
sourceCpp(file.path(kok, "R", "suzgec_yola.cpp"))
cek_id <- sort(sample(nrow(dr), D))
gs <- seri$g
egitimde <- !is.na(seri$s_egitim)
tek <- function(k) {
  dd <- setNames(as.numeric(dr[cek_id[k], ]), colnames(dr))
  cl <- function(nm, idx) unname(dd[paste0(nm, "[", idx, "]")])
  set.seed(90000000L + k)                                  # D-10 B önsel çekilişleri, çekiliş başına sabit tohum
  u_yeni <- rnorm(length(ulkeler)); v_yeni <- rnorm(S)
  u <- u_yeni[seri$i]; v <- v_yeni
  ke <- egitimde & !is.na(seri$i_egitim)
  u[ke] <- cl("u_raw", seri$i_egitim[ke]); v[ke] <- cl("v_raw", seri$s_egitim[ke])
  dsr <- cl("delta_g", gs) + unname(dd["s_u"]) * u + unname(dd["s_v"]) * v
  # ---- S-20: doğrulama serileri için eğilimin yaklaşık normal koşullu sonsalı (yalnız ≤ 2016 verisi) ----
  dg <- cl("delta_g", gs); tau2 <- unname(dd["s_u"])^2 + unname(dd["s_v"])^2
  se <- cl("sigma_eta", gs); sp <- cl("sigma_eps", gs); nu_ <- cl("nu", gs)
  vep <- sp^2 * ifelse(nu_ > 2, nu_ / (nu_ - 2), 1)                      # θ'nın μ'dan sapma varyansı (Student-t)
  set.seed(91000000L + k); zz <- rnorm(S)
  for (s_ in which(seri$yari == "dogrulama")) {
    j <- which(Om[s_, ] == 1L & YIL <= 2016L)
    if (length(j) < 2L) next
    j1 <- min(j); j2 <- max(j); dt <- YIL[j2] - YIL[j1]; if (dt < 2L) next
    yv <- function(jj) log((Rm[s_, jj] + 0.5) / (Nm[s_, jj] - Rm[s_, jj] + 0.5))
    vv <- function(jj) 1 / (Rm[s_, jj] + 0.5) + 1 / (Nm[s_, jj] - Rm[s_, jj] + 0.5)
    dhat <- (yv(j2) - yv(j1)) / dt
    V <- (dt * se[s_]^2 + vv(j1) + vv(j2) + 2 * vep[s_]) / dt^2
    pv <- 1 / (1 / tau2 + 1 / V); pm <- pv * (dg[s_] / tau2 + dhat / V)
    dsr[s_] <- pm + sqrt(pv) * zz[s_]
  }
  suzgec_yola_dilim(seq_len(S) - 1L, seri$ilk_yil - YIL_BAS, 0L, length(YIL) - 1L, 1L,
                    Nm, Rm, Om, cl("m_g", gs), cl("tau_g", gs), dsr,
                    cl("sigma_eta", gs), cl("sigma_eps", gs), cl("nu", gs),
                    matrix(0, S, P), P, 0L, 0L, as.integer(k))
}
t0 <- Sys.time()
sonuc <- mclapply(seq_len(D), tek, mc.cores = max(1L, detectCores() - 1L))
hata <- vapply(sonuc, inherits, logical(1), "try-error")
if (any(hata)) stop("Süzgeç hatası: ", sum(hata), " çekiliş")
yaz_g("Süzgeç: %d çekiliş × %d parçacık, %d seri × %d yıl, %.0f sn", D, P, S, length(YIL),
      as.numeric(difftime(Sys.time(), t0, units = "secs")))
ort <- function(nm) Reduce(`+`, lapply(sonuc, `[[`, nm)) / D
E <- ort("top"); E2 <- ort("top2"); Fle <- ort("le"); Flt <- ort("lt")

# ---- Hücre düzeyi ----------------------------------------------------------------------------
h <- rbindlist(lapply(seq_along(YIL), function(j) data.table(
  s = seri$s, yil = YIL[j], E = E[, j], SD = sqrt(pmax(E2[, j] - E[, j]^2, 0)), Fle = Fle[, j], Flt = Flt[, j])))
h <- merge(h, izgara[gozlendi == TRUE, .(s, yil, iso3, g, N, R)], by = c("s", "yil"))
h <- merge(h, seri[, .(s, yari, ilk_yil)], by = "s")
h <- h[yil > ilk_yil]                                     # bir adım ileri tahmin: en az bir önceki gözlem gerekli
h[, y := log((R + 0.5) / (N - R + 0.5))]
h[, z := (y - E) / SD]
h[, z2 := z^2]
h[, kapsandi := Fle >= 0.025 & Flt < 0.975]
h[, donem := fcase(yil <= 2014L, "egitim", yil <= 2016L, "ic_dilim", default = "test")]
h <- merge(h, gruplar[, .(g, patojen, grup)], by = "g")
setcolorder(h, c("iso3", "yari", "patojen", "grup", "g", "s", "yil", "donem", "N", "R", "y", "E", "SD", "z", "z2", "Fle", "Flt", "kapsandi"))
h <- h[order(iso3, g, yil)]
fwrite(h, file.path(cik, "01_z_hucre.csv"))

oz <- h[, .(hucre = .N, z2_ort = mean(z2), kapsama = mean(kapsandi), z_ort = mean(z)), by = .(yari, donem)][order(yari, donem)]
fwrite(oz, file.path(cik, "02_ozet_yari_donem.csv"))
oz_y <- h[yari == "dogrulama", .(hucre = .N, z2_ort = mean(z2), kapsama = mean(kapsandi)), by = yil][order(yil)]
fwrite(oz_y, file.path(cik, "03_dogrulama_yil.csv"))
for (r in seq_len(nrow(oz))) yaz_g("%s / %s: %d hücre, ort. z² = %.3f, kapsama = %.3f", oz$yari[r], oz$donem[r], oz$hucre[r], oz$z2_ort[r], oz$kapsama[r])
if (any(!is.finite(h$z))) yaz_g("UYARI: %d hücrede z sonlu değil (SD = 0)", sum(!is.finite(h$z)))

writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/09b_d10b_duyarlilik.R (S-20, keşifsel; 09 ile aynı çekilişler)  Tarih: %s  Veri: %s", format(Sys.time(), "%Y-%m-%d %H:%M"),
                     if (SENTETIK) paste("SENTETİK", hucre_yol) else "gerçek (data/derived/atlas_hucre.csv)"),
             "Tohum: 20261219 (çekiliş seçimi); D-10 B önselleri: 90000000 + çekiliş; süzgeç: splitmix64 karması (stan_id 0, dal_idx 0, d_idx 1..200)",
             sprintf("Derleme bayrağı: %s", Sys.getenv("PKG_CXXFLAGS")),
             capture.output(sessionInfo())), file.path(cik, "99_oturum_09.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_09.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_09.txt"))
