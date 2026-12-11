# 07_temel_model.R
# 7. adım: temel model (ön kayıt Bölüm 5.1, 14 adım 2). Yalnız keşif grubu; kestirim 2005–2014.
#   1. Veri: R/veri_kesif.R (körlük denetimli).
#   2. Önsel öngörü kontrolü: önsellerden üretilen yapay serilerin yıllık ampirik logit değişimi SS'si,
#      gerçek eğitim verisindekiyle kabaca uyumlu mu? Yalnız kontrol; önseller buna göre ayarlanmaz.
#   3. Uyum: stan/temel_model_e1.stan (sapmalar.md S-06; E1: S_g, rho_g + v5h motoru), 4 zincir × 1000 + 1000.
#   4. Yakınsama kuralı (Ö-7A + U-02): bütün parametrelerde R̂ < 1,01, bulk- ve tail-ESS > 400, ıraksama 0.
#      Sıra: 1000+1000 (ad 0,8), 1000+1000 (ad 0,95), 2000+2000 (ad 0,95), 2000+4000 (ad 0,85; U-02).
#      Yine sağlanmazsa DURUR (Bölüm 5.4: düzeltme döngüsü kullanıcıya sorulur).
#      İsteğe bağlı komut satırı argümanı <basla_deneme> (varsayılan 1): önceki denemeler zaten kaydedildiyse
#      doğrudan o basamaktan sürdürülür (aynı tohumla birebir aynı koşu).
#   5. Önsel duyarlılığı: bütün önsel ölçekleri ×0,5 ve ×2 (stan/temel_model_e1_onsel.stan).
#   6. Dondurulmuş sonsal: süzgecin kullanacağı parametrelerin çekilişleri kaydedilir.
# Hesap yeri: bu Mac (sapma S-05).

set.seed(20261217)
suppressMessages({ library(data.table); library(digest); library(cmdstanr); library(posterior) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
  cat("SHA-256 tamam:", basename(liste), "\n")
}
sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))
sha_kontrol(file.path(kok, "data", "derived", "SHA256SUMS_atlas.txt"), file.path(kok, "data", "derived"))
sha_kontrol(file.path(kok, "output", "03_bolme", "SHA256SUMS_bolme.txt"), file.path(kok, "output", "03_bolme"))
cik <- file.path(kok, "output", "07_temel_model"); dir.create(cik, showWarnings = FALSE, recursive = TRUE)
dir.create(file.path(cik, "stan_csv"), showWarnings = FALSE)
gunluk <- character()
yaz_g <- function(...) { x <- sprintf(...); cat(x, "\n"); gunluk <<- c(gunluk, x) }

source(file.path(kok, "R", "veri_kesif.R"))
v <- hazirla_kesif(kok)
sv <- v$stan_veri
yaz_g("Keşif grubu: %d ülke, %d seri, %d gizli yıl (eğitim), %d gözlem (eğitim, 2005–2014)",
      sv$I, sv$S, sum(sv$T_s), sv$K)
yaz_g("Eğitimde gözlemi olmayan, yalnız 2015–2016'da görülen seri: %d", nrow(v$disarida))

