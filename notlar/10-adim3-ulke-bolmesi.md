# 3. adım: ülkelerin keşif ve doğrulama gruplarına ayrılması

*Karar belgesi · 09.12.2026 · Bu belgede hiçbir hesap yapılmadı.*

Bu belge 3. adımı baştan sona anlatır ve senden alınması gereken 8 kararı tek tek sorar. Önce kullanılan bütün kaynaklar ve terimler açıklanır (Bölüm 1–2). Sonra neden bölme yapıldığı (Bölüm 3), daha önce verilmiş kararlar (Bölüm 4), adımın nasıl işleyeceği (Bölüm 5) ve kararlar (Bölüm 6) gelir. En sonda doldurman için bir karar formu var (Bölüm 8).

---

## 1. Atıf yapılan belgeler

| Kısa ad | Dosya | Ne olduğu | Bu adımla ilgili kısmı |
|---|---|---|---|
| **Rehber 01** | `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` | İstatistikçinin hazırladığı genel istatistiksel çıkarım rehberi. Bölümleri "B" harfiyle anılır | Geriye dönük neden arama iş akışının 7. adımı: "Keşif ve doğrulamayı ayır: hipotezi bir veride bulup aynı veride 'kanıtlamak' geçersizdir; başka dönem, başka ülke veya ayrılmış alt örneklem kullan." Araştırma etiği bölümü bunu bilimsel suistimal sayar |
| **Rehber 02** | `rehberler/02-ANA-deney-kurgusu-rehberi.pdf` | Bu araştırmaya özel deney kurgusu rehberi. Çalışmayı Aşama 0–4'e böler ve 12 karar noktası tanımlar | Aşama 0 ("ön kayıt, körlük ve keşif–doğrulama ayrımı") ve onun 1. karar noktası: "Keşif ve doğrulama nasıl ayrılır?" |
| **R kılavuzu** | `rehberler/03-R-uygulama-kilavuzu.pdf` | Analizin R'da nasıl yürütüleceğine dair kurallar | 4. kural: "Doğrulama yarısının ülkelerine, model kurma aşaması ve benzetim bitmeden dokunma." |
| **Ek 1** | `rehberler/05-Ek1-veri-onbilgileri.pdf` | Ham dosyalardan seçilmiş örnek satırlar ("kesitler"). Hesap yok; yalnız satırlar gösterilmiş. Kesitler 1'den 23'e numaralanmış | Hangi ülkelerin verisinin daha önce görüldüğünü buradan biliyoruz (Bölüm 6.5). Hazırlık listesinde GLASS için: "AB/AEA ülkelerini işaretle; bunlar doğrulama kümesinden çıkarılır." |
| **CLAUDE.md** | proje kökü | Projenin çalışma kuralları (senin kuralların ve R kılavuzunun kuralları) | `00-onkayit/` klasörüne yazılmaz; doğrulama ülkelerine model ve benzetim bitmeden dokunulmaz; her şey git'e kaydedilir |
| **Kurgu belgesi** | `DENEY-KURGUSU.md` | Bütün kararları ve çalışma sırasını tutan tek belge | Bölüm 1 (çalışma sırası; bu adım 3 numara), Bölüm 5 (zaman ve ülke ayrımı), Bölüm 13 (daha önce görülenler) |
| **Not 02** | `notlar/02-K1-bolme-karar-sorulari.md` | 08.12.2026'da bu bölme için hazırlanan ilk soru listesi ve senin o günkü yanıtların | Bu belge onun yerine geçer; oradaki altı sorunun hepsi aşağıda açık adlarıyla yeniden soruldu |

**Uyarı (numaralar karışmasın).** Rehber 02'nin karar noktaları da, Ek 1'in kesitleri de "K" ile numaralanıyor; ikisi farklı şeyler. Bu belgede karışmaması için hiç "K" kısaltması kullanılmadı. Ek 1'deki örnekler "Ek 1, Kesit 12" diye, Rehber 02'nin karar noktaları adıyla anılıyor.

---

## 2. Terimler

