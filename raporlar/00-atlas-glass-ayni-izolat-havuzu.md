# Yan deney raporu · GLASS'ın AB/AEA verisi ATLAS ile aynı izolat havuzundan mı geliyor?

Tarih: 8 Aralık 2026. Bu deney ana kurgudan (ön kayıt, H1–H3) bağımsızdır ve onu etkilemez. Yalnız paydalar (test edilen izolat sayıları) kullanıldı; direnç değerleri (R, %R) okunmadı ve raporlanmadı.

---

## Bölüm 0 · Belgeler ve payda karşılaştırması

### 0.1 Soru
Ana kurguda kaynak kararı için şu iddia kullanıldı: "AB/AEA ülkelerinde ATLAS ve GLASS büyük olasılıkla aynı izolatları sayıyor; ikisini havuzlamak aynı izolatları iki kez saymak olur." Bu bölüm iddiayı önce belgelerle, sonra sayılarla sınar.

### 0.2 Belgelerden edinilen bilgi

| # | Bilgi | Kaynak | Yer |
|---|---|---|---|
| B1 | ECDC, EARS-Net verisini DSÖ Avrupa Bölge Ofisi aracılığıyla GLASS'a iletir. | ECDC, *Antimicrobial resistance in the EU/EEA (EARS-Net), Annual epidemiological report 2024* | Yöntem bölümü |
| B2 | GLASS'a veri sağlayan ülkelerin bir kısmı birey düzeyindeki veriyi destekleyici ağlara (CAESAR, **EARS-Net**, ReLAVRA) gönderir. | WHO, *GLASS manual for AMR surveillance in common bacteria causing human infection*, 2023 (`kaynaklar/WHO-GLASS-manual-2023.pdf`) | s. 27 |
| B3 | Avrupa Bölgesi verileri GLASS'a **CAESAR ağı ve ECDC'nin EARS-Net ağı aracılığıyla** katkılanmıştır; Avrupa Bölgesi verisi **DSÖ Avrupa ve ECDC tarafından birlikte toplanıp doğrulanmıştır**. | WHO, *Global antibiotic resistance surveillance report 2025* (`kaynaklar/WHO-GLASS-report-2025.pdf`) | Teşekkür bölümü |
| B4 | EARS-Net ve CAESAR, kan dolaşımı ve merkezi sinir sistemi (BOS) enfeksiyonları için ulusal AST sonuçlarını raporlar; **raporda yalnız kan dolaşımı verisi kullanılmıştır**. | WHO 2025 raporu | Bölüm 2, dipnot 3 |
| B5 | Birleşik Krallık'ın kendi ulusal irtibat kişileri listelenmiştir; 2023 ulusal kan dolaşımı verisi ayrı bir notla yayımlanmamıştır. | WHO 2025 raporu | Teşekkür; Ek tablo notları |
| B6 | EARS-Net kitlesi: duyarlılık testi yapılmış bütün kan ve/veya BOS izolatları; yıl × hasta × mikroorganizma başına ilk izolat; grup düzeyinde "en dirençli" kuralı. | ECDC, *EARS-Net reporting protocol 2025* | Vaka tanımı; "Data analysis" |
| B7 | GLASS: her ilaç ayrı raporlanır; dönem × hasta × **örnek türü** × patojen başına ilk izolat; kan ve BOS aynı gün aynı patojense yalnız BOS. | WHO GLASS el kitabı 2023 | Tablo 7.2; Bölüm 9.5 |

