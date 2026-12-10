# 6. adım · Karar paketi 4: hipotezler (H1, H2, H3, kompozisyon)

*Karar belgesi · 10.12.2026 · Bu belgede hiçbir test ya da analiz yapılmadı.*

Okunanlar:
- 6a'nın belgelerden çıkarılmış dış listeleri (`data/external/turetilmis/01*`, `02`, `03`, `04b`). Bunlar direnç verisi değildir.
- Ülke bölmesi (`output/03_bolme/k1_bolme.csv`).
- 4. adımın betimsel çıktılarının adları.

Direnç verisine bakılmadı. Tek hesap, Δ için tek satırlık bir normal dağılım dönüşümüdür (Karar 4.5).

Bu belge 6. adımın dördüncü paketini kapatır: üç birincil hipotezin ve zorunlu rakip açıklamanın (kompozisyon) karar kuralları. 6. adımın süreç kararlarına göre (`notlar/13`, Bölüm 9):
- Rehber varsayılanı ya da önceki kararlar yeterli olan maddeler toplu kabul edilir (Bölüm 3).
- Geri kalan 15 madde tek tek, seçenek–sonuç tablolarıyla sorulur (Bölüm 4–7).
- Sonda karar formu var (Bölüm 8).

Paket 5 (benzetim, çoklu evrenin "sağlam" kuralı, GLASS tekrarı) ayrı belgede gelecek.

---

## 1. Atıf yapılan belgeler

| Kısa ad | Dosya | Bu belgeyle ilgili kısmı |
|---|---|---|
| **Rehber 02** (ana belge) | `rehberler/02-ANA-deney-kurgusu-rehberi.pdf` | Hipotez 1 (s. 13–15): gruplar, K8, model, üç yanıt, kontroller, karar kuralı. Hipotez 2 (s. 15–17): öngörüler, dört katlı tasarım, K9, K10, H1–H2 ayrımı, karar kuralı. Hipotez 3 (s. 17–18): küresel ve tek tek soru, K11, işaretleme, üç eleme, sonuç sınıfları. H_D (s. 18–19): olay tablosu, beş test, K12, karar kuralı. Çoklu test ve sonuç deseni tablosu (s. 21–22). Karar özeti (s. 22–23). Ek B (s. 25–27): çıkarım yöntemleri |
| **Rehber 01** (ana belge) | `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` | B10 (s. 31–37): kırılma, farkların farkı, plasebo. Eşdeğerlik (TOST). B22: ampirik Bayes. B27: ön kayıt |
| **Kurgu belgesi** | `DENEY-KURGUSU.md` | Bölüm 8.2–8.5 (hipotez taslakları), Bölüm 7 (K4, K9, K11 açık), Bölüm 11 (çatallar) |
| **Önceki kararlar** | `notlar/12` (5. adım), `notlar/14` (Paket 1–3), `notlar/16` (dış liste kuralları L1–L6 ve netleştirmeleri), `notlar/19` (denetim kararları) | Bu belgedeki seçenekler bu kararların üstüne kurulur |
| **Dış listeler** | `data/external/turetilmis/` | `01_standart_etkilenen_gruplar.csv` (grup düzeyi), `01_standart_etkilenen_gruplar_yillik.csv` (grup × yıl), `02_eucast_gecis_yillari.csv`, `03_hastane_baglantisi_sinifi.csv`, `04b_covid_yuku_ecdc_icu.csv` |

İşaretler: ✓ uygun, ~ kısmen ya da rehbere ek, ✗ uygun değil.

---

## 2. Önce terimler