| Terim | Anlamı |
|---|---|
| **ATLAS** | Avrupa Hastalık Önleme ve Kontrol Merkezi'nin (ECDC) yayımladığı veri. Avrupa'nın antimikrobiyal direnç izleme ağı EARS-Net'ten gelir. **Ana veri**. 31 ülke: 30 AB/AEA ülkesi ve Birleşik Krallık |
| **GLASS** | Dünya Sağlık Örgütü'nün küresel direnç verisi, 2018–2024. AB/AEA dışındaki ülkeleri ayrı bir **tekrar kümesi** olarak kullanılır. Bu bölmeye girmez |
| **AB/AEA** | Avrupa Birliği'nin 27 ülkesi ile Avrupa Ekonomik Alanı'ndaki İzlanda, Lihtenştayn ve Norveç |
| **Seri** | Bir ülkenin bir bakteri–ilaç grubundaki yıllar boyunca ölçümleri (ör. Almanya, *E. coli*, florokinolonlar, 2000–2025) |
| **N (payda)** | Bir hücrede test edilen izolat (bakteri örneği) sayısı. Sonuç değil, ölçümün büyüklüğüdür. Bu yüzden "yapısal bilgi" sayılır |
| **Sonuç değişkeni** | Direnç: dirençli izolat sayısı R ve oranı R/N. Hipotezler bunun üzerine kurulur. Görülmesi körlüğü bozar |
| **Yapısal bilgi** | Sonuç değişkeni dışındaki her şey: ülke ve yıl listeleri, N, seri uzunlukları, eksik yıllar. Görülmesi körlüğü bozmaz |
| **Eğitim dönemi / test dönemi** | 1 Ocak 2017 öncesi eğitim, 2017–2025 test dönemi. Modelin sabitleri eğitim döneminden kestirilir; hipotezler test döneminde sınanır. Eğitimin başlangıç yılı (2000 mi 2005 mi) henüz açık |
| **Keşif grubu** | Modeli kurmak, dağılımlara bakmak ve yöntem seçmek için kullanılan ülkeler. Direnç değerleri kilitten önce görülebilir |
| **Doğrulama grubu** | Birincil sonucun raporlandığı ülkeler. Direnç değerleri model kurulup benzetim bitene kadar hiç görülmez |
| **Hipotezler** | Bozulma hipotezi: 2017 sonrası tahmin modeli bozuldu mu? H1: ölçüm standardının değişmesi (EUCAST 2019) modeli bozdu. H2: COVID etkisi. H3: bazı ülkeler bazı bakterilerde ötekilerden ayrıştı. Kompozisyon kontrolü: laboratuvar ağı değişimleri sonuçları açıklıyor mu? |
| **Ön kayıt ve kilit** | Hipotezlerin, testlerin ve karar kurallarının veriye bakmadan yazılıp SHA-256 ile mühürlenmesi. Bu çalışmada 6. adım |
| **Tabakalama** | Ülkeleri önce benzer gruplara (tabaka) ayırıp her tabakayı kendi içinde ikiye bölmek. Amaç iki grubun büyüklük ve bölge bakımından benzer olması |
| **Tohum** | Rastgele sayı üretecinin başlangıç değeri. Aynı tohum aynı kurayı verir; kuranın sonradan değiştirilmediğini kanıtlar |
| **BM M49** | Birleşmiş Milletler'in ülke bölge sınıflaması: Kuzey, Batı, Güney ve Doğu Avrupa |
| **Güç** | Gerçek bir etki varken testin onu yakalama olasılığı. 8. adımdaki benzetimle ölçülür |
| **SHA-256 ve git etiketi** | Dosyanın parmak izi ve git'teki değiştirilemez işaret. Bölmenin sonradan değiştirilmediğini gösterir |

---

## 3. Neden ülkeleri bölüyoruz?

