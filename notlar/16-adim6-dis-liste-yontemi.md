# 6. adım · Dış listelerin çıkarılma yöntemi

*Karar belgesi · 09.12.2026 · Bu belgede hiçbir liste çıkarılmadı, hiçbir hesap yapılmadı.*

Yöntemi yazabilmek için dış dosyaların yalnız **yapısına** baktım:
- EUCAST tablolarının sayfa adları ve "Changes" sayfasının ilk satırları;
- Eurostat dosyasının başlık satırı;
- DSÖ zip dosyasının içerik listesi;
- ECDC ülke özetlerinde yalnız metaveri satırlarının etiketleri.

Ülke özetlerinin direnç tablolarına bakmadım (Bölüm 1, kural 3).

İndirilen 21 dosyadan beş liste çıkacak. Bu belge her listenin hangi dosyanın hangi kısmından, hangi kuralla çıkarılacağını anlatıyor ve 6 kararı soruyor.

---

## 1. Bütün listeler için ortak kurallar

1. **Betikle çıkarılır.** `scripts/06a_dis_listeler.R`. Sonuçlar `data/external/turetilmis/*.csv`'ye yazılır ve git'e girer (kamuya açık belgelerden türetilmiş listeler). Her satırda kaynağı yazar: dosya, sayfa ya da Excel sayfası ve satır.
2. **Çift denetim.** Program çıkarır, sonra iki denetim yapılır. Sayısal listeler ayrı bir kodla ve farklı bir okuma yöntemiyle yeniden çıkarılır; iki sonuç satır satır otomatik karşılaştırılır. Metinden sınıflama gerektiren listelerde küçük listelerin tamamı, büyük listelerden tohumlu rastgele bir örneklem ve iki yöntemin ayrıştığı bütün satırlar kaynağıyla elle karşılaştırılır. Sonuçlar ayrı denetim dosyalarına yazılır; listelerin kendisine "denetlendi" işareti konmaz. Betik: `scripts/06a2_dis_liste_denetimi.R`.
   *Düzeltme (09.12.2026):* İlk sürümde "her satır kaynağıyla elle karşılaştırılır, sonuç bir denetim sütununa yazılır" yazıyordu. 5.000 satırlık metaveri için bu gerçekçi bir söz değildi ve 6a betiği bu sütuna kanıtsız olarak "doğrulandı" yazdı (`notlar/18`, madde 1).
3. **Körlük.** ECDC ülke özetleri metaverinin yanında ülkelerin direnç yüzdelerini de içerir; bunlar doğrulama grubunu ve test dönemini de kapsar. Bu yüzden program bu PDF'lerden **yalnız adı belli metaveri satırlarını** okur: nüfus kapsamı, temsiliyet, kan kültürü, laboratuvar sayısı, EUCAST kullanımı, dış kalite değerlendirmesi. Başka hiçbir satır okunmaz, ekrana ya da dosyaya yazılmaz.
4. **Sıra.** Listeler AMR verisiyle hiç eşleştirilmeden önce çıkarılır ve ön kayıtla birlikte kilitlenir. Rehber 02, Ek A: "Sorun, AMR sonuçlarını görerek gösterge seçmektir."
5. **Onay.** Betik yazıldıktan sonra çalıştırmadan önce sana gösterilir.

---

## 2. Liste 1 · Standart değişikliğinden etkilenen ilaç–bakteri grupları (H1)

**Kaynaklar**
- **EUCAST tablolarının "Changes" sayfası** (A1–A11). Her sürümde bir öncekinden değişiklikleri bakteri grubu başına listeler. Başlıklar: "New breakpoints", "Revised breakpoints", "Deleted breakpoints", "Revised comments", "General". Örnek: v9.0'da *Pseudomonas* için "Revised breakpoints · Imipenem (MIC and zone diameter)"; *Acinetobacter* için "Revised breakpoints · Imipenem, Ciprofloxacin".
- **EUCAST'in genel değişiklikleri.** v9.0'da S, I ve R tanımları değişti ve "teknik belirsizlik alanı" (ATU) eklendi; bunlar bütün gruplara dokunur.
- **EARS-Net raporlama protokolleri 2020 ve 2021** (A13–A14). Hangi ilacın hangi ATLAS grubunu oluşturduğunu ve grup tanımlarının değişip değişmediğini (ör. aminoglikozit grubundaki ilaçlar) verir.

