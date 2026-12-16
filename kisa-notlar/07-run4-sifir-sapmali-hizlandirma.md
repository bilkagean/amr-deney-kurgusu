# Kısa not 07 · Run 4a+4b (96.000 dal) için sıfır sapmalı hızlandırma yolları (16.12.2026)

**Durum:** Yalnız teknik not (henüz alınmış bir karar değildir; `D-07` düzeltmeleri sırasında kullanıcı onayına sunulacaktır).

**Kapsam:**
- Şu an koşan **Run 3b (`200` Stan uyumu)** kuyruğuna uygulanmaz (onlar Stan HMC çalıştırır; `E1` modeli Adım 7'de zaten `6,4×` hızlandırılmıştı).
- **Run 4a (`48.000`, `15`-ülke) + Run 4b (`48.000`, `30`-ülke)** ve ortak CR2 motoru üzerinden **Adım 9–18** gerçek doğrulama testlerine uygulanır.

---

## 1. Mevcut darboğaz ölçümü (`~650` tek-çekirdek-saat)

Doğrudan ölçülen kaynaklar: `output/08_benzetim/pilot_run2_v2_raw/` (`180` dal), `cloud/modal_pilot.py` ve `output/06h_hiz_olcumu/10_panel_testleri_ve_cr2_denklik.csv`:

- **Toplam iş yükü:** Run 4a (`2.000` dal, `15`-ülke) ≈ **`230` çekirdek-saat** + Run 4b (`2.000` dal, `30`-ülke) ≈ **`420` çekirdek-saat** = **`~650` çekirdek-saat**.
- **Tek dal içi dağılım (Apple M3 referansı):**
  - `15`-ülke (`263,8 sn`): Yol A C++ süzgeç `140,7 sn` (**%53,3**) + `20 ×` panel testi `123,2 sn` (**%46,7**).
  - `30`-ülke (`500,5 sn`): Yol A C++ süzgeç `278,5 sn` (**%55,6**) + `20 ×` panel testi `222,0 sn` (**%44,4**).
- **Panel testlerinin neredeyse tamamı 3 `clubSandwich::vcovCR` çağrısında (`30`-ülke tek senaryo):**
  - `H_A` (`T=2019` & `T=2020`, `1` sütunlu regresyon): **`4,32 sn × 20 = 86,4 sn/dal`**
  - `H2` (`z²` + `logit`, `13` sütunlu regresyon): **`(2,59 + 2,21) × 20 = 96,0 sn/dal`**
  - `H1` (`Sun–Abraham z²` + `logit`): **`(0,50 + 0,30) × 20 = 16,0 sn/dal`**
  - `TWFE + did::att_gt`: toplam **`0,07 × 20 = 1,4 sn/dal`** (ihmal edilebilir).

---

## 2. Sıfır sapmalı kod hızlandırma yolları (`~2,5–3,0×`, ön kayıtla birebir aynı matematik)

### Yol A · Kesin thin-QR CR2 + tasarım matrisi önbelleklemesi (`R/cr2_yardimci.R` · **~1,8×** toplam kazanç)
1. **$O(n_g^3)$ yerine kesin $O(n_g p^2 + p^3)$ thin-QR CR2 (Pustejovsky–Tipton 2018):**
   - `clubSandwich::vcovCR`, her ülke kümesi $g$ için yoğun $n_g \times n_g$ (`~250 × 250`) $I - H_{gg}$ matrisinin tam özdeğer ayrışımını alıyor.
   - Oysa $X_g = Q_g R_g$ (thin QR, $p \ll n_g$) yazıldığında $H_{gg} = Q_g M_g Q_g^\top$ ($M_g = R_g (X^\top X)^{-1} R_g^\top$, yalnız $p \times p$ — `H2`'de `13 × 13`, `H_A`'da **`1 × 1` skaler!**) olur ve kesin Bell–McCaffrey dönüşümü:
     $$A_g = (I - H_{gg})^{-1/2} = I + Q_g \left((I_p - M_g)^{-1/2} - I_p\right) Q_g^\top$$
   - `H_A` (`p = 1`) için bu ifade tek satırlık kapalı skaler formüle ($x_g^\top A_g e_g = (1 - \alpha_g)^{-1/2} x_g^\top e_g$, $\alpha_g = \|x_g\|^2 / \|x\|^2$) iner; `H2` (`p = 13`) ve `H1` (`p ≈ 20`) için özdeğer ayrışımı `250 × 250` yerine `13 × 13` matriste yapılır (**~100–1.000× hızlı**, makine hassasiyetinde `< 1e-14` birebir denk).
2. **`z²` modellerinde senaryolar arası `X` ve `df` önbelleklemesi (`cloud/modal_benzetim_isci.R`):**
   - Ağırlıksız `z²` modellerinde $A_g$, `X_dm` ve Satterthwaite serbestlik derecesi $df$ yalnız tasarım matrisine (`X`) ve kümelere (`iso3`) bağlıdır; çıktı vektörü `z²`'ye bağlı değildir.
   - Aynı daldaki `20` benzersiz senaryoda bu operatörleri `20` kez yerine **`H_A`'da `1` kez**, **`H2-z²`'de `2` kez** (`kompozisyon`), **`H1-z²`'de `4` kez** (`kompozisyon × zamanlama`) hesaplamak yeterlidir.
   - **Beklenen etki:** `panel20` süresi `~222 sn → ~3–5 sn` (dal başına `~%44–47` zaman tasarrufu).

### Yol B · C++ parçacık süzgeci bit-birebir iyileştirmeleri (`R/suzgec_yola.cpp` · ek **~1,4–1,8×** kazanç)
1. **Ölü hesap atlama (`0,0e+00` bit-birebir):** `2005–2014` (`y < test0`) döneminde gözlenmeyen (`Om(s, y) == 0`) hücrelerde `th[k]` için `1.000` adet Gamma + Normal + `sqrt` çekilip hiç kullanılmadan atılıyor. `Xo` üreteci her `(s, y)` hücresinde yeniden tohumlandığı için `y < test0 && Om(s, y) == 0` iken bu döngüyü atlamak sonucu bit düzeyinde değiştirmez.
2. **İç döngü sabitleri ve önbellek:**
   - `rg(half_nu)` içindeki `d = a - 1/3` ve `c = 1 / sqrt(9*d)` değerleri seri boyunca sabittir; seri başına 1 kez hesaplanır.
   - `y >= test0` iç döngüsündeki `std::log((r + 0.5) / (N - r + 0.5))` çağrısı sabit `N` için küçük tablo/önbellekle hesaplanır (`lgamma` çağrılarıyla birlikte).
3. **Tek C++ ağaç çağrısı + bellek düzeni + derleyici bayrağı:**
   - `D = 50` Yol A ağacını tek C++ çağrısına toplayarak `1.350` adet R↔C++ `mu_out` matris kopyasını ve sütun-öncelikli bellek sıçramasını kaldırmak.
   - `-O3 -march=native` ile derlemek (`-ffast-math` **kullanılmaz**, tam IEEE-754).
4. **H1 2019–2025 erken yıl paylaşımı:** `kohort_2020` serilerinin 2019 yılında (ve kademeli senaryoda geçiş yılı gelmemiş ülkelerin ilgili yıllarda) verisi özdeş olduğundan gereksiz `20×` tekrarı azaltmak.

---

## 3. Altyapı / paralelleştirme yolları (`₺0` ek harcama)

Kod hızlandırması (`~650 → ~220–260` çekirdek-saat) + ücretsiz çekirdek seçenekleri:

| Kurgu | Çekirdek | Mevcut Kod | **Hızlandırılmış Kod (`~2,5–3×`)** | Maliyet |
|---|---:|---:|---:|---|
| Mevcut kotalar *(Linode 40 + Kaggle 20 + AWS 8 + Mac 8)* | 76 | ~520 dk (~8,7 sa) | **~180 – 210 dk (~3 – 3,5 sa)** | **₺0** (~$6 kredi) |
| AWS `64 vCPU` (`CaseId 179737364900697`) açılırsa | 132 | ~295 dk (~4,9 sa) | **~100 – 115 dk (~1,8 sa)** | **₺0** (~$6 kredi) |
| Linode `128 CPU` destek talebi açılırsa *(+ diğerleri)* | 164 | ~240 dk (~4,0 sa) | **~85 – 95 dk (~1,5 sa)** | **₺0** (~$6 kredi) |
| Linode `256 CPU` destek talebi açılırsa | 256 | ~155 dk (~2,6 sa) | **~55 – 65 dk (~1 saat)** | **₺0** (~$6 kredi) |
| Yedek: AWS Lambda (`eu-north-1`, EC2 kotasından bağımsız) | 100–300+ | — | **~45 – 90 dk** *(ECR paketleme gerekir)* | **₺0** (~$8 kredi) |

---

## 4. Uygulama ve doğrulama şartı (onay alınırsa)

1. `D-07` düzeltmeleri (`notlar/38`: `A3, A5, A6, B4, B7`) ile birlikte yerel olarak uygulanır.
2. Mevcut `output/08_benzetim/pilot_run2_v2_raw/` çıktıları üzerinde eski vs yeni motor eşleştirilmiş karşılaştırılır:
   - CR2 (`est`, `SE`, `df`, `t`, `p`, `max_pre_ci90`): **`max |fark| < 1e-14`** şartı.
   - C++ parçacık süzgeci (`z²`, `f_obs`): **`max |fark| = 0,0e+00`** (bit-birebir) şartı.
3. Yalnız hesaplanış değiştiği ve model/istatistik değişmediği için `output/sapmalar.md`'ye **uygulama notu (`U-10`)** olarak kaydedilir; `K1` doğrulama verisine dokunulmaz.
