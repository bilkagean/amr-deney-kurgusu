# 6. adım · Karar paketleri 1–3: tasarım, veri kuralları, temel model ve bozulma

*Karar belgesi · 09.12.2026 · Bu belgede hiçbir hesap yapılmadı.*

Bu belge 6. adımın dış listeye bağlı olmayan ilk üç paketini kapatır. 6. adımın süreç kararlarına göre (`notlar/13`, Bölüm 9):
- Rehber varsayılanı uygun olan maddeler toplu kabul edilir (Bölüm 1).
- Yalnız ayrıca sorulması gereken 7 madde tek tek, seçenek–sonuç tablolarıyla sorulur (Bölüm 2–4).

Paket 4 (hipotezler) ve Paket 5 (benzetim, çoklu test, tekrar) ayrı bir belgede gelecek. Dış listeler toplanırken bunların bir kısmı da kapanabilir.

**Kaynaklar ve kısaltmalar.**
- **Rehber 02:** deney kurgusu rehberi. "Karar özeti" tablosu (s. 22) karar noktalarının varsayılanlarını verir. Ek B (s. 25–27) bootstrap ve alternatiflerini anlatır.
- **Kurgu belgesi:** `DENEY-KURGUSU.md`.
- **Betimsel çıktılar:** `output/04_betimsel/`. Hepsi keşif grubu, 2017 öncesi.
- İşaretler: ✓ uygun, ~ kısmen, ✗ uygun değil.

---

## 1. Toplu kabul edilen varsayılanlar

Bu maddelerde rehberin varsayılanı önceki kararlarımızla ve betimsel bulgularla uyumlu. Ön kayıt metninde aynen yazılacaklar. Birini değiştirmek istersen formda belirt.

| Paket | Madde | Kabul edilen (rehber varsayılanı) | Not |
|---|---|---|---|
| 1 | Hedef kitle | AB/AEA ve Birleşik Krallık'ta kan ve BOS kaynaklı invazif izolatlar, 2005–2025 | Başlangıç 2005 (5. adım) |
| 1 | Deney birimi | Seri: ülke × patojen–ilaç grubu | |
| 1 | Gözlem | Seri × yıl hücresi: R ve N sayımları (yüzde değil) | |
| 1 | Yanıtlar | (1) Logit düzey; (2) bir adım ileri tahmin hatası (z) ve aralık kapsaması; (3) aşırı yayılım varyansları | |
| 1 | Blok | Ülke (rastgele etki, küme); patojen (permütasyon bloğu) | |
| 1 | Kovaryatlar | log N, laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı | Yaş ve cinsiyet tamlığı kullanılmaz: neredeyse sabit %100 (4. adım) |
| 1 | Tasarım | Rastgele atamasız, bölünmüş parsel yapılı panelde yarı deneysel tasarım (ana parsel ülke; alt parsel seri ve yıl) | |
| 2 | Küçük ve bastırılmış hücreler | Sayımlarıyla modelde; "iki yılda da N ≥ 30" duyarlılık | Zaten bir çoklu evren çatalı |
| 2 | Makalenin %5–70 filtresi | Birincilde yok; yalnız duyarlılık analizinde | |
| 2 | Birleşik direnç grupları ve veri kalitesi satırları | Analiz tablosuna girmez | |
| 2 | Metaveri doğrulanamazsa | "Bilinmiyor" kodu; yedek olarak ATLAS'ın N'i (log N, N sıçraması kuklası) | ECDC metaverisi yalnız 2015 ve sonrası |
| 2 | WHO tüberküloz verisi (drroutine) | Kapsam dışı | Rehberin konusu değil |
| 3 | Kırılma yılı | Önceden yazılı yıllarda panel Chow öngörü testi birincil; sup-Wald ikincil | Hangi yıllar: Karar 3.3 |
| 3 | Çıkarım (Ek B) | Temel model: modelin kendi aralıkları. Bozulma, yılı önceden yazılı: Chow + CR2; yılı bilinmiyor: sup-Wald, bootstrap ya da permütasyon birincil | |

