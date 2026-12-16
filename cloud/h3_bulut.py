#!/usr/bin/env python3
"""
cloud/h3_bulut.py — H3 küçük benzetimi (S-09 Ek 2–3): AWS eu-north-1 + Linode eu-central düzenleyicisi.

  paketle            : 0 bayt ham/K1 verili girdi arşivi (cloud/Dockerfile.h3 + 4 dosya)
  ac AWS_N LINODE_N  : makineleri aç (AWS m7i-flex.large 2 vCPU; Linode g6-dedicated-4), imaj kurulumunu başlat
  kurulum            : imaj kurulum durumu
  dagit [kosul,tekrar listesi yoksa 8x200]: hazır makinelere hıza orantılı görev dağıt ve başlat
  durum              : çıktıları çek, ilerleme; işi biten makineyi sil
  temizle            : amr-h3 etiketli bütün makineleri sil
Durum: /tmp/amr_h3_state/ (fleet.json). Tokenlar ~/.config, AWS profili 'amr'. Run 4 yardımcıları yeniden kullanılır.
"""
import csv, json, shlex, subprocess, sys, tarfile, hashlib, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "cloud"))
import run4_orkestrator as ork  # http_json, ssh_cmd, scp_to, wait_ssh, aws_*, linode_*, SSH_OPTS

ST = Path("/tmp/amr_h3_state"); ST.mkdir(parents=True, exist_ok=True)
FF = ST / "fleet.json"
TAR = ST / "h3_girdi.tar.gz"
OUT = REPO / "output" / "08_benzetim" / "h3_kucuk_raw"
DOSYALAR = ["cloud/Dockerfile.h3", "R/benzetim_veri_uret.R", "R/h3_yardimci.R",
            "scripts/08g_h3_kucuk_benzetim.R", "output/08_benzetim/hazirlik/benzetim_parametre_paketi.rds"]
HIZ = {"aws": 7.5, "linode": 4.75}  # Run 4'te ölçülen dal/saat/çekirdek; yalnız oransal pay için

def J(): return json.loads(FF.read_text()) if FF.exists() else {"vms": []}
def K(d): FF.write_text(json.dumps(d, indent=2))
def rh(v): return "/root" if v["user"] == "root" else "/home/ubuntu"
def sh(v, cmd, check=False):
    sudo = "" if v["user"] == "root" else "sudo "
    return ork.ssh_cmd(v["user"], v["ip"], f"{sudo}bash -c {shlex.quote(cmd)}", check=check)

def paketle():
    for p in DOSYALAR:
        assert (REPO / p).exists(), p
        assert not any(x in p for x in ("data/raw", "data/derived", "kaynak-paket"))
    with tarfile.open(TAR, "w:gz") as tf:
        for p in DOSYALAR: tf.add(REPO / p, arcname=p)
    print("PAKET", TAR, hashlib.sha256(TAR.read_bytes()).hexdigest()[:16], [p for p in DOSYALAR])

KUR = lambda r: (
    "systemctl stop unattended-upgrades apt-daily.timer apt-daily-upgrade.timer 2>/dev/null; "
    "export DEBIAN_FRONTEND=noninteractive; "
    "(command -v docker >/dev/null || (apt-get update -qq && apt-get install -y -qq docker.io >/dev/null && systemctl enable --now docker)); "
    f"mkdir -p /root/h3/out && tar -xzf {r}/h3_girdi.tar.gz -C /root/h3 && cd /root/h3 && "
    "echo \"[$(date +%H:%M:%S)] build basladi\" > /root/h3_kurulum.log && "
    "docker build -f cloud/Dockerfile.h3 -t amr-h3:v1 . > /root/h3/docker_build.log 2>&1 && "
    "echo \"[$(date +%H:%M:%S)] KURULUM_TAMAM\" >> /root/h3_kurulum.log || echo KURULUM_HATA >> /root/h3_kurulum.log")

def kur(v):
    ork.wait_ssh(v["user"], v["ip"], timeout=400)
    ork.scp_to(TAR, v["user"], v["ip"], f"{rh(v)}/h3_girdi.tar.gz")
    sudo = "" if v["user"] == "root" else "sudo "
    ork.ssh_cmd(v["user"], v["ip"], f"nohup {sudo}bash -c {shlex.quote(KUR(rh(v)))} > /dev/null 2>&1 < /dev/null &")
    return v["label"] + " kurulum basladi"

