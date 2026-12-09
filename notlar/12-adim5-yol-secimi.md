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
| Tipik değişim de örnekleme hatasından büyük: medyan z² 0,58–1,40, yalnız örnekleme hatasında beklenen 0,455'in 1,3–3,1 katı (yaygın aşırı yayılım). Buna ek olarak bazı göstergelerde kalın kuyruk var: ortalama / medyan z² ölçeklenmiş ki-karede 2,2 olmalı; 18 göstergede 1,6–2,5, 6 göstergede 2,7–3,3, 3 göstergede 4,2–4,8 (*E. faecalis* aminopenisilin, *S. pneumoniae* penisilin, MRSA) | Aşırı yayılım bütün göstergeler için; uç değişimlere dayanıklılık (kalın kuyruklu hata, permütasyonlu sağlamlık testleri, uç ülke–yıllar dışarıda duyarlılık) belirli göstergeler için gerekli |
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
1. **Temel model Bayesçi yerel düzey.** Araştırmanın kendisi yıllar arası değişkenliğin yapısı hakkında. 4. adım yaygın aşırı yayılım (tipik değişim de örnekleme hatasından büyük), bazı göstergelerde buna ek kalın kuyruk ve doğrusal olmayan eğilimler gösterdi. Bu yapıyı en doğrudan taşıyan model bu.
2. **Karma model (Paket 2'nin temel modeli) yardımcı.** Bozulma testi onun z'leriyle de tekrarlanır (ayrı duyarlılık analizi). Çoklu evrende Bayesçi model ağır olduğu için evrenin hızlı tahmincisi bu model olur; rehber ağır modelleri çatal düzeyi olarak değil ayrı duyarlılık olarak almayı önerir.
3. **Makalenin modeli köprü.** Makalenin sayılarıyla betimsel karşılaştırma için; hipotez testi için değil.

Hipotez testlerinin hepsi frekansçı kalır: DiD, LRT, Holm. Bu, kurgu belgesindeki hipotez taslağıyla ve "gerçek hipotez testi" kararınla uyumlu. Bayesçi model yalnız tahmini ve z'leri üretir; kendi sonsal olasılıklarıyla hipotez kararı verilmez (kural 3).

**Paket 2'yi seçmen için iyi nedenler:** tek bir çıkarım dili istiyorsan, hesap yükünü azaltmak istiyorsan ya da Bayesçi önsellerin savunusunu raporda taşımak istemiyorsan. Bu durumda Bayesçi model duyarlılık analizi olarak kalabilir.

---

## 8. Kararlar

**Nasıl okunur.** Her karar aynı düzende:
1. **Soru.**
2. **Seçenekler tablosu.** Her seçenek için:
   - Ne yapılacağı.
   - Rehbere göre yorumu.
   - Betimsel veriye göre yorumu.
   - **Seçersen sonucu:** analizde neyin değişeceği, neyin kazanılıp neyin kaybedileceği.
3. **Önerim** ve tek cümlelik gerekçesi.
4. **Dayanak:** önerinin dayandığı sayılar ve dosyaları.

İşaretler: ✓ uygun, ~ kısmen uygun, ✗ uygun değil.

---

### Karar 1 · Ana paket: temel model hangisi olacak?

**Soru.** Eğitim döneminde kurulacak, tahmin ve standartlaştırılmış hata (z) üretecek model hangisi? H1, H2 ve H3'ün testleri üç seçenekte de büyük ölçüde aynı (Bölüm 7). Asıl fark temel modelde.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Paket 1.** Bayesçi hiyerarşik binom yerel düzey modeli. Kalıcı ve geçici değişim ayrı. Geçici hata kalın kuyruklu, varyanslar patojen–grup başına. Karma model yardımcı, makale modeli köprü | ✓ Rehberin varsayılanı | ✓ Yaygın aşırı yayılımı (ayrı geçici ve kalıcı varyans), bazı göstergelerdeki kalın kuyruğu (kalın kuyruklu geçici hata) ve doğrusal olmayan eğilimleri doğrudan taşır | Araştırma sorusu (değişkenliğin yapısı) kalıcı ve geçici varyans olarak doğrudan kestirilir. Stan / CmdStan kurulur; bir model çalışması saatler sürebilir. Önseller ön kayıtta yazılıp savunulur. Raporda iki çıkarım dili olur: temel model Bayesçi, hipotez testleri frekansçı. Benzetimde Bayesçi kalibrasyon birkaç yüz tekrarla sınırlı. Çoklu evrende hızlı model olarak karma model kullanılır |
| **B** | **Paket 2.** Beta-binom karma model (ülke ve seriye rastgele düzey ve eğim). Dispersiyon patojen–grup başına. Bayesçi model duyarlılık | ✓ Ek C'de geçerli. Seçim ölçütüne göre "ders kapsamı öndeyse" yol | ~ Yaygın aşırı yayılım dispersiyonla taşınır. Bazı göstergelerdeki kalın kuyruk tek dispersiyonla zayıf taşınır. Tahmin için doğrusal eğilim varsayar; seriler doğrusal değil | Her şey tek dilde (p-değeri, GA, Holm), hızlı, benzetimde ≥ 1000 tekrar kolay. Kalıcı ve geçici değişim ayrılmaz. **Risk:** doğrusal eğilimle tahmin iç doğrulama diliminde "iyi model" kuralını geçemezse rehber gereği sonuçlar keşifsel raporlanır |
| **C** | **Paket 3.** Makalenin varyans modeli; birim yıllar arası değişim çifti | ~ Geçerli, ama farkların farkı ve sentetik kontrolle birleşemez | ✗ Değişim çiftleri örtüşür. R = 0 ağırlıklı göstergelerde değişimlerin %24–49'u tanımsız | Sonuçlar makaleyle birebir karşılaştırılır. H1 ve H2 nedensel değil betimsel sınanır. Doğrulayıcı tasarımın en güçlü kısmı (farkların farkı) kaybolur |

**Önerim: A.** Rehber ve betimsel veri aynı yönde; araştırma sorusunu en doğrudan taşıyan model.

**Dayanak.**
- Ortalama z² 1,2–5,2 (beklenen 1); medyan z² 0,58–1,40 (beklenen 0,455): yaygın aşırı yayılım (`D5a`).
- Ortalama / medyan z² (beklenen 2,2): 3 göstergede 4,2–4,8, yani bu göstergelerde ek kalın kuyruk; en büyük |z| 12,5 (`D5a`, `D7`).
- Ayar 2'nin (varyanslar patojen–grup başına) dayanağı rehberin modelidir ("türe göre"). İlk sürümde gerekçe olarak verilen "seri içi / binom" oranları (*E. coli*'de 4,8–6,1) gruplar arasında karşılaştırılamaz: oran izolat sayısıyla büyür. Bu gerekçe düşürüldü. **Toplamsal ölçüyle yeniden değerlendirildi (09.12.2026):** seri içi fazla varyansın medyanı (logit) çoğu göstergede 0,02–0,27, *E. coli* 3. kuşak sefalosporinde 0,53. Yıllık logit değişimin fazla varyansı (N ≥ 30) 0,004–0,40 (`D3`, `D5d`). Gruplar arasında fark var; Ayar 2 artık betimsel olarak da destekleniyor.
- Doğrusal olmayan eğilimler: Rapor 01, Şekil 4.

