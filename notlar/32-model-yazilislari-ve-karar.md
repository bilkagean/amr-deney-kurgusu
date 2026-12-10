# Temel modelin yazılışları: ölçümler ve kararlar

*11.12.2026 · Kullanıcının onayıyla ("Evet, ölç"). **Yalnız yapay veri** kullanıldı (`scripts/06h_hiz_olcumu.R`, tohum 20261215; `output/06h_hiz_olcumu/`). Gerçek veriye dokunulmadı. Bütün sürümler **aynı modeldir** (ön kayıt Bölüm 5.1, aynı önseller); yalnız Stan'e veriliş biçimi farklıdır. Bu yüzden hiçbiri ön kayıttan sapma değildir.*

## 1. Sürümler

| Sürüm | Dosya | Yazılış |
|---|---|---|
| İlk | `stan/temel_model.stan` | Düzey yolu ve geçici sapma merkezsiz |
| v1 | `stan/temel_model_v1.stan` | θ merkezli (doğrudan örneklenir) |
| v2 | `stan/temel_model_v2.stan` | (μ, v_s) Kalman süzgeciyle integre; Student-t normal–gama karışımı (λ) |
| v2b | `stan/temel_model_v2b.stan` | v2 + λ'nın ν'ya ölçek bağı merkezsiz |
| v3 | `stan/temel_model_v3.stan` | μ merkezli; v_s Sherman–Morrison ile integre; Student-t doğrudan |
| **v4** | `stan/temel_model_v4.stan` | **v1 + artışların "ortalama + sapma" ayrışması; v_s integre; Student-t doğrudan** |

**v4'ün matematiği.** Seri içinde artışlar e_t = μ_t − μ_{t−1} − (δ_g + u_i) = v_s + η_t (n = T − 1). Ortalama artış ē = v_s + η̄ ile sapmalar d_t = η_t − η̄ normal dağılımda bağımsızdır:
- Kovaryansları sıfırdır: Cov(ē, d_t) = σ_η²/n − σ_η²/n = 0.
- ē ~ N(0, s_v² + σ_η²/n); d ~ N(0, σ_η²(I − J/n)).
- Yazılış: ē = √(s_v² + σ_η²/n) · d_s ve d_t = σ_η (z_t − z̄).
- v_s ile η̄ arasındaki bölüşümü veri göremez; bu bölüşüm analitik olarak integre edilir. v_s gerektiğinde koşullu dağılımından çekilir: v_s | ē ~ N(B/(B+A) · ē, AB/(B+A)), A = σ_η²/n, B = s_v².

## 2. Hızlı C++ süzgeç (`R/suzgec_hizli.cpp`)

- **Ne değişti:** Binom log olabilirliği kapalı biçimde hesaplanıyor; rastgele sayılar `std::mt19937_64` ile, açık tohumla (ana tohum + çekiliş numarası) üretiliyor.
- **Doğruluk:** Bütün ölçümlerde R sürümüyle aynı dağılımı verdi (`03_suzgec_cpp_dogrulama.csv`; tahmin ortalamaları korelasyonu 0,999, SD oranı 1,00).
- **Hız:** Çekiliş başına 1,08 sn (15 ülke) ve 2,15 sn (30 ülke). R'ye göre yaklaşık 2 kat. Beklenen 8–20 kata ulaşmadı; sınırlayan binom ve t çekilişleri.

## 3. Ölçümler

**15 ülke** (374 seri; ön kayıttaki ayarlar 4 × 1000 + 1000; kural R̂ < 1,01 ve ESS > 400):

| Sürüm | Uyum (çekirdek-sn) | Sıçrama / adım | Iraksama | σ_η ESS | s_v ESS | ν ESS | σ_ε ESS | En büyük R̂ |
|---|---|---|---|---|---|---|---|---|
| İlk | 1.162 | 255 | 2 | 92 | 85 | 336 | 126 | 1,058 |
| v1 | 684 | 158 | 2 | 64 | 100 | 1.079 | 183 | 1,047 |
| v2 | 522 | 63 | 0 | 1.354 | 1.119 | **34** | 65 | 1,112 |
| v2b | 1.402 | 220 | 6 | 1.209 | 899 | **11** | 37 | 1,286 |
| v3 | 762 | 138 | 23 | **11** | 44 | 933 | 86 | 1,353 |
| **v4** | **806** | 191 | **0** | **129** | **194** | **1.507** | **241** | **1,031** |

