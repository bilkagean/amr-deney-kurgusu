#!/usr/bin/env bash
# cloud/run4_vm_runner.sh
# Run 4a+4b (karma bulut: Vultr 12 vCPU, AWS 16 vCPU, Linode 4 CPU) düğüm içi koşucusu (U-12).
set -euo pipefail

TAR_PATH="${1:-/root/run4_girdi.tar.gz}"
GOREV_CSV="${2:-/root/vm_gorevler.csv}"
P_KOMP="${3:-0.12}"
N_PROC="${4:-$(nproc)}"
WORK="/root/run4_work"

mkdir -p "$WORK" "$WORK/out" "$WORK/logs" "$WORK/shards"
rm -f "$WORK"/shards/shard_*.csv
cd "$WORK"

if ! command -v docker >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq docker.io python3 >/dev/null
  systemctl enable --now docker
fi

if [ ! -f "$WORK/cloud/Dockerfile.run4" ]; then
  tar -xzf "$TAR_PATH" -C "$WORK"
fi

if ! docker image inspect amr-run4:v1 >/dev/null 2>&1; then
  echo "[$(date +%H:%M:%S)] Docker imaji derleniyor (amr-run4:v1)..."
  docker build -f "$WORK/cloud/Dockerfile.run4" -t amr-run4:v1 "$WORK" > "$WORK/logs/docker_build.log" 2>&1
  echo "[$(date +%H:%M:%S)] Docker imaji hazir."
else
  echo "[$(date +%H:%M:%S)] Docker imaji (amr-run4:v1) onbellekten hazir (0 sn)."
fi

# Görevleri N_PROC dilime böl (15 ve 30-ülke işleri dengeli dağıtılır)
python3 - "$GOREV_CSV" "$WORK/shards" "$N_PROC" <<'PY'
import csv, os, sys
src, out_dir, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
with open(src, newline="") as f:
    rows = list(csv.DictReader(f))
buckets = [[] for _ in range(n)]
for i, r in enumerate(rows):
    buckets[i % n].append(r)
for b_i, b in enumerate(buckets):
    if not b: continue
    p = os.path.join(out_dir, f"shard_{b_i:02d}.csv")
    with open(p, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["stan_id", "dal_idx"])
        w.writeheader()
        w.writerows(b)
print(f"VM gorev bolumu: {len(rows)} dal -> {sum(1 for b in buckets if b)} paralel isci")
PY

T0=$(date +%s)
PIDS=()
for sf in "$WORK"/shards/shard_*.csv; do
  bn=$(basename "$sf" .csv)
  docker run --rm \
    -v "$WORK/output/08_benzetim/stan_uyumlar:/stan:ro" \
    -v "$WORK/shards:/shards:ro" \
    -v "$WORK/out:/out" \
    amr-run4:v1 \
    Rscript /app/cloud/run4_worker.R "/shards/$(basename "$sf")" /stan /out "woodbury" "$P_KOMP" 0 \
    > "$WORK/logs/${bn}.log" 2>&1 &
  PIDS+=($!)
done

FAIL=0
for pid in "${PIDS[@]}"; do
  if ! wait "$pid"; then FAIL=1; fi
done
T1=$(date +%s)
N_OUT=$(ls "$WORK/out"/dal_*.rds 2>/dev/null | wc -l)

if [ "$FAIL" -ne 0 ]; then
  echo "VM_HATA|n_out=$N_OUT|duvar_sn=$((T1 - T0))"
  tail -n 30 "$WORK"/logs/shard_*.log
  exit 1
fi

echo "VM_BITTI|n_out=$N_OUT|duvar_sn=$((T1 - T0))"
