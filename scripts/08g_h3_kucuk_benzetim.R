# scripts/08g_h3_kucuk_benzetim.R
# Üçüncü soru (H3) körlük öncesi küçük benzetimi (S-09 Ek 1–2; D-14 A, D-14a C; U1–U12 notlar/45).
# Ayrışmasız yapay dünyalarda (standart değişikliği yok) toplu testin ve tek tek işaretleme
# kuralının yanlış alarmını ölçer. Gerçek veri ve K1 kullanılmaz.
#
# Kullanım:
#   Rscript scripts/08g_h3_kucuk_benzetim.R deneme [cekirdek]   # 8 koşul x 1 dünya (süre ölçümü)
#   Rscript scripts/08g_h3_kucuk_benzetim.R tam [cekirdek] [tekrar_bas] [tekrar_son]
#   Rscript scripts/08g_h3_kucuk_benzetim.R liste <gorev.csv: kosul,tekrar> [cekirdek]   # bulut düğümü
#   (bulutta H3_KOK=/app, H3_CIKIS=<çıktı klasörü>)
set.seed(20261217L)
suppressPackageStartupMessages({ library(data.table); library(parallel) })
kok <- Sys.getenv("H3_KOK", unset = "")
if (!nzchar(kok)) { kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md"))) }
source(file.path(kok, "R", "benzetim_veri_uret.R"))
source(file.path(kok, "R", "h3_yardimci.R"))

args  <- commandArgs(trailingOnly = TRUE)
kip   <- if (length(args) >= 1L) args[1] else "deneme"
liste_csv <- if (kip == "liste") args[2] else NA_character_
if (kip == "liste") args <- args[-2]
ncek  <- if (length(args) >= 2L) as.integer(args[2]) else max(1L, detectCores() - 1L)
t_bas <- if (length(args) >= 3L) as.integer(args[3]) else 1L
t_son <- if (length(args) >= 4L) as.integer(args[4]) else if (kip == "deneme") 1L else 200L

paket <- readRDS(file.path(kok, "output", "08_benzetim", "hazirlik", "benzetim_parametre_paketi.rds"))
I_ULKE <- 15L
P_KOMP <- 68 / 868   # D-11 A
kosullar <- CJ(asiri = c("yuksek", "dusuk"), covid = c("yok", "var"), kompozisyon = c("yok", "var"))
kosullar[, kosul := .I]
cik <- Sys.getenv("H3_CIKIS", unset = file.path(kok, "output", "08_benzetim", if (kip == "deneme") "h3_kucuk_deneme" else "h3_kucuk_raw"))
dir.create(cik, recursive = TRUE, showWarnings = FALSE)

bir_dunya <- function(kosul_i, tekrar) {
  k <- kosullar[kosul == kosul_i]
  tohum <- 60000000L + kosul_i * 10000L + tekrar          # U11
  dosya <- file.path(cik, sprintf("h3_k%d_t%03d.rds", kosul_i, tekrar))
  if (file.exists(dosya)) return(invisible(NULL))
  w  <- uret_dogrulama_dunyasi(paket, I_ulke = I_ULKE, asiri_duzey = k$asiri, tohum = tohum, p_komp = P_KOMP)
  sc <- w$kur_senaryo("yok", k$covid, k$kompozisyon, "ortak")
  S <- nrow(w$seri); yillar <- YILLAR
  uz <- data.table(s = rep(seq_len(S), times = length(yillar)), j = rep(seq_along(yillar), each = S))
  uz[, `:=`(yil = yillar[j], N = sc$Nm[cbind(s, j)], R = sc$Rm[cbind(s, j)],
            gozlem = w$Om[cbind(s, j)], th = sc$th[cbind(s, j)])]
  uz <- merge(uz, w$seri[, .(s, ulke = iso3, g, seri = seri_id)], by = "s")
  uz <- uz[g >= 4L & gozlem == 1L & !is.na(th)]           # Acinetobacter (g = 1..3) hariç
  d  <- h3_panel_hazirla(uz[, .(ulke, g, seri, yil, R, N)])
  olay <- if (k$kompozisyon == "var") {
    ko <- which(w$komp_olay == 1L, arr.ind = TRUE)
    data.table(ulke = w$ulke_cov$iso3[ko[, 1]], yil = yillar[ko[, 2]])
  } else NULL

  t0 <- Sys.time()
  tt <- tryCatch(h3_toplu_test(d), error = function(e) e)
  t1 <- Sys.time()
  if (inherits(tt, "error")) {
    res <- list(kosul = kosul_i, tekrar = tekrar, tohum = tohum, hata = conditionMessage(tt))
  } else {
    art <- h3_laney_artik(d, tt$m0)
    isr <- h3_isaretle(art, tt$m1, olay_dt = olay)
    t2 <- Sys.time()
    res <- list(kosul = kosul_i, tekrar = tekrar, tohum = tohum, hata = NA_character_,
                toplu = tt$ozet, izgara = isr$izgara, n_seri = uniqueN(d$seri), n_hucre = nrow(d),
                sure_toplu = as.numeric(difftime(t1, t0, units = "secs")),
                sure_isaret = as.numeric(difftime(t2, t1, units = "secs")))
  }
  res$r_surum <- R.version.string
  res$pkg <- c(glmmTMB = as.character(packageVersion("glmmTMB")), TMB = as.character(packageVersion("TMB")))
  saveRDS(res, dosya)
  invisible(NULL)
}

gorev <- if (kip == "liste") fread(liste_csv)[, .(kosul = as.integer(kosul), tekrar = as.integer(tekrar))] else
  CJ(kosul = kosullar$kosul, tekrar = t_bas:t_son)
cat(sprintf("[%s] kip=%s | %d görev | %d çekirdek | çıktı=%s\n",
            format(Sys.time(), "%H:%M:%S"), kip, nrow(gorev), ncek, cik))
t_basla <- Sys.time()
invisible(mclapply(seq_len(nrow(gorev)), function(i) bir_dunya(gorev$kosul[i], gorev$tekrar[i]),
                   mc.cores = ncek, mc.preschedule = FALSE))
cat(sprintf("[%s] bitti | duvar %.1f sn\n", format(Sys.time(), "%H:%M:%S"),
            as.numeric(difftime(Sys.time(), t_basla, units = "secs"))))

if (kip == "deneme") {
  r <- rbindlist(lapply(list.files(cik, full.names = TRUE), function(f) {
    x <- readRDS(f)
    if (!is.na(x$hata)) return(data.table(kosul = x$kosul, hata = x$hata))
    cbind(data.table(kosul = x$kosul, n_seri = x$n_seri, n_hucre = x$n_hucre,
                     sure_toplu = round(x$sure_toplu, 1), sure_isaret = round(x$sure_isaret, 1)),
          x$toplu[, .(LR = round(LR, 2), p = signif(p, 3), sd_egim = signif(sd_egim, 3), yak1, hess1)])
  }), fill = TRUE)
  r <- merge(kosullar, r, by = "kosul")
  print(r)
  fwrite(r, file.path(cik, "00_deneme_sure_ozeti.csv"))
  cat(sprintf("Ortalama süre/dünya: toplu %.1f sn + işaretleme %.1f sn\n",
              mean(r$sure_toplu, na.rm = TRUE), mean(r$sure_isaret, na.rm = TRUE)))
}
cat("R:", R.version.string, "| glmmTMB", as.character(packageVersion("glmmTMB")),
    "| TMB", as.character(packageVersion("TMB")), "| tohum 20261217\n")
