# Tartışma 1 · Yanıt değişkeni: z² ve logit düzey birlikte birincil

*10.12.2026 · Karar belgesi. Hiçbir hesap yapılmadı.*

## 1. Verilen karar

Kullanıcı (10.12.2026), tartışmanın dört seçeneği (a z² · b logit · c ikisi birden · d mekanizmaya göre) arasından açıkça **c**'yi seçti: "C olsun".

| Hipotez | Birincil yanıt |
|---|---|
| H_A (bozulma) | z² (değişmedi) |
| H1 (standart) | **z² ve logit düzey** |
| H2 (COVID) | **z² ve logit düzey** |
| H3 (ayrışma) | Logit düzey; GLMM (değişmedi) |

Ön kaydın bugünkü hâlinde logit düzey H1 ve H2'de ikincil (BH). c ile birincile çıkıyor. Bu karar aşağıdaki yedi noktanın netleşmesini gerektiriyor. Hepsi doğrulama verisi açılmadan önceki pencerede.

---

## 2. Önce terimler

| Terim | Anlamı |
|---|---|
| **Logit düzey yanıtı** | Hücrenin ampirik logiti, logit((R + 0,5) / (N + 1)). Analiz direnç oranının kendisi üzerinde yapılır; etki odds oranı olarak raporlanır |
| **Kesinlik ağırlığı** | Ampirik logitin varyansı yaklaşık 1/(R + 0,5) + 1/(N − R + 0,5). Her hücre bu varyansın tersiyle ağırlıklandırılır; çok izolatlı hücre daha çok söz sahibi olur. Rehber 02, Yol C: "ampirik logit, 1/varyans ağırlığı" |
| **Aile (Holm)** | Birlikte düzeltilen testler kümesi |
| **Birincil test sayısı** | Bugün 3 (H1, H2, H3). c ile 5'e çıkabilir: H1-z², H1-logit, H2-z², H2-logit, H3 |

---

## 3. Netleşmesi gereken noktalar

### Y-1 · Holm ailesinin yapısı

**Sorun.** Birincil test sayısı 3'ten 5'e çıkıyor. Holm'un en katı basamağı 0,05 / 3 ≈ 0,0167'den 0,05 / 5 = 0,01'e iner. Güç düşer.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Tek aile, 5 test:** H1-z², H1-logit, H2-z², H2-logit, H3 birlikte Holm, aile boyu α = 0,05 | ✓ Rehber 02, s. 21: birincil hipotezler Holm | En şeffaf ve en ihtiyatlı. "Herhangi biri" iddiası %5'te denetlenir. Güç α / 5 ile hesaplanır |
| **B** | **İki aşamalı:** her hipotezin içinde iki yanıt Holm'la birleştirilir (hipotezin p'si = iki p'den Holm sonrası küçük olan); sonra üç hipotez arasında Holm | ✓ Aynı denetim, hipotez düzeyinde | Sonuç "H1 desteklendi / desteklenmedi" diye üç karar olarak okunur. Güç A'ya çok yakın |
| **C** | **Yanıt başına ayrı aile:** z² ailesi (H1, H2) ve logit ailesi (H1, H2, H3), her biri kendi içinde Holm | ~ İki aile ayrı sorular sayılırsa savunulabilir (Rubin 2021); "herhangi biri" iddiası %5'te denetlenmez | Daha çok güç. Bedeli: raporda "çalışma toplam olarak X'i buldu" cümlesi kurulamaz |

**Önerim: A.** Basit, şeffaf ve rehberin "birincil hipotezler Holm" cümlesine doğrudan uyuyor. B sonuç olarak aynı yere çıkar ama anlatması zor. C, çoklu testin tartışmalı noktasına (Bölüm 12 tartışması) bağlı; o tartışmayı yapmadan seçmemek daha doğru.

### Y-2 · İki yanıtın sonuçları birlikte nasıl okunacak?

**Sorun.** H1'de dört desen olabilir. Her desenin rapordaki cümlesi önceden yazılmazsa sonuç görüldükten sonra yorum seçilmiş olur.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Dört desen ve cümlesi önceden yazılır (aşağıdaki tablo). Hipotez, iki yanıttan en az biri karar kuralını sağlarsa "desteklendi" sayılır; hangisiyle desteklendiği cümlede söylenir | ✓ Rehber 02, s. 21–22: "sonuç deseni → rapor ifadesi" tablosu önceden yazılır | Yorum sonuçtan bağımsız. Mekanizma (basamak mı, öngörülemezlik mi) raporda ayrışır |
| **B** | Hipotez ancak **iki yanıt birden** sağlarsa desteklenir | ✓ | Çok katı. Basamak etkisi z²'de kısa süreli görünürse (Tartışma 1'deki beklenti) H1 gerçek bir basamağı kaçırabilir |

**A'daki desen tablosu (H1; H2 için "kural değişikliği" yerine "COVID yükü"):**

