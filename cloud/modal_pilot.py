"""
cloud/modal_pilot.py
Modal uzerinde 15 ve 30 ulkeli 100% YAPAY VERI hiz/RAM/maliyet pilot olcumu.
Hicbir gercek ATLAS/GLASS verisi gonderilmez (K1 korlugu tam).

Kullanim (kendi Mac Terminal'inde, depo kokunde):
    modal run cloud/modal_pilot.py
"""

from pathlib import Path
import csv
import subprocess
import time
import modal

app = modal.App("amr-modal-pilot")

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
    .add_local_file(str(Path(__file__).resolve().parent / "modal_pilot.R"), "/app/modal_pilot.R")
)

# Modal Starter standart (preemptible, region pinning yok) liste fiyatlari:
# CPU: $0.0000131 / fiziksel cekirdek-sn ($0.04716 / fiziksel cekirdek-saat)
# RAM: $0.00000222 / GiB-sn ($0.007992 / GiB-saat)
CPU_RATE_PER_CORE_SEC = 0.0000131
RAM_RATE_PER_GIB_SEC = 0.00000222
PILOT_CPU = 1.0       # 1 fiziksel cekirdek (= 2 vCPU)
PILOT_MEM_MIB = 2048  # 2 GiB RAM

# Apple M3'te olculen referans tek-cekirdek sureleri (scripts/06l ve 06m):
# 15 ulke: Yol A (50 x 2.813 = 140.65 sn) + 20 x panel (20 x 6.158 = 123.16 sn) = 263.81 sn
# 30 ulke: Yol A (50 x 5.570 = 278.50 sn) + 20 x panel (20 x 11.098 = 221.96 sn) = 500.46 sn
M3_REF = {
    15: {"yola50": 140.65, "panel20": 123.16, "toplam": 263.81},
    30: {"yola50": 278.50, "panel20": 221.96, "toplam": 500.46},
}


@app.function(
    image=image,
    cpu=PILOT_CPU,
    memory=PILOT_MEM_MIB,
    timeout=1800,
)
def run_pilot(i_ulke: int) -> dict:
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
        ["Rscript", "/app/modal_pilot.R", str(i_ulke)],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    duvar_sn = time.monotonic() - t0
    if proc.returncode != 0:
        raise RuntimeError(
            f"Rscript hata verdi (ulke={i_ulke}, rc={proc.returncode}):\n"
            f"STDOUT:\n{proc.stdout}\nSTDERR:\n{proc.stderr}"
        )

    parsed = None
    for line in proc.stdout.splitlines():
        if line.startswith("RESULT_CSV|"):
            parts = line.split("|")
            parsed = {
                "ulke": int(parts[1]),
                "cpu_model": parts[2],
                "nproc": int(parts[3]),
                "cpp_derleme_sn": float(parts[4]),
                "max_bit_fark": float(parts[5]),
                "yola_50_sn": float(parts[6]),
                "panel_20_sn": float(parts[7]),
                "demet_tek_sn": float(parts[8]),
                "paralel_2x_besdebir_sn": float(parts[9]),
                "demet_2isci_efektif_sn": float(parts[10]),
                "ht_verimi": float(parts[11]),
                "peak_rss_mb": float(parts[12]),
                "konteyner_duvar_sn": duvar_sn,
            }
            break

    if parsed is None:
        raise RuntimeError(f"RESULT_CSV satiri bulunamadi:\n{proc.stdout}\n{proc.stderr}")
    return parsed


