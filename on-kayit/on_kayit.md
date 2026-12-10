# Ön kayıt: Avrupa'da antimikrobiyal direnç serilerinde yıllar arası değişkenliğin yapısı — standart değişikliği, COVID ve ülke ayrışması

**Durum: KİLİTLİ.** Sürüm 1.0 · kilit 10.12.2026 23:23 (Bölüm 0). Kilitten sonraki her değişiklik Bölüm 15'teki usulle yapılır.
- 0.2: temel modele rehberin eğilim terimi eklendi; "iyi model" kuralında Kupiec ve Christoffersen koşul oldu (`notlar/23`, 2. sürüm).
- 0.3: Ö-1–Ö-7 karara bağlandı (hepsi A; `notlar/23` Bölüm 5); keşifsel 2026–2027 tahmini eklendi (Bölüm 16).
- 0.4: olay listesine temsiliyet değişimi ve kan kültürü sıçraması eklendi; H3'ün "tanım adayı" sınıfına standart olayları eklendi (`notlar/24` Bölüm 7: E1–E3).
- 0.5: olay etkisi analizi ikincil analiz olarak eklendi (Bölüm 10; `notlar/24` Bölüm 6–7).
- 0.6: bütün hesaplar Google Cloud'da; buluta giden veri aşamaya bağlı (Bölüm 11; `notlar/21` Bölüm 11.2).
- 0.7: çoklu evrenin geçerli birleşimleri karara bağlandı (Ç-1 A, Ç-2 B, Ç-3 A; `notlar/25` Bölüm 6): Bölüm 12 ve Ek D dolduruldu; 179 birleşim.
- 0.8: bu çalışmaya özgü kurallar her zaman değiştirilebilir (Bölüm 15); temel model geçemezse keşif verisiyle model düzeltme döngüsü, otomatik keşifsel yok (Bölüm 5.4) (`notlar/27` Bölüm 4).
- 0.9: H1 ve H2'de z² ve logit düzey birlikte birincil (karar "c"; `notlar/28`); `notlar/29`'un 15 kararı işlendi (Bölüm 7, 8, 11, 12, Ek D); `AMR` kontrolünün ve logit etki büyüklüklerinin sonuçları eklendi (Bölüm 3.5, 11); Ek A ve Ek B dolduruldu.
- 1.0: kilit (6e).

Bu metin kilit anında (6e) `00-onkayit/on_kayit.md` olarak kopyalanır. Kopyalama kullanıcının o ana ait açık izniyle ve bir kez yapılır (CLAUDE.md'ye tek seferlik istisna, `output/sapmalar.md`'de kayıtlı). Ardından SHA-256 özeti ve tarih alınır, git etiketi konur. Kilitten sonra yalnız bu metindeki hipotezler, testler, α değerleri ve karar kuralları uygulanır. Her sapma gerekçesiyle `output/sapmalar.md`'ye yazılır ve raporda ayrı bir tabloda verilir.

