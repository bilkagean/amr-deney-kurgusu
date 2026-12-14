#!/usr/bin/env bash
# cloud/gcp_run3_baslat.sh
# Run 3 (Ana Stan: kalan 190 uyum, 4 paralel VM = 280 vCPU = 70 Stan aynı anda) ortak başlangıç betiği.
# Her VM kendi görev dilimini GCE instance metadata'sından okur:
#   - BATCH_NAME : ör. vm1_c2d56, vm2_c2d32, vm3_n2_96a, vm4_n2_96b
#   - STAN_IDS   : virgüllü/aralıklı stan_id listesi (LPT sırasıyla: 30-ülke önce, 15-ülke sonra)
#   - N_PAR      : paralel Stan sayısı (her Stan 4 zincir -> N_PAR = floor(vCPU / 4))
#   - KOD_PREFIX : gs://teori1453-amr-benzetim/kod_run3
#
# İmaj: amr-r451-cmdstan240 (R 4.5.1, CmdStan 2.40.0, 131/131 renv.lock kurulu).
# Her uyum biter bitmez gs://teori1453-amr-benzetim/stan_uyumlar/ kovasına checkpoint'lenir;
# iş bitince makine kendini kapatır (--max-run-duration=6h emniyet şalteriyle birlikte).

set -euo pipefail
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export R_LIBS_SITE="/opt/amr/rlib:/usr/local/lib/R/site-library:/usr/lib/R/site-library:/usr/lib/R/library"
export CMDSTAN="/opt/amr/cmdstan/cmdstan-2.40.0"
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export R_DATATABLE_NUM_THREADS=1

meta() {
  curl -sf -H "Metadata-Flavor: Google" \
    "http://metadata.google.internal/computeMetadata/v1/instance/attributes/$1"
}

BATCH_NAME="$(meta BATCH_NAME)"
STAN_IDS_RAW="$(meta STAN_IDS)"
STAN_IDS="${STAN_IDS_RAW//_/,}"
N_PAR="$(meta N_PAR)"
KOD_PREFIX="$(meta KOD_PREFIX)"
GCS_BASE="gs://teori1453-amr-benzetim"

WORK="/tmp/amr_run3_${BATCH_NAME}"
mkdir -p "$WORK/out"
LOG_FILE="$WORK/run3_${BATCH_NAME}.log"
exec > >(tee -a "$LOG_FILE") 2>&1

HEARTBEAT_PID=""
on_exit() {
  rc=$?
  if [[ -n "$HEARTBEAT_PID" ]]; then
    kill "$HEARTBEAT_PID" 2>/dev/null || true
  fi
  echo "=== RUN 3 [${BATCH_NAME}] CIKIS (rc=$rc): $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  gsutil -q cp "$LOG_FILE" "$GCS_BASE/stan_uyumlar/run3_${BATCH_NAME}_log.txt" || true
  printf "batch=%s rc=%d utc=%s\n" "$BATCH_NAME" "$rc" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$WORK/BITTI.txt"
  gsutil -q cp "$WORK/BITTI.txt" "$GCS_BASE/stan_uyumlar/RUN3_${BATCH_NAME}_BITTI.txt" || true
  shutdown -h now || true
}
trap on_exit EXIT

echo "=== RUN 3 [${BATCH_NAME}] BASLADI: $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
echo "Hostname: $(hostname) | vCPU: $(nproc --all) | RAM: $(free -h | awk '/Mem:/{print $2}') | N_PAR: ${N_PAR}"
echo "STAN_IDS: ${STAN_IDS}"

# 1. Yalnız yapay-veri kodları ve 11 KB parametre paketini kovadan indir (0 bayt ham/doğrulama verisi)
gsutil -q cp \
  "${KOD_PREFIX}/temel_model_e1_egitim.stan" \
  "${KOD_PREFIX}/benzetim_veri_uret.R" \
  "${KOD_PREFIX}/gcp_stan_isci.R" \
  "${KOD_PREFIX}/stan_gorev_listesi.csv" \
  "${KOD_PREFIX}/benzetim_parametre_paketi.rds" \
  "$WORK/"

# 2. temel_model_e1_egitim.stan'ı stanc --O1 ile bir kez derle
echo "=== Stan derleniyor (stanc --O1) ==="
Rscript -e "cmdstanr::set_cmdstan_path('/opt/amr/cmdstan/cmdstan-2.40.0'); m <- cmdstanr::cmdstan_model('$WORK/temel_model_e1_egitim.stan', stanc_options = list('O1')); cat('Derlendi:', m\$exe_file(), '\n')"

# 3. Canlı izleme için her 3 dakikada bir güncel logu kovaya gönder
(
  while true; do
    sleep 180
    gsutil -q cp "$LOG_FILE" "$GCS_BASE/stan_uyumlar/run3_${BATCH_NAME}_log.txt" 2>/dev/null || true
  done
) &
HEARTBEAT_PID=$!

# 4. Atanan Stan uyumlarını paralel çalıştır (U-04: ad=0.95 -> aynı veri ad=0.99 -> yeni tohum ad=0.99)
echo "=== Stan işçisi başlatılıyor (paralel=${N_PAR}) ==="
Rscript "$WORK/gcp_stan_isci.R" \
  "$WORK/stan_gorev_listesi.csv" \
  "$WORK/benzetim_parametre_paketi.rds" \
  "$WORK/temel_model_e1_egitim" \
  "$WORK/out" \
  "$STAN_IDS" \
  "$GCS_BASE/stan_uyumlar" \
  "$N_PAR"

echo "=== RUN 3 [${BATCH_NAME}] TAMAMLANDI: $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