def ac(n_aws, n_lin):
    d = J(); yeni = []
    if n_lin > 0:
        tok = ork.LINODE_TOKEN_PATH.read_text().strip()
        for i in range(1, n_lin + 1):
            lbl = f"amr-h3-l{i:02d}"
            try:
                res = ork.linode_create_vm(tok, lbl)
                v = {"provider": "linode", "id": res["id"], "label": lbl, "user": "root", "cores": 4}
                d["vms"].append(v); yeni.append(v); K(d)
            except Exception as e:
                body = getattr(e, "read", lambda: b"")().decode()[:300]; print("LINODE_ACILAMADI", lbl, e, body); break
        for v in [x for x in yeni if x["provider"] == "linode"]:
            v["ip"] = ork.linode_wait_ip(tok, v["id"], timeout=400)
        K(d)
    if n_aws > 0:
        ami = ork.aws_ubuntu24_ami(); key = ork.aws_ensure_keypair(); sg = ork.aws_ensure_ssh_sg()
        r = subprocess.run(["aws", "ec2", "run-instances", "--profile", "amr", "--region", "eu-north-1",
             "--image-id", ami, "--instance-type", "m7i-flex.large", "--count", str(n_aws),
             "--key-name", key, "--security-group-ids", sg,
             "--block-device-mappings", '[{"DeviceName":"/dev/sda1","Ebs":{"VolumeSize":30,"VolumeType":"gp3","DeleteOnTermination":true}}]',
             "--tag-specifications", 'ResourceType=instance,Tags=[{Key=Project,Value=amr-h3},{Key=Name,Value=amr-h3}]',
             "--query", "Instances[].InstanceId", "--output", "json"], capture_output=True, text=True)
        if r.returncode != 0:
            print("AWS_HATA", r.stderr[-400:])
        else:
            ids = json.loads(r.stdout)
            subprocess.run(["aws", "ec2", "wait", "instance-running", "--profile", "amr", "--region", "eu-north-1", "--instance-ids", *ids], check=True)
            desc = json.loads(subprocess.run(["aws", "ec2", "describe-instances", "--profile", "amr", "--region", "eu-north-1",
                "--instance-ids", *ids, "--query", "Reservations[].Instances[].{id:InstanceId,ip:PublicIpAddress}",
                "--output", "json"], capture_output=True, text=True, check=True).stdout)
            for i, x in enumerate(sorted(desc, key=lambda z: z["id"])):
                v = {"provider": "aws", "id": x["id"], "ip": x["ip"], "user": "ubuntu", "cores": 2, "label": f"amr-h3-a{i+1:02d}"}
                d["vms"].append(v); yeni.append(v)
            K(d)
    with ThreadPoolExecutor(24) as ex:
        for m in ex.map(lambda v: (kur(v) if v.get("ip") else v["label"] + " IP YOK"), yeni): print(" ", m)
    print(f"ACILDI | aws={sum(v['provider']=='aws' for v in yeni)} linode={sum(v['provider']=='linode' for v in yeni)}")

def kurulum():
    d = J()
    with ThreadPoolExecutor(24) as ex:
        for v, r in zip(d["vms"], ex.map(lambda v: sh(v, "tail -n1 /root/h3_kurulum.log 2>/dev/null"), d["vms"])):
            if not v.get("silindi"): print(v["label"], r.stdout.strip()[-60:])

def dagit():
    d = J()
    with ThreadPoolExecutor(24) as ex:
        st = list(ex.map(lambda v: sh(v, "grep -q KURULUM_TAMAM /root/h3_kurulum.log && echo HAZIR; docker ps -q | head -1"), d["vms"]))
    alici = [v for v, r in zip(d["vms"], st) if not v.get("silindi") and "HAZIR" in r.stdout and len(r.stdout.split()) == 1]
    yerel = {p.name for p in OUT.glob("h3_k*_t*.rds")} if OUT.exists() else set()
    atanmis = set(d.get("atanan", {}).keys())
    tum = [(k, t) for t in range(1, 201) for k in range(1, 9)]  # tekrar sırası: önce tekrar 1 (8 koşul)
    kalan = [(k, t) for k, t in tum if f"h3_k{k}_t{t:03d}.rds" not in yerel and f"h3_k{k}_t{t:03d}.rds" not in atanmis]
    if not alici or not kalan:
        print("dagit: alici", len(alici), "kalan", len(kalan)); return
    hiz = {v["label"]: HIZ[v["provider"]] * v["cores"] for v in alici}
    H = sum(hiz.values()); N = len(kalan)
    pay = {l: int(N * h / H) for l, h in hiz.items()}
    for l in sorted(hiz, key=lambda l: -(N * hiz[l] / H - pay[l]))[: N - sum(pay.values())]: pay[l] += 1
    # dönüşümlü dağıt: her makine erken tekrarlardan da alsın (kontrol dünyaları erken gelsin)
    paylar = {l: [] for l in pay}; sira = sorted(pay, key=lambda l: -pay[l]); i = 0
    while kalan:
        l = sira[i % len(sira)]; i += 1
        if len(paylar[l]) < pay[l]: paylar[l].append(kalan.pop(0))
    d.setdefault("atanan", {})
    def baslat(v):
        rows = paylar[v["label"]]
        if not rows: return v["label"] + ": pay yok"
        p = ST / f"gorev_{v['label']}.csv"
        with open(p, "w", newline="") as f:
            w = csv.writer(f); w.writerow(["kosul", "tekrar"]); w.writerows(rows)
        ork.scp_to(p, v["user"], v["ip"], f"{rh(v)}/h3_gorev.csv")
        cmd = (f"cp {rh(v)}/h3_gorev.csv /root/h3/gorev.csv && cd /root/h3 && "
               f"nohup docker run --rm -e H3_CIKIS=/out -v /root/h3/out:/out -v /root/h3/gorev.csv:/gorev.csv:ro "
               f"amr-h3:v1 bash -c 'Rscript /app/scripts/08g_h3_kucuk_benzetim.R liste /gorev.csv {v['cores']} && echo H3_BITTI' "
               f"> /root/h3/calisma.log 2>&1 < /dev/null &")
        sh(v, cmd, check=True)
        return f"{v['label']}: {len(rows)} dunya"
    for v in alici:
        for k, t in paylar[v["label"]]: d["atanan"][f"h3_k{k}_t{t:03d}.rds"] = v["label"]
        v["n_hedef"] = v.get("n_hedef", 0) + len(paylar[v["label"]])
    K(d)
    with ThreadPoolExecutor(24) as ex:
        for m in ex.map(baslat, alici): print(" ", m)