1. **Hipotezler bütün veriyi görmüş bir makaleden geliyor.** Bir hipotezi bir veride bulup aynı veride "kanıtlamak" geçersizdir (Rehber 01).
2. **Verinin bir kısmını biz de gördük.** Ek 1'de bazı ülkelerin 2016–2023 satırları var. Makalenin bulguları da biliniyor. Kurgu belgesinin 13. bölümü bunların listesi.
3. **Yalnız zamana göre ayırmak yetmiyor.** Rehber 02 üç yol sayar:
   - **Zamana göre ayırmak:** eski yıllarda model kurulur, yeni yıllarda sınanır. Rehberin değerlendirmesi: "Bütün yılları gördük; bizim için gerçek bir körlük sağlamaz."
   - **Ülkelere göre ayırmak:** ülkeler kurayla ikiye bölünür, hipotez bir grupta kurulur, öbüründe doğrulanır. Ülkeler birbirinden bağımsız kümeler olduğu için iki bağımsız parça elde edilir. Bedeli: her grupta yaklaşık 15 ülke kalır, güç düşer.
   - **Dış veriyle tekrarlamak:** GLASS'taki AB/AEA dışı ülkeler. Tamamen bağımsızdır ama farklı bir kitledir; yalnız etkinin yönü ve büyüklüğü sınanabilir.

   Rehber 02 ikincisiyle üçüncüsünü birlikte önerir.
4. **Sonuç:** zamana göre ayrım (2017) sürüyor, ama birincil sonuç **hiç bakılmamış ülkelerde** raporlanır. 3. adım bu ülkeleri belirler.

---

## 4. Daha önce verilmiş kararlar (değişmiyor)

| Tarih | Karar | Kaynak |
|---|---|---|
| 08.12.2026 | Araştırma doğrulayıcıdır, keşifsel değil | Senin kararın; not 02 |
| 08.12.2026 | Ülkelere göre ayırma ve GLASS'la dış tekrar birlikte kullanılır (Rehber 02'nin önerisi). Yalnız zamana göre ayırma reddedildi | Not 02; kurgu belgesi Bölüm 5 |
| 08.12.2026 | Eğitim dönemi 1 Ocak 2017 öncesi, test dönemi 2017–2025 | Senin kararın |
| 08.12.2026 | Bölme, yapısal temizlikten sonra ve ön kayıttan önce yapılır | Senin kararın; not 02 |
| 09.12.2026 | GLASS bu bölmeye girmez; AB/AEA dışı kısmı tekrar kümesidir, AB/AEA kısmı yalnız uyum kontrolüdür | Kurgu belgesi Bölüm 4; Ek 1 hazırlık listesi |

---

## 5. Adım nasıl işleyecek?

1. **Kontrol.** Ham ve temizlenmiş dosyaların SHA-256 parmak izleri doğrulanır.
2. **Yalnız yapısal veri okunur.** Temiz ATLAS tablosundan yalnız ülke, yıl ve N sütunları okunur. R, I, S ve %R sütunları okunmaz.
3. **Bölmeye girecek ülkeler belirlenir** (Karar 1).
4. **Her ülkeye bölge ve büyüklük atanır** (Karar 2 ve 3). Bunlardan tabakalar kurulur (Karar 4).
5. **Zorunlu atamalar yapılır.** Önceden görülmüş ya da başka nedenle keşif grubuna konması gereken ülkeler (Karar 1 ve 5).
6. **Kura çekilir.** Kalan yerler, sabit tohumla, her tabakada yarı yarıya doldurulur (Karar 6). Kura bir kez çekilir. Bölme dosyası zaten varsa betik çalışmayı reddeder.
7. **Mühürleme.** Ülke listesi ve grupları bir dosyaya yazılır, SHA-256 alınır, git'e kaydedilir ve git etiketi konur (Karar 8).
8. **Denge raporu.** İki grubun yalnız yapısal karşılaştırması: ülke sayısı, bölge dağılımı, toplam N, seri sayısı ve uzunluğu. Direnç değeri yok.

---

## 6. Senden beklenen kararlar

### Karar 1 · Bölmeye hangi ülkeler girer?
ATLAS'ta 31 ülke var. İkisi özel durumda:
- **Birleşik Krallık:** verisi 2000–2019. 2020'den sonra ATLAS'ta yok, yani test döneminin büyük kısmına (2020–2025) katkı vermez. Ek 1'de (Kesit 19) laboratuvar sayısındaki 2016 sıçraması görüldü.
- **Lihtenştayn:** verisi yalnız 2022–2025. Eğitim döneminde hiç verisi yok; model kurulamaz.

