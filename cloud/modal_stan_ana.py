"""
cloud/modal_stan_ana.py
Run 3b-M (Modal.com) paralel sentetik Stan uyum işçisi (S-08 + U-04).

Özellikler:
- Azure işçisiyle BİREBİR aynı R 4.5.1 + sabit tarihli Posit CRAN (2025-12-01, B7) +
  CmdStan 2.40.0 + önceden derlenmiş temel_model_e1_egitim + cloud/azure_stan_isci.R.
- K1 körlüğü: 0 bayt ham ATLAS/GLASS veya doğrulama/2017-2025 verisi gider;
  yalnız 11 KB keşif parametre özeti ve yapay eğitim verisi üreteci yüklenir.
- Tam checkpoint: output/08_benzetim/stan_uyumlar/stan_XXX.rds varsa atlar;
  her uyum biter bitmez diske yazar (order_outputs=False).

Kullanım (kullanıcı onayı sonrası kendi Mac Terminal'inde):
    modal run cloud/modal_stan_ana.py --mod 15              # Yalnız kalan 15-ülke (~79 uyum, ~30 dk, ~$5)
    modal run cloud/modal_stan_ana.py --mod 30y             # Yalnız kalan 30-yüksek (26 uyum, ~65 dk, ~$7)
    modal run cloud/modal_stan_ana.py --mod 15_ve_30y       # Kalan 15-ülke + 30-yüksek (~105 uyum, ~100 dk, ~$12)
    modal run cloud/modal_stan_ana.py --ids "11,12,51"      # Seçili stan_id listesi
"""

from pathlib import Path
import csv
import subprocess
import time
import modal

REPO = Path(__file__).resolve().parent.parent
GOREV_CSV = REPO / "output" / "08_benzetim" / "hazirlik" / "stan_gorev_listesi.csv"
PAKET_RDS = REPO / "output" / "08_benzetim" / "hazirlik" / "benzetim_parametre_paketi.rds"
STAN_DIR = REPO / "output" / "08_benzetim" / "stan_uyumlar"

app = modal.App("amr-benzetim-stan-run3b")

image = (
    modal.Image.from_registry("rocker/r-ver:4.5.1", add_python="3.12")
    .apt_install(
        "build-essential",
        "g++",
        "make",
        "curl",
        "ca-certificates",
        "libcurl4-openssl-dev",
        "libssl-dev",
        "libxml2-dev",
        "zlib1g-dev",
    )
    .run_commands(
        "Rscript -e \"options(repos = c(CRAN = 'https://packagemanager.posit.co/cran/__linux__/noble/2025-12-01')); "
        "install.packages(c('data.table', 'posterior', 'jsonlite', 'processx', 'checkmate', 'R6'), Ncpus = 4); "
        "install.packages('cmdstanr', repos = c('https://stan-dev.r-universe.dev', getOption('repos')))\"",
        "mkdir -p /opt/cmdstan && "
        "Rscript -e \"cmdstanr::install_cmdstan(dir = '/opt/cmdstan', version = '2.40.0', cores = 4, quiet = FALSE)\"",
    )
    .add_local_file(
        str(REPO / "stan" / "temel_model_e1_egitim.stan"),
        "/app/temel_model_e1_egitim.stan",
        copy=True,
    )
    .run_commands(
        "Rscript -e \"cmdstanr::set_cmdstan_path('/opt/cmdstan/cmdstan-2.40.0'); "
        "m <- cmdstanr::cmdstan_model('/app/temel_model_e1_egitim.stan', stanc_options = list('O1')); "
        "stopifnot(file.exists('/app/temel_model_e1_egitim')); "
        "cat('Derlendi OK: /app/temel_model_e1_egitim\\n')\""
    )
    .add_local_file(str(REPO / "R" / "benzetim_veri_uret.R"), "/app/benzetim_veri_uret.R")
    .add_local_file(str(GOREV_CSV), "/app/stan_gorev_listesi.csv")
    .add_local_file(str(PAKET_RDS), "/app/benzetim_parametre_paketi.rds")
    .add_local_file(str(REPO / "cloud" / "azure_stan_isci.R"), "/app/azure_stan_isci.R")
)


