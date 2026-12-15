#!/usr/bin/env bash
set -euo pipefail

BUCKET="${1:-amr-benzetim-stan-971244029703}"
REG="${2:-eu-north-1}"
WORKER_NAME="${3:-w1}"
IDS_STR="${4:-}"

mkdir -p /work/out /work/logs
LOGF="/work/logs/${WORKER_NAME}.log"
exec > >(tee -a "$LOGF") 2>&1

echo "=== [$(date -u +%FT%TZ)] AWS m7i-flex.large (${WORKER_NAME}) starting | IDs: ${IDS_STR} ==="
lscpu | head -n 12 || true

# Pull R worker script and Docker image from ACR
aws s3 cp "s3://${BUCKET}/_scripts/azure_stan_isci.R" /work/azure_stan_isci.R --region "$REG"
aws s3 cp "s3://${BUCKET}/_scripts/.acr_pass" /tmp/.acr_pass --region "$REG"
chmod 600 /tmp/.acr_pass
docker login acramrbenzetim1453.azurecr.io -u acramrbenzetim1453 --password-stdin < /tmp/.acr_pass
rm -f /tmp/.acr_pass
docker pull acramrbenzetim1453.azurecr.io/amr-stan:v1
docker logout acramrbenzetim1453.azurecr.io || true
echo "=== [$(date -u +%FT%TZ)] Docker image ready (${WORKER_NAME}) ==="

# Periodic heartbeat uploader (every 60s)
(
  while true; do
    {
      echo "=== HEARTBEAT ${WORKER_NAME} $(date -u +%FT%TZ) ==="
      echo "Completed RDS locally: $(ls -1 /work/out/stan_*.rds 2>/dev/null | wc -l)"
      tail -n 15 "$LOGF" 2>/dev/null || true
    } > "/work/logs/status_${WORKER_NAME}.txt"
    aws s3 cp "/work/logs/status_${WORKER_NAME}.txt" "s3://${BUCKET}/_logs/status_${WORKER_NAME}.txt" --region "$REG" --only-show-errors || true
    sleep 60
  done
) &
HB_PID=$!

read -ra IDS <<< "$IDS_STR"
for sid in "${IDS[@]}"; do
  pad=$(printf "%03d" "$sid")
  if aws s3 ls "s3://${BUCKET}/stan_uyumlar/stan_${pad}.rds" --region "$REG" >/dev/null 2>&1; then
    echo "[$(date -u +%FT%TZ)] stan_${pad} already in S3, skipping"
    continue
  fi
  md=3
  if [ "$sid" -le 100 ]; then
    md=5
  fi
  echo "[$(date -u +%FT%TZ)] START stan_${pad} (max_deneme=${md})"
  docker run --rm --entrypoint Rscript \
    -e AMR_ORTAM="aws_ec2_m7i_flex" \
    -e START_DENEME=1 \
    -e MAX_DENEME="$md" \
    -e OMP_NUM_THREADS=1 \
    -e OPENBLAS_NUM_THREADS=1 \
    -e MKL_NUM_THREADS=1 \
    -e R_DATATABLE_NUM_THREADS=1 \
    -v /work/azure_stan_isci.R:/tmp/azure_stan_isci.R:ro \
    -v /work/out:/tmp/stan_out \
    acramrbenzetim1453.azurecr.io/amr-stan:v1 \
    /tmp/azure_stan_isci.R "$sid" /tmp/stan_out || true

  for f in "/work/out/stan_${pad}.rds" "/work/out/stan_${pad}_teshis.csv"; do
    if [ -f "$f" ]; then
      aws s3 cp "$f" "s3://${BUCKET}/stan_uyumlar/$(basename "$f")" --region "$REG" || true
    fi
  done
  echo "[$(date -u +%FT%TZ)] DONE stan_${pad}"
done

kill "$HB_PID" 2>/dev/null || true
echo "DONE ${WORKER_NAME} $(date -u +%FT%TZ)" > "/work/logs/DONE_${WORKER_NAME}.txt"
aws s3 cp "/work/logs/DONE_${WORKER_NAME}.txt" "s3://${BUCKET}/_logs/DONE_${WORKER_NAME}.txt" --region "$REG" || true
aws s3 cp "$LOGF" "s3://${BUCKET}/_logs/${WORKER_NAME}.log" --region "$REG" || true
echo "=== [$(date -u +%FT%TZ)] ${WORKER_NAME} ALL FINISHED — shutting down (auto-terminate) ==="
shutdown -h now