| Seçenek | Ne olur | Artısı | Eksisi |
|---|---|---|---|
| A. İkisi de normal kuraya girer | 31 ülke kuraya girer | Basit | Birleşik Krallık doğrulama grubuna düşerse test döneminde neredeyse boş kalır; Lihtenştayn hiçbir analize katkı vermez ama bir doğrulama yerini kaplayabilir |
| **B. Birleşik Krallık doğrudan keşif grubuna, Lihtenştayn bölme dışına** | 30 ülke bölünür: 15 keşif, 15 doğrulama | Doğrulama yerleri test dönemine veri katan ülkelere kalır | Birleşik Krallık'ın 2017–2019 verisi doğrulamada kullanılmaz |
| C. Birleşik Krallık analizden tamamen çıkar | 29 ülke bölünür | Test dönemi en temiz | Eğitim dönemindeki uzun serileri boşa gider |

**Önerim: B.**

### Karar 2 · Büyüklük nasıl ölçülür?
Büyük ve küçük ülkeleri iki gruba dengeli dağıtmak için bir büyüklük ölçüsü gerekir.

| Seçenek | Artısı | Eksisi |
|---|---|---|
| **A. Ülkenin eğitim dönemindeki toplam N'i (test edilen izolat sayısı), 2005–2016 toplamı** | Bir ülkenin analize ne kadar bilgi kattığını doğrudan ölçer; iki grubun gücü dengelenir. N yapısal bilgidir. 2005–2016 aralığı, açık olan başlangıç yılı kararından (2000 mi 2005 mi) etkilenmez | Veriden hesaplanır (yapısal da olsa) |
| B. Ülke nüfusu (Eurostat) | Veriye hiç bakmadan | Nüfus, ülkenin izleme ağının büyüklüğünü iyi yansıtmaz; N ile ilişkisi zayıf olabilir |
| C. Laboratuvar sayısı | Ağın büyüklüğü | 2015 öncesi için yok; kullanılamaz |

**Önerim: A.**

### Karar 3 · Bölge nasıl tanımlanır?
Bölgelerin iki gruba dengeli dağılması gerekir; komşu ülkelerin direnç düzeyleri benzeşebilir. Bölgeler BM M49 sınıflamasından alınır, yani veriye bakmadan.

| Seçenek | Ne olur | Artısı | Eksisi |
|---|---|---|---|
| **A. İki bölge** | Kuzey + Batı Avrupa (16 ülke): DNK, EST, FIN, ISL, IRL, LVA, LTU, NOR, SWE, GBR, AUT, BEL, FRA, DEU, LUX, NLD. Güney + Doğu Avrupa (14 ülke): HRV, CYP, GRC, ITA, MLT, PRT, SVN, ESP, BGR, CZE, HUN, POL, ROU, SVK | Tabakalar yeterince büyük kalır (7–8 ülke) | Bölgeler kaba |
| B. Dört bölge (Kuzey, Batı, Güney, Doğu) | Büyüklükle birleşince 8 tabaka, tabaka başına 3–4 ülke | Bölge dengesi daha ince | Tabakalar çok küçülür; zorunlu atamalarla bazı tabakalarda kura neredeyse kalmaz |

Not: M49, Kıbrıs'ı Batı Asya'ya koyar. Avrupa'da olmadığı için Kıbrıs'ı **Güney Avrupa'ya** almayı öneriyorum.

**Önerim: A, Kıbrıs Güney'de.**

### Karar 4 · Tabakalar nasıl kurulur, tek sayı kalırsa ne olur?
Önerilen yapı: her bölge kendi içinde, büyüklüğün (Karar 2) medyanından "büyük" ve "küçük" diye ikiye ayrılır. 4 tabaka çıkar: 8, 8, 7 ve 7 ülke.

8'lik tabakalar 4–4 bölünür. 7'lik tabakalarda bir ülke artar. Artan ülkeler için:

| Seçenek | Sonuç | Artısı | Eksisi |
|---|---|---|---|
| **A. Artan iki ülkeden biri keşfe, biri doğrulamaya; hangisinin nereye gideceği kurayla** | Her zaman 15 keşif / 15 doğrulama | İki grup eşit | — |
| B. Artanlar doğrulamaya | 14 keşif / 16 doğrulama | Doğrulamada güç biraz artar | Keşif grubu küçülür |
| C. Her artan ayrı ayrı kurayla | 14/16, 15/15 ya da 16/14 olabilir | En rastgele | Gruplar dengesiz çıkabilir |