| Terim | Anlamı |
|---|---|
| **z ve z²** | Temel modelin bir adım ileri tahmin hatasının standartlaştırılmışı: z = (gözlenen − tahmin) / tahminin standart hatası. Model doğruysa z²'nin ortalaması 1'dir. H1 ve H2 "model bozuldu mu?" sorusunu z² ile sorar |
| **Farkların farkı (DiD)** | Etkilenen grupların önce–sonra farkından etkilenmeyenlerinkini çıkarmak. Ortak yıl etkileri böylece düşer |
| **Olay çalışması** | Farkların farkının yıl yıl biçimi. Geçişten k yıl önce ve sonrası için ayrı katsayılar (δ_k) kestirilir. Geçişten önceki katsayılara **öncül katsayı** denir; bunlar sıfıra yakınsa "ön trend yok" denir |
| **Kohort** | Aynı yıl müdahale alan gruplar. Burada iki kohort var: 2019 (EUCAST v9.0) ve 2020 (EARS-Net aminoglikozit tanımı ve EUCAST v10.0) |
| **Callaway–Sant'Anna, Sun–Abraham** | Kohortların farklı yıllarda müdahale aldığı durumda yansız çalışan iki farkların farkı kestiricisi. Rehber ikisini de kabul eder. Sun–Abraham regresyon biçimindedir; ek sabit etkiler ve zamanla değişen kovaryatlar alabilir |
| **Hiç değişmeyen / henüz değişmemiş kontrol** | Farkların farkında kontrol grubunu kurmanın iki yolu. İlki: çalışma boyunca hiç müdahale almayan gruplar. İkincisi: bir grup, kendi müdahale yılına kadar kontrol olarak kullanılır |
| **Sansür** | Bir grubun belli bir yıldan sonra analizden çıkarılması (ör. ikinci bir standart değişikliği geldiği için) |
| **TOST, eşdeğerlik sınırı Δ** | İki tek yönlü test. "Fark ±Δ içinde" iddiasını sınar. %90 güven aralığının tamamı ±Δ içindeyse eşdeğerlik %5 düzeyinde gösterilmiş olur. Anlamsız bir fark testi eşdeğerlik göstermez |
| **Kesişim-birleşim ilkesi** | Bir karar kuralı birkaç koşulun **hepsini** istiyorsa her koşul aynı α ile sınanır ve ek düzeltme gerekmez; birleşik kuralın I. tip hatası α'yı aşmaz |
| **Plasebo** | Etkinin olmaması gereken yerde aranması: sahte geçiş yılları (2014, 2015) ya da sahte müdahale verilen kontrol grupları |
| **Dengeli panel** | Yalnız analiz penceresinin her yılında verisi olan ülke × serilerle yapılan tekrar. Ülke ya da laboratuvar girip çıkmasının etkisini ayırır |
| **EUCAST sürümleri** | Avrupa'nın kırılma noktası tabloları; yılda bir sürüm: v7.0 = 2017, v9.0 = 2019, v10.0 = 2020, v12.0 = 2022, v13.0 = 2023, v15.0 = 2025 |
| **Kırılma noktası (MIC)** | Bir izolatın "dirençli" sayılacağı en düşük ilaç derişimi. Değişirse aynı bakteri farklı sınıflanır: H1'in mekanizması |
| **Etkilenen / kısmen etkilenen / etkilenmeyen** | Liste 1'in sınıfları (L1 kuralı). Etkilenen: genel MIC kırılma noktası, I aralığı ya da EARS-Net grup tanımı değişti. Kısmen: yalnız disk zonu, ATU, yorum ya da endikasyon satırı değişti. Etkilenmeyen: hiçbiri |
| **ATU** | EUCAST v9.0'la gelen "teknik belirsizlik alanı" notu. Kırılma noktasını değiştirmez; L1 kuralında "kısmen" |
| **CLSI → EUCAST geçişi** | Bir ülkenin laboratuvarlarının Amerikan (CLSI) standardından Avrupa (EUCAST) standardına geçmesi. Liste 2'de EUCAST kullanan laboratuvar payıyla izlenir |
| **2019 bileşim olayı** | 2019 verisinden başlayarak EARS-Net yalnız EUCAST ya da EUCAST uyumlu laboratuvarları kabul ediyor. 2019'da payı %100'e çıkan ülkelerde ya laboratuvarlar geçti ya da EUCAST kullanmayanlar veriden düştü. İkisi de "raporlayan küme" değişikliğidir |
| **Olay listesi** | Kompozisyon kontrolünde (H_D) "olaylı" sayılan ülke–yıllar. Olay kuklası ve "olaylı ülke–yıllar dışarıda" çatalı bu listeyle çalışır |
| **Yoğunluk × dönem** | H2'nin birincil testi. Ülkenin COVID yükü (aşırı ölüm yüzdesi) 2020–2021 dönemiyle çarpılır. Katsayı, COVID yükü yüksek ülkelerde z²'nin ne kadar daha çok arttığını verir (doz-yanıt) |
| **Nabız / basamak** | Nabız: geçici artış, sonra geri dönüş (COVID'in öngörüsü). Basamak: kalıcı kayma (standart değişikliğinin öngörüsü) |
| **Rastgele eğim varyansı, LRT, χ² karışımı** | H3'ün küresel testi. Her ülke × seriye kendi test dönemi eğimi verilir; bu eğimlerin varyansı sıfır mı diye olabilirlik oranı testiyle (LRT) bakılır. Varyans sıfırdan küçük olamadığı için p-değeri χ² dağılımlarının karışımından hesaplanır |
| **Ampirik Bayes büzme** | Her serinin sapmasının, küçük N'li serilerde ortalamaya doğru çekilmesi. Rastgele uç değerlerin "ayrışma" sanılmasını önler |
| **Laney p′** | Aşırı yayılıma göre genişletilmiş kontrol sınırları. Klasik p grafiği büyük N'de hemen her noktayı işaretler |
| **BY** | Benjamini–Yekutieli: bağımlı testlerde yanlış keşif oranını denetleyen düzeltme |
| **Doz tablosu işareti** | EUCAST Changes sayfasının ayrı "Dosages" satırındaki değişiklikler. Karar 1A (`notlar/19`) ile sınıfı değiştirmiyor; yalnız ayrı bir işaret olarak listelendi |

---

## 3. Toplu kabul edilen varsayılanlar

Bu maddelerde rehberin varsayılanı ya da önceki bir karar yeterli. Ön kayıt metnine aynen yazılacaklar. Birini değiştirmek istersen formda belirt.

| # | Madde | Kabul edilen | Dayanak |
|---|---|---|---|
| T1 | **K4 · Eşdeğerlik sınırı (logit düzey)** | Logit ölçeğinde Δ = ±0,1. Logit düzey yanıtlarının ön trend TOST'unda kullanılır. z² için sınır ayrı: Karar 4.5 | Rehber, Karar özeti |
| T2 | **K9 · COVID dönemi** | 2020–2021 birincil; 2022 olay çalışmasında ayrı katsayı. 2020–2022, H2'nin çoklu evren çatalı | Rehber; `notlar/12` Karar 6 |
| T3 | **K11 · Ayrışma tanımı** | Eğim ayrışması (b): küresel testte birincil. Kırılma ayrışması (c): tek tek işaretlemede birincil; çatalda. Düzey (a): betimsel. Varyans (d): ikincil | Rehber, s. 17 |
| T4 | **Hipotezlerin yönü ve α** | H1: δ > 0, tek yönlü. H2: katsayı > 0, tek yönlü. H3: rastgele eğim varyansı > 0, LRT. Üçü birincil aile: Holm, aile boyu α = 0,05. H_A (bozulma) ön koşul, sabit sıra (Paket 3) | Rehber, s. 21 |
| T5 | **Kesişim-birleşim ilkesi** | Bir hipotezin karar kuralındaki her koşul aynı düzeyde (o hipotezin Holm düzeyi) sınanır; ek düzeltme yapılmaz | Rehber 01; rehberin karar kuralları "ve" ile bağlı |
| T6 | **Çıkarım** | Farkların farkında ülke kümeli CR2 + Satterthwaite birincil; wild cluster bootstrap duyarlılık. İki yöntemin uyumu raporda ayrı satır | Rehber, Ek B (kurgu belgesindeki "iki ifade" sorusunu Ek B'nin tablosu çözer) |
| T7 | **H1'in yanıtları** | z² birincil. logit(R/N) ve I payı (multinom) ikincil (Benjamini–Hochberg) | Rehber, s. 14 |
| T8 | **H1'in kısmen etkilenen grubu** | Ayrı bir grup; kendi δ'sı ikincil (BH) | Rehber, s. 13 |
| T9 | **H2'nin dört katı** | Ortak nabız, patojen sınıfı × dönem, yoğunluk × dönem, olay çalışması (2017–2025). Birincil: yoğunluk × dönem; diğerleri ikincil (BH) | Rehber, s. 16 |
| T10 | **H2'nin yoğunluk değişkeni** | Ülkenin o yılki Eurostat aşırı ölüm yüzdesi (Liste 4a; 2020 ve 2021 ayrı; 2022 ayrı katsayı; diğer yıllarda 0). Katsayı "10 puan aşırı ölüm başına z² artışı" olarak raporlanır. log N, Paket 1 gereği birincil modelde kovaryattır. log N'siz model ayrıca raporlanır | L5A; Paket 1 |
| T11 | **H3'ün tek tek soruları** | Keşifsel; BY; dört sonuç sınıfı (epidemiyolojik aday, kompozisyon adayı, tanım adayı, geçici). En güçlü birkaç aday için sentetik kontrol isteğe bağlı, keşifsel | Rehber, s. 18 |
| T12 | **H_D'nin beş testi ve karar kuralı** | Dengeli panel; log N; metaveri kovaryatları; olay kuklası ve olaylı ülke–yıllar dışarıda; bir ülke dışarıda (jackknife). Kural: H1, H2 ya da H3'ün etkisinin güven aralığı dengeli panelde **ve** kompozisyon kovaryatları eklenince de sıfırı dışlamalı; yoksa "kompozisyon değişimiyle karışık". **Dengeli panel:** hipotezin kestirim penceresinin her yılında N ≥ 1 olan ülke × seriler. **Kompozisyon kovaryatları:** log N, log laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı ve olay kuklası (olay listesi: Karar 4.12–4.14) | Rehber, s. 19; Paket 1 |
| T13 | **Sonuç deseni → rapor ifadesi** | Rehberin tablosu aynen (s. 21–22). Örneğin "eşdeğerlik testi sınırı aşamıyor" → "etki yok" değil, "sonuç belirsiz" | Rehber |

---

## 4. H1 · Standart değişikliği

### Bu bölümün arka planı: dış liste ne gösterdi?

Liste 1'in yıllık tablosu, grup düzeyindeki birincil sınıfın (L2A) göremediği iki şey gösterdi:

1. **Sonraki sürümler kontrol grubunu kirletiyor.** L2A'da "etkilenmeyen" olan 13 grubun 5'inde test döneminde sonraki bir EUCAST sürümüyle genel MIC değişikliği var:
   - *P. aeruginosa* seftazidim: 2020;
   - *P. aeruginosa* florokinolon: 2017, 2020, 2022;
   - *S. pneumoniae* makrolid: 2023;
   - *E. faecalis* ve *E. faecium* aminopenisilin: 2025.
2. **2017'de (v7.0) dört florokinolon grubunda MIC değişikliği var:** *Acinetobacter*, *E. coli*, *K. pneumoniae*, *P. aeruginosa*. 2017 test döneminin ilk yılı ve 2019 kohortunun öncül yıllarından biri.

Ayrıca 2020 kohortunu oluşturan aminoglikozit grupları COVID'in ilk yılında müdahale alıyor. 2020'de bu gruplarda EARS-Net'in grup tanımı değişikliğine ek olarak EUCAST v10.0'da gentamisin ve tobramisin kırılma noktası değişikliği de var.

Kaynak: `01_standart_etkilenen_gruplar_yillik.csv`, `sinif_L1A` ve `degisiklik_ozeti` sütunları.

### Karar 4.1 · *Acinetobacter* H1'in birincilinde olsun mu?

**Durum.**
- 5. adımda (Karar 4A) *Acinetobacter*'in yeri belirlendi: temel modelde ve H2'de var; bozulma testinin ve H3'ün birincilinde yok. Gerekçe: serilerin eğitimde 1–3 yılı var (54 seri 2012'de başlıyor), kalıcı değişim varyansı kestirilemiyor.
- H1 hakkında o kararda hüküm yok.
- H1'in yanıtı z², yani tam o temel modelin tahmin hatası. L2A'daki 9 etkilenen grubun 3'ü *Acinetobacter*.

| | Ne yapılır | Rehbere göre | Dış listeye ya da betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | H1'in birincilinde **yok**, duyarlılıkta var | ~ Rehberde özel kural yok; Karar 4A'nın gerekçesiyle tutarlı | ✓ 1–3 eğitim yılıyla kurulan tahminlerin standart hatası güvenilmez. Genişleyen pencerede eğitim yılı arttıkça bu grubun z² ölçeği yıldan yıla değişebilir; bu da ön trendi ve δ'yı bozar | Birincilde müdahale 9 değil 6 grup: 2019'da üç karbapenem, 2020'de üç aminoglikozit (*E. coli*, *K. pneumoniae*, *P. aeruginosa*). Bozulma, H1 ve H3 aynı grup kümesiyle çalışır |
| **B** | H1'in birincilinde **var** | ✓ Rehberin genel yaklaşımı (her şey modelde) | ~ Yukarıdaki ölçek sorunu birincil sonuca girer | Müdahale 9 grup; güç daha yüksek. Bozulma testinde çıkarılan grup H1'de kalır: tutarsızlık gerekçelendirilmeli |

**Önerim: A.**

### Karar 4.2 · H1'in kontrol grubu: sonraki sürümlerde değişen gruplar

**Durum.** Yukarıdaki 1. madde. L2A kuralı "v10.0–v15.0 değişiklikleri ayrı olaylar, ikincil" diyor. Ama bu değişiklikleri yaşayan grupların birincil analizde **kontrol** olarak kalıp kalmayacağını söylemiyor. Kalırlarsa H1, etkilenen grupları kendi kırılma noktası da değişmiş gruplarla karşılaştırır ve δ sıfıra doğru çekilir.

| | Ne yapılır | Rehbere göre | Dış listeye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Hiç değişmeyen kontrol:** birincil kontrol, 2017–2025'te hiçbir yılı "etkilenen" olmayan 8 grup. Sonradan değişen 5 grup birincilin dışında kalır; L2A'nın ikincil analizinde kendi yıllarıyla müdahale grubu olarak kullanılır. **Duyarlılık:** B | ✓ Rehber: "Kontrol: değişiklik olmayan çiftler" | ✓ 8 grubun hiçbirinde 2017–2025'te genel MIC değişikliği yok (yalnız zon, ATU ya da yorum) | Temiz karşılaştırma. Kontrol 8 grup; 4'ü *Enterococcus*. Logit düzey yanıtında, iki vankomisin grubu (Karar 5A) çıkınca 6 |
| **B** | **Henüz değişmemiş kontrol:** 5 grup, ilk "etkilenen" yıllarının bir öncesine kadar kontrol, sonra sansür. *P. aeruginosa* florokinolon 2017'de değiştiği için hiç kontrol olamaz | ~ Kestiricilerin standart seçeneği; rehberde hüküm yok | ~ Kontrol kümesi yıldan yıla değişir | Daha çok veri; ama sonrası dönemde karşılaştırma kümesi daralır ve yıl yıl farklıdır |
| **C** | L2A aynen: 13 kontrol | ✗ Kontrol grubunda kırılma noktası değişikliği var | ✗ | δ sıfıra doğru yanlı; ikinci değişiklikler H1'in testini karıştırır |

**Önerim: A.**

**A seçilirse H1'in grupları** (4.1A ile birlikte):

| Rol | Gruplar | Analizde |
|---|---|---|
| Müdahale · 2019 kohortu (v9.0) | *E. coli*, *K. pneumoniae*, *P. aeruginosa* karbapenem | 2019'dan itibaren müdahale. *P. aeruginosa* karbapenemde 2020'de ikinci bir değişiklik var (v10.0, imipenem); müdahale grubunda kalır |
| Müdahale · 2020 kohortu (EARS-Net tanımı + v10.0) | *E. coli*, *K. pneumoniae*, *P. aeruginosa* aminoglikozit | 2020'den itibaren müdahale |
| Kontrol (8) | *E. faecalis* ve *E. faecium*: yüksek düzey gentamisin, vankomisin; *E. coli*: aminopenisilin, 3. kuşak sefalosporin; *K. pneumoniae* 3. kuşak sefalosporin; *S. aureus* MRSA | Bütün yıllar |
| Kısmen etkilenen (ikincil, T8) | *E. coli* ve *K. pneumoniae* florokinolon; *P. aeruginosa* piperasilin-tazobaktam; *S. pneumoniae* penisilin | Her grup, 2019 sonrasındaki ilk "etkilenen" yılında sansürlenir: piperasilin-tazobaktam 2020, penisilin 2025. Florokinolonların 2017 değişikliği: Karar 4.4 |
| Birincilin dışında; ikincil olay analizinde | *P. aeruginosa* seftazidim (2020) ve florokinolon (2017, 2020, 2022); *S. pneumoniae* makrolid (2023); *E. faecalis* ve *E. faecium* aminopenisilin (2025) | Kendi yıllarıyla, ikincil (BH) |
| Duyarlılıkta | *Acinetobacter* (3 grup) | Karar 4.1 |

*Okunuşu:* her satır bir grubun H1'deki rolünü verir. Birincil test yalnız ilk üç satırı kullanır: 6 müdahale ve 8 kontrol grubu, doğrulama grubunun 15 ülkesinde. Logit düzey yanıtında (ikincil) iki sıfır ağırlıklı karbapenem grubu ve iki vankomisin grubu çıkar (5. adım, Karar 5A); müdahale 4, kontrol 6 grup kalır.

### Karar 4.3 · 2020 kohortu COVID'le çakışıyor

**Durum.**
- Aminoglikozit grupları 2020'de müdahale alıyor: COVID'in ilk yılı.
- H2'nin öngörüsü, COVID etkisinin hastane kaynaklı patojenlerde daha büyük olması. Müdahale gruplarının 6'sından 5'i hastane kaynaklı (*E. coli* aminoglikozit toplum ağırlıklı). Kontrolün 8'inden 6'sı hastane kaynaklı (Liste 3, vaka-ağırlıklı sınıf).
- Rehberin modeli: y = ülke × grup etkisi + yıl etkisi + Σ δ_k · (geçişten k yıl sonra) · E_g + γ log n.
- Bu modelde bir ülkenin o yıla özgü şokları (COVID yükü, laboratuvar bileşimi, CLSI'den EUCAST'e geçiş) yalnız ortalamada denetlenir.
- 2019 geçişi bütün ülkelerde ortak olduğu için (L3A) müdahale ülkeye göre değil, gruba göre değişiyor. Bu, her ülke–yıla kendi sabit etkisini vermeye izin veriyor.

| | Ne yapılır | Rehbere göre | Dış listeye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Rehberin modeline **ülke × yıl sabit etkileri** ve **hastane sınıfı × 2020–2021** terimi eklenir. İki kohort da birincilde. Kestirici **Sun–Abraham** (bu sabit etkileri alabilir); Callaway–Sant'Anna (eklemesiz) duyarlılık. Kohort başına etkiler (2019 ve 2020 ayrı) ikincil | ~ Rehbere ek. Rehberin "standart ile COVID'i ayır" amacına (s. 13, 16) hizmet eder. Sun–Abraham rehberin iki kestiricisinden biri | ✓ Müdahale gruba göre değiştiği için ülke × yıl etkileri tanımlanabilir | Her ülke–yılın ortak şoku düşer: COVID yükü, ülke düzeyindeki bileşim ve geçiş olayları. Karşılaştırma aynı ülke–yılda etkilenen ve etkilenmeyen gruplar arasında yapılır. Kalan tehlike: COVID'in hastane patojenlerine farklı etkisi; bu ek terimle alınır |
| **B** | Rehberin modeli + COVID terimleri: ülkenin aşırı ölümü × 2020–2021 × hastane sınıfı. Kestirici Sun–Abraham | ✓ Rehberin modeline yalnız kovaryat eklenir | ~ | COVID'in ülke ve sınıf farkı kovaryatla alınır. Ülke düzeyindeki diğer şoklar ortalamada kalır |
| **C** | Rehberin modeli aynen; COVID terimi yok. Callaway–Sant'Anna ya da Sun–Abraham | ✓ Rehberin formülü | ✗ 2020 kohortunun etkisi COVID'in hastane patojenlerine farklı etkisiyle karışabilir | En sade; 2020 kohortu için H1–H2 ayrımı zayıf |

**Önerim: A.** A, rehberin modelini değiştirmiyor, üstüne ekliyor. Rehberin formülünden bir ayrılış olduğu için ön kayıtta gerekçesiyle yazılır.

### Karar 4.4 · 2017 florokinolon değişikliği (EUCAST v7.0)

**Durum.**
- 2017'de dört florokinolon grubunda MIC değişikliği var.
- 4.1A ve 4.2A seçilirse bunlardan *Acinetobacter* ve *P. aeruginosa* florokinolon zaten birincil dışında. Kalan *E. coli* ve *K. pneumoniae* florokinolon "kısmen etkilenen" (ikincil) grupta.
- 2017 iki yerde daha önemli:
  1. **Bozulma testinde** 2017 bir çatal (test başlangıcı). Rehberin zamanlama tablosu "bozulma 2017'de başlıyor → kompozisyon öncelikli açıklama" diyor. Ama 2017'de dört grupta bir standart değişikliği de var.
  2. **H1'de** 2017, 2019 kohortunun öncül yıllarından biri. Müdahale gruplarında (karbapenem, aminoglikozit) 2017'de değişiklik yok.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | (1) Kısmen etkilenen analizinde *E. coli* ve *K. pneumoniae* florokinolon için 2017'ye ayrı bir olay terimi konur. 2017 değişikliği böylece 2019'un "kısmen" etkisine karışmaz. (2) Bozulma testi 2017'yi gösterirse (2017 çatalında ya da sup-Wald'da): analiz dört florokinolon grubu çıkarılarak tekrarlanır. Bozulma kaybolursa "v7.0 standart değişikliğiyle uyumlu", sürerse zamanlama tablosunun okuması (kompozisyon) geçerli. Bu kural ön kayda yazılır | ~ Rehberin zamanlama tablosuna, dış listeden gelen bir ayrım eklenir | 2017 bozulması iki açıklama arasında önceden yazılı bir kuralla ayrılır |
