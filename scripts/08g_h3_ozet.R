# scripts/08g_h3_ozet.R
# H3 küçük benzetimi (S-09 Ek 2–3) özeti ve başvuru dağılımlarının dondurulması.
#   Rscript scripts/08g_h3_ozet.R karsilastir   # bulut tekrar-1 dünyalarını yerel deneme (h3_kucuk_deneme) ile karşılaştırır
#   Rscript scripts/08g_h3_ozet.R ozet          # 1.600 dünya -> output/08_benzetim/h3_rapor/
set.seed(20261217L)
suppressPackageStartupMessages(library(data.table))
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
raw <- file.path(kok, "output/08_benzetim/h3_kucuk_raw")
den <- file.path(kok, "output/08_benzetim/h3_kucuk_deneme")
rap <- file.path(kok, "output/08_benzetim/h3_rapor"); dir.create(rap, showWarnings = FALSE, recursive = TRUE)
kip <- commandArgs(TRUE)[1]
kosullar <- CJ(asiri = c("yuksek", "dusuk"), covid = c("yok", "var"), kompozisyon = c("yok", "var")); kosullar[, kosul := .I]
oku <- function(f) { x <- readRDS(f); x$dosya <- basename(f); x }

if (kip == "karsilastir") {
  fs <- list.files(raw, pattern = "_t001\\.rds$", full.names = TRUE)
  r <- rbindlist(lapply(fs, function(f) {
    a <- oku(f); b <- oku(file.path(den, basename(f)))
    if (!is.na(a$hata) || !is.na(b$hata)) return(data.table(dosya = a$dosya, durum = "HATA"))
    ia <- a$izgara; ib <- b$izgara
    data.table(dosya = a$dosya, LR_bulut = a$toplu$LR, LR_yerel = b$toplu$LR,
               LR_goreli_fark = abs(a$toplu$LR - b$toplu$LR) / max(b$toplu$LR, 1e-8),
               sd_fark = abs(a$toplu$sd_egim - b$toplu$sd_egim),
               izgara_ayni = isTRUE(all.equal(ia, ib)),
               aday_bulut_q01k3 = ia[q == 0.01 & k == 3, n_aday], aday_yerel_q01k3 = ib[q == 0.01 & k == 3, n_aday])
  }), fill = TRUE)
  print(r)
  fwrite(r, file.path(rap, "00_bulut_yerel_karsilastirma.csv"))
  karar <- if (nrow(r) == 0) "VERI_YOK" else if (all(r$LR_goreli_fark < 1e-3, na.rm = TRUE) && all(r$sd_fark < 1e-4, na.rm = TRUE)) "UYUMLU" else "UYUMSUZ"
  cat("KARSILASTIRMA:", karar, "| dunya:", nrow(r), "| maks LR goreli fark:", signif(max(r$LR_goreli_fark, na.rm = TRUE), 3),
      "| izgara ayni:", sum(r$izgara_ayni, na.rm = TRUE), "/", nrow(r), "\n")
}

