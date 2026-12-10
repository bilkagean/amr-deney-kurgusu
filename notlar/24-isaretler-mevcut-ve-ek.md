# İşaretler (flag'ler): şu anki planda olanlar ve eklenebilecekler

*Liste · 10.12.2026 · Hiçbir hesap yapılmadı. Olay listesi betiği (`scripts/06d_olay_listesi.R`) henüz çalıştırılmadı; bu yüzden metaveri kurallarından çıkacak olay sayıları belli değil.*

**İşaret ne demek?** Bir ülke–yılı, bir seriyi ya da bir grubu, analizde özel bir yere koymak için önceden konan etiket. Üç tür işaret var:

1. **Olay işaretleri:** ölçümün kendisinin değiştiği yerler (laboratuvar ağı, standart, kapsam). Kompozisyon kontrolünde (H_D) ve H3'te kullanılır.
2. **Veri ve grup işaretleri:** bir serinin ya da grubun hangi analize gireceğini belirleyen etiketler.
3. **Eklenebilecek işaretler:** elimizde verisi olan ama şu an kullanılmayanlar.

Hepsi metaveri ya da belge bilgisidir; hiçbiri direnç verisinden türetilmez.

---

## 1. Şu anki plandaki olay işaretleri (ön kayıt Bölüm 10 ve Ek C)