| **B** | A + 2017 v7.0 florokinolon değişikliği ikinci bir doğal deney olarak ikincil H1 testi olur (BH) | ~ | Ek bir ikincil hipotez. Müdahale fiilen 2 grup (*E. coli*, *K. pneumoniae* florokinolon); gücü düşük |
| **C** | Hiçbir şey; 2017 yalnız "2015–2016 olay yok" doğrulamasında kullanılır (L2A) | ~ L2A aynen | 2017 bozulması çıkarsa standart ile kompozisyon ayrılamaz |

**Önerim: A.**

### Karar 4.5 · z² için eşdeğerlik sınırı (öncül katsayıların TOST'u)

**Durum.** Rehber H1'in karar kuralında "ön trendler eşdeğer" ister (TOST). K4'ün Δ = ±0,1 sınırı **logit düzey** içindir. H1'in birincil yanıtı z² ve z² için rehberde bir sınır yok.

**Türetme.** Rehberin "iyi model" kuralı %95 tahmin aralığının kapsamasını %93–97 içinde "eşdeğer" sayıyor. Gerçek z varyansı σ² ise kapsama, P(|Z| < 1,96/σ) olur.
- Kapsamanın %93 olması σ² = 1,17'ye karşılık gelir.
- Kapsamanın %97 olması σ² = 0,82'ye karşılık gelir.

