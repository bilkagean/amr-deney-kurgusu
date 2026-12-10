# 6. adım · Karar paketi 5: benzetim, çoklu test, çoklu evren, GLASS tekrarı

*Karar belgesi · 10.12.2026 · Bu belgede hiçbir test ya da analiz yapılmadı.*

Okunanlar:
- Rehber 02'nin benzetim, çoklu test, çoklu evren (C14) ve kaynak (Aşama 2) bölümleri.
- Kurgu belgesinin Bölüm 4, 9, 10 ve 11'i; `notlar/05` ve `notlar/10`.
- 4. adımın GLASS hücre sayısı çıktısı (`Y7a_GLASS_N_ilac.csv`). Bu dosya yalnız ilaç başına kaç hücre olduğunu verir; direnç değeri içermez.

Tek hesap: etki büyüklüklerini ve Monte Carlo hata payını veren üç satırlık normal dağılım dönüşümü (Karar 5.1 ve Bölüm 3). Hiçbir veri kullanılmadı.

Bu belge 6. adımın son karar paketidir. Bundan sonra 6c (paket kurulumu), 6d (ön kayıt metni) ve 6e (kilit) gelir. Yapısı önceki paketlerle aynı:
- toplu kabul (Bölüm 3);
- tek tek sorulan 9 karar (Bölüm 4–7);
- karar formu (Bölüm 8).

---

## 1. Atıf yapılan belgeler

| Kısa ad | Dosya | Bu belgeyle ilgili kısmı |
|---|---|---|
| **Rehber 02** (ana belge) | `rehberler/02-ANA-deney-kurgusu-rehberi.pdf` | K1 (s. 6): GLASS AB dışı "yalnız etkinin yönü ve büyüklüğü sınanır"; benzetim yedeği. Aşama 2 (s. 7–9): tanımsal ve istatistiksel kontrol, TOST, Bland-Altman, Lin, karar tablosu. Benzetim deneyi (s. 20–21). Çoklu test ve raporlama (s. 21–22). C14 çoklu evren (s. 47–49): "yorum kuralını önceden yaz" |
| **Rehber 01** (ana belge) | `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` | B9 (s. 27–31): kaynak × etki etkileşimi, sonra ortak etki; Cochran Q, I². B15 (s. 55): faktöriyel tasarım. B26 (s. 91–93): uyum. B33 (s. 111–112): benzetim, ortak rastgele sayılar |
| **Kurgu belgesi** | `DENEY-KURGUSU.md` | Bölüm 4 (GLASS rolleri, eşleme ve "tekrar tuttu" açık), Bölüm 5 (yedek kural), Bölüm 9–11 (açık) |
| **Önceki kararlar** | `notlar/10` Karar 7 (güç yetmezse sırayla eğitim 2000, sonra ülke aktarma), `notlar/12` Karar 6 (çatallar), `notlar/14` (Paket 1–3), `notlar/20` (Paket 4) | |
| **GLASS notları** | `notlar/04`, `notlar/05`, kurgu belgesi 4.1 | ATLAS grup düzeyinde, GLASS ilaç düzeyinde sayar; uyum kontrolü (S-A) ile etki tutarlılığı (S-B) ayrı sorulardır |

İşaretler: ✓ uygun, ~ kısmen ya da rehbere ek, ✗ uygun değil.

---

## 2. Önce terimler

| Terim | Anlamı |
|---|---|
| **Benzetim (simülasyon)** | Gerçeği bizim belirlediğimiz yapay veri üretip yöntemleri o veride çalıştırmak. Etkinin var olup olmadığını bildiğimiz için yöntemin ne sıklıkla doğru karar verdiği ölçülür |
| **I. tip hata, güç** | Etki yokken "var" deme oranı; etki varken "var" deme oranı |
| **Hücre (benzetimde)** | Faktörlerin bir birleşimi (ör. "standart etkisi orta, COVID var, kompozisyon olayı yok, …"). Her hücrede en az 1000 yapay veri üretilir |
| **Monte Carlo hata payı** | Benzetimin kendi rastgele hatası. 1000 tekrarda %5'lik bir oranın hata payı (2 standart hata) yaklaşık ±1,4 puandır |
| **Ortak rastgele sayılar** | Aynı yapay verinin bütün yöntemlere verilmesi. Yöntem farkı, veri farkından ayrılır |
| **Etki büyüklüğü (z² ölçeğinde)** | z²'nin ortalamasındaki artış. Model doğruyken z²'nin ortalaması 1'dir. 0,42'lik artış, tahmin aralıklarının varyansının 1,42 katına çıkması, yani %95 aralığın gerçekte %90 kapsaması demektir |
| **Çoklu evren** | Makul analiz seçeneklerinin bütün geçerli birleşimlerinin çalıştırılması. Birincil analizin yerini almaz; onun seçimlere ne kadar bağlı olduğunu gösterir |
| **Spesifikasyon eğrisi** | Çoklu evrenin grafiği. Üstte bütün birleşimlerin kestirimleri sıralı, altta her birleşimin hangi seçeneklerden oluştuğu |
| **Tekrar (replikasyon)** | Etkinin bağımsız bir kitlede, burada GLASS'ın AB/AEA dışı ülkelerinde, yeniden aranması |
| **Kaynak × etki etkileşimi** | İki kaynaktaki etki kestirimlerinin farkı. Anlamlıysa etkiler tutarsızdır; ortak etki yorumlanmaz |
| **Cochran Q, I²** | Kestirimler arası tutarsızlığın testi (Q) ve tutarsızlığın toplam değişkenlikteki payı (I²) |
| **Uyum kontrolü** | GLASS'ın AB/AEA kısmı ile ATLAS'ın aynı ülke–yıl–birleşimde aynı değeri verip vermediği. İki kaynak büyük ölçüde aynı izolatları saydığı için bağımsız bir doğrulama değil, ölçüm denetimidir |
| **Temsilci ilaç** | GLASS ilaç başına değer verdiği için, ATLAS'ın ilaç grubunu temsil etmek üzere seçilen tek ilaç |
| **d²** | Ardışık iki yıl arasındaki logit değişiminin, binom örnekleme hatasıyla standartlaştırılıp karesinin alınmışı. Temel model gerektirmeyen bir "beklenmedik değişim" ölçüsü; rehberin köprü modelinin (Var(d)) birimi |
| **Revizyon kontrolü** | Resmî ATLAS dosyasının üçüncü taraf kopyalarla (Emons, ResistanceMap) ve eski GLASS derlemesinin yeni dökümle karşılaştırılması (9. adım) |

