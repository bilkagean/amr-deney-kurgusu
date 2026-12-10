# 6. adım: ön kayıt ve kilit

*Karar belgesi · 09.12.2026 · Bu belgede hiçbir hesap yapılmadı.*

Bu adımda araştırmanın bütün analiz planı, sonuçlar görülmeden yazılır ve değiştirilemez biçimde mühürlenir. Kilitten sonra yalnız bu plandaki testler uygulanır. Plandan her sapma gerekçesiyle ayrı bir dosyaya yazılır.

6. adım tek bir hamle değil; beş alt adımdan oluşuyor. Bu belge:
- bu alt adımları anlatır (Bölüm 4);
- kapanması gereken bütün açık maddeleri listeler (Bölüm 5);
- sürecin nasıl yürüyeceğine dair 6 kararı sorar (Bölüm 7).

Tek tek maddelerin ayrıntılı seçenekleri sonraki karar belgelerinde, 5. adımdaki gibi seçenek–sonuç tablolarıyla gelecek.

---

## 1. Atıf yapılan belgeler

| Kısa ad | Dosya | Bu adımla ilgili kısmı |
|---|---|---|
| **Rehber 02** (ana belge) | `rehberler/02-ANA-deney-kurgusu-rehberi.pdf` | **Aşama 0, "Ön kayda yazılacaklar"** (s. 5): (1) her hipotez için kestirilecek büyüklük, H0, H1, test, α ve karar kuralı; (2) standart değişikliğinin yılı ve etkilenen ilaç–bakteri çiftleri, sürüm notlarından, veriden değil; (3) COVID dönemi, patojenlerin hastane bağlantısı sınıfı, COVID yükü göstergesi; (4) ayrışmanın tanımı; (5) dahil etme kuralları, eşdeğerlik sınırları, zaman ayrımı; (6) çoklu test düzeltmesi ve hipotezlerin sırası. "Plan metni kilitlenir: SHA-256 özeti ve tarih kaydedilir. İstenirse OSF'de herkese açık ön kayıt." **Karar özeti** (s. 22): on iki karar noktasının varsayılanları; "boş kalan satır varsayılanı alır". **Ek A** (s. 24): COVID yükü kaynakları ve ön kayda yazılacak 4 kural. **Ek B** (s. 25–27): bootstrap ve alternatifleri; hangi işte hangi yöntemin birincil olduğu |
| **Rehber 01** (ana belge) | `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` | B27 "İş akışı, ön kayıt, sağlama" (s. 93–96); araştırma etiği: p-hacking ve HARKing bilimsel suistimaldir; "önceden analiz planı; tüm denenenleri raporla" |
| **R kılavuzu** (eşlikçi) | `rehberler/03-R-uygulama-kilavuzu.pdf` | Kurulum: paket sürümleri `renv` ile kilitlenir, `renv.lock` ön kayda eklenir. Klasör yapısı: `00-onkayit/` içinde `on_kayit.md`, `on_kayit.sha256`, `renv.lock`; dış listeler `data/external/`. "Başlamadan önce elinde olması gerekenler: kilitlenmiş on_kayit.md ve SHA-256 özeti" |
| **CLAUDE.md** | proje kökü | `00-onkayit/` klasörüne yazılmaz. Yalnız `00-onkayit/on_kayit.md`'de yazılı hipotezler, testler, α ve karar kuralları uygulanır. Sapma gerekirse durulur, sorulur ve `output/sapmalar.md`'ye yazılır |
| **Kurgu belgesi** | `DENEY-KURGUSU.md` | Bölüm 2 (ön kaydın 6. adımda olması kayıtlı bir sapmadır), Bölüm 3–11 (açık maddeler), Bölüm 12 (dışarıdan toplanacaklar), Bölüm 13 (körlük beyanı), Bölüm 14 (kilitlenecekler) |
| **Önceki karar belgeleri** | `notlar/10`, `notlar/11`, `notlar/12` | 3., 4. ve 5. adımın kararları; bunlar ön kayda aynen girer |