**Yöntem**
1. ATLAS'ın 26 grubunun her biri için grubu oluşturan ilaçlar EARS-Net protokolünden listelenir. Örneğin *E. coli* florokinolon: siprofloksasin, levofloksasin, ofloksasin.
2. Her sürümün "Changes" sayfasında ilgili bakteri bölümünden bu ilaçların geçtiği her madde çıkarılır: hangi sürüm, hangi başlık altında, MIC mi disk mi.
3. Her grup ve yıl için değişiklik **Karar L1**'deki kurala göre sınıflanır: etkilenen, kısmen etkilenen, etkilenmeyen.
4. **Bağımsız kontrol:** R'ın `AMR` paketindeki makinece okunur EUCAST kırılma noktalarıyla (yıllara göre) karşılaştırılır. Bunun için paket 6c'de kurulmalı; kurulum onayın sonra gelir. Uyuşmazlık olursa EUCAST'in kendi tablosu esas alınır ve not düşülür.

### Karar L1 · "Etkilenen" ne demek?

| | Kural | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Etkilenen:** grubu oluşturan ilaçlardan en az birinde MIC kırılma noktası (S ya da R sınırı) değişti, ya da I aralığı açıldı / kapandı, ya da EARS-Net grup tanımını değiştirdi. **Kısmen etkilenen:** yalnız disk zonu, doz notu ("yüksek doz") ya da yorum değişti. **Etkilenmeyen:** hiçbiri | ✓ Rehber 02 üç sınıf ister; H1'in öngörüsü "yalnız kırılma noktası ya da kategori tanımı değişen çiftlerde" | Sınıflar H1'in öngörüsüne birebir bağlı. Kısmen etkilenenler ayrı bir grup olarak analize girer (kurgu belgesi 8.2) |
| **B** | Yalnız MIC kırılma noktası değişikliği "etkilenen"; geri kalanı "etkilenmeyen" | ~ "Kısmen" sınıfı kaybolur | Doz notu ya da zon değişikliği olan gruplar kontrol grubuna karışır ve H1'in etkisini sulandırabilir |
| **C** | Changes sayfasında herhangi bir değişiklik "etkilenen" | ~ | Neredeyse her grup etkilenen olur; kontrol grubu kalmaz |

**Önerim: A.**

### Karar L2 · Hangi değişiklikler H1'in "standart değişikliği" sayılır?

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Birincil:** EUCAST v9.0 (2019; S/I/R tanımları ve o sürümdeki kırılma noktası değişiklikleri) ve EARS-Net'in 2020 grup tanımı değişiklikleri. Sonraki sürümlerin (v10.0–v15.0) değişiklikleri ayrı olaylar olarak listelenir ve ikincil analizde kullanılır. 2015–2018 sürümlerinin değişiklikleri plasebo yılları (2014, 2015) ve eğitim dönemi için "olay yok" doğrulamasında kullanılır | ✓ Rehber H1'i "EUCAST 2019 v9.0 ve sonraki sürümlerde kırılma noktası ya da I tanımı değişen çiftler" diye yazar | Birincil sınama tek ve iyi tanımlı bir olaya dayanır; sonraki değişiklikler sonucu karıştırmaz, ayrıca görülür |
| **B** | 2019–2025'teki bütün değişiklikler birincil; her grubun etkilenme yılı ilk değişiklik yılı | ✓ "ve sonraki sürümlerde" | Kademeli farkların farkı için daha çok olay; ama 2020'den sonraki değişiklikler COVID ile aynı yıllara düşer ve H1 ile H2 karışabilir |

**Önerim: A.**

---

