#!/usr/bin/env bash
# cloud/run4_bulut_pilot.sh
# Tek bir bulut VM'si (ör. Vultr 12 vCPU) içinde çalıştırılır:
#   1) Docker kurar (yoksa) ve /root/run4_girdi.tar.gz içindeki Dockerfile.run4 ile amr-run4:v1 derler.
#   2) Aynı derleme, aynı makine içinde A3 + B4 + U-11 (08c) bit-eşitlik ve uç durum testini koşar (N-02 Koşul 2).
#   3) Pilot dallarını hem woodbury hem clubSandwich ile N_PROC paralel konteyner/işçiyle çalıştırır (N-02 Koşul 1,3,4,5,6).
set -euo pipefail

TAR_PATH="${1:-/root/run4_girdi.tar.gz}"
GOREV_CSV="${2:-/root/pilot_gorevler.csv}"
P_KOMP="${3:-0.12}"
N_PROC="${4:-$(nproc)}"
WORK="/root/run4_work"

mkdir -p "$WORK" "$WORK/out_wb" "$WORK/out_cs" "$WORK/logs" "$WORK/shards"
cd "$WORK"

if ! command -v docker >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq docker.io python3 >/dev/null
  systemctl enable --now docker
fi

tar -xzf "$TAR_PATH" -C "$WORK"

echo "[$(date +%H:%M:%S)] Docker imaji derleniyor (amr-run4:v1, Posit 2025-12-01, -O3 -ffp-contract=off)..."
docker build -f "$WORK/cloud/Dockerfile.run4" -t amr-run4:v1 "$WORK" > "$WORK/logs/docker_build.log" 2>&1
echo "[$(date +%H:%M:%S)] Docker imaji hazir."

# N-02 Koşul 2: Ayni derleme, ayni makine icinde A3 + B4 bit esitligi ve ginv kontrolu
docker run --rm -v "$WORK/output/08_benzetim/stan_uyumlar:/stan:ro" amr-run4:v1 Rscript -e '
  Sys.setenv(PKG_CXXFLAGS = "-O3 -ffp-contract=off")
  suppressMessages({ library(data.table); library(Rcpp); library(clubSandwich) })
  sourceCpp("/app/R/suzgec_yola.cpp", cacheDir = "/app/cpp_cache")
  source("/app/R/benzetim_veri_uret.R")
  source("/app/R/cr2_yardimci.R")
  paket <- readRDS("/app/benzetim_parametre_paketi.rds")
  s1 <- readRDS("/stan/stan_001.rds")
  w <- uret_dogrulama_dunyasi(paket, 15L, "yuksek", 50001001L)
  s00 <- w$kur_senaryo("yok","yok","yok","ortak"); s10 <- w$kur_senaryo("orta","yok","yok","ortak")
  s01 <- w$kur_senaryo("yok","var","yok","ortak"); s11 <- w$kur_senaryo("orta","var","yok","ortak")
  h1_r <- w$h1_s0 + 1L
  add_err <- max(abs((s11$th[h1_r,16:17]-s00$th[h1_r,16:17]) - ((s10$th[h1_r,16:17]-s00$th[h1_r,16:17])+(s01$th[h1_r,16:17]-s00$th[h1_r,16:17]))), na.rm=TRUE)
  S <- nrow(w$seri); gs <- w$seri$g; is_ <- w$seri$i; all_s0 <- 0:(S-1L); em <- matrix(0, S, 1000L)
  dr <- s1$cek200[1,]; cl <- function(nm,ix) unname(dr[paste0(nm,"[",ix,"]")])
  set.seed(100101001L); uy <- rnorm(15L); vy <- rnorm(S)
  m <- cl("m_g",gs); tau <- cl("tau_g",gs); ds <- cl("delta_g",gs)+unname(dr["s_u"])*uy[is_]+unname(dr["s_v"])*vy
  se <- cl("sigma_eta",gs); sp <- cl("sigma_eps",gs); nu <- cl("nu",gs)
  tek <- suzgec_yola_dilim(all_s0,w$ilk0,0L,20L,10L,s11$Nm,s11$Rm,w$Om,m,tau,ds,se,sp,nu,em,1000L,1L,1L,1L)
  d1  <- suzgec_yola_dilim(all_s0,w$ilk0,0L,9L,10L,s11$Nm,s11$Rm,w$Om,m,tau,ds,se,sp,nu,em,1000L,1L,1L,1L)
  d2  <- suzgec_yola_dilim(all_s0,w$ilk0,10L,13L,10L,s11$Nm,s11$Rm,w$Om,m,tau,ds,se,sp,nu,d1$mu,1000L,1L,1L,1L)
  d3  <- suzgec_yola_dilim(all_s0,w$ilk0,14L,20L,10L,s11$Nm,s11$Rm,w$Om,m,tau,ds,se,sp,nu,d2$mu,1000L,1L,1L,1L)
  bf <- max(abs(tek$top[,11:21]-cbind(d2$top,d3$top)), abs(tek$top2[,11:21]-cbind(d2$top2,d3$top2)),
            abs(tek$le[,11:21]-cbind(d2$le,d3$le)),   abs(tek$lt[,11:21]-cbind(d2$lt,d3$lt)))
  stopifnot(add_err < 1e-13, bf == 0)
  cat(sprintf("BULUT_BIT_ESITLIGI_OK|add_err=%.2e|bit_fark=%.1e\n", add_err, bf))
' | tee "$WORK/logs/bit_test.log"

# Görevleri N_PROC dilime böl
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
print(f"Bolundu: {len(rows)} dal -> {sum(1 for b in buckets if b)} isci")
PY

kos_havuz() {
  local YONTEM="$1"
  local OUT_SUB="$2"
  echo "[$(date +%H:%M:%S)] Basliyor: yontem=$YONTEM ($N_PROC paralel isci)..."
  local PIDS=()
  for sf in "$WORK"/shards/shard_*.csv; do
    local bn
    bn=$(basename "$sf" .csv)
    docker run --rm \
      -v "$WORK/output/08_benzetim/stan_uyumlar:/stan:ro" \
      -v "$WORK/shards:/shards:ro" \
      -v "$WORK/$OUT_SUB:/out" \
      amr-run4:v1 \
      Rscript /app/cloud/run4_worker.R "/shards/$(basename "$sf")" /stan /out "$YONTEM" "$P_KOMP" 0 \
      > "$WORK/logs/${YONTEM}_${bn}.log" 2>&1 &
    PIDS+=($!)
  done
  local FAIL=0
  for pid in "${PIDS[@]}"; do
    if ! wait "$pid"; then FAIL=1; fi
  done
  if [ "$FAIL" -ne 0 ]; then
    echo "HATA: $YONTEM havuzunda en az bir isci basarisiz oldu!"
    tail -n 30 "$WORK"/logs/${YONTEM}_*.log
    exit 1
  fi
  echo "[$(date +%H:%M:%S)] Tamamlandi: yontem=$YONTEM | dosya=$(ls "$WORK/$OUT_SUB"/dal_*.rds | wc -l)"
}

T0=$(date +%s)
kos_havuz "woodbury" "out_wb"
T1=$(date +%s)
kos_havuz "clubSandwich" "out_cs"
T2=$(date +%s)

echo "PILOT_BITTI|wb_sn=$((T1 - T0))|cs_sn=$((T2 - T1))|n_wb=$(ls "$WORK/out_wb"/dal_*.rds | wc -l)|n_cs=$(ls "$WORK/out_cs"/dal_*.rds | wc -l)"
