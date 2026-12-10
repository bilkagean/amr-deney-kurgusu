# 6d · Ön kayıt metni: ilk kez kesinleşen noktalar

*Karar belgesi · 10.12.2026 · Bu belgede hiçbir test ya da analiz yapılmadı.*

Ön kayıt taslağı yazıldı: `on-kayit/on_kayit.md` (sürüm 0.1). Taslak, `notlar/10–22`'deki bütün kararları tek metinde topluyor.

Metni yazarken bazı noktaların ilkesinin önceki kararlarda verildiğini, ama işlemsel ayrıntısının hiçbir yerde yazılmadığını gördüm. Örneğin Paket 3'te (3.2A) "önseller zayıf bilgili ve veriden bağımsız" diye karar verildi ve "kesin dağılımlar ön kayıt metninde yazılacak" dendi. Bu belge o 7 noktayı soruyor. Taslakta önerdiğim seçenekle yazılılar ve `[Ö-n]` diye işaretliler.

Ayrıca bir bilgi notu (karar değil, Bölüm 2):
- 3. adımda bir kural konmuştu: Hollanda ile Almanya doğrulama grubunda ve Ek 1'de bu iki ülkede iki seri görüldü. Bu seriler H1 doğrulamasında kullanılmaz.
- Bu serilerden biri, *E. coli* aminoglikozit, artık H1'in 2020 kohortunda.
- Taslakta bu iki ülkenin bu serisi H1'in testinden çıkarıldı; H2, H3 ve kompozisyon kontrolünde kalıyor.

---

## 1. Terimler

| Terim | Anlamı |
|---|---|
| **Durum-uzay (yerel düzey) modeli** | Her serinin gözlenmeyen gerçek düzeyi (μ) yıldan yıla rastgele yürür; gözlem bu düzeyin çevresinde ayrıca dalgalanır |
| **Önsel** | Bayesçi modelde bir parametrenin veriden önceki dağılımı |
| **Hiyerarşik (kısmi havuzlama)** | Grupların parametreleri ortak bir dağılımdan çekilir. Az verili grup ortalamaya doğru çekilir, çok verili grup kendi değerine yakın kalır |
| **Dondurma** | Modelin parametreleri eğitimde kestirilir, sonra değiştirilmez. Yeni gözlemler yalnız serinin düzeyini günceller |
| **Parçacık süzgeci** | Parametreler bilinirken, serinin gözlenmeyen düzeyini yıl yıl izleyip bir adım ileri tahmin dağılımını Monte Carlo ile hesaplayan yöntem. MCMC'ye göre çok hızlıdır |
| **R̂, ESS, ıraksama** | MCMC'nin yakınsama ölçüleri. R̂: zincirlerin uyumu (1'e yakın olmalı). ESS: etkin örneklem büyüklüğü. Iraksama: örnekleyicinin sorun yaşadığı adımlar |
| **PIT** | Gözlemin tahmin dağılımındaki birikimli olasılığı. Model doğruysa düzgün dağılır |

İşaretler: ✓ uygun, ~ kısmen ya da rehbere ek, ✗ uygun değil.

---

## 2. Kararlar

### Ö-1 · Temel modelin denklemleri

**Durum.** 5. adımda (Karar 1A) şunlar kararlaştırıldı:
- Bayesçi hiyerarşik binom yerel düzey modeli;
- kalıcı ve geçici değişim ayrı;
- geçici hata kalın kuyruklu;
- varyanslar patojen–grup başına.

Denklemler yazılmamıştı.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Taslaktaki model (Bölüm 5.1): R ~ Binom(N, logit⁻¹(μ + ε)); μ rastgele yürüyüş (σ_η,g); ε Student-t (ν_g, σ_ε,g); serinin başlangıç düzeyi grup ortalaması çevresinde (ülke etkisi buradan). Ülkeler arası ortak bir yıl şoku yok | ✓ Rehberin yerel düzey modeli; 5. adımın iki ayarı | Bir ülkenin bütün serilerini aynı yıl etkileyen bir olay (ör. laboratuvar ağı değişimi), o serilerin z'lerini birlikte büyütür. Bozulma testinde görünür; kompozisyon kontrolü ayırır |
| **B** | A + ülke × yıl ortak geçici etkisi (bütün gruplarda aynı) | ~ Rehbere ek | Ülke düzeyindeki ortak şoklar modelin içinde emilir. Kompozisyon kaynaklı bozulma modelde gizlenir; H_A ve H_D zayıflar |
| **C** | Yerel doğrusal eğilim: düzeyin yanında eğim de rastgele yürür | ~ Rehberin seçeneklerinden biri değil | Daha esnek; 10 eğitim yılıyla eğim varyansı zayıf kestirilir, tahminler uçlara kayabilir |

**Önerim: A.**

### Ö-2 · Önseller ve *Acinetobacter*'in "ortak varyansları"