**Önerim: A.**

### Karar 5 · Verisi önceden görülmüş ülkeler ne olacak?
Ek 1'de görülenler iki türlü:
- **Sonuç değişkeni görülenler: Hollanda ve Almanya.** Ek 1, Kesit 12 ve 13: *P. aeruginosa* piperasilin-tazobaktam ve *E. coli* aminoglikozitlerde, 2016–2023'te duyarlı / ara / dirençli sayıları. Bu, H1'in öngördüğü izin ta kendisi (ölçüm standardı değişince ara kategorinin şişmesi).
- **Yalnız yapısal bilgisi görülenler: İtalya, Yunanistan, Kıbrıs, Fransa, Birleşik Krallık.** Ek 1, Kesit 17–21: N, laboratuvar sayısı, ağ değişimi. Bunlar sonuç değil; kompozisyon kontrolünün açıklayıcı değişkenleri.

| Seçenek | Ne olur | Artısı | Eksisi |
|---|---|---|---|
| A. Hepsi normal kuraya girer | Görülmüş bir ülke doğrulamaya düşerse sonuç ayrıca o ülke hariç de raporlanır | Saf rastgele | Hollanda veya Almanya doğrulamaya düşerse H1'in doğrulaması kör olmaz |
| **B. Hollanda ve Almanya doğrudan keşif grubuna; diğerleri normal kuraya** | Sonuç değişkeni görülen iki ülke doğrulamadan çıkar | Doğrulama, sonuç bakımından kör kalır; tabaka dengesi az bozulur | Rastgelelik biraz azalır |
| C. Görülmüş yedi ülkenin hepsi keşfe | Doğrulamada önceden görülmüş hiçbir ülke kalmaz | En sıkı körlük | Kompozisyon olayı yaşamış ülkeler doğrulamadan tamamen çıkar ve kompozisyon kontrolü doğrulamada sınanamaz; tabaka dengesi ciddi bozulur |

**Önerim: B.** Birleşik Krallık zaten Karar 1'de keşfe gidiyor. Zorunlu atanan ülkeler kendi tabakalarındaki keşif yerlerini kaplar; doğrulama grubu yine 15 kalır.

