# 14_h3.R
# H3 · Ayrışma (ön kayıt Bölüm 9; S-09 Ek 2 U1–U12; S-09 Ek 3 karma sürüm, notlar/46). Çıktı: output/14_h3/.
# H3 hesabı R/h3_yardimci.R işlevleriyle yapılır (benzetimle aynı kod); bu betik yalnız veriyi hazırlar ve
# karar kuralını uygular.
#
# Veri (Bölüm 9): doğrulama grubu (15 ülke), Acinetobacter'siz 23 grup, 2005–2025, ham R ve N sayımları
#   (data/derived/atlas_hucre.csv; körlük kapısı 09 ile aynı: KORLUK_ACILIS_ONAY=evet).
# Toplu test (DOĞRULAYICI; S-09 Ek 3): model ve LRT değişmez (h3_toplu_test).
#   Monte Carlo p: her benzetim koşulunda (1 + #{LR_ayrışmasız ≥ LR_gözlenen}) / (n + 1); 8 koşulun EN BÜYÜĞÜ.
#   Pratik önem: SS_fazla = √max(SS² − SS_ayrışmasız,ortanca², 0), ortanca 8 koşulun en büyüğü; SS_fazla × 8 ≥ 0,1.
#   Karar (aile adımında, 17_evren.R): Holm düzeltmeli Monte Carlo p < 0,05 VE pratik önem. Güç ölçülmez;
#   olumsuz sonuç "ayrışma gösterilemedi" diye yazılır.
#   Başvuru dağılımları: output/08_benzetim/h3_rapor/h3_basvuru_dagilimlari.rds (SHA-256 aşağıda; dondurulmuş).
# Tek tek işaretleme (KEŞİFSEL): sabit q = 0,01, k = 3 (h3_isaretle); adaylar ülke, grup ve başlangıç yılıyla
#   isimlendirilir; yanında ayrışmasız benzetimde aynı kuralla dünya başına aday sayısının dağılımı (8 koşulun
#   her biri için ortanca, %5–%95; ayrıca en yüksek koşul). Sınıf: kompozisyon adayı (metaveri olayı t−1..t+1),
#   tanım adayı (grubun standart olayı t−1..t+1; Ek C 06b), diğerleri epidemiyolojik aday.
# Bu sürümde UYGULANMAYANLAR: tür içi tutarlılık işareti, I payı sıçraması (tanım adayı ikinci yolu),
#   2024–2025 "kalıcılık değerlendirilemez" ayrı tablosu dışındaki ek sınıflar, sentetik kontrol.
#
# Kullanım:
#   KORLUK_ACILIS_ONAY=evet Rscript scripts/14_h3.R
#   Rscript scripts/14_h3.R <sentetik_hucre.csv> <cikti_klasoru>

set.seed(20261223)
suppressMessages({ library(data.table); library(digest) })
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
sha_kontrol(file.path(kok, "data", "external", "turetilmis", "SHA256SUMS_turetilmis.txt"), file.path(kok, "data", "external", "turetilmis"))
BASVURU <- file.path(kok, "output", "08_benzetim", "h3_rapor", "h3_basvuru_dagilimlari.rds")
BASVURU_SHA <- "cf7c80b26fc74eb5a8737c2992731e3d91d166aab7557ccdf5d4d11f449e6ed0"
if (digest(file = BASVURU, algo = "sha256") != BASVURU_SHA) stop("H3 başvuru dağılımı SHA-256 uyuşmazlığı")
if (SENTETIK) {
  hucre_yol <- normalizePath(arg[1]); cik <- if (length(arg) >= 2L) arg[2] else file.path(kok, "output", "14_h3_sentetik")
} else {
  if (!identical(Sys.getenv("KORLUK_ACILIS_ONAY"), "evet")) stop("KORLUK_ACILIS_ONAY=evet gerekli (N-08 A).")
  sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
  sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"), file.path(kok, "data", "derived"))
  hucre_yol <- file.path(kok, "data", "derived", "atlas_hucre.csv"); cik <- file.path(kok, "output", "14_h3")
}
dir.create(cik, showWarnings = FALSE, recursive = TRUE)
source(file.path(kok, "R", "h3_yardimci.R")); source(file.path(kok, "R", "analiz_ortak.R"))
gunluk <- character(); yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

# ---- Veri ------------------------------------------------------------------------------------
gr <- seri_rolleri(kok)
dog <- fread(file.path(kok, "output", "03_bolme", "k1_bolme.csv"), encoding = "UTF-8")[yari == "dogrulama", iso3]
stopifnot(length(dog) == 15L)
h <- fread(hucre_yol, select = c("iso3", "yil", "patojen", "grup", "N", "R"))[iso3 %in% dog & yil %between% c(2005L, 2025L)]
h <- merge(h, gr[bagli == FALSE, .(patojen, grup, g)], by = c("patojen", "grup"))
stopifnot(uniqueN(h$g) <= 23L)
h <- h[!is.na(R) & !is.na(N) & N >= 1L & R >= 0L & R <= N]
pan <- h3_panel_hazirla(h[, .(ulke = iso3, g, seri = paste(iso3, g, sep = "_"), yil, R, N)])
yaz_g("H3 paneli: %d hücre, %d seri, %d ülke", nrow(pan), uniqueN(pan$seri), uniqueN(pan$ulke))