| z² | Logit | Rapordaki ifade |
|---|---|---|
| ✓ | ✓ | Kural değişikliği hem direncin raporlanan düzeyini kaydırdı hem de öngörülebilirliği bozdu; verilerle uyumlu |
| ✗ | ✓ | Kural değişikliği raporlanan düzeyi kalıcı bir basamakla kaydırdı; model bu basamağa uyum sağladı, öngörülebilirlik kalıcı olarak bozulmadı |
| ✓ | ✗ | Kural değişikliği öngörülebilirliği bozdu, ama ortalama düzeyi belirli bir yönde kaydırmadı (yönleri farklı etkiler ya da geçici sıçramalar) |
| ✗ | ✗ | Etki gösterilemedi. Eşdeğerlik sınırı aşılamıyorsa "sonuç belirsiz" |

**Önerim: A.**

### Y-3 · Logit düzey için etki büyüklükleri (benzetim)

**Sorun.** Benzetimde z² için küçük ve orta etki var: 0,17 ve 0,42 (kapsama %93 ve %90). Logit düzey için tanımlı bir etki büyüklüğü yok. Güç hesaplanabilmesi için gerekiyor.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Keşif eğitim dönemine bağlı:** küçük = o grubun keşif eğitim dönemindeki yıllık logit değişimi SS'sinin 0,5 katı; orta = 1 katı. Kaynak: `D4a` (keşif, 2005–2016) | ✓ Benzetimin öteki parametreleri gibi yalnız keşif eğitim döneminden; test dönemine bakmaz. Kompozisyon olayı da aynı ölçekle tanımlı (2 × SS) | Etki büyüklüğü her grubun kendi doğal oynamasına göre ölçeklenir. Odds oranı karşılığı her grupta farklıdır ve raporlanır. Sayısal karşılığı `D4a`'dan bir özetle çıkar; bu özet bir hesaptır, onayınla yapılır |
| **B** | **Sabit odds oranı:** küçük OR = 1,2, orta OR = 1,5, bütün gruplarda aynı | ~ Rehber sayı vermiyor; değerler bir gelenek | Kolay anlaşılır. Ama sakin bir seride OR 1,2 büyük, oynak bir seride küçük bir etkidir |
| **C** | **Literatüre dayalı:** kırılma noktası değişikliklerinin bildirilen etkilerinden (Hombach ve ark. 2012) | ~ Tek bir çalışmanın, başka bir geçişin (CLSI → EUCAST 2011) sayıları | Mekanizmaya en yakın; ama seçici olma riski var ve bizim geçişimiz farklı |

**Önerim: A.** Benzetimin öteki parametreleriyle aynı mantık: yalnız keşif eğitim döneminden ve her grubun kendi oynamasına göre. A seçilirse `D4a`'dan SS özetinin çıkarılması ayrı bir onayla yapılır. Bu, yeni bir veri görmek değil, 4. adımda zaten hesaplanmış bir tablonun özetlenmesi.

### Y-4 · Güç ölçütü

**Sorun.** Bugün güç ölçütü "H1 ve H2 için orta etkiye karşı güç ≥ 0,80, α = 0,05 / 3". Şimdi dört birincil yanıt var (H1 ve H2 × z² ve logit).

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Dördünün de** orta etkiye karşı gücü ≥ 0,80 olmalı (α, Y-1'in en katı basamağı: A'da 0,05 / 5) | ✓ | En katı. Biri yetmezse yedek kural (Bölüm 4.3) devreye girer |
| **B** | **Hipotez başına en az biri:** H1'in iki yanıtından en az birinin, H2'nin iki yanıtından en az birinin gücü ≥ 0,80. Dördünün de gücü raporlanır | ✓ | Y-2 A ile tutarlı: hipotez iki yanıttan biriyle desteklenebildiğine göre, en az birinin yeterli güçte olması gerekir |

**Önerim: B.** Y-2 A ile mantıkça aynı çizgide. Dördünün gücü yine raporlanır; güçsüz yanıt raporda belirtilir.

### Y-5 · Logit düzey modelinin biçimi

**Sorun.** Ön kayıt logit düzeyi ikincil olarak anıyor ama modelin biçimini ayrıntılı yazmıyor.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | z² modeliyle **aynı yapı**. H1: Sun–Abraham, ülke × yıl sabit etkileri, hastane × 2020–21 terimi, log N. H2: yoğunluk modeli. Fark yalnız yanıtta: ampirik logit, **kesinlik ağırlıklı** (1/varyans). R'si çoğu yıl 0 olan dört gösterge birincilden çıkar (Bölüm 3.4, mevcut kural). Karar kuralının öteki şartları (ön trend, plasebo, dengeli panel, kompozisyon; H2'de geri dönüş) aynen uygulanır | ✓ Rehber 02, Yol C: "ampirik logit, 1/varyans ağırlığı (fixest)" | İki yanıt aynı tasarımla karşılaştırılabilir. Fark gerçekten yanıttan gelir |
| **B** | Logit düzey için binom GLMM (Yol A) | ✓ Rehberde var | Sayım modelinde R = 0 sorunu yok; ama iki yanıtın tasarımı farklılaşır ve karşılaştırma zorlaşır |

