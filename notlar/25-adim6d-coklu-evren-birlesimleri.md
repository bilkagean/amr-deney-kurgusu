# 6d · Çoklu evrenin geçerli birleşimleri (ön kayıt Ek D taslağı)

*Karar belgesi · 10.12.2026 · Hiçbir hesap yapılmadı. Bu belge, kararlaştırılmış çatalları sayar ve uyum kurallarını uygular.*

---

## 1. Önce terimler

| Terim | Anlamı |
|---|---|
| **Çoklu evren** | Makul analiz seçeneklerinin bütün geçerli birleşimlerinde analizin tekrarlanması. Birincil analizin yerini almaz; sonucun seçimlere ne kadar bağlı olduğunu gösterir (Rehber 02, C14) |
| **Çatal** | Savunulabilir alternatifi olan ve sonucu değiştirebilecek bir analiz kararı (ör. küçük N eşiği) |
| **Düzey** | Bir çatalın seçenekleri (ör. "yok / N ≥ 20 / iki yılda da N ≥ 30") |
| **Birleşim** | Her çataldan birer düzey seçilerek kurulan tek bir analiz |
| **Uyum kuralları (C12)** | Rehberin bazı yöntem ve birim birleşimlerini geçersiz sayan kuralları. Ör. makalenin değişim çifti birimiyle farkların farkı kurulmaz |
| **Eşdeğer olmayan seçenek** | Biri açıkça daha kötü olan seçenek. Rehber (Del Giudice ve Gangestad) bunların evrene konmamasını ister, yoksa iyi bir bulgu "sağlamsız" görünür |

---

## 2. Kararlaştırılmış çatallar (5. adım Karar 6A; `notlar/12`)

| Hipotez | Çatal 1 | Çatal 2 | Çatal 3 | Çatal 4 | Elemeden önce |
|---|---|---|---|---|---|
| Bozulma (H_A) | Test başlangıcı: 2017 / 2019 / 2020–2021 hariç | Küçük N: yok / N ≥ 20 / iki yılda da N ≥ 30 | Kompozisyon: yok / log N / olaylı ülke–yıllar dışarıda | Uç değişim: kalın kuyruklu hata / uç ülke–yıllar hariç | 3 × 3 × 3 × 2 = **54** |
| H1 | Yöntem: kademeli farkların farkı / karma model etkileşimi / makalenin ayrı parametreleri | Yanıt: z² / logit düzey | Kompozisyon (3) | Test başlangıcı (3) | 3 × 2 × 3 × 3 = **54** |
| H2 | COVID göstergesi: Eurostat / ECDC yoğun bakım | COVID dönemi: 2020–2021 / 2020–2022 | Kompozisyon (3) | Yanıt: z² / logit düzey | 2 × 2 × 3 × 2 = **24** |
| H3 | Ayrışma tanımı: eğim / kırılma / ortak hareketten kopma | Küçük N (3) | Kompozisyon (3) | Uç değişim (2) | 3 × 3 × 3 × 2 = **54** |
| GLASS tekrarı | Eşleme: temsilci / en dirençli ilaç | — | — | — | **2** |
| **Toplam** | | | | | **188** |

Her hipotezde birincil birleşim tek bir hücredir. Örneğin bozulmada: 2019 ve 2020 (Holm) · küçük N yok · kompozisyon yok · kalın kuyruklu hata.

---

## 3. Kuralların uygulanması

### 3.1 Kurallarla kendiliğinden çıkanlar (karar değil, uygulama)

| Hipotez | Çıkan birleşimler | Kural | Sayı |
|---|---|---|---|
| H1 | "Makalenin ayrı parametreleri" yönteminde yanıt çatalı | C12, kural 1: makalenin yolu kendi birimiyle (yıllar arası değişim çifti, Var(d)) çalışır; z² ve logit düzey yanıtları bu yöntemde tanımlı değil. Yanıt çatalı bu yöntemde tek düzeye iner | 54 → 45 (9 çıkar) |

### 3.2 Kararlaştırılması gereken üç nokta

