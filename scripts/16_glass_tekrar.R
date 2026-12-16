# 16_glass_tekrar.R
# GLASS tekrarı (ön kayıt Bölüm 13.1–13.2). Kendi ailesi (Holm, iki test: GLASS-H2, GLASS-H3). Çıktı: output/16_glass_tekrar/.
#
# Veri: GLASS kan, AB/AEA dışı (kullanim == "tekrar"), 2018–2024; eşleme 13.1 (grup satırı ya da tekrar kümesinde en
#   çok hücresi olan ilaç; 10_uyum_revizyon.R ile aynı seçim). Kompozisyon (Bölüm 10, GLASS'ta: dengeli panel, log N).
# H2 (13.2): yanıt d² = ardışık iki yıl arasındaki ampirik logit değişiminin binom hatasıyla standartlaştırılmışının
#   karesi. Model: seri ve yıl sabit etkileri + DSÖ P-skoru × 1[2020–2021] + P-skoru × 1[2022–2024] (ayrı) + log N;
#   ülke kümeli CR2 + Satterthwaite (Woodbury + clubSandwich). Tek yönlü (> 0).
#   Karşılaştırılabilir ATLAS kestirimi: aynı model, doğrulama grubu, 2018–2024, Eurostat aşırı ölümüyle.
# H3 (13.2): 2018–2024'te toplu LRT (R/h3_yardimci.R::h3_toplu_test) ve eğim SS × 6 ≥ 0,1 logit.
#   Not: GLASS penceresinde test öncesi dönem yok; eğim değişkeni h3_yardimci'deki tanımla (t − 2016)₊.
# "Tekrar tuttu" sınıfları: tuttu (aynı yön, tekrar ailesinde Holm < 0,05, kaynak × etki etkileşimi %5'te anlamsız) /
#   yönü tuttu, büyüklüğü farklı / belirsiz / tutmadı (zıt yön ve anlamlı). Ortak etki (ters varyans) ve I².
# Bu sürümde UYGULANMAYAN: "en dirençli ilaç" çatalı (çoklu evren), GLASS H3'ün ATLAS karşılaştırması ve
#   benzetim ayarı (GLASS için benzetim yok; asimptotik p, keşifsel okunur).
#
# Kullanım: KORLUK_ACILIS_ONAY=evet Rscript scripts/16_glass_tekrar.R
#           Rscript scripts/16_glass_tekrar.R <sentetik_glass_hucre.csv> <sentetik_atlas_hucre.csv> <cikti>

