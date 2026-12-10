# 7. adım: temel model gerçek keşif verisinde yakınsamadı

*11.12.2026 · Karar belgesi. Betik: `scripts/07_temel_model.R` (tohum 20261217); çıktılar `output/07_temel_model/`. Yalnız keşif grubu, 2005–2016 (sapma S-04). Hesap bu Mac'te (S-05).*

## 1. Ne oldu?

**Veri:** 15 keşif ülkesi, 388 seri, eğitimde (2005–2014) 3.386 gizli yıl ve 3.245 gözlem. Yalnız 2015–2016'da görülen seri yok.

**Önsel öngörü kontrolü** (`01_onsel_ongoru.csv`):
- Grupların yıllık ampirik logit değişimi SS'sinin medyanı gerçek veride 0,692.
- Önsellerden üretilen veride: %5'lik 0,784, medyan 1,357, %95'lik 2,531.
- Gerçek değer önsel dağılımın altında; önseller daha oynak seriler bekliyor.
- Ön kayıt gereği yalnız kontrol; önseller değişmedi.

**Uyum** (`stan/temel_model_v5h.stan`), ön kayıttaki üç deneme (`02_yakinsama.csv`):

| Deneme | Süre | En büyük R̂ | En küçük bulk-ESS | En küçük tail-ESS | Iraksama | Sonuç |
|---|---|---|---|---|---|---|
| 1. 4 × (1000 + 1000) | 394 sn | 1,323 | 10 | 82 | 18 | geçmedi |
| 2. adapt_delta 0,95 | 437 sn | 1,099 | 27 | 72 | 2 | geçmedi |
| 3. 2000 + 2000, adapt_delta 0,95 | 785 sn | 1,425 | 8 | 12 | 1.488 | geçmedi |

Betik ön kayda uygun olarak durdu. Önsel duyarlılığı ve dondurulmuş sonsal hesaplanmadı. "İyi model" sınavı (07b) çalıştırılmadı.

## 2. Sorunun yeri (2. deneme; `06_teshis_deneme2.csv`)

| Parametre | Grup | R̂ | ESS | Zincir ortalamaları |
|---|---|---|---|---|
| σ_ε | *E. coli* karbapenem | 1,099 | 27 | 0,29 / 0,39 / 0,35 / 0,34 |
| σ_ε | *S. pneumoniae* penisilin | 1,097 | 27 | 0,22 / 0,27 / 0,24 / 0,25 |
| σ_η | *E. coli* karbapenem | 1,090 | 38 | 0,58 / 0,49 / 0,54 / 0,49 |
| σ_η | *S. pneumoniae* penisilin | 1,070 | 39 | |
| σ_η | *Acinetobacter* (Gram-negatiflere bağlı) | 1,068 | 42 | |
| ν | *E. coli* karbapenem | 1,036 | 74 | |

Ortak üst parametreler (σ̄_η, s_v, s_u) dört zincirde birbirine çok yakın. Sorun **birkaç grupta** toplanıyor:

1. **_E. coli_ karbapenem.** R'si çoğu yıl 0 olan dört göstergeden biri (ön kayıt 3.4). Direnç oranı çok düşük olduğunda (logit ≈ −7) veri, oynamanın kalıcı mı geçici mi olduğunu (σ_η mı σ_ε mi) çok zayıf ayırır. Zincirler farklı bölüşümlerde dolaşıyor.
2. **_S. pneumoniae_ penisilin.** Aynı σ_η–σ_ε ayrımı sorunu.
3. ***Acinetobacter*.** σ_η'sı Gram-negatiflerin geometrik ortalamasına bağlı olduğu için *E. coli* karbapenemin belirsizliğini devralıyor.

Yapay veride bu durum yoktu. Orada grupların direnç düzeyleri ılımlıydı (logit ortalaması −1,5 ± 1) ve R = 0 ağırlıklı göstergeler yoktu. Gemini'nin hakem notundaki "tek parametre rejiminden genelleme" sınırlılığı tam olarak burada ortaya çıktı.

Üçüncü denemenin (2000 + 2000) birinciden de kötü çıkması (1.488 ıraksama), uzun ısınmada en az bir zincirin modelin sorunlu bir bölgesine girdiğini gösteriyor. Daha uzun zincir tek başına çözüm değil.

## 3. Ön kayıt ne diyor?

- **Bölüm 5.1 (Ö-7A):** Üç deneme de geçilmezse "5.4'teki yedek kural uygulanır".
- **Bölüm 5.4:**
  1. Bayesçi model geçemezse **yardımcı karma model** denenir: beta-binom GLMM; ülke × seri rastgele düzey ve eğim; dispersiyon grup başına; `glmmTMB`. O "iyi model" kuralını geçerse temel model karma model olur.
  2. İkisi de geçemezse **model düzeltilir** (`notlar/27` 1.2 A). Yeni model yalnız keşif ülkelerinin 2005–2016 verisine bakılarak önerilir; her deneme kullanıcının onayıyla çalışır; düzeltme keşifsel raporlanır.

`07_temel_model.R` durduğunda "kullanıcıya sorulur" yazdı. Doğrusu ön kayıttaki sıra: önce yardımcı karma model.

## 4. Seçenekler (karar bekliyor)

| | Ne yapılır | Ön kayda göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Önce aynı modelin yazılış düzeltmesi** (model ve önseller değişmez), keşif verisinde en çok 2 deneme. Hedef R = 0 ağırlıklı hücreler: θ'nın ön koşullandırmasındaki SS üst sınırı (0,5) bu hücrelerde gerçek belirsizliği (≈1,4) çok küçük gösteriyor. Sınır kaldırılır ya da bu hücrelerde θ merkezsiz yazılır. Geçerse "iyi model" sınavına geçilir; geçmezse B | ~ Ön kaydın sırası "üç denemeden sonra 5.4" diyor. Ama yazılış değişikliği modeli değiştirmez (U-01 örneği), modelin güvenilir kestirilmesine yöneliktir. `sapmalar.md`'ye uygulama notu olarak yazılır | Bayesçi model korunabilir. Bedeli yaklaşık 30 dakika |
| **B** | **Ön kayıttaki sıra:** yardımcı karma model (beta-binom GLMM) kurulur ve "iyi model" sınavına sokulur. Geçerse temel model karma model olur | ✓ Bölüm 5.4 | Karma model kalıcı ve geçici değişimi ayırmaz; tahmini doğrusal eğilime dayanır. Araştırmanın "değişkenliğin yapısı" sorusu zayıflar. Sınavı geçme olasılığı belirsiz |
| **C** | **Model değişikliği:** R = 0 ağırlıklı dört göstergenin (ve gerekirse *S. pneumoniae* penisilinin) σ_η, σ_ε ve ν'su, *Acinetobacter*'de olduğu gibi benzer gruplara bağlanır | ✗ Modelden sapma (Bölüm 5.1); düzeltme döngüsü kapsamında, keşifsel raporlanır | Sorunlu grupları doğrudan hedefler. Bedeli: ön kaydın modeli değişir |

**Önerim: A, sonra B.** A modeli değiştirmiyor ve sorunun büyük olasılıkla kaynağı olan R = 0 hücrelerini hedefliyor. İşe yaramazsa ön kayıttaki sıraya (B) geçilir; C ancak ikisi de olmazsa konuşulur.

**Not.** v_raw denklik kontrolü (onaylandı) ancak yakınsayan bir model olduğunda anlamlı. Seçilen yol yakınsarsa ondan önce yapılır.
