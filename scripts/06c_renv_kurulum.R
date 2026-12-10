# 06c_renv_kurulum.R
# 6c: proje kütüphanesi ve sürüm kilidi (renv.lock)
# Kararlar: notlar/22 (6c.1 A, 6c.2 A, 6c.3 A; 10.12.2026)
#
# Ne yapar:
#   0. Tohum; ham veri SHA-256 denetimi; genel kütüphanenin parmak izi (önce).
#   1. renv'i geçici bir klasöre kurar (genel kütüphaneye değil) ve projede renv'i başlatır.
#   2. Şimdiye kadar kullanılan paketleri genel kütüphaneden, MEVCUT SÜRÜMLERİYLE proje
#      kütüphanesine kopyalar (renv::hydrate). Eksik bağımlılık varsa CRAN'dan gelir.
#   3. Yeni paketleri CRAN'dan, notlar/22'de yazan sürümlerle kurar; bayesplot ve loo'yu
#      CRAN sürümüne çeker.
#   4. Sürümleri denetler; renv.lock yazar (type = "all").
#   5. output/06c_ortam/: paket listesi, CmdStan sürümü, oturum bilgisi, SHA-256.
#   6. Genel kütüphanenin değişmediğini denetler.
# Hiçbir veri okunmaz (yalnız ham dosyaların SHA-256'sı). Hiçbir analiz yapılmaz.
#
# Düzeltme (10.12.2026, ilk çalıştırma): renv::snapshot(type = "all", library = proje) R ile gelen
# önerilen paketleri (nnet vb.) bulamadığı için durdu; paketler kurulmuştu. Kayıt artık istenen
# paketler ve bağımlılıkları için, iki kütüphaneden yapılır; init force = TRUE ile yinelenebilir.
#
# Yan etkiler (bilerek):
#   - Proje köküne .Rprofile, renv/ ve renv.lock yazılır. Bundan sonra bu klasörde
#     çalışan her R oturumu proje kütüphanesini kullanır.
#   - renv paketleri kullanıcı önbelleğinde tutar (~/Library/Caches/org.R-project.R/R/renv).

set.seed(20261211)

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
CRAN <- "https://cloud.r-project.org"
STAN <- "https://stan-dev.r-universe.dev"
options(repos = c(CRAN = CRAN, STAN = STAN), renv.consent = TRUE)

# Genel kütüphane = R'ın kurulum klasöründeki kütüphane. .libPaths() ve .Library kullanılmaz:
# renv etkinken ilk yol proje kütüphanesidir ve .Library yerine renv'in "sandbox"ı (yalnız
# R ile gelen paketler) konur.
genel_kutuphane <- normalizePath(file.path(R.home(), "library"))
cikti <- file.path(kok, "output", "06c_ortam")
dir.create(cikti, recursive = TRUE, showWarnings = FALSE)

# ---- 0. Ham veri SHA-256 (CLAUDE.md) ----------------------------------------------------
stopifnot(requireNamespace("digest", quietly = TRUE))
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest::digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
  cat("SHA-256 tamam:", liste, "\n")
}
sha_kontrol(file.path(kok, "data", "raw", "SHA256SUMS.txt"), file.path(kok, "data", "raw"))

genel_iz <- function() {
  ip <- installed.packages(lib.loc = genel_kutuphane)[, c("Package", "Version")]
  digest::digest(ip[order(ip[, "Package"]), ], algo = "sha256")
}
genel_iz_once <- genel_iz()

# ---- 1. renv: geçici klasöre kur, projede başlat ----------------------------------------
gecici <- file.path(tempdir(), "renv_bootstrap"); dir.create(gecici, showWarnings = FALSE)
# İlk çalıştırmada renv yoktur: geçici klasöre kurulur. Proje zaten renv altındaysa
# (.Rprofile etkin) renv proje kütüphanesinden yüklüdür; bu adım atlanır.
if ("renv" %in% loadedNamespaces()) {
  library(renv)
} else {
  install.packages("renv", lib = gecici, repos = CRAN)
  library(renv, lib.loc = gecici)
}
stopifnot(as.character(packageVersion("renv")) == "1.3.1")
renv::init(project = kok, bare = TRUE, restart = FALSE, load = TRUE, force = TRUE)
proje_kutuphane <- renv::paths$library(project = kok)
cat("Proje kütüphanesi:", proje_kutuphane, "\n")