@app.local_entrypoint()
def main():
    t_all0 = time.monotonic()
    print("=== Modal Pilot Baslatiliyor: 15 ve 30 ulke PARALEL (100% yapay veri) ===")
    sonuclar = list(run_pilot.map([15, 30]))
    toplam_duvar_sn = time.monotonic() - t_all0

    out_dir = Path(__file__).resolve().parent.parent / "output" / "08_modal_pilot"
    out_dir.mkdir(parents=True, exist_ok=True)
    csv_path = out_dir / "modal_pilot_sonuc.csv"
    txt_path = out_dir / "modal_pilot_ozet.txt"

    # Maliyet ve 96.000 tekrar projeksiyonu
    # 96.000 tekrar = 2.000 x (15 ulke tam Yol A demeti) + 2.000 x (30 ulke tam Yol A demeti)
    by_u = {r["ulke"]: r for r in sonuclar}
    rate_per_sec = PILOT_CPU * CPU_RATE_PER_CORE_SEC + (PILOT_MEM_MIB / 1024.0) * RAM_RATE_PER_GIB_SEC
    pilot_maliyet_usd = sum(r["konteyner_duvar_sn"] for r in sonuclar) * rate_per_sec

    # 1 fiziksel cekirdek (2 isci paralel) ve 1 isci (tek cekirdek) projeksiyonlari
    saat_1isci = (by_u[15]["demet_tek_sn"] * 2000 + by_u[30]["demet_tek_sn"] * 2000) / 3600.0
    saat_2isci = (by_u[15]["demet_2isci_efektif_sn"] * 2000 + by_u[30]["demet_2isci_efektif_sn"] * 2000) / 3600.0

    # 2 isci 1 fiziksel cekirdekte (2 GiB RAM) -> maliyet saat_2isci * 3600 * rate_per_sec
    usd_1isci_2gb = saat_1isci * 3600.0 * rate_per_sec
    usd_2isci_2gb = saat_2isci * 3600.0 * rate_per_sec
    # Eger 1 GiB RAM yeterliyse (peak RSS < 800 MiB):
    rate_1gb = PILOT_CPU * CPU_RATE_PER_CORE_SEC + 1.0 * RAM_RATE_PER_GIB_SEC
    usd_2isci_1gb = saat_2isci * 3600.0 * rate_1gb

    with open(csv_path, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(sonuclar[0].keys()))
        writer.writeheader()
        writer.writerows(sonuclar)

    lines = [
        "=== MODAL PILOT OLCUM OZETI (100% YAPAY VERI) ===",
        f"Toplam bekleme suresi (2 konteyner paralel): {toplam_duvar_sn:.1f} sn ({toplam_duvar_sn/60:.2f} dk)",
        f"Tahmini pilot maliyeti: ${pilot_maliyet_usd:.4f}",
        "",
    ]
    for u in (15, 30):
        r = by_u[u]
        ref = M3_REF[u]
        oran = r["demet_tek_sn"] / ref["toplam"]
        lines.extend([
            f"--- {u} ULKE (CPU: {r['cpu_model']}, nproc={r['nproc']}) ---",
            f"  Rcpp derleme: {r['cpp_derleme_sn']:.2f} sn | Yol A bit-farki: {r['max_bit_fark']:.1e}",
            f"  Yol A (50 cekilis):   Modal {r['yola_50_sn']:.2f} sn  vs  M3 {ref['yola50']:.2f} sn  ({r['yola_50_sn']/ref['yola50']:.2f}x)",
            f"  Panel CR2 (20 tekr.): Modal {r['panel_20_sn']:.2f} sn  vs  M3 {ref['panel20']:.2f} sn  ({r['panel_20_sn']/ref['panel20']:.2f}x)",
            f"  TOPLAM 1 demet (1 isci): Modal {r['demet_tek_sn']:.2f} sn ({r['demet_tek_sn']/60:.2f} dk) vs M3 {ref['toplam']:.2f} sn ({oran:.2f}x)",
            f"  2 isci / 1 fiz. cekirdek: efektif {r['demet_2isci_efektif_sn']:.2f} sn/demet (HT verimi: {r['ht_verimi']:.2f}x)",
            f"  Tepe RAM (1 isci VmHWM): {r['peak_rss_mb']:.1f} MiB | Konteyner suresi: {r['konteyner_duvar_sn']:.1f} sn",
            "",
        ])

    lines.extend([
        "=== ANA 96.000 TEKRAR (2.000 x 15-ulke + 2.000 x 30-ulke) KESIN PROJEKSIYON ===",
        f"  1 isci / fiz. cekirdek (cpu=1.0, 2 GiB): {saat_1isci:.1f} fiz.cek-sa  ->  ${usd_1isci_2gb:.2f}  (200 konteyner: {saat_1isci/200:.2f} sa)",
        f"  2 isci / fiz. cekirdek (cpu=1.0, 2 GiB): {saat_2isci:.1f} fiz.cek-sa  ->  ${usd_2isci_2gb:.2f}  (200 konteyner: {saat_2isci/200:.2f} sa)",
        f"  2 isci / fiz. cekirdek (cpu=1.0, 1 GiB): {saat_2isci:.1f} fiz.cek-sa  ->  ${usd_2isci_1gb:.2f}  (200 konteyner: {saat_2isci/200:.2f} sa)",
        f"  Starter $30 ucretsiz krediye sigiyor mu? -> {'EVET (2 isci 2 GiB)' if usd_2isci_2gb <= 29.0 else 'SINIRDA/ASIYOR'}",
    ])
    ozet = "\n".join(lines)
    txt_path.write_text(ozet + "\n")
    print("\n" + ozet)
    print(f"\nKaydedildi: {csv_path} ve {txt_path}")