**Metinde ilk kez kesinleşen noktalar** (temel modelin denklemleri ve önselleri, dondurma, z'nin hesabı, "iyi model" ve panel Chow testlerinin işlemsel tanımı, yakınsama kuralı) `notlar/23`'te seçenekleriyle soruldu ve 10.12.2026'da karara bağlandı (Ö-1–Ö-7, hepsi A).

**Dayanak belgeler** (Ek A'da SHA-256'larıyla):
- Rehber 02, deney kurgusu rehberi (Aşama 0–4, H1–H3, H_D, benzetim, çoklu test, Ek A–C);
- Rehber 01, istatistiksel çıkarım rehberi;
- R kılavuzu;
- karar belgeleri: `notlar/10`, `11`, `12`, `13`, `14`, `16`, `19`, `20`, `21`, `22`, `23`, `24`, `25`, `27`, `28`, `29`;
- kurgu belgesi `DENEY-KURGUSU.md`.

---

## 0. Kilit bilgisi (6e'de doldurulur)

| Öğe | Değer |
|---|---|
| Kilit tarihi | 10.12.2026 23:23 |
| `on_kayit.md` SHA-256 | Dosyanın kendi özeti kendi içine yazılamaz: `on-kayit/KILIT.txt`, git etiketinin mesajı ve `output/sapmalar.md` |
| `renv.lock` SHA-256 | `6bf842b7c79422c87ba4dbe0b0d706dba8e3d332cbb84ff4b62acba6f6fc6f15` (10.12.2026) |
| Git etiketi | `onkayit-v1.0` |
| OSF | Yok (şimdilik; `notlar/13`, Karar 5A) |

---

## 1. Amaç, sorular ve tasarım türü

**Tasarım türü: doğrulayıcı (confirmatory).** Hipotezler, testler, α ve karar kuralları sonuçlar görülmeden yazılmıştır.

**Araştırma soruları:**
- **H_A (ön koşul):** 2017 öncesi verilerle kurulan temel tahmin modeli, belirli bir yıldan sonra belirgin biçimde daha kötü tahmin ediyor mu?
- **H1:** Ölçüm standartlarındaki değişiklik (EUCAST v9.0, 2019; EARS-Net 2020 grup tanımı), tahmin modelini yalnız etkilenen ilaç–bakteri gruplarında bozdu mu?
- **H2:** COVID'in tahmin hatasına etkisi var mı ve COVID yüküyle artıyor mu (doz-yanıt)?
- **H3:** Bazı ülkeler bazı serilerde Avrupa ortak yörüngesinden, örnekleme hatası ve ortak aşırı yayılımın açıklayamayacağı kadar ve kalıcı biçimde ayrıştı mı?
- **H_D (zorunlu rakip açıklama):** Raporlayan ülke, laboratuvar ve test hacmindeki değişim (kompozisyon). H1, H2 ve H3'ün her biri bu rakibe karşı sınanır.

**Rapor dili:** "kanıtlandı" denmez. Desteklenen hipotez için "verilerle uyumlu ve rakip açıklamalar dışlandı" denir. Eşdeğerlik gösterilemezse "etki yok" değil, "sonuç belirsiz" denir.

---

## 2. Ön kaydın yeri ve körlük beyanı

**Kayıtlı sapma.** Rehber 02 ön kaydı en başa koyar. Bu çalışmada ön kayıt 6. adımdadır. Gerekçe ve araştırmacı beyanı: `DENEY-KURGUSU.md` Bölüm 2.

**Doğrulayıcılığın koşulu.** Kilitten önceki her karar yalnız şunlara dayanır:
- yapısal bilgi (bütün veri);
- eğitim dönemi (2017 öncesi);
- keşif grubunun direnç değerleri;
- dış belgeler.

Doğrulama grubunun ve 2017–2025'in direnç değerleri kilitten önce görülmedi.

**Görülenlerin tam listesi:** `DENEY-KURGUSU.md` Bölüm 13. Bu liste bu metnin parçasıdır ve kilit anındaki hâliyle kilitlenir. Özet:
1. **Ek 1 kesitleri.** Sonuç değişkenine dokunanlar:
   - K12: NL ve DE, *P. aeruginosa* piperasilin-tazobaktam, 2016–2023;
   - K13: DE ve NL, *E. coli* aminoglikozit;
   - K10, K11, K9, K21, K22.
2. **ECDC metaverisi:** bütün ülkeler, 2015–2025.
3. **Makale ve önceki paketin bulguları** (geçersiz sayılsalar da ekipçe bilinir).
4. **Bu çalışmada direnç değerlerinin görüldüğü tek kesim:** keşif grubunun 15 ülkesi, 2000–2016.
5. **Kazayla görülen iki GLASS hücresi:** Arjantin ve Bahreyn, 2018, *Acinetobacter* amikasin.
6. **Bir olgu:** Analist doğrulama verisini görmedi; hipotezlere yol açan sonuçlar ekipçe biliniyor.

**Görülen çiftlerin dışlanması** (3. adım kuralı, `notlar/10`). NL ve DE doğrulama grubunda. Ek 1'de görülen iki çiftlerinin bu iki ülkedeki serileri **H1'in doğrulama testinde kullanılmaz**:
- *E. coli* aminoglikozit (H1'in 2020 kohortunda);
- *P. aeruginosa* piperasilin-tazobaktam (kısmen etkilenen).

Bu seriler H2, H3 ve H_D'de kalır.

---

## 3. Veri

### 3.1 Kaynaklar ve rolleri

| Veri | Dosya (SHA-256: Ek A) | Rol |
|---|---|---|
| ATLAS (ECDC Surveillance Atlas, EARS-Net) | `data/raw/atlas_official_2026-12-01.csv` | **Ana veri.** H_A, H1, H2, H3, H_D |
| GLASS, AB/AEA dışı, kan, 2018–2024 | `data/raw/GLASS_AMR_timeseries_all_2026-12-02.csv` | **Tekrar kümesi** (K1-c): H2; H3 sınırlı. H_A ve H1 sınanmaz |
| GLASS, AB/AEA (20 ülke) + Birleşik Krallık 2019 | aynı dosya | **Yalnız uyum kontrolü** (Bölüm 13.3); ana analize ve tekrara girmez |
| Emons, ResistanceMap, eski GLASS derlemesi | `data/raw/dis-veriler/` | Yalnız revizyon kontrolü (Bölüm 13.4) |
| WHO TB (drroutine); GLASS UK 2020–2024; GLASS kan dışı örnekler | — | Kapsam dışı |
| Dış listeler (EUCAST, EARS-Net, ECDC, Eurostat, DSÖ, Cassini 2019) | `data/external/turetilmis/` (SHA: Ek A) | H1, H2, H_D (Bölüm 3.5) |

### 3.2 Hedef kitle, birim, gözlem
- **Hedef kitle:** AB/AEA ülkeleri ve Birleşik Krallık'ta kan ve BOS'tan izole edilen invazif bakteriler, 2005–2025.
- **Deney birimi:** seri = ülke × patojen–ilaç grubu (26 ATLAS grubu).
- **Gözlem:** seri × yıl hücresi; R ve N sayımları (yüzde değil).
- ***S. pneumoniae* penisilin:** R / N birincil; (R + I) / N ikincil gösterge; I payı H1 için ayrıca izlenir (Paket 2, 2.1A).
- **Blok:** ülke (rastgele etki, küme); patojen (permütasyon bloğu).
- **Kovaryatlar:** log N, log laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı. Yaş ve cinsiyet tamlığı kullanılmaz.
- **Tasarım:** rastgele atamasız, bölünmüş parsel yapılı panelde yarı deneysel tasarım (ana parsel ülke; alt parsel seri ve yıl).

### 3.3 Veri kuralları
1. **Küçük ve bastırılmış hücreler** sayımlarıyla modelde kalır. "İki yılda da N ≥ 30" bir çoklu evren çatalıdır (K2).
2. **Makalenin %5–70 filtresi** birincilde yok; yalnız duyarlılık analizinde (K3).
3. Birleşik direnç grupları ve veri kalitesi satırları analiz tablosuna girmez.
4. **Metaveri doğrulanamazsa** "bilinmiyor" diye kodlanır. Yedek olarak ATLAS'ın N'i kullanılır (log N, N sıçraması kuklası; K12).
5. **Temizlenmiş tablolar:** `data/derived/atlas_hucre.csv`, `atlas_seri.csv`, `glass_hucre.csv`, `glass_seri.csv`. Betikler: `scripts/02_atlas_temizlik.R`, `02_glass_temizlik.R`. SHA-256: `data/derived/SHA256SUMS_*.txt`.
6. **Ampirik logit:** logit((R + 0,5) / (N + 1)). Yalnız logit düzey yanıtlarında ve ölçüm denetimlerinde kullanılır.

### 3.4 Özel gruplar
- ***Acinetobacter*** (3 grup; seriler en erken 2012'de başlar):
  - temel modelde var; varyansları diğer Gram-negatiflerle ortak (Ö-2A);
  - H2'de var;
  - **bozulma testi, H1 ve H3'ün birincilinde yok**, duyarlılıkta var (5. adım Karar 4A; Paket 4, 4.1A).
- **R = 0 ağırlıklı dört gösterge** (*E. coli* ve *K. pneumoniae* karbapenem, *E. faecalis* ve *E. faecium* vankomisin): binom tabanlı analizlerde (temel model, z², H3) var; logit düzey farkların farkının birincilinden çıkar, duyarlılıkta var (5. adım Karar 5A).
- **Birleşik Krallık:** eğitim döneminde keşif grubunun tam üyesi; hiçbir birincil teste girmez. Kilitten sonra keşif grubunda yapılan işlerde yalnız 2017–2019 ile yer alır (Paket 1, 1.2A).
- **Lihtenştayn:** bölme dışı (veri yalnız 2022–2025); hiçbir analize girmez.

### 3.5 Dış listeler (kilitlenir; SHA: Ek A)

| Liste | Dosya | Kural |
|---|---|---|
| 1 · Standart değişikliğinden etkilenen gruplar | `01_standart_etkilenen_gruplar.csv`, `01_standart_etkilenen_gruplar_yillik.csv` (+ `01a`, `01b`, `01c`) | **L1:** etkilenen = genel MIC kırılma noktası, I aralığı ya da EARS-Net grup tanımı değişti; kısmen = yalnız zon, ATU, yorum ya da endikasyon satırı; doz tablosu ayrı işaret, sınıfı değiştirmez. **L2:** birincil v9.0 (2019) + EARS-Net 2020; v10.0–v15.0 ikincil olaylar |
| 2 · EUCAST geçişi | `02_eucast_gecis_yillari.csv` | v9.0 ortak geçiş 2019; 2020 duyarlılık. CLSI→EUCAST tanım olayları: aday A. 2019 bileşim olayı ayrı tür (Paket 4, 4.12A, 4.13A) |
| 3 · Hastane bağlantısı | `03_hastane_baglantisi_sinifi.csv` | Cassini ve ark. 2019 (`mmc1.pdf` s. 216 + Tablo 1); HAI payı ≥ %50 → hastane; vaka-ağırlıklı birincil (20 hastane / 6 toplum) |
| 4 · COVID yükü | `04a` (Eurostat), `04b` (ECDC yoğun bakım), `04c` (DSÖ) | Eurostat aylık aşırı ölüm yüzdesinin takvim yılı ortalaması birincil. ECDC yoğun bakım duyarlılık: ≥ 40 hafta, ölçeklemesiz; Avusturya bilinmiyor (4.8A). GLASS için DSÖ yıllık P-skoru. Eksik ülke–yıl birincilden çıkar ve sayısı raporlanır |
| 5 · Metaveri | `05_metaveri_ecdc.csv` (+ `05b`, `05c`) | En yeni rapor esas; farklar ve Ek 1 çelişkileri ayrı tabloda |

**Denetim.** Listeler bağımsız ikinci çıkarım ve 260 satırlık elle denetimle denetlendi (`notlar/19`). `AMR` paketiyle Liste 1'in ek bağımsız kontrolü kilitten önce yapıldı (`scripts/06f_amr_liste1_kontrol.R`, tohum 20261213; `output/06f_amr_kontrol/`; `notlar/29`, E1). Uyuşmazlıkta EUCAST tablosu esastır.
- **Sonuç:** 286 grup × yıl hücresinin 282'sinde MIC değişikliği yargısı aynı; Liste 1'in gördüğü ama AMR'nin görmediği değişiklik yok.
- 4 hücrede yalnız AMR "değişti" diyor (*E. coli* ve *K. pneumoniae* 3. kuşak sefalosporin 2019; MRSA 2017 ve 2019). Dördü de AMR veri tabanında o yıllara ait satır bulunmamasından doğuyor (seftriakson 2015–2018 yok; sefoksitin ve oksasilin yalnız 2017–2018'de var). EUCAST tablolarında (`01c`) bu yıllarda kırılma noktası değişmemiş.
- Sayısal karşılaştırma: 280 satırın 239'u birebir aynı. 37'si yalnız yazım geleneği farkı (EUCAST'ın "S ≤ 0,001" değeri AMR'de 0,0001; 0,06 AMR'de 0,064); 4'ünde AMR'de satır yok. Gerçek değer farkı yok.
- **Liste 1 değişmedi.**

---

## 4. Zaman ve ülke ayrımı

### 4.1 Zaman (K6)
| Dönem | Yıllar |
|---|---|
| Eğitim | 2005–2014 |
| İç doğrulama dilimi | 2015–2016 |
| Test | 2017–2025 |

Tahminler **genişleyen pencereyle** yapılır: her yıl için tahmin, o seride o yıla kadarki bütün gözlemlere koşullanır. Modelin parametreleri eğitimde kestirilip dondurulur (Ö-3A).

### 4.2 Ülke bölmesi (K1-b)
**Dosya:** `output/03_bolme/k1_bolme.csv` (SHA-256 `70776325…89a1cb`).

**Kural:**
- 30 ülke, başkent boylamıyla üç bölge (Batı, Orta, Doğu) × iki büyüklük (2005–2016 toplam N, bölge medyanı) = 6 tabaka.
- Tohum: `20261208`.
- Birleşik Krallık zorla keşif grubunda; Lihtenştayn bölme dışı.

| Grup | Ülkeler |
|---|---|
| **Doğrulama (15)** | Avusturya, Bulgaristan, Çekya, Danimarka, Estonya, Finlandiya, Fransa, Almanya, İrlanda, Lüksemburg, Hollanda, Norveç, Polonya, Portekiz, Slovenya |
| **Keşif (15)** | Belçika, Kıbrıs, Yunanistan, Hırvatistan, Macaristan, İzlanda, İtalya, Litvanya, Letonya, Malta, Romanya, Slovakya, İspanya, İsveç, Birleşik Krallık |

**Birincil sonuçlar doğrulama grubundan raporlanır.** Keşif grubu şunlar için kullanılır:
- temel modelin kurulması;
- "iyi model" kuralı;
- benzetimin parametreleri;
- H3 işaretleme kuralının ayarı.

**Kuranın dengesizliği** (Paket 1, 1.1A): bölme korunur; log N her modelde kovaryattır. Birincil sonuçlar ülke ağırlıklı (her ülke eşit) duyarlılık analiziyle tekrarlanır. Dengesizlik sınırlılık olarak yazılır.

### 4.3 Güç yetmezse (yedek kural)
Benzetim, doğrulama grubunda gücün yetmediğini gösterirse (Bölüm 11) sırayla:
1. Eğitim 2000'den başlar ve benzetim tekrarlanır.
2. Yine yetmezse rehberin yedeği uygulanır: ülke bölmesi bırakılır, bütün ülkeler kullanılır, sonuçlar "keşifsel" etiketlenir.

Ülke aktarılmaz (Paket 5, 5.3C).

---

## 5. Temel model (Aşama 3)

### 5.1 Model (Ö-1A, Ö-2A)
Seri s (ülke i, grup g), yıl t:

```
R_st ~ Binom(N_st, logit⁻¹(θ_st))
θ_st = μ_st + ε_st,      ε_st ~ Student-t(ν_g, 0, σ_ε,g)     (geçici değişim, kalın kuyruklu)
μ_st = μ_s,t−1 + δ_s + η_st,   η_st ~ Normal(0, σ_η,g)       (kalıcı değişim: eğilim + rastgele yürüyüş)
δ_s = δ_g + u_i + v_s,  u_i ~ Normal(0, s_u), v_s ~ Normal(0, s_v)   (eğilim: grup ortalaması, ülke ve seri sapmaları)
μ_s,ilk ~ Normal(m_g, τ_g)                                    (serinin başlangıç düzeyi)
```

- **Dayanak:** Rehber 02, Aşama 3 modeli (eğilim terimi dahil) + 5. adımın iki ayarı: ε kalın kuyruklu; varyanslar patojen başına değil patojen–grup başına.
- **Varyanslar grup başına ve hiyerarşik:**
  - log σ_η,g ~ Normal(log σ̄_η, ω_η); log σ_ε,g ~ Normal(log σ̄_ε, ω_ε).
  - *Acinetobacter* gruplarının σ_η, σ_ε ve ν değerleri, diğer Gram-negatif grupların (*E. coli*, *K. pneumoniae*, *P. aeruginosa*) log ölçekteki ortalamasına eşittir: "varyanslar ortak".
- **Eksik yıllar:** durum denkleminde doğal olarak taşınır.
- **Önseller** (Paket 3, 3.2A: zayıf bilgili, veriden bağımsız):
  - m_g ~ Normal(0; 2,5);
  - τ_g ~ yarım normal(0; 2,5);
  - δ_g ~ Normal(0; 0,5); s_u, s_v ~ yarım normal(0; 0,25);
  - σ̄_η, σ̄_ε ~ yarım normal(0; 1);
  - ω_η, ω_ε ~ yarım normal(0; 0,5);
  - ν_g ~ Gamma(2; 0,1), ν > 2 ile kesilmiş (sonlu varyans; z'nin tanımı için gerekli).
- **Önsel öngörü kontrolü:** önsellerden üretilen yapay seriler keşif grubunun betimsel büyüklükleriyle (`output/04_betimsel/`) kabaca uyumlu mu? Yalnız kontrol; önseller buna göre ayarlanmaz.
- **Önsel duyarlılığı:** bütün ölçekler ×0,5 ve ×2.
- **Kestirim:** Stan (CmdStan 2.40.0, cmdstanr 0.9.0); yalnız keşif grubu, 2005–2014. 4 zincir × 1000 ısınma + 1000 örnek.
- **Yakınsama kuralı (Ö-7A):** bütün parametrelerde R̂ < 1,01, ESS > 400, ıraksama 0. Sağlanmazsa önce adapt_delta 0,95, sonra 2000 + 2000 yineleme. Yine sağlanmazsa 5.4'teki yedek kural uygulanır.

### 5.2 Tahmin ve z (Ö-3A, Ö-4A)
- **Dondurma.** σ_η,g, σ_ε,g, ν_g, eğilim parametreleri (δ_g, s_u, s_v, ülke ve seri sapmaları) ve üst parametreler keşif grubunun 2005–2014 sonsalından alınır ve sonra değişmez. Doğrulama grubu dahil her serinin düzeyi (μ) kendi gözlemleriyle süzülür.
- **Tahmin dağılımı.** Seri s ve yıl t için, o seride t − 1'e kadarki gözlemlere koşullu bir adım ileri tahmin dağılımı. Hesap: sonsaldan 200 parametre çekilişinin her biri için 1 000 parçacıklı süzgeç; çekilişlerin karışımı. Tohum raporlanır.
  - Bu dağılım şunları içerir: düzey belirsizliği, η, ε, parametre belirsizliği, o yılın N'iyle binom örnekleme.
- **z = (y − E[ỹ]) / SD[ỹ]**, ampirik logit ölçeğinde. Burada ỹ, tahmin dağılımından üretilen R̃ ile hesaplanan ampirik logittir. Model doğruyken E[z²] = 1.
- **%95 tahmin aralığı:** ỹ'nin %2,5 ve %97,5 nicelikleri. Kapsama = gözlemin bu aralıkta olması.

### 5.3 "İyi model" kuralı (iç doğrulama dilimi 2015–2016; keşif grubunun serileri birlikte; Ö-5A)
Model, aşağıdaki dördünün **hepsini** sağlarsa "iyi" sayılır (Rehber 02, Aşama 3). Yalnız 1. maddedeki MASE bir sayı ölçütüdür; diğerleri α = 0,05 ile sınanır.
1. **MASE < 1.** Ölçek: naif tahminin (bir önceki yılın ampirik logiti) eğitim dönemindeki ortalama mutlak hatası.
2. **Diebold-Mariano (HLN düzeltmeli), kare hata kaybı.** Kayıp farkının ortalaması ülke kümeli CR2 ile, tek yönlü sınanır. Model hem naif tahminden hem seri başına doğrusal eğilimden anlamlı iyi olmalı.
3. **Mincer-Zarnowitz:** y = a + b · ŷ, ülke kümeli standart hata. Rehberin "HAC"ı yerine bu kullanılır, çünkü iki yıllık dilimde zaman yönünde HAC kurulamaz. a = 0, b = 1 ortak hipotezi reddedilmemeli.
4. **%95 kapsama %93–97 içinde eşdeğer:** TOST; %90 güven aralığı ülke kümesi bootstrap'ıyla. **Ve** havuzlanmış Kupiec ile Christoffersen testleri %5'te reddetmez (p ülke kümesi bootstrap'ıyla).

Kural olaylı ülke–yıllar dahil ve hariç raporlanır; karar "dahil" sürümüyle verilir. Grup başına sonuçlar ayrıca raporlanır.

### 5.4 Yedek (Paket 3, 3.1A)
- Bayesçi model kuralı geçemez ama yardımcı karma model geçerse, temel model karma model olur.
  - Yardımcı model: beta-binom GLMM; ülke × seri rastgele düzey ve eğim; dispersiyon grup başına; `glmmTMB`.
- **İkisi de geçemezse model düzeltilir** (Rehber 02, s. 11; `notlar/27`, 1.2 A). Otomatik olarak keşifsele geçilmez.
  - Durulur ve kullanıcıya sorulur. Yeni model yalnız **keşif ülkelerinin 2005–2016 verisine** bakılarak önerilir. Doğrulama ülkelerinin hiçbir yılı ve 2017–2025 verisi model seçiminde kullanılmaz (K1).
  - Her deneme ayrı onayla çalışır ve kaydedilir: deneme sırası, ne değişti, neden. Deneme sayısına sınır yoktur.
  - Kuralı geçen model "düzeltilmiş temel model" olur. Düzeltme ve deneme sayısı rehber gereği keşifsel olarak raporlanır. Hipotez testleri doğrulama ülkelerinde bu metindeki biçimde yapılır.
- Makalenin varyans modeli yalnız köprüdür: betimsel karşılaştırma için.

---

## 6. H_A · Bozulma (ön koşul)

- **Kestirilecek büyüklük:** z²'nin ortalaması ve %95 aralık kapsaması.
- **H0:** test döneminin z'leri iç doğrulama dilimindekiyle aynı dağılır. **H1:** belli bir yıldan sonra z² artar ve kapsama düşer.
- **Birincil test (K7; Ö-6A):** doğrulama grubunda, önceden yazılı T ∈ {2019, 2020} için panel Chow öngörü testi.
  - Model: z²_st = α_s + β_T · 1[t ≥ T] + hata.
  - Örneklem: 2015 ile T − 1 arası taban yılları ve T ile 2025 arası.
  - Ülke kümeli CR2 + Satterthwaite; β_T > 0 tek yönlü. İki T arasında Holm.
- **"Bozuldu" kararı:** en az bir T'de Holm sonrası anlamlılık **ve** o yıldan sonra %95 kapsamanın %93'ün altına düşmesi.
- **İkincil:** sup-Wald (yıl veriden; bootstrap ya da permütasyon p-değeri); Giacomini-Rossi; CUSUM (grafik); kapsama + Christoffersen (yıl düzeyinde küme bootstrap); varyans bileşeni LRT (χ² karışımı); bozulma karma modelin z'leriyle de (duyarlılık).
- **Zamanlama tablosu:**

| Bozulma başlangıcı | Yorum |
|---|---|
| 2017 | Kompozisyon öncelikli. Ancak 2017 v7.0 florokinolon kuralı uygulanır: dört florokinolon grubu çıkarılınca bozulma kayboluyorsa "v7.0 standart değişikliğiyle uyumlu" (Paket 4, 4.4A) |
| 2019 | H1 güçlenir |
| 2020 | H2 güçlenir |
| Kademeli | H1 ve H_D birlikte incelenir |
| Yok | H1 ve H2 "bozulma" olarak değil düzey etkisi olarak sınanır |

- **Sabit sıra:** H1 ve H2'nin "modeli bozdu" yorumu ancak H_A reddedilirse yapılır. H1 ve H2'nin testleri H_A'dan bağımsız olarak çalıştırılır ve raporlanır.
- **GLASS:** sınanmaz.

---

## 7. H1 · Standart değişikliği

- **Kestirilecek büyüklükler (iki birincil yanıt; `notlar/28`, karar "c"):**
  - **z²:** geçişten sonra etkilenen gruplarda z² artışının etkilenmeyenlerdeki artıştan farkı (δ_z²).
  - **Logit düzey:** aynı farkın direnç oranının logiti üzerindeki karşılığı (δ_logit); odds oranı olarak raporlanır.
- **H0:** δ = 0. **H1:** δ > 0 (tek yönlü). Her yanıt için ayrı ayrı.
- **Ayırt edici öngörüler:** (1) kalıcı basamak; (2) yalnız kırılma noktası ya da kategori tanımı değişen gruplarda; (3) I payı sıçrar, R / N sabit kalabilir; (4) ülkeye göre zamanlama. (4) ortak geçiş yılı yüzünden sınanamaz (sınırlılık).

### 7.1 Gruplar (Paket 4, 4.1A ve 4.2A)

| Rol | Gruplar |
|---|---|
| Müdahale · 2019 kohortu (v9.0) | *E. coli*, *K. pneumoniae*, *P. aeruginosa* karbapenem |
| Müdahale · 2020 kohortu (EARS-Net tanımı + v10.0) | *E. coli*, *K. pneumoniae*, *P. aeruginosa* aminoglikozit. NL ve DE'nin *E. coli* aminoglikozit serileri hariç (Bölüm 2) |
| Kontrol (2017–2025'te hiç "etkilenen" yılı yok) | *E. faecalis* ve *E. faecium* yüksek düzey gentamisin ve vankomisin; *E. coli* aminopenisilin ve 3. kuşak sefalosporin; *K. pneumoniae* 3. kuşak sefalosporin; MRSA |
| Kısmen etkilenen (ikincil) | *E. coli* ve *K. pneumoniae* florokinolon (2017 olay terimiyle); *P. aeruginosa* piperasilin-tazobaktam (2020'de sansür; NL ve DE hariç); *S. pneumoniae* penisilin (2025'te sansür) |
| Birincil dışı; ikincil olay analizinde kendi yıllarıyla | *P. aeruginosa* seftazidim ve florokinolon; *S. pneumoniae* makrolid; *E. faecalis* ve *E. faecium* aminopenisilin |
| Duyarlılıkta | *Acinetobacter* (3 grup) |

**Duyarlılık:** "henüz değişmemiş" kontrol, yani sonradan değişen gruplar ilk "etkilenen" yıllarına kadar kontrolde.

### 7.2 Model (Paket 4, 4.3A)

```
z²_igt = α_ig + λ_it + Σ_{k≠−1} δ_k · 1[t − T_g = k] · E_g + κ · H_g · 1[t ∈ 2020–2021] + γ · log N_igt + ε
```

- λ_it: ülke × yıl sabit etkisi. H_g: hastane sınıfı (Liste 3). T_g: kohort yılı. E_g: müdahale göstergesi.
- **Kestirici:** Sun–Abraham (`fixest`) birincil; Callaway–Sant'Anna (`did`, ek terimsiz) duyarlılık.
- **Ayrılış:** ülke × yıl sabit etkileri ve hastane × COVID terimi rehberin formülüne eklendi; gerekçesi ön kayıtta kayıtlı (Paket 4, 4.3A).
- **Örneklem:** doğrulama grubu, 2015–2025 (z'nin gerçek ileri tahmin hatası olduğu yıllar); plasebo için 2005'ten.
- **Yanıtlar:** z² ve logit düzey **birlikte birincil** (Holm ailesi: Bölüm 12). I payı (multinom) ikincil (BH).
- **Logit düzey modeli** (`notlar/29`, A4): yukarıdaki modelle aynı yapı (Sun–Abraham, ülke × yıl sabit etkileri, hastane × 2020–2021, log N). Yanıt ampirik logit, logit((R + 0,5) / (N + 1)). Her hücre kesinliğinin tersiyle ağırlıklandırılır: 1 / [1/(R + 0,5) + 1/(N − R + 0,5)] (Rehber 02, Yol C).
  - R'si çoğu yıl 0 olan dört gösterge logit düzey birincilinden çıkar (Bölüm 3.4). Bu yüzden logit düzeyde 2019 kohortunda yalnız *P. aeruginosa* karbapenem kalır; 2020 kohortu üç aminoglikozit grubuyla aynıdır. Sınırlılık olarak yazılır.

### 7.3 Karar kuralı (Paket 4, 4.5A ve 4.6A; her koşul aynı düzeyde, kesişim-birleşim)
Her birincil yanıt (z² ve logit düzey) için ayrı ayrı: yanıt **karar kuralını sağlar**, eğer aşağıdakilerin **hepsi** sağlanırsa:
1. **Etki:** δ (kohortlar üzerinden ağırlıklı ortalama geçiş sonrası etki), ülke kümeli CR2 + Satterthwaite ile tek yönlü, Holm düzeltmeli p < 0,05 (beş birincil test; Bölüm 12).
2. **Ön trend:** öncül katsayılar k = −4, −3, −2'nin (2019 kohortu için 2015–2017; 2020 kohortu için 2016–2018) her birinin %90 güven aralığı eşdeğerlik sınırı içinde (TOST).
   - z²: ±0,17.
   - Logit düzey: ±0,31. Bu, logit düzey analizine giren dört müdahale grubunun küçük etkilerinin (0,5 × SS) ortalamasıdır (`notlar/29`, A5; `output/06g_logit_etki/01_logit_etki_buyuklukleri.csv`): *P. aeruginosa* karbapenem 0,298; *E. coli*, *K. pneumoniae* ve *P. aeruginosa* aminoglikozit 0,308, 0,335 ve 0,309.
3. **Plasebo:** sahte geçiş yılları 2014 ve 2015'te δ'nın %95 güven aralığı sıfırı içerir **ve** 8 kontrol grubuna sırayla verilen sahte müdahalenin ortalama δ'sının %95 güven aralığı sıfırı içerir.
4. **Dengeli panel:** koşul 1 dengeli panelde de sağlanır.
5. **Kompozisyon:** koşul 1 kompozisyon kovaryatları eklenince de sağlanır (Bölüm 10).

**H1 desteklenir**, eğer iki birincil yanıttan **en az biri** karar kuralını sağlarsa (`notlar/29`, A2). Hangi yanıtla desteklendiği rapor cümlesinde söylenir:

| z² | Logit düzey | Rapordaki ifade |
|---|---|---|
| ✓ | ✓ | Kural değişikliği hem raporlanan direnç düzeyini kaydırdı hem öngörülebilirliği bozdu; verilerle uyumlu ve rakip açıklamalar dışlandı |
| ✗ | ✓ | Kural değişikliği raporlanan düzeyi kalıcı bir basamakla kaydırdı; model bu basamağa uyum sağladı, öngörülebilirlik kalıcı olarak bozulmadı |
| ✓ | ✗ | Kural değişikliği öngörülebilirliği bozdu, ama düzeyi belirli bir yönde kaydırmadı |
| ✗ | ✗ | Etki gösterilemedi; eşdeğerlik sınırı aşılamıyorsa "sonuç belirsiz" |

Patojen blokları içinde permütasyon p-değeri raporlanır, karara girmez. Bütün permütasyonlar sayılabiliyorsa tam dağılım, sayılamıyorsa 9 999 permütasyon kullanılır.

**Sınırlılık:** 2014 plasebosu eğitim dönemi z'lerini kullanır; bunlar parametreleri aynı veriden kestirilmiş tahminlerdir.

### 7.4 Ek analizler
- **Kohort başına etkiler** (2019, 2020): ikincil.
- **2019 bileşim olayı duyarlılığı:** 2018'de EUCAST payı %100 olan ülkelerle tekrar. Doğrulamada DE, IE, PT, SI çıkar, 11 ülke kalır (4.13A).
- **v10.0 ve sonrası olayları:** ikincil.
- **2017 v7.0 florokinolon:** kısmen etkilenen analizinde olay terimi (4.4A).
- **Doz tablosu işareti** kullanılmaz (4.15A).
- **Wild cluster bootstrap:** WCR, Webb ağırlıkları, 9 999 tekrar; elle yazılır. Duyarlılık (6c.2A).
- **GEE** (logit düzey yanıtı): duyarlılık.
- **GLASS:** sınanmaz.

---

## 8. H2 · COVID

- **Kestirilecek büyüklükler (iki birincil yanıt):** 2020–2021'de z² artışının ve logit düzeydeki artışın COVID yüküyle eğimi (doz-yanıt).
- **H0:** yoğunluk × dönem katsayısı = 0. **H1:** katsayı > 0.
- **Öngörüler:** (1) nabız ve geri dönüş; (2) hastane kaynaklı patojenlerde daha büyük; (3) COVID yükü yüksek ülkelerde daha büyük; (4) N değişir (log N ile ayrılır).
- **Yoğunluk:** ülkenin o yılki Eurostat aşırı ölüm yüzdesi (2020 ve 2021; diğer yıllarda 0). 2022 ayrı katsayı. Katsayı "10 puan aşırı ölüm başına z² artışı" olarak raporlanır.
- **Birincil model:** z²_igt = α_ig + λ_t + β · yoğunluk_it + β₂₂ · yoğunluk_i,2022 · 1[t = 2022] + γ · log N_igt + ε.
  - Örneklem: doğrulama grubu, 2015–2025, *Acinetobacter* dahil.
  - Ülke kümeli CR2 + Satterthwaite.
  - **Logit düzey yanıtı:** aynı model; yanıt ampirik logit, kesinlik ağırlıklı (Bölüm 7.2'deki gibi); R'si çoğu yıl 0 olan dört gösterge çıkar. Katsayı "10 puan aşırı ölüm başına odds oranı" olarak raporlanır.
- **Karar kuralı** (her birincil yanıt için ayrı ayrı; hepsi, aynı düzeyde):
  1. β tek yönlü, Holm düzeltmeli p < 0,05. log N modelde olduğu için "log N eklendikten sonra sürüyor" koşulu bunun içindedir. log N'siz model ayrıca raporlanır.
  2. **Geri dönüş:** olay çalışmasında (ülkenin 2020–2021 ortalama aşırı ölümü × yıl kuklaları, 2017–2025, referans 2019) 2023–2025 katsayılarının ortalaması, 2020–2021 ortalamasından tek yönlü anlamlı küçük (4.7A).
  3. Dengeli panelde ve kompozisyon kovaryatlarıyla da koşul 1 (Bölüm 10).
- **H2 desteklenir**, eğer iki birincil yanıttan en az biri karar kuralını sağlarsa. Rapor cümlesi 7.3'teki tablonun aynısıdır ("kural değişikliği" yerine "COVID yükü").
- **İkincil (BH):** ortak nabız (yıl sabit etkisiz kesintili zaman serisi); patojen sınıfı × dönem farkların farkı; olay çalışması katsayıları.
  - Sınıflama duyarlılıkları: yalnız doğrudan eşleşen 21 grup ve ağırlıksız sınıf. Ölçülmüş 3 grup betimsel (4.9A).
- **Duyarlılık:**
  - ECDC yoğun bakım göstergesi (4.8A; bu göstergeyi raporlayan ülkelerle);
  - COVID dönemi 2020–2022 (çatal);
  - GEE (logit düzey).
- **GLASS tekrarı:** Bölüm 13.

---

## 9. H3 · Ayrışma

- **Tanım:** bir ülke–serinin Avrupa ortak yörüngesinden, örnekleme hatası ve ortak aşırı yayılımın açıklayamayacağı kadar ve kalıcı biçimde uzaklaşması.
- **Küresel test (birincil):**
  - Model: binom GLMM; gözlem düzeyinde rastgele etki (aşırı yayılım); ülke × seri rastgele kesişim ve test dönemi eğimi (t − 2016)₊; grup × yıl sabit etkileri.
  - Örneklem: doğrulama grubu, *Acinetobacter*'siz 23 grup, 2005–2025.
  - **H0:** test dönemi eğim varyansı = 0. LRT, χ² karışımı.
  - **Karar (4.10A):** Holm düzeltmeli p < 0,05 **ve** kestirilen eğim standart sapması × 8 ≥ 0,1 logit.
- **Tek tek (keşifsel; 4.11A):**
  - **İşaretleme:** ampirik Bayes ile büzdürülmüş eğim ya da kırılma sapması (kırılma için seri başına Bayesçi değişim noktası), Laney p′ ölçeğinde; seriler arasında BY, q.
  - **Kalıcılık:** işaretlenen yıldan sonraki en az k yılın her birinde aynı yönde ve Laney 2σ dışında.
  - **Metaveri:** başlangıç yılı t için t − 1, t, t + 1'de olay listesinde (Bölüm 10) bir olay varsa "kompozisyon adayı".
  - **Tür içi:** aynı ülkede aynı türün başka bir grubu aynı yönde nominal %5'te sapıyorsa "tür içinde tutarlı".
  - **Sınıflar:** epidemiyolojik aday, kompozisyon adayı, tanım adayı (I payında sıçrama eşlik ediyor **ya da** t − 1, t, t + 1'de o grubun standart olayı var: Liste 1'de "etkilenen" yıl, 2020–2025; `06b_standart_olaylari.csv`), geçici. 2024–2025 işaretleri için "kalıcılık değerlendirilemez".
  - **Ayar:** q ∈ {0,01; 0,05; 0,10}, k ∈ {2; 3}. Keşif grubunun eğitim parametreleriyle kurulan benzetimde (ayrışma yok) yanlış alarm ≤ %5 olan en duyarlı birleşim seçilir. Keşif grubunun test dönemine uygulanır (keşifsel; Birleşik Krallık yalnız 2017–2019). Doğrulamada değiştirilmeden uygulanır.
  - Sentetik kontrol isteğe bağlıdır ve keşifseldir.
- **GLASS:** sınırlı (Bölüm 13).

---

## 10. H_D · Kompozisyon

- **Testler:**
  1. Dengeli panel: hipotezin kestirim penceresinin her yılında N ≥ 1 olan ülke × seriler.
  2. log N.
  3. Metaveri kovaryatları: log laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı.
  4. Olay kuklası; ayrıca olaylı ülke–yıllar dışarıda.
  5. Bir ülke dışarıda (jackknife; raporlanır).
- **Karar kuralı:** H1, H2 ya da H3'ün etkisinin güven aralığı dengeli panelde **ve** kompozisyon kovaryatlarıyla da sıfırı dışlamalıdır. Aksi hâlde "kompozisyon değişimiyle karışık" denir.
- **Olay listesi** (Paket 4, 4.12A–4.14A; `notlar/24` Bölüm 7, E1–E2):
  1. **Sabit liste:** UK 2016 ve 2020, İtalya 2018, Yunanistan 2019, Kıbrıs 2019, Fransa 2020 ve 2023, Almanya 2024, İsveç 2009.
  2. **CLSI→EUCAST tanım olayları:** aday A, 28 ülke–yıl.
  3. **2019 bileşim olayları:** 10 ülke.
  4. **Liste 5 kuralı (2015–2025):** bir patojenin laboratuvar sayısında önceki yıla göre oran ≥ 1,5 ya da ≤ 1/1,5; nüfus kapsamında ≥ 20 puan değişim; ağ değişimi. Hesaplandı (10.12.2026); Ek C.
  5. **ATLAS N kuralı** (2005–2014 ve metaverisi bilinmeyen hücreler): ülke × patojen toplam N'i önceki yıla göre iki katı ya da yarısı. Kilitten sonra aynı kuralla hesaplanır.
  6. **Temsiliyet değişimi (E1):** coğrafi, hastane ya da izolat temsiliyetinde aynı ağda, ardışık iki yılda en az 1 basamak değişim (Poor 1, Low 2, Medium 3, Medium/High 3,5, High 4).
  7. **Kan kültürü sıçraması (E2):** 1000 hasta-günü başına kan kültürü setinde ardışık iki yılın oranı ≥ 1,5 ya da ≤ 1/1,5.
  - Standart olayları (E3) kompozisyon olayı değildir; olay kuklasına ve "olaylı ülke–yıllar dışarıda" çatalına girmez, yalnız H3'ün "tanım adayı" sınıfında kullanılır.
- **GLASS tekrarında** da uygulanır (dengeli panel, log N, N kuralı).
- **Olay etkisi analizi (ikincil; `notlar/24` Bölüm 6–7).** Soru: olay listesindeki her olay türünün yıllarında (E3 standart olayları dahil) ölçümde istatistiksel bir değişim var mı?
  - Pencere t − 1 (referans), t, t + 1. Yanıtlar: z² ve logit düzey.
  - Karşılaştırma grubu: patojene özgü olaylarda aynı ülke–yılda olay yaşamayan patojenler; ülke düzeyindeki olaylarda aynı yıl olay yaşamayan ülkeler; standart olaylarında aynı yıl değişmeyen gruplar.
  - Model: seri ve yıl sabit etkili olay çalışması; ülke kümeli CR2 + Satterthwaite. Olay türleri arasında BH.
  - Doğrulama grubu, 2015–2025. Keşif grubunda yalnız betimsel. Tek tek olaylar betimsel (o yılın z değerleri).
  - Yorum: anlamlı katsayı "verilerle uyumlu" diye yazılır; eş zamanlılığın nedensellik olmadığı her tabloda yazılır; anlamsız katsayı "gösterilemedi" diye yazılır.

---

## 11. Benzetim

- **Sorular:**
  1. I. tip hata (etki yokken, kompozisyon olayları varken);
  2. güç;
  3. yanlılık: iki yönlü sabit etkiler ile Sun–Abraham ve Callaway–Sant'Anna;
  4. H3 kuralının yanlış alarmı.
- **Faktörler (tam faktöriyel, 96 hücre):**

| Faktör | Düzeyler |
|---|---|
| Standart etkisi | yok / küçük / orta. z²: δ = 0,17 / 0,42 (kapsama %93 ve %90). Logit düzey: grup başına 0,5 × SS / 1 × SS; SS, grubun keşif grubundaki (2005–2016) yıllık logit değişiminin standart sapması (`output/06g_logit_etki/`; medyan odds oranı 1,40 / 1,96) |
| COVID nabzı | yok / var: Eurostat 2020–2021 ortanca aşırı ölümündeki ülkede z² +0,42 ve logit düzeyde +1 × SS; doğrusal doz |
| Kompozisyon olayı | yok / var: N yarıya ya da iki katına + o grubun keşif eğitim dönemi yıllık logit değişimi SS'sinin 2 katı kayma |
| Aşırı yayılım | düşük / yüksek: keşif sonsalından grup başına σ_η, σ_ε'nin alt ve üst çeyreği |
| Geçiş zamanlaması | ortak / kademeli |
| Ülke sayısı | 15 / 30 |

- **Kurallar:**
  - Parametreler yalnız keşif grubunun eğitim döneminden.
  - Hücre başına 1 000 tekrar; tohum raporlanır; ortak rastgele sayılar.
  - Temel model her tekrarda Bayesçi modelle kestirilir (5.2B). Uygulama: her yapay veri setinde keşif benzeri eğitim verisinde Stan uyumu, sonra 5.2'deki süzgeçle z (Ö-4A).
- **Hesap ortamı:** bütün hesaplar (temel model, benzetim, sonraki analizler) Google Cloud'da (`teori1453`; kullanıcının kararı, `notlar/21` Bölüm 11.2).
  - Buluta giden veri aşamaya bağlıdır: 7. adımda ve benzetimde yalnız keşif grubunun 2005–2014 ATLAS hücreleri ve yapay veri; doğrulama grubunun ve 2017–2025'in verisi ancak benzetim bittikten sonra (K1; Bölüm 14, adım 4).
  - ATLAS verisi üçüncü taraf verisidir; kullanıcının kendi projesinde tutulur, git'e girmez.
  - Her makine açılışı ayrıca onaylanır; betik iş bitince makineyi kapatır.
  - Makine tipi, R ve CmdStan sürümleri raporlanır.
- **Analiz:** faktöriyel model; önce etkileşimler.
- **Karar kuralı:**
  - I. tip hatası %5'ten 2 × √(0,05 · 0,95 / R)'den fazla uzak olan yöntem kullanılmaz ya da düzeltilir; düzeltme sapma olarak sorulur.
  - **Güç ölçütü** (`notlar/29`, B1–B4): H1'in ve H2'nin her birinde iki birincil yanıttan **en az biri** için orta etkiye karşı güç ≥ 0,80, tek yönlü α = 0,05 / 5 (Holm'un en katı basamağı). Yetmezse Bölüm 4.3.
    - Dört yanıtın gücü ve küçük etkiye karşı güç de raporlanır.
    - H3 için yalnız yanlış alarm ölçülür; H3'ün gücü ölçülmez ve bu raporda yazılır.
  - Benzetim sonuçları gerçek analizden önce raporlanır.

---

## 12. Çoklu test, raporlama, çoklu evren

| Düzey | Hipotezler | Düzeltme |
|---|---|---|
| Ön koşul | H_A | Sabit sıra; içinde iki yıl için Holm |
| Birincil | H1-z², H1-logit, H2-z², H2-logit, H3 (5 test) | Holm, aile boyu α = 0,05 (`notlar/29`, A1) |
| İkincil | S/I/R biçimi, patojen sınıfı, olay çalışması katsayıları, kohort etkileri, kısmen etkilenen grup, olay etkisi analizi | Benjamini–Hochberg |
| Keşifsel | Tek tek ülke–seri ayrışmaları | Benjamini–Yekutieli |
| Tekrar | GLASS: H2, H3 | Kendi ailesi; Holm |

- **Etki ölçüleri:** odds oranı, yüzde puanı farkı, varyans oranı, kapsama farkı; %95 güven aralığıyla. p-değeri tek başına yorumlanmaz.
- **Raporlama:** B8 kontrol listesi, RECORD, sapma tablosu. Sınırlılıklar: ekolojik çalışma, olasılıksız örneklem, verinin bir kısmı görüldü, ortak geçiş yılı, Cassini sınıflamasının varsayımları, yoğun bakım göstergesinin yarım paneli.
- **Sonuç deseni → rapor ifadesi:** Rehber 02, s. 21–22'deki tablo aynen.
- **Çoklu evren** (5. adım, Karar 6A; Paket 5, 5.4A):

| Hipotez | Çatallar |
|---|---|
| Bozulma | test başlangıcı (2017 / 2019 / 2020–2021 hariç) · küçük N (yok / N ≥ 20 / iki yılda da N ≥ 30) · kompozisyon (yok / log N / olaylı ülke–yıllar dışarıda) · uç değişim (kalın kuyruklu hata / uç ülke–yıllar hariç) |
| H1 | yöntem (kademeli farkların farkı / karma model etkileşimi / makalenin ayrı parametreleri) · yanıt (z² / logit düzey) · kompozisyon · pencere (2015–2025 / 2017–2025 / 2020–2021 hariç) |
| H2 | COVID göstergesi (Eurostat / ECDC) · dönem (2020–2021 / 2020–2022) · kompozisyon · yanıt |
| H3 | ayrışma tanımı (eğim / kırılma / ortak hareketten kopma) · küçük N · kompozisyon · uç değişim (uçlar dahil / uç ülke–yıllar hariç) |
| GLASS | ilaç → grup eşleme (temsilci / en dirençli) |

  - C12 uyum kurallarına göre geçersiz birleşimler elenir: 188 birleşimden 179'u geçerli (liste Ek D'de; `notlar/25`).
  - **"Uç ülke–yıl"** (Ç-3 A): her patojen–grup içinde, o hipotezin örneklemindeki z'lerle değiştirilmiş z hesaplanır, M = 0,6745 · (z − medyan) / MAD (Rehber 01, s. 5). Bir ülke–yılda \|M\| > 3,5 olan en az 2 hücre varsa ülke–yıl "uç" sayılır ve bütün serileriyle dışarıda kalır. Kaç ülke–yılın çıktığı raporlanır.
  - **Makalenin yönteminde kompozisyon** (Ç-2 B): "log N" düzeyinin karşılığı olarak N sabiti ve β, N sıçrayan ve sıçramayan değişim çiftlerinde ayrı kestirilir (Rehber 02, C9 Yol D ve K12). N sıçraması O7 tanımıyla belirlenir: ülke × patojen toplam N'i önceki yıla göre iki katı ya da yarısı. Çiftin (t₀, t₁] aralığında sıçrama varsa çift "sıçrayan" sayılır.
  - **"Kestirilemedi":** makalenin yönteminde bir alt kümede 30'dan az değişim çifti varsa o birleşim "kestirilemedi" diye raporlanır ve sağlamlık oranlarının paydasından çıkar.
  - **Yanıt başına ayrı evren** (`notlar/29`, A6): H1 ve H2'deki "yanıt" çatalı iki ayrı evrene bölünür. Her birincil yanıtın kendi evreni ve kendi sağlamlık etiketi olur. Makalenin yöntemi (değişimlerin büyüklüğünü modeller) z² evrenine girer.
  - Evrende hızlı kestirici (karma model); Bayesçi model ayrı duyarlılık.
  - **"Sağlam":** birincil birleşim karar kuralını sağlıyor, geçerli birleşimlerin ("kestirilemedi" olanlar hariç) ≥ %90'ında aynı yön ve ≥ %50'sinde anlamlı (tek yönlü, nominal %5).
  - **"Yönce sağlam":** yön koşulu sağlanıyor, anlamlılık sağlanmıyor. **"Sağlam değil":** yön koşulu sağlanmıyor.
  - Birincil karar kuralı sağlanmazsa evren betimsel raporlanır.
  - Spesifikasyon eğrisi ve çatal başına varyans payı raporlanır.

---

## 13. GLASS ve ölçüm denetimleri

### 13.1 Eşleme (5.5A)
- GLASS'ın grup satırı varsa o kullanılır: *E. coli* 3. kuşak sefalosporin, MRSA.
- Yoksa grubun ATLAS tanımındaki ilaçlardan tekrar kümesinde en çok hücresi olan ilaç:
  - *E. coli* ve *K. pneumoniae* karbapenem: imipenem; florokinolon: siprofloksasin;
  - *K. pneumoniae* 3. kuşak sefalosporin: seftazidim;
  - *Acinetobacter* karbapenem: meropenem; aminoglikozit: gentamisin;
  - *S. pneumoniae* penisilin: penisilin G.
- En dirençli ilaç bir çataldır.

### 13.2 Tekrar (5.6A, 5.7A, 5.9A)
- **H2:**
  - Yanıt: d², yani ardışık yıllar arası logit değişiminin binom hatasıyla standartlaştırılmışının karesi.
  - Model: ülke × seri ve yıl sabit etkileri + DSÖ P-skoru × 2020–2021 + log N; ülke kümeli CR2; 2022–2024 ayrı.
  - Karşılaştırılabilir ATLAS kestirimi: aynı model, doğrulama grubunda, 2018–2024, Eurostat'la.
- **H3:** 2018–2024'te LRT + eğim SD × 6 ≥ 0,1 logit.
- **"Tekrar tuttu"** sınıfları:
  - **Tuttu:** aynı yön ve anlamlı (tekrar ailesinde Holm) **ve** kaynak × etki etkileşimi %5'te anlamsız. Ortak etki ve I² raporlanır.
  - **Yönü tuttu, büyüklüğü farklı.**
  - **Belirsiz.**
  - **Tutmadı:** zıt yön ve anlamlı.

  Tutmazsa önceden yazılan açıklamalar: Avrupa'ya ya da EARS-Net ölçüm sistemine özgü etki, ilaç–grup ölçüm farkı, farklı COVID göstergesi.
- Tekrar analizi uyum kontrolünden bağımsızdır; uyum sonucu yalnız yorum cümlesine eklenir.

### 13.3 Uyum kontrolü (GLASS AB/AEA ↔ ATLAS; 5.8A)
- Birleşim başına d = logit(GLASS) − logit(ATLAS).
- TOST, Δ = ±0,1; ülke kümeli CR2 (küme bootstrap duyarlılık).
- Bland-Altman ve Lin raporlanır.
- **Sınıflar:** uyumlu / ilaç–grup tanım farkıyla uyumlu (Δ dışı, GLASS < ATLAS, çok ilaçlı grup) / açıklanamayan fark.
- **Zamanlama:** kilitten ve benzetimden sonra.

### 13.4 Revizyon kontrolü
- Resmî ATLAS, Emons ve ResistanceMap ile (I + R eşitlenerek) karşılaştırılır; eski GLASS yeni dökümle karşılaştırılır.
- 13.3'ün kuralı kullanılır. Farklı kayıtların sayısı ve yılları listelenir.
- Ayrı duyarlılık analizi yapılmaz (Paket 2, 2.2A).

---

## 14. Sıra, körlük ve analiz iskeleti

0. **Kilit öncesi denetimler (yapıldı, 10.12.2026):** `06f_amr_liste1_kontrol.R` (Liste 1'in `AMR` kontrolü), `06g_logit_etki_buyuklugu.R` (logit etki büyüklükleri).
1. **Kilit (6e).**
2. **Temel model (7. adım, yalnız keşif):** önsel öngörü kontrolü; Stan uyumu ve yakınsama; iç doğrulama diliminde "iyi model" kuralı; önsel duyarlılığı. Betikler: `07_temel_model.R`, `07b_iyi_model.R`.
   - **Önce bulut kurulum kontrolü:** `teori1453` projesinde makine açılır, R, CmdStan ve `renv.lock` paketleri kurulup sürümleri doğrulanır. Kullanıcının o andaki onayıyla yapılır (`notlar/29`, E4). Veri gönderilmez.
   - **Çalıştırma biçimi** (`notlar/29`, E5 B): betikler bu metne birebir uygunsa kullanıcıya gösterilerek (commit) çalıştırılır; makine açılışları bu onaya dahildir.
   - **Durma koşulları:** yakınsama sağlanmazsa, "iyi model" kuralı geçilemezse (o zaman Bölüm 5.4'ün düzeltme döngüsü), betik hata verirse ya da bu metinden herhangi bir ayrılış gerekirse durulur ve sorulur.
3. **Benzetim (8. adım):** `08_benzetim.R` (Google Cloud). Benzetim raporu gerçek testlerden önce yazılır. Güç kararı (Bölüm 4.3).
4. **Doğrulama verisinin açılması:** z'lerin bütün seriler için hesaplanması. Betik: `09_suzgec_z.R`. Doğrulama grubunun ve 2017–2025'in direnç değerleri ilk kez bu adımda açılır.
5. **Ölçüm denetimleri:** uyum ve revizyon kontrolü. Betik: `10_uyum_revizyon.R`.
6. **H_A:** `11_bozulma.R`.
7. **H1, H2, H3, H_D:** `12_h1.R`, `13_h2.R`, `14_h3.R`, `15_kompozisyon.R`. ATLAS N kısmıyla olay listesinin tamamlanması `15`'te.
8. **GLASS tekrarı:** `16_glass_tekrar.R`.
9. **Çoklu evren ve rapor:** `17_evren.R`, `r_son_rapor`.
10. **Keşifsel tahmin (Bölüm 16):** `18_kesifsel_tahmin.R`. Bütün doğrulayıcı sonuçlar raporlandıktan sonra.

**Her betik için kurallar:**
- `set.seed` ile başlar; tohum ve paket sürümleri çıktıya yazılır.
- Ham verinin SHA-256'larını denetler.
- `data/raw/` ve `00-onkayit/`'e yazmaz.
- Raporda her sayının hangi betik ve hangi çıktı dosyasından geldiği yazılır.

---

## 15. Sapma kuralı
- Kilitten sonra bu metinden her ayrılış durur, kullanıcıya sorulur ve gerekçesiyle `output/sapmalar.md`'ye yazılır. Raporda ayrı bir tabloda gösterilir.
- **Bu çalışmaya özgü kurallar** (`notlar/26`, Bölüm C'deki 15 kural: eşikler, sınıflar, ölçütler) **kullanıcının kararıyla her zaman değiştirilebilir** (`notlar/27`, Bölüm 4). Usul:
  - Her değişiklikte durulur ve kullanıcıya sorulur.
  - `output/sapmalar.md`'ye yazılır: eski ve yeni kural, gerekçe, tarih ve **değişiklik anına kadar hangi verinin görüldüğü**.
  - Raporun sapma tablosunda gösterilir.
  - Doğrulama verisi açıldıktan sonra yapılan bir değişiklikte eski kuralın sonucu da raporlanır. Sonucun nasıl etiketleneceği o değişiklik sorulurken kararlaştırılır.
  - Hipotezler, α ve birincil testler bu kapsamda değildir; onlar için olağan sapma usulü geçerlidir.
- Yazım hatası düzeltmeleri de sapma tablosuna girer.
- Kayıtlı sapmalar (kilit öncesi):
  - S-01 (6a denetiminde ECDC ülke özetlerinin Tablo 3'ünden Lüksemburg ve Slovakya'nın birer satırının maskelenmeden görülmesi: izolat sayısı ve yoğun bakım yüzdesi, direnç verisi değil; `output/sapmalar.md`);
  - ön kaydın 6. adımda olması (Bölüm 2);
  - `00-onkayit/`'e tek seferlik kopya.

---

## 16. Keşifsel çıktı: 2026 ve 2027 tahmini

**Rolü.** Keşifseldir. Hiçbir hipotez testine, çoklu test ailesine ya da karar kuralına girmez. Bütün doğrulayıcı analizler (Bölüm 6–13) raporlandıktan **sonra** yapılır. Yöntemi sonuçlar görülmeden burada yazıldığı için, sonuçlara bakarak tahmin yöntemi seçilemez. (Kullanıcının isteği, 10.12.2026; `notlar/23` Bölüm 5.)

**Hangi model.** Seçim H_A'nın sonucuna göre önceden yazılı:

| H_A sonucu | Tahmin modeli |
|---|---|
| Bozulma yok (H_A reddedilmedi) | Dondurulmuş temel model (Bölüm 5; yedek kural işlediyse o model). Parametreler değişmez; düzeyler 2025'e kadar süzülür |
| Bozulma var (H_A reddedildi) | Aynı model yapısı ve önseller; parametreler **bütün ülkelerin 2015–2025 verisiyle** yeniden kestirilir (son 11 yıl, bozulmadan sonraki yıllar dahil). Doğrulayıcı analiz bittiği için doğrulama grubunun verisi burada kullanılabilir |

**Ne tahmin edilir.** Her seri (ülke × grup; Birleşik Krallık ve Lihtenştayn hariç) için 2026 (bir yıl ileri) ve 2027 (iki yıl ileri) tahmin dağılımı. 2025 son gözlem yılıdır.
- **Gerçek direnç oranı** (logit⁻¹ θ): N gerektirmez.
- **Raporlanacak oran** (R / N): N'in 2025'teki değerinde kalacağı varsayılır.
- Tahmin dağılımı şunları içerir: düzey belirsizliği, eğilim, η, ε, parametre belirsizliği ve (R / N için) binom örnekleme. Hesap Bölüm 5.2'deki parçacık süzgeciyle yapılır.

**Raporlanan çıktılar:**
1. **Seri başına** (ör. İtalya, *K. pneumoniae* karbapenem):
   - 2026 ve 2027 nokta tahmini (sonsal medyan) ve %95 tahmin aralığı;
   - **2025'e göre değişim:** yüzde puanı farkı ve odds oranı, %95 aralıklarıyla;
   - **artış olasılığı:** P(2027 oranı > 2025 oranı).
2. **Grup başına Avrupa özeti** (ör. *K. pneumoniae* karbapenem, bütün ülkeler):
   - ülke tahminlerinin iki ortalaması: izolat ağırlıklı (2025 N'iyle) ve ülkeler eşit ağırlıklı; her biri %95 aralıkla;
   - 2025'e göre değişim ve artış olasılığı;
   - artan, azalan ve belirsiz ülke sayısı.
3. **Bir tablo ve bir grafik:** gruplar 2027 değişimine göre sıralı; her ülke serisi 2017–2025 gözlemleri ve 2026–2027 tahmin aralığıyla.

**Yorum kuralları:**
- Tahminin yönü büyük ölçüde serinin eğiliminden (δ_s) gelir. "Artacak" ancak artış olasılığı ≥ 0,90 ise, "azalacak" ancak ≤ 0,10 ise yazılır; arası "belirsiz" sayılır.
- Model yalnız geçmişteki değişkenliği taşır. 2026–2027'de gelebilecek yeni bir standart değişikliğini ya da laboratuvar ağı değişikliğini bilemez; bu sınırlılık her tabloda yazılır.

**Sonradan değerlendirme (ayrı çalışma).** Tahminler üretildikleri gün SHA-256 ve tarihle saklanır. ATLAS'ın 2026 ve 2027 verileri yayımlandığında %95 kapsama ve MASE ile (Bölüm 5.3'ün ölçütleri) değerlendirilebilir. Bu, modelin gerçekten ileriye dönük bir sınavı olur.

---

## Ek A. Kilitlenen dosyalar ve SHA-256 (10.12.2026; kilitte yeniden doğrulanır)

| Dosya | SHA-256 |
|---|---|
| `data/raw/atlas_official_2026-12-01.csv` | `faf19e1999147e901a71b40b45f0880d888156dd400d169d765f7cec624763de` |
| `data/raw/GLASS_AMR_timeseries_all_2026-12-02.csv` | `02d105323218f210030f5b6081402bce255490ac58ef9bd03545fcec9129b986` |
| `output/03_bolme/k1_bolme.csv` | `70776325eb7b7ae09e37235a44ead08db27f9ea8e34a95eec1d8fa145b89a1cb` |
| `data/external/turetilmis/*` | `data/external/turetilmis/SHA256SUMS_turetilmis.txt` (14 dosya) |
| `renv.lock` | `6bf842b7c79422c87ba4dbe0b0d706dba8e3d332cbb84ff4b62acba6f6fc6f15` |
| CmdStan | 2.40.0 (`output/06c_ortam/cmdstan_surum.txt`) |
| Rehberler, kurgu belgesi, karar notları, kilit öncesi betikler ve çıktıları | `on-kayit/SHA256SUMS_kilit.txt` (kilit anında hesaplandı) |

## Ek B. Karar izleme tablosu

Her kararın ayrıntısı ve seçenekleri, ilgili belgenin "Verilen kararlar" bölümündedir. Bütün kararlar kullanıcının açık seçimiyle verildi.

| Belge | Tarih | Konu | Kararlar |
|---|---|---|---|
| `notlar/10` | 09.12.2026 | Ülke bölmesi (3. adım) | 1 B (UK keşfe, LIE dışarıda), 2 A (büyüklük = 2005–2016 N), 4 A, 6 (tohum 20261208). 7 (güç yetmezse doğrulamayı büyütme) `notlar/21` 5.3 C ile geri alındı |
| `notlar/11` | 09.12.2026 | Betimseller (4. adım) | 1–7 A |
| `notlar/12` | 09.12.2026 | Yol seçimi (5. adım) | 1–6 A (Paket 1 ana yol; permütasyon ve çok değişkenli; dönemler; *Acinetobacter*; R = 0 göstergeleri; çoklu evren çatalları + İsveç 2009) |
| `notlar/13` | 09.12.2026 | Ön kayıt süreci | 1 B, 2 A, 3 A, 4 A (tek seferlik `00-onkayit/` kopyası), 5 A (OSF yok), 6 A |
| `notlar/14` | 09.12.2026 | Paket 1–3 | Toplu varsayılanlar; 1.1–3.3 A. 3.1'in "ikisi de geçemezse keşifsel" kısmı `notlar/27` 1.2 A ile değişti |
| `notlar/16` | 09.12.2026 | Dış liste yöntemi | L1–L6 A; 8.1 netleştirmeleri |
| `notlar/20` | 10.12.2026 | Paket 4, hipotezler | T1–T13 toplu kabul; 4.1–4.15 A |
| `notlar/21` | 10.12.2026 | Paket 5, benzetim ve evren | 5.1 A, 5.2 B, 5.3 C, 5.4–5.9 A; 96 hücre × 1000 tekrar; 11.2: bütün hesaplar Google Cloud'da |
| `notlar/22` | 10.12.2026 | Paketler ve `renv` (6c) | 6c.1–6c.3 A |
| `notlar/23` | 10.12.2026 | Ön kayıt metni | Ö-1–Ö-7 A; keşifsel 2026–2027 tahmini |
| `notlar/24` | 10.12.2026 | Olay işaretleri | E1–E3 eklendi; E4–E7 eklenmedi; olay etkisi analizi eklendi |
| `notlar/25` | 10.12.2026 | Çoklu evren birleşimleri | Ç-1 A, Ç-2 B, Ç-3 A |
| `notlar/27` | 10.12.2026 | Esneklik ve yedek model | 1.1: bu çalışmaya özgü kurallar her zaman değiştirilebilir (usulle); 1.2 A: model düzeltme döngüsü |
| `notlar/28` | 10.12.2026 | Yanıt değişkeni | "c": H1 ve H2'de z² ve logit düzey birlikte birincil; Y-1–Y-7 `notlar/29` üzerinden |
| `notlar/29` | 10.12.2026 | Modelden önceki kararlar | A1–A6 A, B1 A, B2 A, B3 B, B4 A, C1–C3 A, D1–D2 A; onaylar E1, E2, E3 verildi, E4 o anda alınacak, E5 B |

## Ek C. Olay listesi

**Dosyalar.**
- `data/external/turetilmis/06_olay_listesi.csv` (216 satır; SHA-256 `2e5c9aaf927d3e49a5e4a7d6f0e10c05429a59d9e9d932f6cb19212ee9ff43be`).
- `data/external/turetilmis/06b_standart_olaylari.csv` (14 grup × yıl; SHA-256 `c46cac98c3eed29971e2e11c3878a6e0471961b5076416f9db0ed79c741c8780`).

Betik: `scripts/06d_olay_listesi.R` (tohum 20261212), 10.12.2026. Yalnız metaveri okundu.

| Olay türü | Kapsam | Satır |
|---|---|---|
| Sabit liste | ülke–yıl | 9 |
| CLSI→EUCAST tanım olayı (aday A, bileşim hariç) | ülke–yıl | 18 |
| 2019 bileşim olayı | ülke–yıl | 10 |
| Laboratuvar sayısı sıçraması | ülke × patojen × yıl | 132 |
| Nüfus kapsamı değişimi | ülke × ağ × yıl | 8 |
| Ağ değişimi | ülke–yıl | 1 |
| Temsiliyet değişimi (E1) | ülke–yıl ya da ülke × ağ × yıl | 28 |
| Kan kültürü sıçraması (E2) | ülke–yıl | 10 |
| **Toplam (H_D)** | | **216** |
| Standart olayı (E3; yalnız H3) | grup × yıl | 14 |

**Olaylı ülke–yıl sayısı** (herhangi bir türde): doğrulama grubunda 38, keşif grubunda 55.

ATLAS N kuralı (O7: ülke × patojen toplam N'i önceki yıla göre iki katı ya da yarısı) kilitten sonra hesaplanıp eklenecek. H_D'de yalnız 2005–2014 ve metaverisi bilinmeyen hücreler için yedektir; çoklu evrende makalenin yönteminin kompozisyon düzeyi için (Bölüm 12, Ç-2 B) bütün yıllarda kullanılır.

## Ek D. Çoklu evrenin geçerli birleşimleri

Kaynak: `notlar/25` (10.12.2026; kararlar Ç-1 A, Ç-2 B, Ç-3 A). Hesap yapılmadı; çatallar sayıldı ve uyum kuralları uygulandı.

**Elenenler ve düzey değişiklikleri**

| Hipotez | Ne değişti | Kural | Sayı |
|---|---|---|---|
| H1 | Makalenin yönteminde yanıt çatalı tek düzeye iner (yöntem kendi birimiyle, değişim çifti ve Var(d) ile çalışır) | C12 kural 1 | 54 → 45 |
| H1 | "Test başlangıcı" çatalı "pencere" olur: 2015–2025 / 2017–2025 / 2020–2021 hariç; "2019 başlangıç" uyumsuz (öncül yılı yok) | C14; Ç-1 A | düzey sayısı aynı (3) |
| H1 | Makalenin yönteminde "log N" düzeyi N sıçraması ayrımıyla kurulur | C9 Yol D, K12; Ç-2 B | düzey sayısı aynı (3) |
| H3 | Uç değişim düzeyleri "uçlar dahil / uç ülke–yıllar hariç" (GLMM'de kalın kuyruklu hata yok) | Ç-3 A | düzey sayısı aynı (2) |

**Geçerli birleşimler**

| Hipotez | Geçerli birleşim | Hesap |
|---|---|---|
| Bozulma | 54 | test başlangıcı 3 × küçük N 3 × kompozisyon 3 × uç değişim 2 |
| H1-z² | 27 | farkların farkı 3 × 3 = 9 · karma model etkileşimi 3 × 3 = 9 · makalenin yöntemi 3 × 3 = 9 (kompozisyon × pencere) |
| H1-logit | 18 | farkların farkı 9 · karma model etkileşimi 9 |
| H2-z² | 12 | gösterge 2 × dönem 2 × kompozisyon 3 |
| H2-logit | 12 | gösterge 2 × dönem 2 × kompozisyon 3 |
| H3 | 54 | ayrışma tanımı 3 × küçük N 3 × kompozisyon 3 × uç değişim 2 |
| GLASS | 2 | eşleme 2 |
| **Toplam** | **179** | elemeden önce 188 |

**Yanıt başına ayrı evren** (`notlar/29`, A6): H1 ve H2'nin yanıt çatalı iki evrene bölündü; toplam değişmedi (179).

**"Sağlam" eşikleri** ("kestirilemedi" birleşim yoksa): bozulma ve H3'te 54 birleşimin en az 49'unda aynı yön ve en az 27'sinde anlamlılık; H1-z²'de 27'nin en az 25'inde ve 14'ünde; H1-logit'te 18'in en az 17'sinde ve 9'unda; H2-z² ve H2-logit'te 12'nin en az 11'inde ve 6'sında.
