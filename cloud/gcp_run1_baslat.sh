#!/usr/bin/env bash
# cloud/gcp_run1_baslat.sh
# Run 1 (Pilot: 10x15 + 1x30 = 11 Stan uyumu) için GCP c2d-highcpu-56 başlangıç betiği.
# İmaj: amr-r451-cmdstan240 (R 4.5.1, CmdStan 2.40.0, 131/131 renv.lock kurulu).
# İş bitince tüm çıktıları gs://teori1453-amr-benzetim/stan_uyumlar/ kovasına yazar ve
# makineyi otomatik kapatır (emniyet için VM'de ayrıca --max-run-duration=3h vardır).

set -euo pipefail
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export R_LIBS_SITE="/opt/amr/rlib:/usr/local/lib/R/site-library:/usr/lib/R/site-library:/usr/lib/R/library"
export CMDSTAN="/opt/amr/cmdstan/cmdstan-2.40.0"
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export R_DATATABLE_NUM_THREADS=1

WORK="/tmp/amr_run1"
GCS_BASE="gs://teori1453-amr-benzetim"
mkdir -p "$WORK/out"
exec > >(tee -a "$WORK/run1.log") 2>&1

on_exit() {
  rc=$?
  echo "=== RUN 1 CIKIS (rc=$rc): $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  gsutil -q cp "$WORK/run1.log" "$GCS_BASE/stan_uyumlar/run1_log.txt" || true
  printf "rc=%d utc=%s\n" "$rc" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$WORK/RUN1_BITTI.txt"
  gsutil -q cp "$WORK/RUN1_BITTI.txt" "$GCS_BASE/stan_uyumlar/RUN1_BITTI.txt" || true
  shutdown -h now || true
}
trap on_exit EXIT

echo "=== RUN 1 GCP PILOT BASLADI: $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
echo "Hostname: $(hostname) | vCPU: $(nproc) | RAM: $(free -h | awk '/Mem:/{print $2}')"

# 1. Yalnız yapay-veri kodları ve 11 KB parametre paketini kovadan indir (0 bayt ham/doğrulama verisi)
gsutil -q cp \
  "$GCS_BASE/kod_run1/temel_model_e1_egitim.stan" \
  "$GCS_BASE/kod_run1/benzetim_veri_uret.R" \
  "$GCS_BASE/kod_run1/gcp_stan_isci.R" \
  "$GCS_BASE/kod_run1/stan_gorev_listesi.csv" \
  "$GCS_BASE/kod_run1/benzetim_parametre_paketi.rds" \
  "$WORK/"

# 2. temel_model_e1_egitim.stan'ı stanc --O1 ile bir kez derle
echo "=== Stan derleniyor (stanc --O1) ==="
Rscript -e "cmdstanr::set_cmdstan_path('/opt/amr/cmdstan/cmdstan-2.40.0'); m <- cmdstanr::cmdstan_model('$WORK/temel_model_e1_egitim.stan', stanc_options = list('O1')); cat('Derlendi:', m\$exe_file(), '\n')"

# 3. 11 pilot Stan uyumunu aynı anda paralel çalıştır (11 x 4 zincir = 44 vCPU <= 56 vCPU)
echo "=== 11 pilot Stan (ID: 1..10, 101) paralel baslatiliyor ==="
Rscript "$WORK/gcp_stan_isci.R" \
  "$WORK/stan_gorev_listesi.csv" \
  "$WORK/benzetim_parametre_paketi.rds" \
  "$WORK/temel_model_e1_egitim" \
  "$WORK/out" \
  "1:10,101" \
  "$GCS_BASE/stan_uyumlar" \
  11

echo "=== RUN 1 TAMAMLANDI: $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