**Belgelerden çıkan beklenti.** B1–B4 doğruysa GLASS'ın AB/AEA kan verisi, EARS-Net'in kan + BOS izolat havuzunun kan kesitidir. O zaman aynı ülke–yıl–patojen için:
- GLASS'ta bir ilacın paydası, ATLAS'taki grubun paydasından **küçük ya da ona eşit** olmalıdır (BOS izolatları GLASS'ta yok; grup paydası gruptaki herhangi bir ilaçla test edilen izolatları sayar).
- Fark küçük olmalıdır (BOS izolatları kan izolatlarına göre azdır).
- Oran yaklaşık 1'de, 1'in hemen altında toplanmalıdır.

B5, Birleşik Krallık'ın 2020 sonrası GLASS verisinin EARS-Net dışından geldiğini düşündürür; bu ülke ATLAS'ta 2019'da bittiği için karşılaştırmaya yalnız 2018–2019 girer.

### 0.3 Yöntem
Betik: `scripts/00_glass_atlas_payda.R` · Çıktılar: `output/00_payda/` · Tohum: 20261208 · Ham dosyaların SHA-256'sı doğrulandı.

- **ATLAS paydası:** `Indicator = "Total tested isolates"`, 2018–2024, AB/AEA + UK (ISO2 → ISO3; EL → GRC, UK → GBR).
- **GLASS paydası:** `InterpretableAST`, `Specimen = BLOOD`, 2018–2024, AB/AEA + UK. S. aureus GLASS'ta yalnız SDG etiketiyle bulunduğu için SDG satırları dışlanmadı.
- **Eşleme** (EARS-Net Tablo 9 ile GLASS Tablo 7.2'de ortak ilaçlar; `output/00_payda/01_esleme.csv`):

| ATLAS grubu | GLASS ilaçları |
|---|---|
| E. coli / K. pneumoniae · Florokinolonlar | Siprofloksasin, levofloksasin |
| E. coli / K. pneumoniae · 3. kuşak sefalosporinler | Sefotaksim, seftriakson, seftazidim |
| E. coli / K. pneumoniae · Karbapenemler | İmipenem, meropenem |
| Acinetobacter · Karbapenemler | İmipenem, meropenem |
| Acinetobacter · Aminoglikozitler | Gentamisin |
| Acinetobacter · Florokinolonlar | Siprofloksasin, levofloksasin |
| S. aureus · MRSA | "Methicillin resistance" |
| S. pneumoniae · Penisilinler | Penisilin G |

- **Karşılaştırılan büyüklük:** her ülke–yıl–grup hücresinde oran = (GLASS'ta gruptaki ilaçların **en büyük** paydası) / (ATLAS grup paydası).
- Test yapılmadı; yalnız betimsel özet.

### 0.4 Sonuçlar

**Kapsam** (`04_kapsam.txt`)
| | Hücre |
|---|---|
| ATLAS'ta eşlenebilir gruplar (ülke × yıl × grup) | 2 261 |
| GLASS'ta karşılığı olan | 1 219 |
| **Eşleşen** | **1 169** |
| Yalnız ATLAS'ta (GLASS'ta olmayan 10 ülke, BEL ve DNK'nin 2018–2019'u, Acinetobacter florokinolon) | 1 092 |
| Yalnız GLASS'ta (hepsi GBR 2020–2024) | 50 |

Eşleşen hücreler Acinetobacter florokinolon için çıkmadı (GLASS'ta bu ülkelerde karşılık yok); kalan 10 grup ve 21 ülke eşleşti.

**Oranın dağılımı** (`05_ozet_sinif.csv`, n = 1 169)
| Sınıf | Hücre | Pay |
|---|---|---|
| Tam eşit | 284 | %24,3 |
| 0,95–1 (GLASS biraz küçük) | 440 | %37,6 |
| < 0,95 | 307 | %26,3 |
| 1–1,05 (GLASS biraz büyük) | 16 | %1,4 |
| > 1,05 | 122 | %10,4 |

**Grup bazında** (`06_ozet_patojen_grup.csv`)
| ATLAS grubu | Hücre | Tam eşit | Medyan oran | %10 | %90 |
|---|---|---|---|---|---|
| Acinetobacter · Aminoglikozitler | 104 | 24 | 0,979 | 0,723 | 1,000 |
| Acinetobacter · Karbapenemler | 111 | 28 | 0,988 | 0,928 | 1,095 |
| E. coli · Karbapenemler | 118 | 25 | 0,999 | 0,945 | 1,131 |
| E. coli · Florokinolonlar | 118 | 37 | 0,999 | 0,927 | 1,019 |
| E. coli · 3. kuşak sefalosporinler | 118 | 15 | 0,987 | 0,826 | 1,128 |
| K. pneumoniae · Karbapenemler | 118 | 30 | 0,999 | 0,958 | 1,103 |
| K. pneumoniae · Florokinolonlar | 118 | 38 | 0,998 | 0,931 | 1,011 |
| K. pneumoniae · 3. kuşak sefalosporinler | 118 | 17 | 0,983 | 0,846 | 1,098 |
| S. aureus · MRSA | 136 | 40 | 0,913 | 0,214 | 1,000 |
| S. pneumoniae · Penisilinler | 110 | 30 | 0,982 | 0,727 | 1,000 |

**Yıl bazında** (`08_ozet_yil.csv`): medyan oran 2018–2022'de 0,996–1,000, 2023'te 0,983, 2024'te 0,987; tam eşit hücre payı 2023–2024'te düşüyor (22/187, 18/196).

**Ülke bazında** (`07_ozet_ulke.csv`): medyan oran 21 ülkenin 19'unda 0,95–1,00 arasında; BEL 0,942, MLT 1,069. Tam eşitlik en sık LUX (42/49), SWE (35/61), LTU (26/61), CZE (25/61), HRV (22/61).

**GLASS'ın ATLAS'tan büyük olduğu hücreler (oran > 1,05; 122 hücre)**: MLT 40, FIN 22, DNK 18, LVA 17, CYP 10, GRC 9, AUT 6. Gruplara ve yıllara dağılmış (en çok 2019: 32).

### 0.5 Yorum
1. **Belgeler ve sayılar aynı yönde.** Eşleşen hücrelerin %62'sinde GLASS paydası ATLAS'a eşit ya da en çok %5 küçük; dörtte birinde birebir eşit. Grup medyanları 0,98–1,00. Bağımsız iki örneklemde bu kadar çok birebir eşit payda beklenmez. Veri, **GLASS'ın AB/AEA kan verisinin EARS-Net izolat havuzundan türetildiği** iddiasıyla uyumludur.
2. **1'in altındaki sapma beklenen yönde.** GLASS'ta BOS izolatları yok (B4, B7) ve tek ilaç paydası grup paydasından büyük olamaz. MRSA'daki daha büyük sapma (medyan 0,913) ATLAS'ın MRSA tanımının (FOX → OXA → işaretçiler → PCR) GLASS'ın tek göstergesinden geniş olmasıyla açıklanabilir; doğrulanmadı.
3. **1'in üstündeki %10 açıklanmamış.** Saf "alt küme" modeli bunu öngörmez. Olası nedenler (doğrulanmadı): GLASS'ın örnek türü bazında tekilleştirmesi (aynı hasta kan ve BOS'ta ayrı sayılabilir), ülkenin GLASS'a ayrıca ya da farklı sürümle göndermesi, revizyonlar. Yedi ülkede yoğunlaşması ülkeye özgü bir veri akışına işaret eder.
4. **Sonuç.** "GLASS'ın AB/AEA kan verisi ATLAS'tan bağımsız bir örneklem değildir; aynı izolat havuzunun kan kesitidir" ifadesi belgeyle ve paydalarla desteklenir. Birebir kopya değildir: %10 hücrede GLASS daha büyük, %26'sında %5'ten fazla küçük. Bu nedenle iki kaynağı havuzlamak aynı izolatların büyük bölümünü iki kez saymak olur.

### 0.6 Sınırlılıklar
- Yalnız paydalar karşılaştırıldı; aynı izolatların aynı S/I/R sonucunu taşıdığı gösterilmedi.
- Grup–ilaç eşlemesi tam değil (ör. ATLAS karbapenem grubu yalnız IPM, MEM; GLASS'ta ETP, DOR de var ama eşlemeye alınmadı).
- Oran > 1,05 hücrelerinin nedeni belgelerden doğrulanamadı.
- Belgeler aktarımın ülke ülke kaynağını vermiyor.

---

## Bölüm 1 · Verilerin kullanımı ve GLASS tekrarının kapsamı

Tarih: 8 Aralık 2026. Bölüm 0'ın bulguları ve kullanıcı kararıyla belirlendi. Dayanak: Rehber 02 Aşama 2a, K1-c; Rehber 01 B9, B10.

### 1.1 Hangi veri, hangi kısım, hangi amaç
| Veri | Kullanılan kısım | Rol | Gerekçe |
|---|---|---|---|
| **ATLAS** (ECDC, EARS-Net) | AB/AEA + UK; kan ve BOS; tekil patojen–grup hücreleri (R, I, S, N); eğitim 2017 öncesi, test 2017–2025 | **Ana veri.** Bütün hipotezler (H_A, H1, H2, H3, H_D) burada sınanır | Hedef kitleyle örtüşen tek kaynak; 26 yıl; S/I/R sayımları; 2017 öncesini kapsayan tek kaynak |
| **GLASS, AB/AEA dışı** | 56 ülke; kan (Specimen = BLOOD); 2018–2024; tek ilaç düzeyi, ATLAS gruplarına temsilci ilaçla eşlenir | **Ayrı kitle; tekrar.** Ana analiz değiştirilmeden uygulanır; etkinin yönü ve büyüklüğü karşılaştırılır | Farklı ülkeler, ağlar, kılavuzlar (EUCAST ya da CLSI) → farklı evren (Rehber 02, 2a); bağımsız tekrar (K1-c) |
| **GLASS, AB/AEA** | 21 ülke; kan; 2018–2024 | **Yalnız uyum kontrolü**; ana analize ve tekrara girmez | Bölüm 0: ATLAS'la aynı izolat havuzunun kan kesiti; havuzlamak aynı izolatları iki kez saymak olur |
| **GLASS, UK 2020–2024** | 50 hücre | Kullanılmaz (ATLAS'ta karşılığı yok; AB/AEA tanımı dışında kalan ayrı akış) | Bölüm 0.4 |
| **GLASS, kan dışı örnekler** | İdrar, dışkı, ürogenital | Kullanılmaz | Hedef kitle kan/BOS invazif izolatlar |
| Emons, ResistanceMap | — | Duyarlılık (tanım I + R'ye eşitlenerek) | Ayrı bölümde ele alınacak |
| GLASS eski derleme | — | Yalnız revizyon kontrolü | Ek 1, E1.9 |

### 1.2 GLASS (AB/AEA dışı) tekrarında hangi hipotezler sınanır?
| Hipotez | Tekrar | Gerekçe |
|---|---|---|
| **H_A** (model 2017 sonrası bozuldu) | **Sınanmaz** | GLASS'ta 2017 öncesi veri yok; model geçmişte kurulup sonraki yıllarda sınanamaz |
| **H1** (EUCAST standart değişikliği) | **Sınanmaz** | (1) AB dışı ülkelerin bir kısmı CLSI kullanır; EUCAST 2019 geçişi bu ülkeler için müdahale değildir, etkilenen / etkilenmeyen çift tanımı geçersizleşir. (2) Geçiş öncesi yalnız 2018 var; ön trend ve plasebo yıllar (2014, 2015) kurulamaz. (3) H1'in ayırt edici izi olan I payı GLASS dosyasında yok (yalnız R ve payda) |
| **H2** (COVID) | **Sınanır** | Dönemler kurulabilir: 2018–2019 öncesi, 2020–2021 nabız, 2022–2024 sonrası. Ülke–yıl COVID yükü dünya için de elde edilebilir; hastane kaynaklı patojenler (Acinetobacter, K. pneumoniae) GLASS'ta var |
| **H3** (ayrışma) | **Sınanır (sınırlı)** | Seriler en fazla 7 yıl; kalıcılık elemesi (≥ 2 yıl) dar uygulanır; küresel ayrışma varyansı testi yapılabilir |

### 1.3 Tekrarın kuralı (ön kayda yazılacak)
- ATLAS'ta kilitlenen model, test ve karar kuralı değiştirilmeden uygulanır.
- "Tekrar tuttu" ölçütü: aynı yön **ve** güven aralıklarının örtüşmesi (kesin ölçüt ön kayıtta belirlenir).
- Tekrar tutmazsa bulgu Avrupa'ya ya da EARS-Net ölçüm sistemine özgü olabilir diye raporlanır.
- Sınırlılık: GLASS'ta ülke sayısı 2018'de 65'ten 2024'te 85'e çıkıyor; kompozisyon değişimi (H_D) tekrar analizinde de kontrol edilir (Rehber 01 B10).

### 1.4 GLASS ilaçlarının ATLAS gruplarına benzetilmesi
- **Tam benzetme yapılamaz.** ATLAS grup değeri izolat düzeyinde kurulur: izolat gruptaki herhangi bir ilaca R ise grupta R sayılır (EARS-Net protokolü 2025, "R → I → S" önceliği). GLASS her ilacı ayrı toplu sayımla verir (el kitabı Tablo 7.2) ve aynı izolat birden çok ilaca test edilir. İzolat düzeyi veri olmadan yalnız sınırlar bilinir: grubun dirençli sayısı en dirençli ilacın R'sinden az, ilaçların R toplamından fazla olamaz.
- **Yaklaşık benzetme iki yolla yapılabilir:**
  1. **Temsilci ilaç:** her grup için bir ilaç. GLASS el kitabı karbapenem için imipenem ya da meropenemi önerir (Tablo 7.2, dipnot c).
  2. **En dirençli ilaç:** gruptaki ilaçlardan direnci en yüksek olan. ATLAS'ın "en dirençli sonuç" kuralına en yakın yaklaşımdır; grup değerini olduğundan biraz düşük gösterir.
- Aynı gruptaki ilaçlar arasında çapraz direnç yüksektir (ör. siprofloksasin–levofloksasin, sefotaksim–seftriakson); fark küçük beklenir ama varsayılmaz, ölçülür.
- **Ölçüm:** AB/AEA ülkelerinde aynı hücre iki kaynakta da var; yaklaşımın ATLAS grup değerine ne kadar yaklaştığı orada ölçülür. Ölçüm direnç değerlerine baktığı ve test dönemine (2018–2024) düştüğü için **ön kayıttan sonra**, uyum kontrolünün içinde yapılır. Hangi yolun (temsilci ya da en dirençli) birincil olacağı ön kayıtta yazılır.

### 1.5 Enfeksiyon tipi: kaldırılmaz, kana sabitlenir
- **ATLAS'ta enfeksiyon tipi sütunu yoktur çünkü tanım gereği sabittir:** EARS-Net yalnız kan ve/veya BOS izolatlarını alır (EARS-Net protokolü 2025, vaka tanımı). ATLAS'taki her satır invazif enfeksiyondur (kan dolaşımı enfeksiyonu ya da menenjit).
- **GLASS'ta `InfectionType` ve `Specimen` aynı bilgiyi taşır** (kan, idrar, dışkı, ürogenital). El kitabı bunları ayrı vaka tanımlarıyla ayrı kitleler olarak tanımlar (Tablo 7.2) ve tekilleştirmeyi örnek türü başına yapar (Bölüm 9.5).
- **Hepsini kaldırıp birleştirmek iki hata üretir:**
  1. Kitle karışır: idrar yolu enfeksiyonları büyük ölçüde toplum kökenlidir, direnç düzeyleri kandan farklıdır (Rehber 02, Aşama 2a: GLASS içindeki örnek türleri ayrı kitlelerdir; ATLAS'la yalnız kan karşılaştırılır).
  2. Aynı hasta birden çok kez sayılır: aynı hastanın kan ve idrar izolatı GLASS'ta ayrı ayrı yer alır.
- **Karar:** GLASS yalnız `Specimen = BLOOD` ile kullanılır; bu, ATLAS'ın sabit tanımını GLASS'ta kurmaktır.
- **Ayrıntılar:**
  - BOS: ATLAS'ta kanla birlikte sayılır; bizim GLASS dosyasında BOS yok. Fark küçüktür (Bölüm 0); sınırlılık olarak yazılır.
  - SDG satırları bir enfeksiyon tipi değil, kan verisinin etiketidir (hepsi `Specimen = BLOOD`). **S. aureus** yalnız SDG altında bulunduğu için tutulur. **E. coli 3. kuşak sefalosporin** SDG satırı, tek ilaç satırlarıyla (sefotaksim, seftriakson, seftazidim) aynı izolatları sınıf düzeyinde içerdiği için onlarla birlikte sayılmaz; hangisinin kullanılacağı 1.4'teki kurala göre belirlenir.
