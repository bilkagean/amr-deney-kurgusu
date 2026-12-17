> **Claude Duet tarafından yapıldı (17.12.2026).** POST HOC: körlük açıldıktan sonra, ön kayıt dışı; kayıt `output/sapmalar.md` S-22. Betik: `scripts/19_posthoc_kalibrasyon.py`.

# K3 kalibrasyon başarısızlığı — post hoc tanı (17.12.2026)

**Durum:** Körlük açıldıktan sonra, ön kayıt dışı (post hoc). K3 kuralının sonucu (başarısız) değişmez. Kayıt: `output/sapmalar.md` S-22.
**Betik:** `scripts/19_posthoc_kalibrasyon.py` (Python 3, pandas/numpy; tohum 20261217; ham ATLAS dosyasının SHA-256'sı repo kaydıyla eşleşti). Çıktılar: `00_ozet.json`, `01–05_*.csv`.

| Analiz | SS(z) | %95 kapsama | n |
|---|---|---|---|
| K3 yeniden üretimi (keşif sabitleri → doğrulama) | 0,820 | %97,3 | 7.436 (repo ile birebir) |
| Doğrulama, kendi 2011–2016 sabitleriyle (makalenin tasarımı) | 1,080 | %93,8 | 7.436 |
| Keşif, kendi sabitleriyle | 1,023 | %94,1 | 7.524 |
| Ters yön (doğrulama sabitleri → keşif) | 1,328 | %89,2 | 7.524 |
| 200 rastgele 15/15 bölünme, aktarım | ort. 1,02 (%5–95: 0,86–1,17) | ort. %94,3 | — |
| 200 rastgele bölünme, kendi sabitleri | ort. 1,01 (0,92–1,10) | ort. %94,6 | — |

- Ön kayıtlı bölünmenin SS'si (0,82) rastgele bölünmelerin %0,5'inde görülen kadar düşük.
- Neden: ülkeler arasında fazla değişkenlik (φ, havuz sabitlerine göre) birkaç kat farklı; medyan φ 2011–2016'da doğrulama yarısında 0,58, keşif yarısında 1,20. Düşük değişkenlikli büyük batı/kuzey ülkeleri (DNK, FRA, NLD, NOR, AUT, FIN) doğrulamaya, yüksek değişkenlikli ülkeler (CYP, MLT, LVA, ROU, LTU, GRC, SVK) keşfe düştü. Bölünme bölge ve büyüklüğe göre tabakalıydı, değişkenliğe göre değil.
- Düzeltme denemeleri: ülke başına büzülmeli çarpan kararsız (ters yönde SS 1,52'ye çıktı; az ön dönem değişimi). Tek grup çarpanı ve "kendi önceki yılları" yaklaşımı çalışıyor.
- E1 (durum-uzay) 2015–2016: doğrulama z² 0,81 / kapsama %98,8; keşif z² 1,05 / %95,7 — aynı yöne işaret ediyor (yeniden koşulmadı).