**Durum.**
- Paket 3 (3.2A): önseller zayıf bilgili ve veriden bağımsız olacak; ölçekler ×0,5 ve ×2 ile duyarlılık yapılacak; kesin dağılımlar ön kayıtta yazılacak.
- 5. adım (4A): *Acinetobacter*'in "varyansları diğer Gram-negatiflerle ortak". Ama "ortak"ın nasıl uygulanacağı yazılmadı.

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | **Önseller:** grup ortalaması m_g ~ Normal(0; 2,5) (logit). Seriler arası yayılım τ_g ~ yarım normal(0; 2,5). Varyansların ortak merkezleri σ̄_η, σ̄_ε ~ yarım normal(0; 1); bu, 3.2A'daki "ölçek 1". Gruplar arası yayılım ω ~ yarım normal(0; 0,5) (log ölçekte). ν_g ~ Gamma(2; 0,1), ν > 2 ile kesilmiş. **Ortak:** *Acinetobacter*'in σ_η, σ_ε ve ν değerleri diğer Gram-negatif grupların log ölçekteki ortalamasına eşit; *Acinetobacter*'e ayrı varyans kestirilmez | 1–3 eğitim yılı olan grup için varyans kestirilmez, Gram-negatiflerden alınır. Önseller genel bilgiye dayanır (logit ölçeğinde yıllık değişim çoğunlukla 1'in altında) |
| **B** | Aynı önseller; *Acinetobacter* kendi varyansını kısmi havuzlamayla kestirir (diğer gruplar gibi) | Kısmi havuzlama 1–3 yılı ortalamaya çeker, ama yine az veriye dayalı bir kestirim çıkar. 4A'daki "ortak" kelimesinden uzaklaşır |
| **C** | Daha geniş önseller: σ̄ ~ yarım normal(0; 2,5), ν ~ Gamma(2; 0,05) | Daha az bilgili; hiyerarşik varyanslarda yakınsama sorunu riski artar |

**Önerim: A.**

### Ö-3 · Dondurma: hangi parametreler, hangi veriyle?

**Durum.**
- Kurgu belgesi (7. adım): "Keşif yarısında, eğitim döneminde kurulur ve dondurulur."
- K6: "genişleyen pencere".
- K1: doğrulama grubunun ülkelerine Aşama 3 ve benzetim bitmeden dokunulmaz.

Bu üç ifadenin birlikte ne demek olduğu yazılmamıştı.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | Varyanslar, ν ve üst parametreler **yalnız keşif grubunun 2005–2014 verisiyle** kestirilir ve değişmez. Her serinin düzeyi kendi gözlemleriyle süzülür. "Genişleyen pencere" = her yılın tahmini o yıla kadarki bütün gözlemlere koşullu | ✓ Üç ifade birlikte; makalenin "sabitler eski yıllarda kestirilir, yeni yıllarda sınanır" mantığı | Doğrulama, parametreler bakımından hem ülke hem zaman dışı. Test döneminde bir kırılma varsa parametreler onu "öğrenip" z'yi küçültemez; bozulma görünür kalır |
| **B** | Parametreler her tahmin yılı için o yıla kadarki keşif verisiyle yeniden kestirilir | ~ Genişleyen pencerenin başka bir okuması | Kırılmadan sonraki yıllarda varyanslar büyür, z'ler küçülür: bozulma kendi kendini gizler. Her yıl için ayrı MCMC |
| **C** | Parametreler bütün ülkelerin 2005–2014 verisiyle kestirilir | ✗ K1: doğrulama grubuna Aşama 3 bitmeden dokunulmaz | Önermiyorum |

**Önerim: A.**

### Ö-4 · z nasıl hesaplanır?

**Durum.** Ö-3A seçilirse parametreler sabittir. Geriye her seri ve yıl için bir adım ileri tahmin dağılımını hesaplamak kalır: yaklaşık 750 seri × 11 yıl.

Bu seçim benzetimin maliyetini de belirliyor. Benzetimde her yapay veri setinde aynı hesap yapılacak (5.2B).

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | **Parçacık süzgeci:** keşif sonsalından 200 parametre çekilişinin her biri için 1 000 parçacıkla tahmin dağılımı; çekilişlerin karışımı. Bu dağılım parametre belirsizliğini de içerir. z = (y − E[ỹ]) / SD[ỹ], ampirik logit ölçeğinde (rehberin tanımı). Kapsama tahmin niceliklerinden | Aynı Bayesçi model, aynı sonsal; MCMC yalnız bir kez (parametreler için). Benzetimde tekrar başına tek Stan uyumu, yani yan oturumun maliyet tahminiyle aynı düzen |
| **B** | Her tahmin yılı için Stan'i yeniden çalıştırmak; parametreler veri olarak sabit, yalnız düzeyler kestirilir | Tam MCMC; ama yıl başına ayrı uyum. Benzetimin maliyeti yaklaşık 11 katına çıkar |
| **C** | A, ama z = Φ⁻¹(rastgeleleştirilmiş PIT) | Model doğruyken z tam normal; R = 0 hücrelerinde daha düzgün. Rehberin "(y − ŷ)/SE" tanımından ayrılır; makaleyle karşılaştırma zorlaşır |

**Önerim: A.** C'nin z'si duyarlılık olarak raporlanabilir.

