"""
cloud/modal_benzetim_pilot.py
Run 2 (Pilot Modal): Run 1'de GCP'de üretilen 10 adet 15-ülke Stan kalıbının her birinden
20 bağımsız dal (10 x 20 = 200 Yol A demeti = 4.800 senaryo sonucu, D = 50 çekiliş)
ARTI aynı 200 dalda 2 kritik boş hücre için D = 50 vs D = 200 eşleştirilmiş kontrolü.

K1 körlüğü: 0 bayt ham ATLAS/GLASS veya doğrulama verisi gönderilir; yalnız 11 KB'lık
keşif parametre paketi ve Run 1 sentetik Stan kalıpları (/app/stan_pilot/*.rds) gider.

Kullanım (Run 1 bittikten ve kullanıcı onayladıktan sonra kendi Mac Terminal'inde):
    modal run cloud/modal_benzetim_pilot.py
"""

from pathlib import Path
import subprocess
import time
import modal

REPO = Path(__file__).resolve().parent.parent
PAKET_YOL = REPO / "output" / "08_benzetim" / "hazirlik" / "benzetim_parametre_paketi.rds"
STAN_PILOT_DIR = REPO / "output" / "08_benzetim" / "stan_pilot"

app = modal.App("amr-benzetim-pilot-run2")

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
        "Rscript -e \"options(repos = c(CRAN = 'https://packagemanager.posit.co/cran/__linux__/noble/latest')); "
        "install.packages(c('data.table', 'Rcpp', 'fixest', 'clubSandwich', 'did', 'matrixStats'), Ncpus = 4); "
        "stopifnot(all(c('data.table', 'Rcpp', 'fixest', 'clubSandwich', 'did', 'matrixStats') %in% rownames(installed.packages())))\""
    )
    .add_local_file(str(REPO / "R" / "suzgec_yola.cpp"), "/app/suzgec_yola.cpp")
    .add_local_file(str(REPO / "R" / "benzetim_veri_uret.R"), "/app/benzetim_veri_uret.R")
    .add_local_file(str(REPO / "R" / "cr2_yardimci.R"), "/app/cr2_yardimci.R")
    .add_local_file(str(REPO / "cloud" / "modal_benzetim_isci.R"), "/app/modal_benzetim_isci.R")
    .add_local_file(str(PAKET_YOL), "/app/benzetim_parametre_paketi.rds")
)


@app.function(
    image=image,
    cpu=1.0,
    memory=1280,  # 1.25 GiB (pilot tepe RAM 668 MiB -> bol pay)
    timeout=3600,
    retries=modal.Retries(max_retries=2, initial_delay=5.0),
)
def run_pilot_branch(gorev: tuple[int, int, bytes]) -> tuple[int, int, float, bytes]:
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
            "1",  # pilot_50_200 = TRUE
            str(out_path),
        ],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    wall = time.monotonic() - t0
    if proc.returncode != 0 or not out_path.exists():
        raise RuntimeError(
            f"Modal pilot hata (stan={stan_id}, dal={dal_idx}, rc={proc.returncode}):\n"
            f"STDOUT:\n{proc.stdout}\nSTDERR:\n{proc.stderr}"
        )
    return stan_id, dal_idx, wall, out_path.read_bytes()


@app.local_entrypoint()
def main():
    aday_ids = list(range(1, 11))  # 15-ülke pilot Stan adayları (yüksek aşırı yayılım)
    pilot_ids = [sid for sid in aday_ids if (STAN_PILOT_DIR / f"stan_{sid:03d}.rds").exists()]
    eksik = [sid for sid in aday_ids if sid not in pilot_ids]
    if len(pilot_ids) < 5:
        raise FileNotFoundError(
            f"Run 1 GCP Stan dosyaları yetersiz ({len(pilot_ids)} mevcut, eksik: {eksik})."
        )
    if eksik:
        print(f"Not: Run 1'de yakınsamayan {eksik} atlanıyor; hazır {len(pilot_ids)} Stan ile pilot koşuluyor (Seçenek B).")

    out_dir = REPO / "output" / "08_benzetim" / "pilot_run2_v2_raw"
    out_dir.mkdir(parents=True, exist_ok=True)

    stan_cache = {sid: (STAN_PILOT_DIR / f"stan_{sid:03d}.rds").read_bytes() for sid in pilot_ids}
    gorevler = []
    for sid in pilot_ids:
        for dal in range(1, 21):
            hedef = out_dir / f"dal_{sid:03d}_{dal:02d}.rds"
            if not hedef.exists():
                gorevler.append((sid, dal, stan_cache[sid]))

    print(f"=== Run 2 Modal Pilot: {len(gorevler)} yeni dal ({len(pilot_ids)} Stan x 20 dal + 50/200 kontrol) ===")
    t0 = time.monotonic()
    toplam_sn = 0.0
    for sid, dal, wall, veri in run_pilot_branch.map(gorevler, order_outputs=False):
        (out_dir / f"dal_{sid:03d}_{dal:02d}.rds").write_bytes(veri)
        toplam_sn += wall
    duvar = time.monotonic() - t0
    cek_sa = toplam_sn / 3600.0
    tah_usd = cek_sa * (0.0473 + 1.25 * 0.0080)
    print(f"TAMAMLANDI | Duvar: {duvar/60:.1f} dk | Toplam çek.-sa: {cek_sa:.2f} | Tahmini maliyet: ${tah_usd:.2f}")
    print("Özet ve ICC hesabı için şimdi yerel olarak çalıştır: Rscript scripts/08c_pilot_ozet.R")