if (kip == "ozet") {
  fs <- list.files(raw, pattern = "^h3_k[0-9]_t[0-9]{3}\\.rds$", full.names = TRUE)
  xs <- lapply(fs, oku)
  but <- rbindlist(lapply(xs, function(x) data.table(kosul = x$kosul, tekrar = x$tekrar, hata = x$hata,
    yak1 = if (is.na(x$hata)) x$toplu$yak1 else NA_integer_, hess1 = if (is.na(x$hata)) x$toplu$hess1 else NA)))
  b1 <- merge(kosullar, but[, .(n = .N, hata = sum(!is.na(hata)), yakinsamadi = sum(yak1 != 0, na.rm = TRUE),
                                hess_yok = sum(!hess1, na.rm = TRUE)), by = kosul], by = "kosul")
  fwrite(b1, file.path(rap, "01_butunluk.csv"))
  ok <- Filter(function(x) is.na(x$hata), xs)
  tp <- rbindlist(lapply(ok, function(x) cbind(data.table(kosul = x$kosul, tekrar = x$tekrar), x$toplu[, .(LR, p, sd_egim)])))
  b2 <- merge(kosullar, tp[, .(n = .N, LR_ort = median(LR), LR_q95 = quantile(LR, .95, type = 1), LR_q99 = quantile(LR, .99, type = 1),
                               LR_maks = max(LR), sd_ort = median(sd_egim), sd_q95 = quantile(sd_egim, .95, type = 1),
                               pratik_oran = mean(sd_egim * 8 >= 0.1)), by = kosul], by = "kosul")
  fwrite(b2, file.path(rap, "02_toplu_test_basvuru.csv"))
  iz <- rbindlist(lapply(ok, function(x) cbind(data.table(kosul = x$kosul, tekrar = x$tekrar), x$izgara)))
  b3 <- merge(kosullar, iz[, .(n_dunya = .N, aday_ort = median(n_aday), aday_q05 = quantile(n_aday, .05, type = 1),
                               aday_q95 = quantile(n_aday, .95, type = 1), aday_maks = max(n_aday),
                               dunya_basina_alarm = mean(n_aday > 0), kalici_ort = median(n_kalici)), by = .(kosul, q, k)], by = "kosul")
  setorder(b3, q, k, kosul)
  fwrite(b3, file.path(rap, "03_isaret_sayisi_izgara.csv"))
  # Dondurulan başvuru dağılımları (S-09 Ek 3, B3)
  basvuru <- list(
    olusturma = format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), kaynak = "scripts/08g_h3_ozet.R (S-09 Ek 3)",
    kosullar = kosullar,
    toplu = tp[, .(kosul, tekrar, LR, sd_egim)],
    isaret_q01_k3 = iz[q == 0.01 & k == 3, .(kosul, tekrar, n_isaret, n_kalici, n_aday, n_komp_aday, n_degerlendirilemez)],
    surumler = unique(rbindlist(lapply(ok, function(x) data.table(r = x$r_surum, glmmTMB = x$pkg[["glmmTMB"]], TMB = x$pkg[["TMB"]]))))
  )
  bd <- file.path(rap, "h3_basvuru_dagilimlari.rds"); saveRDS(basvuru, bd)
  sha <- digest_sha <- system2("shasum", c("-a", "256", shQuote(bd)), stdout = TRUE)
  writeLines(sha, file.path(rap, "h3_basvuru_dagilimlari.sha256"))
  md <- c("# H3 küçük benzetimi özeti (S-09 Ek 2–3)", "",
          sprintf("- Dünya: %d / 1600 | hata: %d | yakınsama kodu ≠ 0: %d | Hessian yok: %d", nrow(but), sum(b1$hata), sum(b1$yakinsamadi), sum(b1$hess_yok)),
          sprintf("- Toplu test LR ortancası (koşul aralığı): %.0f–%.0f | %%95 noktası en büyük: %.0f", min(b2$LR_ort), max(b2$LR_ort), max(b2$LR_q95)),
          sprintf("- Eğim SS ortancası (koşul aralığı): %.3f–%.3f (SS × 8 = %.2f–%.2f); pratik eşiği aşan dünya oranı: %.3f–%.3f",
                  min(b2$sd_ort), max(b2$sd_ort), 8 * min(b2$sd_ort), 8 * max(b2$sd_ort), min(b2$pratik_oran), max(b2$pratik_oran)),
          sprintf("- Tek tek kural q = 0,01, k = 3: dünya başına aday ortancası %s; dünya başına en az bir aday oranı %.3f–%.3f",
                  paste(range(b3[q == 0.01 & k == 3, aday_ort]), collapse = "–"),
                  min(b3[q == 0.01 & k == 3, dunya_basina_alarm]), max(b3[q == 0.01 & k == 3, dunya_basina_alarm])),
          sprintf("- Dondurulan başvuru: `h3_basvuru_dagilimlari.rds` | SHA-256: `%s`", strsplit(sha, " ")[[1]][1]),
          "- Görülen veri: yalnız sentetik (K1 kapalı).")
  writeLines(md, file.path(rap, "04_ozet.md")); cat(md, sep = "\n")
}