### Karar 6 · Tohum ve kura
- Tohum, veriye bakılmadan önceden seçilir ve bir kez kullanılır. **Önerim: `20261208`** (08.12.2026'da önerilmişti).
- Rastgele sayı üreteci R'nin varsayılanıdır (Mersenne-Twister).
- Kura bir kez çekilir. Aynı tohumla yeniden çalıştırmak aynı sonucu verir; bu yalnız doğrulama amaçlıdır, yeni kura değildir.

### Karar 7 · Doğrulama grubu yetersiz kalırsa (yedek kural)
Rehber 02: 8. adımdaki benzetim, 15 ülkelik doğrulama grubunda gücün yetmediğini gösterirse ülke bölmesinden vazgeçilir. Bu durumda bütün ülkeler kullanılır ve sonuçlar "doğrulayıcı" değil "keşifsel" etiketlenir.
- **Önerim:** kuralı rehberdeki gibi kabul etmek. Güç eşiği 0,80.
- Hangi etki büyüklüğüne karşı sınanacağı eğitim döneminden belirlenip ön kayıtta yazılır. Şimdi yalnız kuralın kabulü gerekiyor.

### Karar 8 · Bölme belgesi nereye yazılır?
Kurgu belgesi bölme belgesini `00-onkayit/k1_bolme.md`'ye yazmayı öngörüyor. CLAUDE.md ise `00-onkayit/` klasörüne yazmayı yasaklıyor (o klasör kilitli ön kayda ayrılmış). İki kural çelişiyor.

| Seçenek | Ne olur |
|---|---|
| **A. Belge `output/03_bolme/` klasörüne yazılır** | SHA-256 ve git etiketiyle bugünden mühürlenir. 6. adımda (kilit) `00-onkayit/`'e taşınıp taşınmayacağına sen karar verirsin |
| B. Bu adım için `00-onkayit/`'e yazma izni verirsin | Kurgu belgesindeki plan aynen uygulanır; CLAUDE.md kuralına bir istisna açılır ve sapma olarak yazılır |

**Önerim: A.**

---

## 7. Bölmeden sonra ne değişir?

| | Keşif grubu (15 ülke) | Doğrulama grubu (15 ülke) |
|---|---|---|
| Yapısal bilgi (N, kapsam, eksik yıllar, seri uzunluğu) | Görülür | Görülür |
| Direnç değerleri, eğitim dönemi (2017 öncesi) | 4. adımda betimsel olarak görülür; model burada kurulur | Görülmez |
| Direnç değerleri, test dönemi (2017–2025) | Kilitten sonra | Kilitten ve model ile benzetim bittikten sonra, yalnız ön kayıttaki testlerle |
| Birincil sonuç | — | Buradan raporlanır |

Lihtenştayn yalnız betimsel kullanılır. GLASS bu tablonun dışında; kendi kuralları kurgu belgesi Bölüm 4'te.

---

## 8. Karar formu

Her satıra "öneri" ya da kendi seçimini yazman yeterli.

| # | Karar | Önerim | Senin kararın |
|---|---|---|---|
| 1 | Bölmeye girecek ülkeler | B: Birleşik Krallık doğrudan keşfe, Lihtenştayn bölme dışı; 30 ülke, 15 / 15 | |
| 2 | Büyüklük ölçüsü | A: 2005–2016 toplam N | |
| 3 | Bölge | A: iki bölge (Kuzey + Batı / Güney + Doğu), Kıbrıs Güney'de | |
| 4 | Tabaka ve artan ülke | Bölge içinde medyandan ikiye, 4 tabaka; A: artanlardan biri keşfe, biri doğrulamaya | |
| 5 | Görülmüş ülkeler | B: Hollanda ve Almanya doğrudan keşfe | |
| 6 | Tohum | `20261208`, tek kura | |
| 7 | Yedek kural | Rehberdeki gibi, güç eşiği 0,80 | |
| 8 | Belgenin yeri | A: `output/03_bolme/`, taşıma 6. adımda | |

Kararlar netleşince betiği yazacağım ve çalıştırmadan önce sana göstereceğim.

---

## 9. Verilen kararlar ve açık kalanlar (09.12.2026)

| # | Karar | Durum |
|---|---|---|
| 1 | B: Birleşik Krallık doğrudan keşfe, Lihtenştayn bölme dışı; 30 ülke, 15 / 15 | ✓ |
| 2 | A: büyüklük = 2005–2016 toplam N | ✓ |
| 3 | Kullanıcı üç bölgeyi sordu; seçenekler aşağıda (9.1) | ○ |
| 4 | A: tek sayılı tabakalarda artan ülkeler keşif ve doğrulamaya eşit dağıtılır, hangisinin nereye gideceği kurayla; toplam 15 / 15 | ✓ |
| 5 | Kullanıcı: görülmüş ülkeler için ayrı kural konmasın, hepsi normal kuraya girsin. Rehber 02 ile çelişki var (9.2) | ○ |
| 6 | Tohum `20261208`, tek kura | ✓ |
| 7 | Kullanıcı: güç yetmezse doğrulama grubu büyütülsün (daha önceki yıllar alınabilir) ve bu raporlansın. Rehber 02'nin yedek kuralından farklı (9.3) | ○ |
| 8 | Yanıt verilmedi; öneri A (`output/03_bolme/`) | ○ |

### 9.1 · Üç bölge nasıl olur?
BM M49'a göre bölmeye giren 30 ülke dört bölgeye düşer:
- Kuzey (10): DNK, EST, FIN, ISL, IRL, LVA, LTU, NOR, SWE, GBR
- Batı (6): AUT, BEL, FRA, DEU, LUX, NLD
- Güney (8): HRV, CYP, GRC, ITA, MLT, PRT, SVN, ESP
- Doğu (6): BGR, CZE, HUN, POL, ROU, SVK

Üç bölge için iki bölgeyi birleştirmek gerekir. Her bölge büyüklüğe göre (medyandan) ikiye ayrılınca tabakalar:

| Seçenek | Bölgeler (ülke sayısı) | Tabakalar | Değerlendirme |
|---|---|---|---|
| **3A** | Kuzey (10) · Güney (8) · Batı + Doğu = Orta Avrupa (12) | 5, 5, 4, 4, 6, 6 | Bölge büyüklükleri dengeli; yalnız iki tabaka tek sayılı. Batı ve Doğu komşu (Almanya–Polonya, Avusturya–Çekya, Macaristan, Slovakya) ama Fransa ile Romanya aynı bölgede kalır |
| 3B | Kuzey + Batı (16) · Güney (8) · Doğu (6) | 8, 8, 4, 4, 3, 3 | Doğu tabakaları 3'er ülke; kura çok dar |
| 3C | Kuzey (10) · Batı (6) · Güney + Doğu (14) | 5, 5, 3, 3, 7, 7 | Dört tabaka tek sayılı; Batı tabakaları 3'er ülke |
| (iki bölge) | Kuzey + Batı (16) · Güney + Doğu (14) | 8, 8, 7, 7 | En büyük tabakalar; bölge kaba |

Üç bölge istenirse **3A** en dengeli olanı. İki bölgeye göre farkı: Güney Avrupa ile Doğu Avrupa ayrı dengelenir; bedeli, tabakaların 4–6 ülkeye inmesi.

### 9.2 · Görülmüş ülkeler normal kuraya girerse
Rehber 02, Aşama 0, "Dürüst körlük beyanı": "Birincil sonuç, görmediğimiz bir kesimde doğrulanır." Hollanda ve Almanya'nın iki serisinde (*P. aeruginosa* piperasilin-tazobaktam, *E. coli* aminoglikozitler; 2016–2023) H1'in izi Ek 1'de görüldü. Bu ikisi normal kuraya girerse en az birinin doğrulama grubuna düşme olasılığı yaklaşık %78 (29 ülkeden 14'ü keşfe gidiyor: 1 − 14/29 × 13/28). O zaman H1'in doğrulaması bu seriler için kör olmaz. CLAUDE.md gereği rehberle çelişen bir uygulama ancak kullanıcı onayıyla ve sapma olarak yazılarak yapılabilir.

