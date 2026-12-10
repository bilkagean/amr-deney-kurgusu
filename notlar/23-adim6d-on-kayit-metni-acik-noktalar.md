# 6d · Ön kayıt metni: ilk kez kesinleşen noktalar

*Karar belgesi · 10.12.2026 (2. sürüm) · Bu belgede hiçbir test ya da analiz yapılmadı.*

Ön kayıt taslağı yazıldı: `on-kayit/on_kayit.md`. Taslak `notlar/10–22`'deki bütün kararları tek metinde topluyor.

Metni yazarken bazı noktaların ilkesinin önceki kararlarda verildiğini, ama işlemsel ayrıntısının hiçbir yerde yazılmadığını gördüm. Bu belge o 7 noktayı soruyor. Taslakta önerdiğim seçenekle yazılılar ve `[Ö-n]` diye işaretliler.

**2. sürümde değişenler (kullanıcının isteği: "rehbere göre ve elimizdeki veriden yorumlayabildiğimiz olarak iki görelilik ver").**
- Her seçeneğe "Rehbere göre" ve "Betimsel veriye göre" sütunları eklendi.
- **Düzeltme.** İlk sürümde Ö-1'in A seçeneği rehberin Aşama 3 modelindeki **eğilim terimini** atlamıştı: δ_is = δ_g + u_i + v_is. Bu rehberden bir ayrılıştı ve bunu açıkça söylemedim. 2. sürümde A, rehberin modelidir (eğilimli); eğilimsiz model B oldu. Taslak da buna göre düzeltildi.
- **Değişen öneri.** Ö-5'te önerim değişti. Rehber Kupiec ve Christoffersen testlerini "iyi model" kuralının 4. maddesine yazıyor, ve keşif grubunun iç doğrulama diliminde seriler havuzlanınca bu testler yapılabiliyor. Bu yüzden A artık "bu iki test de geçilmeli".

**Bilgi notu (karar değil).**
- 3. adımda bir kural konmuştu: Hollanda ve Almanya doğrulama grubunda, ve Ek 1'de görülen iki serileri H1 doğrulamasında kullanılmaz.
- Bu serilerden biri, *E. coli* aminoglikozit, artık H1'in 2020 kohortunda.
- Taslakta bu iki ülkenin bu serisi H1'in testinden çıkarıldı; H2, H3 ve kompozisyon kontrolünde kalıyor.

**Betimsel veri** burada yalnız 4. adımın çıktılarıdır: keşif grubu, 2017 öncesi (`output/04_betimsel/`). Paket 3'teki 3.2A kararı gereği önseller bu veriden **türetilmez**. Betimsel sütun yalnız "seçenek verinin gösterdiği büyüklükleri kapsıyor mu, veri bu seçeneği zorluyor mu" sorusuna yanıt verir.

---

## 1. Terimler

| Terim | Anlamı |
|---|---|
| **Durum-uzay (yerel düzey) modeli** | Her serinin gözlenmeyen gerçek düzeyi (μ) yıldan yıla değişir; gözlem bu düzeyin çevresinde ayrıca dalgalanır |
| **Eğilim terimi (δ)** | Rehberin modelinde düzeyin her yıl ortalama ne kadar kaydığı. Patojen ortalaması (δ_g), ülke sapması (u_i) ve seri sapması (v_is) toplamı |
| **Önsel** | Bayesçi modelde bir parametrenin veriden önceki dağılımı |
| **Hiyerarşik (kısmi havuzlama)** | Grupların parametreleri ortak bir dağılımdan çekilir. Az verili grup ortalamaya doğru çekilir |
| **Dondurma** | Model parametreleri eğitimde kestirilir, sonra değiştirilmez; yeni gözlemler yalnız serinin düzeyini günceller |
| **Parçacık süzgeci** | Parametreler bilinirken serinin düzeyini yıl yıl izleyip bir adım ileri tahmin dağılımını Monte Carlo ile hesaplayan yöntem. MCMC'den çok hızlıdır |
| **R̂, ESS, ıraksama** | MCMC'nin yakınsama ölçüleri: zincirlerin uyumu, etkin örneklem büyüklüğü, örnekleyicinin sorun yaşadığı adımlar |
| **PIT** | Gözlemin tahmin dağılımındaki birikimli olasılığı. Model doğruysa düzgün dağılır |
| **Kupiec, Christoffersen** | Kapsama testleri. Kupiec: aralık dışına düşme oranı %5 mi? Christoffersen: aralık dışına düşmeler art arda mı geliyor (bağımsız mı)? |

