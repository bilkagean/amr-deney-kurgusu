"""
cloud/modal_benzetim_ana.py
Run 4a (15-ülke: 70 dondurulmuş Stan, katman başına tam 1.000 dal = 2.000 dal = 48.000 hücre-tekrar) ve
Run 4b (30-ülke: 70 dondurulmuş Stan, katman başına tam 1.000 dal = 2.000 dal = 48.000 hücre-tekrar).

Toplam: 140 dondurulmuş Stan (N-19 B, SHA-256 doğrulamalı), 4.000 dal, 96 hücre x 1.000 tekrar = 96.000 sonuç.
- B7: Posit CRAN 2025-12-01 tarihine sabitlenmiştir (U-06 ile aynı).
- U-11 (N-22 A): Derleme bayrakları -O3 -ffp-contract=off (-march=native KULLANILMAZ).
- K1 körlüğü: 0 bayt ham ATLAS/GLASS veya doğrulama verisi gönderilir.
"""

import csv
import hashlib
from pathlib import Path
import subprocess
import time
import modal

REPO = Path(__file__).resolve().parent.parent
PAKET_YOL = REPO / "output" / "08_benzetim" / "hazirlik" / "benzetim_parametre_paketi.rds"
MANIFEST_YOL = REPO / "output" / "08_benzetim" / "hazirlik" / "stan_140_dondurulmus_liste.csv"

app = modal.App("amr-benzetim-ana-run4-v2")

# B7 + U-11 (N-22 A): Sabit tarihli Posit CRAN 2025-12-01 + taşınabilir -O3 -ffp-contract=off (-march=native YOK)
image = (
    modal.Image.from_registry("rocker/r-ver:4.5.1", add_python="3.12")
    .apt_install(
        "build-essential",
        "gfortran",
        "libblas-dev",
        "liblapack-dev",
        "libcurl4-openssl-dev",
        "libssl-dev",
        "libxml2-dev",
        "zlib1g-dev",
        "pkg-config",
    )
    .run_commands(
        "mkdir -p /root/.R && "
        "printf 'CXX17FLAGS = -O3 -ffp-contract=off -fPIC\\nCXXFLAGS = -O3 -ffp-contract=off -fPIC\\n' > /root/.R/Makevars && "
        "Rscript -e \"options(repos = c(CRAN = 'https://packagemanager.posit.co/cran/__linux__/noble/2025-12-01')); "
        "install.packages(c('data.table', 'Rcpp', 'fixest', 'clubSandwich', 'did', 'matrixStats'), Ncpus = 4); "
        "stopifnot(all(c('data.table', 'Rcpp', 'fixest', 'clubSandwich', 'did', 'matrixStats') %in% rownames(installed.packages())))\""
    )
    .add_local_file(str(REPO / "R" / "suzgec_yola.cpp"), "/app/suzgec_yola.cpp")
    .add_local_file(str(REPO / "R" / "benzetim_veri_uret.R"), "/app/benzetim_veri_uret.R")
    .add_local_file(str(REPO / "R" / "cr2_yardimci.R"), "/app/cr2_yardimci.R")
    .add_local_file(str(REPO / "cloud" / "modal_benzetim_isci.R"), "/app/modal_benzetim_isci.R")
    .add_local_file(str(PAKET_YOL), "/app/benzetim_parametre_paketi.rds")
)


