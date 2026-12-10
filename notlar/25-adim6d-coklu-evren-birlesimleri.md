# 6d · Çoklu evrenin geçerli birleşimleri (ön kayıt Ek D taslağı)

*Karar belgesi · 10.12.2026 · Hiçbir hesap yapılmadı. Bu belge, kararlaştırılmış çatalları sayar ve uyum kurallarını uygular.*

---

## 1. Önce terimler

| Terim | Anlamı |
|---|---|
| **Çoklu evren** | Makul analiz seçeneklerinin bütün geçerli birleşimlerinde analizin tekrarlanması. Birincil analizin yerini almaz; sonucun seçimlere ne kadar bağlı olduğunu gösterir (Rehber 02, C14) |
| **Çatal** | Savunulabilir alternatifi olan ve sonucu değiştirebilecek bir analiz kararı (ör. küçük N eşiği) |
| **Düzey** | Bir çatalın seçenekleri (ör. "yok / N ≥ 20 / iki yılda da N ≥ 30") |
| **Birleşim** | Her çataldan birer düzey seçilerek kurulan tek bir analiz |
| **Uyum kuralları (C12)** | Rehberin bazı yöntem ve birim birleşimlerini geçersiz sayan kuralları. Ör. makalenin değişim çifti birimiyle farkların farkı kurulmaz |
| **Eşdeğer olmayan seçenek** | Biri açıkça daha kötü olan seçenek. Rehber (Del Giudice ve Gangestad) bunların evrene konmamasını ister, yoksa iyi bir bulgu "sağlamsız" görünür |

---

## 2. Kararlaştırılmış çatallar (5. adım Karar 6A; `notlar/12`)

| Hipotez | Çatal 1 | Çatal 2 | Çatal 3 | Çatal 4 | Elemeden önce |
|---|---|---|---|---|---|
| Bozulma (H_A) | Test başlangıcı: 2017 / 2019 / 2020–2021 hariç | Küçük N: yok / N ≥ 20 / iki yılda da N ≥ 30 | Kompozisyon: yok / log N / olaylı ülke–yıllar dışarıda | Uç değişim: kalın kuyruklu hata / uç ülke–yıllar hariç | 3 × 3 × 3 × 2 = **54** |
| H1 | Yöntem: kademeli farkların farkı / karma model etkileşimi / makalenin ayrı parametreleri | Yanıt: z² / logit düzey | Kompozisyon (3) | Test başlangıcı (3) | 3 × 2 × 3 × 3 = **54** |
| H2 | COVID göstergesi: Eurostat / ECDC yoğun bakım | COVID dönemi: 2020–2021 / 2020–2022 | Kompozisyon (3) | Yanıt: z² / logit düzey | 2 × 2 × 3 × 2 = **24** |
| H3 | Ayrışma tanımı: eğim / kırılma / ortak hareketten kopma | Küçük N (3) | Kompozisyon (3) | Uç değişim (2) | 3 × 3 × 3 × 2 = **54** |
| GLASS tekrarı | Eşleme: temsilci / en dirençli ilaç | — | — | — | **2** |
| **Toplam** | | | | | **188** |

Her hipotezde birincil birleşim tek bir hücredir. Örneğin bozulmada: 2019 ve 2020 (Holm) · küçük N yok · kompozisyon yok · kalın kuyruklu hata.

---

## 3. Kuralların uygulanması

### 3.1 Kurallarla kendiliğinden çıkanlar (karar değil, uygulama)

| Hipotez | Çıkan birleşimler | Kural | Sayı |
|---|---|---|---|
| H1 | "Makalenin ayrı parametreleri" yönteminde yanıt çatalı | C12, kural 1: makalenin yolu kendi birimiyle (yıllar arası değişim çifti, Var(d)) çalışır; z² ve logit düzey yanıtları bu yöntemde tanımlı değil. Yanıt çatalı bu yöntemde tek düzeye iner | 54 → 45 (9 çıkar) |

### 3.2 Kararlaştırılması gereken üç nokta