Ek katman gerektirmeyen iki yol:
- **(a) Saf kura, sapma olarak kaydedilir.** NL ve DE nereye düşerse düşsün; görüldükleri körlük beyanında zaten yazılı.
- **(b) Saf kura; NL ve DE doğrulamaya düşerse yalnız görülen iki serileri (ülke × iki grup) H1 doğrulama testinden çıkarılır.** Bölme kuralı değişmez; yalnız 2 ülke × 2 seri analizden düşer.

### 9.3 · Güç yetmezse doğrulama grubunu büyütmek
Rehber 02'nin yedek kuralı: güç yetmezse ülke bölmesi bırakılır, bütün ülkeler kullanılır, sonuç "keşifsel" etiketlenir. Kullanıcının önerisi doğrulama grubunu büyütmek. İki anlamı olabilir:
- **(a) Daha önceki yıllar:** eğitim dönemini 2000'den başlatmak (2005 yerine). Seriler uzar, eğitim dönemi kestirimleri kesinleşir, güç artar. Bölmeyi bozmaz; zaten açık olan "eğitim başlangıcı" kararının bir seçeneği. Rehberle çelişmez.
- **(b) Keşif grubundan doğrulamaya ülke aktarmak:** aktarılan ülkelerin eğitim dönemi direnç değerleri keşifte görülmüş ve model onlarla kurulmuş olur; bu ülkeler için doğrulama kör olmaz. Rehberle çelişir; sapma olarak yazılır.


---

## 10. Kararların ikinci turu (09.12.2026)

