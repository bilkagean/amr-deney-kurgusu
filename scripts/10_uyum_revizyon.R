# 10_uyum_revizyon.R
# Ön kayıt Bölüm 13.3 (uyum kontrolü, GLASS AB/AEA ↔ ATLAS) ve 13.4 (revizyon kontrolü). Çıktı: output/10_uyum_revizyon/.
# Ölçüm denetimidir; hipotez kararına girmez. Tekrar analizinden (16) bağımsızdır; sonucu yalnız yorum cümlesine eklenir.
#
# 13.3 Uyum: GLASS'ın kan örneklerinde kullanim == "uyum" satırları (AB/AEA 20 ülke + UK 2019) ile ATLAS aynı
#   ülke × grup × yıl. Eşleme 13.1 (02_glass_temizlik.R'nin atlas_grup / esleme_durumu sütunları): grup satırı varsa
#   o; yoksa eşlenen ilaçlardan tekrar kümesinde en çok hücresi olan. d = logit(GLASS) − logit(ATLAS), ampirik logit.
#   TOST Δ = ±0,1: ortalama d'nin %90 GA'sı (ülke kümeli CR2 + Satterthwaite) ±0,1 içinde. Bland–Altman ve Lin.
#   Sınıflar (grup başına): uyumlu / ilaç–grup tanım farkıyla uyumlu (Δ dışı, GLASS < ATLAS, grup çok ilaçlı) /
#   açıklanamayan fark.
# 13.4 Revizyon: eski GLASS derlemesi (dis-veriler/compiled_WHO_GLASS_2022.csv) ile yeni GLASS dökümü, ortak
#   ülke × patojen × ilaç × yıl; aynı 13.3 kuralı; farklı kayıtların sayısı ve yılları listelenir.
# Bu sürümde UYGULANMAYAN: Emons ve ResistanceMap ile ATLAS karşılaştırması (I + R eşitlemesi ve ad eşlemesi gerekir),
#   küme bootstrap duyarlılığı.
#
# Kullanım: KORLUK_ACILIS_ONAY=evet Rscript scripts/10_uyum_revizyon.R
#           Rscript scripts/10_uyum_revizyon.R <sentetik_atlas_hucre.csv> <sentetik_glass_hucre.csv> <cikti> [sentetik_eski_glass.csv]

