# Ön kaydı açıklamalı okuma kılavuzu

*10.12.2026 · `on-kayit/on_kayit.md` sürüm 0.7 için. Hiçbir hesap yapılmadı.*

**Bu belge ne?** Ön kaydı bölüm bölüm basit bir dille anlatır. Her parçanın literatürde bir karşılığı olup olmadığını da gösterir.

**Ne değil?** Ön kaydın yerine geçmez. Bağlayıcı metin yalnız `on-kayit/on_kayit.md`'dir. İkisi çelişirse ön kayıt geçerlidir ve çelişki bana bildirilir.

**Nasıl okunur?** Ön kaydı ve bu belgeyi yan yana açman yeterli. Ön kaydın her bölümüne karşılık burada aynı numaralı bir bölüm var. Her bölüm dört parçadan oluşuyor:
- **Ne diyor:** bölümün içeriği, teknik terim olmadan.
- **Neden:** bu seçimin gerekçesi.
- **Literatürde:** bölümün dayandığı yayımlanmış yöntem ve kaynak. Parantez içindeki [L…] numaraları sondaki kaynak listesine bakar.
- **Durum:** her parçanın literatürle ilişkisi üç etiketten biriyle gösterilir.

| Etiket | Anlamı |
|---|---|
| 🟢 **Standart** | Yöntem literatürde olduğu gibi kullanılıyor |
| 🟡 **Uyarlama** | Literatürdeki bir yöntem bu veriye uyarlanmış (ör. başka bir yanıt değişkenine uygulanmış) |
| 🔴 **Bu çalışmaya özgü** | Literatürde doğrudan karşılığı yok; bu çalışmada, rehberlere dayanarak kararlaştırılmış bir kural ya da eşik |

🔴 etiketi "yanlış" demek değil. Bu kuralları, yazarken savunabilmen gereken yerler olarak oku. Belgenin sonunda hepsi tek bir tabloda toplandı (Bölüm C).

---

## A. Büyük resim: araştırma tek paragrafta

Avrupa'nın 30 ülkesinde, her yıl kandan izole edilen bakterilerin belli ilaçlara ne oranda dirençli olduğu ölçülüyor (ATLAS / EARS-Net verisi). Bu çalışma şunu soruyor: **Bu oranların yıldan yıla oynaması öngörülebilir mi, yoksa bazı yıllardan sonra öngörülemez hale mi geldi? Geldiyse neden?** Bunun için önce, 2005–2014 verisiyle her serinin gelecek yılını tahmin eden bir model kuruluyor ve dondurulup bir daha değiştirilmiyor. Sonra modelin 2017–2025'te ne kadar şaşırdığına bakılıyor; şaşırma ölçüsünün adı z². Üç olası neden sınanıyor:
- **H1:** laboratuvarların "dirençli" sayma kuralı (EUCAST standardı) değişti;
- **H2:** COVID;
- **H3:** bazı ülkeler Avrupa'nın ortak gidişinden ayrıldı.

Bir rakip açıklama da hep kontrol ediliyor: **H_D**, yani ölçen laboratuvarların ve hastaların değişmesi.

**Neden bu kadar sıkı kurallar var?** Bu veriyle daha önce bir makale yazıldı ve bulguları biliniyor. Aynı veride "ne bulacağını bilerek" analiz yapmak yanlış pozitif riskini çok artırır [L1, L2, L3]. Bu yüzden:
- ülkeler kurayla ikiye bölündü: 15 keşif, 15 doğrulama;
- bütün kararlar doğrulama verisi görülmeden yazılıyor (ön kayıt);
- sonuç yalnız hiç bakılmamış doğrulama ülkelerinden raporlanıyor.

**İş akışı (ön kayıt Bölüm 14):**
1. Kilit.
2. Temel model (yalnız keşif ülkeleri, 2005–2014).
3. Benzetim: yöntemler yapay veride sınanır.
4. Doğrulama verisinin açılması.
5. Ölçüm denetimleri.
6. H_A.
7. H1, H2, H3 ve H_D.
8. GLASS tekrarı.
9. Çoklu evren ve rapor.
10. 2026–2027 tahmini.

---

## B. Sözlük: ön kayıtta en sık geçen terimler

| Terim | Basit anlamı |
|---|---|
| **Seri** | Bir ülkede bir bakteri–ilaç grubunun yıllar boyunca direnç oranı (ör. İtalya, *K. pneumoniae* karbapenem). Çalışmanın temel birimi |
| **Hücre** | Bir serinin bir yılı. İçinde iki sayı var: test edilen izolat sayısı **N** ve dirençli çıkan **R** |
| **Grup** | Bakteri × ilaç sınıfı (ör. *E. coli* karbapenem). ATLAS'ta 26 grup var |
| **Logit** | Oranı (0–1 arası) eksi sonsuzdan artı sonsuza açan dönüşüm: log(p / (1 − p)). Oranlar 0 ve 1'e yakınken değişimleri karşılaştırılabilir kılar |
| **Örnekleme hatası** | Az izolat sayıldığında oranın sırf şansla oynaması. N küçükse büyüktür |
| **Aşırı yayılım** | Gözlenen oynamanın örnekleme hatasından büyük olması. Bu veride yaygın (4. adım) |
| **Kalın kuyruk** | Çok büyük sapmaların normal dağılımın beklediğinden sık görülmesi |
| **Bir adım ileri tahmin** | Bu yılın oranını yalnız geçen yıla kadarki verilerle tahmin etmek |
| **z** | (gözlenen − tahmin) / tahminin belirsizliği. Modelin "ne kadar şaşırdığı". Model doğruyken z'lerin çoğu −2 ile +2 arasındadır |
| **z²** | z'nin karesi. Model doğruyken ortalaması 1'dir; büyürse model bozuluyor demektir. Çalışmanın ana yanıt değişkeni |
| **Kapsama** | Gözlemlerin %95 tahmin aralığının içine düşme oranı. Model doğruyken yaklaşık %95 olmalı |
| **Sonsal / önsel** | Bayesçi modelde parametre hakkında veriden önceki (önsel) ve veriden sonraki (sonsal) inanç dağılımı |
| **Küme** | Gözlemlerin bağımlı olduğu birim; burada ülke. Aynı ülkenin serileri birbirine benzer, bağımsız sayılamaz |
| **CR2** | Küme sayısı azken (burada 15 ülke) standart hatayı doğru hesaplayan yöntem |
| **Sabit etki** | Her ülke, seri ya da yıl için modele ayrı bir sabit koymak; o birimin kendine özgü düzeyini ayıklar |
| **Rastgele etki** | Birimlerin farklarının bir dağılımdan geldiğini varsaymak; farkların büyüklüğünü (varyansını) kestirir |
| **Holm / BH / BY** | Çok sayıda test yapınca yanlış pozitif riskini denetleyen düzeltmeler. Holm en katı, BY bağımlı testler için |
| **TOST** | Eşdeğerlik testi: "fark yok" demek yerine "fark önceden belirlenmiş küçük bir aralığın içinde" diye sınar |
| **Farkların farkı (DiD)** | Etkilenen ve etkilenmeyen gruplarda önce–sonra farklarını karşılaştırmak |
| **Kohort** | Aynı yılda değişikliğe uğrayan gruplar (2019 kohortu, 2020 kohortu) |
| **Ön trend** | Değişiklikten önceki yıllarda etkilenen ve kontrol gruplarının zaten farklı gidip gitmediği |
| **Plasebo testi** | Değişiklik olmayan bir yıla ya da gruba sahte müdahale verip etki "bulunmadığını" göstermek |
| **Kompozisyon** | Ölçenlerin ve ölçülenlerin değişmesi: yeni laboratuvarlar, farklı hastaneler, kapsama değişimi |
| **Çoklu evren** | Analiz seçeneklerinin bütün makul birleşimlerinde sonucu tekrarlamak (`notlar/25`) |

