#!/usr/bin/env bash
# cloud/run4_paketle.sh
# Run 4 (Pilot ve Ana 4a+4b) için 0-bayt ham/doğrulama verili girdi arşivi oluşturur (S-08 Kural 6, U-12).
set -euo pipefail

OUT_TAR="${1:-/tmp/run4_girdi.tar.gz}"
MANIFEST="output/08_benzetim/hazirlik/stan_140_dondurulmus_liste.csv"

python3 - "$MANIFEST" "$OUT_TAR" <<'PY'
import csv, hashlib, os, sys, tarfile

manifest_path, out_tar = sys.argv[1], sys.argv[2]
static_files = [
    "cloud/Dockerfile.run4",
    "cloud/modal_benzetim_isci.R",
    "cloud/run4_worker.R",
    "R/suzgec_yola.cpp",
    "R/benzetim_veri_uret.R",
    "R/cr2_yardimci.R",
    "output/08_benzetim/hazirlik/benzetim_parametre_paketi.rds",
    manifest_path,
]

for p in static_files:
    assert os.path.exists(p), f"Eksik dosya: {p}"
    assert "data/raw" not in p and "data/derived" not in p and "kaynak-paket" not in p

with open(manifest_path, newline="") as f:
    rows = list(csv.DictReader(f))
assert len(rows) == 140, f"Beklenen 140 Stan, bulunan {len(rows)}"

stan_files = []
for r in rows:
    p = r["rds_dosya"]
    assert os.path.exists(p), f"Eksik Stan RDS: {p}"
    sha = hashlib.sha256(open(p, "rb").read()).hexdigest()
    assert sha == r["rds_sha256"], f"SHA-256 uyuşmazlığı: {p}"
    stan_files.append(p)

with tarfile.open(out_tar, "w:gz") as tf:
    for p in static_files + stan_files:
        tf.add(p, arcname=p)

sz_mb = os.path.getsize(out_tar) / (1024 * 1024)
tar_sha = hashlib.sha256(open(out_tar, "rb").read()).hexdigest()
print(f"OK | Paket: {out_tar} ({sz_mb:.2f} MB) | 140 Stan SHA-256 doğrulandı | 0 bayt ham/K1 veri")
print(f"TAR SHA-256: {tar_sha}")
PY