Yani rehberin kendi kapsama bandı z² ölçeğinde yaklaşık [0,82; 1,17] aralığıdır. Hesap: `qnorm(.975)/qnorm(1-(1-k)/2)`'nin karesi, k = 0,93 ve 0,97 için; hiçbir veri kullanılmadı.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Δ_z² = ±0,17**: rehberin kapsama bandından türetilir, dar taraf alınır | ✓ Rehberin kendi eşdeğerlik sınırının z² karşılığı | "İyi model" kuralı ile ön trend kuralı aynı ölçütü kullanır. Sınır veriden bağımsız |
| **B** | **Δ_z² = ±0,25** (yuvarlak, daha gevşek) | ~ Dayanağı yok | Ön trend daha kolay "eşdeğer" çıkar; karar kuralı zayıflar |
| **C** | Sınır benzetimden, en küçük saptanabilir etkiye göre (Paket 5) | ~ Veriden bağımsız, ama sınırı güce göre seçmek mantığı ters çevirir | Sınır benzetimden sonra belli olur |

**Önerim: A.**

### Karar 4.6 · H1'in karar kuralının işlemsel tanımı

**Rehberin kuralı:** "H1 desteklenir, eğer z² yanıtında δ'nın alt güven sınırı sıfırın üstündeyse, ön trendler eşdeğerse, plasebolar boş çıkarsa ve sonuç dengeli panelde korunursa."

**Kuralın işlemsel tanımı.** Rehberin dört koşulu ve onlara eklenen kompozisyon koşulu (T12) aşağıdaki gibi işler. Seçenekler yalnız 2. koşulda ayrılıyor.

