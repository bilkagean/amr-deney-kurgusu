# 02 · K1 (keşif–doğrulama ayrımı) için karar soruları (08.12.2026)

Durum: açık. Kullanıcının yanıtı bekleniyor. Hiçbir hesap yapılmadı.

## Rehberin dayanakları
- Rehber 02, K1: varsayılan **b + c**. b: ülkeler, kurgu kilitlenmeden önce sabit tohumla, büyüklük ve bölgeye göre tabakalanarak ikiye ayrılır; hipotez bir yarıda kurulur, öbür yarıda doğrulanır; birincil sonuç doğrulama yarısından raporlanır. c: GLASS'ın AB/AEA dışı ülkeleri ikinci tekrar.
- Yedek kural: benzetim 15 ülkeyle gücün yetmediğini gösterirse K1-a seçilir (bütün ülkeler, sonuç "keşifsel").
- R kılavuzu kural 4: doğrulama yarısının ülkelerine Aşama 3 ve benzetim bitmeden dokunulmaz.
- B18 adım 7 ve B27 adım 6: hipotezi bir veride bulup aynı veride sınamak (HARKing) geçersizdir.
- Rehber 02, "Dürüst körlük beyanı": ATLAS kısmen görüldü; görülen her bilgi ön kayıtta "görüldü" diye listelenir.

## Şu ana kadar görülmüş olanlar (Ek 1 kesitlerinden)
| Ülke | Ne görüldü | Kesit | Türü |
|---|---|---|---|
| NL, DE | P. aeruginosa pip-taz ve E. coli aminoglikozitlerde S/I/R geçişi (2019–2023) | K12, K13 | Sonuç değişkeni: H1'in 3. ayırt edici öngörüsü |
| IT | N, laboratuvar sayısı, kapsam büyümesi 2017–2018; 2019 E. coli üç kaynakta | K17, K21 | Kompozisyon / metaveri |
| EL, CY | Laboratuvar sayısı düşüşü 2019; E. coli FQ test edilen N | K18, K19 | Kompozisyon / metaveri |
| FR | SPARES geçişi 2020; 2023'te yalnız pnömokok | K19, K20 | Kompozisyon / metaveri |
| UK | 2016 laboratuvar sıçraması; 2020'den itibaren yok | K19 | Kompozisyon / metaveri |
| Hepsi | E1.4 metaverisi 2015–2025 | E1.4 | Metaveri (sonuç değil) |

Bu oturumda sonuç değişkenine (R/N, %R) hiç bakılmadı; yalnız dosya başlıkları okundu.

## Sorular

### S1 · Bölme ne zaman kilitlenir?
- **a. Şimdi, Aşama 1'den önce.** Tabakalama değişkeni dış veriden (nüfus) alınır. Aşama 1'in yapısal kontrolleri bütün ülkelerde, sonuç değişkenine dair her keşif yalnız keşif yarısında yapılır.
- **b. Aşama 1'in ilk adımından hemen sonra.** Yalnız tabakalama değişkeni (eğitim dönemi toplam N) ve ülke listesi hesaplanır, bölme kilitlenir, sonra Aşama 1 sürer. N paydadır, sonuç değişkeni değildir.
- **c. Bölme yok (K1-a).** Bütün ülkeler kullanılır, bütün sonuçlar "keşifsel" etiketlenir.
- Öneri: **b**.