# ---- 2. Önsel öngörü kontrolü -------------------------------------------------------------
gozlenen_ss <- function(tab) {           # tab: s, g, yil, R, N (gözlemli); ardışık yıllar arası ampirik logit değişimi
  tab <- copy(tab)[order(s, yil)]
  tab[, y := log((R + 0.5) / (N - R + 0.5))]
  tab[, dy := y - shift(y), by = s][, ard := yil - shift(yil) == 1, by = s]
  tab[ard == TRUE, .(ss = sd(dy)), by = g][, median(ss, na.rm = TRUE)]
}
gozlenen <- gozlenen_ss(v$ob[, .(s, g, yil, R, N)])
hn <- function(n, sc) abs(rnorm(n, 0, sc))
onsel_cek <- 200L; onsel_sonuc <- numeric(onsel_cek)
ob <- v$ob; egit <- v$egit
for (b in seq_len(onsel_cek)) {
  m_g <- rnorm(26, 0, 2.5); tau_g <- hn(26, 2.5); delta_g <- rnorm(26, 0, 0.5)
  s_u <- hn(1, 0.25); s_v <- hn(1, 0.25)
  S_bar <- hn(1, 1); om_S <- hn(1, 0.5); mu_r <- rnorm(1, 0, 2.5); om_r <- hn(1, 1)
  S_g <- exp(log(S_bar) + om_S * rnorm(26))
  rho_g <- plogis(mu_r + om_r * rnorm(26))
  se_g <- S_g * sqrt(rho_g); sp_g <- S_g * sqrt(1 - rho_g)
  nu_g <- numeric(26); for (g in 1:26) repeat { x <- rgamma(1, 2, 0.1); if (x > 2) { nu_g[g] <- x; break } }
  bg <- v$gruplar$bagli; gn <- v$gruplar$gram_negatif
  se_g[bg] <- exp(mean(log(se_g[gn]))); sp_g[bg] <- exp(mean(log(sp_g[gn]))); nu_g[bg] <- exp(mean(log(nu_g[gn])))
  u <- rnorm(sv$I, 0, s_u)
  sim <- egit[, {
    gg <- g[1]; n <- .N
    mu <- cumsum(c(rnorm(1, m_g[gg], tau_g[gg]), rep(delta_g[gg] + u[i[1]] + rnorm(1, 0, s_v), n - 1) + rnorm(n - 1, 0, se_g[gg])))
    th <- mu + sp_g[gg] * rt(n, nu_g[gg])
    .(yil = yil, th = th)
  }, by = .(s, g)]
  sim <- merge(sim, ob[, .(s, yil, N)], by = c("s", "yil"))
  sim[, R := rbinom(.N, N, plogis(th))]
  onsel_sonuc[b] <- gozlenen_ss(sim[, .(s, g, yil, R, N)])
}
onsel_tab <- data.table(olcu = "grupların yıllık ampirik logit değişimi SS'sinin medyanı",
                        gozlenen = gozlenen, onsel_q05 = quantile(onsel_sonuc, .05, na.rm = TRUE),
                        onsel_medyan = median(onsel_sonuc, na.rm = TRUE), onsel_q95 = quantile(onsel_sonuc, .95, na.rm = TRUE),
                        gozlenenin_yuzdeligi = mean(onsel_sonuc <= gozlenen, na.rm = TRUE))
fwrite(onsel_tab, file.path(cik, "01_onsel_ongoru.csv"))
yaz_g("Önsel öngörü: gözlenen %.3f; önsel dağılım %%5 %.3f, medyan %.3f, %%95 %.3f; gözlenenin yüzdeliği %.2f",
      gozlenen, onsel_tab$onsel_q05, onsel_tab$onsel_medyan, onsel_tab$onsel_q95, onsel_tab$gozlenenin_yuzdeligi)

# ---- 3–4. Uyum ve yakınsama kuralı -----------------------------------------------------------
mod <- cmdstan_model(file.path(kok, "stan", "temel_model_e1.stan"), stanc_options = list("O1"), quiet = TRUE)
yakinsama <- function(fit) {
  oz <- as.data.table(fit$summary(NULL, "rhat", "ess_bulk", "ess_tail"))[variable != "lp__"]
  dg <- fit$diagnostic_summary(quiet = TRUE)
  list(rhat = max(oz$rhat, na.rm = TRUE), bulk = min(oz$ess_bulk, na.rm = TRUE), tail = min(oz$ess_tail, na.rm = TRUE),
       iraksama = sum(dg$num_divergent), oz = oz,
       gecti = max(oz$rhat, na.rm = TRUE) < 1.01 && min(oz$ess_bulk, na.rm = TRUE) > 400 &&
               min(oz$ess_tail, na.rm = TRUE) > 400 && sum(dg$num_divergent) == 0)
}
denemeler <- list(list(ad = "1. 4 × (1000 + 1000)", w = 1000, s = 1000, ad_d = 0.8),
                  list(ad = "2. adapt_delta 0,95", w = 1000, s = 1000, ad_d = 0.95),
                  list(ad = "3. 2000 + 2000, adapt_delta 0,95", w = 2000, s = 2000, ad_d = 0.95),
                  list(ad = "4. 2000 + 4000, adapt_delta 0,85 (U-02)", w = 2000, s = 4000, ad_d = 0.85))