---

## 2. Terimler

| Terim | Anlamı |
|---|---|
| **Ön kayıt** | Analiz planının sonuçlar görülmeden yazılması: hipotezler, testler, α, karar kuralları, veri kuralları, dış listeler |
| **Kilit** | Ön kayıt metninin değiştirilemez hale getirilmesi: SHA-256 parmak izi + tarih + git etiketi. Sonradan değişirse parmak izi tutmaz |
| **Rehber varsayılanı** | Rehber 02'nin her karar noktası için önerdiği seçim. Rehbere göre karar verilmeyen madde varsayılanı alır |
| **Sapma** | Kilitten sonra plandan herhangi bir ayrılma. Yasak değildir ama gerekçesiyle `output/sapmalar.md`'ye yazılır ve raporda ayrı bir tabloda gösterilir |
| **`renv.lock`** | Kullanılan bütün R paketlerinin sürümlerini kaydeden dosya. Analiz yıllar sonra aynı sürümlerle tekrarlanabilsin diye ön kayda eklenir |
| **OSF** | Open Science Framework; ön kaydı herkese açık ve tarihli olarak yayımlamaya yarayan site. İsteğe bağlı |
| **Dış liste** | Veriden değil, belgelerden gelen bilgi: hangi ilaç–bakteri çiftini EUCAST'in 2019 değişikliğinin etkilediği, ülkelerin geçiş yılları, COVID yükü, laboratuvar sayıları |
| **Eşdeğerlik sınırı (Δ)** | İki değerin "pratikte aynı" sayılacağı en büyük fark. TOST testi bu sınırla yapılır |
| **Karar kuralı** | Bir hipotez için hangi sonuçta "verilerle uyumlu" deneceğinin önceden yazılmış koşulları (ör. "etkinin alt güven sınırı > 0 ve ön trendler eşdeğer ve plasebolar boş") |

---

## 3. Bu adım neden şimdi ve neden önemli?

- **Rehber 02 ön kaydı en başa koyar.** Bu çalışmada 6. adımda. Bu kayıtlı bir sapma: kurgu belgesi Bölüm 2 ve senin beyanın.
- **Sapmanın doğrulayıcılığı bozmaması için tek koşul var:** kilitten önceki her karar yalnız yapısal bilgiye, eğitim dönemine ve keşif grubuna dayanmalı. 1.–5. adımlar bu koşula uyarak yapıldı.
- **Bu noktadan sonra analiz bir "test" olur.** Kilitten sonra doğrulama grubunun ve 2017–2025'in direnç değerleri ilk kez açılacak. Plan o zaman değiştirilirse sonuç keşifsel olur.
- **Rehber 01'e göre** veriye bakıp hipotez kurmak ve aynı veride sınamak (HARKing) ile anlamlı çıkana kadar test denemek (p-hacking) bilimsel suistimaldir. Ön kayıt bunun tek güvencesi.

---

## 4. Alt adımlar