| Koşul | İşlemsel tanım |
|---|---|
| 1 · Etki | δ: Sun–Abraham'ın müdahale kohortları üzerinden ağırlıklı ortalama geçiş sonrası etkisi (2019 kohortu 2019–2025, 2020 kohortu 2020–2025), z² yanıtı, ülke kümeli CR2 + Satterthwaite. Tek yönlü, Holm düzeltmeli p < 0,05 |
| 2 · Ön trend | Öncül katsayılar k = −4, −3, −2; referans k = −1. 2019 kohortu için 2015–2017, 2020 kohortu için 2016–2018. Bu yılların z'leri gerçek ileri tahmin hatasıdır (iç doğrulama dilimi ve test). Sınır Δ_z² (Karar 4.5). Seçenekler aşağıda |
| 3 · Plasebo | (a) **Plasebo yıllar:** 2014 ve 2015 sahte geçiş yılı alınır; her birinde δ'nın %95 güven aralığı sıfırı içerir. (b) **Plasebo gruplar:** her kontrol grubu sırayla sahte müdahale alır (2019); 8 sahte δ'nın ortalamasının %95 güven aralığı sıfırı içerir. (c) Patojen blokları içinde permütasyon p-değeri raporlanır, karara girmez. **Sınırlılık:** 2014 plasebosu eğitim dönemi z'lerini de kullanır; bunlar eğitim verisiyle kestirilen parametrelerle hesaplanır |
| 4 · Dengeli panel | Koşul 1, dengeli panelde de sağlanır (aynı düzey) |
| 5 · Kompozisyon (T12) | Koşul 1, kompozisyon kovaryatları eklenince de sağlanır (aynı düzey) |

Bütün koşullar aynı düzeyde sınanır (T5).

**Ön trend koşulunun seçenekleri:**

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Her öncül katsayının %90 güven aralığı ±Δ_z² içinde | ✓ Rehber: TOST; "anlamsız bir ön trend testi paralel trendi kanıtlamaz" | En katı; her yıl ayrı ayrı eşdeğer olmalı. Güç benzetimde görülür |
| **B** | Öncül katsayıların ortalamasının %90 güven aralığı ±Δ_z² içinde | ✓ TOST | Daha güçlü; ama zıt yönlü iki öncül katsayı birbirini götürebilir |
| **C** | Öncül katsayıların birlikte anlamsız olması (F testi) | ✗ Rehber açıkça reddediyor | Önermiyorum |

**Önerim: A.** Benzetim A'nın gücünü yetersiz gösterirse bu bir sapma olur ve sana sorulur.

---

## 5. H2 · COVID

### Karar 4.7 · "2022 sonrasında geri dönüş" nasıl tanımlanır?

**Durum.**
- **Rehberin kuralı:** H2 desteklenir, eğer (1) yoğunluk × dönem katsayısının alt güven sınırı sıfırın üstündeyse, (2) olay çalışması 2022 sonrasında geri dönüş gösteriyorsa ve (3) etki log N eklendikten sonra sürüyorsa.
- Koşul 1 ve 3 T10 ile tanımlı: log N birincil modelde olduğu için 3, 1'in içinde.
- Koşul 2'nin tanımı yok.
- **Olay çalışması:** ülkenin 2020–2021 ortalama aşırı ölümü × yıl kuklaları, 2017–2025; referans 2019. 2022 bir geçiş yılıdır (T2), karara girmez.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Kısmi geri dönüş yeter:** 2023–2025 katsayılarının ortalaması, 2020–2021 ortalamasından tek yönlü olarak anlamlı küçük (aynı düzey) | ✓ "Nabız" öngörüsü: etki tepe yaptıktan sonra düşer | Nabız ile kalıcı basamak ayrılır. Etkinin tamamen sıfırlanması gerekmez |
| **B** | **Tam geri dönüş:** 2023–2025 katsayılarının her biri sıfıra eşdeğer (TOST, ±Δ_z²) | ~ Daha katı | Hastanelerde 2022 sonrası da süren yük varsa H2 düşer; eşdeğerlik testinin gücü düşük olabilir |
| **C** | Yalnız nokta tahminleri küçülüyor | ✗ Test değil | Önermiyorum |

**Önerim: A.**

### Karar 4.8 · ECDC yoğun bakım verisinde kısmi yıllar (H2 duyarlılık göstergesi)

**Durum.**
- ECDC yoğun bakım göstergesini 31 ülkenin 16'sı raporlamış; 15'i hiç raporlamamış (`bilinmiyor`). Bu gösterge yalnız duyarlılıkta kullanılıyor (K10).
- Raporlayan ülkelerde 2020'nin çoğu yıl kısmi. Pandemi Mart'ta başladığı için 2020'nin ilk haftalarında yoğun bakım yatışı zaten yok.
- Raporlanan hafta sayıları (`04b_covid_yuku_ecdc_icu.csv`, `n_hafta`):

| Yıl | 52 hafta | 40–51 hafta | 40'tan az |
|---|---|---|---|
| 2020 | 3 ülke | 9 (Lüksemburg 40 … İtalya 48) | 4: Litvanya 2, Malta 16, Kıbrıs 26, Estonya 37 |
| 2021 | 14 | 0 | 2: Litvanya 1, Malta 37 |
| 2022 | 12 | 1 (Lüksemburg 46) | 3: Malta 11, Litvanya 13, Kıbrıs 29 |

*Okunuşu:* 2020'de 16 ülkenin 12'si en az 40 hafta raporlamış; yalnız 3'ü yılın tamamını.

- **Avusturya** haftalık yatış göstergesini hiç raporlamamış, yalnız günlük doluluğu raporlamış (`notlar/19`). Doluluk (yatan hasta sayısı) ile yatış (yeni giren hasta) farklı büyüklüklerdir.

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Yıllık değer, raporlanan haftaların toplamı (ölçekleme yok). ≥ 40 hafta raporlanan yıl kullanılır; < 40 hafta "bilinmiyor" sayılır ve duyarlılık analizinden çıkar. Gerekçe: Mart'taki ilk dalgadan itibaren raporlayan bir ülkenin 2020'de en az 40 haftası olur. Betik, eksik haftaların yılın neresinde olduğunu raporlar. Avusturya "bilinmiyor"; doluluk yatışa çevrilmez | 2020'de 12, 2021'de 14, 2022'de 13 ülke. Duyarlılık analizi yaklaşık yarım panelle yapılır (sınırlılık) |
| **B** | Yalnız ≥ 50 hafta tam sayılır | 2020'de yalnız 3 ülke kalır; 2020 duyarlılığı fiilen yapılamaz |
| **C** | Bütün yıllar 52/n_hafta ile ölçeklenir | Litvanya 2020'nin 2 haftası 26 ile çarpılır; aşırı uydurma. 2020'nin pandemi öncesi haftaları yanlışlıkla "eksik" sayılır |

**Önerim: A.**

### Karar 4.9 · Cassini'de ölçüm ve varsayım (H2'nin patojen sınıfı katı)

**Durum.**
- Hastane bağlantısı sınıfı (Liste 3) H2'nin **birincil** testine girmiyor. Birincil test yoğunluk × dönemdir (T9). Sınıf yalnız ikincil "patojen sınıfı × dönem" testinde ve Karar 4.3'teki COVID teriminde kullanılıyor.
- 26 grubun yalnız 3'ü ölçülmüş veriden tahmin: *E. coli* ve *K. pneumoniae* 3. kuşak sefalosporin, MRSA. 3'ün 1'i toplum, 2'si hastane. Geri kalanı yazarların varsayımı ya da patojen ortalaması (`kanit_turu` sütunu).

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Birincil sınıf vaka-ağırlıklı (20 hastane / 6 toplum; 8.1 kararı). İkincil testin iki duyarlılığı: (i) yalnız Cassini'de doğrudan geçen 21 grup (`sinif_yalniz_dogrudan`); (ii) ağırlıksız sınıf (23 / 3). Ölçülmüş 3 grup yalnız betimsel gösterilir. Sınırlılık olarak yazılır | Hazır sütunlarla iki duyarlılık. 3 grupla test yapılmaz |
| **B** | A + yalnız ölçülmüş 3 grupla resmî test | 2'ye 1 grupla karşılaştırma; çıkarım anlamsız |
| **C** | Yalnız sınırlılık metni | Sınıflamanın varsayımlara duyarlılığı görünmez |