arg <- commandArgs(trailingOnly = TRUE)
basla <- if (length(arg) >= 1) as.integer(arg[1]) else 1L
yk_tab <- list(); fit <- NULL; yk <- NULL
if (basla > 1L && file.exists(file.path(cik, "02_yakinsama.csv"))) {
  onceki <- fread(file.path(cik, "02_yakinsama.csv"))[seq_len(min(.N, basla - 1L))]
  yk_tab[[1]] <- onceki
  for (r in seq_len(nrow(onceki))) {
    yaz_g("Önceki uyum %s: %.0f sn; R̂ %.4f, bulk-ESS %.0f, tail-ESS %.0f, ıraksama %d -> %s",
          onceki$deneme[r], onceki$sure_sn[r], onceki$en_buyuk_rhat[r], onceki$en_kucuk_ess_bulk[r],
          onceki$en_kucuk_ess_tail[r], onceki$iraksama[r], if (onceki$gecti[r]) "GEÇTİ" else "geçmedi")
  }
}
for (dn in denemeler[basla:length(denemeler)]) {
  t0 <- Sys.time()
  fit <- mod$sample(data = sv, chains = 4, parallel_chains = 4, iter_warmup = dn$w, iter_sampling = dn$s,
                    adapt_delta = dn$ad_d, seed = 20261217, init = 0.2, refresh = 0, show_messages = FALSE,
                    output_dir = file.path(cik, "stan_csv"))
  sure <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  yk <- yakinsama(fit)
  yk_tab[[length(yk_tab) + 1]] <- data.table(deneme = dn$ad, sure_sn = round(sure), en_buyuk_rhat = round(yk$rhat, 4),
                                             en_kucuk_ess_bulk = round(yk$bulk), en_kucuk_ess_tail = round(yk$tail),
                                             iraksama = yk$iraksama, gecti = yk$gecti)
  yaz_g("Uyum %s: %.0f sn; R̂ %.4f, bulk-ESS %.0f, tail-ESS %.0f, ıraksama %d -> %s",
        dn$ad, sure, yk$rhat, yk$bulk, yk$tail, yk$iraksama, if (yk$gecti) "GEÇTİ" else "geçmedi")
  if (yk$gecti) break
}
yk_tab <- rbindlist(yk_tab)
fwrite(yk_tab, file.path(cik, "02_yakinsama.csv"))
aile <- yk$oz[, .(n = .N, en_buyuk_rhat = round(max(rhat, na.rm = TRUE), 4), en_kucuk_ess_bulk = round(min(ess_bulk, na.rm = TRUE)),
                  en_kucuk_ess_tail = round(min(ess_tail, na.rm = TRUE))), by = .(aile = sub("\\[.*$", "", variable))]
fwrite(aile, file.path(cik, "03_aile_teshisi.csv"))
ust <- c("S_bar", "omega_S", "mu_rho", "omega_rho", "s_u", "s_v",
         "m_g", "tau_g", "delta_g", "sigma_eta", "sigma_eps", "nu", "S_g", "rho_g")
if (!yk$gecti) {
  t_oz <- as.data.table(fit$summary(ust, "mean", "rhat", "ess_bulk", "ess_tail"))
  t_oz[, g := suppressWarnings(as.integer(sub("^.*\\[([0-9]+)\\]$", "\\1", variable)))]
  t_oz <- merge(t_oz, v$gruplar[, .(g, patojen, grup)], by = "g", all.x = TRUE)[order(-rhat)]
  fwrite(t_oz, file.path(cik, "06_teshis_e1.csv"))
  writeLines(c(gunluk, "", "DURDU: yakınsama kuralı ön kayıttaki üç denemede de sağlanmadı (E1, S-06).",
               "Bölüm 5.4: model düzeltme döngüsü kullanıcıya sorulur."), file.path(cik, "00_ozet.txt"))
  stop("Yakınsama kuralı sağlanmadı; kullanıcıya sorulacak.")
}

