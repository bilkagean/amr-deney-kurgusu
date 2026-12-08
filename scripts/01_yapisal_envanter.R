# 01_yapisal_envanter.R
# Aşama 1, adım 1–2 (Rehber 02; B27 adım 2–3): ham dosyaların yapısal envanteri.
# Test YOK. Sonuç değişkeni özetlenmez: sayısal sütunlarda yalnız tür, eksik sayısı,
# sayıya çevrilemeyen işaretler verilir; değer dağılımı, ortalama, min–maks yazılmaz
# (yıl sütunları hariç). Kategorik sütunlarda değer listesi ve sıklıklar verilir.
#
# Kullanım (proje kökünden):  Rscript scripts/01_yapisal_envanter.R

set.seed(20261208)
suppressPackageStartupMessages({
  library(data.table)
  library(digest)
})

kok    <- getwd()
ham    <- file.path(kok, "data", "raw")
cikti  <- file.path(kok, "output", "01_yapisal_envanter")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

# ---- 1. SHA-256 doğrulaması (CLAUDE.md kural 1) ----
sat <- readLines(file.path(ham, "SHA256SUMS.txt"))
beklenen <- data.table(sha256 = sub("^([0-9a-f]{64}).*$", "\\1", sat),
                       dosya  = trimws(sub("^[0-9a-f]{64}\\s+", "", sat)))
beklenen[, gercek := vapply(dosya, function(f) digest(file = file.path(ham, f), algo = "sha256"), "")]
beklenen[, uyumlu := sha256 == gercek]
fwrite(beklenen[, .(dosya, uyumlu, sha256)], file.path(cikti, "00_sha256_kontrol.csv"))
if (!all(beklenen$uyumlu)) stop("SHA-256 uyuşmazlığı: ham veri değişmiş olabilir.")

# ---- 2. Sütun envanteri fonksiyonu ----
yil_adi   <- "^(year|yil|time|yr)$"
eksik_tok <- c("", "NA", "N/A", "NULL", "-", ".", "NaN")

sayi_mi <- function(x) {
  y <- suppressWarnings(as.numeric(x))
  !is.na(y)
}

sutun_envanteri <- function(dt, ad) {
  satirlar <- lapply(names(dt), function(s) {
    v   <- as.character(dt[[s]])
    na  <- is.na(v)
    bos <- !na & trimws(v) == ""
    dolu <- v[!na & !bos]
    sayi <- sayi_mi(dolu)
    oran_sayi <- if (length(dolu)) mean(sayi) else NA_real_
    sayi_disi <- dolu[!sayi]
    tok <- if (length(sayi_disi) && oran_sayi > 0.5) {
      tt <- sort(table(sayi_disi), decreasing = TRUE)
      paste(sprintf("%s(%d)", names(tt)[seq_len(min(10, length(tt)))],
                    as.integer(tt)[seq_len(min(10, length(tt)))]), collapse = "; ")
    } else ""
    tur <- if (is.na(oran_sayi)) "bos" else if (oran_sayi >= 0.9) {
      if (all(abs(as.numeric(dolu[sayi]) - round(as.numeric(dolu[sayi]))) < 1e-9)) "tamsayi" else "ondalik"
    } else "karakter"
    yil_aralik <- if (grepl(yil_adi, s, ignore.case = TRUE) && tur == "tamsayi") {
      paste(range(as.integer(dolu[sayi])), collapse = "–")
    } else ""
    data.table(dosya = ad, sutun = s, r_sinifi = class(dt[[s]])[1], cikarilan_tur = tur,
               n = length(v), n_NA = sum(na), n_bos = sum(bos),
               n_farkli = uniqueN(dolu), sayiya_cevrilen_oran = round(oran_sayi, 4),
               sayi_disi_isaretler = tok, yil_araligi = yil_aralik)
  })
  rbindlist(satirlar)
}

# Kategorik sütunların değer listesi (karakter türü, ≤ 400 farklı değer)
# Kişisel veri ya da serbest metin içeren sütunların değerleri yazılmaz (drroutine: pi.name, pi.email, who.comments)
kisisel <- "(^|\\.)(pi\\.name|pi\\.email|name|email|e\\.mail|comments)$"

kategori_listesi <- function(dt, env, ad) {
  kat <- env[cikarilan_tur == "karakter" & n_farkli <= 400 &
               !grepl(kisisel, sutun, ignore.case = TRUE), sutun]
  rbindlist(lapply(kat, function(s) {
    tt <- dt[, .N, by = c(s)]
    setnames(tt, s, "deger")
    tt[, `:=`(dosya = ad, sutun = s, deger = as.character(deger))]
    setorder(tt, -N)
    tt[, .(dosya, sutun, deger, N)]
  }))
}

# ---- 3. Dosyalar ----
csvler <- c("atlas_official_2026-12-01.csv",
            "GLASS_AMR_timeseries_all_2026-12-02.csv",
            "dis-veriler/compiled_WHO_GLASS_2022.csv",
            "dis-veriler/resistmap_data.csv",
            "dis-veriler/summary_AMR_filtered.csv")

genel <- list(); envler <- list(); katlar <- list()

for (f in csvler) {
  # Her şey karakter okunur: "-" gibi işaretler sayıya zorlanmadan görülür
  dt <- fread(file.path(ham, f), colClasses = "character", encoding = "UTF-8",
              na.strings = NULL)
  ad <- basename(f)
  env <- sutun_envanteri(dt, ad)
  genel[[ad]]  <- data.table(dosya = ad, satir = nrow(dt), sutun = ncol(dt),
                             tam_yinelenen_satir = sum(duplicated(dt)))
  envler[[ad]] <- env
  katlar[[ad]] <- kategori_listesi(dt, env, ad)
}

# .rda: içindeki nesneler
rda_env <- new.env()
rda_nes <- load(file.path(ham, "dis-veriler/drroutine.rda"), envir = rda_env)
for (o in rda_nes) {
  x <- get(o, envir = rda_env)
  ad <- paste0("drroutine.rda::", o)
  if (is.data.frame(x)) {
    dt <- as.data.table(x)
    env <- sutun_envanteri(dt, ad)
    genel[[ad]]  <- data.table(dosya = ad, satir = nrow(dt), sutun = ncol(dt),
                               tam_yinelenen_satir = sum(duplicated(dt)))
    envler[[ad]] <- env
    katlar[[ad]] <- kategori_listesi(dt, env, ad)
  } else {
    genel[[ad]] <- data.table(dosya = ad, satir = NA_integer_, sutun = NA_integer_,
                              tam_yinelenen_satir = NA_integer_)
    cat(ad, ": data.frame değil, sınıf =", class(x), "\n")
  }
}

fwrite(rbindlist(genel),  file.path(cikti, "01_dosya_ozet.csv"))
fwrite(rbindlist(envler), file.path(cikti, "02_sutun_envanteri.csv"))
fwrite(rbindlist(katlar, fill = TRUE), file.path(cikti, "03_kategori_degerleri.csv"))

writeLines(c(paste("Tohum: 20261208"), capture.output(sessionInfo())),
           file.path(cikti, "99_oturum.txt"))
cat("Bitti:", cikti, "\n")
