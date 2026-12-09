# 4. adım: betimsel parametreler

*Karar belgesi · 09.12.2026 · Bu belgede hiçbir hesap yapılmadı.*

Bu belge 4. adımı baştan sona anlatır ve senden alınması gereken 7 kararı sorar. Bölüm 1–2 kaynakları ve terimleri açıklar. Bölüm 3 adımın amacını, Bölüm 4 kimin verisine ne kadar bakılacağını, Bölüm 5–7 neyin hesaplanacağını, Bölüm 8 neyin yapılmayacağını anlatır. Kararlar Bölüm 9'da, doldurman için form Bölüm 11'de.

---

## 1. Atıf yapılan belgeler

| Kısa ad | Dosya | Bu adımla ilgili kısmı |
|---|---|---|
| **Rehber 01** (ana belge) | `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` | Bölüm 1, "Veri ön incelemesi". (a) Her değişkenin ölçek düzeyi ve rolü yazılır. (b) Her sayısal değişken için n, ortalama, medyan, standart sapma, varyans, en küçük–en büyük, çeyrekler arası açıklık, çarpıklık ve basıklık raporlanır. (c) Grafikler: histogram, kutu, Q-Q, saçılım. (d) Eksik verinin mekanizması belirlenmeden silinmez. (e) Aykırı değer, veri giriş hatası değilse silinmez; analiz onunla ve onsuz tekrarlanır |
| **Rehber 02** (ana belge) | `rehberler/02-ANA-deney-kurgusu-rehberi.pdf` | Aşama 1, "Veri tanıma, temizlik ve hata ayıklama". Temizlik maddeleri 2. adımda yapıldı. Ayrıca küçük ve bastırılmış hücreler sayımlarıyla modele girer, atılmaz: küçük hücreleri atmak rastgele olmayan bir eksiklik yaratır |
| **Rehber uygulaması** (eşlikçi) | `rehberler/04-AMR-rehber-uygulamasi.pdf` | Rehber 01'in bu araştırmaya uygulanmış hali. Bölüm 3.2: değişkenlerin ölçekleri ve rolleri. Bölüm 3.4: önerilen betimseller ve grafikler (aşağıda). Bölüm 3.5: üç eksiklik türü. Bölüm 3.6: aykırı değerlerin ham yüzdelerle değil modelden bulunması |
| **CLAUDE.md** | proje kökü | Doğrulama grubunun direnç değerlerine temel model ve benzetim bitmeden dokunulmaz. Kullanıcıya sormadan test yapılmaz. Rapordaki her sayının hangi betik ve dosyadan geldiği yazılır |
| **Kurgu belgesi** | `DENEY-KURGUSU.md` | Bölüm 1, 4. satır: "Yapısal özetler bütün ülkeler, bütün yıllar. Direnç özetleri yalnız keşif yarısı, eğitim dönemi. GLASS'ın direnç değerleri kilitten önce hiçbir düzeyde özetlenmez" |
| **Önceki adımlar** | `output/02_*`, `output/03_bolme/` | Temiz tablolar ve ülke bölmesi (15 keşif / 15 doğrulama) |

