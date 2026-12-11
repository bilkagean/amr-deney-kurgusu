#!/usr/bin/env bash
# E4 Bulut Kurulum Kontrolü (teori1453, us-central1-a)
# YALNIZ YAZILIM KURULUMU VE SÜRÜM DOĞRULAMASI — HİÇBİR VERİ DOSYASI KULLANILMAZ.
set -euo pipefail

LOG="/opt/amr/e4_kurulum.log"
sudo mkdir -p /opt/amr/rlib /opt/amr/cmdstan /opt/amr/precompiled /opt/amr/work
sudo chown -R "$(whoami):$(whoami)" /opt/amr

exec > >(tee -a "$LOG") 2>&1
echo "=== E4 Kurulum Başlangıcı: $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
uname -a
lscpu | grep -E "Model name|CPU\(s\)|Thread|Core" || true

# 1. Sistem paketleri ve CRAN R deposu (Ubuntu 24.04 noble)
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y -qq --no-install-recommends \
  software-properties-common dirmngr gnupg ca-certificates curl wget git \
  build-essential g++ gfortran cmake make pkg-config \
  libcurl4-openssl-dev libssl-dev libxml2-dev \
  libfontconfig1-dev libharfbuzz-dev libfribidi-dev \
  libfreetype6-dev libpng-dev libtiff5-dev libjpeg-dev \
  libnlopt-dev libglpk-dev libgsl-dev libopenblas-dev liblapack-dev \
  libomp-dev libicu-dev libz-dev

wget -qO- https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc \
  | sudo tee /etc/apt/trusted.gpg.d/cran_ubuntu_key.asc >/dev/null
echo "deb https://cloud.r-project.org/bin/linux/ubuntu noble-cran40/" \
  | sudo tee /etc/apt/sources.list.d/cran.list >/dev/null
sudo apt-get update -qq

# R 4.5.1 varsa tam sürümü kur, yoksa CRAN'daki güncel 4.5.x'i kur (SIGPIPE'sız)
R_VER=$(apt-cache madison r-base-core | awk '$3 ~ /^4\.5\.1-/ && !found {print $3; found=1}')
if [ -n "$R_VER" ]; then
  echo "Tam R 4.5.1 paketi bulundu: $R_VER"
  sudo apt-get install -y -qq "r-base-core=$R_VER" "r-base-dev=$R_VER"
else
  echo "Uyarı: CRAN deposunda tam 4.5.1 bulunamadı; güncel r-base kuruluyor:"
  apt-cache madison r-base-core | awk 'NR <= 5'
  sudo apt-get install -y -qq r-base r-base-dev
fi

R --version | awk 'NR <= 2'

# 2. Sistem geneli R kütüphanesi + renv.lock paket kurulumu (Posit binary + renv::restore)
cat << 'EOF' | sudo tee /etc/R/Renviron.site >/dev/null
R_LIBS_SITE=/opt/amr/rlib:/usr/local/lib/R/site-library:/usr/lib/R/site-library:/usr/lib/R/library
CMDSTAN=/opt/amr/cmdstan/cmdstan-2.40.0
EOF

cat << 'EOF' | sudo tee /etc/profile.d/amr_env.sh >/dev/null
export R_LIBS_SITE=/opt/amr/rlib:/usr/local/lib/R/site-library:/usr/lib/R/site-library:/usr/lib/R/library
export CMDSTAN=/opt/amr/cmdstan/cmdstan-2.40.0
EOF

cp ~/e4_staging/renv.lock /opt/amr/work/renv.lock
cp ~/e4_staging/temel_model_e1.stan /opt/amr/precompiled/temel_model_e1.stan
cp ~/e4_staging/suzgec_hizli2.cpp /opt/amr/precompiled/suzgec_hizli2.cpp

Rscript - << 'RSCRIPT'
.libPaths(c("/opt/amr/rlib", .libPaths()))
options(
  Ncpus = parallel::detectCores(),
  repos = c(
    RSPM = "https://packagemanager.posit.co/cran/__linux__/noble/latest",
    CRAN = "https://cloud.r-project.org",
    STAN = "https://stan-dev.r-universe.dev"
  ),
  HTTPUserAgent = sprintf("R/%s R (%s)", getRversion(), paste(getRversion(), R.version["platform"], R.version["arch"], R.version["os"]))
)

if (!requireNamespace("renv", quietly = TRUE)) {
  install.packages("renv", lib = "/opt/amr/rlib", quiet = TRUE)
}
if (!requireNamespace("jsonlite", quietly = TRUE)) {
  install.packages("jsonlite", lib = "/opt/amr/rlib", quiet = TRUE)
}

