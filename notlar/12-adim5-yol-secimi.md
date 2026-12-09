# 5. adım: yol seçimi (her soru hangi yöntemle cevaplanacak?)

*Karar belgesi · 09.12.2026 · Bu belgede hiçbir hesap yapılmadı.*

Bu adımda araştırmanın her aşamasının hangi istatistik yöntemle yürütüleceği seçilir: temel model, bozulma testi, üç hipotez, rakip açıklama, benzetim ve çıkarım. Seçilen yollar 6. adımda ön kayda yazılıp kilitlenir. Bu adım verinin hiçbir yeni kısmına bakmaz; yalnız 4. adımın bulgularını (keşif grubu, 2017 öncesi) ve rehberi kullanır.

Belgenin düzeni:
- Bölüm 1–2: kaynaklar ve terimler.
- Bölüm 3–5: rehberin sunduğu yollar, aşamalar ve birleştirme kuralları.
- Bölüm 6: 4. adımın bulgularının yollara etkisi.
- Bölüm 7: üç tutarlı paket ve önerim.
- Bölüm 8: senden beklenen 6 karar.
- Bölüm 9: 6. adıma kalanlar.
- Bölüm 11: karar formu.

---

## 1. Atıf yapılan belgeler

| Kısa ad | Dosya | Bu adımla ilgili kısmı |
|---|---|---|
| **Rehber 02** (ana belge) | `rehberler/02-ANA-deney-kurgusu-rehberi.pdf` | **Ek C, "Alternatif yollar (A–H)"**, s. 28–49. Her aşama için sekiz yol sunar ve yolların nasıl birleşeceğini anlatır. Ek C'nin bölümleri: C1 doğrulama, C2 analiz birimi, C3 kaynak, C4 temel model, C5 bozulma, C6 H1, C7 H2, C8 H3, C9 kompozisyon, C10 benzetim, C11 çıkarım, C12 uyum kuralları, C13 nasıl seçilir, C14 çoklu evren. Ayrıca ana metnin varsayılanları (Aşama 3–4 ve hipotez bölümleri) |
| **Rehber 01** (ana belge) | `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` | Ek C'nin dayandığı genel bölümler: karma modeller, panel ve farkların farkı (nedensel tasarımlar), çoklu test, keşif ve doğrulamanın ayrılması |
| **R kılavuzu** (eşlikçi) | `rehberler/03-R-uygulama-kilavuzu.pdf` | Her yolun R paketleri. Bayesçi yolun ek kurulum gerektirdiği notu (CmdStan) |
| **Kurgu belgesi** | `DENEY-KURGUSU.md` | Bölüm 6 (yol seçimi; boş), Bölüm 7 (karar noktaları), Bölüm 8 (hipotezlerin şimdiki taslağı), Bölüm 9 (benzetim), Bölüm 10 (çoklu test), Bölüm 11 (çoklu evren) |
| **Rapor 01** | `raporlar/rapor01/rapor.pdf`, Bölüm 4 | 4. adımdan yol seçimine çıkan 7 girdi |

**Harfler karışmasın.** Rehberde iki ayrı harf sistemi var. Ek C'nin yolları A–H. Ayrıca kurgu belgesinin 7. bölümündeki "model ailesi" karar noktası kendi seçeneklerini başka harflerle adlandırıyor. Bu belgede yollar harfle değil adıyla anılıyor ("klasik karma model yolu" gibi); harf yalnız parantez içinde, rehberde bulmak için veriliyor.

---

## 2. Terimler