| # | Karar | Durum |
|---|---|---|
| 3 | **Üç eşit bölge: Batı, Orta, Doğu Avrupa, 10'ar ülke** (kullanıcının önerisi). Kural aşağıda (10.1) | ◐ Ülke listesinin onayı bekleniyor |
| 4 | Her bölge büyüklüğe (2005–2016 toplam N) göre medyandan ikiye: 6 tabaka × 5 ülke. Her tabaka 2–3 ya da 3–2 bölünür; üç tabakada fazla ülke keşfe, üçünde doğrulamaya gider, hangileri olduğu kurayla. Toplam 15 / 15 | ✓ |
| 5 | **Görülmüş ülkeler için bölmeye ek kural yok; hepsi normal kuraya girer** (10.2) | ✓ |
| 7 | **Güç yetmezse sırayla:** (i) eğitim dönemi 2000'den başlatılır; (ii) yine yetmezse keşif grubundan doğrulamaya ülke aktarılır. (ii) Rehber 02'nin yedek kuralından sapmadır: o olursa `output/sapmalar.md`'ye gerekçesiyle yazılır ve aktarılan ülkelerin eğitim dönemi verisinin keşifte görüldüğü raporlanır. Hangi ülkelerin aktarılacağının kuralı ön kayıtta (6. adım) yazılır | ✓ **(ii) geri alındı (10.12.2026, `notlar/21` Karar 5.3C):** ülke aktarılmaz; (i)'den sonra da güç yetmezse rehberin yedeği (bütün ülkeler, sonuç "keşifsel") uygulanır |
| 8 | **`output/03_bolme/`**; `00-onkayit/`'e taşıma 6. adımda kullanıcının kararıyla | ✓ |

### 10.1 · Bölge kuralı: başkentin boylamı
"Orta Avrupa" BM M49'da yok. Bölgeleri veriye bakmadan ve tartışmasız biçimde eşit kurmak için kural: 30 ülke **başkentlerinin boylamına** göre batıdan doğuya sıralanır ve 10'arlı üç gruba kesilir. Kesim noktalarında boşluk geniş (Oslo 10,75° ile Roma 12,50°; Stockholm 18,07° ile Budapeşte 19,04°); başkent koordinatlarındaki küçük farklar sonucu değiştirmez.

| Bölge | Ülkeler (batıdan doğuya, başkent boylamı) |
|---|---|
| **Batı** | İzlanda (−21,9) · Portekiz (−9,1) · İrlanda (−6,3) · İspanya (−3,7) · Birleşik Krallık (−0,1) · Fransa (2,4) · Belçika (4,4) · Hollanda (4,9) · Lüksemburg (6,1) · Norveç (10,8) |
| **Orta** | İtalya (12,5) · Danimarka (12,6) · Almanya (13,4) · Çekya (14,4) · Slovenya (14,5) · Malta (14,5) · Hırvatistan (16,0) · Avusturya (16,4) · Slovakya (17,1) · İsveç (18,1) |
| **Doğu** | Macaristan (19,0) · Polonya (21,0) · Bulgaristan (23,3) · Yunanistan (23,7) · Letonya (24,1) · Estonya (24,8) · Finlandiya (24,9) · Litvanya (25,3) · Romanya (26,1) · Kıbrıs (33,4) |

Not: Bu kural kuzey–güney ayrımını gözetmez (ör. Finlandiya ile Yunanistan aynı bölgede). Birleşik Krallık Batı'dadır ve doğrudan keşfe gittiği için Batı'nın bir tabakasında bir keşif yerini kaplar.

### 10.2 · "Gördük" nereden çıkıyor?
- Kaynak, Rehber 02'nin kendi metni (Aşama 0, "Dürüst körlük beyanı"): rehber "ATLAS verisini kısmen gördük" diyor ve Ek 1'deki iki kesiti örnek veriyor.
- Ek 1 (`rehberler/05`) projenin belge setinde. Kesit 12 ve 13, Hollanda ve Almanya'nın 2016–2023 duyarlı / ara / dirençli sayılarını satır satır gösteriyor. Analizi yürüten Claude bu belgeyi okudu.
- Kullanıcı kesitleri incelemedi, yalnız hipotezleri biliyor. Belge analiz ekibinin elinde olduğu için ihtiyaten "görüldü" sayılıyor. Kurgu belgesi 13.1 buna göre düzeltildi.
- Rehber 02 bu durumu kendisi çözüyor. H1'in 3. öngörüsü ("ara kategori payı sıçrar, R/N sabit kalabilir") için: "Bu desen Ek 1'de görüldü, yani keşiftir; doğrulama diğer çiftlerde ve doğrulama yarısında yapılır." Yani görülen iki ilaç–bakteri çifti, Hollanda ve Almanya hangi gruba düşerse düşsün, H1'in doğrulamasında kullanılmaz. Bu bir analiz kuralıdır, bölmeye ek katman değildir; bölme saf kura olarak kalır.