# ---- Toplu test (doğrulayıcı) -----------------------------------------------------------------
# S-18: gözlenen veride ilk koşuda eval.max sınırına takıldı; yalnız optimizasyon limitleri artırıldı (model/test aynı).
tt <- h3_toplu_test(pan, ctrl = glmmTMBControl(optCtrl = list(eval.max = 5000L, iter.max = 5000L), parallel = 1L))
oz <- tt$ozet
bv <- readRDS(BASVURU)
mc <- bv$toplu[, .(n = .N, n_buyuk_esit = sum(LR >= oz$LR), sd_ortanca = median(sd_egim)), by = kosul]
mc[, p_mc := (1 + n_buyuk_esit) / (n + 1)]
p_mc <- max(mc$p_mc); sd_null <- max(mc$sd_ortanca)
sd_fazla <- sqrt(max(oz$sd_egim^2 - sd_null^2, 0))
toplu <- data.table(LR = oz$LR, p_asimptotik_onkayit = oz$p, sd_egim = oz$sd_egim, p_mc_temkinli = p_mc,
                    sd_null_ortanca_temkinli = sd_null, sd_fazla = sd_fazla, pratik_onem = sd_fazla * 8 >= 0.1,
                    yakinsama_m0 = oz$yak0, yakinsama_m1 = oz$yak1, hessian_m0 = oz$hess0, hessian_m1 = oz$hess1,
                    not = "Holm (beş test) aile adımında; karar = Holm p < 0,05 VE pratik_onem (S-09 Ek 3)")
fwrite(toplu, file.path(cik, "01_toplu_test.csv")); fwrite(mc, file.path(cik, "02_monte_carlo_kosul.csv"))
yaz_g("Toplu test: LR = %.1f; Monte Carlo p (temkinli, 8 koşulun en büyüğü) = %.4f; SS = %.3f, SS_fazla = %.3f (×8 = %.3f) -> pratik önem %s",
      oz$LR, p_mc, oz$sd_egim, sd_fazla, 8 * sd_fazla, if (toplu$pratik_onem) "var" else "yok")
if (!(oz$yak0 == 0 && oz$yak1 == 0 && oz$hess0 && oz$hess1)) yaz_g("UYARI: GLMM yakınsama/Hessian sorunu; kullanıcıya sorulacak")

# ---- Tek tek işaretleme (keşifsel; q = 0,01, k = 3) ------------------------------------------
art <- h3_laney_artik(pan, tt$m0)
olay <- fread(file.path(kok, "data", "external", "turetilmis", "06_olay_listesi.csv"))[iso3 %in% dog, .(ulke = iso3, yil)]
ist <- h3_isaretle(art, tt$m1, q_izgara = 0.01, k_izgara = 3L, olay_dt = unique(olay))
sr <- ist$seri_tablo
k3 <- function(seri_i, t, yon) {
  if (is.na(t) || is.na(yon)) return("yok"); if (t + 3L > H3_YIL_SON) return("degerlendirilemez")
  a <- art[seri == seri_i & yil %in% (t + 1:3)]; if (nrow(a) < 3L) return("yok")
  if (all(sign(a$r) == yon & abs(a$r) > 2)) "var" else "yok"
}
isa <- sr[p_by <= 0.01]
isa[, kalicilik := mapply(k3, seri, t_isaret, yon)]
isa[, g := as.integer(sub("^.*_", "", seri))]
isa <- merge(isa, gr[, .(g, patojen, grup)], by = "g")
std <- fread(file.path(kok, "data", "external", "turetilmis", "06b_standart_olaylari.csv"))[, .(patojen, grup, yil_std = yil)]
isa[, standart_olayi := mapply(function(p, gg, t) !is.na(t) && nrow(std[patojen == p & grup == gg & yil_std %in% (t + (-1L):1L)]) > 0L,
                               patojen, grup, t_isaret)]
isa[, sinif := fcase(kalicilik != "var", fifelse(kalicilik == "degerlendirilemez", "kalicilik_degerlendirilemez", "gecici"),
                     meta_olay, "kompozisyon_adayi", standart_olayi, "tanim_adayi", default = "epidemiyolojik_aday")]
setcolorder(isa, c("ulke", "patojen", "grup", "seri", "t_isaret", "yon", "yol", "p_seri", "p_by", "kalicilik", "sinif"))
fwrite(isa[order(sinif, ulke, patojen, grup)], file.path(cik, "03_tek_tek_isaretler.csv"))
n_aday <- isa[sinif %in% c("epidemiyolojik_aday", "tanim_adayi"), .N]
nd <- bv$isaret_q01_k3[, .(ortanca = median(n_aday), p05 = quantile(n_aday, .05), p95 = quantile(n_aday, .95), ortalama = mean(n_aday)), by = kosul]
nd <- rbind(nd, data.table(kosul = "en_yuksek_kosul", ortanca = max(nd$ortanca), p05 = NA_real_, p95 = max(nd$p95), ortalama = max(nd$ortalama)), fill = TRUE)
fwrite(cbind(gercek_veride_aday = n_aday, nd), file.path(cik, "04_aday_sayisi_ayrismasiz_karsilastirma.csv"))
yaz_g("Tek tek (keşifsel, q = 0,01, k = 3): %d seri işaretlendi, %d aday (epidemiyolojik + tanım); ayrışmasız dünyada en yüksek koşulun ortancası %.1f (%%95: %.1f)",
      nrow(isa), n_aday, max(nd$ortanca, na.rm = TRUE), max(nd$p95, na.rm = TRUE))

writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/14_h3.R  Tarih: %s  Veri: %s", format(Sys.time(), "%Y-%m-%d %H:%M"), if (SENTETIK) paste("SENTETİK", hucre_yol) else "gerçek"),
             sprintf("Başvuru: %s (SHA-256 %s)", BASVURU, BASVURU_SHA), "Tohum: 20261223", capture.output(sessionInfo())),
           file.path(cik, "99_oturum_14.txt"))
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_14.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_14.txt"))
