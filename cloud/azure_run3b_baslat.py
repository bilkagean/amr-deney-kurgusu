"""
cloud/azure_run3b_baslat.py
Azure Container Apps Jobs (spaincentral / job-amr-stan) üzerinde Run 3b-A
görevlerini (varsayılan: kalan tüm 30-ülke düşük = 41 Stan uyumu) başlatır,
çift checkpoint (yerel + Blob) uygular ve execution haritasını CSV'ye kaydeder.
"""

import argparse
import csv
import json
import subprocess
import sys
import tempfile
import time
from pathlib import Path

SUB = "63faec06-f9aa-48f6-96b3-a1056ff9f77e"
RG = "rg-amr-benzetim"
JOB = "job-amr-stan"
STG = "stamrbenzetim1453"
CONTAINER = "stan-uyumlar"
IMAGE = "acramrbenzetim1453.azurecr.io/amr-stan:v1"
START_URL = (
    f"https://management.azure.com/subscriptions/{SUB}/resourceGroups/{RG}"
    f"/providers/Microsoft.App/jobs/{JOB}/start?api-version=2024-03-01"
)

REPO = Path(__file__).resolve().parent.parent
GOREV_CSV = REPO / "output" / "08_benzetim" / "hazirlik" / "stan_gorev_listesi.csv"
STAN_DIR = REPO / "output" / "08_benzetim" / "stan_uyumlar"
EXEC_LOG = REPO / "output" / "08_benzetim" / "hazirlik" / "azure_run3b_executions.csv"


def get_blob_done_ids() -> set[int]:
    key = subprocess.check_output(
        ["az", "storage", "account", "keys", "list", "-g", RG, "-n", STG, "--query", "[0].value", "-o", "tsv"],
        text=True,
    ).strip()
    out = subprocess.check_output(
        [
            "az", "storage", "blob", "list",
            "--account-name", STG,
            "--account-key", key,
            "--container-name", CONTAINER,
            "--query", "[].name",
            "-o", "json",
        ],
        text=True,
    )
    done = set()
    for name in json.loads(out):
        if name.startswith("stan_") and name.endswith(".rds"):
            try:
                done.add(int(name.replace("stan_", "").replace(".rds", "")))
            except ValueError:
                pass
    return done


def get_local_done_ids() -> set[int]:
    done = set()
    if STAN_DIR.exists():
        for p in STAN_DIR.glob("stan_*.rds"):
            try:
                done.add(int(p.stem.replace("stan_", "")))
            except ValueError:
                pass
    return done


def get_start_deneme(sid: int) -> int:
    tes_path = STAN_DIR / f"stan_{sid:03d}_teshis.csv"
    if not tes_path.exists():
        return 1
    try:
        with tes_path.open() as f:
            dens = [int(r["deneme"]) for r in csv.DictReader(f) if r.get("deneme")]
        return (max(dens) + 1) if dens else 1
    except Exception:
        return 1


