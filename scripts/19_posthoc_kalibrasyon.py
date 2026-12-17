# scripts/19_posthoc_kalibrasyon.py — Claude Duet (17.12.2026). POST HOC, körlük açıldıktan sonra, ön kayıt dışı (S-22).
# K3 başarısızlığının tanısı: sabitlerin ülke grupları arasında aktarımı, yarıların kendi sabitleri, 200 rastgele 15/15 bölünme, E1 ülke kapsaması.
# Kullanım (depo kökünden): python3 -I scripts/19_posthoc_kalibrasyon.py [ham_atlas.csv] [depo_koku] [cikti_klasoru]
# Repoya yazmaz; data/raw yalnız okunur, SHA-256 kontrol edilir. Tohum: TOHUM. Sürümler 00_ozet.json içinde.
import sys, hashlib, json, platform
import numpy as np, pandas as pd
TOHUM = 20261217
rng = np.random.default_rng(TOHUM)
A = sys.argv[1:] + [None] * 3
REPO = A[1] or "."; HAM = A[0] or f"{REPO}/data/raw/atlas_official_2026-12-01.csv"; CIK = A[2] or f"{REPO}/output/19_posthoc_kalibrasyon"
BEKLENEN = "faf19e1999147e901a71b40b45f0880d888156dd400d169d765f7cec624763de"
h = hashlib.sha256(open(HAM, "rb").read()).hexdigest(); assert h == BEKLENEN, "SHA-256 uyuşmuyor"
iso = dict(zip("AT BE BG HR CY CZ DK EE FI FR DE EL HU IE IT LV LT LU MT NL PL PT RO SK SI ES SE IS LI NO UK".split(),
  "AUT BEL BGR HRV CYP CZE DNK EST FIN FRA DEU GRC HUN IRL ITA LVA LTU LUX MLT NLD POL PRT ROU SVK SVN ESP SWE ISL LIE NOR GBR".split()))
a = pd.read_csv(HAM, encoding="utf-8-sig", dtype=str)
a["Indicator"] = a["Indicator"].str.strip()
a = a[a["Indicator"].isin(["Total tested isolates", "R - resistant isolates"])]
a[["patojen", "grup"]] = a["Population"].str.split("|", n=1, expand=True)
a = a[(a.grup != "Data quality") & ~a.grup.str.startswith("Combined resistance")]
a["iso3"] = a.RegionCode.map(iso); a["yil"] = a.Time.astype(int)
a["v"] = pd.to_numeric(a.NumValue, errors="coerce")
a["g"] = a.Indicator.map({"Total tested isolates": "N", "R - resistant isolates": "R"})
hc = a.pivot_table(index=["iso3", "yil", "patojen", "grup"], columns="g", values="v", aggfunc="first").reset_index()
b = pd.read_csv(f"{REPO}/output/03_bolme/k1_bolme.csv")
b = b[b.yari.isin(["kesif", "dogrulama"])][["iso3", "yari"]]
hc = hc.merge(b, on="iso3"); hc = hc[(hc.yil >= 2005) & (hc.yil <= 2025)]
hc["seri"] = hc.iso3 + "|" + hc.patojen + "|" + hc.grup

def degisimler(dt, hs, bas, son):
    x = dt[(dt.N > 0) & (dt.yil >= bas) & (dt.yil <= son)][["iso3", "yari", "patojen", "seri", "yil", "N", "R"]]
    out = []
    for hh in hs:
        m = x.merge(x[["seri", "yil", "N", "R"]].assign(yil=lambda q: q.yil - hh), on=["seri", "yil"], suffixes=("0", "1"))
        m["h"] = hh; out.append(m)
    o = pd.concat(out, ignore_index=True)
    o["p0"] = o.R0 / o.N0; o["p1"] = o.R1 / o.N1
    o = o[(o.N0 >= 30) & (o.N1 >= 30) & (o.p0 >= 0.05) & (o.p0 < 0.70)].copy()
    o["d"] = o.p1 - o.p0; o["pq0"] = o.p0 * (1 - o.p0)
    o["s"] = o.pq0 / o.N0 + o.p1 * (1 - o.p1) / o.N1
    o["e"] = o.d**2 - o.s; o["k"] = o.h * o.pq0
    return o

