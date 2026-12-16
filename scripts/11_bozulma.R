# 11_bozulma.R
# H_A · Bozulma (ön kayıt Bölüm 6; ön koşul, sabit sıra). Girdi: 09_suzgec_z.R çıktısı. Çıktı: output/11_bozulma/.
#
# Birincil (K7; Ö-6A): doğrulama grubu, Acinetobacter'siz (3.4), 2015–2025. T ∈ {2019, 2020} için panel Chow
#   öngörü testi: z²_st = α_s + β_T · 1[t ≥ T] + hata. Ülke kümeli CR2 + Satterthwaite (Woodbury ve clubSandwich
#   birlikte, N-22 A); β_T > 0 tek yönlü; iki T arasında Holm.
# "Bozuldu" kararı: en az bir T'de Holm sonrası p < 0,05 VE o yıldan sonra %95 kapsama < %93.
# Zamanlama tablosu (Bölüm 6) için ek: her aday başlangıç yılı T = 2016..2024 için aynı Chow katsayısı (betimsel)
#   ve 2017 v7.0 florokinolon kuralı: dört florokinolon grubu çıkarılınca T = 2017 etkisi (betimsel).
# Sabit sıra: H1 ve H2'nin "modeli bozdu" yorumu ancak H_A reddedilirse yapılır; testleri H_A'dan bağımsız koşar.
# İkinciller (Bölüm 6; kullanıcı kararı 17.12.2026: doğrulayıcı hipotezlerin ikincilleri yazılır). İşlemsel ayrıntılar
#   ön kayıtta tanımlanmamıştır; burada sabitlenir ve raporda yazılır:
#   - sup-Wald: T = 2016..2024 için Chow t'sinin karesinin en büyüğü (yıl veriden). p: ülke kümesi bootstrap'ı, sıfır
#     hipotezi altında (z²'den yıl ortalamaları çıkarılıp genel ortalama eklenir; kırılma yok), B = 999, Woodbury CR2.
#   - Giacomini–Rossi dalgalanma testi: kayıp farkı L = (y − E[ỹ])² − (y − y_{t−1})² (naif: önceki yılın ampirik logiti),
#     yıl ortalamaları; pencere m = 3 yıl, μ = m / P; istatistik = √m · kayan ortalama / SS(yıl ortalamaları);
#     iki yönlü %5 kritik değer GR (2010) Tablo 1'den μ'ya en yakın satır.
#   - CUSUM: yıllara göre birikimli Σ(z² − 1) ve %95 bandı (±1,96 · SS · √n); grafik (png).
#   - Christoffersen: test yıllarında ardışık yıl geçişleri; p yıl düzeyinde küme bootstrap'ı (yıllar yeniden örneklenir), B = 9 999.
#   - Varyans bileşeni LRT: z² ~ (1 | seri) ile z² ~ (1 | seri) + (1 | yıl) karşılaştırması (glmmTMB, Gauss),
#     50:50 χ² karışımı (yıl düzeyi ortak sapma = bozulma işareti).
# Bu sürümde UYGULANMAYAN: yedek karma modelin (5.4; beta-binom GLMM) z'leriyle bozulma testi — yedek model kurulmadığı
#   (temel model "iyi model" kuralını geçti) için z'leri yok; ayrı model kestirimi gerektirir.
#
# Kullanım: Rscript scripts/11_bozulma.R [z_dosyasi] [cikti_klasoru]