---

## Ön kaydın bölümleri

### 0. Kilit bilgisi

**Ne diyor:** Ön kayıt kilitlendiğinde dosyanın parmak izi (SHA-256), tarihi ve git etiketi buraya yazılacak. Paket sürümlerinin dosyası (`renv.lock`) şimdiden kilitli.

**Neden:** Sonradan değiştirilmediğini herkesin doğrulayabilmesi için. Tek bir harf değişse parmak izi tamamen değişir.

**Literatürde:** Ön kaydın zaman damgalı ve değiştirilemez olması, ön kayıt literatürünün temel şartı [L1]. Normalde OSF gibi bir kamu kaydına konur. Burada kayıt git etiketi ve SHA-256 ile tutuluyor (`notlar/13`, Karar 5A).

**Durum:** 🟢 Standart (zaman damgası). 🟡 Kamu kaydı yerine git kullanılması bir uyarlama; raporda sınırlılık olarak yazılır.

---

### 1. Amaç, sorular ve tasarım türü

**Ne diyor:** Çalışma **doğrulayıcı**dır: hipotezler, testler ve karar kuralları sonuçlar görülmeden yazılır. Beş soru var:

| Soru | Basitçe |
|---|---|
| **H_A** (ön koşul) | 2014'e kadarki verilerle kurulan model, belli bir yıldan sonra belirgin biçimde daha mı kötü tahmin ediyor? |
| **H1** | Bu bozulma "dirençli" sayma kuralının değiştiği bakteri–ilaç gruplarında mı oldu? |
| **H2** | COVID tahmin hatasını büyüttü mü, ve COVID'in ağır olduğu ülkelerde daha mı çok? |
| **H3** | Bazı ülkeler bazı serilerde Avrupa'nın ortak gidişinden kalıcı olarak ayrıldı mı? |
| **H_D** (rakip) | Görülen her şey sadece ölçenlerin değişmesinden mi kaynaklanıyor? |

Rapor dili de önceden sabit: "kanıtlandı" denmez, "verilerle uyumlu ve rakip açıklamalar dışlandı" denir.

**Neden:** Gözlemsel veride nedensellik kesin kanıtlanamaz; ancak rakip açıklamalar elenebilir. Ayrıca "anlamlı değil" sonucu "etki yok" demek değildir.

**Literatürde:**
- Doğrulayıcı ve keşifsel araştırma ayrımı ön kaydın temel gerekçesidir [L1, L3].
- "Rakip açıklamaları dışla" yaklaşımı yarı deneysel tasarım geleneğinden gelir [L4].
- "Anlamsız ≠ etki yok" ilkesi ve bunun yerine eşdeğerlik testi kullanılması [L18].

**Durum:** 🟢 Standart.

---

### 2. Ön kaydın yeri ve körlük beyanı

**Ne diyor:**
- Rehber ön kaydı en başa koyar; burada 6. adımda yapılıyor. Bu bir **sapma** olarak kayıtlı.
- Kilitten önce neyin görüldüğü tek tek listelenir: keşif ülkelerinin eski yılları, metaveri, makalenin bulguları ve kazayla görülen iki GLASS hücresi.
- Görülen iki çiftin Hollanda ve Almanya'daki serileri, doğrulama ülkelerinde oldukları için H1'in doğrulama testinden çıkarılır.

**Neden:** Ön kayıt geç yapılınca dürüstlüğün tek yolu neyin görüldüğünü açıkça yazmaktır. Görülmüş bir veri "doğrulama" sayılamaz.

**Literatürde:**
- Mevcut veriyle yapılan ön kayıtta "veriye ne kadar erişildi" beyanı önerilir [L1].
- Veriyi keşif ve doğrulama olarak ikiye bölmek, ekonomi ve siyaset bilimindeki "bölünmüş örneklem" yaklaşımıdır [L5].

**Durum:** 🟢 Standart (görülenler beyanı). 🟡 Ülke düzeyinde bölme, bölünmüş örneklem yaklaşımının panel veriye uyarlanması.

---

### 3. Veri

**Ne diyor:**
- **Ana veri ATLAS'tır.** GLASS'ın Avrupa dışı kısmı **tekrar** için (aynı sonuç başka bir veri kaynağında da çıkıyor mu); Avrupa kısmı yalnız iki kaynağın **uyum kontrolü** için.
- **Birim:** seri, yani ülke × bakteri–ilaç grubu. **Gözlem:** her yılın R ve N sayıları. Yüzde değil, ham sayılar kullanılır.
- **Küçük hücreler atılmaz;** modelde sayımlarıyla kalır. Atmak sistematik bir eksiklik yaratır.
- **Makalenin %5–70 filtresi** birincilde kullanılmaz.
- **Ampirik logit:** logit((R + 0,5) / (N + 1)). R = 0 olsa bile logit hesaplanabilsin diye 0,5 eklenir.
- **Özel gruplar:**
  - *Acinetobacter*: serileri 2012'de başlıyor, bu yüzden bazı birincil testlerden çıkıyor.
  - R'si çoğu yıl 0 olan dört gösterge: logit düzey analizinde sorunlu.
  - Birleşik Krallık: 2020 sonrası EARS-Net'ten ayrıldı.
  - Lihtenştayn: yalnız 2022–2025 verisi var.
- **Dış listeler:**
  1. hangi grupların kuralı değişti;
  2. EUCAST'a geçiş yılları;
  3. hangi bakteriler hastane kaynaklı;
  4. ülkelerin COVID yükü;
  5. laboratuvar ve kapsam bilgisi (metaveri).

  Hepsi kilitlenir.

