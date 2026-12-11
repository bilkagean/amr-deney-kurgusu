# 7. Adım: `E1` (`S-06` + `U-02`) Sonuçları ve 4 Ülkeli Sonsal Denklik Kontrolü

Tarih: 11.12.2026  
Ortam: Apple M3, R 4.5.1, CmdStan 2.40.0 (`cmdstanr 0.9.0`), körlük altındaki keşif verisi (`R/veri_kesif.R`, 15 keşif ülkesi, 2005–2014 eğitim; doğrulama ülkeleri ve 2017–2025 kapalı).

---

## 1. Gerçek Keşif Eğitim Verisinde Yakınsama (`scripts/07_temel_model.R`)

Kaynak dosyalar: `output/07_temel_model/00_ozet.txt`, `01_onsel_ongoru.csv`, `02_yakinsama.csv`, `03_aile_teshisi.csv`, `04_ust_parametreler.csv`, `05_onsel_duyarliligi.csv`, `SHA256SUMS_07.txt`.

- **Veri kapsamı:** 15 keşif ülkesi, 388 seri, 3.386 gizli yıl, 3.245 eğitim gözlemi (2005–2014). Eğitimde gözlemi olmayıp yalnız 2015–2016'da görülen seri: `0`.
- **Önsel öngörü denetimi (`01_onsel_ongoru.csv`):** Grupların yıllık ampirik logit değişimi SS'sinin medyanı gözlenen `0,692`; önsel dağılım `%5 = 0,711`, medyan `1,080`, `%95 = 2,032` (gözlenenin yüzdeliği `0,025`).

| Deneme | Süre (sn) | En büyük $\hat{R}$ (kural < 1,01) | En küçük bulk-ESS (> 400) | En küçük tail-ESS (> 400) | Iraksama (0) | Sonuç |
|---|---:|---:|---:|---:|---:|---|
| 1. `4 × (1000 + 1000)` | 242 | 1,0197 | 128 | 271 | 0 | geçmedi |
| 2. `adapt_delta = 0,95` | 381 | 1,0404 | 129 | 286 | 0 | geçmedi |
| 3. `2000 + 2000, adapt_delta = 0,95` | 687 | 1,0137 | 303 | 560 | 0 | geçmedi |
| **4. `2000 + 4000, adapt_delta = 0,85` (`U-02`)** | **586** | **1,0080 ✓** | **513 ✓** | **873 ✓** | **0 ✓** | **GEÇTİ** |

