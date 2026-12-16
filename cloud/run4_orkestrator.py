#!/usr/bin/env python3
"""
cloud/run4_orkestrator.py
Run 4 Pilot (N-02 7 koşul) ve Run 4a+4b (karma bulut: Vultr 120 vCPU + AWS eu-north-1 64 vCPU
+ Linode 40 CPU = 224 vCPU; U-12) otomatik dağıtım, eşzamanlama ve kapanış orkestratörü.

Gizlilik ve K1 körlüğü (S-08 Kural 6):
  - Yalnız cloud/run4_paketle.sh ile doğrulanan 0-bayt ham/K1 verili run4_girdi.tar.gz gönderilir.
  - Tokenlar yalnız ~/.config/vultr_token, ~/.config/linode_token ve AWS profili (amr) üzerinden okunur.
  - Tüm AWS bölgesel kaynakları yalnız eu-north-1 bölgesinde açılır ve iş bitince silinir.
"""

import argparse
import csv
import json
import os
from pathlib import Path
import subprocess
import sys
import time
import urllib.request

REPO = Path(__file__).resolve().parent.parent
MANIFEST = REPO / "output" / "08_benzetim" / "hazirlik" / "stan_140_dondurulmus_liste.csv"
STATE_DIR = Path("/tmp/amr_run4_state")
SSH_KEY = Path.home() / ".ssh" / "id_ed25519_amr_linode"
SSH_PUB = Path.home() / ".ssh" / "id_ed25519_amr_linode.pub"
VULTR_TOKEN_PATH = Path.home() / ".config" / "vultr_token"
LINODE_TOKEN_PATH = Path.home() / ".config" / "linode_token"

SSH_OPTS = [
    "-i", str(SSH_KEY),
    "-o", "StrictHostKeyChecking=no",
    "-o", "UserKnownHostsFile=/dev/null",
    "-o", "ConnectTimeout=15",
    "-o", "ServerAliveInterval=30",
]


def http_json(url: str, token: str, method: str = "GET", payload: dict | None = None) -> dict:
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=30) as resp:
        body = resp.read().decode("utf-8")
        return json.loads(body) if body.strip() else {}


def vultr_ssh_key_id(token: str) -> str:
    pub = SSH_PUB.read_text().strip()
    keys = http_json("https://api.vultr.com/v2/ssh-keys", token).get("ssh_keys", [])
    for k in keys:
        if k.get("ssh_key", "").strip() == pub:
            return k["id"]
    res = http_json("https://api.vultr.com/v2/ssh-keys", token, method="POST",
                    payload={"name": "amr-run4-ed25519", "ssh_key": pub})
    return res["ssh_key"]["id"]


def vultr_create_vm(token: str, label: str, ssh_id: str, plan: str = "vhp-12c-24gb-amd") -> dict:
    res = http_json(
        "https://api.vultr.com/v2/instances",
        token,
        method="POST",
        payload={
            "region": "fra",
            "plan": plan,
            "os_id": 2284,  # Ubuntu 24.04 LTS x64
            "label": label,
            "hostname": label,
            "sshkey_id": [ssh_id],
            "backups": "disabled",
            "enable_ipv6": False,
        },
    )
    return res["instance"]


def vultr_wait_ip(token: str, inst_id: str, timeout: int = 240) -> str:
    t0 = time.monotonic()
    while time.monotonic() - t0 < timeout:
        inst = http_json(f"https://api.vultr.com/v2/instances/{inst_id}", token)["instance"]
        ip = inst.get("main_ip", "")
        if inst.get("status") == "active" and ip and ip != "0.0.0.0":
            return ip
        time.sleep(5)
    raise TimeoutError(f"Vultr VM aktif olmadı: {inst_id}")


def vultr_delete_vm(token: str, inst_id: str) -> None:
    try:
        http_json(f"https://api.vultr.com/v2/instances/{inst_id}", token, method="DELETE")
    except Exception as exc:
        print(f"UYARI: Vultr silme hatası ({inst_id}): {exc}")


def linode_create_vm(token: str, label: str, plan: str = "g6-dedicated-4") -> dict:
    pub = SSH_PUB.read_text().strip()
    import secrets
    res = http_json(
        "https://api.linode.com/v4/linode/instances",
        token,
        method="POST",
        payload={
            "region": "eu-central",
            "type": plan,
            "image": "linode/ubuntu24.04",
            "label": label,
            "root_pass": secrets.token_urlsafe(24) + "Aa1!",
            "authorized_keys": [pub],
            "booted": True,
        },
    )
    return res


def linode_wait_ip(token: str, inst_id: int, timeout: int = 240) -> str:
    t0 = time.monotonic()
    while time.monotonic() - t0 < timeout:
        inst = http_json(f"https://api.linode.com/v4/linode/instances/{inst_id}", token)
        if inst.get("status") == "running" and inst.get("ipv4"):
            return inst["ipv4"][0]
        time.sleep(5)
    raise TimeoutError(f"Linode VM aktif olmadı: {inst_id}")


def linode_delete_vm(token: str, inst_id: int) -> None:
    try:
        http_json(f"https://api.linode.com/v4/linode/instances/{inst_id}", token, method="DELETE")
    except Exception as exc:
        print(f"UYARI: Linode silme hatası ({inst_id}): {exc}")