**Neden:**
- Ham sayılar, oranın belirsizliğini (N'e bağlı) modelin içinde taşır.
- Filtre ve atma, sonuç değişkenine bağlı seçim yaratır.

**Literatürde:**
- Binom sayımlarla modelleme ve küçük hücreleri atmamak, GLMM literatüründe standarttır [L6]. Eksik veriyi rastgele olmayan biçimde yaratmanın yanlılığı da bilinir [L7].
- Ampirik logit için 0,5 eklemek klasik bir düzeltmedir (Cox ve Haldane'den beri) [L8].
- **AMR'ye özgü:** standart değişikliklerinin raporlanan direnç oranlarını değiştirdiği gösterilmiş. CLSI'den EUCAST 2011'e geçişte bazı ilaç–bakteri çiftlerinde dirençli oranı kabaca iki katına çıkmış [L9]. EUCAST 2019'da "I" kategorisinin tanımını değiştirdi [L10]. Bu çalışmanın H1'i bu bilinen mekanizmaya dayanıyor.
- Hastane kaynaklı enfeksiyon payı listesi Cassini ve ark. 2019'dan alınıyor [L11].

**Durum:**
- 🟢 Standart: sayım modelleme ve küçük hücrelerin tutulması.
- 🟡 Uyarlama: Cassini sınıflamasıyla bakteri–ilaç gruplarının "hastane" ya da "toplum" diye ayrılması.
- 🔴 Bu çalışmaya özgü: Liste 1'in L1–L2 kuralları, yani "etkilenen" ve "kısmen etkilenen" grup tanımı. EUCAST tablolarından bu çalışmada türetildi; literatürde hazır bir sınıflama yok.

---

### 4. Zaman ve ülke ayrımı

**Ne diyor:**

| Dönem | Yıllar | Rolü |
|---|---|---|
| Eğitim | 2005–2014 | Model kurulur |
| İç doğrulama | 2015–2016 | Modelin "iyi" olup olmadığı burada sınanır |
| Test | 2017–2025 | Hipotezler burada sınanır |

- Ülkeler kurayla ikiye bölündü: 6 tabaka (bölge × büyüklük), tohum 20261208. Keşif grubu modeli kurmak ve ayarları yapmak için; doğrulama grubu sonuç için.
- Kura dengesiz çıktı: doğrulama grubundaki ülkeler daha büyük. Bölme korunuyor ve log N her modelde kontrol değişkeni.
- Benzetim gücün yetmediğini gösterirse önce eğitim 2000'den başlatılır. Yine yetmezse bölme bırakılır ve sonuçlar "keşifsel" etiketlenir.

**Neden:**
- Tahmin modelleri kendi kurulduğu veride hep iyi görünür. Gerçek sınav, hiç görmediği yıllarda ve ülkelerdedir.
- Tabakalı kura, iki grubun benzer olmasını sağlar.

**Literatürde:**
- Eğitim, doğrulama ve test ayrımı tahmin değerlendirmesinde standarttır [L12]. "Genişleyen pencere" (her yıl o güne kadarki veriyle tahmin) da öyle [L12].
- Tabakalı rastgele bölme deney tasarımında standarttır.
- Ülke düzeyinde bölme bölünmüş örneklem literatürüne uyar [L5].

**Durum:** 🟢 Standart. 🔴 Yedek kural (önce 2000, sonra keşifsel), rehberin yedeğinden türetilmiş bu çalışmaya özgü bir sıra.

---

### 5. Temel model

Ön kaydın en teknik bölümü. Model üç katmandan oluşuyor:

**Ne diyor:**

1. **Sayım katmanı:** R dirençli izolat, N test edilen izolattan binom dağılımla gelir. Az izolatta oran şansla oynar.
2. **Gerçek oran iki parçadan oluşur:**
   - **Kalıcı düzey (μ):** her yıl bir önceki yılın düzeyine bir eğilim (δ) ve kalıcı bir şok (η) eklenir. Bugün olan değişim gelecek yıllara taşınır.
   - **Geçici sapma (ε):** o yıla özgü, ertesi yıl kaybolan bir oynama. **Student-t** dağılır: arada bir çok büyük sapmalara izin verir (kalın kuyruk).
3. **Hiyerarşi:** eğilim üç parçanın toplamı: grup ortalaması + ülke sapması + seri sapması. Varyanslar her bakteri–ilaç grubu için ayrı, ama birbirine "çekilir": az verili grup, diğerlerinden bilgi ödünç alır.

**Önseller:** hepsi "zayıf bilgili", yani veriye bakmadan konmuş ve geniş. Örneğin ν ~ Gamma(2; 0,1) t dağılımının kuyruk kalınlığını belirler. ν > 2 kesilmesi, varyansın sonlu olması (z tanımlanabilsin) içindir.

**Kestirim:** Stan ile; 4 zincir × 1000 + 1000 yineleme. Yalnız keşif grubu, 2005–2014.

**Yakınsama kuralı:** R̂ < 1,01, ESS > 400, ıraksama 0.
- **R̂:** zincirlerin aynı yere varıp varmadığı.
- **ESS:** etkin örneklem büyüklüğü.
- **Iraksama:** örnekleyicinin takıldığı yer.

Sağlanmazsa önce ayar sıkılaştırılır, sonra yineleme artırılır. Yine olmazsa yedek modele geçilir.

**5.2 Dondurma ve z:** Model parametreleri 2014 sonsalından alınır ve bir daha değişmez. Her seri, her yıl için yalnız o yıla kadarki gözlemleriyle tahmin edilir. Bu hesap **parçacık süzgeci** ile yapılır: 200 parametre çekilişi × 1000 "parçacık" (olası düzey yolları). Sonra z hesaplanır.

**5.3 "İyi model" kuralı:** 2015–2016'da, keşif ülkelerinde dört şartın **hepsi** sağlanmalı:

| Şart | Ne sınar | Basitçe |
|---|---|---|
| MASE < 1 | Doğruluk | Model, "geçen yılın değeri" tahmininden daha az hata yapıyor mu? |
| Diebold-Mariano | Üstünlük | Model naif tahminden ve doğrusal eğilimden anlamlı olarak daha iyi mi? |
| Mincer-Zarnowitz | Yansızlık | Tahminler sistematik olarak yüksek ya da düşük mü? (gözlenen = a + b × tahmin; a = 0, b = 1 olmalı) |
| Kapsama + Kupiec + Christoffersen | Aralıkların doğruluğu | %95 aralıklar gerçekten ~%95 mi tutuyor, ve ıskalar yıllara rastgele mi dağılıyor? |

**5.4 Yedek:** Bayesçi model kuralı geçemezse, daha basit bir karma model (beta-binom GLMM) denenir. O da geçemezse bütün sonuçlar "keşifsel" etiketlenir.

**Neden:**
- Araştırmanın sorusu yıllar arası oynamanın yapısıyla ilgili. Bu model oynamayı üç kaynağa ayırıyor: sayım şansı, kalıcı değişim, geçici sapma. Makalenin varyans formülü bu modelin özel bir hâli (Rehber 02, s. 10).
- Model dondurulur, çünkü hipotezler "2014'teki bilgiyle kurulan model sonra şaşırdı mı" sorusunu soruyor.
- "İyi model" kuralı şunun için var: model en başta kötüyse, sonraki "bozulma" anlamsız olur.

**Literatürde:**

| Parça | Literatür | Durum |
|---|---|---|
| Yerel düzey (rastgele yürüyüş + gürültü) modeli | Durum-uzay zaman serisi modellerinin temel modeli [L13, L14] | 🟢 |
| Binom gözlemli durum-uzay modeli | Dinamik genelleştirilmiş doğrusal modeller [L15] | 🟢 |
| Student-t geçici hata | Durum-uzay modellerinde dayanıklı (aykırı değere dayanıklı) gözlem hatası [L13] | 🟢 |
| Hiyerarşik (çekilen) varyanslar | Bayesçi hiyerarşik modeller [L16] | 🟢 |
| Varyans önselleri (yarım normal) | Hiyerarşik modellerde varyans önselleri [L16] | 🟢 |
| ν ~ Gamma(2; 0,1) | Juárez ve Steel 2010'un önerisi; Stan topluluğunun varsayılan önerisi [L17] | 🟢 |
| R̂ < 1,01, ESS > 400 | Vehtari ve ark. 2021'in önerdiği eşikler [L19] | 🟢 |
| Önsel öngörü kontrolü | Bayesçi iş akışı [L20] | 🟢 |
| Stan | [L21] | 🟢 |
| Parçacık süzgeci | Gordon, Salmond ve Smith 1993 [L22] | 🟢 |
| Parametre çekilişleri × parçacık karışımı | Parametre belirsizliğini tahmine taşımanın Bayesçi yolu | 🟡 (yaygın bir yaklaşım, ama tek bir standart kaynağı yok) |
| z = (gözlenen − tahmin ortalaması) / tahmin SS'si | Standartlaştırılmış tahmin hatası; olasılıksal tahminin kalibrasyonu [L23] | 🟢 |
| MASE | Hyndman ve Koehler 2006 [L24] | 🟢 |
| Diebold-Mariano (HLN düzeltmeli) | [L25, L26] | 🟢 |
| Diebold-Mariano'da ülke kümeli CR2 | Ülkeler arası bağımlılık için uyarlama [L32] | 🟡 |
| Mincer-Zarnowitz | [L27] | 🟢 |
| Kapsama için TOST | Eşdeğerlik testi [L18] | 🟡 (TOST'un kapsama oranına uygulanması) |
| Kupiec ve Christoffersen | Aralık tahminlerinin sınanması; risk yönetiminden [L28, L29] | 🟢 |
| Dört şartın birlikte istenmesi ("iyi model") | Rehber 02'nin kuralı | 🔴 (her şart standart; dördünün birleşimi bu çalışmaya özgü) |
| %93–97 eşdeğerlik aralığı | Rehber 02 | 🔴 |

---

### 6. H_A · Bozulma (ön koşul)

**Ne diyor:**
- Doğrulama ülkelerinde z²'nin 2019'dan (ya da 2020'den) sonra, 2015–2018 tabanına göre arttığı sınanır.
- Model: z² = seri sabiti + β × (yıl ≥ T). β > 0 ise bozulma var.
- İki yıl (2019, 2020) için Holm düzeltmesi yapılır.
- **"Bozuldu" demek için iki şart birlikte gerekir:** β anlamlı **ve** o yıldan sonra kapsama %93'ün altına düşmüş.
- Bozulmanın başladığı yıl yorumu yönlendirir: 2019 ise H1, 2020 ise H2 öne çıkar.

**Neden:**
- Yalnız anlamlılık yetmez: çok veride küçük, önemsiz bir artış da anlamlı çıkabilir. Kapsama şartı bozulmanın pratikte önemli olmasını ister.
- Yılların önceden yazılması, "en kötü yılı seçip test etme" hatasını önler.

**Literatürde:**
- Chow testi, bir kırılma noktasından sonra modelin değişip değişmediğini sınar [L30]. "Öngörü" (predictive) sürümü kırılmadan sonraki tahmin hatalarına bakar.
- Bilinmeyen kırılma yılı için sup-Wald [L31], tahmin performansının zaman içinde değişmesi için Giacomini-Rossi [L33], CUSUM [L34].

**Durum:**
- 🟡 Uyarlama: panel Chow öngörü testinin z²'ye ve ülke kümeli CR2'ye uygulanması. Klasik Chow testi regresyon katsayıları içindir; burada yanıt tahmin hatasının karesi.
- 🔴 Bu çalışmaya özgü: "Bozuldu" kararındaki kapsama < %93 şartı. Rehber 02'den; literatürde hazır bir eşik yok.

---

### 7. H1 · Standart değişikliği

**Ne diyor:**
- **Fikir:** "Dirençli" sayma kuralı değişen gruplarda (müdahale) z² artmalı, değişmeyen gruplarda (kontrol) artmamalı.
- **Gruplar:**
  - 2019 kohortu: karbapenemler, 3 grup.
  - 2020 kohortu: aminoglikozitler, 3 grup.
  - Kontrol: 8 grup, 2017–2025'te kuralı hiç değişmemiş.
- **Model:** z²'nin farkların farkı; olay çalışması biçiminde, yani her yıl için ayrı katsayı.
  - Ülke × yıl sabit etkisi, o ülkenin o yılki ortak şoklarını (COVID dahil) ayıklar.
  - "Hastane × 2020–21" terimi, COVID'in hastane bakterilerine farklı vurmasını ayıklar.
- **Kestirici:** Sun–Abraham, birincil.
- **H1 desteklenir, eğer beş şartın hepsi sağlanırsa:**
  1. Etki anlamlı (Holm).
  2. Ön trend yok: değişiklikten 2–4 yıl önceki katsayıların %90 aralığı ±0,17 içinde.
  3. Plasebo boş çıkar: sahte yıllarda ve sahte gruplarda etki bulunmaz.
  4. Dengeli panelde de sağlanır.
  5. Kompozisyon kontrol değişkenleriyle de sağlanır.

**Neden:**
- Basit "önce–sonra" karşılaştırması, o yıllarda olan her şeyi (COVID, laboratuvar değişimi) standarda yükler. Kontrol grubu bunları çıkarır.
- Değişiklik iki farklı yılda olduğu için (kademeli), klasik iki yönlü sabit etkiler yanlı sonuç verir. Sun–Abraham ve Callaway–Sant'Anna bu sorunu çözmek için geliştirildi.

**Literatürde:**

| Parça | Literatür | Durum |
|---|---|---|
| Farkların farkı ve olay çalışması | Yarı deneysel tasarımın temel aracı [L4] | 🟢 |
| Kademeli geçişte iki yönlü sabit etkilerin yanlılığı | Goodman-Bacon 2021 [L35] | 🟢 |
| Sun–Abraham kestiricisi | [L36] | 🟢 |
| Callaway–Sant'Anna (duyarlılık) | [L37] | 🟢 |
| Ön trendin **eşdeğerlik** testiyle sınanması | Hartman ve Hidalgo 2018; Roth 2022 ön trend testinin sınırlarını gösterir [L38, L39] | 🟢 |
| Plasebo (sahte yıl ve sahte grup) | DiD'de standart sağlamlık kontrolü [L4] | 🟢 |
| CR2 + Satterthwaite (15 küme) | Pustejovsky ve Tipton 2018; Bell ve McCaffrey 2002 [L32, L40] | 🟢 |
| Wild cluster bootstrap, Webb ağırlıkları | Cameron, Gelbach ve Miller 2008; Webb 2023 [L41, L42] | 🟢 |
| Blok permütasyon | Permütasyon testi (Rehber 02) | 🟢 |
| **Yanıtın z² olması** (DiD'nin tahmin hatasının karesine uygulanması) | Literatürde DiD genellikle sonucun düzeyine uygulanır | 🟡 Uyarlama: bu çalışmanın asıl yeniliği. "Standart değişikliği direnç oranını değiştirdi mi" yerine "modelin öngörülebilirliğini bozdu mu" sorusu. Logit düzey yanıtı ikincil olarak da raporlanır |
| ±0,17 eşdeğerlik sınırı | Benzetimdeki "küçük etki"den | 🔴 |
| Beş şartın birlikte istenmesi | Rehber 02 ve Paket 4 | 🔴 (her şart standart; birleşim bu çalışmaya özgü) |
| Etkilenen / kontrol grup listesi | EUCAST tablolarından türetildi (Liste 1) | 🔴 |

**AMR literatüründe:** Standart değişikliklerinin raporlanan oranları kaydırdığı biliniyor [L9, L10]. Ama bunun **zaman serisi tahminini bozup bozmadığını** kontrol gruplu bir tasarımla sınayan bir çalışma bulamadım. Bu bir boşluk iddiası; kesin değil, sistematik tarama yapılmadı.

---

### 8. H2 · COVID

**Ne diyor:**
- **Doz-yanıt:** COVID'in ağır olduğu ülke–yıllarda z² daha çok artmalı. COVID yükü, Eurostat'ın aşırı ölüm yüzdesiyle ölçülür.
- Katsayı "10 puan aşırı ölüm başına z² artışı" olarak raporlanır.
- **Ek şart:** geri dönüş. 2023–2025'teki etki, 2020–2021'dekinden küçük olmalı; geçici bir nabız beklentisi.
- Dengeli panelde ve kompozisyon kontrolleriyle de sağlanmalı.
- **İkincil sorular:**
  - Hastane bakterilerinde etki daha büyük mü?
  - Ortak bir nabız var mı (kesintili zaman serisi)?

**Neden:** COVID her ülkeye aynı yıl geldi, bu yüzden basit önce–sonra karşılaştırması ortak yıl şoklarından ayıramaz. Ülkeler arasındaki **yoğunluk farkı** ise ayırır: COVID gerçekten etkiliyse ağır ülkelerde etki büyük olmalı.

**Literatürde:**
- Doz-yanıt (yoğunluk) farkların farkı, sürekli müdahale yoğunluğuyla DiD [L4].
- Kesintili zaman serisi [L43].
- **AMR'ye özgü:** EARS-Net verisinde 2020–2021'de karbapeneme dirençli *Acinetobacter* kan enfeksiyonlarının 2018–2019'a göre büyük artış gösterdiği raporlandı [L44]. Bu, H2'nin hastane bakterilerinde etki beklemesiyle uyumlu bir dış bulgu.

**Durum:**
- 🟢 Standart: yoğunluk DiD, kesintili zaman serisi.
- 🟡 Uyarlama: yanıtın z² olması (H1'deki gibi).
- 🔴 Bu çalışmaya özgü: "geri dönüş" tanımı (2023–25 < 2020–21) ve aşırı ölümün COVID yükü ölçüsü olarak seçilmesi. Aşırı ölüm literatürde yaygın bir yük ölçüsü, ama bu soruda kullanılması bir seçim.

---

### 9. H3 · Ayrışma

**Ne diyor:**
- **Ayrışma:** bir ülke–serinin Avrupa ortak gidişinden şansla açıklanamayacak kadar ve kalıcı olarak uzaklaşması.
- **Küresel soru (birincil):** "Ülkelerin 2016 sonrası eğimleri birbirinden farklı mı?"
  - Bir GLMM'de ülke × seri eğimlerinin varyansı sıfırdan büyük mü, diye sınanır.
  - Karar için iki şart birlikte gerekir: test anlamlı **ve** eğim farkları pratikte önemli (SS × 8 yıl ≥ 0,1 logit).
- **Tek tek (keşifsel):** hangi serilerin ayrıştığı işaretlenir.
  - Az veriyle oynayan seriler yanlış alarm vermesin diye "büzdürülmüş" tahminler kullanılır.
  - Aşırı yayılıma göre düzeltilmiş kontrol grafiği (Laney p′) kullanılır.
  - İşaretlenen her seri üç kontrolden geçer: kalıcılık, metaveri olayı, aynı türün diğer gruplarıyla tutarlılık.
  - Ayar (q, k), keşif ülkelerinde ayrışma olmayan benzetimle yapılır.

**Neden:** 750 civarı seride bazıları her zaman şansla "ayrışmış" görünür. Hem küresel bir test hem de tek tek işaretlerde yanlış alarm denetimi şart.

**Literatürde:**

| Parça | Literatür | Durum |
|---|---|---|
| GLMM, rastgele eğim | [L6, L45] | 🟢 |
| Varyans = 0 testi, χ² karışımı | Varyans sınırda (sıfır) olduğu için olağan χ² yanlış; Self ve Liang 1987, Stram ve Lee 1994 [L46, L47] | 🟢 |
| Ampirik Bayes büzme | Efron ve Morris 1975 [L48] | 🟢 |
| Huni grafiği | Kurumları karşılaştırmak için Spiegelhalter 2005 [L49] | 🟢 |
| Laney p′ | Büyük N'de aşırı yayılıma göre düzeltilmiş p grafiği [L50] | 🟢 |
| BY düzeltmesi | Bağımlı testlerde yanlış keşif oranı [L51] | 🟢 |
| Bayesçi değişim noktası | [L52] | 🟢 |
| Sentetik kontrol (isteğe bağlı) | Abadie, Diamond ve Hainmueller 2010 [L53] | 🟢 |
| SS × 8 ≥ 0,1 logit (pratik önem eşiği) | "İlgilenilen en küçük etki" fikri [L18] | 🔴 (eşik bu çalışmaya özgü) |
| Üç eleme ve sınıflar (epidemiyolojik / kompozisyon / tanım / geçici) | Rehber 02 | 🔴 |
| q ve k'nın benzetimle ayarlanması | Yanlış alarm oranını benzetimle denetleme | 🟡 |

---

### 10. H_D · Kompozisyon

**Ne diyor:** H1, H2 ve H3'ün her bulgusu beş kontrolle sınanır:
1. **Dengeli panel:** yalnız her yıl veri veren seriler.
2. **log N:** test edilen izolat sayısının kontrolü.
3. **Metaveri:** laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı.
4. **Olay kuklası:** olaylı ülke–yıllar ayrıca işaretlenir; bunlar dışarıda bırakılarak da tekrarlanır. Olay listesi 216 olaydan oluşuyor (Ek C).
5. **Jackknife:** her seferinde bir ülke çıkarılır.

Etki dengeli panelde **ve** kontrol değişkenleriyle de sürmüyorsa "kompozisyon değişimiyle karışık" denir.

**Olay etkisi analizi (ikincil):** her olay türünün yılında ölçümde gerçekten bir değişim olup olmadığını sınar.

**Neden:** Sürveyans verisinde en güçlü rakip açıklama budur. Yeni laboratuvarlar ağa katılırsa, ya da daha ağır hastalar test edilirse, direnç oranı gerçekte değişmeden değişebilir.

**Literatürde:**
- Gözlemsel çalışmada karıştırıcı kontrolü ve duyarlılık analizi standarttır [L4].
- Jackknife [L54].
- Ekolojik (ülke düzeyi) veride bireysel sonuç çıkarılamaması, yani ekolojik yanılgı [L55]. Ön kayıtta sınırlılık olarak yazılı.
- **AMR sürveyansına özgü:** ECDC'nin EARS-Net yıllık raporları, ülkelerin laboratuvar ve hastane kapsamının yıllar içinde değiştiğini ve temsiliyet sınıflarını ("High / Medium / Low") her yıl yayımlar. Bu çalışmanın olay listesi bu metaveriden türetildi.

**Durum:**
- 🟢 Standart: dengeli panel, kontrol değişkenleri, jackknife.
- 🔴 Bu çalışmaya özgü: olay listesinin eşikleri (oran ≥ 1,5, kapsamda ≥ 20 puan, temsiliyette 1 basamak). Rehber 02 ölçüt vermiyor; `notlar/24`'te kararlaştırıldı.

---

### 11. Benzetim

**Ne diyor:**
- Gerçek veriye benzeyen **yapay veri** üretilir. İçine bilinen bir etki konur ("standart etkisi orta büyüklükte") ya da hiç konmaz.
- Testler bu yapay veride çalıştırılır ve dört soru sorulur:
  1. Etki yokken test yanlışlıkla "var" diyor mu (I. tip hata)?
  2. Etki varken buluyor mu (güç)?
  3. Kestiriciler yanlı mı?
  4. H3'ün kuralı yanlış alarm veriyor mu?
- **Tasarım:** 6 faktör × düzeyleri = 96 hücre, her hücrede 1000 tekrar. Faktörler: standart etkisi, COVID, kompozisyon olayı, aşırı yayılım, zamanlama, ülke sayısı.
- **Karar:**
  - I. tip hatası %5'ten belirgin biçimde uzak olan yöntem kullanılmaz.
  - Orta etkiye karşı güç en az %80 olmalı; değilse Bölüm 4.3'ün yedeği devreye girer.
- **Ortam:** Google Cloud. Buluta yalnız keşif verisi ve yapay veri gider.

**Neden:** 15 ülke azdır; testlerin bu kadar az kümeyle doğru çalışıp çalışmadığı ancak benzetimle bilinebilir. Güç önceden bilinmezse "etki bulunamadı" sonucu yorumlanamaz.

**Literatürde:**
- Benzetim çalışmalarının tasarımı ve raporlanması için ADEMP çerçevesi [L56]. Ön kayıttaki "sorular, faktörler, tekrar sayısı, I. tip hata sınırı" yapısı bununla uyumlu.
- 2 × √(0,05 · 0,95 / R) sınırı, I. tip hata kestiriminin Monte Carlo standart hatasının iki katıdır [L56].
- Ortak rastgele sayılar, yöntem karşılaştırmasında varyans azaltma tekniğidir [L56].
- Güç analizinin veri toplanmadan önce yapılması ve "gözlenen güç"ün hesaplanmaması (Rehber 01, s. 21).

**Durum:** 🟢 Standart (ADEMP). 🔴 Etki büyüklükleri (0,17 ve 0,42) ve %80 güç ölçütünün H1 ve H2'ye α = 0,05/3 ile uygulanması bu çalışmanın seçimi (Paket 5).

---

### 12. Çoklu test, raporlama, çoklu evren

**Ne diyor:**

| Düzey | Ne | Düzeltme |
|---|---|---|
| Ön koşul | H_A | Sabit sıra; iki yıl için Holm |
| Birincil | H1, H2, H3 | Holm (aile boyu %5) |
| İkincil | Kohort etkileri, olay etkisi vb. | Benjamini–Hochberg |
| Keşifsel | Tek tek ülke–seriler | Benjamini–Yekutieli |
| Tekrar | GLASS | Kendi ailesi, Holm |

- Her etki %95 güven aralığıyla raporlanır; p-değeri tek başına yorumlanmaz.
- **Çoklu evren:** 179 geçerli birleşim (`notlar/25`; Ek D). Her hipotez "Sağlam", "Yönce sağlam" ya da "Sağlam değil" diye etiketlenir.

**Neden:**
- Üç birincil hipotez test edilince, en az birinin şansla anlamlı çıkma olasılığı %5'i aşar. Holm bunu %5'te tutar.
- İkincil ve keşifsel analizlerde daha esnek düzeltmeler kullanılır, çünkü onlar karar vermez.

**Literatürde:**
- Holm 1979 [L57]; Benjamini–Hochberg 1995 [L58]; Benjamini–Yekutieli 2001 [L51].
- Gözlemsel çalışma raporlaması için RECORD kontrol listesi [L59].
- Çoklu evren analizi [L60]; spesifikasyon eğrisi [L61]; eşdeğer olmayan seçeneklerin evrene konmaması [L62]; çatallanan yollar sorunu [L2].

**Durum:**
- 🟢 Standart: çoklu test düzeltmeleri, RECORD, çoklu evren ve spesifikasyon eğrisi.
- 🔴 Bu çalışmaya özgü:
  - "Sağlam" eşikleri (birleşimlerin ≥ %90'ında aynı yön ve ≥ %50'sinde anlamlılık). Literatürde standart bir eşik yok; Simonsohn ve ark. bunun yerine spesifikasyon eğrisi için ayrı bir çıkarım testi önerir [L61].
  - "Uç ülke–yıl" kuralı. Değiştirilmiş z'nin ve 3,5 eşiğinin kendisi standart [L63]; ama "ülke–yılda en az 2 hücre" birleştirmesi bu çalışmaya özgü.
  - Makalenin yöntemindeki "kestirilemedi" kuralı (< 30 çift).

---

### 13. GLASS ve ölçüm denetimleri

**Ne diyor:**
- **13.1 Eşleme:** GLASS ilaç ilaç raporluyor, ATLAS gruplar halinde. Her grup için GLASS'ta "temsilci" bir ilaç seçilir.
- **13.2 Tekrar:** H2 ve H3, Avrupa dışı GLASS ülkelerinde tekrarlanır.
  - Bu veride temel model yok, bu yüzden yanıt d²: iki ardışık yılın farkının standartlaştırılmış karesi.
  - Sonuç şu sınıflardan birine girer: "tuttu", "yönü tuttu", "belirsiz", "tutmadı".
  - Tutmazsa ne söyleneceği şimdiden yazılı.
- **13.3 Uyum:** Avrupa ülkelerinde GLASS ile ATLAS aynı şeyi mi ölçüyor? Fark ±0,1 logit içinde mi (TOST)? Bland-Altman ve Lin katsayısı da raporlanır.
- **13.4 Revizyon:** veri kaynağının eski ve yeni sürümleri karşılaştırılır.

**Neden:** Bir bulgu yalnız bir veri kaynağında çıkıyorsa, o kaynağın ölçüm biçimine özgü olabilir. Tekrar bunu sınar.

**Literatürde:**
- Bağımsız veride tekrar (replikasyon) bilimsel doğrulamanın temelidir [L1].
- İki ölçüm yönteminin uyumu için Bland-Altman ve Lin [L64, L65]. Eşdeğerlik için TOST [L18].
- "Tekrar tuttu mu" sınıflaması için tek bir standart yok. Burada "aynı yön ve anlamlı + kaynak × etki etkileşimi anlamsız" kullanılıyor; bu, meta-analizdeki heterojenlik (I²) mantığına dayanıyor [L66].

**Durum:** 🟢 Standart (Bland-Altman, Lin, TOST, I²). 🔴 Eşleme kuralı, ±0,1 sınırı ve tekrar sınıfları bu çalışmaya özgü.

---

### 14. Sıra, körlük ve analiz iskeleti

**Ne diyor:**
- Hangi betiğin hangi sırayla çalışacağı yazılı.
- En önemli kural: **doğrulama verisi 4. adımda, benzetim bittikten sonra açılır.** Ondan önce kimse bakmaz.
- Her betik tohum (`set.seed`) ile başlar ve ham verinin parmak izini kontrol eder. Raporda her sayının hangi betik ve dosyadan geldiği yazılır.

**Neden:** Analiz yolu veriyi görmeden sabitlenirse "çatallanan yollar" sorunu oluşmaz [L2]. Tohum ve parmak izi, sonucun başkası tarafından birebir yeniden üretilebilmesini sağlar.

**Literatürde:** Yeniden üretilebilir hesaplama ilkeleri [L67]. Analiz planının sonuçlardan önce sabitlenmesi [L1].

**Durum:** 🟢 Standart.

---

### 15. Sapma kuralı

**Ne diyor:**
- Kilitten sonra ön kayıttan her ayrılış durdurulur ve sana sorulur. Gerekçesiyle `output/sapmalar.md`'ye yazılır ve raporda ayrı bir tabloda gösterilir. Yazım hatası düzeltmeleri bile.
- Kilitten önceki üç sapma şimdiden kayıtlı.

**Neden:** Ön kayıt, sapmanın olmamasını değil, **görünür olmasını** ister.

**Literatürde:** Ön kayıttan sapmaların şeffaf raporlanması [L1, L68].

**Durum:** 🟢 Standart.

---

### 16. Keşifsel çıktı: 2026 ve 2027 tahmini

**Ne diyor:**
- Bütün testler bittikten sonra, her seri için 2026 ve 2027 tahmini yapılır. Her tahmin şunlarla raporlanır:
  - %95 aralık;
  - 2025'e göre değişim;
  - artış olasılığı.
- H_A bozulma bulduysa model 2015–2025 verisiyle yeniden kestirilir.
- "Artacak" ancak olasılık ≥ 0,90 ise, "azalacak" ancak ≤ 0,10 ise yazılır.
- Hiçbir karara girmez.

**Neden:** Sen bunu istedin (10.12.2026). Yöntem şimdiden yazıldığı için sonuca bakarak seçilemez. İleride gerçek 2026–2027 verisi çıkınca, modelin gerçek bir ileriye dönük sınavı olur.

**Literatürde:**
- Olasılıksal tahmin ve tahmin aralıkları [L12, L23].
- Tahminlerin önceden saklanıp sonra gerçek veriyle değerlendirilmesi [L12]; tahmin yarışmalarındaki uygulamanın aynısı.

**Durum:** 🟢 Standart. 🔴 0,90 / 0,10 yorum eşikleri bu çalışmaya özgü.

---

### Ekler

| Ek | Ne | Not |
|---|---|---|
| **A** | Kilitlenen dosyaların parmak izleri | Kilitte yeniden doğrulanır |
| **B** | Karar izleme tablosu | Kilitte `notlar/10–25`'ten derlenecek |
| **C** | Olay listesi: 216 olay + 14 standart olayı | `scripts/06d_olay_listesi.R` |
| **D** | Çoklu evrenin 179 geçerli birleşimi | `notlar/25` |

---

## C. Bu çalışmaya özgü kuralların tam listesi (🔴)

Bunlar yazıda savunman gereken yerler. Her birinin dayanağı rehberler ya da karar notları.

| # | Kural | Ön kayıt | Dayanağı |
|---|---|---|---|
| 1 | Etkilenen / kısmen / kontrol grup tanımı (L1–L2) | 3.5, 7.1 | Liste 1; EUCAST tabloları; Paket 4 |
| 2 | Güç yetmezse önce 2000, sonra keşifsel | 4.3 | Rehber 02'nin yedeği; Paket 5 |
| 3 | "İyi model" kuralının dört şartının birleşimi; %93–97 | 5.3 | Rehber 02, Aşama 3; Ö-5A |
| 4 | "Bozuldu" için kapsama < %93 | 6 | Rehber 02 |
| 5 | Ön trend için ±0,17 | 7.3 | Benzetimin küçük etkisi; Paket 4 |
| 6 | H1'in beş şartı birlikte | 7.3 | Paket 4, 4.5A–4.6A |
| 7 | COVID "geri dönüş" tanımı; aşırı ölüm göstergesi | 8 | Paket 4, 4.7A–4.8A |
| 8 | H3: SS × 8 ≥ 0,1 logit; üç eleme ve sınıflar | 9 | Paket 4, 4.10A–4.11A; Rehber 02 |
| 9 | Olay listesinin eşikleri | 10, Ek C | `notlar/24` |
| 10 | Benzetimdeki etki büyüklükleri (0,17; 0,42) | 11 | Paket 5 |
| 11 | "Sağlam" eşikleri (%90 / %50) | 12 | Paket 5, 5.4A |
| 12 | "Uç ülke–yıl": ülke–yılda en az 2 hücre | 12 | Ç-3 A |
| 13 | "Kestirilemedi": < 30 çift | 12 | Ç-2 B |
| 14 | GLASS eşleme, ±0,1 uyum sınırı, tekrar sınıfları | 13 | Paket 5 |
| 15 | 2027 yorum eşikleri (0,90 / 0,10) | 16 | `notlar/23` |

**Genel değerlendirme.** Yöntemlerin hepsi literatürde var. Özgün olan iki şey var:
1. **Bunların bir araya getiriliş biçimi:** dondurulmuş bir tahmin modelinin hatasını (z²) farkların farkına yanıt yapmak.
2. **Eşik seçimleri:** yukarıdaki tablo.

Eşiklerin hepsi sonuçlar görülmeden yazıldı. Ön kaydın asıl işlevi de bu: eşik seçimi tartışılabilir, ama sonuca göre seçilmediği kanıtlanabilir.

---

## D. Okurken gördüğüm iki tutarsızlık (düzeltildi)

1. **Ön kayıt Bölüm 10, madde 4:** "Kilitten önce hesaplanıp Ek C'ye eklenecek" yazıyordu. Liste 10.12.2026'da hesaplandı. Metin "Hesaplandı (10.12.2026); Ek C" olarak düzeltildi.
2. **`notlar/25`, Ç-3'ün terim tablosu:** "bir ülke–yılda en çok 24 hücre" yazıyordu; doğrusu 26 (26 ATLAS grubu). Düzeltildi. Ç-3 A kuralını değiştirmez.

---

## E. Kaynaklar

PubMed'de ya da yayıncı kaydında bu oturumda doğrulananların DOI'si verildi. Diğerleri alanlarının temel ve çok atıf alan kaynakları; künyeleri bilgimden yazıldı. Kilitten önce istersen hepsini tek tek doğrularım.

**Ön kayıt ve bilimsel yöntem**
- [L1] Nosek BA, Ebersole CR, DeHaven AC, Mellor DT (2018). The preregistration revolution. *PNAS* 115(11):2600–2606.
- [L2] Gelman A, Loken E (2014). The statistical crisis in science. *American Scientist* 102(6):460–465.
- [L3] Simmons JP, Nelson LD, Simonsohn U (2011). False-positive psychology. *Psychological Science* 22(11):1359–1366.
- [L4] Shadish WR, Cook TD, Campbell DT (2002). *Experimental and Quasi-Experimental Designs for Generalized Causal Inference.* Houghton Mifflin.
- [L5] Fafchamps M, Labonne J (2017). Using split samples to improve inference on causal effects. *Political Analysis* 25(4):465–482.
- [L68] Claesen A, Gomes S, Tuerlinckx F, Vanpaemel W (2021). Comparing dream to reality: an assessment of adherence of the first generation of preregistered studies. *Royal Society Open Science* 8(10):211037.

**Veri, sayım modelleri, AMR**
- [L6] Bolker BM ve ark. (2009). Generalized linear mixed models: a practical guide for ecology and evolution. *Trends in Ecology & Evolution* 24(3):127–135.
- [L7] Little RJA, Rubin DB (2019). *Statistical Analysis with Missing Data*, 3. baskı. Wiley.
- [L8] Cox DR, Snell EJ (1989). *Analysis of Binary Data*, 2. baskı. Chapman & Hall.
- [L9] Hombach M, Bloemberg GV, Böttger EC (2012). Effects of clinical breakpoint changes in CLSI guidelines 2010/2011 and EUCAST guidelines 2011 on antibiotic susceptibility test reporting of Gram-negative bacilli. *J Antimicrob Chemother* 67(3):622–632. [DOI](https://doi.org/10.1093/jac/dkr524) — PubMed'de doğrulandı.
- [L10] Kahlmeter G; EUCAST Steering Committee (2017). EUCAST proposes to change the definition and usefulness of the susceptibility category 'Intermediate'. *Clin Microbiol Infect* 23(12):894–895. [DOI](https://doi.org/10.1016/j.cmi.2017.08.015) — PubMed'de doğrulandı.
- [L11] Cassini A ve ark. (2019). Attributable deaths and disability-adjusted life-years caused by infections with antibiotic-resistant bacteria in the EU and the European Economic Area in 2015. *Lancet Infect Dis* 19(1):56–66.
- [L44] Kinross P, Gagliotti C, Merk H ve ark. (2022). Large increase in bloodstream infections with carbapenem-resistant *Acinetobacter* species during the first 2 years of the COVID-19 pandemic, EU/EEA, 2020 and 2021. *Euro Surveill* 27(46). [DOI](https://doi.org/10.2807/1560-7917.ES.2022.27.46.2200845) — PubMed'de doğrulandı.
- [L69] Berends MS ve ark. (2022). AMR: An R package for working with antimicrobial resistance data. *J Stat Softw* 104(3):1–31. [DOI](https://doi.org/10.18637/jss.v104.i03) — yayıncı kaydında doğrulandı. (Liste 1'in çapraz kontrolünde kullanılacak paket.)

**Zaman serisi, Bayesçi model, tahmin değerlendirmesi**
- [L12] Hyndman RJ, Athanasopoulos G (2021). *Forecasting: Principles and Practice*, 3. baskı. OTexts.
- [L13] Durbin J, Koopman SJ (2012). *Time Series Analysis by State Space Methods*, 2. baskı. Oxford University Press.
- [L14] Harvey AC (1989). *Forecasting, Structural Time Series Models and the Kalman Filter.* Cambridge University Press.
- [L15] West M, Harrison PJ, Migon HS (1985). Dynamic generalized linear models and Bayesian forecasting. *JASA* 80(389):73–83.
- [L16] Gelman A (2006). Prior distributions for variance parameters in hierarchical models. *Bayesian Analysis* 1(3):515–534.
- [L17] Juárez MA, Steel MFJ (2010). *Journal of Business & Economic Statistics* 28(1):52–66. Künye ve önerinin kaynağı ikincil kaynaklardan doğrulandı ([Stan tartışması](https://statmodeling.stat.columbia.edu/2015/05/17/do-we-have-any-recommendations-for-priors-for-student_ts-degrees-of-freedom-parameter/)); makalenin tam başlığını görmedim.
- [L19] Vehtari A, Gelman A, Simpson D, Carpenter B, Bürkner P-C (2021). Rank-normalization, folding, and localization: an improved R̂ for assessing convergence of MCMC. *Bayesian Analysis* 16(2):667–718.
- [L20] Gabry J, Simpson D, Vehtari A, Betancourt M, Gelman A (2019). Visualization in Bayesian workflow. *JRSS A* 182(2):389–402.
- [L21] Carpenter B ve ark. (2017). Stan: a probabilistic programming language. *J Stat Softw* 76(1).
- [L22] Gordon NJ, Salmond DJ, Smith AFM (1993). Novel approach to nonlinear/non-Gaussian Bayesian state estimation. *IEE Proceedings F* 140(2):107–113.
- [L23] Gneiting T, Balabdaoui F, Raftery AE (2007). Probabilistic forecasts, calibration and sharpness. *JRSS B* 69(2):243–268.
- [L24] Hyndman RJ, Koehler AB (2006). Another look at measures of forecast accuracy. *Int J Forecasting* 22(4):679–688.
- [L25] Diebold FX, Mariano RS (1995). Comparing predictive accuracy. *J Business & Economic Statistics* 13(3):253–263.
- [L26] Harvey D, Leybourne S, Newbold P (1997). Testing the equality of prediction mean squared errors. *Int J Forecasting* 13(2):281–291.
- [L27] Mincer JA, Zarnowitz V (1969). The evaluation of economic forecasts. İçinde: Mincer JA (ed.), *Economic Forecasts and Expectations*. NBER.
- [L28] Kupiec PH (1995). Techniques for verifying the accuracy of risk measurement models. *J Derivatives* 3(2):73–84.
- [L29] Christoffersen PF (1998). Evaluating interval forecasts. *International Economic Review* 39(4):841–862.

**Kırılma, panel ve nedensel çıkarım**
- [L30] Chow GC (1960). Tests of equality between sets of coefficients in two linear regressions. *Econometrica* 28(3):591–605.
- [L31] Andrews DWK (1993). Tests for parameter instability and structural change with unknown change point. *Econometrica* 61(4):821–856.
- [L32] Pustejovsky JE, Tipton E (2018). Small-sample methods for cluster-robust variance estimation and hypothesis testing in fixed effects models. *J Business & Economic Statistics* 36(4):672–683.
- [L33] Giacomini R, Rossi B (2010). Forecast comparisons in unstable environments. *J Applied Econometrics* 25(4):595–620.
- [L34] Brown RL, Durbin J, Evans JM (1975). Techniques for testing the constancy of regression relationships over time. *JRSS B* 37(2):149–192.
- [L35] Goodman-Bacon A (2021). Difference-in-differences with variation in treatment timing. *J Econometrics* 225(2):254–277.
- [L36] Sun L, Abraham S (2021). Estimating dynamic treatment effects in event studies with heterogeneous treatment effects. *J Econometrics* 225(2):175–199.
- [L37] Callaway B, Sant'Anna PHC (2021). Difference-in-differences with multiple time periods. *J Econometrics* 225(2):200–230.
- [L38] Hartman E, Hidalgo FD (2018). An equivalence approach to balance and placebo tests. *American J Political Science* 62(4):1000–1013.
- [L39] Roth J (2022). Pretest with caution: event-study estimates after testing for parallel trends. *AER: Insights* 4(3):305–322.
- [L40] Bell RM, McCaffrey DF (2002). Bias reduction in standard errors for linear regression with multi-stage samples. *Survey Methodology* 28(2):169–181.
- [L41] Cameron AC, Gelbach JB, Miller DL (2008). Bootstrap-based improvements for inference with clustered errors. *Review of Economics and Statistics* 90(3):414–427.
- [L42] Webb MD (2023). Reworking wild bootstrap-based inference for clustered errors. *Canadian J Economics* 56(3):839–858. Yayıncı kaydında doğrulandı ([RePEc](https://ideas.repec.org/p/qed/wpaper/1315.html)).
- [L43] Bernal JL, Cummins S, Gasparrini A (2017). Interrupted time series regression for the evaluation of public health interventions: a tutorial. *Int J Epidemiology* 46(1):348–355.

**Karma modeller, ayrışma, kontrol grafikleri**
- [L45] Brooks ME ve ark. (2017). glmmTMB balances speed and flexibility among packages for zero-inflated generalized linear mixed modeling. *The R Journal* 9(2):378–400.
- [L46] Self SG, Liang K-Y (1987). Asymptotic properties of maximum likelihood estimators and likelihood ratio tests under nonstandard conditions. *JASA* 82(398):605–610.
- [L47] Stram DO, Lee JW (1994). Variance components testing in the longitudinal mixed effects model. *Biometrics* 50(4):1171–1177.
- [L48] Efron B, Morris C (1975). Data analysis using Stein's estimator and its generalizations. *JASA* 70(350):311–319.
- [L49] Spiegelhalter DJ (2005). Funnel plots for comparing institutional performance. *Stat Med* 24(8):1185–1202. [DOI](https://doi.org/10.1002/sim.1970) — PubMed'de doğrulandı.
- [L50] Laney DB (2002). Improved control charts for attributes. *Quality Engineering* 14(4):531–537.
- [L52] Barry D, Hartigan JA (1993). A Bayesian analysis for change point problems. *JASA* 88(421):309–319.
- [L53] Abadie A, Diamond A, Hainmueller J (2010). Synthetic control methods for comparative case studies. *JASA* 105(490):493–505.

**Çoklu test, sağlamlık, raporlama**
- [L18] Lakens D (2017). Equivalence tests: a practical primer for t tests, correlations, and meta-analyses. *Social Psychological and Personality Science* 8(4):355–362. Ayrıca Schuirmann DJ (1987), *J Pharmacokinetics and Biopharmaceutics* 15(6):657–680.
- [L51] Benjamini Y, Yekutieli D (2001). The control of the false discovery rate in multiple testing under dependency. *Annals of Statistics* 29(4):1165–1188.
- [L54] Efron B, Tibshirani RJ (1993). *An Introduction to the Bootstrap.* Chapman & Hall.
- [L55] Robinson WS (1950). Ecological correlations and the behavior of individuals. *American Sociological Review* 15(3):351–357.
- [L56] Morris TP, White IR, Crowther MJ (2019). Using simulation studies to evaluate statistical methods. *Stat Med* 38(11):2074–2102.
- [L57] Holm S (1979). A simple sequentially rejective multiple test procedure. *Scandinavian J Statistics* 6(2):65–70.
- [L58] Benjamini Y, Hochberg Y (1995). Controlling the false discovery rate. *JRSS B* 57(1):289–300.
- [L59] Benchimol EI ve ark. (2015). The REporting of studies Conducted using Observational Routinely-collected health Data (RECORD) statement. *PLoS Medicine* 12(10):e1001885.
- [L60] Steegen S, Tuerlinckx F, Gelman A, Vanpaemel W (2016). Increasing transparency through a multiverse analysis. *Perspectives on Psychological Science* 11(5):702–712.
- [L61] Simonsohn U, Simmons JP, Nelson LD (2020). Specification curve analysis. *Nature Human Behaviour* 4:1208–1214.
- [L62] Del Giudice M, Gangestad SW (2021). A traveler's guide to the multiverse: promises, pitfalls, and a framework for the evaluation of analytic decisions. *Advances in Methods and Practices in Psychological Science* 4(1).
- [L63] Iglewicz B, Hoaglin DC (1993). *How to Detect and Handle Outliers.* ASQC Quality Press.
- [L64] Bland JM, Altman DG (1986). Statistical methods for assessing agreement between two methods of clinical measurement. *Lancet* 327(8476):307–310.
- [L65] Lin LI-K (1989). A concordance correlation coefficient to evaluate reproducibility. *Biometrics* 45(1):255–268.
- [L66] Higgins JPT, Thompson SG (2002). Quantifying heterogeneity in a meta-analysis. *Stat Med* 21(11):1539–1558.
- [L67] Peng RD (2011). Reproducible research in computational science. *Science* 334(6060):1226–1227.