@app.function(
    image=image,
    cpu=4.0,
    memory=8192,
    timeout=18000,
    max_containers=45,
    retries=modal.Retries(max_retries=1, initial_delay=10.0),
)
def run_stan_fit(sid: int) -> tuple[int, float, bool, bytes | None, bytes | None, str]:
    out_dir = Path(f"/tmp/stan_out_{sid:03d}")
    out_dir.mkdir(parents=True, exist_ok=True)

    env = {
        "PATH": "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
        "HOME": "/root",
        "TMPDIR": "/tmp",
        "LANG": "C.UTF-8",
        "LC_ALL": "C.UTF-8",
        "CMDSTAN": "/opt/cmdstan/cmdstan-2.40.0",
        "AMR_APP_DIR": "/app",
        "AMR_ORTAM": "modal",
        "OMP_NUM_THREADS": "1",
        "OPENBLAS_NUM_THREADS": "1",
        "MKL_NUM_THREADS": "1",
        "R_DATATABLE_NUM_THREADS": "1",
    }

    t0 = time.monotonic()
    proc = subprocess.run(
        ["Rscript", "/app/azure_stan_isci.R", str(sid), str(out_dir)],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    wall = time.monotonic() - t0

    rds_path = out_dir / f"stan_{sid:03d}.rds"
    tes_path = out_dir / f"stan_{sid:03d}_teshis.csv"
    rds_bytes = rds_path.read_bytes() if rds_path.exists() else None
    tes_bytes = tes_path.read_bytes() if tes_path.exists() else None

    log_lines = (proc.stdout + "\n" + proc.stderr).strip().splitlines()
    tail_log = "\n".join(log_lines[-8:])
    if proc.returncode != 0:
        raise RuntimeError(f"Modal Stan hatası (stan={sid}, rc={proc.returncode}):\n{tail_log}")

    ok = rds_bytes is not None
    return sid, wall, ok, rds_bytes, tes_bytes, tail_log


def _parse_ids(id_str: str) -> list[int]:
    out: list[int] = []
    for part in id_str.split(","):
        part = part.strip()
        if not part:
            continue
        if ":" in part:
            a, b = part.split(":", 1)
            out.extend(range(int(a), int(b) + 1))
        else:
            out.append(int(part))
    return sorted(set(out))


@app.local_entrypoint()
def main(mod: str = "15_ve_30y", ids: str = "", atla: str = "4"):
    STAN_DIR.mkdir(parents=True, exist_ok=True)
    skip_ids = set(_parse_ids(atla)) if atla.strip() else set()

    with GOREV_CSV.open() as f:
        rows = list(csv.DictReader(f))
    meta = {int(r["stan_id"]): (int(r["I_ulke"]), r["asiri_duzey"]) for r in rows}

    if ids.strip():
        hedef_ids = _parse_ids(ids)
    elif mod == "15":
        hedef_ids = [int(r["stan_id"]) for r in rows if int(r["I_ulke"]) == 15]
    elif mod == "30y":
        hedef_ids = [
            int(r["stan_id"])
            for r in rows
            if int(r["I_ulke"]) == 30 and r["asiri_duzey"] == "yuksek"
        ]
    elif mod == "15_ve_30y":
        hedef_ids = [
            int(r["stan_id"])
            for r in rows
            if int(r["I_ulke"]) == 15 or (int(r["I_ulke"]) == 30 and r["asiri_duzey"] == "yuksek")
        ]
    elif mod == "tumu":
        hedef_ids = [int(r["stan_id"]) for r in rows]
    else:
        raise ValueError("--mod yalnız '15', '30y', '15_ve_30y' veya 'tumu' olabilir (veya --ids kullan).")

    eksik_ids = []
    mevcut = 0
    for sid in hedef_ids:
        if (STAN_DIR / f"stan_{sid:03d}.rds").exists():
            mevcut += 1
        elif sid in skip_ids and not ids.strip():
            continue
        else:
            eksik_ids.append(sid)

    n15 = sum(1 for s in eksik_ids if meta[s][0] == 15)
    n30 = sum(1 for s in eksik_ids if meta[s][0] == 30)
    print(
        f"=== Run 3b-M Modal Stan | Hedef: {len(eksik_ids)} yeni uyum "
        f"({n15}x 15-ülke, {n30}x 30-ülke) | Checkpoint mevcut: {mevcut} | Atlanan: {sorted(skip_ids)} ==="
    )
    if not eksik_ids:
        print("Tüm hedef Stan uyumları zaten mevcut!")
        return

    t0 = time.monotonic()
    toplam_sn = 0.0
    biten = 0
    gecen_say = 0
    basarisiz = []

    for sid, wall, ok, rds_bytes, tes_bytes, tail_log in run_stan_fit.map(eksik_ids, order_outputs=False):
        biten += 1
        toplam_sn += wall
        if tes_bytes is not None:
            (STAN_DIR / f"stan_{sid:03d}_teshis.csv").write_bytes(tes_bytes)
        if ok and rds_bytes is not None:
            (STAN_DIR / f"stan_{sid:03d}.rds").write_bytes(rds_bytes)
            gecen_say += 1
            durum = "GECTI"
        else:
            basarisiz.append(sid)
            durum = "YAKINSAMADI"

        duvar_dk = (time.monotonic() - t0) / 60.0
        cek_sa = (toplam_sn * 4.0) / 3600.0
        # 4 vCPU * $0.0473 + 8 GiB * $0.0080 = $0.2532 / konteyner-saat
        tah_usd = (toplam_sn / 3600.0) * (4.0 * 0.0473 + 8.0 * 0.0080)
        I_u, asiri = meta[sid]
        print(
            f"  [{biten:3d}/{len(eksik_ids)}] stan_{sid:03d} (I={I_u} {asiri:6s}) | "
            f"fit={wall/60:5.1f} dk | {durum} | Duvar={duvar_dk:5.1f} dk | "
            f"vCPU-sa={cek_sa:6.1f} | Tahmini=${tah_usd:5.2f}"
        )

    duvar_dk = (time.monotonic() - t0) / 60.0
    cek_sa = (toplam_sn * 4.0) / 3600.0
    tah_usd = (toplam_sn / 3600.0) * (4.0 * 0.0473 + 8.0 * 0.0080)
    print(
        f"\n=== TAMAMLANDI (Run 3b-M) | Geçen: {gecen_say}/{len(eksik_ids)} | "
        f"Başarısız: {basarisiz} | Duvar: {duvar_dk:.1f} dk | "
        f"Toplam vCPU-sa: {cek_sa:.1f} | Tahmini maliyet: ${tah_usd:.2f} ==="
    )