Çatalları ön kayda yazarken üç tutarsızlık gördüm. Hepsi, 5. adımda çatallar seçildikten sonra verilen kararlardan (Ö-3A dondurma, Paket 4'ün H1 penceresi) doğuyor.

#### Ç-1 · H1'in "test başlangıcı" çatalı

**Sorun.**
- H1'in birincil analizi 2015–2025 penceresini kullanıyor: öncül yıllar 2015–2017, ön trend testi bunlarla (ön kayıt 7.3).
- Ama çatalın düzeyleri "2017 / 2019 / 2020–2021 hariç". Birincil pencere bu düzeylerin hiçbiri değil.
- "2019 başlangıç" düzeyinde 2019 kohortunun hiç öncül yılı kalmaz; ön trend testi ve farkların farkı kurulamaz.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | H1 için çatalın adı "pencere" olur, düzeyleri: **2015–2025** (birincil) / **2017–2025** (makalenin test başlangıcı) / **2020–2021 hariç** (COVID yılları dışarıda). "2019 başlangıç" H1'de uyumsuz sayılır | ✓ C14: "eşdeğer olmayan seçenekleri evrene koyma"; öncül yılı olmayan bir farkların farkı geçerli değil | Birincil analiz evrenin içinde. H1'in her yönteminde 3 düzey kalır |
| **B** | Düzeyler aynen kalır; "2019" düzeyindeki birleşimler uyumsuz diye elenir; birincil pencere (2015–2025) evrenin dışında kalır | ~ | Evrende 2 düzey; birincil analiz spesifikasyon eğrisinde işaretlenemez |

**Önerim: A.**

#### Ç-2 · Makalenin modeli ve "log N" kompozisyon düzeyi

**Sorun.** Makalenin varyans modelinde (Var(d) = s + c · h · (p₀q₀)^β) izolat sayısı zaten s teriminde, binom örnekleme hatası olarak duruyor. Bu modele ayrıca "log N kovaryatı" eklemenin karşılığı yok.

| | Ne yapılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | "Makalenin modeli × log N" uyumsuz sayılır; makalenin modelinde kompozisyon çatalı "yok / olaylı ülke–yıllar dışarıda" | ✓ C12 ve C14: tanımsız birleşim evrene girmez | Makalenin modeli 2 × 3 = 6 birleşim |
| **B** | log N, makalenin değişim karelerine ek bir regresyon terimi olarak eklenir | ~ Makalenin modelinin değiştirilmiş bir sürümü; artık "makalenin modeli" değil | 9 birleşim; köprü karşılaştırması bulanıklaşır |

**Önerim: A.**

#### Ç-3 · "Uç ülke–yıllar"ın tanımı

**Sorun.**
- Çatalın düzeyi "uç ülke–yıllar hariç", ama "uç" hiçbir yerde tanımlanmadı.
- 4. adımda en büyük standartlaştırılmış değişimler beş ülkede toplanıyordu (`D7`; 5. adım Karar 6). Çatalın gerekçesi buydu.
- Ayrıca H3'ün küresel testi bir GLMM. Bu modelde "kalın kuyruklu hata" yok; H3'te bu düzey yalnız "birincil (uçlar dahil)" anlamına gelir.

| | Ne yapılır | Rehbere göre | Betimsel veriye göre | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Bir ülke–yılda en az 2 hücrede \|z\| ≥ 4 varsa o ülke–yıl "uç" sayılır ve bütün serileriyle dışarıda kalır. z, temel modelden gelir (Ö-4A). H3'te düzeyler "uçlar dahil / uç ülke–yıllar hariç" diye adlandırılır | ~ Rehber yalnız "uç değişimlere dayanıklılık" ister, ölçü vermez | ✓ Uçlar ülke düzeyinde toplanıyor (`D7`): ülke–yıl birimi bu deseni hedefler. Normal dağılımda \|z\| ≥ 4 yaklaşık 16.000'de 1'dir; iki hücre şartı tek bir rastlantısal ucu dışarıda bırakmaz | Ölçüt önceden ve z'ye dayalı. Kaç ülke–yılın çıkacağı ancak z hesaplanınca belli olur ve raporlanır |
| **B** | Hücre düzeyinde: \|z\| ≥ 4 olan hücreler tek tek dışarıda | ~ | ~ Ülke düzeyindeki toplanmayı hedeflemez | Daha az veri kaybı; ama çatalın adındaki "ülke–yıl" anlamı kaybolur |
| **C** | Her serinin z²'sinin en üst %1'i dışarıda | ~ | ~ Her seriden zorunlu olarak uç çıkarır | Uç olmayan serilerden de veri atar |

**Önerim: A.**

---

## 4. Önerilerin hepsi seçilirse geçerli birleşimler

| Hipotez | Geçerli birleşim | Hesap |
|---|---|---|
| Bozulma | **54** | Uyumsuz birleşim yok. "Test başlangıcı" düzeyleri: 2017 (T = 2017 tek Chow testi, taban 2015–2016) / 2019 ve 2020 (birincil, Holm) / 2020–2021 hariç (T = 2019, COVID yılları dışarıda) |
| H1 | **42** | Farkların farkı 2 × 3 × 3 = 18 · karma model etkileşimi 2 × 3 × 3 = 18 · makalenin modeli 1 × 2 × 3 = 6 (Ç-1A, Ç-2A, 3.1) |
| H2 | **24** | Uyumsuz birleşim yok |
| H3 | **54** | Uyumsuz birleşim yok (Ç-3A ile düzey adı değişir, sayı değişmez) |
| GLASS | **2** | |
| **Toplam** | **176** | (elemeden önce 188) |

**"Sağlam" kuralı** (Paket 5, 5.4A) her hipotezde kendi geçerli birleşimleri üzerinden işler: ≥ %90'ında aynı yön ve ≥ %50'sinde anlamlı. Örneğin H1'de 42 birleşimin en az 38'inde aynı yön ve en az 21'inde anlamlılık.

**Evrende hangi kestirici:** hızlı kestiriciler (karma model, sabit etkili panel). z² yanıtı temel modelden bir kez hesaplanır ve evrenin her birleşiminde aynı z'ler kullanılır. Bayesçi model yeniden çalıştırılmaz (rehber: "ağır modeller çatal değil").

---

## 5. Karar formu

### Ç-1 · H1'in "test başlangıcı" çatalı
Önerim: **A** (pencere: 2015–2025 / 2017–2025 / 2020–2021 hariç)
- [ ] A
- [ ] B

### Ç-2 · Makalenin modeli × log N
Önerim: **A** (uyumsuz sayılır)
- [ ] A
- [ ] B

### Ç-3 · "Uç ülke–yıllar"ın tanımı
Önerim: **A** (en az 2 hücrede |z| ≥ 4 olan ülke–yıl)
- [ ] A
- [ ] B
- [ ] C

Kararlardan sonra ön kayıt taslağının Ek D'si ve Bölüm 12'nin çatal tablosu bu belgeye göre doldurulur.