---

## 2. Paket 1 · Tasarım

### Karar 1.1 · Kuranın dengesizliği nasıl ele alınır?

**Durum.** 15 ülkelik kura büyüklüğü tam dengeleyemedi:
- Hücre başına medyan N keşifte 268, doğrulamada 407.
- 2005–2016 toplam N keşifte 2,57 milyon, doğrulamada 3,85 milyon.
- Keşif grubu 2000'de 8 ülkeyle başlıyor.

Eğitim 2005'te başladığı için ülke sayısı farkı büyük ölçüde kapanıyor: 2005–2014'te keşifte 13–15, doğrulamada 15 ülke var. İki grupta da 390 seri ve medyan seri uzunluğu 21 yıl (`Y1d`, `Y3`, Rapor 01).

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Bölme korunur. (1) Modeller binom olabilirlikle N'i zaten taşır. (2) log N her hücre için kovaryattır (zaten kovaryat listesinde). (3) **Duyarlılık:** birincil sonuçlar ülke ağırlıklarıyla dengelenmiş biçimde tekrarlanır; her ülke eşit ağırlıkta, böylece büyük ülkelerin baskınlığı ortadan kalkar. (4) Dengesizlik sınırlılık olarak yazılır | ✓ Rehber kuranın yenilenmesini öngörmez; düzeltmenin önceden yazılması rehberin ön kayıt ilkesine uygun | ✓ Ülke sayısı farkı 2005'ten sonra küçük; asıl fark hücre büyüklüğünde, log N ve ağırlık duyarlılığı bunu hedefler | Doğrulama sonucu büyük ülkelere bağlıysa duyarlılıkta görülür. Ek iş: bir duyarlılık analizi |
| **B** | Bölme korunur; yalnız sınırlılık olarak yazılır | ~ | ~ Büyük ülkelerin etkisi ayrıca görülmez | En sade; ama hakem "sonuç Fransa–Almanya–Hollanda'dan mı geliyor?" diye sorabilir ve cevap önceden planlanmamış olur |
| **C** | Kura yenilenir | ✗ | ✗ Keşif ülkelerinin direnç değerleri görüldü; yeni kurada bunlar doğrulamaya düşebilir ve doğrulama kör olmaz | Körlük bozulur |

**Önerim: A.**

### Karar 1.2 · Birleşik Krallık'ın rolü

**Durum.** Birleşik Krallık keşif grubunda (3. adımda kuradan önce atandı); ATLAS'ta 2020'den sonra verisi yok.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Eğitim döneminde (2005–2016) keşif grubunun tam üyesi. Birincil testler doğrulama grubunda olduğu için hiçbir birincil teste girmez. Kilitten sonra keşif grubunda yapılacak işlerde (ör. H3 işaretleme kuralının ayarı) yalnız 2017–2019 ile yer alır; 2020 sonrası keşif grubu 14 ülkedir. Bu, ön kayda açıkça yazılır | ✓ | ✓ Keşifte 2016 laboratuvar sıçraması olaylı ülke–yıl olarak işaretli | Plan net; Birleşik Krallık'ın eksik test yılları bir sorun yaratmaz |
| **B** | Yalnız eğitimde kullanılır; kilit sonrası hiçbir işe girmez | ✓ | ~ 2017–2019 bilgisi boşa gider | Keşif grubu kilit sonrası işlerde baştan 14 ülke |

**Önerim: A.**

---

## 3. Paket 2 · Veri kuralları

### Karar 2.1 · *S. pneumoniae* penisilin: birincil yanıt hangisi?

