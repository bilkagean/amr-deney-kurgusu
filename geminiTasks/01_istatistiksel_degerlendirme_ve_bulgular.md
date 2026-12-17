# Bağımsız İstatistiksel İnceleme ve Doğrulama Özeti (Bölüm B)

**Tarih:** 17.12.2026  
**Kapsam:** Ön kayıtlı, analisti kör EARS-Net doğrulama çalışmasının (`09–18`, `09b–13b_d10b`, `14b_ek1`, `17c_ikincil_bh`) kod, yöntem ve bulgu incelemesi.

## 1. Teknik ve Kod Denetimi Özeti
- **Kod hatası bulunmadı:** `09_suzgec_z.R`, `12_h1.R`, `13_h2.R`, `14_h3.R` ve `R/analiz_ortak.R` betiklerinde sonucu bozan bir hesaplama hatası yok. Woodbury ve `clubSandwich` CR2 varyans kestirimleri arasındaki en büyük göreli fark `10⁻¹³`–`10⁻¹⁴` düzeyindedir.
- **D-10 B duyarlılığı elendi:** `09b_d10b_duyarlilik` ve `11b–13b_d10b` koşularında doğrulama test dönemi `z²` ortalaması `0,937 → 0,936`, kapsama `%96,6`, `H1-logit = −0,1395` ve `H2-logit p = 0,0877` olarak neredeyse birebir aynı kaldı.
- **Doğrulama grubunun daha düşük oynaklığı (`K1`/`K3` geniş aralıkları):** `03_bolme/k1_bolme.csv` tabakalı kurasında büyük ve istikrarlı Batı/Kuzey/Orta Avrupa sistemleri (`FRA, DEU, NLD, AUT, DNK, NOR, FIN, PRT, CZE, IRL`) ağırlıklı olarak doğrulama grubuna; daha oynak Güney/Doğu Avrupa sistemleri (`GRC, ITA, ROU, CYP, HRV, SVK, HUN, LTU, LVA, MLT`) keşif grubuna düştü. Bu nedenle keşif grubunda `K1` (`%95,1`) ve `K3` (`SS = 1,023`) tam kalibre iken doğrulama grubunda aralıklar fazla geniş (`K1: %98,7`, `K3: SS = 0,820`, kapsama `%97,3`) kaldı.

## 2. Hakem ve İstatistikçi Karşısında Güçlü 4 Ana Bulgu

### 2.1. Makalenin çekirdek bulgularının (ve $\beta$ artışının) bağımsız kör doğrulaması (`14b_ek1/Ç15_ek1_k_testleri.csv`)
15 doğrulama ülkesinde ön kayıtlı 7 tekrar kuralından 5'i (`K2, K4a, K4b, K5, K6`) geçti:
- **K2 (binom %95 aralığı kapsaması, 2017–2025):** `%65,6` (%95 GA: `%59,2–72,6`, `n = 7.436`; eşik `< %75`; makalede `%65,5`).
- **K4a (düşük–yüksek direnç bandı kapsama farkı):** `+3,3` puan (%95 GA: `+1,3 / +5,3`).
- **K4b (2017 sonrası $\beta$ üssü artışı — makalede kör olmayan sürpriz bulgu):** Doğrulama grubunda `1,12 → 1,90`, fark `+0,77` (%95 GA: `+0,05 / +1,59`, `n = 11.237`; keşif grubunda `0,83 → 1,84`, fark `+1,01`).
- **K5 (3 yıllık birlikte hareket, havuzlanmış):** Tür içi `r = 0,517` (`≥ 0,35`), türler arası `r = 0,034` (`≤ 0,15`).
- **K6 (2013–2017 anlamlı eğilimlerinin 2022 yön uyumu):** `%58,2` (%95 GA: `%49,1–65,9`; eşik `≤ %62`; taban oranı `%50,7`).

**Teorik köprü (`H_A`):** Makale Yöntem bölümünde $\beta = 2$'nin logit ölçeğinde sabit varyansa karşılık geldiği belirtiliyor. Hiyerarşik binom-logit durum-uzay modeli (`07_temel_model`) tam da bu ölçekte kurulu olduğu için 2017–2025'te bozulmadı (`T = 2019` Holm `p = 0,104`, `T = 2020` Holm `p = 0,487`, kapsama `%97,6`, ort. `z² = 0,937`).