# ---- 2. Kullanılan paketler, mevcut sürümleriyle ----------------------------------------
eski <- c("data.table", "readxl", "digest", "knitr", "ggplot2", "lme4",
          "future", "future.apply", "posterior", "cmdstanr")
beklenen_eski <- installed.packages(lib.loc = genel_kutuphane)[eski, "Version"]
renv::hydrate(packages = eski, library = proje_kutuphane, sources = genel_kutuphane,
              update = FALSE, prompt = FALSE, project = kok)

# ---- 3. Yeni paketler (notlar/22, Bölüm 3; sürümler 10.12.2026 CRAN) ----------------------
yeni <- c(glmmTMB = "1.1.15.2", fixest = "0.14.2", did = "2.5.1", clubSandwich = "0.7.1",
          sandwich = "3.1-3", lmtest = "0.9-40", forecast = "9.0.2", strucchange = "1.6-0",
          geepack = "1.3.13", metafor = "5.2-1", AMR = "3.1.0",
          bayesplot = "1.17.0", loo = "2.10.1")
renv::install(paste0(names(yeni), "@", yeni), library = proje_kutuphane,
              prompt = FALSE, project = kok)

# ---- 4. Denetim ve renv.lock ------------------------------------------------------------
ip <- installed.packages(lib.loc = proje_kutuphane)[, "Version"]
fark_eski <- eski[ip[eski] != beklenen_eski[eski]]
fark_yeni <- names(yeni)[ip[names(yeni)] != yeni]
if (length(fark_eski)) stop("Mevcut sürümden farklı kuruldu: ", paste(fark_eski, collapse = ", "))
if (length(fark_yeni)) stop("İstenen sürümden farklı kuruldu: ", paste(fark_yeni, collapse = ", "))
cat("Sürüm denetimi tamam.\n")
# Kayıt: proje kütüphanesindeki her paket + R ile gelen önerilen paketler (nnet, survival, ...;
# renv'in sandbox'ı = .Library). snapshot.type "all" projenin ayarına da yazılır; böylece
# renv::status() henüz betiklerde çağrılmayan paketler için uyarı vermez.
renv::settings$snapshot.type("all", project = kok)
renv::snapshot(project = kok, library = c(proje_kutuphane, .Library), type = "all", prompt = FALSE)
stopifnot(isTRUE(renv::status(project = kok)$synchronized))

# ---- 5. Ortam kaydı ----------------------------------------------------------------------
ipt <- as.data.frame(installed.packages(lib.loc = proje_kutuphane, fields = "Repository")[, c("Package", "Version", "Repository")])
ipt$istenen <- ifelse(ipt$Package %in% c(eski, names(yeni)), "evet", "bağımlılık")
write.csv(ipt[order(ipt$Package), ], file.path(cikti, "paketler.csv"), row.names = FALSE)

writeLines(c(
  paste("CmdStan sürümü:", cmdstanr::cmdstan_version()),
  paste("CmdStan yolu:", cmdstanr::cmdstan_path()),
  paste("cmdstanr:", ip[["cmdstanr"]]),
  "Not: renv CmdStan'i kaydetmez; bu dosya renv.lock ile birlikte kilitlenir (6e)."
), file.path(cikti, "cmdstan_surum.txt"))

genel_iz_sonra <- genel_iz()
writeLines(c(
  paste("Tarih:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  "Tohum: 20261211",
  paste("Genel kütüphane değişti mi:", genel_iz_once != genel_iz_sonra),
  paste("Proje kütüphanesindeki paket sayısı:", nrow(ipt)),
  "", capture.output(sessionInfo())
), file.path(cikti, "99_oturum_06c.txt"))
if (genel_iz_once != genel_iz_sonra) stop("Genel kütüphane değişti; beklenmiyordu.")

sha_cikti <- c(file.path(kok, "renv.lock"), file.path(cikti, c("paketler.csv", "cmdstan_surum.txt")))
writeLines(sprintf("%s  %s", vapply(sha_cikti, function(f) digest::digest(file = f, algo = "sha256"), ""),
                   sub(paste0("^", kok, "/"), "", sha_cikti)),
           file.path(cikti, "SHA256SUMS_06c.txt"))
cat("Bitti. Paket sayısı:", nrow(ipt), "\n")