| # | Olay türü | Kural | Kapsamı | Kaynak | Sayı | Durum |
|---|---|---|---|---|---|---|
| O1 | Sabit liste | Rehberin Ek 1 olay tablosu: UK 2016 ve 2020, İtalya 2018, Yunanistan 2019, Kıbrıs 2019, Fransa 2020 ve 2023, Almanya 2024. Ek olarak İsveç 2009 | Ülke–yıl, bütün seriler | Rehber 02 s. 18–19; `notlar/12` Karar 6A | 9 | Kararlaştırıldı |
| O2 | CLSI → EUCAST tanım olayı | EUCAST kullanan laboratuvar payı ≥ 5 puan arttı ya da %100'e ulaştı (aday A). 2019 bileşim olayları hariç | Ülke–yıl | `02_eucast_gecis_yillari.csv`; Paket 4, 4.12A | 18 | Kararlaştırıldı |
| O3 | 2019 bileşim olayı | 2019'da pay %100'e çıktı (EARS-Net yalnız EUCAST laboratuvarlarını kabul ediyor) | Ülke–yıl | Aynı; 4.13A | 10 (4'ü doğrulamada: DE, IE, PT, SI) | Kararlaştırıldı |
| O4 | Laboratuvar sayısı sıçraması | Bir patojenin laboratuvar sayısında önceki yıla göre oran ≥ 1,5 ya da ≤ 1/1,5, ya da 0 ile pozitif arasında geçiş | Ülke × patojen × yıl | `05_metaveri_ecdc.csv`; 4.14A | Betik çalışınca | Kararlaştırıldı |
| O5 | Nüfus kapsamı değişimi | Aynı ağda kapsamda ≥ 20 puan değişim | Ülke × ağ × yıl | Aynı; 4.14A | Betik çalışınca | Kararlaştırıldı |
| O6 | Ağ değişimi | Kapsamın raporlandığı ağlar önceki yıldan farklı (ör. Belçika 2018'de iki ağa ayrıldı) | Ülke–yıl | Aynı; 4.14A | Betik çalışınca | Kararlaştırıldı |
| O7 | ATLAS N sıçraması | Ülke × patojen toplam N'i önceki yıla göre iki katı ya da yarısı | Ülke × patojen × yıl | ATLAS; K12 yedeği; 4.14A | Kilitten sonra | 2005–2014 ve metaverisi bilinmeyen hücreler için. Doğrulama ülkelerinin N'ine dokunduğu için kilitten sonra hesaplanır |

**Okunuşu.** O1–O3 sayıları belli; O4–O6 betik çalışınca çıkacak; O7 kilitten sonra.

**Kullanıldığı yerler:**
- **H_D:** olay kuklası; "olaylı ülke–yıllar dışarıda" çatalı.
- **H3:** ayrışmanın başladığı yıl t için t − 1, t ya da t + 1'de bir olay varsa seri "kompozisyon adayı" olur.

---

## 2. Şu anki plandaki veri ve grup işaretleri

### 2.1 Standart değişikliği (Liste 1)

| # | İşaret | Ne yapar | Kaynak |
|---|---|---|---|
| S1 | Etkilenen / kısmen / etkilenmeyen (grup × yıl, 2015–2025) | H1'in müdahale, kısmen ve kontrol grupları | `01_standart_etkilenen_gruplar_yillik.csv`; L1, L2 |
| S2 | Sonradan değişen kontrol grupları: *P. aeruginosa* seftazidim (2020) ve florokinolon (2017, 2020, 2022); *S. pneumoniae* makrolid (2023); *E. faecalis* ve *E. faecium* aminopenisilin (2025) | H1 birincilinin dışında; ikincil olay analizinde kendi yıllarıyla | 4.2A |
| S3 | 2017 v7.0 florokinolon değişikliği (4 grup) | Kısmen etkilenen analizinde olay terimi; bozulma 2017'de görülürse ayrım kuralı | 4.4A |
| S4 | 2020 kohortu (aminoglikozit) | Ülke × yıl sabit etkileri ve hastane × COVID terimiyle | 4.3A |
| S5 | Doz tablosu işareti (`doz_tablosu_degisti`) | Analizde kullanılmaz; yalnız gösterilir | 1A (`notlar/19`); 4.15A |

### 2.2 Seriler ve gruplar

| # | İşaret | Ne yapar | Kaynak |
|---|---|---|---|
| G1 | *Acinetobacter* (3 grup; seriler en erken 2012) | Bozulma, H1 ve H3 birincilinde yok; temel modelde varyansları Gram-negatif ortalaması | 5. adım 4A; 4.1A; Ö-2A |
| G2 | R = 0 ağırlıklı dört gösterge (*E. coli* ve *K. pneumoniae* karbapenem, *E. faecalis* ve *E. faecium* vankomisin) | Logit düzey farkların farkı birincilinde yok; PIT z'si duyarlılık | 5. adım 5A; Ö-4A |
| G3 | Ek 1'de görülen seriler: NL ve DE'de *E. coli* aminoglikozit ve *P. aeruginosa* piperasilin-tazobaktam | H1 doğrulama testinde kullanılmaz | 3. adım (`notlar/10`) |
| G4 | Birleşik Krallık | Birincil testlere girmez; kilitten sonra keşif işlerinde yalnız 2017–2019 | 1.2A |
| G5 | Lihtenştayn | Bütün analizlerin dışında | 3. adım |
| G6 | *S. pneumoniae* penisilin (R + I) / N | İkincil gösterge; I payı H1 için ayrıca | 2.1A |

### 2.3 COVID ve hastane sınıfı

| # | İşaret | Ne yapar | Kaynak |
|---|---|---|---|
| C1 | Hastane / toplum sınıfı (20 / 6) | H2 ikincil testi; H1'in hastane × COVID terimi | Liste 3; L4A |
| C2 | Cassini kanıt türü (ölçüm / varsayım) | Duyarlılık: yalnız doğrudan eşleşen 21 grup ve ağırlıksız sınıf | 4.9A |
| C3 | Yoğun bakım verisinde kısmi yıl (< 40 hafta) ve Avusturya | "Bilinmiyor"; duyarlılık analizinden çıkar | 4.8A |
| C4 | COVID yükü bilinmeyen ülke–yıllar (Eurostat'ta UK; DSÖ'de HKG, PSE, XKX) | Doz-yanıt analizinden çıkar; sayısı raporlanır | L5A |

### 2.4 Veri kalitesi

| # | İşaret | Ne yapar | Kaynak |
|---|---|---|---|
| V1 | Metaveride "bilinmiyor" | Kovaryat eksik; yedek olarak ATLAS N'i | K12 |
| V2 | ECDC raporları arasındaki revizyonlar (63) ve Ek 1 çelişkileri (53) | En yeni rapor esas; ayrı tabloda gösterilir | L6A; `05b`, `05c` |
| V3 | Küçük hücreler (N < 30) | Modelde sayımlarıyla kalır; "iki yılda da N ≥ 30" çatalı | K2 |

---

## 3. Eklenebilecek işaretler (henüz karar verilmedi)

Hepsi elimizdeki metaveri ya da belge bilgisinden; hiçbiri direnç verisine bakmaz.

### Önerdiklerim

| # | Ek işaret | Kural önerisi | Kapsamı | Kaynak | Neden |
|---|---|---|---|---|---|
| E1 | **Temsiliyet kategorisi değişimi** | Coğrafi, hastane ya da izolat temsiliyetinde ("High / Medium / Low / Poor") önceki yıla göre en az bir basamak değişim | Ülke–yıl | `05_metaveri_ecdc.csv` (`temsiliyet_*`) | Temsiliyetin değişmesi raporlayan hastane karışımının değiştiğini gösterir; rehberin "kompozisyon" tanımına doğrudan girer |
| E2 | **Kan kültürü oranı sıçraması** | 1000 hasta-günü başına kan kültürü setinde önceki yıla göre oran ≥ 1,5 ya da ≤ 1/1,5 | Ülke–yıl | Aynı (`kan_kulturu_1000_hasta_gunu`) | Rehber bu değişkeni H_D'de "test yoğunluğu" kovaryatı sayıyor. Ani sıçrama, örneklenen hasta kümesinin değiştiğini gösterir |
| E3 | **Standart olayı (v10.0–v15.0)** | Liste 1'de bir grubun "etkilenen" olduğu her yıl (2020–2025) | Grup × yıl (bütün ülkeler) | `01_standart_etkilenen_gruplar_yillik.csv` | Kompozisyon değil, tanım olayı. H3'te ayrışma bu yıla denk gelirse "tanım adayı" sayılır. Bugün tanım adayı yalnız I payındaki sıçramayla belirleniyor |

### Önermediklerim

| # | Olası işaret | Neden önermiyorum |
|---|---|---|
| E4 | ECDC'nin sonradan düzelttiği değerler (63 revizyon) | Olay değil, belirsizlik. Zaten tabloda (V2). Olay kuklası yapmak kompozisyon kontrolünü bulanıklaştırır |
| E5 | Dış kalite değerlendirmesine katılım yüzdesi (EQA) | Laboratuvarların ölçüm kalitesini anlatır, raporlayan kümenin değişimini değil; ülke–yılların %78'inde %90 ya da üstü, medyan %95 (en düşük %50; `05_metaveri_ecdc.csv`) |
| E6 | ATLAS'ın "veri kalitesi" satırları (yaş ve cinsiyet tamlığı) | 4. adımda neredeyse hep %100; ayırt edici değil |
| E7 | Doz tablosu işaretini olay saymak | 4.15A'da kullanılmamasına karar verildi; 2019'da 26 grubun 18'inde var, ayırt edici değil |

---

## 4. İşaretlenen olaylarda değişimin gösterilmesi: olay etkisi analizi (önerilen ek)

**Şu an:** Olay kuklası yalnız bir kontrol. H1, H2 ve H3'ün "olaya rağmen sürüp sürmediğine" bakılıyor. "Olay yılında ölçülen dirençte değişim var mı" sorusu ayrı bir sonuç olarak raporlanmıyor.

**Öneri (ikincil analiz, ön kayda yazılır, kilitten sonra yapılır):**
- **Model:** Her olay türü için, olayın bir yıl öncesi (referans), olay yılı ve bir yıl sonrası için katsayılar.
- **Yanıtlar:** z² (beklenmedik değişim) ve logit düzey (direnç düzeyindeki kayma).
- **Karşılaştırma:**
  - Patojene özgü olaylarda (O4, O7), aynı ülke–yılda olay yaşamayan patojenler kontrol grubudur.
  - Ülke düzeyindeki olaylarda (O1–O3, O5, O6, E1, E2), aynı yıl olay yaşamayan ülkeler kontroldür.
  - Standart olaylarında (E3), aynı yıl değişmeyen gruplar kontroldür.
- **Çıkarım:** ülke kümeli CR2; olay türleri arasında Benjamini–Hochberg.
- **Çıktı:**
  - olay türü başına "olay yılında z² şu kadar arttı, %95 aralık" tablosu;
  - tek tek olaylar için o yılın z değerlerini gösteren betimsel liste (tek bir olayın gücü düşük olduğu için test yapılmaz).
- **Sınır:** Eş zamanlılık nedensellik değildir. Bir olay gerçek bir direnç değişimiyle aynı yıla denk gelmiş olabilir; karşılaştırma grupları bunu azaltır ama dışlamaz.

---

## 5. Karar formu

Her madde için iki kutudan birini işaretle (`[ ]` yerine `[x]` yaz) ya da bana yalnız madde numarası ve seçimi yaz, ör. "E1 ekle, E2 ekleme".

**Özet: önerilerim**

| Madde | Olay türü | Önerim |
|---|---|---|
| E1 | Temsiliyet kategorisi değişimi | **EKLE** |
| E2 | Kan kültürü oranı sıçraması | **EKLE** |
| E3 | Sonraki EUCAST sürümlerinin değişiklik yılları (H3 "tanım adayı" için) | **EKLE** |
| E4 | ECDC'nin sonradan düzelttiği değerler | **EKLEME** |
| E5 | Dış kalite değerlendirmesine katılım (EQA) | **EKLEME** |
| E6 | Yaş ve cinsiyet tamlığı | **EKLEME** |
| E7 | Doz tablosu işareti | **EKLEME** |
| Bölüm 4 | Olay etkisi analizi, ön kayda ikincil analiz olarak | **EKLE** |

---

### E1 · Temsiliyet kategorisi değişimi
Önerim: **EKLE**
- [x] Ekle
- [ ] Ekleme

### E2 · Kan kültürü oranı sıçraması
Önerim: **EKLE**
- [x] Ekle
- [ ] Ekleme

### E3 · Sonraki EUCAST sürümlerinin değişiklik yılları
Önerim: **EKLE**
- [x] Ekle
- [ ] Ekleme

### E4 · ECDC'nin sonradan düzelttiği değerler
Önerim: **EKLEME**
- [ ] Ekle
- [x] Ekleme

### E5 · Dış kalite değerlendirmesine katılım (EQA)
Önerim: **EKLEME**
- [ ] Ekle
- [x] Ekleme

### E6 · Yaş ve cinsiyet tamlığı
Önerim: **EKLEME**
- [ ] Ekle
- [x] Ekleme

### E7 · Doz tablosu işareti
Önerim: **EKLEME**
- [ ] Ekle
- [x] Ekleme

### Bölüm 4 · Olay etkisi analizi (ön kayda ikincil analiz olarak)
Önerim: **EKLE**
- [x] Ekle
- [ ] Ekleme

### O1–O7 · Zaten kararlaştırılmış olay türleri (Paket 4, 4.12A–4.14A)
Değişiklik istemiyorsan boş bırak.
- [ ] Değiştirmek istediğim var: …

Seçimlerinden sonra `scripts/06d_olay_listesi.R` güncellenir ve çalıştırmadan önce sana yeniden gösterilir. Ön kayıt taslağına (Bölüm 9, 10, 12 ve Ek C) işlenir.

---

## 6. Not: olay etkisi analizinin yöntemi (karar DEĞİL)

**Durum: karar bekliyor.** Kullanıcı sesli görüşmede yöntemin notlara yazılmasını istedi: "notlar kısmına ... istatistik değişim olup olmayacağını kontrol edeceğimizi de ekle. Yeri geldiğinde bunu da deneyelim". Bu bir karar değildir.

**Düzeltme (10.12.2026).** Bu bölüm önce "Verilen kararlar · eklenir" başlığıyla yazılmış ve analiz ön kayıt taslağına eklenmişti (commit `faaa0fb`). Kullanıcı karar vermediğini belirtti. Başlık düzeltildi ve taslak önceki hâline (0.3) döndürüldü. Ön kayda ancak kullanıcı Bölüm 5'teki formda karar verirse eklenir. E1–E7 de karar bekliyor.

### 6.1 Önerilen yöntem (karar verilirse ön kayda bu biçimde yazılır)

**Soru.** Olay listesindeki bir olayın yılında, ölçülen dirençte istatistiksel olarak bir değişim var mı? Olay türü olay türü sorulur.

**Adımlar:**
1. **Hangi seriler "olaylı":** her olay türü için olayın kapsamına göre (ülke–yıl, ülke × patojen × yıl ya da grup × yıl; Bölüm 1).
2. **Pencere:** olaydan bir yıl önce (t − 1, referans), olay yılı (t) ve bir yıl sonrası (t + 1).
3. **Yanıtlar:**
   - z²: temel modelin beklemediği değişim; "olay yılında tahmin hatası büyüdü mü?"
   - logit düzey: direnç düzeyindeki kayma; "olay yılında ölçülen direnç oranı sıçradı mı?"
4. **Karşılaştırma grubu:**
   - patojene özgü olaylarda, aynı ülke–yılda olay yaşamayan patojenlerin serileri ("o yıl ülkede genel bir şey oldu" açıklamasını ayırır);
   - ülke düzeyindeki olaylarda, aynı yıl olay yaşamayan ülkelerin aynı serileri;
   - standart olaylarında, aynı yıl değişmeyen gruplar.
5. **Model:** her olay türü için farkların farkı biçiminde bir olay çalışması. Seri ve yıl sabit etkileri; olay yılı (k = 0) ve sonrası (k = 1) için katsayı; referans k = −1. Ülke kümeli CR2 + Satterthwaite.
6. **Çoklu test:** olay türleri arasında Benjamini–Hochberg (ikincil aile).
7. **Çıktılar:**
   - olay türü başına "olay yılında z² şu kadar arttı / logit düzey şu kadar kaydı, %95 aralık" tablosu;
   - tek tek olaylar için o yılın z değerleri ve gözlenen değişim (betimsel; tek olayın gücü düşük olduğu için test yok).
8. **Yorum:**
   - Anlamlı bir katsayı "bu olay türünün yıllarında, karşılaştırma grubuna göre ölçümde değişim var; verilerle uyumlu" diye yazılır.
   - Eş zamanlılık nedensellik değildir; bu cümle her tabloda yer alır.
   - Anlamsız bir katsayı "değişim yok" değil, "gösterilemedi" diye yazılır.

**Hangi veriyle, ne zaman:** doğrulama grubu, 2015–2025 (z'nin gerçek ileri tahmin hatası olduğu yıllar). Kilitten sonra, hipotez testleriyle aynı aşamada. Keşif grubunda aynı analiz yalnız betimsel raporlanır.

---

## 7. Verilen kararlar (10.12.2026)

Kullanıcı: "tamam önerdiğin 3 taneyi de ekleyerek devam edelim".
- **E1, E2, E3: eklenir.** Temsiliyet kategorisi değişimi, kan kültürü oranı sıçraması, sonraki EUCAST sürümlerinin standart olayları.
- **E4–E7: eklenmez.** Kullanıcı yalnız önerilen üç olay türünü ekledi.
- **Bölüm 4 · olay etkisi analizi: karar bekliyor.** Bu mesajda anılmadı; ayrıca soruldu.
  - **Karar (10.12.2026, kullanıcı: "evet olay etkisini ekle, betiği çalıştır"): eklenir.** Ön kayıt taslağına Bölüm 6.1'deki biçimiyle ikincil analiz olarak yazıldı (Bölüm 10; BH ailesi). E3 standart olaylarına da uygulanır (karşılaştırma: aynı yıl değişmeyen gruplar).

**Uygulama kuralları** (betikte ve ön kayıtta böyle yazılır):
- **E1:** temsiliyet değerleri sıraya çevrilir: Poor = 1, Low = 2, Medium = 3, Medium/High = 3,5, High = 4 (yazım farkı "HIgh" High sayılır). Aynı ağda, ardışık iki yılda en az 1 basamak fark olay sayılır. Kapsamı ülke–yıl (ağa özgü satırlarda ülke × ağ × yıl). "Bilinmiyor" atlanır.
- **E2:** 1000 hasta-günü başına kan kültürü setinde ardışık iki yılın oranı ≥ 1,5 ya da ≤ 1/1,5. Kapsamı ülke–yıl.
- **E3:** Liste 1'de bir grubun "etkilenen" olduğu her yıl, 2020–2025 (v10.0–v15.0). Kapsamı grup × yıl, bütün ülkeler. Kompozisyon olayı değil, standart olayıdır: H_D'nin olay kuklasına ve "olaylı ülke–yıllar dışarıda" çatalına **girmez**. Yalnız H3'te kullanılır: ayrışmanın başladığı yıl t için t − 1, t ya da t + 1'de o grubun standart olayı varsa seri "tanım adayı" sayılır.

---

## 8. Olay listesinin hesaplanması (10.12.2026)

Kullanıcının onayıyla ("betiği çalıştır") `scripts/06d_olay_listesi.R` çalıştırıldı (tohum 20261212). Ham veri ve dış listelerin SHA-256'ları tuttu. Yalnız metaveri, EUCAST payları, Liste 1 ve ülke bölmesi okundu; direnç verisi açılmadı.

| Olay türü | Satır |
|---|---|
| Sabit liste | 9 |
| CLSI→EUCAST tanım olayı | 18 |
| 2019 bileşim olayı | 10 |
| Laboratuvar sayısı sıçraması | 132 (0 geçişi yok; en çok 2019 ve 2020'de, 25 ve 26) |
| Nüfus kapsamı değişimi | 8 |
| Ağ değişimi | 1 (Belçika 2018) |
| Temsiliyet değişimi (E1) | 28 |
| Kan kültürü sıçraması (E2) | 10 |
| **Toplam** | **216** (`06_olay_listesi.csv`) |
| Standart olayı (E3) | 14 grup × yıl (`06b_standart_olaylari.csv`; 2020'de 9) |

**Olaylı ülke–yıl:** doğrulama 38, keşif 55.

**İç tutarlılık denetimi.** Sabit listenin 2015 sonrasındaki 7 olayının 6'sı metaveri kurallarıyla bağımsız olarak da yakalandı:
- CYP 2019, GRC 2019, ITA 2018, GBR 2016: laboratuvar sayısı sıçraması;
- DEU 2024: laboratuvar sayısı ve temsiliyet;
- FRA 2020: laboratuvar sayısı, nüfus kapsamı ve kan kültürü;
- FRA 2023: nüfus kapsamı ve temsiliyet.

Yakalanmayan GBR 2020, Birleşik Krallık'ın panelden çıktığı yıl; ECDC metaverisinde o yıl yok. İsveç 2009 metaverinin kapsadığı yıllardan (2015 öncesi) önce.

**Dikkat çeken değer.** İspanya'da kan kültürü oranı 2022'de 165,4'ten 705,3'e çıkıyor (oran 4,26). Değer ECDC raporundan doğru okunmuş: metaveri bağımsız ikinci çıkarımla 5 000/5 000 tuttu (`notlar/19`). Raporlama biriminde bir değişiklik olabilir. Olay olarak listede; ayrıca not edildi.