İşaretler: ✓ uygun, ~ kısmen ya da rehbere ek, ✗ uygun değil.

---

## 2. Kararlar

### Ö-1 · Temel modelin denklemleri

**Rehberin modeli** (Rehber 02, Aşama 3, s. 10):

```
R ~ Binom(N, π);  logit π = μ + ε,  ε ~ N(0, σ²_ε,g)
μ_t = μ_t−1 + δ_is + η,  η ~ N(0, σ²_η,g)
δ_is = δ_g + u_i + v_is
```

"Ülke ve seri düzeyinde hiyerarşik" bir modeldir. Rehberde g "patojen (tür)" demektir.

5. adımda bu modele iki ayar kararlaştırıldı (Karar 1A):
- ε kalın kuyruklu (Student-t);
- varyanslar patojen başına değil, patojen–grup başına.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Rehberin modeli + 5. adımın iki ayarı:** eğilim δ_is = δ_g + u_i + v_is (patojen–grup ortalaması, ülke ve seri sapmaları, hiyerarşik); ε Student-t; varyanslar grup başına. Başlangıç düzeyi grup ortalaması çevresinde | ✓ Rehberin Aşama 3 modeli birebir; ayarlar 5. adımda kayıtlı | ✓ Yıllık logit değişiminin ortalaması göstergeler arasında −0,09 ile +0,12 arasında (`D4a`, 2005–2016): küçük ama sıfır değil ve göstergeye göre işaret değiştiriyor. Grup ve ülke düzeyinde eğilim farkı modelde yer bulur | Tahmin, serinin ortalama eğilimini de taşır. Kestirilecek parametre sayısı artar (ülke ve seri sapmaları); hiyerarşi bunları büzer |
| **B** | Eğilimsiz yerel düzey (ilk taslak): μ_t = μ_t−1 + η | ✗ Rehberin modelinden eğilim terimini çıkarır | ~ Eğilim küçük olduğu için tahmin farkı küçük olabilir; ama tutarlı eğilimi olan serilerde tahmin her yıl aynı yönde geride kalır, z'ler yanlı olur | Daha sade. Rehberden bir ayrılış olur ve gerekçelendirilmesi gerekir |
| **C** | A + ülke × yıl ortak geçici etkisi (bir ülkenin bütün serilerinde aynı yıl şoku) | ~ Rehbere ek | ~ En büyük standartlaştırılmış değişimler beş ülkede toplanıyor (`D7`; 5. adım Karar 6): ülke düzeyinde ortak şoklar var. Ama bunların bir kısmı kompozisyon olayı (İsveç 2009) | Ortak şoklar modelin içinde emilir. Kompozisyon kaynaklı bozulma z'de görünmez; H_A ve H_D'nin sınadığı şey modele gömülür |

**Önerim: A.** Rehberin modeli, ve veri de küçük ama gerçek eğilim farkları gösteriyor.

### Ö-2 · Önseller ve *Acinetobacter*'in "ortak varyansları"