## 3. Liste 2 · Ülkelerin EUCAST'e geçiş yılları (H1, karar noktası K8)

**Kaynak:** ECDC ülke özetleri (B1–B4). Dört dosya birlikte 2015–2025'i kapsıyor: B1 2015–2019, B2 2016–2020, B3 2020–2024, B4 2021–2025. Her ülke için "Percentage of laboratories using EUCAST or EUCAST-harmonised guidelines" satırı var.

**Önemli kısıt.** Bu satır laboratuvarların **EUCAST mı CLSI mı** kullandığını söyler, **hangi EUCAST sürümünü** kullandığını söylemez. Yani bir ülkenin v9.0'a (2019 tanım değişikliğine) hangi yıl geçtiği bu kaynaklardan ölçülemez. Ayrıca EARS-Net 2019 verisinden itibaren yalnız EUCAST kullanan laboratuvarları kabul ediyor. EUCAST ise yeni tanımların 2020 sonuna kadar uygulanmasını bekledi.

### Karar L3 · Geçiş yılı nasıl tanımlanır?

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **v9.0 için ortak geçiş: 2019** (yürürlük yılı) bütün ülkelerde birincil. Kademeli alternatif: 2020 (uygulama son tarihi) duyarlılıkta. Ayrıca ülke özetlerinden **CLSI'den EUCAST'e geçen ülke–yıllar** (EUCAST kullanan laboratuvar payının sıçradığı yıllar) ayrı bir "tanım olayı" olarak listelenir ve kompozisyon kontrolünde olaylı ülke–yıl sayılır | ~ Rehberin varsayılanı "ülkenin geçiş yılı (metaveri)"; metaveri sürüm bilgisi vermediği için ortak yıl zorunlu. Kademeli zamanlama benzetimde zaten bir faktör | Ülke başına ayrı geçiş yılı yok; kademeli farkların farkı tek dönemli farkların farkına yaklaşır. CLSI'den EUCAST'e geçiş gibi ayrı bir standart olayı da yakalanır |
| **B** | Ülkeye özgü geçiş yılı: EUCAST kullanan laboratuvar payının ilk kez %100'e ulaştığı yıl; 2019'dan önceyse 2019 | ~ | CLSI'den EUCAST'e geçiş ile v9.0 değişikliği aynı değişkende karışır; iki farklı olay tek olaymış gibi görünür |
| **C** | Ülkelere sürüm geçiş yılları sorulur ya da ulusal raporlardan toplanır | ✓ En doğru | Bu çalışmanın kapsamını aşar; 30 ülkeden bilgi gerekir |

**Önerim: A.** Bu kısıt ön kayıtta sınırlılık olarak yazılır.

---

## 4. Liste 3 · Patojenlerin hastane bağlantısı sınıfı (H2)

**Kaynak önerisi değişti.** Kaynak tablosunda iki makale vardı:
- **Cassini ve ark. 2019:** 2015 verisi; patojen–ilaç birleşimlerine göre sağlık hizmetiyle ilişkili enfeksiyon payı.
- **Kinross ve ark. 2022:** COVID döneminde *Acinetobacter* artışı.