| Alt adım | Ne yapılır | Neye ihtiyaç var | Veri körlüğü |
|---|---|---|---|
| **6a · Dış listeler** | (1) EUCAST sürüm notlarından etkilenen, kısmen etkilenen ve etkilenmeyen ilaç–bakteri çiftleri. (2) Ülkelerin EUCAST'e geçiş yılları (EARS-Net raporları ve ülke özetleri). (3) Patojenlerin hastane bağlantısı sınıfı, kaynağıyla. (4) Ülke–yıl COVID yükü: Eurostat aşırı ölüm (birincil), ECDC yoğun bakım (duyarlılık). (5) AB/AEA dışı ülkeler için COVID yükü (GLASS tekrarı). (6) Laboratuvar sayısı, nüfus kapsamı ve kan kültürü oranının ECDC tablolarından doğrulanması. (7) Ham dosyaların indirme tarihleri | Web araştırması ve **dosya indirme. Her indirme için onayın gerekir** | Rehber: "COVID verisinin kendisine bakmak sorun değildir. Sorun, AMR sonuçlarını görerek gösterge seçmektir." Bu listeler direnç verisi değildir |
| **6b · Açık maddelerin kapanması** | Kurgu belgesindeki açık maddeler 5 karar paketinde kapanır (Bölüm 5). Rehber varsayılanı uygun olanlar toplu kabul edilir; betimsel bulgularla ya da önceki kararlarla çelişenler ve dış listeye bağlı olanlar ayrıca sorulur | Senin kararların; 6a'nın sonuçları (H1 ve H2 paketleri için) | Yalnız keşif grubu ve 2017 öncesi bilgisi kullanılır |
| **6c · Paketler ve sürüm kilidi** | R paketlerinin kurulması (glmmTMB, fixest, did, clubSandwich, eurostat, Stan / CmdStan vb.) ve `renv.lock` | **Kurulum için onayın gerekir** | — |
| **6d · Ön kayıt metni** | Kurgu belgesinden, karar belgelerinden ve dış listelerden tek, okunur bir `on_kayit.md`: her hipotez için kestirilecek büyüklük, H0, H1, test, α, karar kuralı; veri kuralları; zaman ve ülke ayrımı; yol ve çatallar; benzetim planı; çoklu test; körlük beyanı; sapma kuralı. Ayrıca bir analiz iskeleti: hangi betik hangi sırayla ne yapacak | Senin son okuman ve onayın | — |
| **6e · Kilit** | `on_kayit.md` ve `renv.lock` için SHA-256, tarih, git etiketi; `00-onkayit/`'e yerleştirme; isteğe bağlı OSF | Senin son onayın (Karar 4 ve 5) | Kilitten sonra 7. adım başlar |

---

## 5. Kapanacak maddeler (5 karar paketi)

Her madde için rehberin varsayılanı ve ön önerim. Ayrıntılı seçenek–sonuç tabloları paket paket gelecek.

### Paket 1 · Tasarımın tanımı (kurgu belgesi Bölüm 3)
| Madde | Rehber varsayılanı | Ön önerim |
|---|---|---|
| Hedef kitle | AB/AEA'da kan ve BOS kaynaklı invazif izolatlar, 2005–2025 | Varsayılan (başlangıç 2005, 5. adımda karar verildi) |
| Deney birimi | Seri: ülke × patojen–ilaç grubu | Varsayılan |
| Gözlem | Seri × yıl hücresi: R ve N sayımları | Varsayılan |
| Yanıtlar | Logit düzey; bir adım ileri tahmin hatası ve aralık kapsaması; aşırı yayılım varyansları | Varsayılan |
| Blok | Ülke (rastgele etki, küme); patojen (permütasyon bloğu) | Varsayılan |
| Kovaryatlar | log N, laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı | Varsayılan. Not: yaş ve cinsiyet tamlığı bilgi taşımıyor (4. adım) |
| Tasarım | Rastgele atamasız, bölünmüş parsel yapılı panelde yarı deneysel tasarım | Varsayılan |

### Paket 2 · Veri kuralları
| Madde | Rehber varsayılanı | Ön önerim |
|---|---|---|
| Küçük ve bastırılmış hücreler | Sayımlarıyla modelde; "iki yılda da N ≥ 30" duyarlılık | Varsayılan (zaten bir çatal) |
| Makalenin %5–70 filtresi | Yalnız duyarlılık analizinde | Varsayılan |
| *S. pneumoniae* penisilin yanıtı | Rehberde açık hüküm yok | **Ayrı sorulacak.** R / N ile (R + I) / N arasında; 4. adımda (R + I) / N yaklaşık iki kat çıktı |
| Birleşik direnç grupları ve veri kalitesi satırları | Analiz tablosundan çıkar | Varsayılan |
| Metaveri doğrulanamazsa | "Bilinmiyor" kodu; yedek ATLAS'ın N'i | Varsayılan. Not: ECDC metaverisi yalnız 2015 ve sonrası |
| Emons, ResistanceMap, eski GLASS derlemesi | Revizyon kontrolü ve duyarlılık | **Ayrı sorulacak** (Karar 6) |
| WHO tüberküloz verisi (drroutine) | Rehberde yok | Kapsam dışı |