---

### Karar 2 · Tamamlayıcı aileler eklenecek mi?

**Soru.** Ana testlerin yanına varsayımsız (permütasyon) ve çok değişkenli analizler eklensin mi?

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Permütasyon** H1, H2 ve H3'ün yanında. **Çok değişkenli** analiz bozulma ve H3 için ikincil ve keşifsel. Zaman serisi ve makine öğrenmesi yok | ✓ "Varsayımlara güvenmiyorsan permütasyon"; "hocanın önerisi: çok değişkenli ikincil" | ✓ Kalın kuyruk ve beş ülkeye toplanmış uç değişimler permütasyonu gerekli kılar. Çok değişkenli analiz anlamlı (ortak eğilimler) ama eksik hücre ataması ister | Her birincil testin yanında dağılım varsayımı olmayan ikinci bir p-değeri olur; ikisi aynıysa dayanak güçlenir. Makalenin "tür içi ortak hareket" bulgusuyla konuşulur. Ek iş: eksik hücre ataması, faktör sayısı kuralı ön kayıtta |
| **B** | Yalnız permütasyon | ✓ Kısmen | ✓ Permütasyon için aynı gerekçe | A'nın kazanımları var ama ortak hareket sorusu ve hocanın önerisi karşılanmaz |
| **C** | Hiçbiri | ~ İzinli ama önerilmez | ✗ p-değerleri birkaç uç ülkeye duyarlı kalır, bu denetlenmez | En sade; sonuçların dağılım varsayımına bağlılığı bilinmez |