Kinross'u sınıflama için kullanmamayı öneriyorum. O makale H2'nin sonucunun kendisini, yani test dönemindeki COVID artışını bildiriyor. Sınıfı ondan almak, "COVID etkisi görülen patojen hastane kaynaklı sayılsın" döngüsüne yol açar. Cassini 2015 verisine dayandığı için böyle bir risk taşımıyor. (Kinross'un bulgusu zaten körlük beyanında "görüldü" diye kayıtlı.)

### Karar L4 · Sınıfın kaynağı ve eşiği

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Yalnız Cassini 2019.** Sağlık hizmetiyle ilişkili enfeksiyon payı ≥ %50 olan patojen–ilaç birleşimi "hastane kaynaklı". Cassini'de olmayan ATLAS grupları için aynı patojenin Cassini'deki birleşimlerinin ortalaması kullanılır; patojen hiç yoksa "sınıflanmamış" kalır ve H2'nin bu öngörüsüne girmez | ✓ "Kaynağıyla listelenir"; kaynak test dönemine bakmaz | Sınıf önceden ve dış kaynaktan. Bazı gruplar sınıflanmamış kalabilir |
| **B** | Rehberin listesi aynen (*Acinetobacter*, *E. faecium*, *K. pneumoniae* karbapenem), Cassini yalnız dayanak | ~ Rehberin listesi kısa | Az sayıda grup "hastane kaynaklı"; öngörünün gücü düşer |
| **C** | Cassini + Kinross | ✗ Döngü riski | Önermiyorum |

**Önerim: A.** Cassini'nin tablosu web sayfasından okunacak. Ek dosya gerekirse ayrıca sorarım.

---

## 5. Liste 4 · Ülke–yıl COVID yükü (H2, karar noktası K10)

**Kaynaklar**
- **Eurostat `demo_mexrt` (C1).** Ülke başına aylık aşırı ölüm yüzdesi (2016–2019 tabanına göre), 2020-01'den 2025-04'e. AB ve EFTA ülkeleri; Birleşik Krallık yok, ama Birleşik Krallık'ın 2020 sonrası verisi zaten yok. Birincil gösterge.
- **ECDC yatış verisi (C2).** Hastaneye ve yoğun bakıma haftalık yatış oranları; bazı ülkeler hiç raporlamamış. Duyarlılık göstergesi.
- **DSÖ tahminleri (C4).** Ülke başına 2020 ve 2021 aşırı ölüm tahminleri. Yalnız GLASS tekrarı için, AB/AEA dışı ülkelerde.

### Karar L5 · Yıllık değere çevirme ve eksik ülke–yıl kuralı (Rehber 02, Ek A'nın istediği dört kural)

| | Kural | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Birincil gösterge:** Eurostat aylık aşırı ölüm yüzdelerinin takvim yılı ortalaması (Ocak–Aralık), 2020 ve 2021 için ayrı ayrı; 2022 ayrı bir katsayı için aynı yolla. **Duyarlılık göstergesi:** ECDC yoğun bakım yatışlarının 100 bin kişi başına yıllık toplamı. **Eksik ülke–yıl:** gösterge eksikse o ülke–yıl birincil doz-yanıt analizinden çıkarılır ve "bilinmiyor" diye raporlanır; sayısı ön kayda yazılır. **GLASS:** DSÖ'nün 2020 ve 2021 aşırı ölüm tahmini, 100 bin kişi başına | ✓ Ek A'nın dört maddesine (gösterge, çevirme, yıllar, eksik) birebir yanıt | Basit, ülkeler arasında karşılaştırılabilir; Ocak–Şubat 2020'nin pandemi öncesi ayları yılın ortalamasını hafifçe düşürür (bütün ülkelerde aynı yönde) |
| **B** | A ile aynı; yalnız 2020 Mart–Aralık ortalaması (pandeminin başladığı aydan) | ✓ | Yılın ilk iki ayı dışarıda; 2020 ve 2021 farklı uzunlukta dönemlerden hesaplanır |
| **C** | 2020 Mart – 2021 Aralık için tek birikimli değer (ülke başına bir sayı) | ~ | Yıl ayrımı kaybolur; H2'nin 2020 ve 2021'i ayrı izleyen olay çalışmasıyla uyumsuz |

**Önerim: A.**

---

## 6. Liste 5 · Metaveri (kompozisyon kontrolü, karar noktası K12)

**Kaynak:** ECDC ülke özetleri (B1–B4). Ülke ve yıl başına:
- tahmini nüfus kapsamı (%);
- coğrafi, hastane ve izolat temsiliyeti;
- 1.000 hasta-günü başına kan kültürü seti;
- EARS-Net'e veri gönderen laboratuvar sayısı;
- EUCAST kullanan ve dış kalite değerlendirmesine katılan laboratuvar yüzdesi.

Ek 1 E1.4'teki metaveri bunlarla karşılaştırılır (K12: "yalnız kaynaktan doğrulanmış değerler girer"). Not: "Unknown" ve "ND" değerleri sık; bunlar "bilinmiyor" diye kodlanır.

### Karar L6 · Dosyalar aynı yılı farklı verirse ve Ek 1 ile çelişirse

Dosyaların kapsadığı yıllar örtüşüyor: 2016–2019 iki dosyada, 2020 iki dosyada, 2021–2024 iki dosyada.

| | Kural | Seçersen sonucu |
|---|---|---|
| **A** | **En yeni rapor esas alınır** (ECDC değerleri sonradan düzeltebilir). Örtüşen yıllardaki her fark ayrı bir tabloda listelenir. Ek 1 E1.4 ile çelişkide ECDC değeri esas alınır; çelişki listelenir | Tek ve izlenebilir bir değer; düzeltmeler kaybolmaz |
| **B** | Her yıl o yılın verisini ilk yayımlayan rapordan alınır | Sonraki düzeltmeler görmezden gelinir |

**Önerim: A.**

---

## 7. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| L1 | "Etkilenen" tanımı | MIC kırılma noktası, I aralığı ya da grup tanımı → etkilenen; zon, doz, yorum → kısmen | Yalnız MIC → etkilenen | Her değişiklik → etkilenen | **A** | [ ] A  [ ] B  [ ] C |
| L2 | Hangi değişiklikler birincil | v9.0 (2019) + EARS-Net 2020; sonrası ikincil | 2019–2025 hepsi | — | **A** | [ ] A  [ ] B |
| L3 | Geçiş yılı | 2019 ortak (2020 duyarlılık) + CLSI→EUCAST geçişleri olay | Ülkeye özgü (EUCAST payı %100) | Ülkelerden sorulur | **A** | [ ] A  [ ] B  [ ] C |
| L4 | Hastane bağlantısı sınıfı | Yalnız Cassini, eşik %50 | Rehberin listesi | Cassini + Kinross | **A** | [ ] A  [ ] B  [ ] C |
| L5 | COVID yıllık değeri | Takvim yılı ortalaması; eksik → çıkarılır; GLASS için DSÖ | 2020 Mart–Aralık | Tek birikimli değer | **A** | [ ] A  [ ] B  [ ] C |
| L6 | Metaveri çakışması | En yeni rapor; farklar listelenir | İlk yayımlayan rapor | — | **A** | [ ] A  [ ] B |

Kararlardan sonra betiği yazıp çalıştırmadan önce sana gösteririm. Liste 1'in bağımsız kontrolü için `AMR` paketinin kurulması gerekiyor. Bu kurulumu 6c'deki toplu paket kurulumuyla birlikte onayına sunacağım; istersen öne de alabiliriz.

---

## 8. Verilen kararlar (09.12.2026)
Kullanıcı altı kararın hepsinde A'yı seçti:
- **L1** MIC kırılma noktası, I aralığı ya da EARS-Net grup tanımı değişikliği → etkilenen; yalnız disk zonu, doz notu ya da yorum → kısmen etkilenen; hiçbiri → etkilenmeyen.
- **L2** Birincil: EUCAST v9.0 (2019) ve EARS-Net 2020 grup tanımı değişiklikleri. v10.0–v15.0 ayrı olaylar, ikincil. 2015–2018 sürümleri plasebo ve eğitim dönemi için "olay yok" doğrulamasında.
- **L3** v9.0 için ortak geçiş yılı 2019; 2020 duyarlılık. CLSI'den EUCAST'e geçen ülke–yıllar ayrı "tanım olayı".
- **L4** Hastane bağlantısı sınıfı yalnız Cassini ve ark. 2019'dan; sağlık hizmetiyle ilişkili pay ≥ %50. Kinross ve ark. 2022 sınıflamada kullanılmaz (döngü riski).
- **L5** Eurostat aylık aşırı ölüm yüzdesinin takvim yılı ortalaması (2020, 2021; 2022 ayrı katsayı); ECDC yoğun bakım yatışı 100 bin kişi başına yıllık toplam (duyarlılık); eksik ülke–yıl birincilden çıkar, sayısı raporlanır; GLASS için DSÖ 2020 ve 2021 tahminleri, 100 bin kişi başına.
- **L6** Metaveride en yeni rapor esas; örtüşen yıllardaki farklar ve Ek 1 E1.4 ile çelişkiler ayrı tabloda.

### 8.1 · Uygulama netleştirmeleri (09.12.2026, kullanıcı onayıyla)
Dosya yapılarının denetiminde ortaya çıkan somut noktalar için kullanıcı önerileri kabul etti:
- **L4 (Cassini ve ark. 2019 · ek dosya ve vaka-ağırlıklı ortalama — Seçenek A):** Ana makale (`PMC6300481`) yalnız genel %63,5 payını veriyor; patojen–ilaç kombinasyonu bazında sağlık hizmetiyle ilişkili enfeksiyon (HAI) payları ek dosyada (`data/external/cassini/mmc1.pdf`, basılı s. 216 / PDF s. 217; SHA-256 `8922b042…1b4a6`) yer alıyor. Ek dosya 26 ATLAS grubunun 21'ini doğrudan sınıflıyor (18 hastane, 3 toplum). Doğrudan yer almayan 5 gruptan *K. pneumoniae* (2 grup: aminoglikozit, florokinolon) her iki ortalamada da ≥ %50 (`hastane_kaynakli`: ağırlıksız %89,3, vaka-ağırlıklı %76,1). Kararın sonucu değiştirdiği tek yer ***E. coli* (3 grup: aminoglikozit, aminopenisilin, florokinolon)**; kullanıcı **Seçenek A (vaka-ağırlıklı ortalama: %44,8 → `toplum_agirlikli`; toplam 20 hastane / 6 toplum)** kararını seçti. Şeffaflık için `03_hastane_baglantisi_sinifi.csv` dosyasında `sinif_vaka_agirlikli` (birincil), `sinif_agirliksiz` ve `sinif_yalniz_dogrudan` sütunlarının üçü de tutulur.

  **Seçenek A'nın dört istatistiksel ve deney tasarımı gerekçesi (veriye bakmadan, yalnız 2015 Cassini vaka sayılarıyla):**
  1. **Toplam olasılık yasası:** *"Avrupa'da rastgele bir dirençli E. coli enfeksiyonunun hastane kaynaklı olma olasılığı nedir?"* sorusunun cevabı koşullu olasılıkların büyüklük ağırlıklı toplamıdır: $P(\text{HAI} \mid \text{E. coli}) = \sum_k P(\text{HAI} \mid k)\, P(k \mid \text{E. coli})$. Cassini Tablo 1'de *E. coli* olgularının **%96,8'i** 3GCREC'tir (297.416 olgu; %43 HAI, EARS-Net + PPS ile hesaplanmış); CREC (2.619 olgu, %0,9) ve ColREC (7.156 olgu, %2,3) ise birlikte yalnız **%3,2**'dir ve %100 HAI varsayımına dayanır. Ağırlıksız düz ortalama `(43 + 100 + 100) / 3 = %81,0` bularak %3,2'lik iki nadir son-basamak satıra toplam ağırlığın %66,7'sini verir (toplama hatası). Vaka-ağırlıklı ortalama gerçek koşullu olasılığı verir: `(%43 × 297.416 + %100 × 2.619 + %100 × 7.156) / 307.191 = %44,8`.
  2. **Yanlış sınıflama yanlılığı (*attenuation bias*):** H2'nin ikincil `Patojen sınıfı × dönem` farkların farkı ($\text{DiD} = \Delta_{\text{hastane}} - \Delta_{\text{toplum}}$) testinde gerçekte toplum ağırlıklı olan 3 temel *E. coli* grubunu "hastane kaynaklı" sınıfına atmak (Seçenek B) hastane grubunu sulandırır ve gerçek etkiyi sıfıra doğru büzer.
  3. **Kontrol grubunun dengesi, gücü ve tek türe bağımlılık riski:** İki grup farkının standart hatası $\text{SE} \propto \sqrt{1/n_{\text{hastane}} + 1/n_{\text{toplum}}}$ biçiminde küçük grup tarafından sınırlanır. Seçenek B (23 vs 3) veya C'de (18 vs 3) kontrol grubunda yalnız 3 grup kalır ve bunların 3'te 2'si COVID önlemleriyle izolat sayısı (N) sert düşen *S. pneumoniae* olur (Rehber 02, s. 15). Seçenek A'da (20 vs 6) kontrol grubu iki katına çıkar ve iki patojene (4 *E. coli* + 2 *S. pneumoniae*) yayılır.
  4. **Körlük ve şeffaf sınırlılık şerhi:** Karar 2020–2025 ATLAS direnç verisine hiç bakmadan verildi. Seçenek A'nın taşıdığı açık varsayım, Cassini'de doğrudan ölçülmeyen bu 3 *E. coli* grubuna *E. coli*'nin genel vaka-ağırlıklı payının (%44,8) vekil (*proxy*) olarak taşınmasıdır; bu varsayım ön kayıtta sınırlılık olarak yazılır ve yalnız doğrudan eşleşen 21 grupluk `sinif_yalniz_dogrudan` sütunu duyarlılık kontrolü için saklanır.
- **L5 (DSÖ GLASS ölçeği):** İndirilen C4 (`WHO_COVID_Excess_Deaths_EstimatesByCountry.xlsx`) nüfus ya da "100 bin kişi başına" sütunu içermiyor; ham fazla ölüm (`excess.mean`) ve aylık beklenen ölüm (`expected.mean`) içeriyor. Ek nüfus dosyası indirilmeden C4'teki `Deaths by year and month` sayfasından yıllık **DSÖ P-skoru (%)** = `100 × toplam excess.mean / toplam expected.mean` (2020 ve 2021 ayrı) birincil gösterge olarak hesaplanacak (Eurostat `demo_mexrt` ile aynı göreli yüzde ölçeği); ham `excess.mean` ve `expected.mean` sütunları da tabloda tutulacak.
- **L2 (EUCAST v9.0 / v10.0 notu):** EUCAST `v_10.0` (2020) `Changes` sayfası yeni `I` tanımına bağlı `S ≤ 0,001 mg/L` kırılma noktalarının bir kısmının v9.0'da, büyük kısmının v10.0'da yürürlüğe girdiğini bildiriyor. `06a` betiği v5.0–v15.0 tüm sürümleri çıkaracak; L2A kuralı şimdilik korunur, bu ayrım Paket 4'te (H1 karar kuralı) listeyle birlikte değerlendirilir.

### 8.2 · L1 kural netleştirmeleri (09.12.2026, `notlar/19` kararları, kullanıcı: "Hepsi önerinle")
- **L1 · doz tablosu (Karar 1A):** "Doz notu" ifadesi kırılma noktası tablosunun içindeki "yüksek doz" işaretlerini kapsar. EUCAST Changes sayfasının ayrı "Dosages" (doz tablosu) satırındaki değişiklikler sınıfı değiştirmez. Bunlar `doz_tablosu_degisti` işaretiyle ayrıca listelenir.
- **L1 · yalnız endikasyon (Karar 2A):** Genel kırılma noktası değişmeden yalnız yeni bir endikasyon satırı (menenjit, oral, "iv ve oral" ayrımı) eklenen ya da değişen grup-yıllar "kısmen etkilenen" sayılır. "Etkilenen" için genel bir MIC değişikliği ya da EARS-Net tanım değişikliği gerekir.
- **L5 · DSÖ P-skoru payı (Karar 3A):** Pay, DSÖ'nün yayımladığı aşırı ölüm tahmini (`excess.mean*`); payda beklenen ölüm (`expected.mean`), 12 ayın toplamı.
