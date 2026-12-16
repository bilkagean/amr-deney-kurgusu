# R/kopru_makale_yontemi.R  (Ç-13)
# Makalenin (Bölüm A) kestiricilerinin R betiği. Köprü analizleri (Ç-04–Ç-06) ve Ek-1 K-testleri (K1–K6) bu
# işlevleri kullanır. Tanımlar: makale Yöntem bölümü / yöntem rehberi Bölüm 3–7, 9, 11 ve revizyon planı Ek A–B
# (yalnız yöntem ve kilitli eşikler; makalenin sayısal sonuçları kullanılmaz — CLAUDE.md kural 2).
# Girdi biçimi: data.table (iso3, patojen, grup, seri, yil, N, R); seri = ülke × grup.

suppressMessages(library(data.table))

# ---- Değişimler -----------------------------------------------------------------------------
# h yıllık değişimler: iki uç gözlenmiş; d = p1 - p0; s = p0q0/n0 + p1q1/n1 (rehber Bölüm 3).
# dahil: iki yılda n >= n_min ve p0_min <= p0 < p0_max (makale ölçütleri, Ek A madde 3).
# uc_bas/uc_son: iki ucun da içinde olması gereken yıl aralığı; t0_min: başlangıç yılı alt sınırı.
degisimler <- function(dt, h_set, uc_bas, uc_son, t0_min = NULL, n_min = 30, p0_min = 0.05, p0_max = 0.70) {
  x <- dt[N > 0 & yil >= uc_bas & yil <= uc_son, .(iso3, patojen, grup, seri, yil, n = N, r = R)]
  out <- rbindlist(lapply(h_set, function(h) {
    a <- x[, .(iso3, patojen, grup, seri, t0 = yil, n0 = n, r0 = r)]
    b <- x[, .(seri, t0 = yil - h, t1 = yil, n1 = n, r1 = r)]
    m <- merge(a, b, by = c("seri", "t0"))
    m[, h := h]
  }))
  if (!is.null(t0_min)) out <- out[t0 >= t0_min]
  out[, `:=`(p0 = r0 / n0, p1 = r1 / n1)]
  out <- out[n0 >= n_min & n1 >= n_min & p0 >= p0_min & p0 < p0_max]
  out[, `:=`(d = p1 - p0, pq0 = p0 * (1 - p0))]
  out[, s := pq0 / n0 + p1 * (1 - p1) / n1]
  out[]
}

# ---- Binom aralığı kapsaması (rehber Bölüm 3) ----------------------------------------------
binom_kapsama <- function(x) mean(abs(x$d) <= 1.96 * sqrt(x$s))

# ---- Yalın model: tür başına N, moment kestirimi (Bölüm 4) ---------------------------------
N_moment <- function(x, by = "patojen") {
  x[, .(N = sum(h * pq0) / sum(d^2 - s), degisim = .N), by = by]
}
# Tek sabitli aralık: Var(d) = s + p0q0 h / N_tür; z = d / sqrt(Var)  (Bölüm 4–5)
tek_sabit_z <- function(x, Ntab) {
  m <- merge(x, Ntab[, .(patojen, N_sabit = N)], by = "patojen")
  m[, v := s + pq0 * h / N_sabit]
  m[, z := d / sqrt(v)]
  m[]
}
tek_sabit_ozet <- function(m) list(sd_z = sd(m$z), kapsama = mean(abs(m$z) <= 1.96), n = nrow(m))

# ---- β üssü: Gauss (ve Student-t) en çok olabilirlik (Bölüm 6) ------------------------------
# v = s + exp(a_tür) * h * (p0q0)^β ; L-BFGS-B, β ∈ [-1, 4]
beta_ml <- function(x, student_t = FALSE) {
  tur <- factor(x$patojen); K <- nlevels(tur); ti <- as.integer(tur)
  a0 <- log(pmax(tapply(x$d^2 - x$s, tur, mean) / tapply(x$h * x$pq0, tur, mean), 1e-6))
  nll <- function(par) {
    a <- par[seq_len(K)]; b <- par[K + 1L]
    v <- x$s + exp(a[ti]) * x$h * x$pq0^b
    if (!student_t) return(0.5 * sum(log(v) + x$d^2 / v))
    nu <- 2 + exp(par[K + 2L]); sc <- sqrt(v * (nu - 2) / nu)
    -sum(dt(x$d / sc, df = nu, log = TRUE) - log(sc))
  }
  p0 <- c(a0, 1, if (student_t) log(8))
  lo <- c(rep(-30, K), -1, if (student_t) log(0.1)); hi <- c(rep(30, K), 4, if (student_t) log(200))
  o <- optim(p0, nll, method = "L-BFGS-B", lower = lo, upper = hi)
  list(beta = o$par[K + 1L], yakinsama = o$convergence, nu = if (student_t) 2 + exp(o$par[K + 2L]) else NA_real_)
}