set.seed(20261227)
suppressMessages({ library(data.table); library(digest); library(clubSandwich) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
arg <- commandArgs(trailingOnly = TRUE)
SENTETIK <- length(arg) >= 1L && nzchar(arg[1])
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
if (SENTETIK) {
  atlas_yol <- arg[1]; glass_yol <- arg[2]; cik <- arg[3]; eski_yol <- if (length(arg) >= 4L) arg[4] else NA_character_
} else {
  if (!identical(Sys.getenv("KORLUK_ACILIS_ONAY"), "evet")) stop("KORLUK_ACILIS_ONAY=evet gerekli")
  sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
  sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"), file.path(kok, "data", "derived"))
  sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_glass.txt"), file.path(kok, "data", "derived"))
  atlas_yol <- file.path(kok, "data", "derived", "atlas_hucre.csv"); glass_yol <- file.path(kok, "data", "derived", "glass_hucre.csv")
  eski_yol <- file.path(kok, "data", "raw", "dis-veriler", "compiled_WHO_GLASS_2022.csv"); cik <- file.path(kok, "output", "10_uyum_revizyon")
}
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }
elog <- function(R, N) log((R + 0.5) / (N - R + 0.5))

tost_d <- function(x, Delta = 0.1) {
  if (nrow(x) < 3L || uniqueN(x$iso3) < 2L) return(data.table(n = nrow(x), ulke = uniqueN(x$iso3), ort_d = mean(x$d), ga90_l = NA_real_, ga90_u = NA_real_, esdeger = NA))
  f <- lm(d ~ 1, data = x)
  ct <- coef_test(f, vcov = "CR2", cluster = x$iso3, test = "Satterthwaite")
  h <- qt(0.95, ct$df_Satt) * ct$SE
  data.table(n = nrow(x), ulke = uniqueN(x$iso3), ort_d = ct$beta, ga90_l = ct$beta - h, ga90_u = ct$beta + h,
             esdeger = (ct$beta - h) >= -Delta & (ct$beta + h) <= Delta)
}
lin_ccc <- function(a, b) 2 * cov(a, b) / (var(a) + var(b) + (mean(a) - mean(b))^2)

# ---- 13.3 Uyum ---------------------------------------------------------------------------------
gl <- fread(glass_yol)
at <- fread(atlas_yol, select = c("iso3", "yil", "patojen", "grup", "N", "R"))
gu <- gl[kullanim == "uyum" & toupper(enf_turu) == "BLOOD" & !is.na(atlas_grup) & atlas_grup != "" & grepl("^eslendi", esleme_durumu) &
         !is.na(N) & !is.na(R) & N >= 1 & R >= 0 & R <= N]
# Grup başına tek ilaç: tekrar kümesinde en çok hücresi olan (13.1)
tekrar_sayi <- gl[kullanim == "tekrar" & !is.na(atlas_grup) & atlas_grup != "", .(n_tekrar = .N), by = .(patojen, atlas_grup, ilac)]
secim <- tekrar_sayi[order(-n_tekrar)][, .SD[1], by = .(patojen, atlas_grup)]
ilac_sayisi <- gu[, .(ilac_sayisi = uniqueN(ilac)), by = .(patojen, atlas_grup)]
gu <- merge(gu, secim[, .(patojen, atlas_grup, ilac)], by = c("patojen", "atlas_grup", "ilac"))
u <- merge(gu[, .(iso3, yil, patojen, grup = atlas_grup, N_g = N, R_g = R)],
           at[!is.na(N) & !is.na(R) & N >= 1, .(iso3, yil, patojen, grup, N_a = N, R_a = R)], by = c("iso3", "yil", "patojen", "grup"))
u[, `:=`(l_g = elog(R_g, N_g), l_a = elog(R_a, N_a))][, d := l_g - l_a]
fwrite(u, file.path(cik, "01_uyum_birlesimleri.csv"))
genel <- cbind(kapsam = "tum_birlesimler", tost_d(u))
grp <- u[, tost_d(.SD), by = .(patojen, grup)]
grp <- merge(grp, ilac_sayisi[, .(patojen, grup = atlas_grup, ilac_sayisi)], by = c("patojen", "grup"), all.x = TRUE)
grp[, sinif := fcase(esdeger %in% TRUE, "uyumlu",
                     !is.na(ga90_u) & ga90_u < 0 & ilac_sayisi > 1, "ilac_grup_tanim_farkiyla_uyumlu",
                     default = "aciklanamayan_fark")]
ba <- u[, .(ort_fark = mean(d), loa_alt = mean(d) - 1.96 * sd(d), loa_ust = mean(d) + 1.96 * sd(d), lin_ccc = lin_ccc(l_g, l_a))]
fwrite(genel, file.path(cik, "02_uyum_genel_tost.csv")); fwrite(grp, file.path(cik, "03_uyum_grup_siniflari.csv")); fwrite(ba, file.path(cik, "04_bland_altman_lin.csv"))
yaz_g("Uyum: %d birleşim, %d ülke; ort. d = %.3f (%%90 GA %.3f–%.3f) -> %s; Lin CCC = %.3f",
      genel$n, genel$ulke, genel$ort_d, genel$ga90_l, genel$ga90_u, if (isTRUE(genel$esdeger)) "eşdeğer (±0,1)" else "eşdeğer değil", ba$lin_ccc)
yaz_g("Grup sınıfları: %s", paste(grp[, .N, by = sinif][, paste0(sinif, " ", N)], collapse = "; "))

# ---- 13.4 Revizyon: eski GLASS ↔ yeni GLASS -------------------------------------------------------
if (!is.na(eski_yol) && file.exists(eski_yol)) {
  es <- fread(eski_yol, colClasses = "character")
  es <- es[, .(iso3 = Iso3, yil = as.integer(Year), ornek = Specimen, patojen_ad = PathogenName, ilac = AbTargets,
               N = as.numeric(InterpretableAST), R = as.numeric(Resistant))][!is.na(N) & !is.na(R) & N >= 1]
  ye <- gl[!is.na(N) & !is.na(R) & N >= 1, .(iso3, yil, ornek, patojen_ad = patojen, ilac, N_y = N, R_y = R)]
  rv <- merge(es, ye, by = c("iso3", "yil", "ornek", "patojen_ad", "ilac"))
  rv[, d := elog(R_y, N_y) - elog(R, N)]
  rv[, farkli := N != N_y | R != R_y]
  rvt <- cbind(kapsam = "eski_yeni_glass", tost_d(rv))
  fwrite(rv, file.path(cik, "05_revizyon_eski_yeni_glass.csv")); fwrite(rvt, file.path(cik, "06_revizyon_tost.csv"))
  fwrite(rv[farkli == TRUE, .N, by = yil][order(yil)], file.path(cik, "07_revizyon_farkli_kayit_yillari.csv"))
  yaz_g("Revizyon (eski ↔ yeni GLASS): %d ortak kayıt, %d farklı; ort. d = %.3f -> %s", nrow(rv), rv[farkli == TRUE, .N], rvt$ort_d,
        if (isTRUE(rvt$esdeger)) "eşdeğer" else "eşdeğer değil / hesaplanamadı")
} else yaz_g("Revizyon: eski GLASS dosyası verilmedi; atlandı")
yaz_g("UYGULANMAYAN (bu sürüm): Emons ve ResistanceMap ↔ ATLAS revizyonu; küme bootstrap duyarlılığı")
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/10_uyum_revizyon.R  Tarih: %s  Veri: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), if (SENTETIK) "SENTETİK" else "gerçek"),
             "Tohum: 20261227", capture.output(sessionInfo())), file.path(cik, "99_oturum_10.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_10.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar), file.path(cik, "SHA256SUMS_10.txt"))