### Ö-5 · "İyi model" testlerinin işlemsel tanımı

**Durum.** Paket 3 (3.1A) kuralı ve yedeği kararlaştırdı. Testlerin panelde nasıl yapılacağı yazılmamıştı.

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Taslak Bölüm 5.3. MASE: ölçek naif tahminin eğitimdeki ortalama mutlak hatası. Diebold-Mariano: kare hata kaybı, kayıp farkının ortalaması ülke kümeli CR2 ile, tek yönlü; hem naife hem seri başına doğrusal eğilime karşı. Mincer-Zarnowitz: ülke kümeli CR2 ile ortak test. Kapsama: TOST, %90 güven aralığı ülke kümesi bootstrap'ıyla; Kupiec ve Christoffersen raporlanır. Karar "olaylı ülke–yıllar dahil" sürümüyle | Panelin ülke kümelenmesi her testte hesaba katılır. Karar tek bir sürüme bağlı |
| **B** | A + Christoffersen bağımsızlık testinin de geçilmesi şart | Daha katı; iki yıllık dilimde bağımsızlık testinin gücü çok düşük, anlamı sınırlı |
| **C** | Testler seri başına; serilerin çoğunluğu geçerse "iyi" | Seri başına 2 tahminle testler anlamsız |

**Önerim: A.**

### Ö-6 · Bozulma testinin (panel Chow) işlemsel tanımı

**Durum.** Paket 3 (3.3A): 2019 ve 2020'de panel Chow testi (Holm) ve kapsama koşulu. Testin denklemi yazılmamıştı.

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Doğrulama grubunda z²_st = α_s + β_T · 1[t ≥ T] + hata. Taban yılları 2015 ile T − 1 arası (gerçek ileri tahmin hataları); ülke kümeli CR2 + Satterthwaite; β_T > 0 tek yönlü | Taban da sonrası da aynı türden hatalar. 2019 için taban 4 yıl, 2020 için 5 yıl |
| **B** | A, ama taban eğitim yıllarını da (2006–2014) içerir | Taban uzar; ama eğitim yıllarının hataları parametreler aynı veriden kestirildiği için iyimserdir. "Bozulma" yapay olarak büyür |
| **C** | Σ z²'nin χ² dağılımına göre sınanması (klasik Chow) | Seriler ve yıllar arası bağımlılığı yok sayar; büyük panelde aşırı reddeder |

**Önerim: A.**

### Ö-7 · MCMC yakınsama kuralı

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Bütün parametrelerde R̂ < 1,01, ESS > 400, ıraksama 0. Sağlanmazsa önce adapt_delta 0,95, sonra 2000 + 2000 yineleme. Yine sağlanmazsa "iyi model" yedeği (karma model) devreye girer | Stan ekibinin önerdiği eşikler; ne yapılacağı önceden yazılı |
| **B** | R̂ < 1,05, ESS > 100 | Gevşek; hatalı sonsal riski |

**Önerim: A.**

---

## 3. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| Ö-1 | Model denklemleri | Taslaktaki yerel düzey modeli | + ülke × yıl ortak şoku | Yerel doğrusal eğilim | **A** | [ ] A  [ ] B  [ ] C |
| Ö-2 | Önseller ve *Acinetobacter* | Taslaktaki önseller; *Acinetobacter* Gram-negatif ortalaması | *Acinetobacter* kendi varyansı | Daha geniş önseller | **A** | [ ] A  [ ] B  [ ] C |
| Ö-3 | Dondurma | Parametreler keşif 2005–2014'ten, sabit | Her yıl yeniden | Bütün ülkelerden | **A** | [ ] A  [ ] B  [ ] C |
| Ö-4 | z hesabı | Parçacık süzgeci, 200 çekiliş karışımı | Her yıl Stan | PIT z'si | **A** | [ ] A  [ ] B  [ ] C |
| Ö-5 | "İyi model" testleri | Ülke kümeli; taslak 5.3 | + Christoffersen şart | Seri başına | **A** | [ ] A  [ ] B  [ ] C |
| Ö-6 | Panel Chow | Taban 2015–(T−1), CR2 | + eğitim yılları | Klasik χ² | **A** | [ ] A  [ ] B  [ ] C |
| Ö-7 | Yakınsama | R̂ < 1,01, ESS > 400, 0 ıraksama; yedek yazılı | Gevşek eşikler | — | **A** | [ ] A  [ ] B |

## 4. Bu kararlardan sonra 6d'de kalanlar
1. Kararların taslağa işlenmesi ve `[Ö-n]` işaretlerinin kaldırılması.
2. **Ek C · olay listesi:** Liste 5 kuralını uygulayan betik (yalnız metaveri). Önce sana gösterilir, onayınla çalıştırılır.
3. **Ek D:** çoklu evrenin geçerli birleşimleri (hesap değil, kural uygulaması).
4. **`AMR` paketiyle Liste 1 kontrolü** (kilitten önce; betik önce sana gösterilir).
5. **Senin taslağı baştan sona okuman** ve son düzeltmeler. Ardından 6e (kilit).