# ---- Ülke kümesi bootstrap (Bölüm 7) ---------------------------------------------------------
# f(veri) -> sayısal vektör. İki kez çekilen ülke iki kez sayılır (yeni ülke kimliğiyle).
ulke_bootstrap <- function(x, f, B = 2000L, tohum) {
  set.seed(tohum)
  parca <- split(x, by = "iso3", keep.by = TRUE); ul <- names(parca)
  t(replicate(B, {
    u <- sample(ul, length(ul), replace = TRUE)
    xb <- rbindlist(lapply(seq_along(u), function(k) {
      p <- copy(parca[[u[k]]])
      set(p, j = "iso3", value = paste0(u[k], "#", k))
      if ("seri" %in% names(p)) set(p, j = "seri", value = paste0(p$seri, "#", k))
      p
    }))
    f(xb)
  }))
}
ga <- function(v, lv = 0.95) unname(quantile(v, c((1 - lv) / 2, 1 - (1 - lv) / 2), na.rm = TRUE))

# ---- Birlikte hareket: üç yıllık ölçünlenmiş değişim korelasyonu (Bölüm 9) ---------------------
# x = (p1 - p0)/sqrt(p0q0); iki uçta n >= 200 ve 0,03 <= p0 <= 0,97; aynı grup ve başlangıç yılında
# ülkeler ortalaması çıkarılır (>= 8 ülke); grup çifti başına ülke–yıllar boyunca Pearson (>= 80 ortak gözlem);
# aynı tür farklı sınıflar ve farklı türler; karar ölçüsü havuzlanmış korelasyon (S-12, K5 kararı B).
birlikte_hareket <- function(dt, uc_bas, uc_son, t0_min = NULL) {
  x <- degisimler(dt, 3L, uc_bas, uc_son, t0_min = t0_min, n_min = 200, p0_min = 0.03, p0_max = 0.9700001)
  x[, xs := d / sqrt(pq0)]
  x[, gk := paste(patojen, grup, sep = " | ")]
  x[, n_ul := uniqueN(iso3), by = .(gk, t0)]
  x <- x[n_ul >= 8]
  x[, xs := xs - mean(xs), by = .(gk, t0)]
  w <- dcast(x, iso3 + t0 ~ gk, value.var = "xs")
  gr <- setdiff(names(w), c("iso3", "t0")); tur <- sub(" \\|.*$", "", gr)
  r <- list()
  for (i in seq_along(gr)) for (j in seq_along(gr)) if (i < j) {
    ok <- !is.na(w[[gr[i]]]) & !is.na(w[[gr[j]]])
    if (sum(ok) >= 80) r[[length(r) + 1L]] <- data.table(a = gr[i], b = gr[j], ayni_tur = tur[i] == tur[j],
                                                        n = sum(ok), r = cor(w[[gr[i]]][ok], w[[gr[j]]][ok]))
  }
  r <- rbindlist(r)
  # S-12 (K5, kullanıcı kararı B, 17.12.2026): 15 ülkede çift başına >= 80 ortak gözlem karşılanmadığından
  # karar ölçüsü HAVUZLANMIŞ korelasyondur: aynı türün farklı sınıflarındaki bütün (x_a, x_b) çiftleri
  # (iki yönlü, simetrik) tek bir Pearson korelasyonunda; farklı türlerdekiler ayrı birinde.
  # Çift başına korelasyonlar (>= 80 ortak gözlem olanlar) betimsel olarak döndürülür.
  havuz <- function(ayni) {
    st <- list()
    for (i in seq_along(gr)) for (j in seq_along(gr)) if (i != j && (tur[i] == tur[j]) == ayni) {
      ok <- !is.na(w[[gr[i]]]) & !is.na(w[[gr[j]]])
      if (any(ok)) st[[length(st) + 1L]] <- cbind(w[[gr[i]]][ok], w[[gr[j]]][ok])
    }
    if (!length(st)) return(c(r = NA_real_, n = 0))
    m <- do.call(rbind, st); c(r = cor(m[, 1], m[, 2]), n = nrow(m) / 2)
  }
  hi <- havuz(TRUE); ha <- havuz(FALSE)
  list(cift = r, tur_ici = unname(hi["r"]), turler_arasi = unname(ha["r"]),
       n_tur_ici = unname(hi["n"]), n_turler_arasi = unname(ha["n"]),
       cift_ort_tur_ici = if (nrow(r)) mean(r[ayni_tur == TRUE, r]) else NA_real_,
       cift_ort_turler_arasi = if (nrow(r)) mean(r[ayni_tur == FALSE, r]) else NA_real_)
}