### Paket 3 · Temel model ve bozulma
| Madde | Rehber varsayılanı | Ön önerim |
|---|---|---|
| "İyi model" kuralı | Naif tahminden iyi (MASE < 1); Diebold-Mariano; Mincer-Zarnowitz; %95 aralık kapsaması %93–97 içinde eşdeğer | Varsayılan + 5. adım eki (olaylı ülke–yıllar dahil ve hariç) |
| Bayesçi modelin önselleri | Önseller kilitlenir, duyarlılığı raporlanır | **Ayrı sorulacak.** Keşif grubunun eğitim dönemi betimselinden (4. adım) zayıf bilgili önseller öneririm |
| Kırılma yılı | Önceden yazılı yıllarda (2019, 2020) panel Chow birincil; sup-Wald ikincil | Varsayılan (test başlangıcı zaten bir çatal) |
| Bozulma testinin karar kuralı | Kurgu belgesi 8.1'de taslak | **Ayrı sorulacak**; hangi sonuçta "bozuldu" denecek |

### Paket 4 · Hipotezler
| Madde | Rehber varsayılanı | Ön önerim |
|---|---|---|
| Etkilenen çift listesi (H1) | EUCAST ve EARS-Net sürüm notlarından | 6a'dan gelecek |
| Ülkelerin geçiş yılı (H1) | Ülkenin geçiş yılı (metaveri) | 6a'dan gelecek |
| H1 çıkarımı | Ek B: CR2 + Satterthwaite birincil, wild cluster bootstrap duyarlılık | Varsayılan. Kurgu belgesindeki "rehberde iki ifade var" sorusunu Ek B'nin tablosu çözüyor |
| H1 karar kuralı | Kurgu belgesi 8.2 | **Ayrı sorulacak** |
| COVID dönemi (H2) | 2020–2021; 2022 ayrı katsayı | Varsayılan |
| COVID göstergesi (H2) | Eurostat aşırı ölüm birincil; ECDC yoğun bakım duyarlılık; yıllığa çevirme ve eksik ülke–yıl kuralı | Varsayılan; çevirme kuralı 6a'dan sonra |
| Hastane bağlantısı sınıfı (H2) | Kaynağıyla listelenir | 6a'dan gelecek |
| H2 karar kuralı | Kurgu belgesi 8.3 | **Ayrı sorulacak** |
| Ayrışma tanımı (H3) | Eğim ve kırılma ayrışması | Varsayılan (tanım zaten bir çatal) |
| H3 eşikleri ve üç eleme | Kurgu belgesi 8.4 | **Ayrı sorulacak** |
| Kompozisyon karar kuralı | Kurgu belgesi 8.5 | Varsayılan taslak + olay listesi (İsveç 2009 eklendi) |
| Eşdeğerlik sınırı Δ | Logit ölçeğinde ±0,1 | Varsayılan |

> **Paket 4'ün karar belgesi:** `notlar/20-adim6-paket4-hipotezler.md` (10.12.2026). **Karara bağlandı (10.12.2026): toplu kabul ve 15 kararın hepsi A** (`notlar/20`, Bölüm 10). Aşağıdaki maddelerin hepsi orada seçenek–sonuç tablolarıyla soruluyor; ek olarak *Acinetobacter*'in H1'deki yeri, H1 kontrol grubunun sonraki sürümlerle kirlenmesi, 2020 kohortunun COVID'le çakışması, z² için eşdeğerlik sınırı ve metaveri olayı tanımı.

#### 6a denetiminden Paket 4'e eklenen maddeler (09.12.2026, `notlar/18`)
Dış listeler doğru çıkarıldı ama aşağıdaki beş bulgu hipotezlerin tasarımını etkiliyor. Her biri Paket 4 karar belgesinde ayrı bir soru olarak, seçenekleri ve sonuçlarıyla sorulacak.