| Terim | Anlamı |
|---|---|
| **Temel model** | Eğitim döneminde (2017 öncesi) kurulan ve dondurulan, her serinin gelecek yılını tahmin eden model. Hipotezler bu modelin test dönemindeki tahmin hatalarına bakar |
| **Standartlaştırılmış tahmin hatası (z)** | (gözlenen − tahmin) / tahminin standart hatası. Model iyi ise z'lerin varyansı 1'dir. Bozulma testinin ve H1'in yanıtı z²'dir |
| **Karma model (GLMM)** | Hem sabit etkiler (yıl, grup) hem rastgele etkiler (her ülkeye ve seriye kendi düzeyi ve eğimi) içeren genelleştirilmiş doğrusal model. Binom sayımlarla çalışır |
| **Beta-binom** | Binomdan daha geniş yayılıma izin veren dağılım. Aşırı yayılımı taşır |
| **Rastgele eğim, LRT** | Rastgele eğim: her ülke–serinin kendi zaman eğimi. LRT (olabilirlik oranı testi): "bu eğimlerin varyansı sıfır mı?" testidir (H3'ün küresel testi) |
| **Bayesçi hiyerarşik model** | Parametrelere önsel dağılım verilir, veriden sonsal dağılım elde edilir. Sonuç p-değeri değil, "olasılık" ve güvenilir aralık olarak raporlanır |
| **Yerel düzey (durum-uzay) modeli** | Her serinin gerçek düzeyi yıldan yıla rastgele yürür (kalıcı değişim, σ²_η); gözlem bu düzeyin etrafında ayrıca dalgalanır (geçici değişim, σ²_ε). İki varyans ayrı kestirilir |
| **Sabit etkili panel** | Her ülke–seri ve her yıl için ayrı sabit. Ülkelerin ölçülmemiş özelliklerini tamamen ayıklar; ama geleceği tahmin edemez |
| **Farkların farkı (DiD)** | Etkilenen birimlerde önce–sonra farkı eksi etkilenmeyenlerde önce–sonra farkı. **Kademeli DiD (Callaway–Sant'Anna):** birimler farklı yıllarda etkilendiğinde doğru çalışan sürümü |
| **Olay çalışması** | DiD'nin her yıl için ayrı katsayılı hali. Geçişten önce fark yoksa (ön trend) tasarım güvenilirdir |
| **Yoğunluk DiD** | Müdahale var/yok yerine bir dozla (COVID yükü) ölçülür. H2'nin "doz-yanıt" sınaması |
| **Sentetik kontrol** | Bir ülkenin serisini, diğer ülkelerin ağırlıklı ortalamasıyla kurulan "sanal ikiziyle" karşılaştırmak. Tek bir aday ülkeyi doğrulamaya yarar, aday bulmaz |
| **Permütasyon (randomizasyon) testi** | Etiketleri (ör. "etkilenen") rastgele karıştırıp istatistiğin kaç kez gözlenenden uç çıktığına bakmak. Dağılım varsayımı yok |
| **Panel Chow öngörü testi** | Önceden yazılmış bir yıldan sonra modelin tahmin hatası büyüdü mü testi |
| **CR2, wild cluster bootstrap** | Az sayıda küme (burada 15 ülke) olduğunda standart hataları düzelten iki yöntem |
| **Holm, BH, BY** | Çoklu test düzeltmeleri. Holm birincil hipotezlerde aile boyu hata oranını tutar; BH ve BY ikincil ve keşifsel sonuçlarda yanlış keşif oranını tutar |
| **Çoklu evren, çatal** | Çatal: savunulabilir alternatifi olan ve sonucu değiştirebilecek bir analiz kararı. Çoklu evren: bütün geçerli çatal birleşimlerinde analizi tekrarlayıp sonucun yol seçimine ne kadar bağlı olduğunu göstermek. Birincil analiz değişmez |

---

## 3. Rehberin sunduğu yollar

Rehber 02, Ek C: "Rehberin ana metni tek bir kurgu öneriyor. Aslında bu kurgu farklı istatistik geleneklerinden seçilmiş adımların bir karışımı." Ek C her aşama için dört ana yol ve dört tamamlayıcı aile sunar. Her ana yol aynı soruya farklı bir açıdan bakar.

**Ana yollar** (her biri bütün kurguyu tek başına taşıyabilir):

| Yol | Sorduğu soru | Araçları |
|---|---|---|
| **Klasik karma model** (A) | "Direnç düzeyi ve değişkenliği, ülke ve seri yapısı hesaba katıldığında, dönemlere ve gruplara göre farklı mı?" | Beta-binom GLMM, olabilirlik oranı testleri. Derslerdeki karma model bilgisine en yakın yol |
| **Bayesçi hiyerarşik** (B) | "Kalıcı ve geçici değişim nasıl dağılıyor ve her hipotezin sonsal olasılığı ne?" | Binom yerel düzey modeli (Stan). Bütün hipotezler tek modelin terimleri |
| **Ekonometrik nedensel** (C) | "Standart değişikliği ve COVID, etkilenen birimlerde etkilenmeyenlere göre neyi değiştirdi?" | Sabit etkili panel, kademeli DiD, olay çalışması, plasebo testleri |
| **Makalenin çerçevesi** (D) | "Yıllar arası değişim aralıkları kalibre mi; kalibrasyon nerede, ne zaman bozuluyor?" | Makalenin varyans modeli, kapsama testleri, Laney p′ kontrol grafiği. Sonuçlar makaleyle doğrudan karşılaştırılabilir |

**Tamamlayıcı aileler.** Rehbere göre veri yapısı (yaklaşık 30 ülke, kısa seriler, binom sayımlar) bunların tek başına ana yol olmasını zorlaştırır. Yerleri sağlamlık analizi ve çoklu evrendir:
- **Esnek / makine öğrenmesi** (E): GAM, causal forest.
- **Klasik zaman serisi** (F): seri başına ARIMA, kırılma testleri.
- **Çok değişkenli** (G): seriler ortak hareket ediyor mu, kim kopuyor? Rehber bunu "hocanın 'çok değişkenliye bak' önerisinin doğrudan karşılığı" olarak anar.
- **Permütasyon** (H): model değil, bir çıkarım ailesi; diğer yolların testlerinin yanına eklenir.

**Rehberin varsayılanı bir karışımdır:** temel modelde Bayesçi yol; H1 ve H2'de ekonometrik yol; H3'te karma model ile ekonometrik yol; bozulmada karma model ile ekonometrik yol. Rehber: "Bu karışım geçerlidir ama tek seçenek değildir."

---

## 4. Aşamalar: her aşamada ne seçilir?

| Aşama (Ek C bölümü) | Neyi belirler | Durum |
|---|---|---|
| Doğrulama (C1) | Sonucun hangi görülmemiş veride sınandığı | ✓ Verildi: ülke yarıları + zaman ayrımı + GLASS tekrarı (1.–3. adım) |
| Analiz birimi (C2) | Modelin gözlemi: hücre (R ve N), değişim çifti ya da seri | Pakete bağlı |
| Kaynak (C3) | Kaynakların nasıl kullanılacağı | ✓ Verildi: ATLAS ana, GLASS ayrı tekrar |
| Temel model (C4) | Eğitim döneminde kurulan tahmin modeli | **Asıl seçim** |
| Bozulma (C5) | "Model 2017 sonrası bozuldu mu, hangi yılda?" testi | Pakete bağlı |
| H1 standart (C6) | Standart değişikliğinin etkisi | Pakete bağlı |
| H2 COVID (C7) | COVID etkisi ve doz-yanıt | Pakete bağlı |
| H3 ayrışma (C8) | Ayrışan ülke–serilerin bulunması | Pakete bağlı |
| Kompozisyon (C9) | Laboratuvar ağı değişimlerinin dışlanması | Pakete bağlı. Üç temel kontrol (dengeli panel, log N, metaveri) her yolda ortak |
| Benzetim (C10) | Yöntemin bilinen yapay veride sınanması | Ana modelin yolunu izler |
| Çıkarım (C11) | Belirsizlik ve çoklu test | Pakete bağlı |

Her yolda değişmeyen ortak çekirdek: tanımsal kaynak kontrolü, kompozisyonun üç temel kontrolü, ön kayıt ve "iyi model" kuralı (naif tahminden iyi olmak, tahmin aralıklarının %95 kapsaması vb.).

---

## 5. Birleştirme kuralları (Ek C, C12; sade dille)

1. **Değişim çifti birimi** (makalenin yolu) yalnız makalenin modeli ve hipotezlerin makale sürümleriyle birleşir. Değişim çiftleriyle karma model ya da DiD kurulmaz.
2. **DiD ve sentetik kontrol** hücre düzeyinde panel ister. Sentetik kontrol aday bulmaz; adaylar başka yolla bulunmalı.
3. **Bayesçi yolun çıkarımı** (sonsal olasılık) yalnız Bayesçi modelle anlamlıdır. Bayesçi model kurulup sonucu p-değeriyle raporlanmaz.
4. **Sabit etkili panel temel model seçilirse** tahmin için ayrı bir model gerekir, çünkü yıl sabitleri geleceği tahmin edemez.
5. **Benzetim** ana modelin yolunu izler.
6. **Permütasyon** modelin yanına eklenir. Permütasyon birimi kümeyle uyumlu olmalı: ülkeler yer değiştirir, tek tek hücreler değil.
7. **Esnek ve çok değişkenli aileler** birincil analiz olmaz; sonucu destekler ya da çürütür.

---

## 6. 4. adımın bulguları yollara ne söylüyor?

Bunlar yalnız keşif grubu ve 2017 öncesinden çıkan betimsel gözlemlerdir (Rapor 01, Bölüm 4).

| Bulgu | Yollara etkisi |
|---|---|
| Yıllar arası değişim ortalamada örnekleme hatasından büyük (aşırı yayılım oranı 1,2–5,2) | Saf binom model yetmez. Karma modelde beta-binom; Bayesçi modelde ayrı geçici ve kalıcı varyanslar |
| Ama tipik değişim örnekleme hatası kadar (medyan z² 0,6–1,4); ortalamayı az sayıda çok büyük sıçrama yükseltiyor (kalın kuyruk) | Uç değişimlere dayanıklılık gerekir: kalın kuyruklu hata, permütasyonlu sağlamlık testleri, uç ülke–yıllar dışarıda duyarlılık |
| Ülkeler arası fark çoğu göstergede yıllar arası farktan büyük | Ülke düzeyinde rastgele etki ya da sabit etki şart; ülke kümelenmesine uygun standart hata (CR2 ya da wild bootstrap) |
| Seriler doğrusal olmayan eğilimler ve tek yıllık zikzaklar gösteriyor | Doğrusal eğilim varsayan modelin tahmini zayıf kalabilir. Yerel düzey modeli eğilimi varsaymadan izler |
| Logit ölçeğinde dağılımlar simetrik; ama dört göstergede hücrelerin üçte biri ile yarısından fazlası R = 0 | Binom tabanlı modeller sıfırları doğal taşır. Ampirik logitle çalışan DiD bu dört göstergede sınırda |
| *Acinetobacter*'in eğitim döneminde medyan 4 yılı var (en erken 2012) | Bu grubun temel modelde nasıl kullanılacağı ayrıca kararlaştırılmalı (Karar 4) |
| İsveç 2009 neredeyse boş; bilinen kompozisyon olayları var | Binom ağırlığı küçük N'i zaten az sayar; kompozisyon kontrolleri her pakette |

---

## 7. Üç tutarlı paket

Aşamaları tek tek seçmek yerine uyum kurallarına uyan üç paket hazırladım. Fark çoğunlukla temel modelde.

| Aşama | **Paket 1: Rehberin karması** | **Paket 2: Frekansçı karma** | Paket 3: Makalenin çerçevesi |
|---|---|---|---|
| Analiz birimi | Hücre: R ve N | Hücre: R ve N (DiD için ampirik logit) | Değişim çifti (p₁ − p₀) |
| **Temel model** | **Bayesçi hiyerarşik binom yerel düzey** (kalıcı ve geçici değişim ayrı) | **Beta-binom karma model** (ülke ve seriye rastgele düzey ve eğim) | Makalenin varyans modeli |
| Bozulma | Önceden yazılı yıllarda panel Chow + varyans testi; olay çalışması ve sup-Wald | Aynı | Yıllara göre kapsama, Kupiec–Christoffersen |
| H1 standart | Kademeli DiD + olay çalışması + plasebo + blok permütasyon | Aynı | Etkilenen ve etkilenmeyende ayrı parametreler |
| H2 COVID | Yoğunluk DiD + kesintili zaman serisi | Aynı | 2020–2021 dahil ve hariç kalibrasyon |
| H3 ayrışma | Rastgele eğim varyansı LRT + huni; adaylar sentetik kontrolle | Aynı | Laney p′ ve CUSUM izleme |
| Kompozisyon | Kovaryatlar, dengeli panel, olaylı ülke–yıllar dışarıda, bir ülke dışarıda | Aynı | Olaylı hücrelerde ayrı kapsama |
| Benzetim | DiD yanlılığı + Bayesçi kalibrasyon (birkaç yüz tekrar) | DiD yanlılığı + karma model üreticili faktöriyel (≥ 1000 tekrar) | Varyans modelinden parametrik |
| Çıkarım | Temel model: sonsal; hipotezler: CR2 / wild bootstrap, Holm–BH–BY | Tümü frekansçı: CR2 / wild bootstrap, Holm–BH–BY | Kapsama TOST, Holm |
| Rehberle ilişkisi | Rehberin varsayılanı | Varsayılandan tek fark temel model; Ek C'de geçerli bir birleşim | Ek C'de geçerli; ama DiD ile birleşemez (kural 1) |

**Artıları ve eksileri**

| | Paket 1 | Paket 2 | Paket 3 |
|---|---|---|---|
| Araştırma sorusuna uygunluk | **En yüksek.** "Yıllar arası değişkenlik örneklemeyi aşıyor mu" sorusunu kalıcı ve geçici varyans olarak doğrudan modeller | Aşırı yayılımı tek bir dispersiyonla taşır; kalıcı ve geçici değişimi ayırmaz | Makaleyle aynı soru |
| 4. adım bulgularıyla uyum | Doğrusal olmayan eğilimleri ve eksik yılları doğal izler; kalın kuyruklu hata konabilir | Tahmin için eğilim varsayımı gerekir; doğrusal olmayan seriler "iyi model" kuralını zorlayabilir | Değişim çiftleri örtüşür, bağımlılık büyük |
| Çıkarım dili | İki dil: temel model Bayesçi, hipotez testleri frekansçı (rehber bunu bedel olarak yazar) | **Tek dil**: her şey p-değeri, GA, Holm | Tek dil |
| Hesap ve kurulum | Ağır: Stan ve CmdStan kurulumu; uzun çalışma; yakınsama ve önsel denetimi | Hızlı; çoklu evrende kullanılabilir | Hızlı |
| Nedensel güç (H1, H2) | DiD ile güçlü | DiD ile güçlü | Zayıf (betimsel) |

### Önerim: Paket 1, iki yardımcıyla
1. **Temel model Bayesçi yerel düzey.** Araştırmanın kendisi yıllar arası değişkenliğin yapısı hakkında. 4. adım tipik değişimin örnekleme hatası kadar olduğunu ama kalın kuyruklu sıçramalar ve doğrusal olmayan eğilimler bulunduğunu gösterdi. Bu yapıyı en doğrudan taşıyan model bu.
2. **Karma model (Paket 2'nin temel modeli) yardımcı.** Bozulma testi onun z'leriyle de tekrarlanır. Bayesçi modelin çoklu evrende çalıştırılamayan yerine "model ailesi" çatalı olur. Rehber de ağır modeli evrene değil ayrı duyarlılığa koymayı önerir.
3. **Makalenin modeli köprü.** Makalenin sayılarıyla betimsel karşılaştırma için; hipotez testi için değil.

Hipotez testlerinin hepsi frekansçı kalır: DiD, LRT, Holm. Bu, kurgu belgesindeki hipotez taslağıyla ve "gerçek hipotez testi" kararınla uyumlu. Bayesçi model yalnız tahmini ve z'leri üretir; kendi sonsal olasılıklarıyla hipotez kararı verilmez (kural 3).

**Paket 2'yi seçmen için iyi nedenler:** tek bir çıkarım dili istiyorsan, hesap yükünü azaltmak istiyorsan ya da Bayesçi önsellerin savunusunu raporda taşımak istemiyorsan. Bu durumda Bayesçi model duyarlılık analizi olarak kalabilir.

---

## 8. Senden beklenen kararlar

### Karar 1 · Ana paket
| Seçenek | Not |
|---|---|
| **A. Paket 1 (rehberin karması) + karma model yardımcı + makale modeli köprü** | Önerim |
| B. Paket 2 (frekansçı karma); Bayesçi model duyarlılık | Tek dil, daha az hesap |
| C. Paket 3 (makalenin çerçevesi) | Önermiyorum: DiD ile birleşemez, H1 ve H2'nin nedensel sınaması zayıflar |

### Karar 2 · Tamamlayıcı aileler
| Aile | Önerim | Neden |
|---|---|---|
| Permütasyon | **Ekle:** H1 (etkilenen etiketi, patojen blokları içinde), H2 (COVID yükü ülkeler arasında) ve H3'ün yanında | 4. adımdaki kalın kuyruk ve 15 ülkelik doğrulama grubu; dağılım varsayımına bağlı olmayan bir ikinci dayanak |
| Çok değişkenli | **Ekle, ikincil ve keşifsel:** bozulma ve H3 için | Rehber bunu hocanın önerisinin karşılığı olarak anar; makalenin "tür içi ortak hareket" bulgusuyla konuşur |
| Klasik zaman serisi | Ekleme (gerekirse birkaç örnek seride gösterim) | Seri başına yaklaşık 10–12 eğitim yılı; güç düşük |
| Esnek / makine öğrenmesi | Ekleme | 15 ülkeyle kararsız |

### Karar 3 · Eğitim döneminin başlangıcı ve iç doğrulama dilimi
Rehberin varsayılanı: 2005–2014 eğitim, 2015–2016 "iyi model" kontrolü için iç doğrulama dilimi, ardından 2005–2016 ile genişleyen pencere ve 2017–2025 test.

| Seçenek | Artısı | Eksisi |
|---|---|---|
| **A. Rehberin varsayılanı (2005 başlangıç; 2015–2016 iç dilim)** | 2000–2004 hücrelerin yalnız %12'si, keşif grubunda 8–14 ülke; birçok grup zaten 2005'te başlıyor | 5 yıl kaybedilir (güç yetmezse 2000'e çekme kararı zaten var) |
| B. 2000 başlangıç; 2015–2016 iç dilim | Daha uzun seri | Panel 2000–2004'te dengesiz ve seyrek |

**Önerim: A.**

### Karar 4 · *Acinetobacter*
Serileri en erken 2012'de başlıyor. 2005–2014 eğitimiyle temel modelde en çok 3 yılı olur. H2'nin öngörüsünde ise (hastane kaynaklı patojenlerde daha büyük COVID etkisi) önemli bir grup.

| Seçenek | Not |
|---|---|
| **A. Her analizde kalır; hiyerarşik model bilgiyi diğer ülkeler ve gruplardan paylaşır; kısa seri olduğu raporda işaretlenir; *Acinetobacter* hariç duyarlılık analizi** | Önerim |
| B. Temel modelden ve bozulma testinden çıkar; yalnız H2'de düzey yanıtıyla kullanılır | Temel model temiz kalır, ama H2'nin öngörüsü yarım sınanır |
| C. Tamamen dışarıda | H2'nin bir öngörüsü sınanamaz |

### Karar 5 · Hücrelerin çoğunda R = 0 olan dört gösterge
*E. coli* karbapenem (hücrelerin %61'i), *E. faecalis* vankomisin (%56), *K. pneumoniae* karbapenem (%40), *E. faecium* vankomisin (%32).

| Seçenek | Not |
|---|---|
| **A. Her analizde kalır (binom tabanlı modeller sıfırları doğal taşır); ampirik logitle yapılan analizlerde "dört gösterge hariç" duyarlılığı** | Önerim |
| B. Ampirik logit kullanan analizlerden (DiD'nin logit düzey yanıtı) birincilde çıkarılır | Daha temiz DiD; ama karar şimdiden bir alt kümeyi dışlar |
| C. Tamamen dışarıda | Karbapenem direnci H2 için önemli; kayıp büyük |

### Karar 6 · Çoklu evren çatalları
Rehber hipotez başına en tartışmalı 3–4 çatalı seçmeyi önerir. Önerim:

| Hipotez | Çatallar ve düzeyleri |
|---|---|
| Bozulma | Test başlangıcı (2017 / 2019 / 2020–2021 hariç) · küçük N eşiği (yok, model ağırlıklandırır / N ≥ 20 / iki yılda da N ≥ 30) · kompozisyon kontrolü (yok / log N / olaylı ülke–yıllar dışarıda) · model ailesi (Bayesçi / karma model) |
| H1 | H1 yöntemi (kademeli DiD / karma model etkileşimi / makalenin ayrı parametreleri) · yanıt ölçeği (z² / logit düzey) · kompozisyon kontrolü · test başlangıcı |
| H2 | COVID göstergesi (Eurostat aşırı ölüm / ECDC yoğun bakım) · COVID dönemi (2020–2021 / 2020–2022) · kompozisyon kontrolü · yanıt ölçeği |
| H3 | Ayrışma tanımı (eğim farkı / kırılma / ortak hareketten kopma) · küçük N eşiği · kompozisyon kontrolü · model ailesi |
| GLASS tekrarı (H2, H3) | İlaç → grup eşleme kuralı (temsilci ilaç / en dirençli ilaç) |

Rehberin aday listesindeki "kaynak" çatalı (yalnız ATLAS / ATLAS + GLASS) uygulanmaz, çünkü GLASS ayrı tekrar olarak kararlaştırıldı. "Sağlam" denebilmesi için kaç birleşimde aynı yön gerektiği 6. adımda yazılır.

| Seçenek | Not |
|---|---|
| **A. Yukarıdaki çatallar** | Önerim |
| B. Değiştirmek istediğin çatallar | Formda yaz |

---

## 9. Bu adımda karar verilmeyenler (6. adımda, ön kayıtta)
- Her hipotezin kesin H0 / H1'i, testi, α'sı ve karar kuralı. Taslaklar kurgu belgesi Bölüm 8'de.
- Eşdeğerlik sınırı, kırılma yılları, ülke başına geçiş yılları, COVID dönemi ve göstergesi, ayrışma tanımının eşikleri, metaveri kuralları (kurgu belgesi Bölüm 7).
- Bayesçi modelin önselleri (Paket 1 seçilirse).
- Etkilenen ilaç–bakteri çiftleri listesi (EUCAST ve EARS-Net sürüm notlarından, veriden değil).
- "Sağlam" kuralı, "tekrar tuttu" ölçütü, güç yetmezse ülke aktarma kuralı.
- H1 çıkarımında CR2 mi wild bootstrap mı birincil: rehberde iki ifade var (kurgu belgesi 8.2).

---

## 10. Teknik not: paketler
Seçilen yolların R paketleri henüz kurulu değil (glmmTMB, fixest, did, clubSandwich vb.; Paket 1 için ayrıca Stan / CmdStan). Kurulum ve `renv` ile sürüm kilidi 6. adımda, kilitten önce yapılır. Kurulum için ayrıca onayını isteyeceğim.

---

## 11. Karar formu

| # | Karar | Önerim | Senin kararın |
|---|---|---|---|
| 1 | Ana paket | A: Paket 1 (Bayesçi temel model) + karma model yardımcı + makale modeli köprü | |
| 2 | Tamamlayıcı aileler | Permütasyon ekle; çok değişkenli ikincil ekle; zaman serisi ve makine öğrenmesi yok | |
| 3 | Eğitim başlangıcı | A: 2005; 2015–2016 iç doğrulama dilimi | |
| 4 | *Acinetobacter* | A: kalır, işaretlenir, hariç duyarlılık | |
| 5 | R = 0 ağırlıklı dört gösterge | A: kalır, logit analizlerinde hariç duyarlılık | |
| 6 | Çoklu evren çatalları | A: Bölüm 8'deki liste | |

Kararların sonra kurgu belgesinin 6., 7. ve 11. bölümlerine işlenir; ardından 6. adıma (ön kayıt ve kilit) geçilir.
