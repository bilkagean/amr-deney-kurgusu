"""
cloud/modal_benzetim_ana.py
Run 4a (15-ülke: 100 Stan x 20 dal = 2.000 dal = 48.000 hücre-tekrar) ve
Run 4b (30-ülke: 100 Stan x 20 dal = 2.000 dal = 48.000 hücre-tekrar) ana Modal koşusu.

Toplam: 96 hücre x 1.000 tekrar = 96.000 sonuç (S-08 + S-09 H3-B).
- Run 2 (modal_benzetim_pilot.py) ile BİREBİR AYNI Docker imajı kullanır -> 0 sn yeniden derleme.
- Tam checkpoint / devam etme: output/08_benzetim/ana_run4_raw/dal_<stan>_<dal>.rds varsa atlar.
- K1 körlüğü: 0 bayt ham ATLAS/GLASS veya doğrulama verisi gönderilir.

Kullanım (Run 3 bittikten ve kullanıcı onayladıktan sonra kendi Mac Terminal'inde):
    modal run cloud/modal_benzetim_ana.py --grup 15   # Run 4a (~49 dk, ~$9.30)
    modal run cloud/modal_benzetim_ana.py --grup 30   # Run 4b (~1.5 sa, ~$17.40)
"""

from pathlib import Path
import subprocess
import time
import modal

REPO = Path(__file__).resolve().parent.parent
PAKET_YOL = REPO / "output" / "08_benzetim" / "hazirlik" / "benzetim_parametre_paketi.rds"
STAN_ANA_DIR = REPO / "output" / "08_benzetim" / "stan_uyumlar"
STAN_PILOT_DIR = REPO / "output" / "08_benzetim" / "stan_pilot"

app = modal.App("amr-benzetim-ana-run4")

# Run 2 (modal_benzetim_pilot.py) ile karakter karakter aynı imaj -> anında önbellek isabeti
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
            "0",  # pilot_50_200 = FALSE (ana D = 50 koşusu)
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
            f"Modal ana hata (stan={stan_id}, dal={dal_idx}, rc={proc.returncode}):\n"
            f"STDOUT:\n{proc.stdout}\nSTDERR:\n{proc.stderr}"
        )
    return stan_id, dal_idx, wall, out_path.read_bytes()


@app.function(
    image=image,
    cpu=1.0,
    memory=1280,  # 1.25 GiB (15-ülke ölçülen tepe 668 MiB)
    timeout=3600,
    retries=modal.Retries(max_retries=2, initial_delay=5.0),
)
def run_branch_15(gorev: tuple[int, int, bytes]) -> tuple[int, int, float, bytes]:
    return _calistir_dal(gorev)


@app.function(
    image=image,
    cpu=1.0,
    memory=1536,  # 1.50 GiB (30-ülke ölçülen tepe 892 MiB)
    timeout=3600,
    retries=modal.Retries(max_retries=2, initial_delay=5.0),
)
def run_branch_30(gorev: tuple[int, int, bytes]) -> tuple[int, int, float, bytes]:
    return _calistir_dal(gorev)


def _stan_yol_bul(sid: int) -> Path | None:
    ad = f"stan_{sid:03d}.rds"
    for d in (STAN_ANA_DIR, STAN_PILOT_DIR):
        p = d / ad
        if p.exists():
            return p
    return None


@app.local_entrypoint()
def main(grup: int = 15):
    if grup not in (15, 30):
        raise ValueError("--grup yalnız 15 (Run 4a) veya 30 (Run 4b) olabilir.")

    hedef_ids = list(range(1, 101)) if grup == 15 else list(range(101, 201))
    yollar = {sid: _stan_yol_bul(sid) for sid in hedef_ids}
    eksik = [sid for sid, p in yollar.items() if p is None]
    if eksik:
        raise FileNotFoundError(
            f"Eksik Stan kalıpları ({len(eksik)} adet, ilk 10: {eksik[:10]}). "
            f"Önce Run 3 çıktılarını {STAN_ANA_DIR} içine indir."
        )

    out_dir = REPO / "output" / "08_benzetim" / "ana_run4_raw"
    out_dir.mkdir(parents=True, exist_ok=True)

    stan_cache = {sid: p.read_bytes() for sid, p in yollar.items()}
    gorevler = []
    atlanan = 0
    for sid in hedef_ids:
        for dal in range(1, 21):
            hedef = out_dir / f"dal_{sid:03d}_{dal:02d}.rds"
            if hedef.exists():
                atlanan += 1
            else:
                gorevler.append((sid, dal, stan_cache[sid]))

    print(
        f"=== Run 4{'a' if grup == 15 else 'b'} ({grup}-ülke) | "
        f"Yeni dal: {len(gorevler)} | Checkpoint atlanan: {atlanan} | "
        f"Toplam hedef: {len(hedef_ids) * 20} dal ({len(hedef_ids) * 20 * 24:,} hücre-tekrar) ==="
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
    if grup == 30:
        print("Tüm 96.000 tamamlandıysa rapor için: Rscript scripts/08e_benzetim_raporu.R")