**Önerim: A.**

---

## 6. H3 · Ayrışma

### Karar 4.10 · H3'ün küresel karar kuralı

**Durum.**
- **Rehber:** "Ayrışma varyansı sıfırdan büyük mü? H0: ülke × seri rastgele eğim varyansı = 0. Test: olabilirlik oranı, χ² karışımıyla." Rehber ayrıca uyarıyor: "Bu tanım önceden yazılmazsa 750 civarında seride sonuç her zaman 'bazı ülkeler ayrıştı' çıkar." Ve: "N çok büyük olduğu için p-değeri tek başına yorumlanmaz."
- **Model:** binom karma model; aşırı yayılım için gözlem düzeyinde rastgele etki; ülke × seri rastgele kesişim ve **test dönemi eğimi**, yani 2016'dan sonraki yıl sayısıyla çarpılan rastgele eğim.
- Doğrulama grubunun 15 ülkesinde çalışır. *Acinetobacter*'siz 23 grupla yapılır (Karar 4A).

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | H3 desteklenir, eğer (1) LRT Holm düzeltmeli p < 0,05 **ve** (2) **pratik önem:** kestirilen eğim standart sapması × 8 ≥ 0,1 logit. Yani 2017'den 2025'e tipik bir ülke × serinin birikmiş ayrışması K4'ün eşdeğerlik sınırını aşar | ✓ Rehberin testi + rehberin "p-değeri tek başına yorumlanmaz" ilkesi; eşik rehberin kendi Δ'sı | Çok büyük N'de çok küçük bir varyansın "ayrışma" sayılması önlenir. Eşik yeni bir sayı değil, K4'ten gelir |
| **B** | Yalnız LRT | ✓ Rehberin metni aynen | Rehberin uyardığı durum: büyük N'de neredeyse kesin reddedilir |

**Önerim: A.**

### Karar 4.11 · Tek tek işaretleme ve üç elemenin eşikleri

**Durum.** Rehber üç eleme koyuyor:
- kalıcılık: "sonraki en az iki yılda sürüyor mu?";
- metaveri: "ayrışmanın yılı bir kompozisyon olayıyla örtüşüyor mu?";
- tür içi tutarlılık.

