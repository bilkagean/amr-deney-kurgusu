# Modelden önceki bütün kararlar ve onaylar (tek belge)

*10.12.2026 · Karar belgesi. Hiçbir hesap yapılmadı.*

Bu belge, temel modele (7. adım) geçmeden önce senden beklenen her şeyi tek yerde topluyor:
- **15 karar**, dört konuda:
  - A. iki yanıtın uygulanışı;
  - B. güç;
  - C. çoklu test ve raporlama;
  - D. olay eşikleri.
- **5 onay**, yapılacak işler için (Bölüm E).

Bu belgeden sonra senden başka bir karar beklenmez. İstisnalar şunlar:
- bir şey ters giderse (bir kontrol uyuşmazlık bulursa, model yakınsamazsa) durulur ve sorulur;
- kurallardan birini kendin değiştirmek istersen (ön kayıt Bölüm 15).

**Nasıl yanıtlanır?** Üç yoldan biri:
1. Bana "**hepsi önerimle**" yaz.
2. Ya da yalnız farklı seçtiklerini yaz, ör. "A3 B, D1 B, gerisi önerimle".
3. Ya da kutuları işaretle (`[ ]` yerine `[x]`).

---

## Özet

| # | Konu | Önerim | Bir cümleyle |
|---|---|---|---|
| A1 | Holm ailesi | A | 5 birincil test tek ailede düzeltilir |
| A2 | İki yanıt birlikte nasıl okunur | A | Biri yeterli; dört sonucun cümlesi önceden yazılı |
| A3 | Logit için etki büyüklükleri | A | Her grubun kendi doğal oynamasının 0,5 ve 1 katı |
| A4 | Logit modelinin biçimi | A | z² modeliyle aynı tasarım, izolat sayısına göre ağırlıklı |
| A5 | Logit ön trend sınırı | A | Logitin küçük etkisi |
| A6 | Çoklu evren | A | Her yanıtın kendi evreni |
| B1 | Güç hangi etkiye karşı | A | Orta etki |
| B2 | Güç düzeyi | A | %80 |
| B3 | Hangi yanıtlar güç şartını sağlamalı | B | Her hipotezde en az biri |
| B4 | H3'ün gücü | A | Ölçülmez; yalnız yanlış alarm |
| C1 | H_A'nın "kapı" rolü | A | Korunur |
| C2 | "Sağlam" eşikleri | A | %90 aynı yön, %50 anlamlı |
| C3 | İkincil ve keşifsel düzeltmeler | A | BH ve BY, olduğu gibi |
| D1 | Olay eşikleri | A | 1,5 / 20 puan / 1 basamak, olduğu gibi |
| D2 | Temsiliyetteki yarım basamak | A | Olay sayılmaz |

| # | Onay | Önerim |
|---|---|---|
| E1 | Liste 1'in `AMR` paketiyle çapraz kontrolü | Çalıştır |
| E2 | `D4a`'dan logit oynama özeti (A3 = A ise) | Çalıştır |
| E3 | Kilit | Ver |
| E4 | Bulut kurulum kontrolü (ilk makine açılışı) | Ver |
| E5 | Temel modelin çalıştırılma biçimi | B |

---

## A. İki yanıtın uygulanışı

*Arka plan: H1 ve H2'de z² ve logit düzey birlikte birincil (kararın "c"). Bu altı nokta, bunun nasıl uygulanacağı. Ayrıntılı gerekçeler `notlar/28`'de.*

### A1 · Holm ailesi

**Basitçe.** Birincil test sayısı 3'ten 5'e çıktı: H1-z², H1-logit, H2-z², H2-logit, H3. Her test %5 yanlış pozitif riski taşır; beş test birlikte yapılınca "en az biri şansla anlamlı" olasılığı yaklaşık %23'e çıkar. Holm bunu yeniden %5'e indirir. Bedeli, her testin biraz daha zor anlamlı çıkması.

| | Ne | Sonucu |
|---|---|---|
| **A** | 5 test tek ailede Holm | En şeffaf. "Çalışma şunu buldu" diye toplu bir cümle %5 güvenceyle kurulabilir. En katı eşik 0,05 / 5 = 0,01 |
| B | Önce her hipotezin iki yanıtı kendi içinde, sonra üç hipotez arasında Holm | Sonuç A'ya çok yakın; anlatması zor |
| C | Yanıt başına ayrı aile (z² ailesi, logit ailesi) | Daha çok güç. Bedeli: toplu bir sonuç cümlesi kurulamaz; her hipotez ayrı yorumlanır. Literatürde savunulan bir görüş (Rubin 2021), ama ihtiyatlı değil |

