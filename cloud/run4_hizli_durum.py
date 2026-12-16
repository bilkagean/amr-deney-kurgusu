#!/usr/bin/env python3
"""Paralel Run 4a+4b ilerleme kontrolü, artımlı rsync ve biten VM otomatik kapanışı."""
import json, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import run4_orkestrator as ork

fleet_file = ork.STATE_DIR / "fleet.json"
st = json.loads(fleet_file.read_text())
out_dir = ork.REPO / "output" / "08_benzetim" / "ana_run4_raw"
out_dir.mkdir(parents=True, exist_ok=True)
vtok = ork.VULTR_TOKEN_PATH.read_text().strip()
ltok = ork.LINODE_TOKEN_PATH.read_text().strip()

def sync_vm(vm):
    if vm.get("silindi"):
        return (vm, vm["n_hedef"], "SILINDI", False)
    user, ip = vm["user"], vm["ip"]
    r_home = "/root" if user == "root" else "/home/ubuntu"
    sudo = "sudo " if user != "root" else ""
    rex = ["--rsync-path=sudo rsync"] if user != "root" else []
    subprocess.run(
        ["rsync", "-az", *rex, "--include=dal_*.rds", "--exclude=*",
         "-e", f"ssh {' '.join(ork.SSH_OPTS)}", f"{user}@{ip}:/root/run4_work/out/", f"{out_dir}/"],
        capture_output=True, check=False, timeout=45
    )
    r = ork.ssh_cmd(
        user, ip,
        f"{sudo}bash -c 'echo N=$(ls /root/run4_work/out/dal_*.rds 2>/dev/null | wc -l) "
        f"R=$(pgrep -fc run4_worker || echo 0); tail -n 1 {r_home}/vm_master.log 2>/dev/null'",
        check=False
    )
    lines = [ln.strip() for ln in r.stdout.splitlines() if ln.strip()]
    n_uzak = 0; r_cnt = 0; last = ""
    if lines:
        for tok in lines[0].split():
            if tok.startswith("N="): n_uzak = int(tok[2:])
            elif tok.startswith("R="): r_cnt = int(tok[2:])
        last = lines[-1] if len(lines) > 1 else ""
    bitti = ("VM_BITTI" in last) and (n_uzak >= vm["n_hedef"])
    yeni_silindi = False
    if bitti:
        subprocess.run(
            ["rsync", "-az", *rex, "--include=dal_*.rds", "--exclude=*",
             "-e", f"ssh {' '.join(ork.SSH_OPTS)}", f"{user}@{ip}:/root/run4_work/out/", f"{out_dir}/"],
            check=True, timeout=60
        )
        if vm["provider"] == "vultr": ork.vultr_delete_vm(vtok, vm["id"])
        elif vm["provider"] == "linode": ork.linode_delete_vm(ltok, vm["id"])
        elif vm["provider"] == "aws":
            subprocess.run(["aws", "ec2", "terminate-instances", "--profile", "amr", "--region", "eu-north-1",
                            "--instance-ids", vm["id"]], capture_output=True, check=False)
        vm["silindi"] = True
        yeni_silindi = True
    return (vm, n_uzak, f"R={r_cnt} | {last[:50]}", yeni_silindi)

with ThreadPoolExecutor(max_workers=24) as ex:
    res = list(ex.map(sync_vm, st["vms"]))

fleet_file.write_text(json.dumps(st, indent=2))

by_p = {}
sorunlu = []
yeni_kapanan = []
for vm, n_u, info, ys in res:
    p = vm["provider"]
    by_p.setdefault(p, [0, 0, 0])
    if not vm.get("silindi"): by_p[p][0] += 1
    by_p[p][1] += n_u
    by_p[p][2] += vm["n_hedef"]
    if ys: yeni_kapanan.append(vm["label"])
    if not vm.get("silindi") and ("R=0" in info and "Docker" not in info and "VM_BITTI" not in info):
        sorunlu.append((vm["label"], n_u, vm["n_hedef"], info))

n_yerel = len(list(out_dir.glob("dal_*.rds")))
aktif_top = sum(v[0] for v in by_p.values())
for p, (va, dn, hd) in sorted(by_p.items()):
    print(f"  {p:7s}: {va:2d} aktif VM | {dn:4d}/{hd:4d} ({100*dn/max(hd,1):5.1f}%)")
print(f"YEREL TOPLAM: {n_yerel}/4000 ({100*n_yerel/4000:.1f}%) | Aktif VM: {aktif_top}/44")
if yeni_kapanan:
    print("OTOMATIK KAPATILAN:", ", ".join(yeni_kapanan))
if sorunlu:
    print("DIKKAT / SORUNLU VM:", sorunlu)