Rehber uygulaması Bölüm 3.4'ün önerileri:
1. Seri başına N'in dağılımı. N çok çarpık olduğu için ortalama yerine medyan ve çeyrekler arası açıklık.
2. Seri uzunluğu.
3. Yıl başına ülke sayısı ve toplam test hacmi (kompozisyon tablosu).
4. Huni grafiği (aşağıda açıklandı).
5. Ülke bazında seri grafikleri (küçük çoklu grafikler) ve ülke × yıl ısı haritası.
6. Kaçınılacak: ham orana göre ülke sıralaması ("en dirençli 10 ülke"; küçük N'li seriler rastlantıyla uçlara düşer) ve çift y eksenli grafikler.

---

## 2. Terimler

| Terim | Anlamı |
|---|---|
| **Hücre** | Ülke × yıl × patojen × ilaç grubu. İçinde R (dirençli), I (artırılmış maruziyette duyarlı), S (duyarlı) ve N (test edilen) sayıları var |
| **Seri** | Bir ülkenin bir patojen–ilaç grubundaki yıllar boyunca hücreleri. ATLAS'ta her ülkede 26 seri var |
| **p, %R** | Hücrenin direnç oranı, p = R / N (yüzde olarak %R = 100 p) |
| **Logit** | log(p / (1 − p)). 0–1 arasında sıkışık oranı bütün gerçel sayılara açar; modeller bu ölçekte kurulur. p = 0 ya da 1 olduğunda tanımsızdır; o zaman "ampirik logit" kullanılır: log((R + 0,5) / (N − R + 0,5)) |
| **Ağırlıksız ve havuzlanmış oran** | Ağırlıksız: her hücrenin p'si bir gözlem, sonra ortalaması alınır; 15 izolatlık hücre de 5.000 izolatlık hücre de aynı ağırlıkta. Havuzlanmış: ΣR / ΣN; büyük hücreler daha çok ağırlık alır |
| **Binom örnekleme varyansı** | N izolatlık bir hücrede gerçek oran p ise, yalnız örnekleme yüzünden gözlenen oranın varyansı p(1 − p) / N'dir. Araştırmanın sorusu, yıllar arası değişimin bu kadarı aşıp aşmadığıdır |
| **Aşırı yayılım** | Gözlenen yıllar arası varyansın binom örnekleme varyansını aşması. Oranlarıyla (gözlenen / beklenen) betimlenir; 1 ise fazlalık yok |
| **Huni grafiği** | x ekseninde N, y ekseninde p. Etrafına "yalnız örnekleme hatası olsaydı noktalar nereye kadar dağılırdı" sınırları çizilir; sınırlar N büyüdükçe daralır, huni biçimi bundan gelir |
| **Kutu, histogram, Q-Q grafiği** | Dağılımın şeklini gösteren grafikler. Q-Q: verinin sıralı değerleri normal dağılımın beklenen değerlerine karşı çizilir; düz çizgiden sapma normal olmama yerini gösterir |
| **Eğitim dönemi** | 1 Ocak 2017 öncesi. Başlangıç yılı (2000 mi 2005 mi) henüz açık |
| **Keşif / doğrulama grubu** | 3. adımda kurayla ayrılan 15'er ülke (`output/03_bolme/k1_bolme.csv`) |

---

## 3. Bu adım ne için?

1. **Verinin yapısını sayılarla görmek:** her seride kaç izolat var, kaç yıl var, nerede boşluk var, kaç hücre küçük.
2. **Sonuç değişkeninin (direnç oranının) dağılımını görmek:** ortalaması, varyansı, çarpıklığı, sıfır ya da yüzde yüz hücreler, yıllar arası değişimin büyüklüğü.
3. **5. adımdaki yol seçimine (Ek C) girdi vermek:** binom mu yoksa aşırı yayılımlı model mi; logit ölçeği uygun mu; küçük N ve sıfır hücreler ne kadar sorun; seriler kırılma testleri için yeterince uzun mu.

Betimseller "sonuç değişkenine bakmak" olduğu için körlük kuralları burada en önemli halini alıyor (Bölüm 4).

---

## 4. Kimin verisine ne kadar bakılır?

| Veri | Yapısal bilgi (N, kapsam, seri uzunluğu, boşluklar, bastırma) | Direnç bilgisi (R, I, S, p ve bunlardan türeyen her şey) |
|---|---|---|
| ATLAS keşif grubu (15 ülke), 2017 öncesi | Evet | **Evet: bu adımın direnç kısmı yalnız burada** |
| ATLAS keşif grubu, 2017–2025 | Evet | Hayır (kilitten sonra) |
| ATLAS doğrulama grubu (15 ülke), bütün yıllar | Evet | Hayır (temel model ve benzetim bittikten sonra) |
| Lihtenştayn (2022–2025) | Evet | Hayır: bütün verisi test döneminde |
| GLASS (bütün ülkeler, 2018–2024) | Evet (AB/AEA ve AB/AEA dışı ayrı) | Hayır (kilitten önce hiçbir düzeyde) |

**Kurgu belgesinde düzeltilecek bir nokta.** Kurgu belgesi "sıfır hücreleri" yapısal özetler arasında sayıyor. R = 0 ya da R = N olan hücrelerin sayısı direnç hakkında bilgi verir: bir hücrede hiç dirençli izolat olmadığını söyler. Bu yüzden bu sayılar yalnız keşif grubunda ve eğitim döneminde çıkarılır. Yapısal tarafta yalnız N = 0 (2. adımda: yok) ve bastırma kalır.

**Teknik önlem.** Betik ATLAS tablosunu okur okumaz önce bölme dosyasının mührünü denetler. Ardından direnç sütunlarını keşif grubuyla ve 2017 öncesiyle sınırlanmış bir kopyaya alır; ana tablodan direnç sütunlarını siler. Direnç özetleri yalnız o kopyadan üretilir. Betik sonunda bir denetim, direnç çıktılarındaki her ülkenin keşif grubunda ve her yılın 2017 öncesinde olduğunu doğrular.

---

## 5. Yapısal betimseller (bütün ülkeler, bütün yıllar)

Bunlar 2. adımın kontrollerinden farklı olarak dağılım özetleridir.

| # | Ne | Kırılım | Neden |
|---|---|---|---|
| Y1 | Hücre başına N: medyan, çeyrekler, en küçük–en büyük, ortalama, SS, çarpıklık | patojen–grup; yıl; ülke; keşif / doğrulama | Binom varyansı N'e bağlı; modelin ağırlıkları ve küçük N kararı |
| Y2 | Küçük hücreler: N < 10, 10–19, 20–29, ≥ 30 sayıları ve oranı | patojen–grup; yıl | Küçük N eşiği kararı; bastırma (N < 20) |
| Y3 | Kompozisyon: yıl başına raporlayan ülke sayısı ve toplam N | yıl × keşif / doğrulama | Ağ büyümesi; kompozisyon kontrolü |
| Y4 | Seri uzunluğu, kesintili seriler, eğitim döneminde kaç yıl veri olduğu | patojen–grup; ülke | Model ve kırılma testlerinin uygulanabilirliği |
| Y5 | Yıllar arası N değişimi (log N farkı): dağılımı ve en büyük sıçramalar | ülke; yıl | Laboratuvar ağı değişimleri (kompozisyon olayları) N sıçramasıyla görünür |
| Y6 | Veri kalitesi: yaş ve cinsiyet bilgisinin tamlığı | ülke; yıl | Kompozisyon kontrolünün yardımcı değişkeni |
| Y7 | GLASS: N dağılımı, yıl başına ülke, seri uzunluğu (AB/AEA ve AB/AEA dışı ayrı) | patojen–ilaç; yıl | Tekrar kümesinin uygulanabilirliği |

---

## 6. Direnç betimselleri (yalnız keşif grubu, 2017 öncesi)

| # | Ne | Kırılım |
|---|---|---|
| D1 | Hücre p'si: n, ortalama, medyan, SS, varyans, en küçük–en büyük, çeyrekler, çarpıklık, basıklık. Hem yüzde hem logit ölçeğinde; ağırlıksız ve havuzlanmış | patojen–grup; yıl; ülke |
| D2 | p = 0 ve p = 1 olan hücrelerin sayısı ve oranı | patojen–grup |
| D3 | Seri içi değişkenlik: her serinin kendi ortalaması etrafındaki varyansı; gruplar arası ve seri içi varyansın karşılaştırması | patojen–grup |
| D4 | Yıllar arası değişim (p'nin bir yıldan ötekine farkı ve logit farkı): dağılımı | patojen–grup; yıl |
| D5 | Aşırı yayılım betimseli: gözlenen yıllar arası değişim varyansı / binom örnekleme hatasının öngördüğü varyans. Test yok, yalnız oran | patojen–grup; seri |
| D6 | I payı (I / N) ve S payı: ortalama ve yıllara göre seyri (I ve S'nin olduğu gruplarda) | patojen–grup; yıl |
| D7 | Grafikler: histogram ve Q-Q (yüzde ve logit), patojen–gruba göre kutu grafikleri, huni grafiği, ülke bazında seri grafikleri, ülke × yıl ısı haritası | — |

Kaçınılacaklar (Rehber uygulaması 3.4): ham orana göre ülke sıralaması ve çift y eksenli grafikler.

---

## 7. Çıktılar
- `scripts/04_betimsel.R`: tohum yazılı; tohum ve paket sürümleri çıktıya yazılır.
- `output/04_betimsel/`: yapısal tablolar (Y1–Y7), direnç tabloları (D1–D6), grafikler (D7) ve okunur bir rapor. Raporda her sayının hangi dosyadan geldiği yazılır.
- Kurgu belgesinin körlük beyanına (Bölüm 13) nelerin görüldüğü eklenir.

---

## 8. Bu adımda yapılmayanlar
- **Hiçbir hipotez ya da varsayım testi yapılmaz.** Normallik (Shapiro-Wilk vb.), varyans homojenliği ya da aykırı değer testleri (Grubbs vb.) yok. Rehber 01'in "Çıkarım öncesi varsayım testleri" bölümü bu adıma girmez. Gerekirse ayrıca sorulur. Dağılım hakkındaki karar grafik ve betimsel değerlerle 5. adımda verilir.
- Hiçbir model kurulmaz (7. adım).
- Hiçbir satır silinmez; aykırı görünen değerler silinmez.
- Test dönemine (2017–2025) ve doğrulama grubuna ait direnç bilgisi hiçbir biçimde çıkarılmaz.

---

## 9. Senden beklenen kararlar

### Karar 1 · Eğitim döneminin başlangıcı açıkken betimseller hangi yılları kapsar?
| Seçenek | Artısı | Eksisi |
|---|---|---|
| **A. 2000–2016; 2000–2004 ayrıca gösterilir** | Başlangıç kararı (5. ve 6. adım) her iki seçenek için bilgiyle verilir | 2000–2004'te ülke sayısı az; ayrı gösterilmezse özetleri etkiler |
| B. Yalnız 2005–2016 | Rehber 02'nin varsayılanı | 2000 başlangıcı seçilirse betimseller eksik kalır (güç yetmezse eğitimi 2000'e çekme kararı da var) |

**Önerim: A.**

### Karar 2 · *S. pneumoniae* penisilin serisinde yanıt hangisi?
ATLAS bu seride yayımlanan yüzdeyi 100 (R + I) / N olarak veriyor (2. adım). R ve I sayımları ayrıca var.

| Seçenek | Not |
|---|---|
| **A. Betimselde ikisi de (R / N ve (R + I) / N)** | Birincil yanıtın hangisi olacağı ön kayıtta (6. adım) yazılır |
| B. Yalnız R / N | Diğer gruplarla aynı tanım |
| C. Yalnız (R + I) / N | ATLAS'ın yayımladığı tanım |

**Önerim: A.**

### Karar 3 · Logit ölçeğinde 0 ve 1 olan hücreler
| Seçenek | Not |
|---|---|
| **A. Ampirik logit: log((R + 0,5) / (N − R + 0,5)) bütün hücrelerde** | Yaygın düzeltme; her hücre kullanılır |
| B. p = 0 ve p = 1 hücreler logit özetlerinden çıkarılır, ayrıca sayılır | Seçici; düşük dirençli grupları yanlı gösterir |

**Önerim: A.** Yüzde ölçeğinde düzeltme yok.

### Karar 4 · Ortalama ve varyansta ağırlık
| Seçenek | Not |
|---|---|
| **A. İkisi de: ağırlıksız (hücre başına) ve havuzlanmış (ΣR / ΣN)** | İkisi farklı soruları yanıtlar: "tipik hücre" ve "toplam izolat" |
| B. Yalnız ağırlıksız | Rehber 01'in genel betimsel listesine uyar |

**Önerim: A.**

### Karar 5 · Aşırı yayılım betimseli (D5) bu adımda çıkarılsın mı?
Bu, araştırma sorusunun ("yıllar arası değişim örnekleme hatasını aşıyor mu?") eğitim dönemindeki halidir. Rehber 02 benzetimin aşırı yayılım parametrelerini eğitim döneminden ister.

| Seçenek | Artısı | Eksisi |
|---|---|---|
| **A. Evet, yalnız oran olarak (test yok)** | 5. adımda binom mu yoksa aşırı yayılımlı model mi sorusunu veriye dayandırır; benzetimin parametrelerine ön bilgi | Sonuç değişkenine en yakın betimsel; yalnız keşif ve eğitim dönemi olduğu için körlüğü bozmaz |
| B. Hayır, 7. adıma (temel model) bırakılır | Betimsel adım sade kalır | 5. adımdaki yol seçimi daha az bilgiyle yapılır |

**Önerim: A.**

### Karar 6 · Aykırı değerler bu adımda nasıl ele alınır?
Rehber 01 aykırı değer yöntemlerini genel olarak sayar (IQR, z-skoru, Grubbs vb.). Rehber uygulaması (3.6) bu veride ham yüzdelerle bu yöntemlerin uygun olmadığını söyler: varyans N'e göre yüzlerce kat değişir. N = 15 olan bir hücrede 40 puanlık sıçrama olağandır, N = 5.000 olanda olağanüstüdür. Doğrusu, aykırılığı modelden ölçmektir (standartlaştırılmış artık, Cook uzaklığı).

| Seçenek | Not |
|---|---|
| **A. Bu adımda yalnız betimsel liste; asıl aykırı değer incelemesi 7. adımda modelden** | Yıllar arası değişimi, kendi binom hatasına bölünmüş haliyle (değişim / √(binom varyansı)) en büyük olan hücreler listelenir. Silme ya da test yok |
| B. Ham yüzdelerde IQR kuralı | Rehber uygulamasına göre bu veride yanıltıcı |
| C. Hiçbir şey; tamamen 7. adıma | — |

**Önerim: A.**

### Karar 7 · Sonuçlar hangi raporda yazılır?
| Seçenek | Not |
|---|---|
| **A. Yeni rapor: `raporlar/rapor01/` (betimsel rapor)** | Rapor 00 kaynak kararı ve bölmeyle sınırlı kalır; betimsel rapor grafiklerle uzun olacak |
| B. Rapor 00'a yeni bölüm | Tek rapor; 3. adımdaki gibi |

**Önerim: A.**

---

## 10. Değişmeyenler
- Birleşik direnç grupları ve veri kalitesi satırları direnç özetlerine girmez; veri kalitesi yalnız Y6'da kullanılır.
- Bastırılmış hücreler (N < 20) sayımlarıyla dahildir; yüzdeleri R / N'den hesaplanır.
- MRSA ve enterokok yüksek düzey gentamisin gruplarında I ve S tanımsal olarak yok; D6 bu gruplarda çıkarılmaz.

---

## 11. Karar formu

| # | Karar | Önerim | Senin kararın |
|---|---|---|---|
| 1 | Betimsellerin yılları | A: 2000–2016, 2000–2004 ayrıca | |
| 2 | *S. pneumoniae* penisilin yanıtı | A: R / N ve (R + I) / N ikisi | |
| 3 | Logit'te 0 ve 1 | A: ampirik logit | |
| 4 | Ağırlık | A: ağırlıksız ve havuzlanmış | |
| 5 | Aşırı yayılım betimseli | A: evet, yalnız oran | |
| 6 | Aykırı değer | A: betimsel liste; inceleme 7. adımda | |
| 7 | Rapor | A: yeni rapor `raporlar/rapor01/` | |

Kararlar netleşince betiği yazacağım ve çalıştırmadan önce sana göstereceğim.

---

## 12. Verilen kararlar (09.12.2026)

Kullanıcı yedi kararın hepsinde önerilen seçeneği (A) seçti:
1. Betimseller 2000–2016'yı kapsar; 2000–2004 ve 2005–2016 ayrıca gösterilir.
2. *S. pneumoniae* penisilinde R / N ve (R + I) / N ikisi de betimlenir; birincil yanıt ön kayıtta seçilir.
3. Logit ölçeğinde ampirik logit, log((R + 0,5) / (N − R + 0,5)), bütün hücrelerde.
4. Ortalama ve varyans hem ağırlıksız hem havuzlanmış.
5. Aşırı yayılım betimseli çıkarılır; yalnız oran, test yok.
6. Aykırı değer: yıllar arası değişimin kendi binom hatasına bölünmüş haliyle en büyük hücreler listelenir; inceleme 7. adımda modelden.
7. Sonuçlar yeni raporda: `raporlar/rapor01/`.

---

## 13. Rehber 01 ile karşılaştırma ve eklemeler (09.12.2026)

Not, Rehber 01'in 1. bölümü ("Veri ön incelemesi", s. 3–5) ve 2. bölümüyle ("Çıkarım öncesi varsayım testleri") madde madde karşılaştırıldı. Doğrudan çelişki yok. Eksik ya da ertelendiği yazılmamış beş nokta bu bölümle tamamlanıyor.

### 13.1 · Değişken tablosu: ölçek düzeyi ve rol (Rehber 01: "Ayrıca değişkenin rolü yazılır")
Betiğin ilk çıktısı bu tablo olur (`output/04_betimsel/00_degiskenler.csv`) ve raporun başına konur.

| Değişken | Ölçek | Rol |
|---|---|---|
| R, I, S | Sayım (oran ölçeği, kesikli) | Sonuç değişkeninin bileşenleri |
| N | Sayım (oran ölçeği, kesikli) | Binom paydası; log N kovaryat |
| p = R / N (ve %R) | Oran (0–1) | Bağımlı (sonuç) değişken |
| logit p (ampirik) | Aralık ölçeği (sürekli) | Modelde kullanılan sonuç ölçeği |
| I / N, S / N | Oran (0–1) | H1'in yardımcı sonuç değişkenleri |
| Yıl | Aralık ölçeği; dönem (eğitim / test) ordinal | Zaman; faktör ya da eğilim |
| Ülke | Nominal | Küme (rastgele etki, blok) |
| Patojen, ilaç grubu | Nominal | Faktör (permütasyon bloğu) |
| Bölge, tabaka, keşif / doğrulama | Nominal | Tasarım değişkeni (yalnız betimsel kırılım) |
| Yaş ve cinsiyet tamlığı (%) | Oran | Kompozisyon kontrolünde kovaryat adayı |

### 13.2 · Bağımsızlık (Rehber 01: "Gruplar bağımsız mı, tekrarlı/eşleştirilmiş ölçüm mü?")
Gözlemler bağımsız değildir:
- **Tekrarlı ölçüm:** bir seri, aynı ülke × patojen–grubun yıllar boyunca ölçülmesidir.
- **İç içe yapı:** seriler ülkelerin içindedir; aynı ülkenin serileri ortak laboratuvar ağını paylaşır.
- **Bağımsız tek kısım:** keşif ve doğrulama grupları ülke düzeyinde birbirinden bağımsızdır.

Sonuç: Bağımsız örneklem varsayan testler (bağımsız t, ki-kare vb.) bu veride doğrudan uygulanmaz. Betimsellerde yıllar arası değişim ve seri içi varyans (D3, D4) bu yapıya göre seri içinde hesaplanır.

### 13.3 · Y1'e eklenenler
Hücre başına N için Rehber 01'in tam listesi raporlanır: n, ortalama, medyan, SS, **varyans**, en küçük–en büyük, çeyrekler ve IQR, çarpıklık, **basıklık**. N çok çarpık olduğu için log N'in aynı özetleri de verilir.

### 13.4 · Eksik verinin mekanizması (Rehber 01: "Eksiklik mekanizması belirlenmeden doğrudan silmek sonucu yanlı yapabilir")
Bu adımda hiçbir satır silinmez. Mekanizmalar betimsel olarak sınıflandırılır ve sayılır (Y8, yeni). Her eksiklik türü için ne olduğu, kaç hücre olduğu ve alan bilgisine dayanan mekanizma yazılır:

| Eksiklik türü | Alan bilgisine göre mekanizma | Ele alış |
|---|---|---|
| Bastırılmış yüzde (N < 20) | Eksiklik N'e bağlı; R ve N sayımları var, gerçek eksik yok | Sayımlarla modele girer (Rehber 02) |
| Tanımsal I / S yokluğu (MRSA, enterokok yüksek düzey gentamisin) | Tanımdan gelir, eksik veri değil | D6 bu gruplarda çıkarılmaz |
| Seri kesintileri (raporlanmayan yıllar) | Gözlenen değişkenlerle ilişkili olabilir (ülke, ağ değişimi, yıl) | Silinmez; hangi ülke ve yılda olduğu Y4'te |
| Sonradan giren / erken çıkan ülkeler (LIE, UK, GRC pnömokok) | Panel yapısı; tasarımdan gelir | Bölme ve eğitim dönemi kararlarıyla ele alındı |
| GLASS'ta N < 10 hücrelerin hiç yayımlanmaması | Eksiklik N'e bağlı (kesme) | Tekrar analizinde küçük N eşiği bu sınırın altına inmez |

**Test yok.** Rehber 01'in kontrol araçları birer test: Little'ın tamamen rastgele eksiklik testi, eksiklik göstergesiyle t / ki-kare testleri. Bunlar bu adımda yapılmaz. Gerekirse ayrıca kullanıcı onayı istenir. Eksiklik göstergesinin ülke ve yıla göre dağılımı yalnız sayımla betimlenir; bu yapısal bilgidir, bütün ülkelerde çıkarılır.

### 13.5 · Ertelenenler ve nereye ertelendikleri
- **Aykırı değerlerle ve aykırı değerler olmadan analiz** (Rehber 01: "analiz onunla ve onsuz tekrarlanır").
  - 7. adımda modelden belirlenen etkili gözlemler (standartlaştırılmış artık, Cook uzaklığı) için duyarlılık analizi yapılır.
  - Ölçüt ve eşik ön kayıtta (6. adım) yazılır.
  - Bu adımın aykırı değer listesi (Karar 6) yalnız betimseldir.
- **Çıkarım öncesi varsayım testleri** (Rehber 01, Bölüm 2: normallik, varyans homojenliği, bağımsızlık).
  - Bu adımda yapılmaz, çünkü burada çıkarım yok.
  - 7. adımda model artıkları üzerinde yapılır: artık Q-Q grafiği ve normallik testi, artık–uyum grafiği ve varyans homojenliği, artıkların zaman içindeki ilişkisi (otokorelasyon).
  - Rehber 01'in kuralına uyulur: karar her zaman grafikle birlikte verilir; büyük n'de testler küçük sapmaları da anlamlı bulur.
  - Testlerin listesi ön kayda yazılır ve çalıştırılmadan önce kullanıcıya sorulur.