- **Parametre aileleri (`03_aile_teshisi.csv`):** Bütün 21 parametre ailesi (toplam 6.800'den fazla değişken dahil `theta_z`, `z_lam`, `v_raw`) kuralı sağladı; en düşük bulk-ESS `S_g` (`513`, $\hat{R} = 1{,}0080$, tail-ESS `873`); `v_raw` (388 seri) için $\hat{R} = 1{,}0006$, bulk-ESS `12.504`, tail-ESS `13.866`.
- **Başlıca üst parametreler (`04_ust_parametreler.csv`):**
  - $\bar{S}$ (toplam yıllık oynaklık üst ölçeği): `0,252` (`%90 GA: 0,200–0,311`), $\omega_S = 0{,}622$.
  - $\mu_\rho$ (kalıcı varyans payının logit üst ortalaması): `3,435` (`%90 GA: 2,341–4,857`; medyan kalıcı varyans payı ~`%96,6`), $\omega_\rho = 1{,}255$.
  - Ülke/seri eğilim yayılımları: $s_u = 0{,}019$, $s_v = 0{,}010$.
- **Dondurulmuş sonsal:** `output/07_temel_model/dondurulmus_sonsal.rds` (16.000 çekiliş; `SHA256SUMS_07.txt`'de kayıtlı).

---

## 2. Önsel Duyarlılığı (`k = 0,5` ve `k = 2,0`, `05_onsel_duyarliligi.csv`)

- **`k = 0,5`:** $\hat{R} = 1{,}0077$, bulk-ESS `637`, tail-ESS `1.193`, `0` ıraksama.
- **`k = 2,0`:** $\hat{R} = 1{,}0109$, bulk-ESS `596`, tail-ESS `825`, `0` ıraksama.
- **Aile bazında en büyük `|fark| / sonsal SS`:**
  - Çekirdek dinamikler son derece kararlı: $s_v$ (`0,07 / 0,02`), $s_u$ (`0,07 / 0,03`), $\bar{S}$ (`0,27 / 0,09`), $\sigma_\eta$ (`0,38 / 0,22`), $\delta_g$ (`0,54 / 0,22`), $\tau_g$ (`0,48 / 0,24`), $S_g$ (`0,47 / 0,33`), $\omega_S$ (`0,66 / 0,31`).
  - En büyük kaymalar yalnız $\nu$ (`2,23 / 4,70` SS) ailesinde; nedeni normal-benzeri kuyruklu gruplarda (ve özellikle 14 Gram-negatifin geometrik ortalaması olan *Acinetobacter* `nu[1..3]`'te) $\nu$'nün zayıf veri bilgisi altında `Gamma(2, 0,1/k)` önsel ortalamasını (`10 → 20 → 40`) izlemesi.
  - Sınıra yakın $\rho_g \approx 0{,}96\text{–}0{,}97$ ve nadir grupların $m_g$ (`-7,23`, `-5,66`, `-5,48`) parametrelerinde önsel ölçeğiyle uyumlu ılımlı kaymalar (`0,51–1,55` SS).

---

## 3. 4 Ülkeli Yapay Veride Sonsal Denklik Kontrolü 2 (`v_raw` dahil)

Kaynaklar: `scripts/06h_hiz_olcumu.R`, `scripts/06j_sonsal_denklik2.R`, `output/06h_hiz_olcumu/07_denklik2_ozeti.txt`, `07_denklik2_tablosu.csv`, `01_olcumler.csv`.

Karşılaştırılan yazılışlar (aynı 4 ülkeli yapay veri, 99 seri, 888 gözlem, aynı `4 × (1500 + 1500)`, `init = 0,2`, `adapt_delta = 0,95`):
- **Referans:** `stan/temel_model_e1_ham.stan` (dönüşümsüz ham `E1`: Kalman yok, `z_lam` yok, `theta_z` yok; 387,5 sn duvar / 1.537,1 çekirdek-sn; `0` ıraksama).
- **Yeni:** `stan/temel_model_e1.stan` (2×2 Kalman + `z_lam` + `theta_z` + `generated quantities`'te `v_raw`; 62,9 sn duvar / 240,8 çekirdek-sn — **6,4× hızlı**; `0` ıraksama; bulk-ESS ≥ 493, tail-ESS ≥ 533).

| Küme | Ölçüt | Ortalama $z$ | SS $z$ | $\|z\| > 2$ (beklenen) | $\|z\| > 3$ (beklenen) | Sonsal SS oranı (medyan; Ç1–Ç3) |
|---|---|---:|---:|---:|---:|---|
| **Üst parametreler** (153; bağlı 9 *Acinetobacter* hariç) | Ortalama | `0,006` | `0,967` | `4` (~7,0) | **`0`** (~0,4) | `0,999` (`0,985–1,013`) |
| | `%5` niceliği | `0,174` | `0,956` | `7` (~7,0) | **`0`** (~0,4) | — |
| | `%95` niceliği | `-0,055` | `0,999` | `5` (~7,0) | **`0`** (~0,4) | — |
| **`v_raw`** (99 seri; Kalman geriye geçişi) | Ortalama | `0,149` | `1,087` | `7` (~4,5) | **`0`** (~0,3) | `1,002` (`0,988–1,011`) |
| | `%5` niceliği | `0,138` | `0,992` | `4` (~4,5) | **`0`** (~0,3) | — |
| | `%95` niceliği | `0,151` | `1,067` | `7` (~4,5) | **`0`** (~0,3) | — |

**Sonuç:** Toplam **252 değişken × 3 ölçüt = 756 karşılaştırmada** tek bir `|z| > 3` değeri çıkmadı; standartlaştırılmış farkların dağılımı beklenen $N(0, 1)$ Monte Carlo gürültüsüyle ve sonsal SS oranları `1,00` ile tam uyumlu. `stan/temel_model_e1.stan` yazılışının (Kalman entegrasyonu, `z_lam` Jakobiyeni, `theta_z` ön koşullandırması ve `generated quantities` içindeki `v_raw` üretimi dahil) dönüşümsüz `E1` modeliyle aynı sonsal dağılımı ürettiği sayısal olarak doğrulandı.

---

## 4. Sıradaki Adım (Onay Bekliyor)

- `scripts/07b_iyi_model.R`: dondurulmuş `E1` sonsalı (`output/07_temel_model/dondurulmus_sonsal.rds`) + parçacık süzgeci (`R/suzgec_iyi_model.cpp`, 200 çekiliş × 1.000 parçacık) ile keşif grubunun 2015–2016 iç doğrulama diliminde "iyi model" sınavı (MASE, HLN Diebold–Mariano, Mincer–Zarnowitz, %95 kapsama TOST + Kupiec + Christoffersen).
- Doğrulama verisi (15 ülke) ve 2017–2025 hâlâ tamamen kapalı (K1).
