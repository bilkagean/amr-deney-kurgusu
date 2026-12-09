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
2. **Karma model (Paket 2'nin temel modeli) yardımcı.** Bozulma testi onun z'leriyle de tekrarlanır (ayrı duyarlılık analizi). Çoklu evrende Bayesçi model ağır olduğu için evrenin hızlı tahmincisi bu model olur; rehber ağır modelleri çatal düzeyi olarak değil ayrı duyarlılık olarak almayı önerir.
3. **Makalenin modeli köprü.** Makalenin sayılarıyla betimsel karşılaştırma için; hipotez testi için değil.

Hipotez testlerinin hepsi frekansçı kalır: DiD, LRT, Holm. Bu, kurgu belgesindeki hipotez taslağıyla ve "gerçek hipotez testi" kararınla uyumlu. Bayesçi model yalnız tahmini ve z'leri üretir; kendi sonsal olasılıklarıyla hipotez kararı verilmez (kural 3).

**Paket 2'yi seçmen için iyi nedenler:** tek bir çıkarım dili istiyorsan, hesap yükünü azaltmak istiyorsan ya da Bayesçi önsellerin savunusunu raporda taşımak istemiyorsan. Bu durumda Bayesçi model duyarlılık analizi olarak kalabilir.

---

## 8. Senden beklenen kararlar

Her kararda iki öneri ayrı yazıldı:
- **Rehberin önerisi:** Rehber 02'nin varsayılanı ya da Ek C'nin seçim ölçütü.
- **Betimsel bulgulara göre öneri:** 4. adımın sonuçlarından çıkan öneri. Sayılar `output/04_betimsel/` dosyalarından ve Rapor 01'den.

İkisi farklıysa bunu açıkça belirttim. Ardından ikisini birleştiren önerim geliyor.

### Karar 1 · Ana paket

**Rehberin önerisi.** Karma, yani Paket 1. Ek C'nin seçim ölçütleri (C13):
- Ders kapsamı öndeyse klasik karma model.
- "Ne oldu, neden?" öndeyse ekonometrik yol.
- Belirsizliği dürüstçe taşımak ve az veriyle çok şey söylemek isteniyorsa Bayesçi yol.
- Makaleyle konuşmak isteniyorsa makalenin çerçevesi.

**Betimsel bulgulara göre öneri: Paket 1, iki ayarla.**
1. *Kalın kuyruk.* Aşırı yayılım oranı 1,2–5,2, ama medyan z² 0,58–1,40. Kendi hatasına bölünmüş en büyük değişim 12,5 (`D5a`, `D7`). Beta-binom karma model bütün değişimleri tek bir ortalama yayılımla taşır: ya uç sıçramaları olağan sayar ya da tipik değişimi abartır. Yerel düzey modelinde geçici hata kalın kuyruklu bir dağılımla (Student-t) kurulabilir; tipik ve uç değişim birlikte taşınır. **Ayar 1: geçici hata kalın kuyruklu.**
2. *Gruplara göre farklı varyans.* Seri içi varyansın binom beklentisine oranı *P. aeruginosa*'da 0,9–1,1, *E. coli* 3. kuşak sefalosporin, aminoglikozit ve florokinolonda 4,8–6,1 (`D3`). **Ayar 2: kalıcı ve geçici varyanslar patojen–grup başına ayrı kestirilir** (rehberin Bayesçi modeli zaten "türe göre" der).
3. *Doğrusal olmayan eğilimler ve zikzaklar* (Rapor 01, Şekil 4). Karma model tahmin için eğilim varsayar; yerel düzey modeli varsaymaz.
4. *Ülkeler arası fark çoğu göstergede yıllar arası farktan büyük* (27 göstergenin 22'sinde; `D3`). Bu, iki pakette de ülke düzeyinde etki gerektirir; paketler arasında ayırt etmez.

**İki öneri aynı yöne gidiyor.** Betimsel bulgular rehberin önerisini destekliyor ve iki ayar ekliyor.

| Seçenek | Not |
|---|---|
| **A. Paket 1 + Ayar 1 ve 2; karma model yardımcı; makale modeli köprü** | Önerim |
| B. Paket 2. Kalın kuyruk ve grup farkı için karma modelde dispersiyon grup başına; Bayesçi model duyarlılık | Tek çıkarım dili, daha az hesap |
| C. Paket 3 | Önermiyorum |

### Karar 2 · Tamamlayıcı aileler

**Rehberin önerisi.** Bu aileler birincil olmaz.
- Varsayımlara güvenilmiyorsa her ana testin yanına permütasyon sürümü.
- Hocanın önerisi için çok değişkenli aile bozulma ve H3'te ikincil.
- Zaman serisi yalnız gösterim.
- Makine öğrenmesi yalnız keşif.

**Betimsel bulgulara göre öneri.**
- **Permütasyon: gerekli.** Değişimlerin %5–23'ünde |z| > 1,96, yani yalnız örnekleme hatası olsaydı beklenen %5'in dört katına kadar. Değişimler kalın kuyruklu ve uç değerler birkaç ülkede toplanmış: en büyük 50 değişimin 40'ı beş ülkede (Birleşik Krallık 11, İtalya 9, Yunanistan 7, İspanya 7, İsveç 6; `D7`). Normal yaklaşıma dayanan p-değerleri bu birkaç ülkeye duyarlı olur.
- **Çok değişkenli: ikincil, ama eksik hücre sorunu var.** Ülke serilerinde ortak eğilimler görülüyor (ör. *E. coli* gruplarında artış; Şekil 4); bu, ortak hareket analizini anlamlı kılar. Ancak keşif grubunda 67 kesintili seri var ve *Acinetobacter* 2012'de başlıyor (`Y4`). Analiz eksik hücreleri tamamlamayı gerektirir, bu yüzden birincil olamaz.
- **Zaman serisi: hayır.** 2005–2014 eğitimiyle seri başına en çok 10 yıl.
- **Makine öğrenmesi: hayır.** 15 ülke.

**İki öneri aynı.**

| Seçenek | Not |
|---|---|
| **A. Permütasyon ekle (H1, H2, H3); çok değişkenli ikincil ve keşifsel; zaman serisi ve makine öğrenmesi yok** | Önerim |
| B. Yalnız permütasyon | Daha sade |
| C. Hiçbiri | — |

### Karar 3 · Eğitim döneminin başlangıcı ve iç doğrulama dilimi

**Rehberin önerisi.** 2005–2014 eğitim, 2015–2016 iç doğrulama dilimi ("iyi model" kontrolü), 2017–2025 test; genişleyen pencere.

**Betimsel bulgulara göre öneri: 2005 başlangıç; iç dilimde olaylı ülke–yıllar işaretli.**
- *2005 başlangıç:*
  - 2000–2004 keşif hücrelerinin yalnız %12'si (559 / 4.730).
  - Bu yıllarda keşif grubunda 8–14 ülke var (`Y3`).
  - Yalnız 12 göstergede veri var: *E. coli*, MRSA ve enterokoklar. *K. pneumoniae*, *P. aeruginosa*, *S. pneumoniae* ve *Acinetobacter* 2005 ve sonrasında başlıyor (`D1b`).
  - Küçük hücre oranı da yüksek: 2001'de hücrelerin yaklaşık %10'unda N < 10, 2014'te yaklaşık %2 (`Y2b`).
  - 2000–2004'ü eklemek paneli gruplar ve ülkeler arasında dengesizleştirir.
- *İç dilime dikkat:* 2015–2016 dilimi Birleşik Krallık'ın 2016 laboratuvar sıçramasını içeriyor; keşif grubunda MRSA N'i 2.757'den 6.717'ye çıkıyor (`D7`; Ek 1'de bilinen olay). "İyi model" kuralı bu dilimde sınandığı için olaylı ülke–yıllar hem dahil hem hariç raporlanmalı.

**Aynı yön, bir ekle.**

| Seçenek | Not |
|---|---|
| **A. 2005 başlangıç; 2015–2016 iç dilim; "iyi model" kuralı olaylı ülke–yıllar dahil ve hariç raporlanır** | Önerim |
| B. 2005 başlangıç; rehberin dilimi, ek yok | — |
| C. 2000 başlangıç | Dengesiz panel |

### Karar 4 · *Acinetobacter*

**Rehberin önerisi.** Rehberde bu grup için özel bir kural yok. Hiyerarşik modellerde bilgi paylaşımı rehberin genel yaklaşımı. H2'nin öngörüsünde (hastane kaynaklı patojenlerde daha büyük COVID etkisi) önemli bir grup. Buna göre her analizde kalmalı.

**Betimsel bulgulara göre öneri: temel modelde ve H2'de kalır; bozulma testi ve H3'ün birincil analizinden çıkar.**
- Seriler 2012 (54 seri), 2013 (27), 2014 (6) ve 2015'te (3) başlıyor (bütün ülkeler). 2005–2014 eğitimiyle her seride en çok 3 yıl, çoğunda 1–2 yıl olur.
- *Acinetobacter*'de seriler arası varyans çok büyük (logit 3,1–4,3), seri içi varyans binom düzeyinde (oran 0,6–0,9; `D3`). Yani bilgi büyük ölçüde ülkenin düzeyinde. Hiyerarşik model ülke düzeyini 1–3 yıldan öğrenebilir, ama kalıcı değişimin varyansını öğrenemez. Bu yüzden bu grubun varyansları kendi başına değil, diğer Gram-negatiflerle ortak kestirilmeli.
- Bozulma testi ve H3 eğitim dönemindeki kalıcı değişime dayanır. 1–3 yılla "bozuldu" ya da "ayrıştı" denemez.
- H2'nin farkların farkı karşılaştırması COVID öncesini 2012–2019'dan alır, bu dönem yeterli. Bu yüzden H2'de kalır.

**İki öneri farklı.** Rehberin genel yaklaşımına göre her yerde kalır; betimsel bulgulara göre bozulma ve H3'te birincilden çıkar.

| Seçenek | Not |
|---|---|
| **A. Temel modelde kalır (varyanslar diğer Gram-negatiflerle ortak); H2'de kalır; bozulma testi ve H3'ün birincil analizinde yok, duyarlılıkta var** | Önerim (betimsel öneri) |
| B. Her analizde kalır; kısa seri işaretlenir; hariç duyarlılık | Rehberin genel yaklaşımı |
| C. Tamamen dışarıda | H2'nin bir öngörüsü sınanamaz |

### Karar 5 · Hücrelerin çoğunda R = 0 olan dört gösterge

**Rehberin önerisi.** Küçük ve sıfır hücreler sayımlarıyla modelde kalır; binom yapı bunları doğal taşır. Rehber, ampirik logitin R = 0 hücrelerinde 0,5 düzeltmesine çok bağlı kaldığını not eder.

**Betimsel bulgulara göre öneri: binom tabanlı analizlerde kalır; logit düzeyle yapılan farkların farkı analizinin birincilinden çıkar.**

| Gösterge | R = 0 hücre payı | İki yılı da sıfır olduğu için değişimi ölçülemeyen ardışık yıl payı |
|---|---|---|
| *E. coli* karbapenem | %61 | %49 |
| *E. faecalis* vankomisin | %56 | %44 |
| *K. pneumoniae* karbapenem | %40 | %30 |
| *E. faecium* vankomisin | %32 | %24 |

(`D2`, `D5c`)
- *E. coli* karbapenemde havuzlanmış oran %0,1, ortalama logit −6,05 (`D1a`). Bu düzeyde ampirik logitin değeri büyük ölçüde 0,5 düzeltmesinden gelir.
- Seri içi varyans binom beklentisine eşit (1,45 / 1,38; `D3`): bu göstergede örnekleme hatasının ötesinde bir değişim izi yok.
- Temel modelin standartlaştırılmış hatası (z) model tahminine göre hesaplandığı için R = 0 iken de tanımlı. Bozulma testi, H1'in z² yanıtı ve H3 bu göstergeleri kullanabilir.

**İki öneri kısmen farklı.** Rehber her yerde tutar; betimsel bulgular logit düzeyli farkların farkı analizinde birincilden çıkarmayı öneriyor.

| Seçenek | Not |
|---|---|
| **A. Binom tabanlı analizlerde (temel model, z², H3) kalır; logit düzeyli farkların farkı analizinin birincilinden çıkar, duyarlılıkta var** | Önerim (betimsel öneri) |
| B. Her analizde kalır; logit analizlerinde hariç duyarlılık | Rehbere en yakın |
| C. Tamamen dışarıda | Karbapenem direnci H2 için önemli |

### Karar 6 · Çoklu evren çatalları

**Rehberin önerisi.** Aday çatallar:
- Dönem bölmesi, küçük N eşiği, kompozisyon kontrolü, H1 yöntemi, yanıt ölçeği, COVID göstergesi, ayrışma tanımı, yöntem ailesi.
- "Kaynak" çatalı bizde uygulanmaz.
- Hipotez başına 3–4 çatal.
- En riskli üçü: kırılma yılı, küçük N eşiği, ayrışma eşiği.
- Ağır modeller (Bayesçi model) çatal düzeyi olmaz; ayrı duyarlılık analizi olarak yapılır.

**Önceki önerimde bir düzeltme.** Bu belgenin ilk sürümünde "model ailesi (Bayesçi / karma model)" çatalını önermiştim. Bu, rehberin son kuralına aykırı. Bayesçi ile karma modelin karşılaştırması çatal değil, ayrı bir duyarlılık analizi olmalı.

**Betimsel bulgulara göre öneri.**
- **Uç değişim çatalı ekle:** kalın kuyruklu hata ya da en büyük standartlaştırılmış değişimli ülke–yıllar dahil / hariç. Değişimler kalın kuyruklu ve uç değerler beş ülkede toplanıyor (`D7`).
- **Küçük N çatalı önemli:** N < 30 olan hücreler *E. faecium* gruplarında %20–25, *Acinetobacter*'de %17, *S. pneumoniae*'da %14–15 (`Y2a`). "İki yılda da N ≥ 30" düzeyi bu grupların önemli bir kısmını düşürür.
- **Kompozisyon çatalındaki olay listesine İsveç 2009'u ekle:** toplam N 29.191'den 8'e düşüyor (`Y5b`). Fransa 2023, Yunanistan 2019 ve Birleşik Krallık 2016 zaten listede.
- **Yanıt ölçeği çatalı önemli:** R = 0 ağırlıklı göstergelerde logit düzeyi ile z² farklı sonuç verebilir (Karar 5).

Önerilen çatallar:

| Hipotez | Çatallar ve düzeyleri |
|---|---|
| Bozulma | Test başlangıcı (2017 / 2019 / 2020–2021 hariç) · küçük N eşiği (yok, model ağırlıklandırır / N ≥ 20 / iki yılda da N ≥ 30) · kompozisyon kontrolü (yok / log N / olaylı ülke–yıllar dışarıda) · uç değişim (kalın kuyruklu hata / uç ülke–yıllar hariç) |
| H1 | H1 yöntemi (kademeli farkların farkı / karma model etkileşimi / makalenin ayrı parametreleri) · yanıt ölçeği (z² / logit düzey) · kompozisyon kontrolü · test başlangıcı |
| H2 | COVID göstergesi (Eurostat aşırı ölüm / ECDC yoğun bakım) · COVID dönemi (2020–2021 / 2020–2022) · kompozisyon kontrolü · yanıt ölçeği |
| H3 | Ayrışma tanımı (eğim farkı / kırılma / ortak hareketten kopma) · küçük N eşiği · kompozisyon kontrolü · uç değişim |
| GLASS tekrarı (H2, H3) | İlaç → grup eşleme kuralı (temsilci ilaç / en dirençli ilaç) |

Bayesçi ve karma modelin karşılaştırması çatal değil, ayrı duyarlılık analizidir.

| Seçenek | Not |
|---|---|
| **A. Yukarıdaki çatallar; olay listesine İsveç 2009 eklenir** | Önerim (rehber + betimsel) |
| B. Rehberin listesi, betimsel eklemeler olmadan | — |
| C. Değiştirmek istediğin çatallar | Formda yaz |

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

| # | Karar | Rehberin önerisi | Betimsel bulgulara göre öneri | Önerim | Senin kararın |
|---|---|---|---|---|---|
| 1 | Ana paket | Paket 1 (karma) | Paket 1 + kalın kuyruklu geçici hata + grup başına varyans | A | |
| 2 | Tamamlayıcı aileler | Permütasyon; çok değişkenli ikincil | Aynı (permütasyon gerekli; çok değişkenlide eksik hücre sorunu) | A | |
| 3 | Eğitim başlangıcı | 2005; 2015–2016 iç dilim | Aynı + iç dilimde olaylı ülke–yıllar dahil/hariç | A | |
| 4 | *Acinetobacter* | Her yerde kalır | Temel model ve H2'de kalır; bozulma ve H3 birincilinden çıkar | A (betimsel) | |
| 5 | R = 0 ağırlıklı dört gösterge | Her yerde kalır | Binom tabanlıda kalır; logit düzeyli farkların farkı birincilinden çıkar | A (betimsel) | |
| 6 | Çoklu evren çatalları | Rehberin aday listesi, hipotez başına 3–4 | + uç değişim çatalı; olay listesine İsveç 2009 | A | |

Kararların sonra kurgu belgesinin 6., 7. ve 11. bölümlerine işlenir; ardından 6. adıma (ön kayıt ve kilit) geçilir.