### S2 · Bölmenin evreni hangi ülkeler?
Ülke listesi dosyadan doğrulanmalı (yalnız RegionCode listesi; onay gerekir). Rehber "30 AB/AEA ülkesi; UK 2020'den itibaren yok; LI 2022'de eklendi" diyor.
- UK: **a.** normal bölmeye girer / **b.** zorla keşif yarısına (2020 sonrası yok, H_A, H1, H2'nin test dönemine katkısı yok; K19 görüldü) / **c.** analiz dışı.
- LI: **a.** normal bölmeye girer / **b.** bölme dışı, yalnız betimsel (2022–2025; eğitim döneminde yok).
- Öneri: **UK-b, LI-b**.

### S3 · Tabakalama nasıl tanımlanır?
- Büyüklük: **i.** eğitim dönemi (2005–2014) toplam test edilen izolat N (bilgi miktarı, güç dengesi) / **ii.** nüfus (Eurostat; veriye hiç bakmadan) / **iii.** laboratuvar sayısı (2015 öncesi yok, kullanılamaz).
- Bölge: **i.** BM M49 alt bölgeleri (Kuzey, Batı, Güney, Doğu Avrupa) / **ii.** iki bölge (Kuzey-Batı / Güney-Doğu).
- Hücre: büyüklük medyanda ikiye; 2 × 2 = 4 tabaka, tabaka başına ~7 ülke. 4 bölge × 2 büyüklük = 8 tabakada hücre başına 3–4 ülke kalır.
- Tek sayılı tabakada fazla ülke: **i.** tohumla rastgele / **ii.** doğrulama yarısına (güç doğrulamada gerekir).
- Öneri: **N(i) + iki bölge(ii) + 4 tabaka + rastgele(i)**.

### S4 · Görülmüş ülkeler nereye gider?
- **a. Saf tabakalı rastgele.** Görülenler listelenir; doğrulama yarısına düşen görülmüş ülkeler için sonuç ayrıca onlar hariç de raporlanır.
- **b. NL ve DE zorla keşif yarısına**, diğerleri rastgele. Gerekçe: NL ve DE'de sonuç değişkeninin H1 izi görüldü; IT, EL, CY, FR, UK'de görülen ise metaveri (H_D kovaryatı), sonuç değil.
- **c. Görülen yedi ülkenin hepsi keşif yarısına.** Doğrulama yarısı tam kör olur ama tabaka dengesi bozulur; kompozisyon olaylı ülkeler doğrulamada hiç olmaz ve H_D orada sınanamaz.
- Öneri: **b**.

### S5 · Tohum ve işlem
- Tohum veriye bakmadan seçilir ve tek seferliktir: öneri `20261208`. R 4.5.1 varsayılan RNG (Mersenne-Twister, Inversion, Rejection).
- Algoritma, tohum, tabaka tanımları ve sonuç listesi `00-onkayit/k1_bolme.md` dosyasına yazılır; SHA-256 alınır, git'e kaydedilir. Ön kaydın geri kalanı sonra kilitlenir ama bu bölüm değiştirilmez.
- Çıktı: `data/derived/k1_bolme.csv` (ülke, tabaka, yarı).
- Bölme bir kez yapılır; tekrar çekilmez.

### S6 · Yedek kural
- Rehberdeki gibi: benzetim 15 ülkelik doğrulama yarısında gücün yetmediğini gösterirse K1-a'ya geçilir ve sonuç "keşifsel" etiketlenir.
- Güç eşiği (öneri ≥ 0,80) ve hangi etki büyüklüğüne karşı sınanacağı (eğitim döneminden) ön kayıtta yazılır. Şimdi yalnız bu kuralın kabulü soruluyor.

## Bölme kilitlendikten sonra
| | Keşif yarısı | Doğrulama yarısı |
|---|---|---|
| Aşama 1 yapısal kontroller, sözlük, bastırma, kapsam, N | Evet | Evet |
| Sonuç değişkeninin seyri, dönem varyansları, kırılma arama | Evet ("görüldü" listesine) | Hayır, Aşama 3 ve benzetimden sonra, yalnız ön kayıtlı testler |
| Aşama 3 model kurma | Evet | Hayır |
| Birincil sonuç | — | Evet |

GLASS AB/AEA dışı ülkeler bölmeye girmez; ayrı tekrar (c). GLASS'taki AB/AEA ülkeleri doğrulama kümesinden çıkarılır (Ek 1, E1.9).

## Kullanıcının ilk yanıtları (08.12.2026)
- S1: **b** — önce veriye bakılır ve standartlaştırılır (yapısal temizlik), sonra kilitlenir.
- Zaman ayrımı: **1 Ocak 2017 öncesi eğitim, sonrası test.** Rehberin K6-a'sıyla uyumlu (test 2017–2025); K6-a'da 2015–2016 eğitimin içinde doğrulama dilimidir. Eğitimin başlangıç yılı (2000 mi, rehberdeki 2005 mi) açık.
- S2: Kullanıcı soruyor: ülke yerine yalnız yıl bazında ayrım olmaz mı? → K1-a / Ek C, C1-D seçeneği. Açıklama yapıldı, karar bekleniyor.
- S3–S6: açıklama istendi; yalnız ülke bölmesi seçilirse geçerli.

## Karar: doğrulayıcı (confirmatory) araştırma (08.12.2026)
- Kullanıcı: sonuçlar keşifsel değil, gerçek hipotez testi olmalı.
- Sonuç: **K1 = B (yıl + ülke ayrımı, rehber varsayılanı b + c).** Yalnız yıl ayrımı (A) 2017 sonrası kısmen görüldüğü için tam körlük sağlamaz.
- Doğrulayıcı olan: H_A (ön koşul), H1, H2, H3 küresel testi — doğrulama yarısında, Holm. Rehber gereği ikincil sonuçlar (BH) ve tek tek ülke–seri ayrışmaları (BY) keşifsel kalır.
- Açık: eğitim başlangıcı, 2015–2016 doğrulama dilimi, S3, S4, S5, S6.

## Sıra değişikliği (08.12.2026)
- Kullanıcı: önce veri temizlenip kabaca bakılsın, K1 ayrıntıları (başlangıç yılı, tabakalama, görülmüş ülkeler, tohum, güç kuralı) sonra kararlaştırılsın.
- Rehberle uyumlu: K1 yalnız "kurgu kilitlenmeden önce" bölme ister; Karar özeti tablosu da ön kayıt kilitlenmeden önce doldurulur. Engel yok.
- Tek koşul: bölmeden önceki bakış yapısal kalır (sayımlar, paydalar, kapsam, eksik/bastırma, metaveri, kimlik kontrolleri). %R düzeyi, yıllara göre seyir, dönem varyansları, I payının zaman içindeki seyri bölmeden önce özetlenmez (ATLAS ve GLASS için).
- Yeni sıra: Aşama 1 yapısal temizlik (tüm veri) → K1 ayrıntıları ve bölme → keşif yarısında sonuç keşfi → ön kayıt kilidi → analiz.