**30 ülke** (747 seri):

| Sürüm | Uyum (çekirdek-sn) | Iraksama | En küçük ESS | En büyük R̂ |
|---|---|---|---|---|
| İlk | 2.594 | 267 | 56 | 1,038 |
| v1 | 1.518 | 2 | 69 | 1,053 |
| **v4** | **1.526** | **12 (%0,3)** | **210** (σ_ε), 230 (σ_η) | **1,022** |

**Sonuç.** v4, bütün parametre gruplarının aynı anda makul düzeyde olduğu tek sürüm. Ama ön kayıttaki kuralı henüz geçmiyor: en zayıf ESS 15 ülkede 129, 30 ülkede 210.
- **Gerçek veride ne beklenir:** Gerçek keşif verisi 15 ülkelik yapay veriye benziyor. Kuralı tam geçmek için zincirler kabaca 3–4 kat uzun olmalı. Tek bir uyum için bu 15–30 dakika eder, sorun değil.
- **Ön kayıttaki yedeğin yeterliliği:** adapt_delta 0,95 ve 2000 + 2000 büyük olasılıkla yetmez; ESS yaklaşık 260 olur.

## 4. Benzetimin yükü (v4 + hızlı süzgeç)

| Tasarım | Tekrar başına (çekirdek-sn) | Toplam (çekirdek-saat) | 200 çekirdek | 360 çekirdek |
|---|---|---|---|---|
| a. Tam yeniden kurma (ön kayıttaki 5.2B) | 1.488 | 39.700 | 8–17 gün | 4,6–9,2 gün |
| b. Dondurulmuş model, 200 çekiliş | 323 | 8.600 | 1,8–3,6 gün | 24–48 saat |
| c. Dondurulmuş model, 50 çekiliş | 81 | 2.150 | 11–22 saat | **6–12 saat** |

Aralıklar, bulut çekirdeğinin M3 performans çekirdeğiyle aynı hızda ya da 2 kat yavaş olmasına göre. a'da her tekrarın da yakınsaması gerekir; yukarıdaki ESS'lerle bu, uyum kısmını 3–4 katına çıkarır.

---

## 5. Kararlar

### M-1 · 7. adımda kullanılacak yazılış

| | Ne | Sonucu |
|---|---|---|
| **A** | **v4** | Aynı model; ölçülen en iyi yakınsama; ön kayıttan sapma değil |
| B | İlk yazılış | Ön kayıt yazılırken düşünülen; ölçümde σ_η ve s_v'de ESS 85–92 |

Önerim: **A**
- [ ] A · [ ] B

### M-2 · Yakınsama yedeğinin genişletilmesi

**Basitçe.** Ön kayıt, kural geçilmezse önce adapt_delta 0,95'i, sonra 2000 + 2000 yinelemeyi, o da yetmezse model düzeltme döngüsünü öngörüyor. Ölçümler, v4'ün kuralı ancak 3–4 kat uzun zincirle geçeceğini gösteriyor. 2000 + 2000 büyük olasılıkla yetmeyecek.

| | Ne | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Yedek sırasına bir adım eklenir: 2000 + 2000 yetmezse **4 × (2000 + 4000)**; o da yetmezse düzeltme döngüsü | ✓ Yakınsama ölçütleri (R̂, ESS) değişmez; yalnız yineleme sayısı. Bu çalışmaya özgü bir kural; Bölüm 15'e göre değiştirilebilir | 7. adımda tek bir uyum yaklaşık 30 dakika. Model değişmez |
| B | Ön kayıttaki sıra aynen; 2000 + 2000 yetmezse düzeltme döngüsü (her deneme senin onayınla) | ✓ | Bir tur daha sana sorulur |

Önerim: **A**
- [ ] A · [ ] B

### M-3 · Benzetimin tasarımı

`notlar/31` K-2'nin yeni sayılarla hâli. Kalibrasyon alt benzetimi b ve c'de aynı: iki kritik hücrede 200'er tekrarda model yeniden kurulur ve I. tip hatanın aynı çıktığı gösterilir.

Önerim: **c**. Kararı 7. adımdan sonra da verebilirsin; benzetim 7. adımdan sonra geliyor.
- [ ] a · [ ] b · [ ] c · [ ] 7. adımdan sonra karar vereceğim