Önerim: **A**
- [ ] A · [ ] B · [ ] C

### A2 · İki yanıtın birlikte okunması

**Basitçe.** H1'de iki yanıt farklı sonuç verebilir. Hangi sonucun rapora nasıl yazılacağı şimdiden belirlenmezse, sonucu gördükten sonra yorum seçilmiş olur.

| | Ne | Sonucu |
|---|---|---|
| **A** | İki yanıttan **biri** karar kuralını sağlarsa hipotez desteklenir; hangisiyle desteklendiği söylenir. Dört desenin cümlesi aşağıda | Mekanizma ayrışır: basamak mı, öngörülemezlik mi |
| B | **İkisi birden** gerekir | Çok katı. Kalıcı bir basamak z²'de kısa süre göründüğü için gerçek bir etki kaçabilir |

| z² | Logit | Rapordaki cümle (H1) |
|---|---|---|
| ✓ | ✓ | Kural değişikliği hem raporlanan direnç düzeyini kaydırdı hem öngörülebilirliği bozdu |
| ✗ | ✓ | Düzey kalıcı bir basamakla kaydı; model bu basamağa alıştı |
| ✓ | ✗ | Öngörülebilirlik bozuldu, ama düzey belirli bir yönde kaymadı |
| ✗ | ✗ | Etki gösterilemedi; eşdeğerlik sınırı aşılamıyorsa "sonuç belirsiz" |

H2 için aynı tablo, "kural değişikliği" yerine "COVID yükü" ile.

Önerim: **A**
- [ ] A · [ ] B

### A3 · Logit için etki büyüklükleri (benzetim)

**Basitçe.** Benzetim "küçük" ve "orta" bir etkiyi yapay veriye koyup testin bulup bulmadığına bakıyor. z² için bunlar 0,17 ve 0,42. Logit için de iki değer gerekiyor.

| | Ne | Sonucu |
|---|---|---|
| **A** | Her grubun keşif eğitim dönemindeki yıllık logit oynamasının (SS) **0,5 katı = küçük, 1 katı = orta** | Sakin bir seride küçük bir kayma, oynak bir seride büyük bir kayma "orta" sayılır; adil. Yalnız keşif eğitim döneminden. Sayısal karşılığı E2 ile çıkar |
| B | Bütün gruplarda sabit: küçük OR 1,2, orta OR 1,5 | Kolay anlaşılır; ama grupların doğal oynamasını hesaba katmaz |
| C | Literatüre dayalı (Hombach ve ark. 2012'deki kaymalar) | Başka bir geçişin sayıları; seçici olma riski |

Önerim: **A**
- [ ] A · [ ] B · [ ] C

### A4 · Logit modelinin biçimi

**Basitçe.** Logit düzey modeli z² modeliyle aynı tasarımı mı kullansın, başka bir tasarım mı?

| | Ne | Sonucu |
|---|---|---|
| **A** | **Aynı tasarım** (H1: Sun–Abraham, ülke × yıl sabit etkileri, hastane × 2020–21, log N; H2: yoğunluk modeli). Yalnız yanıt değişir. Her hücre izolat sayısına bağlı kesinliğiyle ağırlıklanır. R'si çoğu yıl 0 olan dört gösterge birincilden çıkar (mevcut kural). Öteki şartlar (ön trend, plasebo, dengeli panel, kompozisyon, H2'de geri dönüş) aynen geçerli | İki yanıtın farkı gerçekten yanıttan gelir. Rehber 02, Yol C'nin tanımı |
| B | Binom GLMM | R = 0 sorunu yok; ama iki yanıtın tasarımları farklılaşır |

Önerim: **A**
- [ ] A · [ ] B

### A5 · Logit için ön trend sınırı