def sil(v):
    if v["provider"] == "linode": ork.linode_delete_vm(ork.LINODE_TOKEN_PATH.read_text().strip(), v["id"])
    else: subprocess.run(["aws", "ec2", "terminate-instances", "--profile", "amr", "--region", "eu-north-1", "--instance-ids", v["id"]], capture_output=True)

def durum(silme=True):
    d = J(); OUT.mkdir(parents=True, exist_ok=True)
    def bir(v):
        if v.get("silindi"): return v, None, ""
        rex = ["--rsync-path=sudo rsync"] if v["user"] != "root" else []
        rc = subprocess.run(["rsync", "-a", *rex, "--include=h3_k*_t*.rds", "--exclude=*", "-e", f"ssh {' '.join(ork.SSH_OPTS)}",
                             f"{v['user']}@{v['ip']}:/root/h3/out/", f"{OUT}/"], capture_output=True, timeout=180).returncode
        r = sh(v, "echo N=$(ls /root/h3/out/h3_k*.rds 2>/dev/null | wc -l) C=$(docker ps -q | wc -l) U=$(cut -d. -f1 /proc/uptime); tail -n1 /root/h3/calisma.log 2>/dev/null")
        return v, rc, r.stdout
    with ThreadPoolExecutor(24) as ex: res = list(ex.map(bir, d["vms"]))
    uyari = []
    for v, rc, o in res:
        if v.get("silindi") or rc is None: continue
        bitti = "H3_BITTI" in o and "C=0" in o
        if "C=0" in o and not bitti and v.get("n_hedef"): uyari.append(f"{v['label']}:IS_YOK")
        if bitti and rc == 0 and silme:
            sil(v); v["silindi"] = True
    K(d)
    n = len(list(OUT.glob("h3_k*_t*.rds")))
    aktif = sum(1 for v in d["vms"] if not v.get("silindi"))
    print(f"{time.strftime('%H:%M')} | yerel {n}/1600 | aktif makine {aktif} | uyari: {', '.join(uyari) if uyari else 'yok'}")

def temizle():
    d = J()
    for v in d["vms"]:
        if not v.get("silindi"): sil(v); v["silindi"] = True; print("silindi", v["label"])
    K(d)
    r = subprocess.run(["aws", "ec2", "describe-instances", "--profile", "amr", "--region", "eu-north-1",
         "--filters", "Name=tag:Project,Values=amr-h3", "Name=instance-state-name,Values=pending,running,stopping,stopped",
         "--query", "Reservations[].Instances[].InstanceId", "--output", "text"], capture_output=True, text=True)
    ids = r.stdout.split()
    if ids: subprocess.run(["aws", "ec2", "terminate-instances", "--profile", "amr", "--region", "eu-north-1", "--instance-ids", *ids], capture_output=True)
    tok = ork.LINODE_TOKEN_PATH.read_text().strip()
    for inst in ork.http_json("https://api.linode.com/v4/linode/instances", tok).get("data", []):
        if str(inst.get("label", "")).startswith("amr-h3"): ork.linode_delete_vm(tok, inst["id"]); print("silindi", inst["label"])
    print("TEMIZLE_TAMAM")

if __name__ == "__main__":
    c = sys.argv[1]
    if c == "paketle": paketle()
    elif c == "ac": ac(int(sys.argv[2]), int(sys.argv[3]))
    elif c == "kurulum": kurulum()
    elif c == "dagit": dagit()
    elif c == "durum": durum(silme=(len(sys.argv) < 3 or sys.argv[2] != "silme_yok"))
    elif c == "temizle": temizle()
