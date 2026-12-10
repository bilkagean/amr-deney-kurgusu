# İyileştirme sonuçları ve benzetim için kararlar

*11.12.2026 · Karar belgesi. Ölçümler **yalnız yapay veriyle** yapıldı (`scripts/06h_hiz_olcumu.R`, tohum 20261215; `output/06h_hiz_olcumu/`). Gerçek veriye dokunulmadı.*

## 1. Ne denendi, ne çıktı?

Kullanıcının onayıyla ("tamam dene") iki iyileştirme denendi. İkisi de ön kayıttan sapma değil: model aynı, yalnız yazılışı ve hesap aracı değişti.

1. **Modelin yeniden parametrelenmesi** (`stan/temel_model_v1.stan`): θ (hücrenin gerçek logit oranı) doğrudan örnekleniyor; geçici sapma ε = θ − μ. Ortak dağılım `temel_model.stan` ile birebir aynı.
2. **Parçacık süzgecinin C++ sürümü** (`R/suzgec.cpp`): R sürümüyle aynı algoritma.

| | Eski (15 ülke) | **Yeni (15 ülke)** | Eski (30 ülke) | **Yeni (30 ülke)** |
|---|---|---|---|---|
| Uyum, çekirdek-saniye | 1.162 | **684** | 2.594 | **1.518** |
| Ortalama ağaç derinliği | 8,0 | 7,2 | — | 7,5 |
| Iraksama (4000 adımda) | 2 | 2 | **267** | **2** |
| Süzgeç (200 çekiliş), çekirdek-saniye | 402 | **283** | 822 | **548** |
| **Tekrar başına toplam** | 1.564 | **967** | 3.416 | **2.066** |

Eski ve yeni sürüm 15 ülkede aynı yapay veride karşılaştırıldı. 30 ülkede eskinin sayıları ilk ölçümden (`01_olcumler_ilk.csv`).

**C++ süzgecin doğruluğu** (`03_suzgec_cpp_dogrulama.csv`), aynı çekilişte R sürümüyle karşılaştırıldı:

| | 15 ülke | 30 ülke |
|---|---|---|
| Tahmin ortalamaları arasındaki korelasyon | 0,998 | 0,999 |
| Tahmin standart sapmaları arasındaki korelasyon | 0,989 | 0,990 |
| Ortalama fark (SD cinsinden) | −0,002 | −0,005 |
| Karşılaştırılan hücre | 4.114 | 8.217 |

İki sürüm aynı dağılımı veriyor; kalan farklar Monte Carlo gürültüsü.

## 2. Kalan sorun: yakınsama

Yeni sürümde de iki parametre ön kayıttaki kuralı (R̂ < 1,01, ESS > 400) geçmiyor:

| Parametre | 15 ülke: R̂ / ESS | 30 ülke: R̂ / ESS |
|---|---|---|
| σ_η (kalıcı şokların oynaklığı) | 1,047 / 64 | 1,052 / 71 |
| s_v (serilerin kendi eğilimlerinin yayılımı) | 1,024 / 100 | 1,053 / 69 |
| Geri kalan 7.000–14.000 parametre | ≤ 1,04 / çoğu > 300 | ≤ 1,03 / çoğu > 400 |

**Neden?** Bir seri iki yoldan uzun süreli bir yön kazanabilir: kendine özgü bir eğilimle (v_s, yayılımı s_v) ya da biriken kalıcı şoklarla (η, oynaklığı σ_η). On yıllık eğitim verisi bu ikisini birbirinden zor ayırıyor. Bu yazılışla çözülebilecek bir sorun değil; modelin yapısından geliyor. ESS'yi 400'e çıkarmak için zincirlerin kabaca 5–6 kat uzaması gerekir.

## 3. Benzetimin yükü (yeni sürümle)

Tekrar başına ortalama (hücrelerin yarısı 15, yarısı 30 ülke): **1.516 çekirdek-saniye** (25 çekirdek-dakika).

| Tasarım | Toplam (çekirdek-saat) | 200 çekirdek | 360 çekirdek |
|---|---|---|---|
| **a. Tam yeniden kurma** (ön kayıttaki 5.2B) | 40.400 | 8–17 gün | 5–9 gün |
| **b. Dondurulmuş model, 200 çekiliş** | 11.100 | 2,3–4,6 gün | 1,3–2,6 gün |
| **c. Dondurulmuş model, 50 çekiliş** | 2.800 | 0,6–1,2 gün | 7–14 saat |

Aralıklar, buluttaki bir sanal çekirdeğin M3 performans çekirdeğiyle aynı hızda ya da 2 kat yavaş olması varsayımlarından geliyor; ölçülmedi.

**Maliyet: kabaca, doğrulanmamış fiyatla.** Üçüncü taraf bir listede `c2d-highcpu-2`'nin europe-west1 fiyatı sanal çekirdek başına saatte yaklaşık 0,04 $ görünüyor ([kaynak](https://www.devzero.io/spot-instances/gcp/europe-west1); Google'ın kendi sayfasında doğrulanmadı).

| Tasarım | İsteğe bağlı makine | Spot makine |
|---|---|---|
| a | 1.600–3.200 $ | yaklaşık 4–8 kat ucuz |
| b | 450–900 $ | yaklaşık 4–8 kat ucuz |
| c | 110–220 $ | yaklaşık 4–8 kat ucuz |