set.seed(20261228)
suppressMessages({ library(data.table); library(digest); library(fixest); library(clubSandwich) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
SENTETIK <- length(arg) >= 1L && nzchar(arg[1])
if (SENTETIK) { glass_yol <- arg[1]; atlas_yol <- arg[2]; cik <- arg[3] } else {
  if (!identical(Sys.getenv("KORLUK_ACILIS_ONAY"), "evet")) stop("KORLUK_ACILIS_ONAY=evet gerekli")
  glass_yol <- file.path(kok, "data", "derived", "glass_hucre.csv"); atlas_yol <- file.path(kok, "data", "derived", "atlas_hucre.csv")
  cik <- file.path(kok, "output", "16_glass_tekrar")
}
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
source(file.path(kok, "R", "cr2_yardimci.R")); source(file.path(kok, "R", "h3_yardimci.R")); source(file.path(kok, "R", "analiz_ortak.R"))
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }
tur <- file.path(kok, "data", "external", "turetilmis")

# ---- GLASS paneli --------------------------------------------------------------------------------
gl <- fread(glass_yol)
tekrar_sayi <- gl[kullanim == "tekrar" & !is.na(atlas_grup) & atlas_grup != "", .(n_tekrar = .N), by = .(patojen, atlas_grup, ilac)]
secim <- tekrar_sayi[order(-n_tekrar)][, .SD[1], by = .(patojen, atlas_grup)]
g <- gl[kullanim == "tekrar" & toupper(enf_turu) == "BLOOD" & grepl("^eslendi", esleme_durumu) & yil %between% c(2018L, 2024L) &
        !is.na(N) & !is.na(R) & N >= 1 & R >= 0 & R <= N]
g <- merge(g, secim[, .(patojen, atlas_grup, ilac)], by = c("patojen", "atlas_grup", "ilac"))
g <- g[, .(iso3, yil, patojen, grup = atlas_grup, N, R)]
pscore <- fread(file.path(tur, "04c_covid_yuku_dso_glass.csv"))[, .(iso3, yil, P = dso_p_skoru_yuzde)]

d2_panel <- function(x, yog_tab, yog_sut) {
  x <- copy(x)[order(iso3, patojen, grup, yil)]
  x[, `:=`(l = log((R + 0.5) / (N - R + 0.5)), v = 1 / (R + 0.5) + 1 / (N - R + 0.5))]
  x[, `:=`(l0 = shift(l), v0 = shift(v), y0 = shift(yil)), by = .(iso3, patojen, grup)]
  x <- x[!is.na(l0) & y0 == yil - 1L]
  x[, d2 := ((l - l0) / sqrt(v + v0))^2]
  x[, `:=`(seri_id = paste(iso3, patojen, grup), logN = log(N))]
  x <- merge(x, yog_tab, by = c("iso3", "yil"), all.x = TRUE)
  x[, yog := fifelse(yil %in% 2020:2021, get(yog_sut), 0)][, yog_sonra := fifelse(yil %in% 2022:2024, get(yog_sut), 0)]
  x
}
h2_fit <- function(x, kaynak) {
  r <- cr2_fe_fit(x, y_col = "d2", x_cols = c("yog", "yog_sonra", "logN"), fe_nested = "seri_id", cluster_col = "iso3",
                  fe_cross = "yil", yontem = "ikisi")
  v <- setNames(numeric(length(r$coef_names)), r$coef_names); v["yog"] <- 1
  lc <- cr2_kontrast_degerlendir(r, rbind(k = v), level = 0.95)
  t <- lc$Est / lc$SE
  data.table(kaynak = kaynak, est = lc$Est, se = lc$SE, df = lc$df, p_tek = pt(t, lc$df, lower.tail = FALSE),
             p_iki = 2 * pt(-abs(t), lc$df), n_obs = r$n_obs, n_ulke = uniqueN(r$data$iso3))
}
pg <- d2_panel(g, pscore, "P")
h2g <- h2_fit(pg, "GLASS (DSÖ P-skoru)")
tam <- pg[, .(n = uniqueN(yil)), by = seri_id][n == max(n), seri_id]
h2g_den <- h2_fit(pg[seri_id %in% tam], "GLASS dengeli panel")
# Karşılaştırılabilir ATLAS: doğrulama, 2018–2024, Eurostat
dog <- fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"), encoding = "UTF-8")[yari == "dogrulama", iso3]
at <- fread(atlas_yol, select = c("iso3", "yil", "patojen", "grup", "N", "R"))[iso3 %in% dog & yil %between% c(2017L, 2024L) & !is.na(N) & !is.na(R) & N >= 1]
pa <- d2_panel(at, covid_yogunlugu(kok), "asiri_olum")[yil >= 2018L]
h2a <- h2_fit(pa, "ATLAS doğrulama (Eurostat)")

# ---- H3 GLASS --------------------------------------------------------------------------------------
pan <- h3_panel_hazirla(g[, .(ulke = iso3, g = paste(patojen, grup), seri = paste(iso3, patojen, grup), yil, R, N)])
h3g <- h3_toplu_test(pan)$ozet
h3g[, pratik := sd_egim * 6 >= 0.1]

# ---- Tekrar ailesi ve sınıflar ------------------------------------------------------------------------
p <- c(H2 = h2g$p_tek, H3 = h3g$p); o <- order(p); ph <- numeric(2); ph[o] <- pmin(1, cummax(p[o] * c(2, 1))); names(ph) <- names(p)
etk_z <- (h2g$est - h2a$est) / sqrt(h2g$se^2 + h2a$se^2); p_etk <- 2 * pnorm(-abs(etk_z))
w <- 1 / c(h2g$se, h2a$se)^2; ortak <- sum(w * c(h2g$est, h2a$est)) / sum(w); Q <- sum(w * (c(h2g$est, h2a$est) - ortak)^2)
I2 <- max(0, (Q - 1) / Q)
sinif <- if (sign(h2g$est) == sign(h2a$est) && ph[["H2"]] < 0.05 && p_etk >= 0.05) "tuttu" else
         if (sign(h2g$est) == sign(h2a$est) && ph[["H2"]] < 0.05) "yonu_tuttu_buyuklugu_farkli" else
         if (sign(h2g$est) != sign(h2a$est) && h2g$p_iki < 0.05) "tutmadi" else "belirsiz"
h2_tab <- rbind(h2g, h2g_den, h2a)
fwrite(h2_tab, file.path(cik, "01_h2_glass_ve_atlas.csv"))
fwrite(cbind(test = "GLASS_H3", h3g), file.path(cik, "02_h3_glass.csv"))
oz <- data.table(test = c("GLASS_H2", "GLASS_H3"), p_ham = p, p_holm = ph,
                 karar = c(sinif, if (ph[["H3"]] < 0.05 && h3g$pratik) "ayrışma var (asimptotik; benzetim ayarı yok, keşifsel okunur)" else "ayrışma gösterilemedi"),
                 etkilesim_p = c(p_etk, NA), ortak_etki = c(ortak, NA), I2 = c(I2, NA))
fwrite(oz, file.path(cik, "03_tekrar_ailesi.csv"))
yaz_g("GLASS H2: β = %.4f (SE %.4f), p = %.4g; ATLAS karşılaştırma β = %.4f; etkileşim p = %.3f; I² = %.2f -> %s",
      h2g$est, h2g$se, h2g$p_tek, h2a$est, p_etk, I2, sinif)
yaz_g("GLASS H3: LR = %.1f, p = %.4g, SS × 6 = %.3f -> %s", h3g$LR, h3g$p, 6 * h3g$sd_egim, oz$karar[2])
yaz_g("UYGULANMAYAN (bu sürüm): en dirençli ilaç çatalı; GLASS H3 benzetim ayarı")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/16_glass_tekrar.R  Tarih: %s  Veri: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), if (SENTETIK) "SENTETİK" else "gerçek"),
             "Tohum: 20261228", capture.output(sessionInfo())), file.path(cik, "99_oturum_16.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_16.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar), file.path(cik, "SHA256SUMS_16.txt"))