**Önerim: A.** Rehberin iki önerisi de betimsel bulgularla destekleniyor.

**Dayanak.**
- Değişimlerin %5–23'ünde |z| > 1,96; yalnız örnekleme hatasında beklenen %5.
- En büyük 50 değişimin 40'ı beş ülkede: Birleşik Krallık 11, İtalya 9, Yunanistan 7, İspanya 7, İsveç 6 (`D5a`, `D7`).
- Keşif grubunda 67 kesintili seri (`Y4`).

---

### Karar 3 · Eğitim döneminin başlangıcı ve iç doğrulama dilimi

**Soru.** Temel model hangi yıllarla kurulsun, "iyi model" kontrolü hangi yıllarda yapılsın?

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | 2005–2014 eğitim, 2015–2016 iç dilim, 2017–2025 test. "İyi model" kuralı olaylı ülke–yıllar **dahil ve hariç** raporlanır | ✓ Rehberin varsayılanı + bir ek | ✓ Dengeli panel. İç dilimdeki Birleşik Krallık 2016 olayı ayrıca görülür | Eğitim 10 yıl; bütün göstergeler aynı dönemde başlar. "İyi model" kontrolü kompozisyon olayından etkilenirse bu ayırt edilir |
| **B** | Aynı dönemler; ek yok | ✓ Rehberin varsayılanı | ~ Birleşik Krallık 2016 iç dilimde | "İyi model" kontrolü düşerse nedenin model mi kompozisyon olayı mı olduğu ayırt edilemez |
| **C** | 2000–2014 eğitim | ~ Güç yetmezse kullanılacak yedek | ✗ 2000–2004'te yalnız 12 gösterge ve 8–14 ülke; küçük hücre oranı yüksek | Eğitim 15 yıl ama panel dengesiz: bazı göstergeler 5 yıl önde başlar. Erken yılların gürültüsü temel modele girer |

**Önerim: A.**

**Dayanak.**
- 2000–2004 keşif hücrelerinin %12'si (559 / 4.730).
- Bu yıllarda *K. pneumoniae*, *P. aeruginosa*, *S. pneumoniae* ve *Acinetobacter*'de veri yok (`D1b`).
- N < 10 olan hücreler 2001'de yaklaşık %10, 2014'te yaklaşık %2 (`Y2b`).
- Birleşik Krallık 2016: MRSA N'i 2.757'den 6.717'ye (`D7`).

---

### Karar 4 · *Acinetobacter*

**Soru.** Serileri en erken 2012'de başlayan *Acinetobacter* hangi analizlerde kullanılsın?

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Temel modelde kalır (varyansları diğer Gram-negatiflerle ortak). H2'de kalır. Bozulma testi ve H3'ün **birincil** analizinde yok, duyarlılıkta var | ~ Rehberde özel kural yok; hiyerarşik bilgi paylaşımıyla uyumlu | ✓ 1–3 eğitim yılıyla kalıcı değişim kestirilemez; H2 için COVID öncesi dönem (2012–2019) yeterli | Bozulma ve H3 birincilde 26 değil 23 grupla yapılır. H2'nin "hastane kaynaklı patojenlerde daha büyük etki" öngörüsü tam sınanır. *Acinetobacter* için ayrışma iddiası yalnız duyarlılıkta |
| **B** | Her analizde kalır; kısa seri işaretlenir; hariç duyarlılık | ✓ Rehberin genel yaklaşımı | ~ Bozulma ve H3 sonuçlarına 1–3 yılla kestirilmiş seriler girer | Bütün gruplar birincilde. 3 grubun tahmin hataları belirsiz bir temele dayanır ve yanlış "bozulma" ya da "ayrışma" sinyali verebilir; benzetimde ayrıca denetlenmeli |
| **C** | Tamamen dışarıda | ✗ | ✗ | H2'nin bir öngörüsü sınanamaz |

**Önerim: A.** Rehberin genel yaklaşımı B'ye yakın. Betimsel veri, bozulma ve H3 için bu grubun eğitim bilgisinin yetmediğini gösteriyor; bu yüzden A.