# renv.lock'taki paket listesini önce hızlı Posit binary deposundan (noble) çek, sonra çekirdek paketleri doğrula
lock <- jsonlite::fromJSON("/opt/amr/work/renv.lock")
pkgs <- sort(names(lock$Packages))
stan_pkgs <- c("cmdstanr")
cran_pkgs <- setdiff(pkgs, c(stan_pkgs, "renv", "jsonlite"))

cat("Toplam renv.lock paketi:", length(pkgs), "\n")
install.packages(cran_pkgs, lib = "/opt/amr/rlib", quiet = TRUE)
install.packages("cmdstanr", lib = "/opt/amr/rlib", repos = c("https://stan-dev.r-universe.dev", getOption("repos")), quiet = TRUE)

# Eksik kalan varsa kaynak/CRAN üzerinden tekrar dene
inst <- rownames(installed.packages(lib.loc = "/opt/amr/rlib"))
eksik <- setdiff(pkgs, inst)
if (length(eksik) > 0) {
  cat("Tekrar denenen paketler:", paste(eksik, collapse = ", "), "\n")
  install.packages(eksik, lib = "/opt/amr/rlib", quiet = TRUE)
}

# CmdStan 2.40.0 kurulumu
library(cmdstanr)
install_cmdstan(dir = "/opt/amr/cmdstan", version = "2.40.0", cores = parallel::detectCores(), overwrite = TRUE, quiet = FALSE)
set_cmdstan_path("/opt/amr/cmdstan/cmdstan-2.40.0")
cat("CmdStan sürümü:", cmdstan_version(), "\n")

# temel_model_e1.stan ön derleme (stanc --O1)
mod <- cmdstan_model("/opt/amr/precompiled/temel_model_e1.stan",
                     dir = "/opt/amr/precompiled",
                     stanc_options = list("O1"))
cat("Derlenmiş Stan ikilisi:", mod$exe_file(), "\n")

# suzgec_hizli2.cpp derleme ve hızlı test (yalnız yapay sayı)
library(Rcpp)
sourceCpp("/opt/amr/precompiled/suzgec_hizli2.cpp")
x <- test_rbinom_hizli2(10000L, 100L, 0.25, 20261220)
cat(sprintf("suzgec_hizli2 binom testi: ort=%.4f (beklenen 25.00), sd=%.4f (beklenen 4.33)\n", mean(x), sd(x)))

# Sürüm ve paket doğrulama raporu
inst_df <- as.data.frame(installed.packages(lib.loc = "/opt/amr/rlib")[, c("Package", "Version")], stringsAsFactors = FALSE)
kilit_ver <- vapply(pkgs, function(p) lock$Packages[[p]]$Version, "")
bulut_ver <- vapply(pkgs, function(p) {
  i <- match(p, inst_df$Package)
  if (is.na(i)) "EKSIK" else inst_df$Version[i]
}, "")
kars <- data.frame(paket = pkgs, kilit = kilit_ver, bulut = bulut_ver, esit = (kilit_ver == bulut_ver), stringsAsFactors = FALSE)
write.csv(kars, "/opt/amr/e4_paket_karsilastirma.csv", row.names = FALSE)

kritik <- c("cmdstanr", "posterior", "data.table", "Rcpp", "fixest", "clubSandwich", "did", "glmmTMB", "lme4", "digest", "matrixStats", "AMR")
rapor <- c(
  sprintf("Tarih (UTC): %s", format(Sys.time(), tz = "UTC", "%Y-%m-%d %H:%M:%S")),
  sprintf("R sürümü: %s (kilit: %s)", as.character(getRversion()), lock$R$Version),
  sprintf("CmdStan sürümü: %s (kilit: 2.40.0)", cmdstan_version()),
  sprintf("Toplam renv.lock paketi: %d; kurulan: %d; eksik: %d", length(pkgs), sum(bulut_ver != "EKSIK"), sum(bulut_ver == "EKSIK")),
  sprintf("Birebir aynı sürüm sayısı: %d / %d", sum(kars$esit), nrow(kars)),
  sprintf("Derlenmiş Stan: %s", mod$exe_file()),
  sprintf("suzgec_hizli2 testi: ort=%.4f, sd=%.4f", mean(x), sd(x)),
  "",
  "Kritik paketler:",
  capture.output(print(kars[kars$paket %in% kritik, ], row.names = FALSE))
)
writeLines(rapor, "/opt/amr/e4_dogrulama.txt")
cat(rapor, sep = "\n")
stopifnot(sum(bulut_ver == "EKSIK") == 0)
RSCRIPT

# Geçici staging'i ve apt önbelleğini temizle (imaj küçük kalsın)
rm -rf ~/e4_staging
sudo apt-get clean -qq
echo "=== E4 Kurulum Tamamlandı: $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