**Durum.**
- Paket 3 (3.2A): önseller zayıf bilgili ve veriden bağımsız; önsel öngörü kontrolü yalnız denetim; ölçekler ×0,5 ve ×2 ile duyarlılık; kesin dağılımlar ön kayıtta.
- 5. adım (4A): *Acinetobacter*'in "varyansları diğer Gram-negatiflerle ortak". Uygulaması yazılmadı.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre (yalnız denetim) | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Düzey:** grup ortalaması m_g ~ N(0; 2,5); seriler arası yayılım τ_g ~ yarım normal(0; 2,5). **Eğilim:** δ_g ~ N(0; 0,5); ülke ve seri sapmalarının SS'leri ~ yarım normal(0; 0,25). **Varyanslar:** ortak merkezler σ̄_η, σ̄_ε ~ yarım normal(0; 1); gruplar arası yayılım ω ~ yarım normal(0; 0,5) (log ölçekte). **Kuyruk:** ν_g ~ Gamma(2; 0,1), ν > 2 ile kesilmiş. **Ortak:** *Acinetobacter*'in σ_η, σ_ε ve ν değerleri diğer Gram-negatif grupların log ölçekteki ortalamasına eşit | ~ Rehber önselleri vermez; "önseller kilitli" ve "yakınsama ve önsel duyarlılığı denetlenmeli" der (Rehber 02, Ek C, Yol B: s. 28 ve 36). Rehberde varyans tür başınadır, yani *Acinetobacter* kendi varyansını alır; "ortak" kararı 4A'dan gelir | ✓ Önseller betimsel büyüklükleri rahatça kapsıyor: seriler arası varyans 0,18–4,35 (SS 0,4–2,1; `D3`); yıllık logit değişiminin fazla varyansı en çok 0,40, N ≥ 30 ile SS ≤ 0,63 (`D5d`); ortalama eğilim −0,09…+0,12 (`D4a`); kalın kuyruk (ortalama / medyan z² 5,5'e kadar, `D5a_N30`) Gamma(2; 0,1)'in küçük ν kuyruğunda (P(ν < 5) ≈ %9). *Acinetobacter*: keşif grubunda 2005–2016'da seri başına medyan 4 yıl, 15 serinin 8'inde 5 yıldan az (`Y4`) | Önseller genel bilgiye dayanır, veriyi zorlamaz. *Acinetobacter*'e 1–4 yılla varyans kestirilmez |
| **B** | Aynı önseller; *Acinetobacter* kendi varyansını kısmi havuzlamayla kestirir | ✓ Rehberin "türe göre varyans" yapısına daha yakın | ~ 1–4 yıllık seriler kısmi havuzlamayla ortalamaya çekilir ama kestirim zayıf kalır | 4A'daki "ortak" ifadesinden uzaklaşır. *Acinetobacter* zaten bozulma, H1 ve H3 birincilinde yok; etkisi H2'de |
| **C** | Daha geniş önseller: σ̄ ~ yarım normal(0; 2,5), ν ~ Gamma(2; 0,05) | ~ | ~ Veri bu genişliği gerektirmiyor (bütün betimsel SS'ler 2'nin altında) | Hiyerarşik varyanslarda yakınsama sorunu riski artar |

**Önerim: A.**

### Ö-3 · Dondurma: hangi parametreler, hangi veriyle?

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Varyanslar, eğilim parametreleri, ν ve üst parametreler **yalnız keşif grubunun 2005–2014 verisiyle** kestirilir ve değişmez. Her serinin düzeyi kendi gözlemleriyle süzülür. Genişleyen pencere: her yılın tahmini o yıla kadarki gözlemlere koşullu | ✓ "Model yalnız eğitim döneminde kurulur ve sonra dondurulur" (Aşama 3). "Her yıl yalnız önceki yıllarla tahmin edilir" (K6). Ek C, Yol B (s. 28): "önseller kilitli; sonsal öngörü ve ülke yarıları" | ✓ Keşif grubunda gruplar 2005–2016'da medyan 11–12 yıllık (`Y4`; *Acinetobacter* hariç): 2005–2014 ile grup başına varyans kestirmeye yetecek kadar seri ve yıl var | Doğrulama, parametreler bakımından hem ülke hem zaman dışı. Test dönemindeki bir kırılma parametrelere "öğretilemez"; bozulma görünür kalır |
| **B** | Parametreler her tahmin yılı için o yıla kadarki keşif verisiyle yeniden kestirilir | ✗ "Dondurulur" ifadesiyle çelişir | — Betimsel veri bu seçimi bilgilendiremez | Kırılmadan sonra varyanslar büyür, z'ler küçülür; bozulma kendini gizler. Her yıl ayrı MCMC |
| **C** | Parametreler bütün ülkelerin 2005–2014 verisiyle kestirilir | ✗ K1: doğrulama grubuna Aşama 3 bitmeden dokunulmaz | — Doğrulama grubunun direnç verisi görülmedi | Önermiyorum |

**Önerim: A.**

### Ö-4 · z nasıl hesaplanır?

**Durum.** Ö-3A ile parametreler sabit. Geriye yaklaşık 750 seri × 11 yıl için bir adım ileri tahmin dağılımı kalıyor. Bu seçim benzetimin maliyetini de belirliyor: her yapay veri setinde aynı hesap yapılacak (5.2B).

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | **Parçacık süzgeci:** keşif sonsalından 200 parametre çekilişinin her biri için 1 000 parçacık; çekilişlerin karışımı. Parametre belirsizliği tahmin dağılımında. z = (y − E[ỹ]) / SD[ỹ], ampirik logit ölçeğinde; kapsama tahmin niceliklerinden | ✓ Rehberin z tanımı ("z = (y − ŷ)/SE", Aşama 4). Rehber 01, B16 (yerel düzey ve Kalman, s. 58–61); parçacık süzgeci binom gözlemli karşılığı | ~ R = 0 hücreleri yaygın: *E. coli* karbapenemde %61, *K. pneumoniae* karbapenemde %40, *S. pneumoniae* penisilinde %14 (`D2`). Ampirik logit z'si bu hücrelerde ayrık değerler alır; tahmin dağılımı da aynı ampirik logitle kurulduğu için tutarlı kalır, ama z'nin dağılımı normalden uzaklaşır | Aynı Bayesçi model, aynı sonsal; MCMC yalnız bir kez. Benzetimde tekrar başına tek Stan uyumu (yan oturumun maliyet tahminiyle aynı düzen) |
| **B** | Her tahmin yılı için Stan'i yeniden çalıştırmak (parametreler veri olarak sabit, düzeyler kestirilir) | ✓ Tam MCMC | Aynı | Sonuç A ile aynı modelden. Benzetimin maliyeti yaklaşık 11 katı |
| **C** | A, ama z = Φ⁻¹(rastgeleleştirilmiş PIT) | ~ Rehberin z tanımından ayrılır | ✓ R = 0 ağırlıklı göstergelerde model doğruyken tam normal z verir | Makaleyle ve rehberin eşikleriyle karşılaştırma zorlaşır |

**Önerim: A.** C'nin z'si R = 0 ağırlıklı dört gösterge için duyarlılık olarak raporlanır.

### Ö-5 · "İyi model" testlerinin işlemsel tanımı

**Rehberin kuralı** (Aşama 3, s. 11):
1. MASE < 1.
2. Diebold-Mariano (HLN düzeltmeli): naif ve doğrusal trend tahmininden iyi.
3. Mincer-Zarnowitz, HAC standart hatayla.
4. %95 kapsama %93–97 içinde eşdeğer (TOST); Kupiec ve Christoffersen testleri.

**Veri.** İç doğrulama dilimi (2015–2016), keşif grubu: 15 ülke × 26 grup × 2 yıl, en çok yaklaşık 780 tahmin. Seri başına 2 tahmin, 15 ülke kümesi. Christoffersen testi seri başına tek bir ardışık yıl çifti verir; havuzlanınca yaklaşık 390 çift olur.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | (1) MASE < 1 (ölçek: naif tahminin eğitimdeki ortalama mutlak hatası). (2) Diebold-Mariano: kare hata kaybı, kayıp farkının ortalaması ülke kümeli CR2 ile, tek yönlü; naife ve seri başına doğrusal eğilime karşı. (3) Mincer-Zarnowitz: ülke kümeli standart hata. (4) TOST (ülke kümesi bootstrap'lı %90 güven aralığı %93–97 içinde) **ve** havuzlanmış Kupiec ile Christoffersen testleri reddetmez (%5; ülke kümesi bootstrap'lı p). Karar "olaylı ülke–yıllar dahil" sürümüyle | ✓ Dört madde ve 4. maddedeki iki test birebir. ~ "HAC" yerine ülke kümeli standart hata: iki yıllık dilimde zaman yönünde HAC kurulamaz; ülke kümesi, aynı ülkedeki serilerin ve iki yılın bağımlılığını birlikte kapsar | ✓ 15 küme ve 2 yıl: ülke kümeli standart hata zorunlu (ülkeler arası fark yıllar arası farktan büyük; Rapor 01). Havuzlanmış Christoffersen için yaklaşık 390 çift var | Kural rehberin 4. maddesini tam uygular; geçmesi daha zor |
| **B** | A, ama Kupiec ve Christoffersen yalnız raporlanır, karara girmez (ilk taslak) | ~ Rehberin 4. maddesini kısmen uygular | ~ | Daha gevşek; kapsama oranı tutarken hataların art arda gelmesi gözden kaçabilir |
| **C** | Testler seri başına; serilerin çoğunluğu geçerse "iyi" | ✗ | ✗ Seri başına 2 tahminle testler anlamsız | Önermiyorum |

**Önerim: A** (ilk sürümde B'yi öneriyordum).

### Ö-6 · Bozulma testinin (panel Chow) işlemsel tanımı

**Rehber:** H0 "test döneminin standartlaştırılmış hataları eğitim dönemindekilerle aynı dağılır (varyans 1, kapsama %95)". Birincil test önceden yazılı yıllarda panel Chow öngörü testi, CR2 ile (Aşama 4; Ek B).

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Doğrulama grubunda z²_st = α_s + β_T · 1[t ≥ T] + hata. Taban yılları 2015 ile T − 1 arası (gerçek ileri tahmin hataları). Ülke kümeli CR2 + Satterthwaite; β_T > 0 tek yönlü. Ek olarak, taban yıllarında z²'nin ortalamasının 1'den farkı raporlanır | ~ Ek B'nin "Chow + CR2"si birebir. Rehberin "eğitim dönemindekilerle" ifadesi yerine iç doğrulama dilimi ve 2017–2018 kullanılır; gerekçe sağdaki sütunda | — Test dönemi ve doğrulama grubu görülmedi; betimsel veri bu seçimi bilgilendiremez. Genel not: Ö-3A'da eğitim yıllarının z'leri, parametreler aynı veriden kestirildiği için iyimserdir. Bu yüzden taban yalnız gerçek ileri tahminlerden kurulur | Taban ile sonrası aynı türden hatalar; yapay bir "bozulma" oluşmaz. Taban 2019 için 4, 2020 için 5 yıl |
| **B** | A, ama taban eğitim yıllarını da (2006–2014) içerir | ✓ Rehberin ifadesine harfiyen yakın | — | Taban uzar; ama iyimser eğitim z'leri tabanı küçültür, bozulma yapay olarak büyür |
| **C** | Σ z² ~ χ² (klasik Chow) | ✗ Ek B "CR2 ile" der | ✗ Seriler aynı ülkede bağımlı (ülke etkisi büyük) | Aşırı reddeder |

**Önerim: A.**

### Ö-7 · MCMC yakınsama kuralı

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Bütün parametrelerde R̂ < 1,01, ESS > 400, ıraksama 0. Sağlanmazsa önce adapt_delta 0,95, sonra 2000 + 2000 yineleme. Yine sağlanmazsa "iyi model" yedeği (karma model) devreye girer | ✓ Rehber "yakınsama denetlenmeli" der (K5, s. 10), eşik vermez; A Stan ekibinin önerdiği eşiklerdir ve ne yapılacağını önceden yazar | ~ Kalın kuyruk (ortalama / medyan z² 5,5'e kadar) ve hiyerarşik varyanslar örnekleyiciyi zorlayabilir; yedek adımların önceden yazılması bu yüzden gerekli | Yakınsamazsa ne olacağı belli; sonuca bakarak model değiştirilmez |
| **B** | R̂ < 1,05, ESS > 100 | ~ | ~ | Gevşek; hatalı sonsal riski |

**Önerim: A.**

---

## 3. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| Ö-1 | Model denklemleri | Rehberin modeli (eğilimli) + 5. adım ayarları | Eğilimsiz | + ülke × yıl ortak şoku | **A** | [ ] A  [ ] B  [ ] C |
| Ö-2 | Önseller ve *Acinetobacter* | Taslaktaki önseller; *Acinetobacter* Gram-negatif ortalaması | *Acinetobacter* kendi varyansı | Daha geniş önseller | **A** | [ ] A  [ ] B  [ ] C |
| Ö-3 | Dondurma | Keşif 2005–2014, sabit | Her yıl yeniden | Bütün ülkelerden | **A** | [ ] A  [ ] B  [ ] C |
| Ö-4 | z hesabı | Parçacık süzgeci; rehberin z'si | Her yıl Stan | PIT z'si | **A** | [ ] A  [ ] B  [ ] C |
| Ö-5 | "İyi model" testleri | Dört madde + Kupiec ve Christoffersen geçilmeli; ülke kümeli | Kupiec ve Christoffersen yalnız rapor | Seri başına | **A** | [ ] A  [ ] B  [ ] C |
| Ö-6 | Panel Chow | Taban 2015–(T−1), CR2 | + eğitim yılları | Klasik χ² | **A** | [ ] A  [ ] B  [ ] C |
| Ö-7 | Yakınsama | R̂ < 1,01, ESS > 400, 0 ıraksama; yedek yazılı | Gevşek | — | **A** | [ ] A  [ ] B |

## 4. Bu kararlardan sonra 6d'de kalanlar
1. Kararların taslağa işlenmesi ve `[Ö-n]` işaretlerinin kaldırılması.
2. **Ek C · olay listesi:** Liste 5 kuralını uygulayan betik (yalnız metaveri). Önce sana gösterilir, onayınla çalıştırılır.
3. **Ek D:** çoklu evrenin geçerli birleşimleri (hesap değil, kural uygulaması).
4. **`AMR` paketiyle Liste 1 kontrolü** (kilitten önce; betik önce sana gösterilir).
5. **Senin taslağı baştan sona okuman** ve son düzeltmeler. Ardından 6e (kilit).

---

## 5. Verilen kararlar (10.12.2026)

Kullanıcı: "Onaylıyorum ... senin varsayımlarını onayladım ve bu keşifsel tahmini de eklemeni istiyorum." Yedi noktanın hepsinde önerilen seçenek (A):
- **Ö-1 A.** Rehberin Aşama 3 modeli, eğilim terimiyle (δ_s = δ_g + u_i + v_s), ve 5. adımın iki ayarı: ε Student-t; varyanslar patojen–grup başına.
- **Ö-2 A.** Önseller: m_g ~ N(0; 2,5); τ_g ~ yarım normal(0; 2,5); δ_g ~ N(0; 0,5); s_u, s_v ~ yarım normal(0; 0,25); σ̄_η, σ̄_ε ~ yarım normal(0; 1); ω ~ yarım normal(0; 0,5); ν_g ~ Gamma(2; 0,1), ν > 2. *Acinetobacter*'in σ_η, σ_ε ve ν değerleri diğer Gram-negatif grupların log ölçekteki ortalamasına eşit.
- **Ö-3 A.** Bütün parametreler yalnız keşif grubunun 2005–2014 verisiyle kestirilir ve dondurulur; serilerin düzeyleri kendi gözlemleriyle süzülür.
- **Ö-4 A.** z, parçacık süzgeciyle (200 sonsal çekiliş × 1 000 parçacık, karışım) rehberin tanımıyla, ampirik logit ölçeğinde. PIT z'si R = 0 ağırlıklı dört gösterge için duyarlılık.
- **Ö-5 A.** "İyi model": dört madde + havuzlanmış Kupiec ve Christoffersen testleri reddetmez; Diebold-Mariano ve Mincer-Zarnowitz ülke kümeli standart hatayla.
- **Ö-6 A.** Panel Chow: taban 2015 ile T − 1 arası; ülke kümeli CR2 + Satterthwaite; tek yönlü.
- **Ö-7 A.** Yakınsama: R̂ < 1,01, ESS > 400, ıraksama 0; sağlanmazsa adapt_delta 0,95, sonra 2000 + 2000; yine sağlanmazsa karma model yedeği.

**Ek istek (aynı mesajda): keşifsel tahmin çıktısı.** Analizler bittikten sonra 2026 ve 2027 için seri başına tahminler üretilir. Model bozulmamışsa dondurulmuş temel modelle, bozulmuşsa son yıllarla yeniden kestirilmiş modelle. Hipotez testlerine girmez. Ayrıntısı ön kayıt taslağında, Bölüm 16.