**Dayanak.**
- Seri başlangıçları: 2012'de 54, 2013'te 27, 2014'te 6, 2015'te 3 seri (`atlas_seri`). 2005–2014 eğitimiyle seri başına en çok 3 yıl kalıyor.
- Seriler arası varyans logit ölçeğinde 3,1–4,3 (`D3`): bilgi büyük ölçüde ülkenin düzeyinde. (İlk sürümdeki "seri içi varyans binom düzeyinde, oran 0,6–0,9" gerekçesi düşürüldü: 1'in altındaki oranlar ampirik logit düzeltmesinin yapaylığıdır.)

---

### Karar 5 · Hücrelerinin çoğunda R = 0 olan dört gösterge

**Soru.** *E. coli* karbapenem, *E. faecalis* vankomisin, *K. pneumoniae* karbapenem ve *E. faecium* vankomisin hangi analizlerde kullanılsın?

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Binom tabanlı analizlerde (temel model, z², H3) kalır. Logit düzeyli farkların farkı analizinin **birincilinden** çıkar, duyarlılıkta var | ~ Rehber küçük ve sıfır hücreleri modelde tutar; ampirik logitin sıfırlarda zayıf olduğunu da yazar | ✓ Model temelli z R = 0'da da tanımlı; ampirik logit bu düzeyde düzeltmeye bağlı | H1 ve H2'nin logit düzey yanıtı birincilde 27 değil 23 göstergeyle. z² yanıtında, bozulmada ve H3'te 27 gösterge. Karbapenem direnci H2'de z² ve doz-yanıtla sınanır |
| **B** | Her analizde kalır; logit analizlerinde hariç duyarlılık | ✓ Rehbere en yakın | ~ *E. coli* karbapenemde ortalama logit −6; değer büyük ölçüde 0,5 düzeltmesinden gelir | Logit düzeyli farkların farkı sonucuna, düzeltmenin belirlediği dört gösterge girer. Etkisi yalnız duyarlılıkla görülür |
| **C** | Tamamen dışarıda | ✗ | ✗ Binom tabanlı analizlerde sorun yok | Karbapenem direnci tamamen kaybolur; H2'nin *K. pneumoniae* karbapenem öngörüsü sınanamaz |

**Önerim: A.**

**Dayanak.**

| Gösterge | R = 0 hücre payı | Değişimi tanımsız ardışık yıl payı |
|---|---|---|
| *E. coli* karbapenem | %61 | %49 |
| *E. faecalis* vankomisin | %56 | %44 |
| *K. pneumoniae* karbapenem | %40 | %30 |
| *E. faecium* vankomisin | %32 | %24 |

(`D2`, `D5c`) (İlk sürümdeki "*E. coli* karbapenemde seri içi varyans binom beklentisine eşit, 1,45 / 1,38" gerekçesi düşürüldü: bu oran düşük yüzdeli göstergelerde ampirik logit düzeltmesinden etkilenir ve değerlendirilemez. Sıfır hücre payı gerekçesi kalıyor.)

---

### Karar 6 · Çoklu evren çatalları

**Soru.** Her hipotezin sonucunun yol seçimine ne kadar bağlı olduğunu göstermek için hangi kararlar alternatifleriyle tekrarlansın?

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Rehberin aday listesinden hipotez başına 4 çatal (aşağıdaki tablo). **Uç değişim** çatalı eklenir. Kompozisyon olay listesine **İsveç 2009** eklenir | ✓ Hipotez başına 3–4 çatal; ağır model çatal değil | ✓ Üç göstergede ortalama / medyan z² 4,2–4,8 (beklenen 2,2) ve uçlar beş ülkede toplanmış: uç değişim çatalının gerekçesi güçlü; İsveç 2009'da N 29.191'den 8'e | Birleşim sayıları (uyumsuzlar elenmeden önce): bozulma 54, H1 54, H2 24, H3 54. Sonucun uç değişimlere bağlı olup olmadığı evrende görülür |
| **B** | Rehberin listesi; betimsel eklemeler yok | ✓ | ~ Uç değişimlerin etkisi evrende görünmez; İsveç 2009 olay sayılmaz | Bozulma ve H3'te 27'şer birleşim. Uç değişimlere duyarlılık ayrı ve dağınık raporlanır |
| **C** | Kendi listen | — | — | Formda yaz |

Önerilen çatallar (A):

| Hipotez | Çatal 1 | Çatal 2 | Çatal 3 | Çatal 4 |
|---|---|---|---|---|
| Bozulma | Test başlangıcı: 2017 / 2019 / 2020–2021 hariç | Küçük N: yok / N ≥ 20 / iki yılda da N ≥ 30 | Kompozisyon: yok / log N / olaylı ülke–yıllar dışarıda | **Uç değişim:** kalın kuyruklu hata / uç ülke–yıllar hariç |
| H1 | Yöntem: kademeli farkların farkı / karma model etkileşimi / makalenin ayrı parametreleri | Yanıt: z² / logit düzey | Kompozisyon (aynı 3 düzey) | Test başlangıcı (aynı 3 düzey) |
| H2 | COVID göstergesi: Eurostat aşırı ölüm / ECDC yoğun bakım | COVID dönemi: 2020–2021 / 2020–2022 | Kompozisyon (aynı 3 düzey) | Yanıt: z² / logit düzey |
| H3 | Ayrışma tanımı: eğim farkı / kırılma / ortak hareketten kopma | Küçük N (aynı 3 düzey) | Kompozisyon (aynı 3 düzey) | **Uç değişim** (aynı 2 düzey) |
| GLASS tekrarı | İlaç → grup eşleme: temsilci ilaç / en dirençli ilaç | — | — | — |

Bayesçi ve karma modelin karşılaştırması çatal değil, ayrı duyarlılık analizidir (rehber kuralı). Bu belgenin ilk sürümündeki "model ailesi" çatalı bu yüzden çıkarıldı.

**Önerim: A.**

**Dayanak.**
- N < 30 olan hücreler: *E. faecium* gruplarında %20–25, *Acinetobacter*'de %17, *S. pneumoniae*'da %14–15 (`Y2a`). Küçük N çatalı bu gruplarda sonucu etkileyebilir.
- İsveç 2009 (`Y5b`). En büyük 50 değişimin dağılımı (`D7`).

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

Her satırda bir harfi işaretlemen (ya da "öneri" yazman) yeterli. Seçeneklerin anlamı ve sonuçları Bölüm 8'de.

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| 1 | Ana paket | Bayesçi temel model (Paket 1) | Karma model (Paket 2) | Makale modeli (Paket 3) | **A** | [ ] A  [ ] B  [ ] C |
| 2 | Tamamlayıcı aileler | Permütasyon + çok değişkenli | Yalnız permütasyon | Hiçbiri | **A** | [ ] A  [ ] B  [ ] C |
| 3 | Eğitim dönemi | 2005; iç dilim; olaylı dahil/hariç | 2005; iç dilim | 2000 | **A** | [ ] A  [ ] B  [ ] C |
| 4 | *Acinetobacter* | Bozulma ve H3 birincilinde yok | Her yerde | Dışarıda | **A** | [ ] A  [ ] B  [ ] C |
| 5 | R = 0 ağırlıklı 4 gösterge | Logit farkların farkı birincilinde yok | Her yerde | Dışarıda | **A** | [ ] A  [ ] B  [ ] C |
| 6 | Çoklu evren çatalları | Rehber + uç değişim + İsveç 2009 | Yalnız rehber | Kendi listen | **A** | [ ] A  [ ] B  [ ] C |

Kararların sonra kurgu belgesinin 6., 7. ve 11. bölümlerine işlenir; ardından 6. adıma (ön kayıt ve kilit) geçilir.

---

## 12. Verilen kararlar (09.12.2026)

Kullanıcı altı kararın hepsinde A'yı seçti:
1. **Ana paket: Paket 1.** Temel model Bayesçi hiyerarşik binom yerel düzey modeli: kalıcı ve geçici değişim ayrı, geçici hata kalın kuyruklu, varyanslar patojen–grup başına. Beta-binom karma model yardımcı; makalenin varyans modeli köprü (yalnız betimsel karşılaştırma). Bozulma: önceden yazılı yıllarda panel Chow + varyans testi; olay çalışması ve sup-Wald. H1: kademeli farkların farkı + olay çalışması + plasebo. H2: yoğunluk farkların farkı + kesintili zaman serisi. H3: rastgele eğim varyansı LRT + huni; adaylar sentetik kontrolle. Hipotez testlerinin hepsi frekansçı (CR2 / wild bootstrap; Holm, BH, BY). Bayesçi model yalnız tahminleri ve z'leri üretir.
2. **Tamamlayıcı aileler:** permütasyon H1, H2 ve H3'ün yanında; çok değişkenli analiz bozulma ve H3 için ikincil ve keşifsel. Zaman serisi ve makine öğrenmesi yok.
3. **Eğitim dönemi:** 2005–2014 eğitim, 2015–2016 iç doğrulama dilimi, 2017–2025 test, genişleyen pencere. "İyi model" kuralı olaylı ülke–yıllar dahil ve hariç raporlanır. Güç yetmezse eğitim 2000'e çekilir (3. adım kararı).
4. ***Acinetobacter*:** temel modelde kalır (varyansları diğer Gram-negatiflerle ortak); H2'de kalır; bozulma testi ve H3'ün birincil analizinde yok, duyarlılıkta var.
5. **R = 0 ağırlıklı dört gösterge** (*E. coli* ve *K. pneumoniae* karbapenem, *E. faecalis* ve *E. faecium* vankomisin): binom tabanlı analizlerde (temel model, z², H3) kalır; logit düzeyli farkların farkı analizinin birincilinden çıkar, duyarlılıkta var.
6. **Çoklu evren çatalları:** Bölüm 8, Karar 6'daki tablo (hipotez başına 4 çatal; uç değişim çatalı dahil). Kompozisyon olay listesine İsveç 2009 eklenir. Bayesçi ve karma model karşılaştırması ayrı duyarlılık analizidir.

### 12.1 · Gerekçe düzeltmesi (09.12.2026, makale arkadaşının Rapor 01 değerlendirmesinden sonra)

**Kararlar değişmedi; bazı gerekçeler düzeltildi.**

- **z² medyanı.** Yalnız örnekleme hatasında z² bir serbestlik dereceli ki-kare dağılır; medyanı 1 değil 0,455'tir. Gözlenen medyanlar (0,58–1,40) bunun 1,3–3,1 katı. "Tipik değişim örnekleme hatası kadar, fazlalık yalnız kuyrukta" ifadesi yanlıştı. Doğrusu: aşırı yayılım yaygın, kalın kuyruk yalnız bazı göstergelerde ek olarak var. Karar 1'in gerekçesi buna göre yazıldı; Karar 6'daki uç değişim çatalının gerekçesi güçlendi.
- **Binoma oranlar gruplar arasında karşılaştırılamaz.** Oran izolat sayısıyla büyür; 1'in altındaki değerler ampirik logit düzeltmesinin yapaylığıdır. Bu oranlara dayanan üç gerekçe düşürüldü:
  - Karar 1: "*E. coli* 4,8–6,1".
  - Karar 4: "seri içi / binom 0,6–0,9".
  - Karar 5: "1,45 / 1,38".
- **Kalan gerekçeler kararları taşımaya yetiyor.** Karar 4: eğitimde en çok 3 yıl. Karar 5: sıfır hücre payları.

### 12.2 · Betimsel ekler sonrası (09.12.2026)
Betimsel betik dört ekle yeniden çalıştırıldı (kullanıcı onayıyla): N ≥ 30 alt sınırı, toplamsal ölçüler, iki sayfalık şekiller, seri içi huni. Sonuçlar kararları değiştirmiyor:
- **Aşırı yayılım ve kalın kuyruk alt sınırla da sürüyor.** N ≥ 30 ile medyan z² 0,60–1,45, yani beklenen 0,455'in 1,3–3,2 katı. Ortalama / medyan oranı yine aynı üç göstergede yüksek (*S. pneumoniae* penisilin 5,5, MRSA 4,8, *E. faecalis* aminopenisilin 4,6). Karar 1'in iki ayarı ve Karar 6'daki uç değişim çatalı korunuyor.
- **Ayar 2'nin betimsel dayanağı toplamsal ölçüyle geri geldi** (Bölüm 8, Karar 1, Dayanak).
- *E. coli* aminoglikozitteki 46'lık fazla basıklık N ≥ 30 ile 1,8'e iniyor: İsveç 2009'un tek izolatlık hücrelerinden geliyor (`D1d`).