def N_moment(x):
    g = x.groupby("patojen"); return (g.k.sum() / g.e.sum()).rename("Nsab")

def z_ozet(x, Nt, carpan=None):
    m = x.merge(Nt, left_on="patojen", right_index=True)
    c = 1.0 if carpan is None else m.iso3.map(carpan).fillna(1.0)
    z = m.d / np.sqrt(m.s + c * m.k / m.Nsab)
    return dict(sd=float(z.std(ddof=1)), kapsama=float((z.abs() <= 1.96).mean()), n=int(len(z))), m.assign(z=z)

on = degisimler(hc, [1, 2, 3], 2011, 2016)    # sabit dönemi
sn = degisimler(hc, range(1, 7), 2017, 2025)  # sınama dönemi
on5 = degisimler(hc, [1, 2, 3], 2005, 2016)
R = {"tohum": TOHUM, "python": platform.python_version(), "pandas": pd.__version__, "numpy": np.__version__, "sha256": h}
Y = lambda df, y: df[df.yari == y]
# 0) K3 yeniden üretimi
R["K3_yeniden"] = z_ozet(Y(sn, "dogrulama"), N_moment(Y(on, "kesif")))[0]
R["K3_kesif_kendi"] = z_ozet(Y(sn, "kesif"), N_moment(Y(on, "kesif")))[0]
# 2) Makalenin tasarımı: her yarı kendi 2011–2016 sabitleriyle
R["dogrulama_kendi_sabit"] = z_ozet(Y(sn, "dogrulama"), N_moment(Y(on, "dogrulama")))[0]
R["kesif_dogrulama_sabitiyle"] = z_ozet(Y(sn, "kesif"), N_moment(Y(on, "dogrulama")))[0]
R["havuz30_sabit_dogrulamada"] = z_ozet(Y(sn, "dogrulama"), N_moment(on))[0]
R["havuz30_sabit_kesifte"] = z_ozet(Y(sn, "kesif"), N_moment(on))[0]
# 1) Tanı: tür sabitleri, yarı × dönem
tani = pd.concat({"kesif_2011_16": N_moment(Y(on, "kesif")), "dogr_2011_16": N_moment(Y(on, "dogrulama")),
                  "kesif_2017_25": N_moment(Y(sn, "kesif")), "dogr_2017_25": N_moment(Y(sn, "dogrulama"))}, axis=1)
tani.to_csv(f"{CIK}/01_tur_sabitleri_yari_donem.csv")
for y in ["kesif", "dogrulama"]:
    for nm, d in [("on", on), ("sn", sn)]:
        q = Y(d, y); R[f"tanim_{y}_{nm}"] = dict(n_degisim=len(q), ulke=q.iso3.nunique(), p0_ort=float(q.p0.mean()), N0_medyan=float(q.N0.median()))
# ülke başına fazla değişkenlik oranı φ (havuz 30 ülke 2011–16 tür sabitlerine göre)
Nh = N_moment(on)
def phi(x):
    m = x.merge(Nh, left_on="patojen", right_index=True); m["bek"] = m.k / m.Nsab
    g = m.groupby(["iso3", "yari"]); return pd.DataFrame({"phi": g.e.sum() / g.bek.sum(), "n": g.size()})
ph = phi(on).join(phi(sn), lsuffix="_2011_16", rsuffix="_2017_25", how="outer")
_, mz = z_ozet(Y(sn, "dogrulama"), N_moment(Y(on, "kesif")))
ph = ph.join(mz.groupby("iso3").z.agg(lambda v: float(v.std(ddof=1))).rename("sd_z_K3"), on="iso3")
ph.sort_values(["yari" if False else "phi_2011_16"]).to_csv(f"{CIK}/02_ulke_phi.csv")
R["phi_medyan"] = {y: dict(on=float(ph.xs(y, level="yari").phi_2011_16.median()), sn=float(ph.xs(y, level="yari").phi_2017_25.median()))
                   for y in ["kesif", "dogrulama"]}
