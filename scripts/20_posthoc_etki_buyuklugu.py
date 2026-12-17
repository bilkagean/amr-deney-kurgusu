# scripts/20_posthoc_etki_buyuklugu.py — Claude Duet (17.12.2026). POST HOC, körlük açıldıktan sonra, ön kayıt dışı (S-22).
# H2 birincil etkilerinin %95 GA'sı (13_h2 çıktısından) ve %80 güçle saptanabilir en küçük etki (MDE); H3 eğim SS'si ile ayrışmasız benzetimin karşılaştırması.
# Kullanım (depo kökünden): python3 -I scripts/20_posthoc_etki_buyuklugu.py [depo_koku] [cikti_klasoru]. Rastgelelik yok (tohum gerekmez).
# Gereken paketler: pandas, numpy, scipy, rdata. Repo çıktılarını yalnız okur.
import sys, numpy as np, pandas as pd
from scipy import stats
A = sys.argv[1:] + [None] * 2
REPO = A[0] or "."; CIK = A[1] or f"{REPO}/output/20_posthoc_etki_buyuklugu"
v = pd.read_csv(f"{REPO}/output/13_h2/01_h2_varyantlar.csv")
v = v[v.varyant.isin(["birincil", "kompozisyon_kovaryat", "dengeli_panel"])]
rows = []
for _, r in v.iterrows():
    for a in (0.05, 0.01):
        mde = (stats.t.ppf(1 - a, r.df) + stats.t.ppf(0.80, r.df)) * r.se
        rows.append(dict(varyant=r.varyant, yanit=r.yanit, alfa_tek=a, df=round(r.df, 2),
                         est10=10 * r.est, ga_l10=10 * r.ci95_l, ga_u10=10 * r.ci95_u, mde10=10 * mde))
o = pd.DataFrame(rows)
o["olcek"] = np.where(o.yanit == "logit", "odds orani / 10 puan asiri olum", "z2 degisimi / 10 puan asiri olum")
for c in ("est10", "ga_l10", "ga_u10", "mde10"):
    o[c + "_OR"] = np.where(o.yanit == "logit", np.exp(o[c]), np.nan)
o.round(4).to_csv(f"{CIK}/01_h2_ga_mde.csv", index=False); print(o.round(4).to_string())
import rdata, warnings; warnings.filterwarnings("ignore")
t = rdata.read_rds(f"{REPO}/output/08_benzetim/h3_rapor/h3_basvuru_dagilimlari.rds")["toplu"]
h = pd.read_csv(f"{REPO}/output/14_h3/01_toplu_test.csv")
sd_obs = float(h.sd_egim[0]); lr_obs = float(h.LR[0])
q = t.groupby("kosul").agg(sd_min=("sd_egim", "min"), sd_q05=("sd_egim", lambda x: x.quantile(.05)), sd_ort=("sd_egim", "median"),
                           LR_q95=("LR", lambda x: x.quantile(.95)), LR_ge_obs=("LR", lambda x: int((x >= lr_obs).sum())))
q["sd_obs"] = sd_obs; q["LR_obs"] = lr_obs
q.round(4).to_csv(f"{CIK}/02_h3_null_karsilastirma.csv"); print(q.round(4).to_string())
print("sd_obs <= null min in all conditions:", bool((sd_obs <= q.sd_min).all()), " sd_obs*8 =", round(sd_obs * 8, 3))