# ---- Ki-kare eğilim (Cochran-Armitage) ve sonraki yön (Bölüm 11) ------------------------------
cochran_armitage_z <- function(n, r, t = seq_along(n) - (length(n) + 1) / 2) {
  pb <- sum(r) / sum(n); T <- sum(t * (r - n * pb)); V <- pb * (1 - pb) * (sum(n * t^2) - sum(n * t)^2 / sum(n))
  if (!is.finite(V) || V <= 0) return(NA_real_)
  T / sqrt(V)
}
# Eğilim yılları (5 yıl, hepsi gözlenmiş) içinde anlamlı (|z| > 1,96) serilerde, son eğilim yılından hedef yıla
# değişimin eğilimle aynı yönde olma payı; taban oranı ve anlamsız eğilimlerdeki uyum yanında.
egilim_sonraki_yon <- function(dt, egilim_yillari, hedef_yil) {
  son <- max(egilim_yillari)
  e <- dt[yil %in% egilim_yillari & N > 0, .(k = .N, z = if (.N == length(egilim_yillari)) cochran_armitage_z(N[order(yil)], R[order(yil)]) else NA_real_),
          by = .(iso3, patojen, grup, seri)][k == length(egilim_yillari) & is.finite(z)]
  p_son <- dt[yil == son & N > 0, .(seri, p_son = R / N)]
  p_hed <- dt[yil == hedef_yil & N > 0, .(seri, p_hed = R / N)]
  e <- merge(merge(e, p_son, by = "seri"), p_hed, by = "seri")
  e[, `:=`(anlamli = abs(z) > 1.96, yon_egilim = sign(z), yon_sonra = sign(p_hed - p_son))]
  a <- e[anlamli == TRUE]
  taban <- a[, mean(yon_egilim > 0)] * e[, mean(yon_sonra > 0)] + a[, mean(yon_egilim < 0)] * e[, mean(yon_sonra < 0)]
  list(seri = e, uyum = mean(a$yon_egilim == a$yon_sonra), n_anlamli = nrow(a), n_seri = nrow(e),
       taban = taban, uyum_anlamsiz = e[anlamli == FALSE, mean(yon_egilim == yon_sonra)])
}

# ---- İma edilen N (Ek B) -------------------------------------------------------------------------
# V(g,h) = h σ²_η,g + 2 σ²_ε,g ν_g/(ν_g − 2) + h² (δ_g² + s_u² + s_v²)   [son terim: eğilim dâhil]
# N(h) = Σ_s h p_s q_s / Σ_s (p_s q_s)² V(g(s), h);  toplam makalenin dahil etme ölçütlerine uyan seri–yıllarda.
ima_edilen_N <- function(cek, x, egilim_dahil = TRUE) {
  # cek: list(sigma_eta, sigma_eps, nu, delta, s_u, s_v) grup vektörleri (g sırası) ve skalerler; x: degisimler (g sütunlu)
  if (any(cek$nu[unique(x$g)] <= 2)) return(NA_real_)   # Student-t varyansı tanımsız
  V <- x$h * cek$sigma_eta[x$g]^2 + 2 * cek$sigma_eps[x$g]^2 * cek$nu[x$g] / (cek$nu[x$g] - 2)
  if (egilim_dahil) V <- V + x$h^2 * (cek$delta[x$g]^2 + cek$s_u^2 + cek$s_v^2)
  sum(x$h * x$pq0) / sum(x$pq0^2 * V)
}