---

## 3. Toplu kabul edilen varsayılanlar

| # | Madde | Kabul edilen | Dayanak |
|---|---|---|---|
| T1 | **Benzetimin soruları** | (1) I. tip hata: etki yokken, kompozisyon olayları varken; (2) güç; (3) yanlılık: iki yönlü sabit etkiler ile Sun–Abraham ve Callaway–Sant'Anna; (4) H3 işaretleme kuralının yanlış alarmı. Bu, Paket 4'teki Karar 4.11'in ayarında da kullanılır | Rehber, s. 20 |
| T2 | **Benzetimin faktörleri** | Standart etkisi (yok / küçük / orta), COVID nabzı (yok / var), kompozisyon olayı (yok / var), aşırı yayılım (düşük / yüksek), geçiş zamanlaması (ortak / kademeli), ülke sayısı (15 / 30). Tam faktöriyel: 3 × 2⁵ = 96 hücre; kesirli tasarım gerekmez | Rehber, s. 20 |
| T3 | **Benzetimin kuralları** | Parametreler yalnız keşif grubunun eğitim döneminden. Hücre başına en az 1000 tekrar; tohum raporlanır. Ortak rastgele sayılar. Sonuçlar faktöriyel bir modelle incelenir, önce etkileşimler. Benzetim Aşama 3'ten sonra, hipotez testlerinden önce yapılır; sonuçları gerçek analizden önce raporlanır | Rehber, s. 20–21 |
| T4 | **Benzetimin karar kuralı** | Bir yöntemin I. tip hatası %5'ten Monte Carlo hata payından fazla uzaksa (1000 tekrarda %6,4'ün üstü), o yöntem kullanılmaz ya da düzeltilir. Monte Carlo hata payı = 2 × √(0,05 × 0,95 / R). Düzeltme gerekirse sapma olarak sorulur | Rehber, s. 21 |
| T5 | **Çoklu test** | Ön koşul H_A (sabit sıra); birincil H1, H2, H3 (Holm, α = 0,05); ikincil BH; keşifsel BY. Tekrar testleri ayrı aile (Karar 5.8) | Rehber, s. 21; Paket 4 T4 |
| T6 | **Raporlama** | Etki ölçüleri: odds oranı, yüzde puanı farkı, varyans oranı, kapsama farkı; her biri %95 güven aralığıyla. p-değeri tek başına yorumlanmaz. B8 kontrol listesi ve RECORD. Sapma tablosu. Sınırlılıklar: ekolojik çalışma, olasılıksız örneklem, verinin bir kısmı görüldü | Rehber, s. 21–22 |
| T7 | **Çoklu evrenin kurgusu** | Çatallar 5. adımdaki gibi (hipotez başına 4). C12 uyum kurallarına göre geçersiz birleşimler elenir; elenenler ön kayıt metninde listelenir. Her hipotez için ayrı evren ve spesifikasyon eğrisi; birincil birleşim eğride işaretlenir. Kestirimlerin değişkenliği çatallara ayrıştırılır (çatal başına varyans payı). Evrende hızlı kestiriciler; Bayesçi model çatal değil, ayrı duyarlılık | Rehber C14 adım 1–7; `notlar/12` Karar 6 |
| T8 | **GEE duyarlılığı** (K5'te açık kalan satır) | H1 ve H2'nin logit düzey yanıtları, binom GEE ile de kestirilir: seri içinde AR(1) çalışma korelasyonu, ülke kümeli standart hata. Duyarlılık; karara girmez | Rehber, K5 ("E (GEE) duyarlılık") |
| T9 | **GLASS'ta H_D** | Tekrar analizinde de kompozisyon kontrolleri uygulanır: dengeli panel (2018–2024 her yıl raporlayan ülke × seriler) ve log N. GLASS'ta metaveri yok; olay kuklası ATLAS N kuralının GLASS karşılığıyla (N iki katı ya da yarısı) | Kurgu belgesi 4 ve 8.5 |

---

## 4. Benzetim ve güç

### Karar 5.1 · Benzetimdeki etki büyüklükleri ve güç ölçütü

**Durum.**
- Rehber faktör düzeylerini "yok / küçük / orta" diye verir ama büyüklükleri tanımlamaz; değerler yalnız eğitim döneminden gelmeli.
- 3. adımda güç eşiği 0,80 olarak kabul edildi. Hangi etkiye karşı ve hangi α ile hesaplanacağı açık.
- Birincil yanıt z² olduğu için etki z² ölçeğinde tanımlanmalı.

**Kapsamaya bağlanmış ölçek.** z²'nin ortalaması 1 + δ olursa %95'lik tahmin aralığı gerçekte daha az kapsar:

| Kapsama | δ (z² artışı) | Anlamı |
|---|---|---|
| %93 | 0,17 | "İyi model" kuralının sınırı; Paket 4'teki eşdeğerlik sınırı |
| %90 | 0,42 | Aralıklar belirgin biçimde dar: her 10 tahminden biri dışarıda |
| %85 | 0,85 | Ağır bozulma |

Hesap: δ = (1,96 / z_(1−(1−k)/2))² − 1.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Standart etkisi:** küçük δ = 0,17, orta δ = 0,42 (kapsama %93 ve %90). **COVID nabzı "var":** Eurostat 2020–2021 ortanca aşırı ölümündeki bir ülkede z² artışı 0,42; ülkeler arasında aşırı ölümle doğrusal (doz-yanıt). **Kompozisyon olayı "var":** N'in yarıya inmesi ya da iki katına çıkması (Paket 4, 4.14 eşiği) ve logit düzeyinde, o grubun keşif eğitim dönemindeki yıllık logit değişimi standart sapmasının 2 katı kadar kayma (`D4a`). **Aşırı yayılım düşük / yüksek:** temel modelin keşif uyumundan, grup başına σ_η ve σ_ε'nin alt ve üst çeyreği. **Güç ölçütü:** H1 ve H2 için **orta** etkiye karşı güç ≥ 0,80; Holm'un en sıkı basamağında, yani tek yönlü α = 0,05 / 3 ≈ 0,0167 | ✓ Değerler eğitim döneminden ve rehberin kendi kapsama ölçütünden; hiçbiri test dönemine bakmaz | Etki büyüklükleri yorumlanabilir: "orta" = aralıklar %90'a düştü. Güç ihtiyatlı α ile hesaplanır. "Küçük" etkinin gücü de raporlanır ama kural ona bağlı değil |
| **B** | Aynı ölçekler; güç ölçütü **küçük** etkiye karşı (δ = 0,17) | ✓ | Çok katı: 15 ülkeyle büyük olasılıkla yetmez, yedek kurallar (eğitim 2000, ülke aktarma) devreye girer |
| **C** | Aynı ölçekler; güç ölçütü orta etkiye karşı, **α = 0,05** (Holm'suz) | ~ | Güç olduğundan iyi görünür; Holm'un ilk basamağında gerçek güç daha düşük |

**Önerim: A.**

### Karar 5.2 · Benzetimde temel model

**Durum.**
- Birincil temel model Bayesçi (MCMC). Benzetim 96 hücre × en az 1000 tekrar, yani en az 96.000 yapay veri seti ister.
- Her biri için Bayesçi modeli yeniden kurmak hesapça olanaksız (tek bir uyum dakikalar sürer).
- Rehber ağır modellerin evrende değil ayrı duyarlılıkta kullanılmasını söylüyor (C14, "pratik sınırlar"); benzetim için hüküm yok.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Benzetimde z, aynı yapıdaki **frekansçı** yerel düzey modelinden (Kalman süzgeci, en çok olabilirlik; kalın kuyruk için t hatası) üretilir. **Kalibrasyon alt benzetimi:** en önemli 8 hücrede (standart etkisi × COVID × kompozisyon; aşırı yayılım yüksek; ortak geçiş; 15 ülke) 100'er tekrarda Bayesçi model de çalıştırılır. İki modelin I. tip hata ve güç farkı raporlanır. Fark Monte Carlo hata payını aşarsa sapma olarak sorulur | ~ Rehberin "ağır model ayrı" ilkesinin benzetime uygulanması | Benzetim yapılabilir. Bayesçi modelin farklı davranıp davranmadığı yine görülür |
| **B** | Bütün benzetim Bayesçi modelle, hücre başına 1000 tekrar | ✓ Birebir | Hesap haftalar ya da aylar sürer; pratikte yapılamaz |
| **C** | Bütün benzetim frekansçı modelle; Bayesçi kontrol yok | ~ | En hızlı; birincil modelin benzetimde hiç sınanmamış olması bir boşluk |

**Önerim: A.**

### Karar 5.3 · Güç yetmezse ülke aktarma kuralı

**Durum.**
- 3. adımda (Karar 7) şu sıra kabul edildi:
  1. Güç yetmezse eğitim 2000'den başlar.
  2. Yine yetmezse keşif grubundan doğrulamaya ülke aktarılır. Bu, rehberin yedeğinden bir sapmadır ve `output/sapmalar.md`'ye yazılır.
- Aktarılacak ülkelerin kuralı ön kayda yazılmalı. Birleşik Krallık'ın 2020 sonrası verisi olmadığı için aktarılamaz.
- H3 işaretleme kuralının ayarı keşif grubunda yapılacağı için keşif grubunun tamamen boşalmaması gerekir.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Tabaka korunarak, tek tek, kurayla:** her turda bir ülke aktarılır. Tabaka (bölmedeki 6 bölge × büyüklük tabakası) sırası ve tabaka içindeki ülke önceden yazılı bir tohumla (`20261211`) seçilir. Her turdan sonra güç benzetimi yeniden yapılır. Güç ≥ 0,80 olunca durulur. Keşifte en az 10 ülke kalır; o noktada güç hâlâ yetmezse rehberin yedeği uygulanır (bütün ülkeler, sonuç "keşifsel"). Birleşik Krallık aktarılamaz. **Duyarlılık:** doğrulama sonuçları aktarılan ülkeler olmadan da raporlanır | ~ Önceden kabul edilmiş sapmanın kuralı | Aktarma, sonuca bakılmadan ve tabaka dengesi korunarak yapılır. En az ülke aktarılır |
| **B** | **En büyük N'li keşif ülkeleri önce** (2005–2016 toplam N'e göre), tek tek | ~ | En az aktarmayla en çok güç; ama tabaka dengesi bozulur ve aktarılanlar hep büyük Batı ülkeleri olur |
| **C** | Aktarma yok; güç yetmezse eğitim 2000'den sonra doğrudan rehberin yedeği | ✓ Rehberin yedeği | 3. adımdaki kararın (ii) maddesi geri alınır |

**Önerim: A.** Bu kural ancak eğitim 2000'e çekildikten sonra da güç yetmezse işler.

---

## 5. Çoklu evren

### Karar 5.4 · "Sağlam" kuralı

**Durum.**
- Rehber: "Sonuca 'sağlam' denebilmesi için kaç kombinasyonda aynı yön ve anlamlılık gerektiği, analizden önce belirlenir."
- Uyumsuzlar elenmeden önce birleşim sayıları: bozulma 54, H1 54, H2 24, H3 54.
- Bazı çatal düzeyleri bilerek gücü düşürür (ör. "olaylı ülke–yıllar dışarıda"). Bu yüzden her birleşimde anlamlılık beklemek, iyi bir bulguyu da "sağlam değil" gösterebilir (rehberin Del Giudice ve Gangestad uyarısı).

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Üç sınıf. **Sağlam:** birincil birleşim karar kuralını sağlıyor, geçerli birleşimlerin ≥ %90'ında etki aynı yönde ve ≥ %50'sinde anlamlı (tek yönlü, nominal %5). **Yönce sağlam:** yön koşulu sağlanıyor, anlamlılık koşulu sağlanmıyor; anlamlılığın en çok bağlı olduğu çatal raporlanır. **Sağlam değil:** yön koşulu sağlanmıyor. Birincil birleşim karar kuralını sağlamıyorsa evren yalnız betimsel raporlanır, "sağlam" etiketi verilmez | ✓ Yön ve anlamlılık ayrı ayrı yazılı | Güç düşüren çatallar "sağlam" etiketini haksız yere düşürmez; yön tutarlılığı sıkı tutulur |
| **B** | Sağlam: birleşimlerin ≥ %80'inde aynı yön **ve** anlamlı | ✓ | Daha katı; güç düşüren çatallar yüzünden gerçek bir etki "sağlam değil" çıkabilir |
| **C** | Rehberin bütünsel testi (Simonsohn ve ark.): "etkilenen" etiketi permüte edilir, evren yeniden çalıştırılır; gözlenen anlamlı birleşim payı bu dağılımın üst %5'indeyse sağlam | ~ Rehberde "isteğe bağlı" | En ilkeli; ama hesap yükü evren × permütasyon sayısı. H3'te "etiket" yok, uygulanamaz |

**Önerim: A.** C'nin bütünsel testi istersen H1 için ek (keşifsel) bir analiz olarak eklenebilir.

---

## 6. GLASS tekrarı (AB/AEA dışı)

### Karar 5.5 · GLASS ilaç → ATLAS grubu eşlemesi

**Durum.**
- GLASS ilaç başına değer verir, ATLAS grup başına (kurgu belgesi 4.1).
- Tekrar kümesinde ATLAS grubuna eşlenebilen 10 grup var: *Acinetobacter* karbapenem ve aminoglikozit; *E. coli* ve *K. pneumoniae*: 3. kuşak sefalosporin, florokinolon, karbapenem; MRSA; *S. pneumoniae* penisilin.
- GLASS'ta *P. aeruginosa*, enterokoklar ve *S. pneumoniae* makrolid yok.
- 5. adımda "temsilci / en dirençli" bir çatal olarak kabul edildi; birincil kural açık.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Temsilci ilaç, önceden yazılı kural:** (1) GLASS'ın kendi grup satırı varsa o: *E. coli* 3. kuşak sefalosporin ve MRSA. (2) Yoksa grubun ATLAS tanımındaki ilaçlardan, tekrar kümesinde en çok hücresi olan ilaç. Sonuç (`Y7a`, yalnız hücre sayıları): *E. coli* karbapenem imipenem, florokinolon siprofloksasin; *K. pneumoniae* karbapenem imipenem, florokinolon siprofloksasin, 3. kuşak sefalosporin seftazidim; *Acinetobacter* karbapenem meropenem, aminoglikozit gentamisin; *S. pneumoniae* penisilin G. **Çatal:** en dirençli ilaç (kilitten sonra) | ✓ GLASS el kitabı temsilci ilacı önerir; seçim direnç değerine bakmaz | Kilitten önce sabitlenir. Grup değerinden sistematik olarak düşük kalır, ama bu sapma zaman içinde görece sabit. Yıllar arası değişime (H2'nin yanıtı) etkisi az |
| **B** | **En dirençli ilaç birincil** (her hücrede grubun ilaçlarından %R'si en yüksek olan) | ~ | ATLAS'ın grup tanımına daha yakın düzey. Ama seçilen ilaç yıldan yıla değişebilir: yapay oynaklık, H2'nin yanıtını doğrudan şişirir. Kural direnç değerine bakar |
| **C** | GLASS el kitabının tek tek önerileri (karbapenemde "imipenem ya da meropenem" gibi), seçim elle | ~ | Bazı gruplarda öneri iki ilaç arasında açık kalır; elle seçim izlenebilir değil |

**Önerim: A.**

### Karar 5.6 · GLASS'ta H2 ve H3 nasıl sınanır?

**Durum.**
- GLASS 2018'de başlıyor. Temel model kurulamaz ve z yok.
- I payı yok, ülke metaverisi yok.
- COVID yükü: DSÖ P-skoru (L5, 2020 ve 2021; 57 ülkenin 54'ünde tam).
- Kurgu belgesindeki dönemler: 2018–2019 / 2020–2021 / 2022–2024.
- "Tekrar tuttu" diyebilmek için ATLAS ile GLASS'ta **aynı büyüklüğün** kestirilmesi gerekir. Oysa ATLAS'ın H2'si temel modelin z²'si üzerinden.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **H2:** yanıt d², yani ardışık yıllar arası logit değişiminin binom hatasıyla standartlaştırılmışının karesi. Model: ülke × seri ve yıl sabit etkileri + DSÖ P-skoru × 2020–2021 + log N; ülke kümeli CR2. 2019 değişimi referans, 2022–2024 ayrı katsayı. **Karşılaştırılabilir ATLAS kestirimi:** aynı model, ATLAS doğrulama grubunda, 2018–2024, Eurostat aşırı ölümüyle. Bu, ATLAS'ın birincil sonucu değil; yalnız tekrar karşılaştırması için. **H3:** Paket 4'teki küresel kural (4.10A) 2018–2024'e uyarlanarak: LRT + eğim SD × 6 ≥ 0,1 logit | ✓ Rehber: GLASS'ta "yalnız etkinin yönü ve büyüklüğü sınanır". d² rehberin köprü modelinin birimi | İki kaynakta aynı yanıt, aynı dönem, aynı model: yön ve büyüklük doğrudan karşılaştırılır |
| **B** | **H2:** logit düzey yanıtı (yoğunluk × dönem, direnç düzeyindeki COVID kayması) | ~ | "Model bozuldu mu" sorusu değil, "direnç düzeyi değişti mi" sorusu sınanır. ATLAS'ın birincil H2'siyle karşılaştırılamaz |
| **C** | Yalnız ortak nabız (2020–2021 ile 2018–2019 karşılaştırması), COVID yükü kullanılmaz | ~ Rehberin K10 yedeği | Doz-yanıt yok; GLASS'ta 2020'deki ülke girişleri (47 → 57) nabızla karışır |

**Önerim: A.**

### Karar 5.7 · "Tekrar tuttu" ölçütü

**Durum.**
- Kurgu belgesindeki önceki öneri: "aynı yön ve %95 güven aralıklarının örtüşmesi".
- Bu ölçüt zayıf. GLASS'taki etki sıfırı içerse bile güven aralıkları örtüşebilir; örtüşme yaklaşık %0,6 düzeyinde bir fark testine denk gelir.
- Rehber: önce kaynak × etki etkileşimi, sonra ortak etki; etkiler tutarsızsa kaynak bazında ayrı raporlanır.
- Karşılaştırma, 5.6A'daki ortak büyüklük üzerinden yapılır.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Dört sonuç sınıfı. **Tuttu:** GLASS'ta etki aynı yönde ve anlamlı (tek yönlü; tekrar ailesi içinde H2 ve H3 arasında Holm, α = 0,05) **ve** kaynak × etki etkileşimi %5'te anlamlı değil. O zaman ortak etki (sabit etkili meta-analiz) ve I² raporlanır. **Yönü tuttu, büyüklüğü farklı:** aynı yön ve anlamlı, ama etkileşim anlamlı. **Belirsiz:** aynı yön, anlamsız. **Tutmadı:** zıt yön ve anlamlı. Tutmazsa olası açıklamalar önceden yazılır: Avrupa'ya ya da EARS-Net ölçüm sistemine özgü etki, ilaç–grup ölçüm farkı (kurgu belgesi 4.1), farklı COVID göstergesi | ✓ Rehberin sırası (etkileşim, sonra ortak etki) | Sonuç dört net sınıftan birine düşer; "tuttu" hem anlamlılık hem büyüklük uyumu ister |
| **B** | Aynı yön ve %95 güven aralıklarının örtüşmesi (önceki öneri) | ~ | Gevşek; GLASS'ta etki yokken bile "tuttu" denebilir |
| **C** | Yalnız aynı yön (nokta tahmini) | ✗ | Önermiyorum |

**Önerim: A.**

---

## 7. Ölçüm denetimleri

### Karar 5.8 · GLASS AB/AEA uyum kontrolünün ve revizyon kontrolünün karar kuralı

**Durum.**
- **Uyum kontrolü (9. adım):** aynı ülke–yıl–birleşimde GLASS AB/AEA ile ATLAS karşılaştırılır.
  - GLASS ilaç düzeyinde, ATLAS grup düzeyinde saydığı için GLASS değerinin ATLAS'ınkinden **küçük ya da ona eşit** olması beklenir (kurgu belgesi 4.1).
  - İstisnalar tanımı aynı olan satırlar: MRSA ve *E. coli* 3. kuşak sefalosporinin GLASS grup satırı.
- **Revizyon kontrolü (9. adım, 6. adım Karar 6A):** resmî ATLAS, Emons ve ResistanceMap ile (I + R tanımı eşitlenerek) karşılaştırılır; eski GLASS derlemesi yeni dökümle. Yöntemi ve karar kuralının ön kayda yazılması kararlaştırılmıştı.
- İki kontrol de birincil analizleri değiştirmez. Yalnız yorumu ve sınırlılıkları belirler.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Her iki kontrol, birleşim başına:** d = logit(kopya ya da GLASS) − logit(ATLAS). Ortalama d için TOST, Δ = ±0,1 (K4), ülke kümeli CR2; ülke kümesi bootstrap duyarlılık. Bland-Altman (sistematik sapma, %95 uyum sınırları, farkın düzeye bağlılığı) ve Lin katsayısı raporlanır, eşik konmaz. **Karar tablosu:** (1) Δ içinde → "uyumlu; ATLAS esas, diğeri uyum kanıtı". (2) Δ dışında, fark beklenen yönde (GLASS < ATLAS) ve birleşim çok ilaçlı → "ilaç–grup tanım farkıyla uyumlu". (3) Δ dışında, tanımı aynı birleşimde ya da beklenmeyen yönde → "açıklanamayan fark"; sınırlılık olarak yazılır ve tekrar sonucunun yorumuna eklenir. Revizyon kontrolünde (3) çıkan birleşimler için farklı kayıtların sayısı ve yılları listelenir | ✓ Rehberin Aşama 2b'si ve karar tablosu birebir | Her birleşim üç sınıftan birine düşer; önceden bilinen ölçüm farkı "uyumsuzluk" sayılmaz |
| **B** | Bütün birleşimler havuzlanarak tek TOST | ~ | Birleşime özgü tanım farkları ortalamada kaybolur |
| **C** | Karar Lin katsayısına bağlanır (ör. ≥ 0,90 uyumlu) | ~ Rehberde eşik yok | Lin katsayısı düzeylerin yayılımına bağlıdır; ülkeler arası farkın büyük olduğu bu veride yüksek çıkması kolay |

**Önerim: A.**

### Karar 5.9 · Tekrar ve uyum sonuçlarının sırası

**Durum.**
- Uyum kontrolü, GLASS'ın AB/AEA kısmında ölçüm farkının büyüklüğünü gösterir.
- Bu bilgi GLASS AB/AEA dışı tekrarının yorumunu etkiler. Ama tekrarın kendisini etkilememeli: tekrar analizi, uyum sonucuna göre değiştirilmemeli.

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Tekrar analizi (5.5–5.7) ön kayıttaki biçimiyle, uyum kontrolünden **bağımsız** yapılır. Uyum sonucu yalnız tekrarın yorum cümlesine eklenir: ör. "tekrar tutmadı; bu birleşimde GLASS ile ATLAS arasında açıklanamayan ölçüm farkı da var". Uyum sonucuna bakarak eşleme kuralı ya da birleşim seçimi değiştirilmez | Çatallanan yollar kapanır; uyum sonucu tekrarın sonucunu "kurtarmak" için kullanılamaz |
| **B** | Uyum kontrolünde "açıklanamayan fark" çıkan birleşimler tekrar analizinden çıkarılır | Kural önceden yazılı olsa da tekrarın kapsamı bir sonuç değişkenine bağlanır |

**Önerim: A.**

---

## 8. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| — | Toplu kabul (Bölüm 3, T1–T9) | Kabul | Değiştirmek istediğim satırlar var | — | **A** | [ ] A  [ ] B |
| 5.1 | Etki büyüklükleri ve güç ölçütü | Küçük 0,17 / orta 0,42; güç ≥ 0,80 orta etkiye, α = 0,05/3 | Güç küçük etkiye | Güç orta etkiye, α = 0,05 | **A** | [ ] A  [ ] B  [ ] C |
| 5.2 | Benzetimde temel model | Frekansçı + 8 hücrede Bayesçi kalibrasyon | Tamamen Bayesçi | Tamamen frekansçı | **A** | [ ] A  [ ] B  [ ] C |
| 5.3 | Ülke aktarma kuralı | Tabaka korunarak, tek tek, kurayla; keşifte ≥ 10 | En büyük N önce | Aktarma yok | **A** | [ ] A  [ ] B  [ ] C |
| 5.4 | "Sağlam" kuralı | Yön ≥ %90 ve anlamlı ≥ %50; üç sınıf | Yön ve anlamlı ≥ %80 | Bütünsel permütasyon testi | **A** | [ ] A  [ ] B  [ ] C |
| 5.5 | GLASS eşleme | Temsilci ilaç, yazılı kural; en dirençli çatal | En dirençli birincil | El kitabından elle | **A** | [ ] A  [ ] B  [ ] C |
| 5.6 | GLASS'ta H2 ve H3 | d² yanıtı + DSÖ P-skoru; ATLAS'ta aynı kestirim | Logit düzey | Yalnız ortak nabız | **A** | [ ] A  [ ] B  [ ] C |
| 5.7 | "Tekrar tuttu" | Aynı yön, anlamlı ve etkileşim yok; dört sınıf | GA örtüşmesi | Yalnız yön | **A** | [ ] A  [ ] B  [ ] C |
| 5.8 | Uyum ve revizyon kontrolü | Birleşim başına TOST + üç sınıflı karar tablosu | Havuzlanmış TOST | Lin eşiği | **A** | [ ] A  [ ] B  [ ] C |
| 5.9 | Tekrar ile uyumun sırası | Tekrar uyumdan bağımsız | Uyumsuz birleşimler çıkarılır | — | **A** | [ ] A  [ ] B |

**Önceki kararlara dokunan seçenekler:**
- **5.3C:** 3. adımdaki ülke aktarma yedeğini geri alır.
- **5.6A:** ATLAS'ta tekrar karşılaştırması için ek bir kestirim tanımlar. Bu kestirim birincil değildir.
- **5.2A:** Benzetimde birincil modelin yerine yapısı aynı frekansçı bir model koyar. Kalibrasyon alt benzetimiyle denetlenir.

---

## 9. Bu belgeden sonra

1. Kararların bu belgeye, `DENEY-KURGUSU.md`'ye (Bölüm 4, 5, 9, 10, 11) ve `notlar/13`'e işlenmesi; commit ve push. Bununla 6b (açık maddelerin kapanması) biter.
2. **6c · Paket kurulumu ve `renv.lock`.** Gereken R paketlerinin listesi ve sürümleri, ayrıca `AMR` paketiyle Liste 1'in bağımsız kontrolü. Kurulum için ayrıca onayını isteyeceğim.
3. **6d · Ön kayıt metni** (`on-kayit/on_kayit.md`) ve analiz iskeleti. Paket 4'teki karar 4.14A gereği Liste 5'ten olay listesinin hesaplanması da burada; betik önce sana gösterilir.
4. **6e · Kilit:** SHA-256, tarih, git etiketi; o anda vereceğin ayrı izinle `00-onkayit/`'e tek seferlik kopya.

---

## 10. Verilen kararlar (10.12.2026)

Kullanıcının seçimi: "5.1a 5.2b 5.3c 5.4a 5.5 a 5.6a 5.7a 5.8a 5.9a".

- **5.1 · A.** Etki büyüklükleri kapsamaya bağlı: küçük δ = 0,17 (kapsama %93), orta δ = 0,42 (kapsama %90). COVID nabzı "var": Eurostat 2020–2021 ortanca aşırı ölümündeki ülkede z² artışı 0,42, doğrusal doz-yanıt. Kompozisyon olayı "var": N yarıya ya da iki katına, logit düzeyinde keşif eğitim dönemi yıllık değişim SS'sinin 2 katı kayma (`D4a`). Aşırı yayılım düşük / yüksek: temel modelin keşif uyumundan grup başına σ_η ve σ_ε'nin alt ve üst çeyreği. Güç ölçütü: H1 ve H2 için orta etkiye karşı güç ≥ 0,80, tek yönlü α = 0,05 / 3.
- **5.2 · B.** Benzetimin tamamı birincil Bayesçi temel modelle, hücre başına en az 1000 tekrar. *Uygulamaya ilişkin açık nokta:* hesap yükü (Bölüm 11).
- **5.3 · C.** Ülke aktarma yok. Güç yetmezse önce eğitim 2000'den başlar; yine yetmezse rehberin yedeği uygulanır: ülke bölmesi bırakılır, bütün ülkeler kullanılır, sonuç "keşifsel" etiketlenir. **Bu, 3. adımdaki Karar 7'nin (ii) maddesini geri alır** (`notlar/10`'a not düşüldü). Böylece rehberden bir sapma ortadan kalkar.
- **5.4 · A.** "Sağlam": birincil birleşim karar kuralını sağlıyor, geçerli birleşimlerin ≥ %90'ında aynı yön ve ≥ %50'sinde anlamlı (tek yönlü, nominal %5). "Yönce sağlam" ve "sağlam değil" sınıfları. Birincil sağlanmazsa evren yalnız betimsel.
- **5.5 · A.** GLASS eşlemesi: GLASS'ın kendi grup satırı (*E. coli* 3. kuşak sefalosporin, MRSA); yoksa grubun ATLAS tanımındaki ilaçlardan tekrar kümesinde en çok hücresi olan ilaç. En dirençli ilaç çatal.
- **5.6 · A.** GLASS'ta H2: d² yanıtı, DSÖ P-skoru × 2020–2021, log N, ülke kümeli CR2. ATLAS doğrulama grubunda aynı model, 2018–2024, Eurostat'la (yalnız tekrar karşılaştırması için). GLASS'ta H3: LRT + eğim SD × 6 ≥ 0,1 logit.
- **5.7 · A.** "Tekrar tuttu" dört sınıf: tuttu (aynı yön, anlamlı; tekrar ailesinde H2–H3 Holm; kaynak × etki etkileşimi anlamsız) / yönü tuttu, büyüklüğü farklı / belirsiz / tutmadı.
- **5.8 · A.** Uyum ve revizyon kontrolü birleşim başına: TOST Δ = ±0,1, CR2 (küme bootstrap duyarlılık); Bland-Altman ve Lin raporlanır; üç sınıflı karar tablosu.
- **5.9 · A.** Tekrar analizi uyum kontrolünden bağımsız; uyum sonucu yalnız yorum cümlesine eklenir.

## 11. Kullanıcıya sorulan açık noktalar (10.12.2026)

1. **Toplu kabul (T1–T9)** seçimde anılmadı; ayrıca soruldu.
2. **5.2B'nin hesap yükü.** Tam faktöriyel 96 hücre × 1000 tekrar = 96.000 Bayesçi uyum. Buna güç yetmezse eğitim 2000 tekrarı ve H3 ayarının yanlış alarm benzetimi (Karar 4.11) de eklenir. Rehber hücre sayısı çoksa önce 2^k tarama, sonra çözünürlük V kesirli faktöriyel öneriyor (s. 20). Hangi yolun izleneceği soruldu.

### 11.1 · Yanıtlar (10.12.2026)

1. **Toplu kabul (T1–T9): kabul.**
2. **Benzetimin uygulanması:** tam faktöriyel, **96 hücre × 1000 tekrar, hepsi Bayesçi temel modelle**, Google Cloud'da (`teori1453` projesi). Bu karar kullanıcının yan oturumunda ("btw: Google Collab MCP görünürlüğü") konuşuldu; oradaki kısıtlar ön kayda yazılır:
   - buluta yalnız yapay (benzetim) veri ve keşif grubunun eğitim döneminden türetilmiş parametreler gider; ham veri ve doğrulama grubu gitmez;
   - Paket 5 kilitlenmeden gerçek benzetim çalışmaz;
   - her makine açma adımı ayrıca onaylanır; betik iş bitince makineyi kendiliğinden kapatır;
   - hesap ortamı (makine tipi, R ve CmdStan sürümleri) rapora ve `renv` kaydına yazılır.

   **Süre ölçümü (yan oturumun bildirimi, bu oturumda doğrulanmadı):** sahte veride (15 ülke × 12 yıl), 4 zincir × 1000 + 1000 yinelemeli bir Stan yerel düzey modeliyle M3'te 100 uyum 4,2 dakika sürdü; tek çekirdekte uyum başına yaklaşık 18 saniye. Ölçümde kullanılan Stan dosyası bu depoda değil. Bu çalışmanın temel modeli henüz yazılmadı (7. adım), bu yüzden gerçek süre farklı olabilir; ilk gerçek uyumda yeniden ölçülür. Tahmin: 96 hücre × 1000 ≈ 670 çekirdek-saat.

   Maliyet tahmini (yan oturumun hesabı): yaklaşık 3,7 makine-saati, Spot ~950 TL, isteğe bağlı ~2.600 TL; ₺2.990'lık krediye sığıyor. Güç yetmezse eğitim 2000 tekrarı ve H3 ayarının yanlış alarm benzetimi (Karar 4.11) ek maliyettir.

### 11.2 · Hesap ortamı kararı (10.12.2026)

Kullanıcı, "Gerçek verideki temel modeli bu Mac'te mi kuralım, yoksa keşif verisini Google Cloud'a göndererek orada mı?" sorusuna: **"her şeyi cloudda hızlıca yapacağız"**.

- Bütün hesaplar Google Cloud'da (`teori1453`): temel model, benzetim ve sonraki analizler.
- Bu, 11.1'deki "buluta yalnız yapay veri ve keşif eğitim parametreleri gider" kısıtını değiştirir. Yeni kural: buluta giden veri aşamaya bağlıdır. 7. adımda ve benzetimde yalnız keşif grubunun 2005–2014 ATLAS hücreleri ve yapay veri gider. Doğrulama grubunun ve 2017–2025'in verisi ancak benzetim bittikten sonra gider (K1).
- Diğer kısıtlar aynen geçerli: her makine açılışı ayrıca onaylanır; betik iş bitince makineyi kapatır; hesap ortamı raporlanır.
- Not: tek bir Bayesçi uyum yaklaşık 4 çekirdek kullanır; 360 çekirdeğin kazancı asıl benzetimde ve paralel çalıştırılabilen işlerdedir.