def launch_one(sid: int, start_deneme: int = 1, max_deneme: int = 3) -> tuple[bool, str]:
    body = {
        "containers": [
            {
                "name": JOB,
                "image": IMAGE,
                "command": ["sh", "-c"],
                "args": [
                    'curl -sS -f "${BLOB_BASE_URL}/_scripts/azure_stan_isci.R?${BLOB_SAS_TOKEN}" -o /tmp/azure_stan_isci.R '
                    '&& exec Rscript /tmp/azure_stan_isci.R "${STAN_ID}"'
                ],
                "env": [
                    {"name": "STAN_ID", "value": str(sid)},
                    {"name": "START_DENEME", "value": str(start_deneme)},
                    {"name": "MAX_DENEME", "value": str(max_deneme)},
                    {"name": "BLOB_BASE_URL", "value": f"https://{STG}.blob.core.windows.net/{CONTAINER}"},
                    {"name": "BLOB_SAS_TOKEN", "secretRef": "blob-sas-token"},
                    {"name": "AMR_ORTAM", "value": "azure_container_apps"},
                    {"name": "OMP_NUM_THREADS", "value": "1"},
                    {"name": "OPENBLAS_NUM_THREADS", "value": "1"},
                    {"name": "MKL_NUM_THREADS", "value": "1"},
                    {"name": "R_DATATABLE_NUM_THREADS", "value": "1"},
                ],
                "resources": {"cpu": 4.0, "memory": "8Gi"},
            }
        ]
    }
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as tf:
        json.dump(body, tf)
        tf_path = tf.name
    try:
        proc = subprocess.run(
            ["az", "rest", "--method", "post", "--url", START_URL, "--body", f"@{tf_path}", "--query", "name", "-o", "tsv"],
            capture_output=True,
            text=True,
            check=False,
        )
        if proc.returncode == 0 and proc.stdout.strip():
            return True, proc.stdout.strip()
        return False, (proc.stderr.strip() or proc.stdout.strip())[:240]
    finally:
        Path(tf_path).unlink(missing_ok=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mod", default="30d", choices=["30d", "30y", "30_tumu", "30_ve_4", "15_tumu"])
    ap.add_argument("--ids", default="")
    ap.add_argument("--limit", type=int, default=0, help="0 = tümü")
    ap.add_argument("--max-deneme", type=int, default=3, help="Azami deneme sayısı (15-ülke U-07 için 5)")
    ap.add_argument("--ignore-log", action="store_true", help="Eski execution logunu yoksay")
    args = ap.parse_args()

    with GOREV_CSV.open() as f:
        rows = list(csv.DictReader(f))

    if args.ids.strip():
        hedef = sorted({int(x.strip()) for x in args.ids.split(",") if x.strip()})
    elif args.mod == "30d":
        hedef = [int(r["stan_id"]) for r in rows if int(r["I_ulke"]) == 30 and r["asiri_duzey"] == "dusuk"]
    elif args.mod == "30y":
        hedef = [int(r["stan_id"]) for r in rows if int(r["I_ulke"]) == 30 and r["asiri_duzey"] == "yuksek"]
    elif args.mod == "30_ve_4":
        hedef = [4] + [int(r["stan_id"]) for r in rows if int(r["I_ulke"]) == 30]
    elif args.mod == "15_tumu":
        hedef = [int(r["stan_id"]) for r in rows if int(r["I_ulke"]) == 15]
    else:
        hedef = [int(r["stan_id"]) for r in rows if int(r["I_ulke"]) == 30]

    done_ids = get_local_done_ids() | get_blob_done_ids()

    # Daha önce başlatılan ve hâlâ çalışanları tekrar başlatma
    active_sids = set()
    if EXEC_LOG.exists() and not args.ignore_log:
        with EXEC_LOG.open() as f:
            for r in csv.DictReader(f):
                if r.get("status") == "STARTED":
                    active_sids.add(int(r["stan_id"]))

    to_launch = [s for s in hedef if s not in done_ids and s not in active_sids]
    if args.limit > 0:
        to_launch = to_launch[: args.limit]

    print(
        f"=== Azure Run 3b-A ({args.mod}) | Hedef: {len(hedef)} | "
        f"Mevcut: {len([s for s in hedef if s in done_ids])} | "
        f"Önceki aktif: {len(active_sids)} | Şimdi başlatılacak: {len(to_launch)} ==="
    )

    file_exists = EXEC_LOG.exists()
    started = []
    failed = []
    with EXEC_LOG.open("a", newline="") as f:
        w = csv.writer(f)
        if not file_exists:
            w.writerow(["timestamp_utc", "stan_id", "execution_name", "status", "note"])
        for i, sid in enumerate(to_launch, 1):
            sd = get_start_deneme(sid)
            md = max(args.max_deneme, sd + 1)
            ok, msg = launch_one(sid, start_deneme=sd, max_deneme=md)
            ts = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
            note = f"d={sd}..{md}" if sd > 1 or md > 3 else ""
            if ok:
                started.append((sid, msg))
                w.writerow([ts, sid, msg, "STARTED", note])
                print(f"  [{i:2d}/{len(to_launch)}] stan_{sid:03d} (d={sd}..{md}) -> {msg} (OK)", flush=True)
            else:
                failed.append((sid, msg))
                w.writerow([ts, sid, "", "ERROR", msg])
                print(f"  [{i:2d}/{len(to_launch)}] stan_{sid:03d} -> HATA: {msg}", flush=True)
                # Kota hatasında döngüyü durdur ki gereksiz istek atmasın
                if "quota" in msg.lower() or "limit" in msg.lower() or "exceeded" in msg.lower() or "429" in msg:
                    print("  ! Kota/limit sinyali alındı; kalan görevler sonraki dalgaya bırakılıyor.", flush=True)
                    break
            f.flush()
            time.sleep(0.25)

    print(f"\nÖZET: Başlatılan={len(started)} | Hata/Ertelenen={len(failed)} | Kalan={len(to_launch) - len(started)}")


if __name__ == "__main__":
    main()