Rehber ayrıca diyor: "İşaretleme kuralı keşif yarısında ayarlanır, doğrulama yarısında değiştirilmeden uygulanır." "Sürüyor", "örtüşüyor" ve "tutarlı" için ölçü yok; neyin nasıl ayarlanacağı da yazılı değil.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **İşaretleme:** ampirik Bayes ile büzdürülmüş eğim ya da kırılma sapması, Laney p′ ölçeğinde; seriler arasında BY, q < 0,05. **Kalıcılık:** işaretlenen yıldan sonraki en az 2 yılın her birinde sapma aynı yönde ve Laney 2σ sınırının dışında. İşaret 2024–2025'te ise "kalıcılık değerlendirilemez". **Metaveri:** ayrışmanın başladığı yıl t için t − 1, t ya da t + 1'de olay listesinde (Karar 4.12–4.14) bir olay varsa "kompozisyon adayı". **Tür içi:** aynı ülkede aynı türün en az bir başka grubu aynı yönde nominal %5'te sapıyorsa "tür içinde tutarlı". **Ayar:** yalnız iki parametre, önceden yazılı ızgarada: q ∈ {0,01; 0,05; 0,10} ve kalıcılık ∈ {2; 3} yıl. Ölçüt: keşif grubunun eğitim parametreleriyle kurulan benzetimde (ayrışma yok) yanlış alarm oranı ≤ %5 olan **en duyarlı** birleşim. Seçilen kural keşif grubunun test dönemine uygulanır (keşifsel), sonra doğrulamaya değiştirilmeden | ✓ Üç eleme ve "keşifte ayarla, doğrulamada değiştirme" birebir. Ayarın neye göre yapılacağı önceden yazılır | Ayar veriye bakılarak değil, benzetimdeki yanlış alarm oranına göre yapılır. Izgara dar olduğu için çatallanma sınırlı |
| **B** | Eşikler sabit (q = 0,05; kalıcılık 2 yıl; metaveri yalnız aynı yıl); ayar yok | ~ "Ayarlanır" maddesi uygulanmaz | En sade. Metaveri olayının bir yıl kayması (ör. laboratuvar Aralık'ta değişti) kaçırılır |
| **C** | Ayar keşif grubunun **test dönemi** verisinde, işaret sayısına bakılarak yapılır | ✗ Doğru cevabı bilinmeyen veride ölçüt yok; sonuca bakarak kural seçmek | Önermiyorum |

**Önerim: A.**

---

## 7. H_D · Kompozisyon ve olay listesi

Olay listesi H_D'nin olay kuklasını, "olaylı ülke–yıllar dışarıda" çatalını ve H3'ün metaveri elemesini besliyor. Bu bölüm listeye nelerin gireceğini kararlaştırıyor. Listenin sabit kısmı zaten var: rehberin Ek 1 tablosu ve İsveç 2009.

### Karar 4.12 · CLSI'den EUCAST'e geçiş olayının eşiği

**Durum.**
- L3A kararı "EUCAST kullanan laboratuvar payının sıçradığı yıllar" diyor ama sıçramayı tanımlamıyor.
- 6a betiği onaysız bir eşik seçmişti (`notlar/18`). Şimdi üç aday yan yana duruyor (`02_eucast_gecis_yillari.csv`). Her biri, önceki yılın payının var ve %100'ün altında olmasını şart koşuyor.

| Aday | Kural | Olay sayısı | Doğrulama grubunda |
|---|---|---|---|
| A | Pay ≥ 5 puan arttı **ya da** %100'e ulaştı | 28 (15 ülke) | 10: Bulgaristan 2016, 2018; Çekya 2017; Almanya 2018, 2019; İrlanda 2019; Hollanda 2016; Portekiz 2017, 2019; Slovenya 2019 |
| B | Pay ≥ 20 puan arttı **ya da** %50'yi geçti | 12 | 1: Bulgaristan 2016 (%5 → %100) |
| C | Pay %100'e ulaştı | 17 | 9: A'dakilerden Almanya 2018 hariç |

*Okunuşu:* A en kapsayıcı aday. Doğrulama grubundaki geçişlerin çoğu küçük (ör. Portekiz %99 → %100, İrlanda %97 → %100); büyük olan tek geçiş Bulgaristan 2016.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Aday A (kapsayıcı) | ✓ Olay listesinin işi rakip açıklamayı dışlamak; kaçırılan bir olay doğrulayıcı iddiayı zayıflatır | En çok olay (28 ülke–yıl). "Olaylı ülke–yıllar dışarıda" çatalında daha çok veri düşer; H3'te daha çok "kompozisyon adayı". İkisi de doğrulayıcı iddia için ihtiyatlı yön |
| **B** | Aday B (büyük sıçramalar) | ~ | Küçük geçişler olay sayılmaz. Doğrulama grubunda yalnız 1 olay |
| **C** | Aday C (%100'e ulaşma) | ~ | Büyük ama %100'e varmayan geçişler kaçar (ör. Letonya 2018 %21 → %53) |

**Önerim: A.** Üç adayın listesi de raporda tablo olarak verilir.

### Karar 4.13 · 2019 bileşim olayı nasıl sayılır?

**Durum.**
- 2019'da 10 ülkede pay %100'e çıktı: Belçika, Kıbrıs, Almanya, İspanya, Yunanistan, İrlanda, Letonya, Portekiz, Romanya, Slovenya. Bunun nedeni EARS-Net'in 2019'dan itibaren yalnız EUCAST laboratuvarlarını kabul etmesi.
- Bu olaylar **H1'in müdahale yılıyla aynı yılda**.
- CLSI ile EUCAST'in kırılma noktaları ilaca göre farklıdır. Bu ülkelerde 2019'daki geçiş, v9.0'dan bağımsız ve **gruba özgü** bir standart değişikliği yaratabilir.
- Karar 4.3A'daki ülke × yıl sabit etkileri bunu alamaz: bu etkiler yalnız bütün grupları aynı biçimde etkileyen şokları alır.
- 10 ülkenin 4'ü doğrulama grubunda: Almanya (%86 → %100), İrlanda (%97), Portekiz (%98), Slovenya (%91).

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Ayrı bir olay türü ("bileşim olayı") olarak listeye girer. Ek olarak **H1 duyarlılığı:** analiz, 2018'de payı zaten %100 olan ülkelerle tekrarlanır. Doğrulamada Almanya, İrlanda, Portekiz ve Slovenya çıkar; 11 ülke kalır | ✓ Rehberin H_D mantığı: rakip açıklama ayrı sınanır | v9.0 etkisi, CLSI'den EUCAST'e geçişten ayrılır. Ek iş: bir duyarlılık analizi |
| **B** | Diğer CLSI'den EUCAST'e geçişler gibi bir tanım olayı olarak listeye girer; ayrı H1 duyarlılığı yok | ~ | Olay kuklası ve çatal onu kapsar; ama H1'e özgü karışma ayrıca görülmez |
| **C** | Olay sayılmaz (ülkenin değil, EARS-Net'in kural değişikliği) | ✗ Raporlayan küme fiilen değişebilir | Önermiyorum |

**Önerim: A.**

### Karar 4.14 · Metaveri olayının tanımı (Liste 5 ve ATLAS N)

**Durum.**
- Rehberin olay tablosu Ek 1'den bilinen 8 olaydan oluşuyor; 5. adımda İsveç 2009 eklendi.
- Ama H3'ün metaveri elemesi ve H_D'nin olay kuklası, bu listede olmayan olayları da yakalamalı. Rehberin örnekleri: "laboratuvar sayısı ya da kapsam sıçraması, ağ değişimi".
- Liste 5 (ECDC metaverisi) 2015–2025'i kapsıyor. Ondan öncesi için rehberin yedeği (K12) ATLAS'ın kendi N'i ("N sıçraması kuklası").
- "Sıçrama"nın ölçüsü yok. Rehberin örnekleri: İtalya 54 → 97 laboratuvar (+%80), Yunanistan 37 → 6 (−%84), Birleşik Krallık 22 → 91, Almanya 70 → 117 (+%67).

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Olay listesi = (i) sabit liste (Ek 1 + İsveç 2009) + (ii) Liste 2 olayları (4.12, 4.13) + (iii) **Liste 5 kuralı** (2015–2025): bir patojenin laboratuvar sayısında bir önceki yıla göre ≥ %50 artış ya da ≥ %33 azalış (log ölçekte simetrik: oran ≥ 1,5 ya da ≤ 1/1,5), nüfus kapsamında ≥ 20 puan değişim ya da ağ değişimi + (iv) **ATLAS N kuralı** (2005–2014 ve metaverisi "bilinmiyor" hücreler): ülke × patojen toplam N'i bir önceki yıla göre iki katına çıkıyor ya da yarıya iniyor | ✓ Rehberin örnekleri ve K12 yedeği; eşikler rehberin örneklerinin hepsini yakalar | Liste kurallı ve tekrar üretilebilir. Liste 5 kısmı yalnız metaveriyle hesaplanır: onayınla 6d'de hesaplanıp ön kayda eklenir. ATLAS N kısmı doğrulama ülkelerinin N'ine dokunduğu için kilitten sonra, aynı kuralla hesaplanır |
| **B** | Yalnız (i) + (ii) | ~ | Ek 1'de olmayan olaylar (özellikle doğrulama ülkelerinde) kaçar |
| **C** | A, ama düşük eşiklerle (%25 değişim; 10 puan kapsam) | ~ | Çok olay; "olaylı ülke–yıllar dışarıda" çatalında büyük veri kaybı |

**Önerim: A.**

### Karar 4.15 · Doz tablosu işareti

**Durum.**
- Karar 1A'ya göre (`notlar/19`) EUCAST'in ayrı "Dosages" satırındaki değişiklikler sınıfı değiştirmiyor; `doz_tablosu_degisti` diye ayrıca işaretlendi.
- 2019'da 26 grubun 18'inde işaret var.
- Karar 4.2A'daki 8 kontrol grubunun 6'sında da 2019'da işaret var. İşaretsiz olanlar yalnız iki yüksek düzey gentamisin grubu.

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Analizde kullanılmaz; yalnız listede ve raporda gösterilir. Gerekçe: doz tablosu tedavi dozunu anlatır, laboratuvarın sınıflamasını değiştirmez | Karar 1A ile tutarlı |
| **B** | Duyarlılık analizi: 2019'da işaretli gruplar "kısmen" sayılır | Kontrol 8'den 2 gruba iner; analiz fiilen yapılamaz |
| **C** | Çoklu evren çatalı | Aynı sorun; çatal sayısı artar |

**Önerim: A.**

---

## 8. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| — | Toplu kabul (Bölüm 3, T1–T13) | Kabul | Değiştirmek istediğim satırlar var | — | **A** | [ ] A  [ ] B |
| 4.1 | *Acinetobacter* H1'de | Birincilde yok, duyarlılıkta var | Birincilde var | — | **A** | [ ] A  [ ] B |
| 4.2 | H1 kontrol grubu | Hiç değişmeyen 8 grup (B duyarlılık) | Henüz değişmemiş | L2A aynen (13) | **A** | [ ] A  [ ] B  [ ] C |
| 4.3 | 2020 kohortu ve COVID | Ülke × yıl etkileri + hastane × COVID; Sun–Abraham | Rehber modeli + COVID kovaryatı | Rehber modeli aynen | **A** | [ ] A  [ ] B  [ ] C |
| 4.4 | 2017 florokinolon (v7.0) | Ayrı olay terimi + bozulma ayrımı kuralı | A + ikinci doğal deney | Hiçbiri | **A** | [ ] A  [ ] B  [ ] C |
| 4.5 | z² eşdeğerlik sınırı | ±0,17 (kapsama bandından) | ±0,25 | Benzetimden | **A** | [ ] A  [ ] B  [ ] C |
| 4.6 | H1 ön trend koşulu | Her öncül katsayı ±Δ içinde | Ortalama ±Δ içinde | F testi | **A** | [ ] A  [ ] B  [ ] C |
| 4.7 | H2 "geri dönüş" | 2023–2025 < 2020–2021 (tek yönlü) | 2023–2025 sıfıra eşdeğer | Nokta tahmini | **A** | [ ] A  [ ] B  [ ] C |
| 4.8 | Yoğun bakım kısmi yıl | ≥ 40 hafta, ölçeklemesiz; Avusturya bilinmiyor | ≥ 50 hafta | 52/n ile ölçekle | **A** | [ ] A  [ ] B  [ ] C |
| 4.9 | Cassini duyarlılığı | Doğrudan 21 grup + ağırlıksız; ölçülmüş 3 betimsel | + ölçülmüş 3 ile test | Yalnız sınırlılık | **A** | [ ] A  [ ] B  [ ] C |
| 4.10 | H3 küresel kural | LRT + pratik önem (eğim SD × 8 ≥ 0,1) | Yalnız LRT | — | **A** | [ ] A  [ ] B |
| 4.11 | H3 işaretleme ve elemeler | Tanımlı eşikler; ayar benzetimde, dar ızgarada | Sabit eşikler, ayar yok | Ayar keşif test verisinde | **A** | [ ] A  [ ] B  [ ] C |
| 4.12 | CLSI → EUCAST eşiği | Aday A (28) | Aday B (12) | Aday C (17) | **A** | [ ] A  [ ] B  [ ] C |
| 4.13 | 2019 bileşim olayı | Ayrı olay + H1 duyarlılığı (11 ülke) | Tanım olayı | Olay değil | **A** | [ ] A  [ ] B  [ ] C |
| 4.14 | Metaveri olayı | Sabit + Liste 2 + Liste 5 kuralı + ATLAS N kuralı | Sabit + Liste 2 | Düşük eşikler | **A** | [ ] A  [ ] B  [ ] C |
| 4.15 | Doz tablosu işareti | Kullanılmaz, gösterilir | Duyarlılık | Çatal | **A** | [ ] A  [ ] B  [ ] C |

**Önceki kararlara dokunan seçenekler** (hangisini seçersen seç, ön kayıtta gerekçesiyle yazılır):
- **4.1:** Karar 4A'yı (5. adım) H1'e genişletir (A) ya da açıkça dışarıda bırakır (B).
- **4.2:** L2A'nın kontrol grubunu daraltır (A, B).
- **4.3:** Rehberin H1 formülüne ek yapar (A) ve kestiriciyi seçer.
- **4.14:** Liste 5'ten olay hesabını öngörür. Bu hesap ayrıca onayınla yapılır.

---

## 9. Bu belgeden sonra

1. Kararların "Verilen kararlar" bölümü olarak bu belgeye, kısa satırlarla `DENEY-KURGUSU.md`'ye (Bölüm 7, 8.2–8.5, 11) ve `notlar/13`'e işlenmesi; commit ve push.
2. **Paket 5** karar belgesi: benzetimin etki büyüklükleri, güç yetmezse ülke aktarma kuralı, çoklu evrenin "sağlam" kuralı, GLASS ilaç → grup eşlemesi, "tekrar tuttu" ölçütü, GLASS uyum kontrolünün karar kuralı.
3. 4.14A seçilirse Liste 5'ten olay listesinin hesaplanması (yalnız metaveri). Betik önce sana gösterilir, onayınla çalıştırılır.

---

## 10. Verilen kararlar (10.12.2026)

Kullanıcı ("Hepsi önerinle") toplu kabulü ve 15 kararın hepsinde A'yı seçti:
- **Toplu kabul (T1–T13):** kabul. K4 Δ = ±0,1 logit; K9 2020–2021 (2022 ayrı katsayı); K11 eğim küresel testte, kırılma tek tek işaretlemede birincil; Holm aile α = 0,05; kesişim-birleşim ilkesi; CR2 + Satterthwaite birincil, wild cluster bootstrap duyarlılık; dengeli panel ve kompozisyon kovaryatlarının tanımı T12'deki gibi.
- **4.1** *Acinetobacter* H1'in birincilinde yok, duyarlılıkta var. Birincilde müdahale 6 grup.
- **4.2** Birincil kontrol: 2017–2025'te hiç "etkilenen" yılı olmayan 8 grup. Sonradan değişen 5 grup ikincil olay analizinde kendi yıllarıyla. "Henüz değişmemiş" kontrol duyarlılık. Kısmen etkilenen gruplar ilk sonraki "etkilenen" yılında sansürlenir.
- **4.3** Rehberin H1 modeline ülke × yıl sabit etkileri ve hastane sınıfı × 2020–2021 terimi eklenir; iki kohort birincilde; Sun–Abraham birincil, Callaway–Sant'Anna (eklemesiz) duyarlılık; kohort başına etkiler ikincil. Rehberin formülüne ek: ön kayıtta gerekçesiyle yazılır.
- **4.4** 2017 v7.0 florokinolon: kısmen etkilenen analizinde *E. coli* ve *K. pneumoniae* florokinolon için 2017 olay terimi. Bozulma 2017'de görülürse dört florokinolon grubu çıkarılarak tekrar; kaybolursa "v7.0 standart değişikliğiyle uyumlu", sürerse kompozisyon okuması.
- **4.5** z² için eşdeğerlik sınırı Δ_z² = ±0,17 (rehberin %93–97 kapsama bandından türetilmiş).
- **4.6** H1 karar kuralı Bölüm 4'teki işlemsel tanımla. Ön trend: k = −4, −3, −2 öncül katsayılarının her birinin %90 güven aralığı ±0,17 içinde.
- **4.7** H2 geri dönüş: 2023–2025 olay katsayılarının ortalaması 2020–2021 ortalamasından tek yönlü anlamlı küçük.
- **4.8** ECDC yoğun bakım: raporlanan haftaların ölçeklemesiz toplamı; ≥ 40 hafta kullanılır, < 40 "bilinmiyor"; Avusturya "bilinmiyor" (doluluk yatışa çevrilmez).
- **4.9** Cassini: birincil vaka-ağırlıklı sınıf; ikincil testin duyarlılıkları yalnız doğrudan 21 grup ve ağırlıksız sınıf; ölçülmüş 3 grup betimsel; sınırlılık yazılır.
- **4.10** H3: LRT Holm düzeltmeli p < 0,05 ve eğim standart sapması × 8 ≥ 0,1 logit.
- **4.11** H3 işaretleme ve elemeler Bölüm 6'daki eşiklerle; ayar yalnız q ∈ {0,01; 0,05; 0,10} ve kalıcılık ∈ {2; 3} yıl arasında, keşif grubunun eğitim parametreleriyle kurulan benzetimde yanlış alarm ≤ %5 olan en duyarlı birleşim.
- **4.12** CLSI → EUCAST geçiş olayı: aday A (≥ 5 puan artış ya da %100'e ulaşma; 28 olay). B ve C listeleri raporda gösterilir.
- **4.13** 2019 bileşim olayı ayrı olay türü; H1 duyarlılığı 2018'de payı %100 olan ülkelerle (doğrulamada 11 ülke).
- **4.14** Olay listesi: sabit liste (Ek 1 + İsveç 2009) + Liste 2 olayları + Liste 5 kuralı (laboratuvar sayısı oranı ≥ 1,5 ya da ≤ 1/1,5; kapsam ≥ 20 puan; ağ değişimi) + ATLAS N kuralı (ülke × patojen N'i iki katı ya da yarısı; 2005–2014 ve metaverisi bilinmeyen hücreler). Liste 5 kısmı 6d'de onayla hesaplanır; ATLAS N kısmı kilitten sonra.
- **4.15** Doz tablosu işareti analizde kullanılmaz; listede ve raporda gösterilir.