**Durum.** ATLAS bu grupta yayımlanan yüzdeyi (R + I) / N olarak verir; R ve I sayımları ayrıca var (2. adım).
- Keşif grubunda havuzlanmış oran: R / N için %4,1, (R + I) / N için %8,5.
- R = 0 olan hücreler: R / N'de %14, (R + I) / N'de %5.
- Ortalama / medyan z² (N ≥ 30): R / N'de 5,5, (R + I) / N'de 3,3 (`D1a`, `D2`, `D5a_N30`).

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **R / N birincil**, bütün gruplarla aynı tanım. (R + I) / N ikincil gösterge olarak raporlanır. H1'in "I payı sıçrar, R / N sabit kalabilir" öngörüsü I payıyla ayrıca sınanır | ✓ Rehber sonucu R ve N sayımları olarak tanımlar; H1'in öngörüsü R / N ile I'yı ayrı izler | ~ R / N'de sıfır hücre ve kalın kuyruk daha fazla | Tek tanım: göstergeler karşılaştırılabilir. H1'in I payı öngörüsü temiz sınanır. Bu göstergede kalın kuyruk dayanıklılığı daha önemli olur |
| **B** | **(R + I) / N birincil** (ATLAS'ın yayımladığı tanım); R / N ikincil | ~ ATLAS'ın kendi tanımı | ✓ Daha az sıfır, daha ince kuyruk | Bu gösterge diğer 26'dan farklı tanımlanır. EUCAST 2019'daki I tanımı değişikliği (R + I)'yı doğrudan etkileyebileceği için H1 bu göstergede karışır |
| **C** | İkisi eşit (iki ayrı gösterge, ikisi de birincil) | ~ | ~ | Bu patojen birincil analizde iki kez sayılır; çoklu test yükü artar |

**Önerim: A.** Tanım bütün göstergelerde aynı kalır ve H1'in I öngörüsü ayrı sınanabilir.

### Karar 2.2 · Emons, ResistanceMap ve eski GLASS derlemesinin rolü

**Durum.** Bunlar ATLAS ya da GLASS verisinin başka derlemeleri: `data/raw/dis-veriler/`. Revizyon kontrolü kilitten sonra 9. adımda yapılacak (6. adım, Karar 6A). Kurgu belgesinde ayrıca "duyarlılık (tanım I + R'ye eşitlenerek)" diye açık bir satır var.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Yalnız revizyon kontrolü** (9. adım): resmî ATLAS ile kopyalar Bland-Altman ve Lin katsayısıyla karşılaştırılır. Fark büyükse sınırlılık olarak yazılır. Ayrı bir duyarlılık analizi yapılmaz | ✓ Rehberin Aşama 1, madde 4'ü tam karşılanır | — (direnç değerine bakılmadı) | Analiz sayısı artmaz. Kopyaların farklı tanımı (I + R) ana analize karışmaz |
| **B** | Revizyon kontrolü + hipotezlerin kopyalarla da tekrarlandığı bir duyarlılık analizi | ✓ Kurgu belgesindeki açık satır | — | Ek analiz yükü. Kopyalar çoğunlukla aynı ATLAS verisi olduğu için yeni bilgi az |
| **C** | Hiçbiri | ✗ Rehberin bir maddesi atlanır | — | Sapma olarak yazılır |

**Önerim: A.**

---

## 4. Paket 3 · Temel model ve bozulma

### Karar 3.1 · "İyi model" kuralı ve geçemezse ne olacağı

**Durum.** Rehberin kuralı: temel model iç doğrulama diliminde (2015–2016) dört testi geçmeli:
1. Naif tahminden iyi (MASE < 1).
2. Diebold-Mariano (naif ve doğrusal eğilimden iyi).
3. Mincer-Zarnowitz (tahmin yansız).
4. %95 aralık kapsaması %93–97 içinde eşdeğer (TOST); Kupiec ve Christoffersen.

Rehber: "Geçemezse Aşama 4'e geçilmez; düzeltme keşifsel raporlanır." 5. adımda eklendi: kural olaylı ülke–yıllar dahil ve hariç raporlanır.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Dört test keşif grubunun bütün serileri birlikte ele alınarak uygulanır; grup başına sonuçlar ayrıca raporlanır. **Önceden yazılı yedek:** Bayesçi model geçemez ama karma model (yardımcı) geçerse temel model karma model olur. İkisi de geçemezse bozulma ve hipotez sonuçları keşifsel etiketlenir | ~ Rehberin kuralı korunur; yedeğin önceden yazılması bir sapma değildir, çünkü sonuç görülmeden seçilmiştir | ✓ 4. adımda bazı serilerde doğrusal olmayan eğilim ve zikzaklar görüldü; tek modelin geçememe riski gerçek | Doğrulayıcı tasarım tek bir modelin başarısına bağlı kalmaz. Hangi modelin kullanıldığı raporda açıkça yazılır |
| **B** | Rehberin kuralı aynen: Bayesçi model geçemezse sonuçlar keşifsel | ✓ Rehbere birebir | ~ | En sade; ama tek bir model başarısızlığı bütün çalışmayı keşifsel yapar |
| **C** | Grup başına uygulanır: geçemeyen gruplar birincilden çıkar | ~ | ~ Grup başına yaklaşık 20–30 tahmin hatası; testlerin gücü düşük | Hangi grupların kalacağı veriye bağlı olur; bu da bir çatal açar |

**Önerim: A.**

### Karar 3.2 · Bayesçi modelin önselleri

**Durum.** Bayesçi modelde her parametrenin bir önseli var. Önemlileri: kalıcı değişim varyansı (σ_η), geçici değişim varyansı (σ_ε), kalın kuyruğun serbestlik derecesi ve ülke düzeyinin varyansı. Rehber: önseller kilitlenir, duyarlılığı raporlanır.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Zayıf bilgili, veriden bağımsız önseller.** Logit ölçeğinde genel bilgiye dayanır (ör. yıllık değişimin standart sapması için yarım normal, ölçek 1; serbestlik derecesi için yaygın kullanılan gamma(2; 0,1)). **Önsel öngörü kontrolü:** önsellerin ürettiği yapay seriler keşif grubunun betimsel büyüklükleriyle kabaca uyumlu mu? Yalnız kontrol; önseller buna göre ayarlanmaz. **Duyarlılık:** ölçekler yarıya ve iki katına | ✓ Önseller kilitli, duyarlılık raporlanır | ✓ Betimsel bulgular yalnız denetim için kullanılır | Veri iki kez kullanılmaz; önsel savunması kolay. Hesap biraz uzar (duyarlılık) |
| **B** | **Veriden bilgili önseller:** keşif grubunun eğitim dönemi betimselinden (ör. fazla varyans büyüklükleri) türetilir | ~ | ~ Model de aynı keşif verisiyle kurulacağı için veri iki kez kullanılır; belirsizlik olduğundan küçük görünür | Daha dar aralıklar; savunması zor |
| **C** | Bilgisiz (düz) önseller | ~ | — | Yakınsama sorunları; hiyerarşik modelde varyanslar kararsız |

**Önerim: A.** Kesin önsel dağılımları (tür ve ölçek) ön kayıt metninde tek tek yazılacak. Taslağı Paket 4–5 ile birlikte gösteririm.

### Karar 3.3 · Bozulma testinin yılları ve karar kuralı

**Durum.** Bozulma hipotezi: temel model 2017 sonrası belirgin biçimde daha kötü tahmin ediyor mu? Rehberin varsayılanı: önceden yazılı 2019 ve 2020'de panel Chow öngörü testi birincil; sup-Wald (yıl bilinmiyor) ikincil. Test başlangıcı (2017 / 2019 / 2020–2021 hariç) zaten bir çoklu evren çatalı. Betimsel veri bu kararı bilgilendiremez: test dönemi görülmedi.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Birincil: 2019 ve 2020'de panel Chow (iki test arasında Holm). "Bozuldu" denmesi için: en az birinde Holm sonrası anlamlılık **ve** o yıldan sonra %95 kapsamanın %93'ün altına düşmesi (yön tutarlılığı). İkincil: sup-Wald ile yılın veriden bulunması; kapsama ve Christoffersen | ✓ Rehberin varsayılanı + kapsama koşulu | Zamanlama tablosu işler: 2019 → H1 güçlenir, 2020 → H2 güçlenir. 2017 yalnız çatal ve ikincil analizde |
| **B** | A + 2017 de birincil (üç yıl arasında Holm) | ~ 2017 makalenin kırılma yılı; rehberin listesinde yok | Makaleyle aynı yıl sınanır; Holm üç teste bölündüğü için güç biraz düşer |
| **C** | Yalnız sup-Wald (yıl veriden) | ~ Rehberde ikincil | Yılı veriden seçmek; çatallanan yollar riski en yüksek |

**Önerim: A.**

---

## 5. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| — | Toplu varsayılanlar (Bölüm 1) | Kabul | Değiştirmek istediğim satırlar var | — | **A** | [ ] A  [ ] B |
| 1.1 | Kuranın dengesizliği | Bölme korunur + log N + ülke ağırlıklı duyarlılık | Yalnız sınırlılık | Kura yenilenir | **A** | [ ] A  [ ] B  [ ] C |
| 1.2 | Birleşik Krallık | Eğitimde tam; kilit sonrası keşif işlerinde 2017–2019 | Yalnız eğitimde | — | **A** | [ ] A  [ ] B |
| 2.1 | *S. pneumoniae* yanıtı | R / N birincil | (R + I) / N birincil | İkisi birincil | **A** | [ ] A  [ ] B  [ ] C |
| 2.2 | Kopyaların rolü | Yalnız revizyon kontrolü | + duyarlılık analizi | Hiçbiri | **A** | [ ] A  [ ] B  [ ] C |
| 3.1 | "İyi model" kuralı | Birlikte; karma model yedeği önceden yazılı | Rehber aynen | Grup başına | **A** | [ ] A  [ ] B  [ ] C |
| 3.2 | Önseller | Zayıf bilgili, veriden bağımsız + kontrol + duyarlılık | Veriden bilgili | Bilgisiz | **A** | [ ] A  [ ] B  [ ] C |
| 3.3 | Bozulma yılları | 2019 ve 2020 (Holm) + kapsama koşulu | + 2017 | Yalnız sup-Wald | **A** | [ ] A  [ ] B  [ ] C |

---

## 6. Verilen kararlar (09.12.2026)

Kullanıcı bütün maddelerde önerilen seçeneği (A) seçti:
- **Toplu varsayılanlar (Bölüm 1):** kabul.
- **1.1** Bölme korunur; log N kovaryat; birincil sonuçlar ülke ağırlıklarıyla (her ülke eşit) dengelenmiş biçimde duyarlılık analizi olarak tekrarlanır; dengesizlik sınırlılık olarak yazılır.
- **1.2** Birleşik Krallık eğitim döneminde keşif grubunun tam üyesi; birincil testlere girmez; kilitten sonraki keşif işlerinde yalnız 2017–2019 ile yer alır.
- **2.1** *S. pneumoniae* penisilinde R / N birincil; (R + I) / N ikincil gösterge; I payı H1 için ayrıca izlenir.
- **2.2** Emons, ResistanceMap ve eski GLASS yalnız revizyon kontrolünde (9. adım; Bland-Altman ve Lin); ayrı duyarlılık analizi yok.
- **3.1** "İyi model" kuralı keşif serileri birlikte; grup başına sonuçlar raporlanır; Bayesçi model geçemez ama karma model geçerse temel model karma model olur; ikisi de geçemezse sonuçlar keşifsel.
- **3.2** Önseller zayıf bilgili ve veriden bağımsız; önsel öngörü kontrolü yalnız denetim; ölçekler ×0,5 ve ×2 ile duyarlılık. Kesin dağılımlar ön kayıt metninde.
- **3.3** Bozulma: 2019 ve 2020'de panel Chow (Holm); "bozuldu" için Holm sonrası anlamlılık ve o yıldan sonra kapsamanın %93'ün altına düşmesi; sup-Wald, kapsama ve Christoffersen ikincil.