set.seed(20261222)
suppressMessages({ library(data.table); library(digest); library(fixest); library(clubSandwich) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
z_yol <- if (length(arg) >= 1L && nzchar(arg[1])) arg[1] else file.path(kok, "output", "09_suzgec_z", "01_z_hucre.csv")
cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "11_bozulma")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_kontrol(file.path(kok, "data", "external", "turetilmis", "SHA256SUMS_turetilmis.txt"), file.path(kok, "data", "external", "turetilmis"))
z_sha <- file.path(dirname(z_yol), "SHA256SUMS_09.txt"); if (file.exists(z_sha)) sha_kontrol(z_sha, dirname(z_yol))
source(file.path(kok, "R", "cr2_yardimci.R")); source(file.path(kok, "R", "analiz_ortak.R"))
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

ha <- analiz_paneli(kok, z_yol)[yari == "dogrulama" & yil %between% c(2015L, 2025L) & bagli == FALSE]
chow <- function(x, T_) {
  x <- copy(x); x[, post := as.integer(yil >= T_)]
  r <- ha_cr2_kesin(x, "post", yontem = "ikisi")
  data.table(T = T_, est = r$est, se = r$se, df = r$df, t = r$t, p_tek = r$p_tek, n_obs = r$n_obs,
             kapsama_sonra = mean(x[yil >= T_, kapsar95]), kapsama_once = mean(x[yil < T_, kapsar95]),
             cr2_goreli_fark = if (is.null(r$uyum)) NA_real_ else max(unlist(r$uyum)))
}
bir <- rbind(chow(ha, 2019L), chow(ha, 2020L))
p <- bir$p_tek; o <- order(p); bir[, p_holm := NA_real_]
bir$p_holm[o] <- pmin(1, cummax(p[o] * c(2, 1)))
bir[, bozuldu_T := p_holm < 0.05 & kapsama_sonra < 0.93]
fwrite(bir, file.path(cik, "01_chow_birincil.csv"))
karar <- any(bir$bozuldu_T)
for (r in seq_len(nrow(bir))) yaz_g("T = %d: β = %.3f (SE %.3f), p = %.4g, Holm p = %.4g, kapsama (≥T) = %.3f -> %s",
  bir$T[r], bir$est[r], bir$se[r], bir$p_tek[r], bir$p_holm[r], bir$kapsama_sonra[r], if (bir$bozuldu_T[r]) "bozuldu" else "bozulmadı")
yaz_g("H_A KARARI: %s", if (karar) "BOZULMA VAR (H_A reddedildi)" else "bozulma gösterilemedi (H_A reddedilmedi)")

# Zamanlama tablosu için betimsel: her aday T
zam <- rbindlist(lapply(2016:2024, function(T_) chow(ha, T_)))
fwrite(zam, file.path(cik, "02_zamanlama_betimsel.csv"))
# 2017 v7.0 florokinolon kuralı (4.4A): dört florokinolon grubu çıkarılınca T = 2017
fq <- rbind(cbind(kume = "tum_gruplar", chow(ha, 2017L)),
            cbind(kume = "florokinolon_haric", chow(ha[grup != "Fluoroquinolones"], 2017L)))
fwrite(fq, file.path(cik, "03_florokinolon_2017.csv"))
yil_oz <- ha[, .(hucre = .N, z2_ort = mean(z2), kapsama = mean(kapsar95)), by = yil][order(yil)]
fwrite(yil_oz, file.path(cik, "04_yil_ozeti.csv"))

yaz_g("CR2 Woodbury–clubSandwich en büyük göreli fark: %.2e", max(c(bir$cr2_goreli_fark, zam$cr2_goreli_fark), na.rm = TRUE))
# ---- İkinciller ------------------------------------------------------------------------------------
suppressMessages({ library(parallel); library(glmmTMB) })
# sup-Wald + küme bootstrap p
sup_w <- function(x) max(vapply(2016:2024, function(T_) { y <- copy(x); y[, post := as.integer(yil >= T_)]
  tryCatch(ha_cr2_kesin(y, "post", yontem = "woodbury")$t^2, error = function(e) NA_real_) }, numeric(1)), na.rm = TRUE)
w_gozlenen <- sup_w(ha)
h0 <- copy(ha)[, z2 := z2 - mean(z2), by = yil][, z2 := z2 + mean(ha$z2)]   # sıfır hipotezi: yıl düzeyi ortak kayma yok
ulk <- unique(h0$iso3)
bs1 <- function(b) { set.seed(20261222L + b); u <- sample(ulk, replace = TRUE)
  y <- rbindlist(lapply(seq_along(u), function(j) h0[iso3 == u[j]][, `:=`(iso3 = paste0(iso3, "_", j), seri_id = paste0(seri_id, "_", j))]))
  sup_w(y) }
B_sw <- 999L
w_bs <- unlist(mclapply(seq_len(B_sw), bs1, mc.cores = max(1L, detectCores() - 1L)))
supw <- data.table(sup_wald = w_gozlenen, yil_en_buyuk = zam[which.max(t^2), T], p_bootstrap = (1 + sum(w_bs >= w_gozlenen, na.rm = TRUE)) / (1 + sum(!is.na(w_bs))), B = B_sw)
fwrite(supw, file.path(cik, "05_sup_wald.csv"))
yaz_g("sup-Wald = %.2f (en büyük T = %d), bootstrap p = %.4f", supw$sup_wald, supw$yil_en_buyuk, supw$p_bootstrap)
# Giacomini–Rossi
gz <- analiz_paneli(kok, z_yol)[yari == "dogrulama" & bagli == FALSE][order(seri_id, yil)]
gz[, naif := shift(y), by = seri_id][, onceki := shift(yil), by = seri_id]
gz <- gz[yil %between% c(2015L, 2025L) & !is.na(naif) & onceki == yil - 1L]
gz[, L := (y - E)^2 - (y - naif)^2]
ly <- gz[, .(L = mean(L)), by = yil][order(yil)]
m <- 3L; P_ <- nrow(ly); mu <- m / P_
gr_tab <- data.table(mu = seq(0.1, 0.9, 0.1), kd = c(3.393, 3.179, 3.012, 2.890, 2.779, 2.634, 2.560, 2.433, 2.248))
kd <- gr_tab[which.min(abs(mu - (m / P_))), kd]
ly[, kayan := frollmean(L, m, align = "right")]
ly[, GR := sqrt(m) * kayan / sd(L)]
fwrite(ly, file.path(cik, "06_giacomini_rossi.csv"))
yaz_g("Giacomini–Rossi: en büyük |istatistik| = %.2f (μ = %.2f, %%5 kritik değer %.3f) -> %s", max(abs(ly$GR), na.rm = TRUE), mu, kd,
      if (max(abs(ly$GR), na.rm = TRUE) > kd) "göreli performans değişti" else "değişim gösterilemedi")
# CUSUM
cs <- ha[, .(n = .N, toplam = sum(z2 - 1)), by = yil][order(yil)][, `:=`(birikimli = cumsum(toplam), n_bir = cumsum(n))]
s_z <- sd(ha$z2); cs[, `:=`(bant_alt = -1.96 * s_z * sqrt(n_bir), bant_ust = 1.96 * s_z * sqrt(n_bir))]
fwrite(cs, file.path(cik, "07_cusum.csv"))
png(file.path(cik, "07_cusum.png"), width = 900, height = 600, res = 120)
plot(cs$yil, cs$birikimli, type = "b", pch = 19, ylim = range(c(cs$birikimli, cs$bant_alt, cs$bant_ust)), xlab = "Yıl", ylab = "Birikimli Σ(z² − 1)",
     main = "CUSUM (doğrulama grubu, Acinetobacter'siz)")
lines(cs$yil, cs$bant_alt, lty = 2); lines(cs$yil, cs$bant_ust, lty = 2); abline(h = 0, col = "grey")
invisible(dev.off())
# Christoffersen, yıl düzeyi küme bootstrap
cr <- ha[yil >= 2017L, .(seri_id, yil, I = 1L - kapsar95)][order(seri_id, yil)]
cr[, `:=`(I0 = shift(I), y0 = shift(yil)), by = seri_id]
gec <- cr[!is.na(I0) & y0 == yil - 1L]
lr_ind <- function(x) { n00 <- sum(x$I0 == 0 & x$I == 0); n01 <- sum(x$I0 == 0 & x$I == 1); n10 <- sum(x$I0 == 1 & x$I == 0); n11 <- sum(x$I0 == 1 & x$I == 1)
  ll <- function(k, p) if (k == 0) 0 else k * log(p)
  pi_ <- (n01 + n11) / (n00 + n01 + n10 + n11); p01 <- n01 / max(n00 + n01, 1); p11 <- n11 / max(n10 + n11, 1)
  list(lr = -2 * (ll(n00 + n10, 1 - pi_) + ll(n01 + n11, pi_) - ll(n00, 1 - p01) - ll(n01, p01) - ll(n10, 1 - p11) - ll(n11, p11)), d = p11 - p01) }
c0 <- lr_ind(gec); yillar <- unique(gec$yil)
d_bs <- replicate(9999L, { u <- sample(yillar, replace = TRUE); lr_ind(rbindlist(lapply(u, function(yy) gec[yil == yy])))$d })
chr <- data.table(gecis_n = nrow(gec), fark_p11_p01 = c0$d, LR_ind = c0$lr, p_asimptotik = pchisq(c0$lr, 1, lower.tail = FALSE),
                  p_bootstrap_yil = mean(abs(d_bs - c0$d) >= abs(c0$d), na.rm = TRUE), kapsama_test = mean(ha[yil >= 2017L, kapsar95]))
fwrite(chr, file.path(cik, "08_christoffersen_yil_bootstrap.csv"))
yaz_g("Christoffersen (yıl bootstrap): fark %.3f, LR %.2f, p_boot = %.4f", chr$fark_p11_p01, chr$LR_ind, chr$p_bootstrap_yil)
# Varyans bileşeni LRT
vm <- copy(ha)[, `:=`(seri_f = factor(seri_id), yil_f = factor(yil))]
m0 <- glmmTMB(z2 ~ 1 + (1 | seri_f), data = vm); m1 <- glmmTMB(z2 ~ 1 + (1 | seri_f) + (1 | yil_f), data = vm)
LRv <- max(0, 2 * (as.numeric(logLik(m1)) - as.numeric(logLik(m0))))
vb <- data.table(LR = LRv, p_karisim = if (LRv <= 0) 1 else 0.5 * pchisq(LRv, 1, lower.tail = FALSE),
                 yil_sd = sqrt(VarCorr(m1)$cond$yil_f[1]), seri_sd = sqrt(VarCorr(m1)$cond$seri_f[1]))
fwrite(vb, file.path(cik, "09_varyans_bileseni_lrt.csv"))
yaz_g("Varyans bileşeni LRT (yıl): LR = %.2f, p = %.4g, yıl SS = %.3f", vb$LR, vb$p_karisim, vb$yil_sd)
yaz_g("UYGULANMAYAN (bu sürüm): yedek karma modelin z'leri (yedek model kurulmadı)")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/11_bozulma.R  Tarih: %s  Girdi: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), z_yol),
             "Tohum: 20261222", capture.output(sessionInfo())), file.path(cik, "99_oturum_11.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_11.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_11.txt"))