# 3) Çapraz doğrulama: 200 rastgele 15/15 bölünme
ulk = sorted(set(on.iso3) & set(sn.iso3))
def bolunme_sonuc(egit, test):
    oe, ot = on[on.iso3.isin(egit)], on[on.iso3.isin(test)]; st = sn[sn.iso3.isin(test)]
    r = {}
    r["aktarim"] = z_ozet(st, N_moment(oe))[0]
    r["kendi"] = z_ozet(st, N_moment(ot))[0]
    # büzülmeli ülke çarpanı: test ülkelerinin 2011–16 verisinden, eğitim sabitlerine göre; 1'e doğru büzülme
    Ne = N_moment(oe); m = ot.merge(Ne, left_on="patojen", right_index=True); m["bek"] = m.k / m.Nsab
    g = m.groupby("iso3"); phi_c = g.e.sum() / g.bek.sum(); nc = g.size()
    for K in (50, 200):
        w = nc / (nc + K); car = (w * phi_c.clip(lower=0.05) + (1 - w) * 1.0)
        r[f"buzulme_K{K}"] = z_ozet(st, Ne, car)[0]
    # büzülmeli grup çarpanı (tek sayı): test grubunun 2011–16 verisinden
    r["grup_carpani"] = z_ozet(st, Ne, {c: float(m.e.sum() / m.bek.sum()) for c in test})[0]
    return r
cv = []
for i in range(200):
    p = rng.permutation(ulk); e, t = list(p[:len(ulk)//2]), list(p[len(ulk)//2:])
    for nm, r in bolunme_sonuc(e, t).items(): cv.append(dict(bolunme=i, yontem=nm, **r))
cv = pd.DataFrame(cv); cv.to_csv(f"{CIK}/03_capraz_dogrulama.csv", index=False)
oz = cv.groupby("yontem").agg(sd_ort=("sd", "mean"), sd_q05=("sd", lambda v: v.quantile(.05)), sd_q95=("sd", lambda v: v.quantile(.95)),
                              kap_ort=("kapsama", "mean"), kap_q05=("kapsama", lambda v: v.quantile(.05)), kap_q95=("kapsama", lambda v: v.quantile(.95)),
                              sd_085_120=("sd", lambda v: float(((v >= .85) & (v <= 1.20)).mean())))
oz.to_csv(f"{CIK}/04_cv_ozet.csv"); R["cv_ozet"] = oz.round(4).to_dict(orient="index")
R["iki_yonlu"] = {"kesif->dogr": bolunme_sonuc(list(b[b.yari=="kesif"].iso3), list(b[b.yari=="dogrulama"].iso3)),
                  "dogr->kesif": bolunme_sonuc(list(b[b.yari=="dogrulama"].iso3), list(b[b.yari=="kesif"].iso3))}
# 4) E1 kapsaması ülke başına (2015–2016 doğrulama ve 2017–2025)
zh = pd.read_csv(f"{REPO}/output/09_suzgec_z/01_z_hucre.csv")
e1 = zh[zh.yari == "dogrulama"].assign(per=lambda q: np.where(q.yil.isin([2015, 2016]), "2015_16", np.where(q.yil >= 2017, "2017_25", "diger")))
e1u = e1[e1.per != "diger"].groupby(["per", "iso3"]).agg(kapsama=("kapsandi", "mean"), z2=("z2", "mean"), n=("z2", "size")).reset_index()
e1u.to_csv(f"{CIK}/05_E1_ulke.csv", index=False)
R["E1_2015_16"] = dict(kapsama=float(e1[e1.per=="2015_16"].kapsandi.mean()), z2=float(e1[e1.per=="2015_16"].z2.mean()))
R["E1_kesif_2015_16"] = dict(kapsama=float(zh[(zh.yari=="kesif")&zh.yil.isin([2015,2016])].kapsandi.mean()), z2=float(zh[(zh.yari=="kesif")&zh.yil.isin([2015,2016])].z2.mean()))
json.dump(R, open(f"{CIK}/00_ozet.json", "w"), indent=1, ensure_ascii=False, default=float)
print(json.dumps({k: v for k, v in R.items() if k not in ("cv_ozet", "iki_yonlu")}, indent=1, ensure_ascii=False, default=float))
print(oz.round(3).to_string()); print(json.dumps(R["iki_yonlu"], indent=1, default=float))