**Basitçe.** H1, değişiklikten önceki yıllarda etkilenen ve kontrol gruplarının zaten farklı gitmediğini göstermeyi şart koşuyor. z² için sınır ±0,17 (z²'nin küçük etkisi). Logit için de bir sınır gerekiyor.

| | Ne | Sonucu |
|---|---|---|
| **A** | Logitin küçük etkisi (A3'te seçilen) | z²'deki mantığın aynısı |
| B | Sabit ±0,1 logit (yaklaşık OR 1,1) | Basit; grupların oynamasından bağımsız |

Önerim: **A**
- [ ] A · [ ] B

### A6 · Çoklu evren

**Basitçe.** Çoklu evrende H1 ve H2'nin bir "yanıt" çatalı vardı. İki yanıt da birincil olunca bu artık bir çatal değil, iki ayrı analiz.

| | Ne | Sonucu |
|---|---|---|
| **A** | Her yanıtın kendi evreni ve kendi "sağlam" etiketi. Makalenin yöntemi z² evrenine girer | Toplam yine 179. H1-z² 27, H1-logit 18, H2-z² 12, H2-logit 12 birleşim |
| B | Tek evren, çatal olarak kalır | "z²'de sağlam, logitte değil" durumu görünmez |

Önerim: **A**
- [ ] A · [ ] B

---

## B. Güç (Tartışma 2)

**Arka plan.** Güç: gerçek bir etki varsa testin onu bulma olasılığı. Benzetim gücü ölçecek. Güç yetmezse yedek kural devreye girer: önce eğitim 2000'den başlar; yine yetmezse ülke bölmesi bırakılır ve sonuçlar keşifsel olur (Bölüm 4.3).

### B1 · Güç hangi etkiye karşı aranır?

| | Ne | Sonucu |
|---|---|---|
| **A** | **Orta** etki (z²: kapsama %90; logit: oynamanın 1 katı) | Gerçekçi. Küçük etkinin gücü de raporlanır, ama kural ona bağlı değil |
| B | **Küçük** etki (z²: kapsama %93) | 15 ülkeyle büyük olasılıkla yetmez; yedek kurallar hemen devreye girer |

Önerim: **A**
- [ ] A · [ ] B

### B2 · Güç düzeyi

| | Ne | Sonucu |
|---|---|---|
| **A** | **%80** | En yaygın gelenek (Cohen 1988) |
| B | %90 | Daha güvenli; ama yedek kurala düşme olasılığı artar |

Önerim: **A**
- [ ] A · [ ] B

### B3 · Hangi yanıtlar güç şartını sağlamalı?

| | Ne | Sonucu |
|---|---|---|
| A | Dört yanıtın dördü de (H1 ve H2 × z² ve logit) | En katı |
| **B** | **Her hipotezde en az biri** (H1'in iki yanıtından biri, H2'nin iki yanıtından biri). Dördünün gücü de raporlanır | A2 ile tutarlı: hipotez iki yanıttan biriyle desteklenebildiğine göre, en az birinin yeterli güçte olması gerekir |

α: A1'in en katı basamağı (A1 = A ise 0,05 / 5 = 0,01, tek yönlü).

Önerim: **B**
- [ ] A · [ ] B

### B4 · H3'ün gücü

**Basitçe.** Benzetim bugün H3 için yalnız yanlış alarmı ölçüyor: ayrışma yokken kural kaç seriyi yanlışlıkla işaretliyor. Gerçek bir ayrışmayı bulma gücü ölçülmüyor.

| | Ne | Sonucu |
|---|---|---|
| **A** | Bugünkü gibi: yalnız yanlış alarm | Benzetim 96 hücrede kalır |
| B | Benzetime "ayrışma var" faktörü eklenir; H3'ün gücü raporlanır (karar kuralı değil) | Benzetim 192 hücreye çıkar; bulutta hesap kabaca iki katına çıkar |

Önerim: **A**. H3'ün sonucu "anlamsız" çıkarsa raporda güç bilinmediği yazılır.
- [ ] A · [ ] B

---

## C. Çoklu test ve raporlama (Tartışma 3)

*Holm ailesinin yapısı A1'de. Burada kalan üç nokta var.*

### C1 · H_A'nın "kapı" rolü

**Basitçe.** Bugün H1 ve H2 "modeli bozdu" diye yalnız H_A (bozulma) reddedilirse yorumlanabiliyor. Testleri her durumda çalışır ve raporlanır.

| | Ne | Sonucu |
|---|---|---|
| **A** | **Korunur** | Mantıklı sıra: model bozulmadıysa "bozdu" denemez. Bu durumda H1 ve H2 "düzey etkisi" olarak yorumlanır; logit yanıtı bunu zaten doğrudan yapıyor |
| B | Kaldırılır | H1 ve H2'nin z² sonuçları H_A'dan bağımsız yorumlanır. Bedeli: model genel olarak bozulmamışken "bozdu" demek çelişkili olur |

Önerim: **A**
- [ ] A · [ ] B

### C2 · "Sağlam" eşikleri (çoklu evren)

**Basitçe.** Bir hipotez, geçerli birleşimlerin en az %90'ında aynı yönde ve en az %50'sinde anlamlıysa "sağlam" sayılıyor (Paket 5, 5.4A). Literatürde standart bir eşik yok.

| | Ne | Sonucu |
|---|---|---|
| **A** | **%90 / %50** | Kararlaştırılmış hâli |
| B | %95 / %50 | Daha katı |
| C | Eşik yerine spesifikasyon eğrisi için ayrı bir çıkarım testi (Simonsohn ve ark. 2020) | Daha "resmî", ama permütasyon gerektirir; hesap yükü artar |

Önerim: **A**
- [ ] A · [ ] B · [ ] C

### C3 · İkincil ve keşifsel düzeltmeler

**Basitçe.** İkincil analizler (kohort etkileri, olay etkisi…) Benjamini–Hochberg ile, keşifsel analizler (yüzlerce tek tek seri) Benjamini–Yekutieli ile düzeltiliyor. İkisi de "yanlış keşiflerin oranını" denetler; BY, testler bağımlıyken de geçerlidir.

| | Ne | Sonucu |
|---|---|---|
| **A** | **Olduğu gibi** | Rehber 02, s. 21'in tablosu |
| B | İkincilde de Holm | Çok katı; ikincil analizler karar vermediği için gerekmez |

Önerim: **A**
- [ ] A · [ ] B

---

## D. Olay eşikleri (Tartışma 4)

**Arka plan.** Olay listesi, ölçenlerin ya da ölçülenlerin değiştiği ülke–yılları işaretliyor: laboratuvar sayısı, nüfus kapsamı, ağ, temsiliyet, kan kültürü. Bunlar H_D'de "olaylı ülke–yıllar dışarıda" analizine ve H3'ün "kompozisyon adayı" sınıfına giriyor. Eşikler yalnız metaveriye bakıyor, direnç sonuçlarına değil. Bu yüzden doğrulama verisi açılmadan önce değiştirilmeleri hiçbir şey kaybettirmez.

### D1 · Eşikler

| | Ne | Sonucu |
|---|---|---|
| **A** | **Olduğu gibi:** laboratuvar sayısı ve kan kültürü oranı ≥ 1,5 ya da ≤ 1/1,5 (en az %50 artış ya da %33 azalış); kapsamda ≥ 20 puan; temsiliyette ≥ 1 basamak | 216 olay hesaplandı (Ek C). Rehberin örnek olaylarının hepsini yakalıyor |
| B | Önce metaverinin yıllık değişim dağılımına bakılır (betimsel; ayrı onayla), sonra eşik yeniden konuşulur | Daha bilinçli bir eşik. Bedeli: bir tur daha |
| C | Çoklu evrende iki eşik (1,5 ve 2) ayrı düzey olur | Kararı veriye bırakır; birleşim sayısı artar |

Önerim: **A**. İstersen B'yi kilitten sonra, açılmadan önce yapabiliriz; kurallar her zaman değiştirilebilir.
- [ ] A · [ ] B · [ ] C

### D2 · Temsiliyette yarım basamak

**Basitçe.** "Medium → Medium/High" gibi yarım basamaklık değişimler bugün olay sayılmıyor.

| | Ne | Sonucu |
|---|---|---|
| **A** | **Sayılmaz** (en az 1 basamak) | Kararlaştırılmış hâli (E1) |
| B | Sayılır (≥ 0,5 basamak) | Daha çok olay; temsiliyet notu yarım basamak oynadığında gerçek bir karışım değişimi olmayabilir |

Önerim: **A**
- [ ] A · [ ] B

---

## E. Onaylar (yapılacak işler)

Kararlardan sonra işler şu sırayla yapılır. Her biri bir onay istiyor; hepsini burada verebilirsin.

### E1 · Liste 1'in `AMR` paketiyle çapraz kontrolü

**Ne yapılır?** H1'in "etkilenen", "kısmen etkilenen" ve "kontrol" grup listesi (Liste 1) EUCAST tablolarından elle türetildi ve iki kez denetlendi (`notlar/19`). Bu kontrol üçüncü, bağımsız bir denetim.
- **Araç:** `AMR` paketinin (sürüm 3.1.0, `renv.lock`'ta) EUCAST kırılma noktası verisi.
- **Ne yapar:** Her grubun ilaç–bakteri çiftleri için ardışık EUCAST sürümleri arasında MIC kırılma noktasının değişip değişmediği bulunur ve Liste 1'in sınıflamasıyla karşılaştırılır.
- **Hangi veriye dokunur:** Yalnız paketin içindeki EUCAST tablolarına ve Liste 1'e. Direnç verisine dokunmaz.
- **Çıktı:** `output/06f_amr_kontrol/` altında bir uyum tablosu ve uyuşmazlık listesi.
- **Uyuşmazlık çıkarsa:** Durulur ve sana gösterilir. Ön kayda göre EUCAST'ın kendi tablosu esastır.
- **Yöntem:** Betik `scripts/06f_amr_liste1_kontrol.R` olarak yazılır ve commit edilir; okuyabilirsin.

- [ ] Çalıştır · [ ] Önce betiği göster, sonra sor · [ ] Yapma

### E2 · `D4a`'dan logit oynama özeti (yalnız A3 = A ise)

**Ne yapılır?** 4. adımda keşif grubunda (2005–2016) hesaplanmış `D4a` tablosundan, her grubun yıllık logit değişiminin SS'si alınır. Logitin küçük ve orta etkisi (0,5 ve 1 × SS) ve odds oranı karşılıkları bir tabloya yazılır.
- **Hangi veriye dokunur:** Yalnız zaten var olan bir betimsel tabloya. Yeni bir veri görülmez.
- **Çıktı:** Ön kaydın Bölüm 11'ine bir tablo.

- [ ] Çalıştır · [ ] Yapma

### E3 · Kilit

**Ne yapılır?** E1 uyuşmazlıksız biterse (ya da uyuşmazlıklar seninle çözülürse):
1. Ön kayıt 0.9 son hâline getirilir: bu belgedeki kararlar, Ek B'nin karar izleme tablosu ve Ek A'nın SHA-256'ları.
2. `on_kayit.md`'nin SHA-256'sı alınır.
3. Git etiketi konur.
4. Dosya **bir kez** `00-onkayit/on_kayit.md` olarak kopyalanır. Bu, CLAUDE.md'ye tek seferlik istisnadır (Karar 4A) ve `output/sapmalar.md`'ye yazılır.

Kilitten sonra her değişiklik Bölüm 15'teki usulle yapılır.

- [ ] İzin veriyorum · [ ] Kilitten önce son metni bana göster

### E4 · Bulut kurulum kontrolü (ilk makine açılışı)

**Ne yapılır?** Google Cloud `teori1453` projesinde bir makine açılır. R, CmdStan 2.40.0 ve `renv.lock`'taki paketler kurulur, sürümleri doğrulanır, makine kapatılır.
- **Veri gönderilmez.**
- **Bir not:** bu bilgisayardaki `gcloud`'un varsayılan projesi farklı bir proje. Komutlar her seferinde açıkça `teori1453` projesini hedefler; varsayılan ayar değiştirilmez.
- **Makine tipi:** sana bildirilir ve rapora yazılır.

- [ ] İzin veriyorum · [ ] Önce makine tipini ve tahmini maliyeti göster

### E5 · Temel modelin çalıştırılma biçimi (7. adım)

**Ne yapılır?** Ön kayıt Bölüm 5 ve 14'e göre:
1. önsel öngörü kontrolü;
2. Stan uyumu (keşif grubu, 2005–2014; buluta yalnız bu veri gider);
3. yakınsama kuralı;
4. "iyi model" kuralı (2015–2016);
5. önsel duyarlılığı.

Betikler: `07_temel_model.R`, `07b_iyi_model.R`.

| | Ne | Sonucu |
|---|---|---|
| A | Betikleri yazınca önce sana gösteririm; ayrı onayınla çalıştırırım (makine açılışı dahil) | Bir tur daha |
| **B** | Betikler ön kayda birebir uygunsa sana göstererek (commit) doğrudan çalıştırırım; makine açılışları bu onaya dahil. **Durma koşulları:** yakınsama sağlanmazsa, "iyi model" kuralı geçilemezse, betik bir hata verirse ya da ön kayıttan herhangi bir ayrılış gerekirse durulur ve sorulur | En hızlı; güvenlik durma koşullarıyla |

Önerim: **B**. Senin "tek seferde" isteğine uyuyor. Ön kayıt adımı zaten ayrıntılı açıklıyor; bir şey beklenmedik giderse yine sana dönülür.
- [ ] A · [ ] B

---

## Sonrası

Bu belgeye yanıt verdiğinde sırayla şunlar yapılır:
1. Kararlar ön kayda işlenir (0.9).
2. E1 (AMR kontrolü) ve E2 (`D4a` özeti) yapılır.
3. Kilit konur (E3).
4. Bulut kurulum kontrolü yapılır (E4).
5. Temel model çalıştırılır (E5).

Her adımın sonucu sana raporlanır ve git'e kaydedilir. Bundan sonraki onay noktası benzetim (8. adım) olur.

---

## Verilen kararlar (10.12.2026)

Kullanıcı: "Önerilerin okey, kilidi at. Bulut kurulumuna sıra gelince bana haber ver."

- **Kararlar:** A1 A, A2 A, A3 A, A4 A, A5 A, A6 A, B1 A, B2 A, B3 B, B4 A, C1 A, C2 A, C3 A, D1 A, D2 A (hepsi öneriyle).
- **Onaylar:**
  - E1 (AMR kontrolü): çalıştır.
  - E2 (`D4a` özeti): çalıştır.
  - E3 (kilit): izin verildi.
  - E4 (bulut kurulumu): **sıra gelince kullanıcıya haber verilir; izin o zaman alınır.**
  - E5 (temel model): B; durma koşullarıyla. E4'ten sonra geçerli.
- `notlar/28` eşlemesi: Y-1 = A1 A, Y-2 = A2 A, Y-3 = A3 A, Y-4 = B3 B, Y-5 = A4 A, Y-6 = A5 A, Y-7 = A6 A.

---

## E1 ve E2'nin sonuçları (10.12.2026)

**E1 · Liste 1'in `AMR` kontrolü** (`scripts/06f_amr_liste1_kontrol.R`, tohum 20261213; `output/06f_amr_kontrol/`):
- 286 grup × yıl hücresinin 282'sinde MIC değişikliği yargısı aynı: 259'unda ikisi de değişiklik görmüyor, 23'ünde ikisi de görüyor. Liste 1'in gördüğü ama AMR'nin görmediği değişiklik yok.
- 4 hücrede yalnız AMR "değişti" diyor: *E. coli* ve *K. pneumoniae* 3. kuşak sefalosporin 2019; MRSA 2017 ve 2019. Dördü de AMR veri tabanında o yıllara ait satır bulunmamasından doğuyor:
  - seftriaksonun 2015–2018 satırı yok;
  - sefoksitin ve oksasilin yalnız 2017–2018'de var.

  "Satır yok → satır var" geçişi değişiklik gibi görünüyor. EUCAST tablolarında (`01c`) bu yıllarda değer değişmemiş: seftriakson her yıl S ≤ 1 / R > 2; MRSA taraması her yıl not ile tanımlı. Ön kaydın kuralına göre ("uyuşmazlıkta EUCAST tablosu esastır") **Liste 1 değişmedi.**
- **Sayısal karşılaştırma:** 280 satırın 239'u birebir aynı. 37'si yalnız yazım geleneği farkı: EUCAST'ın "S ≤ 0,001" değeri AMR'de 0,0001, 0,06 AMR'de 0,064. 4'ünde AMR'de satır yok. Gerçek değer farkı yok.

**E2 · Logit etki büyüklükleri** (`scripts/06g_logit_etki_buyuklugu.R`, tohum 20261214; `output/06g_logit_etki/`):
- Yıllık logit değişimi SS'si (keşif, 2005–2016, 27 gösterge): medyan 0,671 (çeyrekler 0,598–0,755).
- Küçük etki (0,5 × SS): medyan odds oranı 1,40. Orta etki (1 × SS): medyan odds oranı 1,96.
- **Dikkat:** SS ham ampirik logit değişiminden hesaplanıyor; az izolatlı ya da R'si 0'a yakın hücrelerin şans oynamasını da içeriyor. En büyük SS'ler *E. coli* karbapenem (1,59) ve *K. pneumoniae* karbapenem (1,26). Bu iki gösterge logit düzey birincilinden zaten çıkıyor (Bölüm 3.4). Logit düzey analizine giren müdahale gruplarında küçük etki 0,30–0,34 logit.
- **Ön trend sınırı (A5):** logit düzey için ±0,31. Bu, logit analizine giren dört müdahale grubunun küçük etkilerinin ortalaması; tek bir sayı gerektiği için ortalama alındı. Bu çalışmaya özgü bir kural; Bölüm 15'e göre değiştirilebilir.
