#!/usr/bin/env bash
set -euo pipefail

# cloud/linode_stan_runner.sh
# Linode Dedicated CPU (g6-dedicated-4, 4 Dedicated CPU / 8 GiB RAM, eu-central) tek-düğüm Stan koşucusu (U-09).
# Kullanım: /work/linode_stan_runner.sh <node_label> (görevler /work/tasks.txt içinde: "<sid> <start_d> <max_d>")
# Veri gizliliği: 0 bayt ham ATLAS/GLASS veya doğrulama verisi (K1 körlüğü tam).

NODE_LABEL="${1:-lin1}"
mkdir -p /work/out /work/logs
LOGF="/work/logs/${NODE_LABEL}.log"
exec > >(tee -a "$LOGF") 2>&1

NCPU=$(nproc)
echo "=== [$(date -u +%FT%TZ)] Linode ${NODE_LABEL} starting | NCPU=${NCPU} ==="
lscpu | head -n 12 || true

if ! command -v docker >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq docker.io >/dev/null
  systemctl enable --now docker
fi

if ! docker image inspect amr-stan:local >/dev/null 2>&1; then
  echo "=== [$(date -u +%FT%TZ)] Building amr-stan:local (R 4.5.1 + Posit 2025-12-01 + CmdStan 2.40.0) ==="
  docker build -f /work/build/Dockerfile.azure_stan -t amr-stan:local /work/build
fi
echo "=== [$(date -u +%FT%TZ)] Docker image amr-stan:local READY (${NODE_LABEL}) ==="

while read -r sid sd md; do
  [ -z "${sid:-}" ] && continue
  pad=$(printf "%03d" "$sid")
  if [ -f "/work/out/stan_${pad}.rds" ]; then
    echo "[$(date -u +%FT%TZ)] stan_${pad} already exists, skipping"
    continue
  fi
  echo "[$(date -u +%FT%TZ)] START stan_${pad} (d=${sd}..${md})"
  docker run --rm --entrypoint Rscript \
    -e AMR_ORTAM="linode_g6_dedicated_4" \
    -e START_DENEME="$sd" \
    -e MAX_DENEME="$md" \
    -e OMP_NUM_THREADS=1 \
    -e OPENBLAS_NUM_THREADS=1 \
    -e MKL_NUM_THREADS=1 \
    -e R_DATATABLE_NUM_THREADS=1 \
    -v /work/build/azure_stan_isci.R:/tmp/azure_stan_isci.R:ro \
    -v /work/out:/tmp/stan_out \
    amr-stan:local \
    /tmp/azure_stan_isci.R "$sid" /tmp/stan_out || true
  echo "[$(date -u +%FT%TZ)] DONE stan_${pad} (rds=$(test -f "/work/out/stan_${pad}.rds" && echo YES || echo NO))"
done < /work/tasks.txt

echo "ALL_DONE ${NODE_LABEL} $(date -u +%FT%TZ) | RDS=$(ls -1 /work/out/stan_*.rds 2>/dev/null | wc -l)" | tee /work/logs/DONE.txt