### 2.2. COVID-19 etkisi (H2): İkincil BH ailesinde `q < 0,05` geçen 4/4 test (`17c_ikincil_bh/01_ikincil_bh.csv`)
Beş birincil Holm testinin hiçbiri `%5` eşiğini geçmedi (`H2-logit` ham `p = 0,088`, Holm `p = 0,438`; 15 ülkede `df ≈ 5,0`). Ancak 12 testlik ikincil BH ailesinde `q_BH < 0,05` olan 4 testin tamamı H2'dedir:
- **Hastane kaynaklı patojenler × COVID-19 aşırı ölümü (logit):** `β = +0,00551` (`SE = 0,00145`, `t = 3,80`, `p = 0,0041`, **`q_BH = 0,0164`**).
- **Alternatif sınıflamalar:** Ağırlıksız sınıflama (`β = +0,00585`, `p = 0,0036`, **`q_BH = 0,0164`**) ve yalnız doğrudan eşleşen 21 grup (`β = +0,00777`, `p = 0,0125`, **`q_BH = 0,0375`**).
- **2020–2021 ortak nabız (ITS, `z²`):** `+0,220` (`SE = 0,070`, `t = 3,16`, `p = 0,0035`, **`q_BH = 0,0164`**). Yıllık `z²` yalnızca 2020'de `1,099` ile zirve yapıp 2022–2025'te `0,65–0,75` bandına geri dönüyor (`11_bozulma/04_yil_ozeti.csv`).
- **Dış tekrar (`16_glass_tekrar`):** GLASS H2-logit pozitif (`β = +0,1675`, `p = 0,0296`).

### 2.3. H1 (EUCAST) ve H3 (Ayrışma): İki güçlü metodolojik katkı
- **H1 tanımlanabilirlik sınırı (`08_benzetim_rapor`, `12_h1`):** Körlük öncesi 96.000 tekrarlı benzetim, 2020 aminoglikozit değişikliği ile COVID-19 çakışmasının sıfır etki altında `%20–56` yanlış alarm ürettiğini yakaladı (S-11 gereği keşifsel etiketlendi). Gerçek veride logit kestirimi beklenenin tersi yönde negatif çıktı (`ATT = −0,139`, %95 GA: `−0,221 / −0,058`, `OR ≈ 0,87`; öncül TOST geçti, dengeli panelde `−0,109`, kompozisyon kontrolünde `−0,077`, ülke-eşit ağırlıkta `−0,046` ile zayıflıyor).
- **H3 sahte pozitif çürütmesi (`14_h3`):** Asimptotik GLMM LRT `LR = 1.855,9` (`p < 0,001`) görünürde ayrışma veriyor; ancak benzetimle ayarlı Monte Carlo testi (`p_MC = 0,647`, `SS = 0,078 < SS_null = 0,141`, `SS_fazla = 0,000`) ve tek tek işaretleme kıyaslaması (gerçek veride `15` aday vs. ayrışmasız benzetim ortancası `33`) bunun rastgele yürüyüşten kaynaklanan sahte pozitif olduğunu kanıtlıyor.

### 2.4. Veri uyumu (`10_uyum_revizyon`)
- **ATLAS–GLASS uyumu:** 21 ülke / 1.002 hücrede ort. `d = 0,009` (%90 GA `−0,068 / 0,085`, `±0,1` eşdeğer), `Lin CCC = 0,976`.
- **Eski–yeni GLASS revizyonu:** 2.848 ortak kayıtta 21 fark, ort. `d = −0,001`.

## 3. Makale ve Ek Dosya Güncellemesi (Eurosurveillance Sınır Denetimi)
Güncellenmiş 4 Word dosyası `makaleler/` klasörüne kopyalanmıştır:

| Dosya | Özet (sınır: ≤ 250 sözcük) | Ana Metin (sınır: ~3.500 sözcük) | Tablo + Şekil (≤ 6) |
|---|---|---|---|
| `Makale_EN_dogrulama_ekli.docx` | 233 sözcük (1.718 kar.) | 3.465 sözcük (22.332 kar.) | 6 (2T + 4Ş) |
| `Makale_TR_dogrulama_ekli.docx` | 210 sözcük (1.607 kar.) | 2.886 sözcük (21.094 kar.) | 6 (2T + 4Ş) |
| `Ek_Dosya_EN_dogrulama_ekli.docx` | — | `S8` yöntem + `Supplementary Table S10` eklendi | 11 tablo |
| `Ek_Dosya_TR_dogrulama_ekli.docx` | — | `S8` yöntem + `Ek Tablo S10` eklendi | 11 tablo |