def wait_ssh(user: str, ip: str, timeout: int = 240) -> None:
    t0 = time.monotonic()
    while time.monotonic() - t0 < timeout:
        r = subprocess.run(
            ["ssh", *SSH_OPTS, f"{user}@{ip}", "echo SSH_OK"],
            capture_output=True, text=True, check=False,
        )
        if r.returncode == 0 and "SSH_OK" in r.stdout:
            return
        time.sleep(5)
    raise TimeoutError(f"SSH hazır olmadı: {user}@{ip}")


def scp_to(local: Path, user: str, ip: str, remote: str) -> None:
    subprocess.run(["scp", *SSH_OPTS, str(local), f"{user}@{ip}:{remote}"], check=True)


def ssh_cmd(user: str, ip: str, cmd: str, check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(["ssh", *SSH_OPTS, f"{user}@{ip}", cmd], capture_output=True, text=True, check=check)


def load_all_4000_tasks(out_dir: Path) -> list[tuple[int, int, int]]:
    """Returns list of (stan_id, dal_idx, I_ulke) not yet present in out_dir."""
    tasks = []
    with open(MANIFEST, newline="") as f:
        for r in csv.DictReader(f):
            sid = int(r["stan_id"])
            n_dal = int(r["n_dal"])
            i_ulke = int(r["I_ulke"])
            for dal in range(1, n_dal + 1):
                p = out_dir / f"dal_{sid:03d}_{dal:02d}.rds"
                if not (p.exists() and p.stat().st_size > 1000):
                    tasks.append((sid, dal, i_ulke))
    return tasks


def build_pilot_tasks(out_csv: Path) -> int:
    """Seçilen pilot görevleri: 15-yuksek'ten 48 dal (12 Stan x 4) + 30-yuksek'ten 24 dal (6 Stan x 4) = 72 dal (1.728 senaryo)."""
    with open(MANIFEST, newline="") as f:
        rows = list(csv.DictReader(f))
    s15 = [int(r["stan_id"]) for r in rows if r["kosul_ad"] == "15-yuksek"][:12]
    s30 = [int(r["stan_id"]) for r in rows if r["kosul_ad"] == "30-yuksek"][:6]
    pilot_rows = []
    for sid in s15:
        for dal in range(1, 5):
            pilot_rows.append({"stan_id": sid, "dal_idx": dal})
    for sid in s30:
        for dal in range(1, 5):
            pilot_rows.append({"stan_id": sid, "dal_idx": dal})
    with open(out_csv, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["stan_id", "dal_idx"])
        w.writeheader()
        w.writerows(pilot_rows)
    return len(pilot_rows)


def cmd_pilot(args: argparse.Namespace) -> None:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    tar_path = STATE_DIR / "run4_girdi.tar.gz"
    subprocess.run(["bash", str(REPO / "cloud" / "run4_paketle.sh"), str(tar_path)], check=True)
    pilot_csv = STATE_DIR / "pilot_gorevler.csv"
    n_pilot = build_pilot_tasks(pilot_csv)
    print(f"Pilot görev listesi hazır: {n_pilot} dal ({n_pilot * 24} senaryo) | p_komp={args.p_komp}")

    vtok = VULTR_TOKEN_PATH.read_text().strip()
    ssh_id = vultr_ssh_key_id(vtok)
    vm = vultr_create_vm(vtok, "amr-run4-pilot", ssh_id, plan="vhp-12c-24gb-amd")
    inst_id = vm["id"]
    state_file = STATE_DIR / "pilot_vm.json"
    state_file.write_text(json.dumps({"provider": "vultr", "id": inst_id, "label": "amr-run4-pilot"}, indent=2))
    print(f"Vultr pilot VM açıldı: id={inst_id} (12 vCPU AMD, fra, $0.197/sa)")

    try:
        ip = vultr_wait_ip(vtok, inst_id)
        print(f"Pilot VM IP: {ip} — SSH bekleniyor...")
        wait_ssh("root", ip)
        scp_to(tar_path, "root", ip, "/root/run4_girdi.tar.gz")
        scp_to(pilot_csv, "root", ip, "/root/pilot_gorevler.csv")
        scp_to(REPO / "cloud" / "run4_bulut_pilot.sh", "root", ip, "/root/run4_bulut_pilot.sh")
        ssh_cmd("root", ip, "chmod +x /root/run4_bulut_pilot.sh")
        ssh_cmd(
            "root", ip,
            f"nohup bash /root/run4_bulut_pilot.sh /root/run4_girdi.tar.gz /root/pilot_gorevler.csv {args.p_komp} 12 > /root/pilot_master.log 2>&1 < /dev/null &"
        )
        state_file.write_text(json.dumps({
            "provider": "vultr", "id": inst_id, "ip": ip, "label": "amr-run4-pilot",
            "n_pilot": n_pilot, "p_komp": args.p_komp
        }, indent=2))
        print(f"PILOT_BASLADI | ip={ip} | id={inst_id} | dallar={n_pilot} (woodbury + clubSandwich)")
    except Exception:
        print("Hata oluştu, pilot VM temizleniyor...")
        vultr_delete_vm(vtok, inst_id)
        raise


def cmd_pilot_cek(args: argparse.Namespace) -> None:
    state_file = STATE_DIR / "pilot_vm.json"
    st = json.loads(state_file.read_text())
    ip, inst_id = st["ip"], st["id"]
    out_wb = REPO / "output" / "08_benzetim" / "pilot_run4_wb"
    out_cs = REPO / "output" / "08_benzetim" / "pilot_run4_cs"
    out_wb.mkdir(parents=True, exist_ok=True)
    out_cs.mkdir(parents=True, exist_ok=True)

    r = ssh_cmd("root", ip, "tail -n 15 /root/pilot_master.log", check=False)
    print(r.stdout)
    if "PILOT_BITTI" not in r.stdout:
        print("Pilot henüz bitmedi; bekleniyor.")
        return

    subprocess.run(["rsync", "-az", "-e", f"ssh {' '.join(SSH_OPTS)}", f"root@{ip}:/root/run4_work/out_wb/", f"{out_wb}/"], check=True)
    subprocess.run(["rsync", "-az", "-e", f"ssh {' '.join(SSH_OPTS)}", f"root@{ip}:/root/run4_work/out_cs/", f"{out_cs}/"], check=True)
    subprocess.run(["rsync", "-az", "-e", f"ssh {' '.join(SSH_OPTS)}", f"root@{ip}:/root/run4_work/logs/bit_test.log", str(STATE_DIR / "bit_test.log")], check=True)

    if args.sil:
        vtok = VULTR_TOKEN_PATH.read_text().strip()
        vultr_delete_vm(vtok, inst_id)
        print(f"Pilot VM silindi: {inst_id}")


def cmd_temizle(args: argparse.Namespace) -> None:
    vtok = VULTR_TOKEN_PATH.read_text().strip()
    for inst in http_json("https://api.vultr.com/v2/instances", vtok).get("instances", []):
        if str(inst.get("label", "")).startswith("amr-run4"):
            print(f"Siliniyor (Vultr): {inst['label']} ({inst['id']})")
            vultr_delete_vm(vtok, inst["id"])

    ltok = LINODE_TOKEN_PATH.read_text().strip()
    for inst in http_json("https://api.linode.com/v4/linode/instances", ltok).get("data", []):
        if str(inst.get("label", "")).startswith("amr-run4"):
            print(f"Siliniyor (Linode): {inst['label']} ({inst['id']})")
            linode_delete_vm(ltok, inst["id"])

    # AWS eu-north-1 Run 4 etiketli makineler
    r = subprocess.run(
        ["aws", "ec2", "describe-instances", "--profile", "amr", "--region", "eu-north-1",
         "--filters", "Name=tag:Project,Values=amr-run4", "Name=instance-state-name,Values=pending,running,stopping,stopped",
         "--query", "Reservations[].Instances[].InstanceId", "--output", "text"],
        capture_output=True, text=True, check=False,
    )
    aws_ids = [x for x in r.stdout.split() if x.startswith("i-")]
    if aws_ids:
        print("Siliniyor (AWS eu-north-1):", aws_ids)
        subprocess.run(["aws", "ec2", "terminate-instances", "--profile", "amr", "--region", "eu-north-1",
                        "--instance-ids", *aws_ids], check=False)
    print("TEMIZLE_TAMAM")


def aws_ensure_keypair(key_name: str = "amr-run4-ed25519") -> str:
    r = subprocess.run(
        ["aws", "ec2", "describe-key-pairs", "--profile", "amr", "--region", "eu-north-1",
         "--key-names", key_name],
        capture_output=True, text=True, check=False,
    )
    if r.returncode != 0:
        subprocess.run(
            ["aws", "ec2", "import-key-pair", "--profile", "amr", "--region", "eu-north-1",
             "--key-name", key_name, "--public-key-material", f"fileb://{SSH_PUB}"],
            check=True,
        )
    return key_name


def aws_ubuntu24_ami() -> str:
    r = subprocess.run(
        ["aws", "ssm", "get-parameter", "--profile", "amr", "--region", "eu-north-1",
         "--name", "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id",
         "--query", "Parameter.Value", "--output", "text"],
        capture_output=True, text=True, check=True,
    )
    return r.stdout.strip()


def aws_ensure_ssh_sg(sg_name: str = "amr-run4-ssh-sg") -> str:
    r = subprocess.run(
        ["aws", "ec2", "describe-security-groups", "--profile", "amr", "--region", "eu-north-1",
         "--group-names", sg_name, "--query", "SecurityGroups[0].GroupId", "--output", "text"],
        capture_output=True, text=True, check=False,
    )
    if r.returncode == 0 and r.stdout.strip().startswith("sg-"):
        return r.stdout.strip()
    sg_id = subprocess.run(
        ["aws", "ec2", "create-security-group", "--profile", "amr", "--region", "eu-north-1",
         "--group-name", sg_name, "--description", "AMR Run 4 SSH access",
         "--query", "GroupId", "--output", "text"],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    subprocess.run(
        ["aws", "ec2", "authorize-security-group-ingress", "--profile", "amr", "--region", "eu-north-1",
         "--group-id", sg_id, "--protocol", "tcp", "--port", "22", "--cidr", "0.0.0.0/0"],
        check=True,
    )
    return sg_id


def aws_launch_vms(n_vms: int, inst_type: str = "c7i.4xlarge") -> list[dict]:
    if n_vms <= 0:
        return []
    ami = aws_ubuntu24_ami()
    key = aws_ensure_keypair()
    sg  = aws_ensure_ssh_sg()
    r = subprocess.run(
        ["aws", "ec2", "run-instances", "--profile", "amr", "--region", "eu-north-1",
         "--image-id", ami, "--instance-type", inst_type, "--count", str(n_vms),
         "--key-name", key, "--security-group-ids", sg,
         "--block-device-mappings", '[{"DeviceName":"/dev/sda1","Ebs":{"VolumeSize":30,"VolumeType":"gp3","DeleteOnTermination":true}}]',
         "--tag-specifications", 'ResourceType=instance,Tags=[{Key=Project,Value=amr-run4},{Key=Name,Value=amr-run4-aws}]',
         "--query", "Instances[].InstanceId", "--output", "json"],
        capture_output=True, text=True, check=True,
    )
    ids = json.loads(r.stdout)
    subprocess.run(
        ["aws", "ec2", "wait", "instance-running", "--profile", "amr", "--region", "eu-north-1",
         "--instance-ids", *ids],
        check=True,
    )
    desc = json.loads(subprocess.run(
        ["aws", "ec2", "describe-instances", "--profile", "amr", "--region", "eu-north-1",
         "--instance-ids", *ids,
         "--query", "Reservations[].Instances[].{id:InstanceId,ip:PublicIpAddress}", "--output", "json"],
        capture_output=True, text=True, check=True,
    ).stdout)
    return [{"provider": "aws", "id": d["id"], "ip": d["ip"], "user": "ubuntu",
             "cores": 16, "label": f"amr-run4-aws-{i+1}"} for i, d in enumerate(desc)]


def cmd_ana_dagit(args: argparse.Namespace) -> None:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    out_dir = REPO / "output" / "08_benzetim" / "ana_run4_raw"
    out_dir.mkdir(parents=True, exist_ok=True)

    tasks = load_all_4000_tasks(out_dir)
    if not tasks:
        print("Tüm 4.000 dal zaten tamamlanmış!")
        return

    tar_path = STATE_DIR / "run4_girdi.tar.gz"
    subprocess.run(["bash", str(REPO / "cloud" / "run4_paketle.sh"), str(tar_path)], check=True)

    # 15 ve 30-ülke işlerini yük dengeli sırala (her VM'ye karışık 15 ve 30-ülke gitsin)
    t15 = [t for t in tasks if t[2] == 15]
    t30 = [t for t in tasks if t[2] == 30]
    interleaved = []
    for i in range(max(len(t15), len(t30))):
        if i < len(t30): interleaved.append(t30[i])
        if i < len(t15): interleaved.append(t15[i])

    fleet: list[dict] = []
    # 1) Vultr (12 vCPU/VM)
    if args.vultr > 0:
        vtok = VULTR_TOKEN_PATH.read_text().strip()
        ssh_id = vultr_ssh_key_id(vtok)
        v_ids = []
        for i in range(args.vultr):
            lbl = f"amr-run4-v{i+1:02d}"
            vm = vultr_create_vm(vtok, lbl, ssh_id, plan="vhp-12c-24gb-amd")
            v_ids.append((vm["id"], lbl))
        for vid, lbl in v_ids:
            ip = vultr_wait_ip(vtok, vid)
            fleet.append({"provider": "vultr", "id": vid, "ip": ip, "user": "root", "cores": 12, "label": lbl})
            print(f"  Vultr hazır: {lbl} ({ip}, 12 vCPU)")

    # 2) AWS eu-north-1 (16 vCPU/VM, toplam <= 64 vCPU)
    if args.aws > 0:
        aws_vms = aws_launch_vms(args.aws, inst_type=args.aws_type)
        for vm in aws_vms:
            fleet.append(vm)
            print(f"  AWS hazır: {vm['label']} ({vm['ip']}, {vm['cores']} vCPU)")

    # 3) Linode eu-central (4 CPU/VM)
    if args.linode > 0:
        ltok = LINODE_TOKEN_PATH.read_text().strip()
        l_ids = []
        for i in range(args.linode):
            lbl = f"amr-run4-l{i+1:02d}"
            vm = linode_create_vm(ltok, lbl, plan="g6-dedicated-4")
            l_ids.append((vm["id"], lbl))
        for lid, lbl in l_ids:
            ip = linode_wait_ip(ltok, lid)
            fleet.append({"provider": "linode", "id": lid, "ip": ip, "user": "root", "cores": 4, "label": lbl})
            print(f"  Linode hazır: {lbl} ({ip}, 4 CPU)")

    assert fleet, "Hiç VM açılmadı!"
    # Çekirdek ağırlıklı görev dağıtımı
    tot_cores = sum(vm["cores"] for vm in fleet)
    vm_tasks = [[] for _ in fleet]
    # Ağırlıklı round-robin slot dizisi
    slots = []
    for idx, vm in enumerate(fleet):
        slots.extend([idx] * vm["cores"])
    for k, t in enumerate(interleaved):
        vm_tasks[slots[k % len(slots)]].append(t)

    shards_dir = STATE_DIR / "vm_shards"
    shards_dir.mkdir(parents=True, exist_ok=True)
    for idx, vm in enumerate(fleet):
        scsv = shards_dir / f"{vm['label']}.csv"
        with open(scsv, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=["stan_id", "dal_idx"])
            w.writeheader()
            for sid, dal, _ in vm_tasks[idx]:
                w.writerow({"stan_id": sid, "dal_idx": dal})
        vm["shard_csv"] = str(scsv)
        vm["n_hedef"] = len(vm_tasks[idx])
        vm["silindi"] = False

    fleet_file = STATE_DIR / "fleet.json"
    fleet_file.write_text(json.dumps({"p_komp": args.p_komp, "tot_cores": tot_cores, "vms": fleet}, indent=2))

    # Paralel kurulum ve başlatma
    from concurrent.futures import ThreadPoolExecutor
    def baslat_bir(vm: dict) -> str:
        user, ip, cores = vm["user"], vm["ip"], vm["cores"]
        wait_ssh(user, ip)
        sudo = "sudo " if user != "root" else ""
        r_home = "/root" if user == "root" else "/home/ubuntu"
        scp_to(tar_path, user, ip, f"{r_home}/run4_girdi.tar.gz")
        scp_to(Path(vm["shard_csv"]), user, ip, f"{r_home}/vm_gorevler.csv")
        scp_to(REPO / "cloud" / "run4_vm_runner.sh", user, ip, f"{r_home}/run4_vm_runner.sh")
        ssh_cmd(
            user, ip,
            f"chmod +x {r_home}/run4_vm_runner.sh && "
            f"nohup {sudo}bash {r_home}/run4_vm_runner.sh {r_home}/run4_girdi.tar.gz {r_home}/vm_gorevler.csv {args.p_komp} {cores} "
            f"> {r_home}/vm_master.log 2>&1 < /dev/null &"
        )
        return f"OK {vm['label']} ({vm['provider']}, {cores}c, {vm['n_hedef']} dal)"

    with ThreadPoolExecutor(max_workers=min(16, len(fleet))) as ex:
        for msg in ex.map(baslat_bir, fleet):
            print(" ", msg)

    print(f"RUN4_BASLADI | {len(fleet)} VM | {tot_cores} vCPU | {len(tasks)} dal | p_komp={args.p_komp}")


def cmd_ana_durum(args: argparse.Namespace) -> None:
    fleet_file = STATE_DIR / "fleet.json"
    st = json.loads(fleet_file.read_text())
    out_dir = REPO / "output" / "08_benzetim" / "ana_run4_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    vtok = VULTR_TOKEN_PATH.read_text().strip() if VULTR_TOKEN_PATH.exists() else ""
    ltok = LINODE_TOKEN_PATH.read_text().strip() if LINODE_TOKEN_PATH.exists() else ""

    for vm in st["vms"]:
        if vm.get("silindi"):
            print(f"  {vm['label']:14s} | SILINDI (tamamlandi)")
            continue
        user, ip = vm["user"], vm["ip"]
        r_home = "/root" if user == "root" else "/home/ubuntu"
        rsync_extra = ["--rsync-path=sudo rsync"] if user != "root" else []
        # Tamamlanan .rds'leri eşzamanla
        subprocess.run(
            ["rsync", "-az", *rsync_extra, "--include=dal_*.rds", "--exclude=*",
             "-e", f"ssh {' '.join(SSH_OPTS)}", f"{user}@{ip}:/root/run4_work/out/", f"{out_dir}/"],
            capture_output=True, check=False,
        )
        sudo = "sudo " if user != "root" else ""
        r = ssh_cmd(user, ip, f"{sudo}bash -c 'ls /root/run4_work/out/dal_*.rds 2>/dev/null | wc -l; tail -n 1 {r_home}/vm_master.log 2>/dev/null'", check=False)
        lines = [ln.strip() for ln in r.stdout.splitlines() if ln.strip()]
        n_uzak = int(lines[0]) if lines and lines[0].isdigit() else -1
        son_satir = lines[-1] if len(lines) > 1 else ""
        bitti = ("VM_BITTI" in son_satir) and (n_uzak >= vm["n_hedef"])
        print(f"  {vm['label']:14s} ({vm['provider']:6s}, {vm['cores']:2d}c) | {n_uzak:4d}/{vm['n_hedef']:4d} | {son_satir[:60]}")
        if bitti and args.auto_sil:
            # Son kez rsync ile tüm dosyaları al ve VM'yi hemen kapat!
            subprocess.run(
                ["rsync", "-az", *rsync_extra, "--include=dal_*.rds", "--exclude=*",
                 "-e", f"ssh {' '.join(SSH_OPTS)}", f"{user}@{ip}:/root/run4_work/out/", f"{out_dir}/"],
                check=True,
            )
            if vm["provider"] == "vultr":
                vultr_delete_vm(vtok, vm["id"])
            elif vm["provider"] == "linode":
                linode_delete_vm(ltok, vm["id"])
            elif vm["provider"] == "aws":
                subprocess.run(["aws", "ec2", "terminate-instances", "--profile", "amr", "--region", "eu-north-1",
                                "--instance-ids", vm["id"]], check=False)
            vm["silindi"] = True
            print(f"    -> {vm['label']} 100% senkronize edildi ve otomatik SILINDI.")

    fleet_file.write_text(json.dumps(st, indent=2))
    n_yerel = len(list(out_dir.glob("dal_*.rds")))
    aktif = sum(1 for vm in st["vms"] if not vm.get("silindi"))
    print(f"OZET | Yerel toplam: {n_yerel}/4000 ({100*n_yerel/4000:.1f}%) | Aktif VM: {aktif}/{len(st['vms'])}")


def cmd_pilot6_baslat(args: argparse.Namespace) -> None:
    """6 Vultr VM (72 vCPU) üzerinde paralel 72-dal pilotu (1 dal/vCPU, ~10-15 dk).
    VMs pilot sonrası kapatılmaz; 7/7 geçerse ana-ekle komutuyla doğrudan Run 4'e devam edilir."""
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    tar_path = STATE_DIR / "run4_girdi.tar.gz"
    subprocess.run(["bash", str(REPO / "cloud" / "run4_paketle.sh"), str(tar_path)], check=True)

    # 72 pilot dalı: 48 x 15-yuksek (12 Stan x 4) + 24 x 30-yuksek (6 Stan x 4)
    # Her VM'ye tam 8 x 15-ulke + 4 x 30-ulke = 12 dal (1 dal/vCPU) dengeli dağılır!
    with open(MANIFEST, newline="") as f:
        rows = list(csv.DictReader(f))
    s15 = [int(r["stan_id"]) for r in rows if r["kosul_ad"] == "15-yuksek"][:12]
    s30 = [int(r["stan_id"]) for r in rows if r["kosul_ad"] == "30-yuksek"][:6]
    t15 = [(sid, dal) for sid in s15 for dal in range(1, 5)]
    t30 = [(sid, dal) for sid in s30 for dal in range(1, 5)]
    n_vms = args.n_vms
    assert len(t15) == 48 and len(t30) == 24 and n_vms == 6

    vtok = VULTR_TOKEN_PATH.read_text().strip()
    ssh_id = vultr_ssh_key_id(vtok)
    vms = []
    v_ids = []
    for i in range(n_vms):
        lbl = f"amr-run4-v{i+1:02d}"
        vm = vultr_create_vm(vtok, lbl, ssh_id, plan="vhp-12c-24gb-amd")
        v_ids.append((vm["id"], lbl))
        print(f"  Vultr açılıyor: {lbl} ({vm['id']})")
    for vid, lbl in v_ids:
        ip = vultr_wait_ip(vtok, vid)
        vms.append({"provider": "vultr", "id": vid, "ip": ip, "user": "root", "cores": 12, "label": lbl})
        print(f"  Vultr aktif: {lbl} ({ip}, 12 vCPU)")

    shards_dir = STATE_DIR / "pilot6_shards"
    shards_dir.mkdir(parents=True, exist_ok=True)
    for i, vm in enumerate(vms):
        sub_rows = t15[i*8:(i+1)*8] + t30[i*4:(i+1)*4]
        scsv = shards_dir / f"{vm['label']}_pilot.csv"
        with open(scsv, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=["stan_id", "dal_idx"])
            w.writeheader()
            for sid, dal in sub_rows:
                w.writerow({"stan_id": sid, "dal_idx": dal})
        vm["pilot_csv"] = str(scsv)
        vm["n_pilot"] = len(sub_rows)

    state_file = STATE_DIR / "pilot6_vms.json"
    state_file.write_text(json.dumps({"p_komp": args.p_komp, "vms": vms}, indent=2))

    from concurrent.futures import ThreadPoolExecutor
    def baslat_bir(vm: dict) -> str:
        ip = vm["ip"]
        wait_ssh("root", ip)
        scp_to(tar_path, "root", ip, "/root/run4_girdi.tar.gz")
        scp_to(Path(vm["pilot_csv"]), "root", ip, "/root/pilot_gorevler.csv")
        scp_to(REPO / "cloud" / "run4_bulut_pilot.sh", "root", ip, "/root/run4_bulut_pilot.sh")
        ssh_cmd(
            "root", ip,
            f"chmod +x /root/run4_bulut_pilot.sh && "
            f"nohup bash /root/run4_bulut_pilot.sh /root/run4_girdi.tar.gz /root/pilot_gorevler.csv {args.p_komp} 12 "
            f"> /root/pilot_master.log 2>&1 < /dev/null &"
        )
        return f"OK {vm['label']} ({ip}, 12 dal: 8x15u + 4x30u)"

    with ThreadPoolExecutor(max_workers=6) as ex:
        for msg in ex.map(baslat_bir, vms):
            print(" ", msg)
    print(f"PILOT6_BASLADI | 6 Vultr VM (72 vCPU) | 72 dal (woodbury + clubSandwich) | p_komp={args.p_komp}")


def cmd_pilot6_cek(args: argparse.Namespace) -> None:
    state_file = STATE_DIR / "pilot6_vms.json"
    st = json.loads(state_file.read_text())
    out_wb = REPO / "output" / "08_benzetim" / "pilot_run4_wb"
    out_cs = REPO / "output" / "08_benzetim" / "pilot_run4_cs"
    out_wb.mkdir(parents=True, exist_ok=True)
    out_cs.mkdir(parents=True, exist_ok=True)

    hepsi_bitti = True
    for vm in st["vms"]:
        ip = vm["ip"]
        r = ssh_cmd("root", ip,
                    "echo WB=$(ls /root/run4_work/out_wb/dal_*.rds 2>/dev/null | wc -l) "
                    "CS=$(ls /root/run4_work/out_cs/dal_*.rds 2>/dev/null | wc -l); "
                    "tail -n 2 /root/pilot_master.log 2>/dev/null", check=False)
        out_txt = " | ".join(ln.strip() for ln in r.stdout.splitlines() if ln.strip())
        bitti = "PILOT_BITTI" in out_txt
        if not bitti:
            hepsi_bitti = False
        print(f"  {vm['label']} ({ip}): {out_txt}")
        # Mevcut dosyaları çek
        subprocess.run(["rsync", "-az", "--include=dal_*.rds", "--exclude=*",
                        "-e", f"ssh {' '.join(SSH_OPTS)}", f"root@{ip}:/root/run4_work/out_wb/", f"{out_wb}/"],
                       capture_output=True, check=False)
        subprocess.run(["rsync", "-az", "--include=dal_*.rds", "--exclude=*",
                        "-e", f"ssh {' '.join(SSH_OPTS)}", f"root@{ip}:/root/run4_work/out_cs/", f"{out_cs}/"],
                       capture_output=True, check=False)

    n_wb = len(list(out_wb.glob("dal_*.rds")))
    n_cs = len(list(out_cs.glob("dal_*.rds")))
    print(f"PILOT6_DURUM | wb={n_wb}/72 | cs={n_cs}/72 | hepsi_bitti={hepsi_bitti}")


def cmd_ana_ekle(args: argparse.Namespace) -> None:
    """Hazır 6 pilot Vultr VM'sini KAPATMADAN korur (Docker önbelleği sıcak!), üstüne kalan
    Vultr (+4 -> 10), AWS eu-north-1 (4 x 16c = 64 vCPU) ve Linode (10 x 4c = 40 CPU) ekleyip
    kalan Run 4a+4b dallarını tüm 224 vCPU'ya dağıtır."""
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    out_dir = REPO / "output" / "08_benzetim" / "ana_run4_raw"
    out_dir.mkdir(parents=True, exist_ok=True)

    # Doğrulanmış woodbury pilot çıktıları varsa ana_run4_raw'a kopyala (aynı imaj, aynı p_komp, aynı tohum!)
    if args.pilotu_kullan:
        wb_dir = REPO / "output" / "08_benzetim" / "pilot_run4_wb"
        kopya = 0
        for p in sorted(wb_dir.glob("dal_*.rds")):
            hedef = out_dir / p.name
            if not hedef.exists():
                hedef.write_bytes(p.read_bytes())
                kopya += 1
        print(f"Doğrulanmış pilot woodbury çıktıları eklendi: {kopya} dal")

    tasks = load_all_4000_tasks(out_dir)
    if not tasks:
        print("Tüm 4.000 dal zaten tamamlanmış!")
        return

    tar_path = STATE_DIR / "run4_girdi.tar.gz"
    if not tar_path.exists():
        subprocess.run(["bash", str(REPO / "cloud" / "run4_paketle.sh"), str(tar_path)], check=True)

    t15 = [t for t in tasks if t[2] == 15]
    t30 = [t for t in tasks if t[2] == 30]
    interleaved = []
    for i in range(max(len(t15), len(t30))):
        if i < len(t30): interleaved.append(t30[i])
        if i < len(t15): interleaved.append(t15[i])

    # 0) Mevcut hazır 6 Vultr pilot VM'sini al (zaten Docker imajlı, 0 sn kurulum!)
    pilot_st = json.loads((STATE_DIR / "pilot6_vms.json").read_text())
    fleet: list[dict] = []
    for vm in pilot_st["vms"]:
        fleet.append({
            "provider": "vultr", "id": vm["id"], "ip": vm["ip"],
            "user": "root", "cores": 12, "label": vm["label"], "hazir": True,
        })
    print(f"Mevcut hazır Vultr VM'leri korundu: {len(fleet)} VM ({len(fleet)*12} vCPU, 0 sn kurulum)")

    # 1) Ek Vultr VM'leri (v07..v10)
    if args.ek_vultr > 0:
        vtok = VULTR_TOKEN_PATH.read_text().strip()
        ssh_id = vultr_ssh_key_id(vtok)
        v_ids = []
        for i in range(args.ek_vultr):
            lbl = f"amr-run4-v{len(pilot_st['vms']) + i + 1:02d}"
            vm = vultr_create_vm(vtok, lbl, ssh_id, plan="vhp-12c-24gb-amd")
            v_ids.append((vm["id"], lbl))
        for vid, lbl in v_ids:
            ip = vultr_wait_ip(vtok, vid)
            fleet.append({"provider": "vultr", "id": vid, "ip": ip, "user": "root", "cores": 12, "label": lbl, "hazir": False})
            print(f"  Ek Vultr hazır: {lbl} ({ip}, 12 vCPU)")

    # 2) AWS eu-north-1 (4 x c7i.4xlarge = 64 vCPU)
    if args.aws > 0:
        aws_vms = aws_launch_vms(args.aws, inst_type=args.aws_type)
        for vm in aws_vms:
            vm["hazir"] = False
            fleet.append(vm)
            print(f"  AWS hazır: {vm['label']} ({vm['ip']}, {vm['cores']} vCPU)")

    # 3) Linode eu-central (10 x g6-dedicated-4 = 40 CPU)
    if args.linode > 0:
        ltok = LINODE_TOKEN_PATH.read_text().strip()
        l_ids = []
        for i in range(args.linode):
            lbl = f"amr-run4-l{i+1:02d}"
            vm = linode_create_vm(ltok, lbl, plan="g6-dedicated-4")
            l_ids.append((vm["id"], lbl))
        for lid, lbl in l_ids:
            ip = linode_wait_ip(ltok, lid)
            fleet.append({"provider": "linode", "id": lid, "ip": ip, "user": "root", "cores": 4, "label": lbl, "hazir": False})
            print(f"  Linode hazır: {lbl} ({ip}, 4 CPU)")

    tot_cores = sum(vm["cores"] for vm in fleet)
    vm_tasks = [[] for _ in fleet]
    slots = []
    for idx, vm in enumerate(fleet):
        slots.extend([idx] * vm["cores"])
    for k, t in enumerate(interleaved):
        vm_tasks[slots[k % len(slots)]].append(t)

    shards_dir = STATE_DIR / "vm_shards"
    shards_dir.mkdir(parents=True, exist_ok=True)
    for idx, vm in enumerate(fleet):
        scsv = shards_dir / f"{vm['label']}.csv"
        with open(scsv, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=["stan_id", "dal_idx"])
            w.writeheader()
            for sid, dal, _ in vm_tasks[idx]:
                w.writerow({"stan_id": sid, "dal_idx": dal})
        vm["shard_csv"] = str(scsv)
        vm["n_hedef"] = len(vm_tasks[idx])
        vm["silindi"] = False

    fleet_file = STATE_DIR / "fleet.json"
    fleet_file.write_text(json.dumps({"p_komp": args.p_komp, "tot_cores": tot_cores, "vms": fleet}, indent=2))

    from concurrent.futures import ThreadPoolExecutor
    def baslat_bir(vm: dict) -> str:
        user, ip, cores = vm["user"], vm["ip"], vm["cores"]
        wait_ssh(user, ip)
        sudo = "sudo " if user != "root" else ""
        r_home = "/root" if user == "root" else "/home/ubuntu"
        if not vm.get("hazir"):
            scp_to(tar_path, user, ip, f"{r_home}/run4_girdi.tar.gz")
        else:
            # Pilot out klasöründen ayrı temiz Run 4 out klasörü
            ssh_cmd(user, ip, "rm -rf /root/run4_work/out && mkdir -p /root/run4_work/out")
        scp_to(Path(vm["shard_csv"]), user, ip, f"{r_home}/vm_gorevler.csv")
        scp_to(REPO / "cloud" / "run4_vm_runner.sh", user, ip, f"{r_home}/run4_vm_runner.sh")
        ssh_cmd(
            user, ip,
            f"chmod +x {r_home}/run4_vm_runner.sh && "
            f"nohup {sudo}bash {r_home}/run4_vm_runner.sh {r_home}/run4_girdi.tar.gz {r_home}/vm_gorevler.csv {args.p_komp} {cores} "
            f"> {r_home}/vm_master.log 2>&1 < /dev/null &"
        )
        return f"OK {vm['label']} ({vm['provider']}, {cores}c, hazir={vm.get('hazir')}, {vm['n_hedef']} dal)"

    with ThreadPoolExecutor(max_workers=min(24, len(fleet))) as ex:
        for msg in ex.map(baslat_bir, fleet):
            print(" ", msg)

    print(f"RUN4_BASLADI | {len(fleet)} VM | {tot_cores} vCPU | kalan={len(tasks)} dal | p_komp={args.p_komp}")


def main() -> None:
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)
    sp = sub.add_parser("pilot-baslat")
    sp.add_argument("--p-komp", type=float, required=True)
    sp.set_defaults(func=cmd_pilot)

    spc = sub.add_parser("pilot-cek")
    spc.add_argument("--sil", action="store_true")
    spc.set_defaults(func=cmd_pilot_cek)

    sp6 = sub.add_parser("pilot6-baslat")
    sp6.add_argument("--p-komp", type=float, required=True)
    sp6.add_argument("--n-vms", type=int, default=6)
    sp6.set_defaults(func=cmd_pilot6_baslat)

    sp6c = sub.add_parser("pilot6-cek")
    sp6c.set_defaults(func=cmd_pilot6_cek)

    sae = sub.add_parser("ana-ekle")
    sae.add_argument("--p-komp", type=float, required=True)
    sae.add_argument("--ek-vultr", type=int, default=4)
    sae.add_argument("--aws", type=int, default=4)
    sae.add_argument("--aws-type", type=str, default="c7i.4xlarge")
    sae.add_argument("--linode", type=int, default=10)
    sae.add_argument("--pilotu-kullan", action="store_true")
    sae.set_defaults(func=cmd_ana_ekle)

    sa = sub.add_parser("ana-dagit")
    sa.add_argument("--p-komp", type=float, required=True)
    sa.add_argument("--vultr", type=int, default=10)
    sa.add_argument("--aws", type=int, default=4)
    sa.add_argument("--aws-type", type=str, default="c7i.4xlarge")
    sa.add_argument("--linode", type=int, default=10)
    sa.set_defaults(func=cmd_ana_dagit)

    sd = sub.add_parser("ana-durum")
    sd.add_argument("--auto-sil", action="store_true")
    sd.set_defaults(func=cmd_ana_durum)

    st = sub.add_parser("temizle")
    st.set_defaults(func=cmd_temizle)

    args = p.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
