> **Claude Duet tarafından yapıldı (17.12.2026).** POST HOC (MDE ve H3 karşılaştırması): körlük açıldıktan sonra, ön kayıt dışı; kayıt `output/sapmalar.md` S-22. Betik: `scripts/20_posthoc_etki_buyuklugu.py`.

# Etki büyüklüğü — post hoc (17.12.2026)
Betik `scripts/20_posthoc_etki_buyuklugu.py` (Python; repo çıktılarını yalnız okur: 13_h2/01_h2_varyantlar.csv, 14_h3/01_toplu_test.csv, 08_benzetim/h3_rapor/h3_basvuru_dagilimlari.rds). GA'lar repodaki ön kayıtlı CR2+Satterthwaite çıktısından; MDE (%80 güç, tek yönlü) ve H3 karşılaştırması post hoc.

## H2 (10 puan aşırı ölüm başına; 15 ülke, df ≈ 5–6)
| Yanıt | Kestirim (%95 GA) | MDE α=0,05 | MDE α=0,01 |
|---|---|---|---|
| z² değişimi | −0,15 (−0,35 – 0,04) | 0,22 | 0,32 |
| Odds oranı | 1,05 (0,97 – 1,15) | 1,10 | 1,15 |
Dengeli panel ve kompozisyon kovaryatlı sürümler benzer (z² üst sınır 0,06 / 0,03; OR üst sınır 1,15 / 1,14).

## H3
Gözlenen seri eğimi SS'si 0,078 logit/yıl; ayrışmasız 1.600 benzetim dünyasının hepsinden küçük (en küçük 0,086). Fazla SS = 0 ve sınırlanamıyor: benzetim modeli veriden daha değişken. LR ise 8 koşulun 4'ünde (kompozisyon var) boş dağılımın %95'ini aşıyor (MC p 0,005–0,65; ön kayıtlı temkinli kural en büyüğünü alır). Güç benzetimi yapılmadı (R/Stan/glmmTMB gerekir).
