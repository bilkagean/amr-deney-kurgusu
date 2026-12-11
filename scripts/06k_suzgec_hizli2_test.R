# 06k_suzgec_hizli2_test.R
# Uygulama notu U-03 doğrulaması: R/suzgec_hizli2.cpp (kesin BINV + Hörmann 1993 BTRS Binom + xoshiro256++)
# 1) Kesin Binom(N, p) dağılım kontrolü: 12 farklı (N, p) çiftinde 200.000'er çekilişle ki-kare / ortalama / varyans testi.
# 2) 15 ve 30 ülkeli yapay veride mevcut R/suzgec_hizli.cpp ile birebir hız ve sayısal denklik testi (yalnız yapay veri!).

set.seed(20261220)
suppressMessages({ library(data.table); library(digest); library(Rcpp); library(parallel) })
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
for (s in readLines(file.path(kok, "data", "raw", "SHA256SUMS.txt"))) {
  h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
  if (digest(file = file.path(kok, "data", "raw", f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
}
cik <- file.path(kok, "output", "06h_hiz_olcumu")
dir.create(cik, showWarnings = FALSE, recursive = TRUE)

sourceCpp(file.path(kok, "R", "suzgec_hizli.cpp"))
sourceCpp(file.path(kok, "R", "suzgec_hizli2.cpp"))

# ---- 1. Kesin Binom(N, p) dağılım testi ----------------------------------------------------------
durumlar <- data.table(
  N = c(1L, 5L, 15L, 30L, 100L, 100L, 500L, 1000L, 5000L, 1000L, 500L, 20000L),
  p = c(0.01, 0.20, 0.50, 0.05, 0.08, 0.25, 0.015, 0.50, 0.001, 0.92, 0.85, 0.30)
)
REPS <- 200000L
bin_oz <- rbindlist(lapply(seq_len(nrow(durumlar)), function(i) {
  n <- durumlar$N[i]; p <- durumlar$p[i]
  x <- test_rbinom_hizli2(REPS, n, p, 20261220 + i)
  mu <- n * p; va <- n * p * (1 - p)
  z_ort <- (mean(x) - mu) / sqrt(va / REPS)
  sd_orani <- sd(x) / sqrt(va)
  # Ki-kare: en az 20 beklenen sayımlı kutularda kesin Binom olasılıklarına karşı
  br <- unique(c(-0.5, unique(qbinom(seq(0.05, 0.95, by = 0.05), n, p)) + 0.5, n + 0.5))
  if (length(br) < 3) br <- c(-0.5, 0.5, n + 0.5)
  obs <- as.numeric(table(cut(x, breaks = br, right = FALSE)))
  pr <- diff(pbinom(floor(br), n, p))
  keep <- pr * REPS >= 20
  chi_p <- if (sum(keep) >= 2) {
    o2 <- c(obs[keep], if (any(!keep)) sum(obs[!keep]) else NULL)
    p2 <- c(pr[keep], if (any(!keep)) sum(pr[!keep]) else NULL)
    p2 <- p2 / sum(p2)
    suppressWarnings(chisq.test(o2, p = p2)$p.value)
  } else NA_real_
  data.table(N = n, p = p, np = round(n * min(p, 1 - p), 2),
             ort_z = round(z_ort, 3), sd_orani = round(sd_orani, 4), chi2_p = round(chi_p, 4),
             min_x = min(x), max_x = max(x))
}))
cat("== 1. Kesin Binom(N, p) dağılım testi (her biri 200.000 çekiliş) ==\n")
print(bin_oz)
stopifnot(all(bin_oz$min_x >= 0 & bin_oz$max_x <= bin_oz$N))
stopifnot(all(abs(bin_oz$ort_z) < 4))
fwrite(bin_oz, file.path(cik, "08_suzgec_hizli2_binom_testi.csv"))

# ---- 2. 15 ve 30 ülkeli yapay veride hız ve sayısal denklik testi --------------------------------
yapay_test <- function(I_ULKE, n_cek = 20L, P = 1000L) {
  set.seed(20261215 + I_ULKE)
  G <- 26L; YILLAR <- 2005:2025; nY <- length(YILLAR)
  S <- I_ULKE * G
  ilk0 <- rep(0L, S); ilk0[seq_len(I_ULKE * 3)] <- 7L  # ilk 3 grup (Acinetobacter) 2012 başlangıç
  Nm <- matrix(round(exp(rnorm(S * nY, log(250), 1.0))), S, nY)
  Nm[Nm < 5] <- 5L; Nm[Nm > 20000] <- 20000L
  m <- rnorm(S, -1.5, 1.2); tau <- runif(S, 0.4, 1.2); ds <- rnorm(S, 0.02, 0.06)
  se <- runif(S, 0.08, 0.35); sp <- runif(S, 0.03, 0.25); nu <- runif(S, 4, 25)
  Rm <- matrix(0, S, nY); Om <- matrix(1L, S, nY)
  for (s in seq_len(S)) {
    mu <- m[s]
    for (j in (ilk0[s] + 1L):nY) {
      if (j > ilk0[s] + 1L) mu <- mu + ds[s] + rnorm(1, 0, se[s])
      th <- mu + sp[s] * rt(1, nu[s])
      Rm[s, j] <- rbinom(1, Nm[s, j], plogis(th))
    }
  }
  test0 <- match(2015L, YILLAR) - 1L

  # 1 çekiliş birebir karşılaştırma (aynı parametreler, bağımsız tohumlar)
  t1 <- system.time(r1 <- suzgec_hizli(ilk0, test0, Nm, Rm, Om, m, tau, ds, se, sp, nu, P, 1001))["elapsed"]
  t2 <- system.time(r2 <- suzgec_hizli2(ilk0, test0, Nm, Rm, Om, m, tau, ds, se, sp, nu, P, 2001))["elapsed"]

  idx <- which(col(r1$top) >= (test0 + 1L) & row(r1$top) >= 1L)
  E1 <- r1$top[idx]; SD1 <- sqrt(pmax(r1$top2[idx] - E1^2, 0))
  E2 <- r2$top[idx]; SD2 <- sqrt(pmax(r2$top2[idx] - E2^2, 0))
  ok <- SD1 > 1e-6 & SD2 > 1e-6

  # n_cek çekiliş seri (tek çekirdek çekirdek-sn) + 4 çekirdek paralel
  ts1 <- system.time(lapply(seq_len(n_cek), function(k)
    suzgec_hizli(ilk0, test0, Nm, Rm, Om, m, tau, ds, se, sp, nu, P, 3000 + k)))["elapsed"]
  ts2 <- system.time(lapply(seq_len(n_cek), function(k)
    suzgec_hizli2(ilk0, test0, Nm, Rm, Om, m, tau, ds, se, sp, nu, P, 4000 + k)))["elapsed"]
  tp2 <- system.time(mclapply(seq_len(n_cek), function(k)
    suzgec_hizli2(ilk0, test0, Nm, Rm, Om, m, tau, ds, se, sp, nu, P, 5000 + k), mc.cores = 4))["elapsed"]

  data.table(
    ulke = I_ULKE, seri = S, hucre = sum(ok),
    kor_E = round(cor(E1[ok], E2[ok]), 6),
    kor_SD = round(cor(SD1[ok], SD2[ok]), 6),
    ort_fark_SD = round(mean((E2[ok] - E1[ok]) / SD1[ok]), 5),
    medyan_SD_orani = round(median(SD2[ok] / SD1[ok]), 5),
    eski_tek_cek_sn = round(ts1 / n_cek, 4),
    yeni_tek_cek_sn = round(ts2 / n_cek, 4),
    hizlanma_kati = round(ts1 / ts2, 2),
    yeni_100cek_cekirdek_sn = round((ts2 / n_cek) * 100, 1),
    yeni_50cek_cekirdek_sn = round((ts2 / n_cek) * 50, 1),
    yeni_20cek_4cekirdek_sn = round(tp2, 2)
  )
}

cat("\n== 2. 15 ve 30 ülkeli yapay veri hız ve sayısal denklik testi ==\n")
res <- rbind(yapay_test(15L, 10L, 1000L), yapay_test(30L, 10L, 1000L))
print(res)
fwrite(res, file.path(cik, "08_suzgec_hizli2_hiz_denklik.csv"))

# 96.000 tekrar için kaba vCPU-saat özeti (15 ve 30 ülke ortalaması)
ort_100 <- mean(res$yeni_100cek_cekirdek_sn)
ort_50  <- mean(res$yeni_50cek_cekirdek_sn)
cat(sprintf("\nÖlçülen M3 çekirdek-saniye ortalaması (15 & 30 ülke): 100 çekiliş = %.1f sn, 50 çekiliş = %.1f sn\n", ort_100, ort_50))
cat(sprintf("96.000 tekrar yalnız süzgeç (M3 eşdeğeri): 100 çekiliş = %.0f çekirdek-saat, 50 çekiliş = %.0f çekirdek-saat\n",
            96000 * ort_100 / 3600, 96000 * ort_50 / 3600))