Çatalları ön kayda yazarken üç tutarsızlık gördüm. Hepsi, 5. adımda çatallar seçildikten sonra verilen kararlardan (Ö-3A dondurma, Paket 4'ün H1 penceresi) doğuyor.

#### Ç-1 · H1'in "test başlangıcı" çatalı

**Sorun.**
- H1'in birincil analizi 2015–2025 penceresini kullanıyor: öncül yıllar 2015–2017, ön trend testi bunlarla (ön kayıt 7.3).
- Ama çatalın düzeyleri "2017 / 2019 / 2020–2021 hariç". Birincil pencere bu düzeylerin hiçbiri değil.
- "2019 başlangıç" düzeyinde 2019 kohortunun hiç öncül yılı kalmaz; ön trend testi ve farkların farkı kurulamaz.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | H1 için çatalın adı "pencere" olur, düzeyleri: **2015–2025** (birincil) / **2017–2025** (makalenin test başlangıcı) / **2020–2021 hariç** (COVID yılları dışarıda). "2019 başlangıç" H1'de uyumsuz sayılır | ✓ C14: "eşdeğer olmayan seçenekleri evrene koyma"; öncül yılı olmayan bir farkların farkı geçerli değil | Birincil analiz evrenin içinde. H1'in her yönteminde 3 düzey kalır |
| **B** | Düzeyler aynen kalır; "2019" düzeyindeki birleşimler uyumsuz diye elenir; birincil pencere (2015–2025) evrenin dışında kalır | ~ | Evrende 2 düzey; birincil analiz spesifikasyon eğrisinde işaretlenemez |

**Önerim: A.**

#### Ç-2 · Makalenin yöntemi ve "log N" kompozisyon düzeyi

*(10.12.2026'da yeniden yazıldı. Önceki sürümün gerekçesi eksikti; aşağıda "Düzeltme" notu var.)*

**Önce iki parça ne demek**

**1. Makalenin yöntemi.** H1'in yöntem çatalının üçüncü düzeyi bu (rehberde Yol D).
- **Birimi farklı.** Diğer iki yöntem her ülke–yıl hücresinin direnç düzeyiyle çalışır. Makalenin yöntemi ise **değişim çiftiyle** çalışır: aynı serinin h yıl arayla iki ölçümü arasındaki fark, d = p₁ − p₀ (h = 1–6 yıl; Rehber 02, s. 28).
- **Neyi modellediği farklı.** Direncin düzeyini ya da eğilimini değil, **değişimlerin ne kadar büyük olduğunu** modeller. Formülü (Rehber 02, s. 29 ve 36):

  **Var(d) = s + c · h · (p₀q₀)^β**

  | Parça | Anlamı |
  |---|---|
  | **s** | Az izolat saymaktan gelen oynama (binom örnekleme hatası). İzolat sayısı N'den hesaplanır, kestirilmez |
  | **c · h · (p₀q₀)^β** | Gerçek değişimden gelen pay. Aradaki yıl sayısı h ile büyür; başlangıç düzeyine p₀ bağlıdır (q₀ = 1 − p₀). c patojene özgü ölçek sabiti, β eğrinin biçimi |

- **H1'i nasıl sınar.** Bu parametreler etkilenen ve etkilenmeyen çiftlerde, geçişten önce ve sonra ayrı ayrı kestirilir. Farkların farkı bootstrap ile alınır (Rehber 02, s. 39).
- **En önemli özelliği.** Bu bir **moment modeli**: yanında başka değişken taşıyan bir regresyon denklemi yok.

**2. "log N" düzeyi.** Kompozisyon çatalının ikinci düzeyi.
- Bir ülkede ağa yeni laboratuvarlar katılınca izolat sayısı N sıçrar. Yeni laboratuvarların hastaları farklı olabilir; bu durumda direnç oranı, direnç gerçekten değiştiği için değil, **kimin ölçüldüğü değiştiği için** oynar. Buna kompozisyon değişimi denir.
- Diğer yöntemlerde bunun kontrolü kolaydır: regresyona log N bir kovaryat olarak eklenir. Etki küçülürse sebep kapsam artışıdır (Rehber 02, s. 19, "Testler" 2; C9, s. 42).

**Sorun.**
- Makalenin yönteminde regresyon denklemi olmadığı için **log N'in eklenecek bir yeri yok**.
- Eklemek için modeli değiştirmek gerekir. O zaman ortaya çıkan, artık makalenin yöntemi olmaz.
- Rehber bu yol için kompozisyonu başka bir yoldan kontrol ediyor. C9'un Yol D satırına göre kapsama ve N sabiti, metaveri olayı olan ve olmayan hücrelerde ayrı hesaplanır ve aradaki fark kompozisyonun payı olarak raporlanır (Rehber 02, s. 43).
- Bu, çatalın "olaylı ülke–yıllar dışarıda" düzeyine karşılık geliyor. Yani makalenin yönteminde kompozisyon zaten rehberin öngördüğü biçimde kontrol ediliyor; log N düzeyi gerekmiyor.

**Düzeltme.** Önceki sürümde gerekçe olarak "izolat sayısı zaten s teriminde" yazmıştım. Bu gerekçe eksikti. s yalnız sayım azlığından gelen oynamayı taşır; **kimin ölçüldüğünü**, yani kompozisyonu taşımaz. Asıl gerekçe yukarıdaki: modelde kovaryatın gireceği yer yok ve rehber bu yolda kompozisyonu olay ayrımıyla kontrol ediyor.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Makalenin yönteminde log N düzeyi **uyumsuz** sayılır. Kompozisyon çatalı bu yöntemde 2 düzeye iner: "yok" / "olaylı ülke–yıllar dışarıda" | ✓ C9 Yol D: kompozisyon olaylı ve olaysız hücreler ayrılarak kontrol edilir. ✓ C12 ve C14: tanımsız birleşim evrene girmez. ~ C9'un "bütün yollarda log N" şartı (s. 42) makalenin yönteminin içinde sağlanmaz; yalnız çalışmanın genelinde (diğer iki yöntemde) sağlanır | Veriye bağlı değil, yöntem sorusu | Makalenin yöntemi 2 × 3 = 6 birleşim; H1 toplam 42. Kompozisyon çatalı H1'in üç yönteminde dengesiz olur (3, 3, 2 düzey) |
| **B** | log N'in Yol D'deki karşılığı kurulur. Tanım olay listesindeki **O7**'den alınır (4.14A): ülke × patojen toplam N'i önceki yıla göre iki katına ya da yarısına iniyorsa o yıl "N sıçraması"dır. Bir değişim çiftinin (t₀, t₁] aralığında N sıçraması varsa çift "sıçrayan" sayılır. N sabiti ve β, sıçrayan ve sıçramayan çiftlerde ayrı kestirilir | ✓ C9 Yol D'nin mantığı: ayrı kestir, farkı kompozisyonun payı say. ✓ K12'deki "N sıçraması kuklası". ✓ Yeni eşik yok, kararlaştırılmış O7 tanımı kullanılır. ✓ C9'un "bütün yollarda log N" şartı makalenin yönteminin içinde de sağlanır | ✓ "Olaylı ülke–yıllar dışarıda" düzeyiyle örtüşmesi sınırlı. O7 o düzeyde yalnız **yedek**: 2005–2014 ve metaverisi bilinmeyen hücreler için kullanılır (`notlar/24`, O7 ve V1). H1'in 2015–2025 penceresinde metaverisi bilinen hücrelerde N sıçraması olay sayılmaz; B o pencerede yeni bilgi getirir. Gerçek örtüşme oranı bilinmiyor: O7 doğrulama ülkelerinin N'ine dokunduğu için kilitten sonra hesaplanır | 9 birleşim; H1 toplam 45; evren toplamı 179. Kompozisyon çatalı H1'in üç yönteminde de 3 düzeyli; çatal başına varyans payı dengeli hesaplanır. Bedeli: parametreler daha çok alt kümede (etkilenen / etkilenmeyen × önce / sonra × sıçrayan / sıçramayan) kestirilir; bazı alt kümeler az çiftle kalabilir. Bunun için bir alt sınır kuralı gerekir (aşağıda) |
| **C** | log N, değişimlerin karesine (d²) ek bir regresyon terimi olarak konur | ✗ Makalenin modeli değiştirilmiş olur; bu düzey artık "makalenin yöntemi" değil. C14: eşdeğer olmayan seçenek | Veriye bağlı değil | 9 birleşim; H1 toplam 45; makalenin yöntemiyle karşılaştırma bulanıklaşır |

**Düzeltme (10.12.2026, ikinci).** Bu tablonun bir önceki sürümünde B için "laboratuvar sayısı sıçramalarıyla büyük ölçüde örtüşür; iki düzey birbirini tekrarlayabilir" yazmıştım. Bu veriyle kontrol edilmemiş bir varsayımdı ve dayanağı da yanlıştı:
- İzolat sayısı laboratuvar sayısı değişmeden de sıçrayabilir (ör. test yoğunluğu artınca). Laboratuvar sayısı da izolat sayısı sıçramadan değişebilir.
- Olay listesinde N sıçraması (O7) zaten var, ama yalnız yedek olarak kullanılıyor.

Ayrıca B için önerdiğim 1,5 eşiği gereksiz bir yeni seçimdi; B artık O7'nin kararlaştırılmış tanımını kullanıyor. Bu iki düzeltmeyle A'nın B'ye karşı üstünlüğü kalmadı. Önerim bu yüzden değişti.

**Önerim: B** (önceki öneri A idi).
- Rehberin iki ayrı yerine dayanıyor (C9 Yol D ve K12). C9'un "bütün yollarda log N" şartını makalenin yönteminde de sağlıyor.
- Yeni bir eşik getirmiyor; O7 tanımı kararlaştırılmıştı.
- Kompozisyon çatalını H1'in üç yönteminde dengeli tutuyor. "Sonuç kompozisyon kontrolüne bağlı mı" sorusu böylece yöntemden bağımsız okunabiliyor.
- Bedeli az çiftle kalan alt kümeler. Bunun için şu ek kural gerekir: **bir alt kümede 30'dan az değişim çifti varsa o birleşim "kestirilemedi" diye raporlanır ve sağlamlık oranlarının paydasından çıkar.** 30 benim önerim, rehberde yok. Çalışmanın küçük N çatalındaki "N ≥ 30" eşiğiyle aynı büyüklükte seçildi.

#### Ç-3 · "Uç ülke–yıllar"ın tanımı

*(10.12.2026'da yeniden yazıldı. Önceki üç seçeneğin eşikleri rehbere dayanmıyordu; seçenekler Rehber 01'in aykırı değer ve etkili gözlem yöntemlerinden kuruldu.)*

**Terimler**

| Terim | Anlamı |
|---|---|
| **z** | Temel modelin bir adım ileri tahmin hatası, kendi standart sapmasına bölünmüş (Ö-4A; ön kayıt 5.2). Model doğruyken E[z²] = 1. Regresyondaki "studentize artık"ın bu modeldeki karşılığı |
| **Hücre** | Bir ülke, bir grup (patojen–ilaç), bir yıl. Bir ülke–yılda en çok 26 hücre var (26 ATLAS grubu; ön kayıt 3.2). *Düzeltme: önceki sürümde 24 yazıyordu* |
| **Ülke–yıl** | Bir ülkenin bir yıldaki bütün hücreleri. Çatal bu birimi dışarıda bırakır |
| **MAD** | Medyan mutlak sapma: değerlerin medyandan uzaklıklarının medyanı. Uç değerlerden etkilenmeyen bir yayılım ölçüsü |
| **Değiştirilmiş z (M)** | M = 0,6745 · (z − medyan) / MAD. Ortalama ve standart sapma yerine medyan ve MAD ile hesaplanan, z'nin dayanıklı hâli |
| **DFBETAS** | Bir gözlem (burada bir ülke–yıl) çıkarılınca ilgilenilen katsayının kendi standart hatası cinsinden ne kadar değiştiği |

**Sorun**
- Çatalın düzeyi "uç ülke–yıllar hariç", ama "uç" hiçbir yerde tanımlanmadı.
- Çatal rehberin çatal listesinde yok (Rehber 02, s. 48–49). 5. adımda (Karar 6A) betimsel bulgudan eklendi: en büyük 50 değişimin 40'ı beş ülkede (`D7`) ve üç göstergede kalın kuyruk vardı (ortalama / medyan z² 4,2–4,8, beklenen 2,2; `D5a`). Bu yüzden ölçütü Rehber 01'den kurmak gerekiyor.
- **Rehber 01'in kuralı:** aykırı değer, veri giriş hatası değilse silinmez; analiz onunla ve onsuz tekrarlanır ve karar raporda gerekçelendirilir (s. 6; s. 21). Çatal tam olarak bunu yapıyor: "kalın kuyruklu hata" düzeyi uçlarla, "uç ülke–yıllar hariç" düzeyi uçsuz. Açık kalan, "uç"un hangi ölçüt ve eşikle seçileceği.
- **Rehber 01'in ölçütleri:**
  - Tek değişken için z-skoru (\|z\| > 3) ve dayanıklı hâli, değiştirilmiş z (\|M\| > 3,5; çarpık veri için) (s. 5).
  - Regresyonda studentize artık (\|t\| > 3), Cook uzaklığı (D > 4/n) ve DFBETAS (\|DFBETAS\| > 2/√n) (s. 17–18).
- **İstatistiksel bir tuzak.** H_A'nın ve H1'in yanıtı z²'dir. "Uç"u doğrudan \|z\|'nin büyüklüğüyle seçmek, yanıtın büyük değerlerini kesmek demektir; buna **bağımlı değişkene göre seçim** denir.
  - Bozulma tam da z²'nin büyümesi olduğu için bu kesme sonucu sıfıra doğru iter. Etki kaybolursa, bunun nedeni uçların sonucu taşıması mı yoksa etkinin kendisinin kesilmesi mi, ayırt edilemez.
  - Bu yüzden iyi bir ölçüt iki durumu ayırmalı: bozulma **genel** mi (bütün ülkelerde z'ler biraz büyüyor), yoksa **birkaç ülke–yılda yoğunlaşmış** mı.
- H3'ün küresel testi bir GLMM'dir ve bu modelde "kalın kuyruklu hata" yoktur. H3'te düzeyler, hangi seçenek seçilirse seçilsin, **"uçlar dahil / uç ülke–yıllar hariç"** diye adlandırılır.
- Seçeneklerin hiçbiri birleşim sayısını değiştirmez. Hepsinde kural önceden yazılır; kaç ülke–yılın çıktığı ancak z hesaplanınca belli olur ve raporlanır.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Dayanıklı ölçekle uç (değiştirilmiş z).** Her patojen–grup içinde, o hipotezin örneklemindeki z'ler medyan ve MAD ile yeniden ölçeklenir: M = 0,6745 · (z − medyan) / MAD. Hücrenin \|M\| > 3,5 olması "aşırı" demektir. Bir ülke–yılda **en az 2** aşırı hücre varsa ülke–yıl "uç" sayılır ve bütün serileriyle dışarıda kalır | ✓ Rehber 01, s. 5: değiştirilmiş z "z-skorunun dayanıklı hâli", çarpık veri için, eşik 3,5. ✓ s. 6: onunla ve onsuz tekrarla | ✓ z² dağılımı bazı göstergelerde kalın kuyruklu ve çarpık (`D5a`): rehberin bu veri türü için önerdiği ölçüt bu. ✓ Uçlar ülkelerde toplanıyor (`D7`): ülke–yıl birimi bu deseni hedefler | **Bağımlı değişken tuzağını büyük ölçüde önler.** Bozulma genelse bütün z'ler büyür, MAD da büyür; az ülke–yıl uç sayılır, genel bozulma kalır. Bozulma birkaç ülke–yıldaysa MAD küçük kalır; o ülke–yıllar çıkar ve sonucun onlara bağlı olup olmadığı görülür. İki hücre şartı tek bir rastlantısal hücreyi ülke–yıl ucu saymaz. Bedeli: "en az 2 hücre" rehberde yok, bir seçim |
| **B** | **Model tabanlı yoğunlaşma testi.** Hücrenin \|z\| > 3 olması "aşırı" demektir. Her hücre için bunun beklenen olasılığı modelin kendi tahmin dağılımından (aynı parçacık çekilişleri; kalın kuyruk dahil) hesaplanır. Bir ülke–yılda gözlenen aşırı hücre sayısı, beklenen sayıyla Poisson-binom üst kuyruk testiyle karşılaştırılır. Ülke–yıllar arasında BY düzeltmesiyle q < 0,05 ise ülke–yıl "uç" sayılır | ✓ Rehber 01, s. 5 ve 17: \|z\| > 3 ve \|t\| > 3 eşiği. ✓ Rehber 01'deki Grubbs ve Rosner gibi "aykırı değer var mı" diye sınayan bir test. ✓ BY, projenin keşifsel düzey düzeltmesi | ✓ Ülke düzeyindeki yoğunlaşmayı (`D7`) doğrudan sınar. ✓ Beklenen oran modelin kalın kuyruğunu içerir; tek tük büyük z rastlantı sayılır | En sıkı istatistiksel tanım: "bu ülke–yılda modelin beklediğinden anlamlı ölçüde fazla uç var". Bedeli: tuzak sürer. Model test döneminde genel olarak bozulmuşsa çok sayıda ülke–yıl "uç" çıkar ve genel bozulma da kesilir. Hesabı A'dan ağır |
| **C** | **Etki ölçüsü (DFBETAS).** Her hipotezin ana katsayısı (H_A'da β_T, H1'de Δ, H2'de yoğunluk × dönem, H3'te eğim varyansı) için ülke–yıllar birer birer çıkarılır. \|DFBETAS\| > 2/√G (G: ülke–yıl sayısı) olan ülke–yıllar "uç" sayılır | ✓ Rehber 01, s. 18: DFBETAS "hangi katsayıyı etkilediğini gösterir", eşik 2/√n. ~ Rehber bunu tek gözlem için verir; ülke–yıl kümesine uyarlama bizim | ~ Beş ülkedeki yoğunlaşma (`D7`) ülke düzeyinde zaten jackknife ile sınanıyor (ön kayıt Bölüm 10, madde 5) | "Sonuç birkaç ülke–yıla mı bağlı" sorusunu doğrudan yanıtlar. Bedeli: tanımı gereği etkiyi taşıyan ülke–yılları çıkarır ve her zaman sıfıra doğru iter. Her hipotezde ve her birleşimde farklı bir küme çıkar; evrendeki birleşimler aynı veriyi kullanmaz. H3'ün GLMM'inde G kez yeniden kestirim gerekir |
| **D** | **Önceki öneri.** Bir ülke–yılda en az 2 hücrede \|z\| ≥ 4 | ~ Rehberin eşiği 3 (z) ve 3,5 (M); 4 rehberde yok | ✓ Ülke–yıl birimi `D7`'yi hedefler | Basit. Bedeli: tuzak sürer ve eşik gerekçesiz |

**Önerim: A.**
- Rehber 01'in çarpık ve kalın kuyruklu veri için önerdiği ölçüt bu, eşiği de rehberin.
- Bozulmanın genel mi, yoksa birkaç ülke–yılda mı yoğunlaşmış olduğunu ayırabilen tek seçenek bu. B ve D genel bozulmayı da kesebilir, C ise her zaman etkiyi taşıyanları keser.
- "Sonuç tek bir ülkeye mi bağlı" sorusu zaten jackknife ile ayrıca sınanıyor (ön kayıt Bölüm 10). C'nin sorusunun ülke düzeyindeki karşılığı orada var.
- B'yi tamamlayıcı bir betimleme olarak raporlamak mümkün: hangi ülke–yıllarda modelin beklediğinden fazla uç var. Bu çatalın düzeyi olmaz; istersen ayrıca karar verirsin.

---

## 4. Önerilerin hepsi seçilirse geçerli birleşimler

| Hipotez | Geçerli birleşim | Hesap |
|---|---|---|
| Bozulma | **54** | Uyumsuz birleşim yok. "Test başlangıcı" düzeyleri: 2017 (T = 2017 tek Chow testi, taban 2015–2016) / 2019 ve 2020 (birincil, Holm) / 2020–2021 hariç (T = 2019, COVID yılları dışarıda) |
| H1 | **45** | Farkların farkı 2 × 3 × 3 = 18 · karma model etkileşimi 2 × 3 × 3 = 18 · makalenin modeli 1 × 3 × 3 = 9 (Ç-1A, Ç-2B, 3.1). Ç-2'de A seçilirse makalenin modeli 6, H1 42, toplam 176 |
| H2 | **24** | Uyumsuz birleşim yok |
| H3 | **54** | Uyumsuz birleşim yok (düzeyler "uçlar dahil / uç ülke–yıllar hariç" diye adlandırılır; Ç-3'ün hiçbir seçeneği sayıyı değiştirmez) |
| GLASS | **2** | |
| **Toplam** | **179** | (elemeden önce 188) |

**"Sağlam" kuralı** (Paket 5, 5.4A) her hipotezde kendi geçerli birleşimleri üzerinden işler: ≥ %90'ında aynı yön ve ≥ %50'sinde anlamlı. Örneğin H1'de 45 birleşimin en az 41'inde aynı yön ve en az 23'ünde anlamlılık ("kestirilemedi" birleşimler paydadan çıkar).

**Evrende hangi kestirici:** hızlı kestiriciler (karma model, sabit etkili panel). z² yanıtı temel modelden bir kez hesaplanır ve evrenin her birleşiminde aynı z'ler kullanılır. Bayesçi model yeniden çalıştırılmaz (rehber: "ağır modeller çatal değil").

---

## 5. Karar formu

### Ç-1 · H1'in "test başlangıcı" çatalı
Önerim: **A** (pencere: 2015–2025 / 2017–2025 / 2020–2021 hariç)
- [x] A
- [ ] B

### Ç-2 · Makalenin yöntemi × log N
Önerim: **B** (O7 tanımıyla N sıçrayan ve sıçramayan çiftlerde ayrı kestirim; alt kümede < 30 çift → "kestirilemedi"). Önceki öneri A idi; gerekçe Ç-2'deki ikinci düzeltmede
- [ ] A · uyumsuz sayılır
- [x] B · N sıçrayan ve sıçramayan çiftlerde ayrı kestirim
- [ ] C · log N, d²'ye regresyon terimi

### Ç-3 · "Uç ülke–yıllar"ın tanımı
Önerim: **A** (değiştirilmiş z, \|M\| > 3,5, ülke–yılda en az 2 hücre)
- [x] A · değiştirilmiş z (medyan / MAD)
- [ ] B · model tabanlı yoğunlaşma testi (\|z\| > 3, Poisson-binom, BY)
- [ ] C · etki ölçüsü (DFBETAS)
- [ ] D · en az 2 hücrede \|z\| ≥ 4

Kararlardan sonra ön kayıt taslağının Ek D'si ve Bölüm 12'nin çatal tablosu bu belgeye göre doldurulur.

---

## 6. Verilen kararlar (10.12.2026)

Kullanıcı açıkça seçti: **Ç-1 A, Ç-2 B, Ç-3 A** ("Evet, kaydet").

- **Ç-1 A.** H1'de çatalın adı "pencere"; düzeyleri 2015–2025 (birincil) / 2017–2025 / 2020–2021 hariç. "2019 başlangıç" H1'de uyumsuz.
- **Ç-2 B.** Makalenin yönteminde log N düzeyinin karşılığı:
  - N sabiti ve β, O7 tanımıyla (ülke × patojen toplam N'i önceki yıla göre iki katı ya da yarısı) sıçrayan ve sıçramayan değişim çiftlerinde ayrı kestirilir. Çiftin (t₀, t₁] aralığında sıçrama varsa çift "sıçrayan" sayılır.
  - Bir alt kümede 30'dan az değişim çifti varsa o birleşim "kestirilemedi" diye raporlanır ve sağlamlık oranlarının paydasından çıkar.
  - O7 bu amaçla kilitten sonra bütün yıllar için hesaplanır.
- **Ç-3 A.** "Uç ülke–yıl":
  - Her patojen–grup içinde, o hipotezin örneklemindeki z'lerle M = 0,6745 · (z − medyan) / MAD hesaplanır.
  - Bir ülke–yılda \|M\| > 3,5 olan en az 2 hücre varsa ülke–yıl "uç" sayılır ve bütün serileriyle dışarıda kalır.
  - H3'te düzeyler "uçlar dahil / uç ülke–yıllar hariç" diye adlandırılır.

**Sonuç:** geçerli birleşim sayısı 179 (bozulma 54, H1 45, H2 24, H3 54, GLASS 2). Ön kayıt taslağı 0.7'de Bölüm 12 ve Ek D'ye işlendi.