# ---- 6. Dondurulmuş sonsal ---------------------------------------------------------------------
dondur <- fit$draws(variables = c(ust, "u_raw", "v_raw"), format = "draws_matrix")
saveRDS(list(cekilisler = dondur, seri = v$seri, gruplar = v$gruplar, ulkeler = v$ulkeler,
             model = "stan/temel_model_e1.stan", tohum = 20261217, deneme = yk_tab[.N, deneme]),
        file.path(cik, "dondurulmus_sonsal.rds"))
ust_oz <- as.data.table(fit$summary(ust, "mean", "sd", ~quantile(.x, c(.05, .5, .95)), "rhat", "ess_bulk", "ess_tail"))
ust_oz[, g := suppressWarnings(as.integer(sub("^.*\\[([0-9]+)\\]$", "\\1", variable)))]
ust_oz <- merge(ust_oz, v$gruplar[, .(g, patojen, grup)], by = "g", all.x = TRUE)
fwrite(ust_oz, file.path(cik, "04_ust_parametreler.csv"))

# ---- 5. Önsel duyarlılığı (×0,5 ve ×2) -------------------------------------------------------
mod_o <- cmdstan_model(file.path(kok, "stan", "temel_model_e1_onsel.stan"), stanc_options = list("O1"), quiet = TRUE)
son <- denemeler[[match(yk_tab[.N, deneme], vapply(denemeler, `[[`, "", "ad"))]]
duy <- list(data.table(onsel_k = 1, as.data.table(fit$summary(ust, "mean", "sd"))))
for (k in c(0.5, 2)) {
  f_k <- mod_o$sample(data = c(sv, list(onsel_k = k)), chains = 4, parallel_chains = 4, iter_warmup = son$w,
                      iter_sampling = son$s, adapt_delta = son$ad_d, seed = 20261217, init = 0.2, refresh = 0,
                      show_messages = FALSE, output_dir = file.path(cik, "stan_csv"))
  yk_k <- yakinsama(f_k)
  yaz_g("Önsel duyarlılığı k = %.1f: R̂ %.4f, bulk-ESS %.0f, tail-ESS %.0f, ıraksama %d", k, yk_k$rhat, yk_k$bulk, yk_k$tail, yk_k$iraksama)
  duy[[length(duy) + 1]] <- data.table(onsel_k = k, as.data.table(f_k$summary(ust, "mean", "sd")))
}
duy <- rbindlist(duy)
duy_g <- dcast(duy, variable ~ onsel_k, value.var = c("mean", "sd"))
setnames(duy_g, gsub("\\.", "_", names(duy_g)))
duy_g[, fark_05_sd := (mean_0_5 - mean_1) / sd_1][, fark_2_sd := (mean_2 - mean_1) / sd_1]
fwrite(duy_g, file.path(cik, "05_onsel_duyarliligi.csv"))
yaz_g("Önsel duyarlılığı: sonsal ortalamaların ana modele göre farkı (ana modelin sonsal SS'si cinsinden): ×0,5 en büyük |fark| %.2f, ×2 en büyük |fark| %.2f",
      max(abs(duy_g$fark_05_sd)), max(abs(duy_g$fark_2_sd)))

# ---- Oturum ------------------------------------------------------------------------------------
writeLines(gunluk, file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/07_temel_model.R  Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M")),
             "Tohum: 20261217", sprintf("CmdStan %s", cmdstan_version()), capture.output(sessionInfo())),
           file.path(cik, "99_oturum_07.txt"))
unlink(file.path(cik, "stan_csv"), recursive = TRUE)     # ham Stan çıktıları büyük; özetler ve dondurulmuş sonsal saklanır
dosyalar <- setdiff(list.files(cik), "SHA256SUMS_07.txt")
writeLines(sprintf("%s  %s", vapply(dosyalar, function(f) digest(file = file.path(cik, f), algo = "sha256"), ""), dosyalar),
           file.path(cik, "SHA256SUMS_07.txt"))