def _calistir_dal(gorev: tuple[int, int, bytes]) -> tuple[int, int, float, bytes]:
    stan_id, dal_idx, stan_bytes = gorev
    stan_path = Path(f"/tmp/stan_{stan_id:03d}.rds")
    out_path = Path(f"/tmp/out_{stan_id:03d}_{dal_idx:02d}.rds")
    stan_path.write_bytes(stan_bytes)

    env = {
        "PATH": "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
        "HOME": "/root",
        "TMPDIR": "/tmp",
        "LANG": "C.UTF-8",
        "LC_ALL": "C.UTF-8",
        "OMP_NUM_THREADS": "1",
        "OPENBLAS_NUM_THREADS": "1",
        "MKL_NUM_THREADS": "1",
        "R_DATATABLE_NUM_THREADS": "1",
        "PKG_CXXFLAGS": "-O3 -ffp-contract=off",
    }
    t0 = time.monotonic()
    proc = subprocess.run(
        [
            "Rscript",
            "/app/modal_benzetim_isci.R",
            "/app/suzgec_yola.cpp",
            "/app/benzetim_veri_uret.R",
            "/app/benzetim_parametre_paketi.rds",
            str(stan_path),
            str(dal_idx),
            "0",
            str(out_path),
            "woodbury",
        ],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    wall = time.monotonic() - t0
    if proc.returncode != 0 or not out_path.exists():
        raise RuntimeError(
            f"Run 4 hata (stan={stan_id}, dal={dal_idx}, rc={proc.returncode}):\n"
            f"STDOUT:\n{proc.stdout}\nSTDERR:\n{proc.stderr}"
        )
    return stan_id, dal_idx, wall, out_path.read_bytes()


@app.function(
    image=image,
    cpu=1.0,
    memory=1280,
    timeout=3600,
    retries=modal.Retries(max_retries=2, initial_delay=5.0),
)
def run_branch_15(gorev: tuple[int, int, bytes]) -> tuple[int, int, float, bytes]:
    return _calistir_dal(gorev)


@app.function(
    image=image,
    cpu=1.0,
    memory=1536,
    timeout=3600,
    retries=modal.Retries(max_retries=2, initial_delay=5.0),
)
def run_branch_30(gorev: tuple[int, int, bytes]) -> tuple[int, int, float, bytes]:
    return _calistir_dal(gorev)


def _yukle_dondurulmus_manifest(grup: int) -> list[dict]:
    if not MANIFEST_YOL.exists():
        raise FileNotFoundError(f"Dondurulmuş 140 Stan listesi bulunamadı: {MANIFEST_YOL}")
    with open(MANIFEST_YOL, newline="") as f:
        rows = [r for r in csv.DictReader(f) if int(r["I_ulke"]) == grup]
    toplam_dal = sum(int(r["n_dal"]) for r in rows)
    if toplam_dal != 2000:
        raise ValueError(f"Grup {grup} için toplam dal {toplam_dal} != 2000!")
    return rows


@app.local_entrypoint()
def main(grup: int = 15):
    if grup not in (15, 30):
        raise ValueError("--grup yalnız 15 (Run 4a) veya 30 (Run 4b) olabilir.")

    satirlar = _yukle_dondurulmus_manifest(grup)
    out_dir = REPO / "output" / "08_benzetim" / "ana_run4_raw"
    out_dir.mkdir(parents=True, exist_ok=True)

    stan_cache: dict[int, bytes] = {}
    gorevler = []
    atlanan = 0
    for r in satirlar:
        sid = int(r["stan_id"])
        n_dal = int(r["n_dal"])
        rds_p = REPO / r["rds_dosya"]
        if not rds_p.exists():
            raise FileNotFoundError(f"Eksik Stan dosyası: {rds_p}")
        veri_b = rds_p.read_bytes()
        sha = hashlib.sha256(veri_b).hexdigest()
        if sha != r["rds_sha256"]:
            raise ValueError(f"SHA-256 uyuşmazlığı: stan_{sid:03d}.rds ({sha} != {r['rds_sha256']})")
        stan_cache[sid] = veri_b
        for dal in range(1, n_dal + 1):
            hedef = out_dir / f"dal_{sid:03d}_{dal:02d}.rds"
            if hedef.exists():
                atlanan += 1
            else:
                gorevler.append((sid, dal, stan_cache[sid]))

    print(
        f"=== Run 4{'a' if grup == 15 else 'b'} ({grup}-ülke, dondurulmuş {len(satirlar)} Stan) | "
        f"Yeni dal: {len(gorevler)} | Checkpoint atlanan: {atlanan} | Toplam: 2.000 dal (48.000 sonuç) ==="
    )
    if not gorevler:
        print("Tüm dallar zaten tamamlanmış!")
        return

    fn = run_branch_15 if grup == 15 else run_branch_30
    mem_gib = 1.25 if grup == 15 else 1.50
    t0 = time.monotonic()
    toplam_sn = 0.0
    biten = 0
    for sid, dal, wall, veri in fn.map(gorevler, order_outputs=False):
        (out_dir / f"dal_{sid:03d}_{dal:02d}.rds").write_bytes(veri)
        toplam_sn += wall
        biten += 1
        if biten % 200 == 0 or biten == len(gorevler):
            gecen = time.monotonic() - t0
            cek_sa = toplam_sn / 3600.0
            maliyet = cek_sa * (0.0473 + mem_gib * 0.0080)
            print(
                f"  İlerleme: {biten}/{len(gorevler)} ({100*biten/len(gorevler):.1f}%) | "
                f"Duvar: {gecen/60:.1f} dk | Çek-sa: {cek_sa:.1f} | Tahmini maliyet: ${maliyet:.2f}"
            )

    duvar = time.monotonic() - t0
    cek_sa = toplam_sn / 3600.0
    tah_usd = cek_sa * (0.0473 + mem_gib * 0.0080)
    print(
        f"TAMAMLANDI (Run 4{'a' if grup == 15 else 'b'}) | "
        f"Duvar: {duvar/60:.1f} dk | Toplam çek-sa: {cek_sa:.2f} | Tahmini maliyet: ${tah_usd:.2f}"
    )