**Önerim: A.** İki yanıtın aynı tasarımla sınanması, "fark yanıttan mı, yöntemden mi" sorusunu ortadan kaldırır. GLMM sürümü duyarlılık olarak eklenebilir.

### Y-6 · Logit düzey için ön trend eşdeğerlik sınırı

**Sorun.** H1'in ön trend şartı z² için ±0,17. Logit için bir sınır gerekiyor.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Sınır = logit düzeyin **küçük** etkisi (Y-3'te seçilen). z²'deki mantığın aynısı: ±0,17, z²'nin küçük etkisiydi | ✓ Ön trendin eşdeğerlik testiyle sınanması (Hartman ve Hidalgo 2018) | Tutarlı. Y-3'e bağlı |
| **B** | Sabit ±0,1 logit (yaklaşık OR 1,1) | ~ | Basit; ama grupların oynamasından bağımsız |

**Önerim: A.**

### Y-7 · Çoklu evrendeki "yanıt" çatalı

**Sorun.** Çoklu evrende H1 ve H2'nin bir "yanıt" çatalı var (z² / logit düzey). c ile iki yanıt da birincil olunca bu artık bir çatal değil: iki ayrı birincil analiz.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Yanıt çatalı iki **ayrı evrene** bölünür; her birincil yanıtın kendi evreni ve kendi sağlamlık etiketi olur. Makalenin yöntemi (Var(d), değişimlerin büyüklüğünü modeller) z² evrenine girer | ✓ C14: her birincil analizin kendi sağlamlık değerlendirmesi | Birleşim sayısı aynı (179). Dağılımı: H1-z² 27 (farkların farkı 9 + karma model 9 + makalenin yöntemi 9), H1-logit 18, H2-z² 12, H2-logit 12. "Sağlam" eşikleri her evrende kendi birleşim sayısına göre |
| **B** | Çatal olarak kalır; iki yanıt tek evrende birlikte değerlendirilir | ~ İki farklı soruyu aynı sağlamlık oranında karıştırır | Etiket yorumlanamaz: z²'de sağlam, logitte değil durumu görünmez |

**Önerim: A.**

---

## 4. Ön kayıtta değişecek yerler (kararlardan sonra)

- **Bölüm 7.2:** "Yanıtlar: z² birincil; logit ikincil" → iki yanıt birincil.
- **Bölüm 7.3:** iki yanıtlı karar kuralı ve desen tablosu.
- **Bölüm 8:** aynı biçimde H2 için.
- **Bölüm 11:** logit etki büyüklükleri ve güç ölçütü.
- **Bölüm 12:** Holm ailesi; çoklu evrenin yanıt başına bölünmesi.
- **Ek D:** birleşimlerin yanıt başına dağılımı.

---

## 5. Karar formu

### Y-1 · Holm ailesi
Önerim: **A**
- [ ] A · tek aile, 5 test
- [ ] B · iki aşamalı
- [ ] C · yanıt başına ayrı aile

### Y-2 · İki yanıtın birlikte okunması
Önerim: **A**
- [ ] A · en az biri yeterli; dört desen önceden yazılı
- [ ] B · ikisi birden gerekli

### Y-3 · Logit etki büyüklükleri
Önerim: **A**
- [ ] A · keşif eğitim dönemi SS'sinin 0,5 ve 1 katı (`D4a`; özet onayla hesaplanır)
- [ ] B · sabit OR 1,2 / 1,5
- [ ] C · literatüre dayalı

### Y-4 · Güç ölçütü
Önerim: **B**
- [ ] A · dört yanıtın dördü de ≥ 0,80
- [ ] B · hipotez başına en az bir yanıt ≥ 0,80

### Y-5 · Logit modelinin biçimi
Önerim: **A**
- [ ] A · z² modeliyle aynı yapı, kesinlik ağırlıklı
- [ ] B · binom GLMM

### Y-6 · Logit ön trend sınırı
Önerim: **A**
- [ ] A · logitin küçük etkisi
- [ ] B · sabit ±0,1

### Y-7 · Çoklu evren
Önerim: **A**
- [ ] A · yanıt başına ayrı evren
- [ ] B · tek evrende çatal

Kararlardan sonra ön kayıt (0.9) bu belgeye göre güncellenir. Tartışmanın sıradaki konusu: **etki büyüklüğü ve güç** (`notlar/27`, 2.2). Y-3 ve Y-4 bu konuyla kesişiyor.

---

## 6. Verilen kararlar (10.12.2026)

`notlar/29` üzerinden ("Önerilerin okey"): Y-1 A, Y-2 A, Y-3 A, Y-4 B, Y-5 A, Y-6 A, Y-7 A.