- Spot makinelerde Google'ın kendi sayfası %60–91 indirim diyor ([Google](https://cloud.google.com/products/compute/pricing/compute-optimized)). Ama projenin spot kotası 0; o da artış ister.
- ₺2.990'lık kredi büyük olasılıkla yalnız c'nin spot hâline yetebilir.

---

## 4. Kararlar

### K-1 · Yakınsama sorunu (7. adımda gerçek veride de görülürse)

**Basitçe.** σ_η ve s_v birbirinden zor ayrılıyor. Ön kayıttaki sıra şöyle:
1. adapt_delta 0,95;
2. 2000 + 2000 yineleme;
3. olmazsa model düzeltme döngüsü (Bölüm 5.4); her deneme senin onayınla.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Ön kayıttaki sıra aynen. 2000 + 2000 de yetmezse düzeltme döngüsü; ilk düzeltme önerisi B'deki değişiklik olur | ✓ Ön kayıt Bölüm 5.1, 5.4 | Gerçek veride belki sorun çıkmaz. Çıkarsa iki tur zaman kaybedilir |
| **B** | Şimdiden, gerçek veriden önce, yapay veride bir model değişikliği denenir: **serilere özgü eğilim sapması (v_s) kaldırılır**; eğilim = grup ortalaması + ülke sapması. Yakınsamayı düzeltirse 7. adımın modeli bu olur | ~ Rehberin Aşama 3 modelinde δ_s = δ_g + u_i + v_s var; v_s'yi kaldırmak modelden bir sapma. Bölüm 15'e göre açılmadan önce değiştirilebilir; `sapmalar.md`'ye yazılır | Modelde yaklaşık 750 parametre azalır; kalıcı ve geçici değişimin ayrımı korunur. Bedeli: bir serinin kendine özgü sürekli eğilimi artık ayrı kestirilmez, kalıcı şoklar (η) içinde kalır |
| **C** | Yakınsama kuralı bu iki parametre için gevşetilir (ör. ESS > 100) | ✗ Ön kayıttaki kuralın gevşetilmesi; sonsal aralıklar daha az güvenilir | En hızlı, ama zayıf |

**Önerim: B'yi yapay veride denemek** (yaklaşık 5 dakika). Yakınsamayı düzeltirse senin onayınla 7. adımın modeli o olur. Düzeltmezse A'nın sırası uygulanır.
- [ ] A · [ ] B (önce yapay veride dene) · [ ] C

### K-2 · Benzetimin tasarımı

**Basitçe.** Ön kayıt her tekrarda modelin yeniden kurulmasını istiyor (5.2B). Gerçek analizde ise model bir kez kurulup donduruluyor; benzetim de bunu taklit edebilir.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| A | Tam yeniden kurma, 96 hücre × 1000 (bugünkü) | ✓ Ön kayıtta yazılı | 40 bin çekirdek-saat; 360 çekirdekle 5–9 gün; 1.600–3.200 $ |
| **B** | **Dondurulmuş model**: model eğitim koşulları için 4 kez kurulur (aşırı yayılım düşük/yüksek × 15/30 ülke). Her tekrarın verisi sonsaldan rastgele çekilen parametrelerle üretilir; z dondurulmuş modelle süzgeçten hesaplanır. **Kalibrasyon:** en kritik 2 hücrede (etki yok; etki yok + kompozisyon olayı) 200'er tekrarda model yeniden kurulur ve I. tip hatanın iki yolda aynı çıktığı gösterilir | ✓ Gerçek analizin yapısını birebir taklit eder (dondur, süzgeçle z hesapla). Rehberin Bayesçi yol için önerisi de "birkaç yüz tekrar" (C10, Yol B) | 11 bin çekirdek-saat; 360 çekirdekle 1,3–2,6 gün |
| **C** | B ile aynı, ama benzetimde süzgeç **50 çekilişle** (gerçek analizde 200 kalır). Kalibrasyon alt benzetiminde 50 ile 200'ün aynı I. tip hatayı verdiği ayrıca gösterilir | ~ Gerçek analizden küçük bir fark; kalibrasyonla denetlenir | 2.800 çekirdek-saat; 360 çekirdekle 7–14 saat; 110–220 $ |

**Önerim: C.** Benzetimin sorusu (testler doğru I. tip hata ve yeterli güç veriyor mu) dondurulmuş modelle doğrudan yanıtlanıyor. Kalibrasyon alt benzetimi, hem dondurmanın hem 50 çekilişin sonucu değiştirmediğini gösteriyor. Süre ve maliyet en makul olanı.
- [ ] A · [ ] B · [ ] C

### K-3 · Kota (yalnız sen yapabilirsin)

Seçilen tasarıma göre, Google Cloud konsolunda:
- "CPUs (all regions)" kotası en az 200'e (tercihen 360'a) çıkarılmalı.
- Spot makine kullanılacaksa "Preemptible CPUs" kotası da yükseltilmeli.

Bu, hesap ayarı olduğu için ben yapamam.

---

**Kararlardan sonra:** K-1 = B ise önce yapay veride v_s'siz model denenir ve sonucu sana sunulur. K-2'nin seçimi ön kayda Bölüm 15'teki usulle işlenir (`sapmalar.md`'ye yazılır). Ardından bulut kurulumu ve 7. adım.