| Madde | Hipotez | Neden karar gerekiyor | Kaynak dosya |
|---|---|---|---|
| **CLSI'den EUCAST'e geçiş olayının eşiği** | H1 | L3A kararı "payın sıçradığı yıllar" diyordu ama sıçramayı tanımlamıyordu. 06a betiği onaysız bir eşik seçti (5 puan). Şimdi üç aday kural yan yana yazılıyor: 5 puanlık artış; 20 puanlık artış ya da %50 eşiğini geçme; %100'e ulaşma | `02_eucast_gecis_yillari.csv` (aday sütunları) |
| **2019 laboratuvar bileşimi olayı** | H1, kompozisyon | ECDC ülke özetlerinin dipnotuna göre 2019 verisinden başlayarak EARS-Net yalnız EUCAST ya da EUCAST uyumlu yöntem kullanan laboratuvarları kabul ediyor. 2019'da birçok ülkede pay %100'e çıkıyor: bu bir kural değişikliği değil, laboratuvar bileşimi değişikliği. Ayrı olay mı, geçiş mi sayılacak? | `02_eucast_gecis_yillari.csv` (`bilesim_olayi_2019`) |
| **EUCAST v10.0 (2020) *P. aeruginosa* değişiklikleri** | H1 | Piperasilin-tazobaktam, seftazidim ve florokinolonlarda 2020'de MIC değişikliği var ("S ≤ 0,001"). L2A'da bu gruplar kontrol ya da "kısmen etkilenen" tarafında; böyle kalırsa H1'in kontrol grubu kirlenir. L2 yeniden ele alınacak | `01_standart_etkilenen_gruplar_yillik.csv` |
| **EUCAST v7.0 (2017) florokinolon değişiklikleri** | H1, bozulma testi | Dört florokinolon grubunda 2017'de MIC değişikliği var. 2017 test döneminin ilk yılı ve bozulma testinin çatallarından biri; bu gruplar H1'de kontrol tarafında | `01_standart_etkilenen_gruplar_yillik.csv` |
| **ECDC yoğun bakım verisinde kısmi yıllar** | H2 (duyarlılık) | Bazı ülkeler yılın yalnız bir kısmında raporlamış (ör. Kıbrıs 2020'de 26 hafta). Kaç haftadan azı "eksik yıl" sayılacak? Ayrıca Avusturya'da haftalık yatış göstergesi hiç yok, yalnız günlük doluluk var (`notlar/19`) | `04b_covid_yuku_ecdc_icu.csv` |
| **Cassini'de ölçüm ve varsayım** | H2 | 26 grubun yalnız 3'ü (*E. coli* ve *K. pneumoniae* 3. kuşak sefalosporin, MRSA) ölçülmüş veriden tahmin; geri kalanı yazarların varsayımı (%100 ya da %0). Önerilen: sınırlılık olarak yazılır ve H2'nin hastane-toplum karşılaştırması yalnız ölçülmüş birleşimlerle duyarlılık analizi olarak tekrarlanır | `03_hastane_baglantisi_sinifi.csv` (`kanit_turu`) |

### Paket 5 · Benzetim, çoklu test, çoklu evren, tekrar
> **Paket 5'in karar belgesi:** `notlar/21-adim6-paket5-benzetim-evren-tekrar.md` (10.12.2026). **Kararlar verildi (10.12.2026):** 5.1A, 5.2B, 5.3C, 5.4A–5.9A; toplu kabul edildi; benzetim tam faktöriyel 96 hücre × 1000, Bayesçi, Google Cloud (`notlar/21`, Bölüm 10–11). **6b tamamlandı.** Aşağıdaki maddelere ek olarak benzetimde temel modelin hesap yükü, GLASS'ta H2'nin yanıtı, uyum ve revizyon kontrolünün karar tablosu ve K5'te açık kalan GEE duyarlılığı.

| Madde | Rehber varsayılanı | Ön önerim |
|---|---|---|
| Benzetim tasarımı | Faktöriyel; hücre başına ≥ 1000 tekrar; parametreler eğitim döneminden | Varsayılan; etki büyüklükleri **ayrı sorulacak** |
| Güç eşiği ve hangi etkiye karşı | — | 0,80 (3. adımda karar verildi); etki büyüklüğü ayrı sorulacak |
| Güç yetmezse ülke aktarma kuralı | — (rehberden sapma) | **Ayrı sorulacak** |
| Çoklu test | Ön koşul sabit sıra; birincil Holm; ikincil BH; keşifsel BY | Varsayılan |
| "Sağlam" kuralı (çoklu evren) | Önceden yazılır | **Ayrı sorulacak** |
| GLASS ilaç → grup eşleme kuralı | Temsilci ilaç ya da en dirençli ilaç | **Ayrı sorulacak**; GLASS el kitabı temsilci ilacı önerir |
| "Tekrar tuttu" ölçütü | Aynı yön ve %95 GA'ların örtüşmesi (önceki öneri) | **Ayrı sorulacak** |
| GLASS AB/AEA uyum kontrolünün karar kuralı | TOST Δ = ±0,1 | **Ayrı sorulacak** |

### Değerlendirmeden eklenen maddeler (09.12.2026)
Makale arkadaşının Rapor 01 değerlendirmesinden gelen üç madde:

| Madde | Paket | Ön önerim |
|---|---|---|
| **Kuranın dengesizliği.** Hücre başına medyan N keşifte 268, doğrulamada 407; keşif grubu 15 ülkeye 2011'de ulaşıyor | Paket 1 ve 5 | Bölme korunur (direnç değerleri görüldükten sonra kurayı yenilemek körlüğü bozar). Dengesizlik sınırlılık olarak yazılır. İzolat sayısı (log N) ve seri uzunluğu için düzeltme önceden tanımlanır. **Ayrı sorulacak** |
| **Birleşik Krallık'ın test dönemindeki rolü.** Keşif grubunda; ATLAS'ta 2020'den sonra verisi yok | Paket 1 | Birincil testler doğrulama grubunda yapıldığı için Birleşik Krallık birincil testlere hiç girmez. Keşif grubunun eğitim dönemi analizlerinde tam, keşif grubunda kilitten sonra yapılacak işlerde (ör. H3 işaretleme kuralının ayarı) yalnız 2017–2019 ile yer alır; 2020 sonrası keşif grubu 14 ülkedir. Ön kayda bu şekilde yazılır. **Ayrı sorulacak** |
| **Körlük beyanına cümle:** "analist doğrulama verisini görmedi; hipotezlere yol açan sonuçlar ekipçe biliniyor" | Körlük beyanı | Kurgu belgesi 13.3'e eklendi (karar değil, olgu) |

**Özet.** Yaklaşık 42 maddenin yaklaşık 25'inde rehber varsayılanı ya da önceki kararlar yeterli. Yaklaşık 17 madde ayrıca sorulacak ve bunların 5'i dış listelere bağlı.

---

## 6. Önemli iki not

**Revizyon kontrolü (Rehber 02, Aşama 1, madde 4).** Rehber, resmî ATLAS dosyasının üçüncü taraf kopyalarla (Emons, ResistanceMap) karşılaştırılmasını ister. Makaleye göre 2000–2017'nin 11.304 kaydından 971'i farklı. Bu karşılaştırma direnç değerlerine bakar ve doğrulama grubunu ve 2017'yi de içerir. Bu yüzden kilitten önce yapılamaz. Önerim: kilitten sonra, GLASS uyum kontrolüyle birlikte 9. adımda yapılsın (Karar 6).

**`00-onkayit/` klasörü.** R kılavuzu ön kaydın bu klasörde durmasını ister. CLAUDE.md ise benim oraya yazmamı yasaklıyor. Kural, analiz betiklerinin ön kayda dokunmaması içindir; ama ilk yerleştirmeyi kimin yapacağı yazılı değil (Karar 4).

---

## 7. Senden beklenen kararlar (sürecin nasıl yürüyeceği)

### Karar 1 · Alt adımların sırası

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | 6a (dış listeler) → 6b (paketler: önce 1–3, sonra dış listelere bağlı 4–5) → 6c (kurulum) → 6d (metin) → 6e (kilit) | ✓ Rehber dış listelerin "kilitlemeden önce" ve "veriden değil, belgelerden" toplanmasını ister | H1 ve H2'nin karar kuralları listeler elde iken yazılır; geri dönüş olmaz |
| **B** | Önce 6b'nin dış listeye bağlı olmayan paketleri (1–3), paralelde 6a | ✓ | Aynı sonuç; senin karar yükün zamana yayılır |
| **C** | Önce bütün kararlar, listeler sonra | ✗ H1 ve H2 kuralları listeyi görmeden yazılır | Listeler gelince bazı kararlar yeniden açılır |

**Önerim: B.** Dış listeyi beklemeyen paketlerle hemen ilerleriz.

### Karar 2 · Rehber varsayılanlarının toplu kabulü

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Bölüm 5'te "varsayılan" yazan maddeler toplu kabul edilir; yalnız "ayrı sorulacak" maddeler tek tek sorulur | ✓ "Boş kalan satır varsayılanı alır" | Yaklaşık 15 karar kalır; her biri seçenek–sonuç tablosuyla gelir |
| **B** | Her madde tek tek sorulur | ✓ | Yaklaşık 40 karar; aynı sonuca daha uzun yoldan |

**Önerim: A.** Toplu kabul edilen her madde yine ön kayıt metninde açıkça yazılır; senin son okumanda görünür.

### Karar 3 · Dış veri indirme izni

Her indirme için açık onayın gerekiyor. Onayın kapsamı:

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Önce bir **kaynak tablosu** hazırlarım: her dosyanın adı, kaynağı (adres), boyutu ve ne için kullanılacağı. Tabloyu onaylarsan yalnız o dosyaları indiririm; tablo dışı her şey için yeniden sorarım | Tek onay; neyin indirildiği belgeli. Dosyalar `data/external/` altına, SHA-256 ile |
| **B** | Her dosya için ayrı onay | Daha çok soru; aynı sonuç |

**Önerim: A.**

### Karar 4 · Ön kaydın `00-onkayit/`'e yerleştirilmesi

| | Ne yapılır | Kurallara göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Metni `on-kayit/on_kayit.md` taslağında yazarım. Kilit anında, senin o ana ait açık izninle, `00-onkayit/`'e bir kez kopyalarım; parmak izini ve git etiketini alırım. Sonra bu klasöre bir daha yazılmaz | ~ CLAUDE.md'ye tek seferlik istisna, sapma olarak kaydedilir | Kilit tek komutta ve izlenebilir |
| **B** | Taslağı ben yazarım; `00-onkayit/`'e kopyalamayı **sen** yaparsın, ben yalnız parmak izini doğrularım | ✓ CLAUDE.md'ye tam uyum | Bir adım senin elinde; kural hiç esnemez |
| **C** | Ön kayıt `output/` altında kalır | ✗ CLAUDE.md "yalnız `00-onkayit/on_kayit.md`" der | Kuralla çelişir |

**Önerim: B.** Kuralın hiç esnemediği yol bu ve sana yalnız tek bir kopyalama komutu düşüyor. A'yı seçersen istisnayı sapma olarak kaydederim.

### Karar 5 · Herkese açık ön kayıt (OSF)

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Şimdilik hayır; kilit git etiketi ve SHA-256 ile kanıtlanır. Makale yayımlanırken istersen OSF'ye sen yüklersin | Depo özel kalır; makale gönderilmeden plan yayımlanmaz |
| **B** | Kilitten hemen sonra OSF'ye sen yüklersin (yayımlama senin elinde; ben yapamam) | En güçlü kanıt; plan herkese açılır. Makalenin "protokoller herkese açık değildi" sınırlılığını giderir |

**Önerim: A**, ama bu bir yayın kararı; tamamen senin kararın.

### Karar 6 · Revizyon kontrolü ve ikincil kaynaklar ne zaman, nasıl?

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Revizyon kontrolü (resmî ATLAS ↔ Emons, ResistanceMap; eski ↔ yeni GLASS) kilitten sonra 9. adımda, GLASS uyum kontrolüyle birlikte. Yöntemi (Bland-Altman, Lin) ve karar kuralı şimdi ön kayda yazılır | Körlük korunur; rehberin maddesi kilitten sonra yerine gelir |
| **B** | Yalnız keşif grubu ve 2017 öncesiyle kilitten önce | Rehber maddesi kısmen şimdi yapılır; ama makalenin farklı bulduğu kayıtların bir kısmı 2017'de, o kısım yine bekler |
| **C** | Kapsam dışı | Rehberin bir maddesi atlanır; sapma olarak yazılır |

**Önerim: A.**

---

## 8. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| 1 | Alt adımların sırası | Listeler → kararlar → kurulum → metin → kilit | Listeye bağlı olmayan kararlar önce, listeler paralel | Kararlar önce | **B** | [ ] A  [ ] B  [ ] C |
| 2 | Rehber varsayılanları | Toplu kabul; ~15 madde ayrı | Hepsi tek tek | — | **A** | [ ] A  [ ] B |
| 3 | İndirme izni | Kaynak tablosuna tek onay | Her dosyaya ayrı onay | — | **A** | [ ] A  [ ] B |
| 4 | `00-onkayit/`'e yerleştirme | Ben, tek seferlik izinle | Sen kopyalarsın | `output/`'ta kalır | **B** | [ ] A  [ ] B  [ ] C |
| 5 | OSF | Şimdilik hayır | Kilitten sonra sen yüklersin | — | **A** | [ ] A  [ ] B |
| 6 | Revizyon kontrolü | Kilitten sonra (9. adım); yöntemi şimdi yazılır | Keşif ve 2017 öncesiyle şimdi | Kapsam dışı | **A** | [ ] A  [ ] B  [ ] C |

Bu kararlardan sonra ilk iş: Karar 1'e göre ya kaynak tablosu (6a) ya da Paket 1–3'ün karar belgesi.

---

## 9. Verilen kararlar (09.12.2026)

| # | Karar | Seçim |
|---|---|---|
| 1 | Alt adımların sırası | **B.** Dış listeye bağlı olmayan karar paketleri hemen; dış listeler paralelde toplanır |
| 2 | Rehber varsayılanları | **A.** Varsayılanı uygun olanlar toplu kabul; ayrı sorulacak maddeler tek tek, seçenek–sonuç tablolarıyla |
| 3 | İndirme izni | **A.** Dosya adı, kaynak ve boyutu yazan tek bir kaynak tablosuna tek onay; tablo dışı her indirme için yeniden sorulur |
| 4 | Ön kaydın `00-onkayit/`'e konması | **A.** Taslak `on-kayit/on_kayit.md`'de yazılır. Kilit anında, kullanıcının **o ana ait açık izniyle**, bir kez `00-onkayit/`'e kopyalanır, parmak izi ve git etiketi alınır. Bu, CLAUDE.md'nin "`00-onkayit/`'e yazılmaz" kuralına tek seferlik bir istisnadır ve `output/sapmalar.md`'ye sapma olarak yazılır. Kilitten sonra bu klasöre bir daha yazılmaz |
| 5 | OSF | **A.** Şimdilik hayır |
| 6 | Revizyon kontrolü | **A.** Kilitten sonra, 9. adımda; yöntemi ve karar kuralı ön kayda yazılır |

Kullanıcının notu: CLAUDE.md'ye geri kalan çalışmada tamamen sadık kalınır. 4A dışında hiçbir istisna yoktur; 4A da yalnız kilit anında ve o anda ayrıca alınan izinle uygulanır.
