# Deney kurgusu (tek belge)

Son güncelleme: 10.12.2026 · Durum: **TASLAK — kilitli değil.**

- Bu belge kurgunun tek kaynağıdır. `notlar/06` (eski yol haritası), `notlar/07` (ön kayıt taslağı), `notlar/08` (körlük beyanı) ve `notlar/09` (yol haritası) buraya taşındı; o dosyalar artık güncellenmez.
- Kilitlenince bu belgenin son hâli `00-onkayit/on_kayit.md` olarak kopyalanır, SHA-256 özeti ve tarihi alınır, `renv.lock` eklenir (Rehber 02 Aşama 0; R kılavuzu "Kurulum").
- Dayanak: Rehber 02 (Aşama 0–4, H1–H3, H_D, benzetim, çoklu test, Karar özeti, Ek A–C); Rehber 01 B9, B10 (s. 31–37), B13, B26, B27 (s. 93–96).
- İşaretler: ✓ karar verildi · ◐ kısmen · ○ açık. Her satırda önce **rehber varsayılanı**, sonra **seçim** yazılır. Boş kalan satır rehber varsayılanını alır (Rehber 02, Karar özeti).

---

## 1 · Çalışma sırası

| # | Adım | Ne yapılır | Çıktı | Rehber | Durum |
|---|---|---|---|---|---|
| 0 | **Yapısal envanter** | Dosya, sütun, tür, kategori, anahtar, kapsam ve satır–hücre sayıları; SHA-256 | `output/01_yapisal_envanter/`, `notlar/03` | Aşama 1; B1 | ✓ |
| 1 | **Kaynak kararı: tanımsal** | Aynı şey mi ölçülüyor, aynı birim iki kez mi var? Belgeler + payda karşılaştırması (yalnız test edilen izolat sayıları; direnç okunmadı). Sonuç: Bölüm 4 | `raporlar/00-…md`, `raporlar/rapor00/rapor.pdf`, `output/00_payda/` | B9 (1)–(2); Aşama 2a; K1-c | ✓ |
| 2 | **Standartlaştırma ve temizlik** | Her veri kümesi ayrı: ortak şema (ülke ISO3, yıl, patojen, ilaç / grup, örnek, N, R, I, S); R + I + S = N, R ≤ N, %R = R/N tutarlılık kontrolleri; bayraklar (bastırma, S/I yok, PNWT, türetilmiş, SDG, kullanım alt kümesi); veri sözlüğü. Hiçbir satır silinmez. Kontrollerin sonucu yalnız **kaç hücrenin** kuralı bozduğu olarak raporlanır; direnç düzeyi özetlenmez. **GLASS da bu adımda temizlenir:** `Specimen = BLOOD` filtresi, SDG kuralı, ISO3, AB/AEA ve AB/AEA dışı işareti, ilaç → ATLAS grubu eşleme tablosu (Bölüm 4) | `data/derived/` temiz tablolar, temizlik raporu. ATLAS: `scripts/02_atlas_temizlik.R`, `output/02_atlas_temizlik/00_temizlik_raporu.md`. GLASS: `scripts/02_glass_temizlik.R`, `output/02_glass_temizlik/00_temizlik_raporu.md` | Aşama 1; B1, B27 | ✓ ATLAS ve GLASS (09.12.2026) |
| 3 | **Ülke bölmesi (K1-b)** | Ülkeler tabakalı, tek tohumla keşif ve doğrulama yarılarına ayrılır. Tabakalama değişkeni yapısaldır (N, bölge). Bölme dosyası SHA-256 ile mühürlenir; bir kez yapılır | `output/03_bolme/k1_bolme.csv` (SHA-256 `70776325…a1cb`, git etiketi `k1-bolme`), `output/03_bolme/k1_bolme.md`; betik `scripts/03_ulke_bolmesi.R`; kararlar `notlar/10-adim3-ulke-bolmesi.md` | K1; R kılavuzu kural 4 | ✓ (09.12.2026) |
| 4 | **Betimsel parametreler** | Yapısal özetler (N dağılımı, kapsam, eksik yıllar, küçük hücreler, seri uzunluğu) **bütün ülkeler**, bütün yıllar. R = 0 ya da R = N hücrelerinin sayısı direnç bilgisi olduğu için direnç özetlerine aittir (düzeltme, 09.12.2026). Kararlar: `notlar/11-adim4-betimsel-parametreler.md`. Direnç özetleri (%R ortalaması, medyanı, varyansı, SS, çarpıklık, basıklık, aykırı değerler; ülke, patojen–ilaç, yıl kırılımı; histogram, kutu, Q-Q) **yalnız keşif yarısı, eğitim dönemi**. **GLASS:** yapısal özetler (ülke ve yıl kapsamı, seri uzunluğu, N dağılımı, eksik ve küçük hücreler; AB/AEA ve AB/AEA dışı ayrı) bu adımda çıkarılır. **GLASS'ın direnç değerleri (R, %R) kilitten önce hiçbir düzeyde özetlenmez:** bütün yılları test dönemindedir (2018–2024), AB/AEA dışı kısmı tekrar kümesidir (K1-c), AB/AEA kısmı uyum kontrolüne (9. adım) aittir | Betimsel rapor ve grafikler: `scripts/04_betimsel.R`, `output/04_betimsel/`, `raporlar/rapor01/rapor.pdf` | B1; Aşama 1 | ✓ (09.12.2026) |
| 5 | **Yol seçimi (Ek C)** | C1–C11 × A–H; C12 uyum kurallarıyla geçersiz birleşimler elenir; C13 seçim ölçütleri; C14 çoklu evren çatalları. 4. adımın bulguları yolların uygulanabilirliğine girdi olur | Yol tablosu (birincil yol + çatallar): `notlar/12-adim5-yol-secimi.md` (Bölüm 12) | Ek C | ✓ (09.12.2026) |
| 6 | **Ön kayıt ve kilit** | Bu belgenin bütün ○ satırları kapanır; dış listeler toplanır; bölme dosyası, `renv.lock` ile birlikte kilitlenir | `00-onkayit/` + SHA-256 + git etiketi. Süreç kararları: `notlar/13` Bölüm 9; dış listeler: `data/external/turetilmis/`, `notlar/17` | Aşama 0 | ● 6a (dış listeler) ve 6b (Paket 1–5) tamamlandı (10.12.2026; `notlar/14`, `notlar/20`, `notlar/21`); 6c (paketler, `renv.lock`; `notlar/22`) tamamlandı; 6d tamamlandı: ön kayıt 1.0 (`notlar/23`–`29`); 6e kilit 10.12.2026 (etiket `onkayit-v1.0`; `on-kayit/KILIT.txt`); Ö-1–Ö-7 karara bağlandı (`notlar/23`); keşifsel 2026–2027 tahmini (Bölüm 16); olay listesi hesaplandı (E1–E3 dahil, 216 olay; `notlar/24`) ve olay etkisi analizi eklendi; hesaplar Google Cloud'da (`notlar/21` 11.2); çoklu evrenin geçerli birleşimleri karara bağlandı (Ç-1 A, Ç-2 B, Ç-3 A; 179 birleşim; `notlar/25`) |
| 7 | **Temel model** | Keşif yarısında, eğitim döneminde kurulur ve dondurulur; "iyi model" 4 testi | Model ve doğrulama raporu | Aşama 3 | ○ |
| 8 | **Benzetim** | Tip I hata, güç, yanlılık, yanlış alarm; parametreler yalnız eğitim döneminden | Benzetim raporu | Benzetim | ○ |
| 9 | **GLASS AB/AEA uyum kontrolü** | Eşleşen hücrelerde logit farkı: TOST (Δ = K4), Bland-Altman, Lin; ülke düzeyinde kümelenmiş SH; GLASS ilaç → ATLAS grup eşlemesinin ATLAS grup değerine yakınlığı. 2018–2024 direnç değerlerini açtığı için kilitten **ve** 7–8. adımlardan sonra | Uyum raporu | B9; B13; B26; Aşama 2b | ○ |
| 10 | **Bozulma testi (H_A)** | Model 2017 sonrası bozuldu mu, hangi yılda? Doğrulama yarısında | H_A sonucu | Aşama 4 | ○ |
| 11 | **H1, H2, H3, H_D; ardından GLASS tekrarı** | Doğrulama yarısında H1–H3 ve kompozisyon kontrolleri; sonra GLASS AB/AEA dışı tekrar (H2, H3 sınırlı), kilitli analiz değiştirilmeden | Hipotez sonuçları | H1–H3, H_D; K1-c | ○ |
| 12 | **Çoklu test, rapor, yorum** | Holm / BH / BY; etki büyüklükleri ve GA; "verilerle uyumlu ve rakip açıklamalar dışlandı" dili; sapma tablosu; sınırlılıklar | Son rapor | Raporlama | ○ |

**Bölmeden sonra kim neyi görür** (`notlar/02`'den):
| | Keşif yarısı | Doğrulama yarısı |
|---|---|---|
| Yapısal kontroller, sözlük, bastırma, kapsam, N | Evet | Evet |
| Direnç seyri, dönem varyansları, kırılma arama | Evet (Bölüm 13'e yazılır) | Hayır; 7–8. adımlardan sonra, yalnız ön kayıtlı testler |
| Model kurma ve ayarlama | Evet | Hayır |
| Birincil sonuç | — | Evet |

---

## 2 · Ön kaydın yeri: kayıtlı sapma ve araştırmacı beyanı

**Sapma.** Rehber 02 ön kaydı en başa (Aşama 0) koyar. Bu çalışmada ön kayıt 6. adımdadır.

**Araştırmacının beyanı.** Hangi dağılımları ve modelleri kullanacağımı veriye bakmadan kestiremediğim için yöntem kararlarını verinin yapısal özelliklerini gördükten sonra vermek zorunda kaldım. ATLAS ile GLASS arasındaki tanım ve kapsam farkları (kitle, örnek türü, ilaç ya da grup düzeyi, kılavuz, tekilleştirme) ayrımın önden yapılmasını gerektirdi. Bu adımlar hipotezlerin sonucuna dair bilgi vermedi: test dönemine ve doğrulama ülkelerine ait hiçbir direnç değeri görülmedi; hipotezlerin destekleneceğine ya da reddedileceğine dair bir bilgim yok. Bu çalışmadan önce görülmüş olanlar (Ek 1 kesitleri, makale bulguları) Bölüm 13'te ayrıca listelenmiştir.

**Gerekçe.**
1. Yöntemler henüz belli değildi; Bölüm 5–12'deki satırların çoğu açıktı. Erken kilit boş bir planı mühürlemek olurdu.
2. Yöntem seçimi verinin yapısal özelliklerine bağlıdır; bunlar sonuç değil:
   - Seriler kaç yıl uzun? Yerel düzey modelinin ve kırılma testlerinin uygulanabilirliğini belirler (K5, Ek C).
   - Kaç hücrede N küçük, sıfır ya da eksik? K2'yi ve binom / aşırı yayılım tercihini belirler.
   - Eğitim dönemindeki varyans yapısı benzetimin parametrelerini belirler.
3. Dış listeler (EUCAST çiftleri, geçiş yılları, COVID yükü) toplanmadan H1 ve H2'nin karar kuralları yazılamaz.

**Sapmanın doğrulayıcılığı bozmaması için koşul.** Kilitten önceki her karar yalnız şunlara dayanır: yapısal bilgi (bütün veri), eğitim dönemi (2017 öncesi) ve keşif yarısı. Sınama dilimi — 2017–2025 ve doğrulama ülkelerinin direnç değerleri — kilitten önce görülmez.

**Yanlılık değerlendirmesi.**
- ATLAS ile GLASS'ın birleştirilemeyeceğini bilmek tanımsal ve yapısal bir bilgidir; sonuç hakkında bilgi taşımaz, yanlılık yaratmaz.
- Asıl yanlılık riski, hipotezlerin bütün veriyi görmüş bir makaleden gelmesidir. Bunu zaman ayrımı (K6), ülke ayrımı (K1-b) ve kırılma yılları ile COVID döneminin veriden değil dış kaynaktan yazılması (K7–K10) dengeler.

---

## 3 · Araştırma ve hedef kitle

| Öğe | Rehber 02 | Seçim |
|---|---|---|
| Araştırma soruları | H1: ölçüm standartlarının değişmesi tahmin modelini bozdu; H2: COVID etkisi var; H3: bazı ülkeler bazı bakterilerde ayrıştı | ✓ (kullanıcının soruları) |
| Tasarım türü | Doğrulayıcı (confirmatory) | ✓ Keşifsel değil, gerçek hipotez testi (08.12.2026) |
| Hedef kitle | AB/AEA ülkelerinde kan ve BOS'tan izole edilen invazif bakteriler, 2005–2025 | ✓ Kan + BOS; 2005–2025 (6. adım, Paket 1) |
| Deney birimi | Seri: ülke × patojen–antimikrobiyal grup | ✓ Varsayılan (6. adım, Paket 1) |
| Gözlem | Seri × yıl hücresi: R ve N sayımları (yüzde değil) | ✓ Varsayılan (6. adım, Paket 1) |
| Yanıtlar | (1) logit düzey; (2) bir adım ileri tahmin hatası ve aralık kapsaması; (3) aşırı yayılım varyansları | ✓ Varsayılan (6. adım, Paket 1) |
| Blok | Ülke (rastgele etki, küme); patojen (permütasyon bloğu) | ✓ Varsayılan (6. adım, Paket 1) |
| Kovaryatlar | log N, laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı | ✓ Varsayılan (6. adım, Paket 1) |
| Tasarım | Rastgele atamasız, bölünmüş parsel yapılı panelde yarı deneysel tasarım (ana parsel ülke; alt parsel seri ve yıl) | ✓ Varsayılan (6. adım, Paket 1) |
| *S. pneumoniae* penisilin yanıtı | — | ✓ R / N birincil; (R + I) / N ikincil; I payı H1 için ayrıca (6. adım, 2.1) |
| Kuranın dengesizliği | — | ✓ Bölme korunur; log N kovaryat; ülke ağırlıklı (her ülke eşit) duyarlılık; sınırlılık (6. adım, 1.1) |
| Birleşik Krallık'ın rolü | — | ✓ Eğitimde keşif grubunun tam üyesi; birincil testlere girmez; kilit sonrası keşif işlerinde 2017–2019 (6. adım, 1.2) |

---

## 4 · Veri kaynakları ve rolleri

Dayanak: Rehber 02 Aşama 2a ve K1-c; Rehber 01 B9 (1)–(2), B10. Ayrıntı: `raporlar/00-atlas-glass-ayni-izolat-havuzu.md` Bölüm 0–1; `kisa-notlar/01`; standartlar ve literatür `notlar/04`, `notlar/05`.

| Veri | Kullanılan kısım | Rol | Seçim |
|---|---|---|---|
| ATLAS (ECDC, EARS-Net) | AB/AEA + UK; kan ve BOS; grup hücreleri (R, I, S, N) | **Ana veri.** H_A, H1, H2, H3, H_D burada sınanır | ✓ |
| GLASS, AB/AEA dışı | Kan (`Specimen = BLOOD`); 2018–2024; tek ilaç → ATLAS grubuna eşlenir | **Ayrı kitle, tekrar kümesi (K1-c).** H2 sınanır; H3 sınırlı (seriler ≤ 7 yıl); H_A ve H1 sınanmaz (2017 öncesi yok; CLSI kullanan ülkeler; I payı yok) | ✓ |
| GLASS, AB/AEA (20 ülke) + GBR 2018–2019 | Kan; 2018–2024 (GBR yalnız 2019; 2018'de iki SDG satırı) | **Yalnız uyum kontrolü** (1. bölüm, 9. adım). Ana analize ve tekrara girmez: ATLAS ile aynı izolat havuzunun kan kesiti; havuzlamak aynı izolatları iki kez sayar | ✓ |
| GLASS, UK 2020–2024 | 50 hücre | Kullanılmaz (ATLAS'ta karşılığı yok, ayrı veri akışı) | ✓ |
| GLASS, kan dışı örnekler | İdrar, dışkı, ürogenital | Kullanılmaz (hedef kitle invazif izolatlar; ayrı vaka tanımları) | ✓ |
| Emons, ResistanceMap | — | Yalnız revizyon kontrolü (9. adım; Bland-Altman, Lin); duyarlılık analizi yok | ✓ (6. adım, 2.2) |
| GLASS eski derleme | — | Yalnız revizyon kontrolü (9. adım) | ✓ (6. adım, 2.2) |
| WHO TB drroutine | — | Kapsam dışı | ✓ (6. adım, Paket 2) |

| Öğe | Seçim |
|---|---|
| GLASS SDG satırları | ✓ S. aureus yalnız SDG altında olduğu için tutulur; E. coli 3. kuşak sefalosporin SDG satırı tek ilaç satırlarıyla birlikte sayılmaz |
| GLASS ilaç → ATLAS grubu eşleme | ✓ Temsilci ilaç birincil: GLASS grup satırı varsa o (*E. coli* 3GC, MRSA), yoksa tekrar kümesinde en çok hücresi olan ATLAS-tanımlı ilaç; en dirençli ilaç C14 çatalı (Paket 5, 5.5A) |
| "Tekrar tuttu" ölçütü | ✓ Dört sınıf: tuttu (aynı yön, anlamlı — tekrar ailesinde H2–H3 Holm — ve kaynak × etki etkileşimi yok; ortak etki ve I² raporlanır) / yönü tuttu, büyüklüğü farklı / belirsiz / tutmadı. Karşılaştırma iki kaynakta aynı d² modeliyle (Paket 5, 5.6A, 5.7A). Tekrar, uyum kontrolünden bağımsız (5.9A) |
| Tekrarda kompozisyon | ✓ GLASS'ta ülke sayısı 2018'de 65, 2024'te 85; H_D kontrolleri tekrar analizinde de uygulanır |
| AB/AEA uyum kontrolünün karar kuralı | ✓ Birleşim başına TOST Δ = ±0,1 (CR2; küme bootstrap duyarlılık), Bland-Altman ve Lin raporlanır; üç sınıf: uyumlu / ilaç–grup tanım farkıyla uyumlu / açıklanamayan fark. Revizyon kontrolüne de aynı kural (Paket 5, 5.8A) |
| BOS farkı | ✓ ATLAS kan + BOS, GLASS yalnız kan; fark küçük (payda oranı grup medyanları 0,91–1,00), sınırlılık olarak yazılır |

### 4.1 · Not: ATLAS ile GLASS'ın ölçüm düzeyi farkı (09.12.2026)

**İki kaynak neyi sayar.** Bir izolat birkaç ilaçla test edilir ve her ilaç için ayrı bir S, I ya da R sonucu çıkar.
- **ATLAS (EARS-Net) grup düzeyinde sayar.** Gruptaki ilaçlardan en az biriyle test edilen izolat paydaya girer. En az birine dirençli olan izolat "gruba dirençli" sayılır ("en dirençli sonuç" kuralı).
- **GLASS ilaç düzeyinde sayar.** Her ilaç için ayrı N, R ve %R verir.

**Uydurma örnek** (*E. coli*, 3. kuşak sefalosporin; "—" test edilmedi demektir):

| İzolat | Sefotaksim | Seftriakson | Seftazidim |
|---|---|---|---|
| 1 | R | R | R |
| 2 | S | S | R |
| 3 | S | S | S |
| 4 | R | — | S |
| 5 | — | S | — |

- ATLAS: N = 5, R = 3 (izolat 1, 2, 4), grup %R = 60.
- GLASS: sefotaksim 2/4 (%50), seftriakson 1/4 (%25), seftazidim 2/4 (%50).

**Grup değeri ilaç satırlarından kurulamaz.** Grup R'si "en az bir ilaca dirençli kaç farklı izolat var" sorusunun yanıtıdır; ilaç satırları aynı izolatın kaç satırda sayıldığını göstermez.
- R'leri toplamak çakışmayı iki kez sayar: 2 + 1 + 2 = 5, oysa gerçek değer 3.
- En büyük R'yi almak eksik kalır: 2, oysa gerçek değer 3. İzolat 2 ile 4'ü tek bir ilaç birlikte yakalamaz.
- Payda da tutmaz: her satırda N = 4, grupta N = 5. Her izolat aynı ilaçlarla test edilmemiştir.
- Genel olarak grup değeri yalnız iki sınır arasına sıkıştırılabilir: alt sınır en dirençli tek ilaç, üst sınır R'lerin toplamıdır (payda da belirsiz). İstatistik diliyle grup değeri P(A ∪ B ∪ C)'dir; bunu hesaplamak ortak dağılımı, yani izolat düzeyindeki veriyi gerektirir. GLASS yalnız marjinalleri yayımlar.

**Farkın büyüklüğü.**
- Ortak mekanizmalı ilaçlarda (örneğin ESBL'nin 3. kuşak sefalosporinlerin hepsini etkilemesi, florokinolonlar) çakışma yüksektir; en dirençli ilaç grup değerine yakın düşer.
- Mekanizmanın ilaca göre değiştiği gruplarda (ertapenem ile imipenem, gentamisin ile amikasin) fark büyüyebilir.
- Ülkeler ve yıllar arasında test edilen ilaçlar değişirse, direnç sabit kalsa bile tek ilaç %R'si kayabilir. Bu, çalışmanın ölçtüğü yıllar arası değişkenliğe yapay bir bileşen ekleyebilir.

**Kurguya etkisi.**
- GLASS'taki her "grup değeri" bir yaklaşımdır.
  - **Temsilci ilaç** kuralı sistematik olarak düşük kalır, ama bu sapma zaman içinde görece sabittir.
  - **En dirençli ilaç** kuralı grup değerine daha yakındır; ancak seçilen ilacın yıldan yıla değişmesi yapay oynaklık ekler ve kural R değerlerine bakmayı gerektirdiği için ancak kilitten sonra uygulanabilir.
  - Birincil kural açık (yukarıdaki tablo).
- İki kaynağın havuzlanmamasının gerekçelerinden biri budur. GLASS AB/AEA yalnız uyum kontrolüne girer (9. adım); bu kontrol ölçüm farkının büyüklüğünü doğrudan ölçer. GLASS AB/AEA dışı ayrı bir tekrar kümesidir.
- Tekrar tutmazsa olası açıklamalardan biri bu ölçüm farkıdır; "tekrar tuttu" ölçütü yazılırken sınırlılık olarak belirtilir.
- **İstisna MRSA.** GLASS'taki *S. aureus* "Methicillin resistance" satırı ATLAS'taki gibi bir tanım satırıdır (oksasilin ya da sefoksitin sonucundan türetilir); ölçüm düzeyi farkı burada neredeyse yoktur.

---

## 5 · Zaman ve ülke ayrımı (K1, K6)

| Öğe | Rehber 02 | Seçim |
|---|---|---|
| Zaman ayrımı (K6) | 2005–2014 eğitim / 2015–2016 doğrulama dilimi / 2017–2025 test; genişleyen pencere | ✓ Rehberin varsayılanı (5. adım, 09.12.2026): 2005–2014 eğitim, 2015–2016 iç doğrulama dilimi, 2017–2025 test, genişleyen pencere. "İyi model" kuralı olaylı ülke–yıllar dahil ve hariç raporlanır. Güç yetmezse eğitim 2000'e çekilir |
| Ülke ayrımı (K1-b) | Tabakalı ülke yarıları; büyüklük ve bölgeye göre; sabit tohum | ✓ Yapıldı (09.12.2026): 30 ülke, 15 keşif / 15 doğrulama; LI bölme dışı, UK zorla keşif; bölge = başkent boylamıyla Batı / Orta / Doğu (10'ar); büyüklük = 2005–2016 toplam N; 6 tabaka × 5; tohum 20261208; görülmüş ülkeler için ek kural yok. Ayrıntı `notlar/10`, sonuç `output/03_bolme/` |
| GLASS tekrarı (K1-c) | GLASS AB/AEA dışı | ✓ Bölüm 4 |
| Yedek kural | Benzetim 15 ülkeyle gücün yetmediğini gösterirse K1-a, sonuç "keşifsel" | ✓ Güç ≥ 0,80, orta etkiye (z² +0,42, kapsama %90) karşı, tek yönlü α = 0,05/3 (Paket 5, 5.1A). Yetmezse: (i) eğitim 2000'den başlar; (ii) yine yetmezse rehberin yedeği (bütün ülkeler, "keşifsel"). Ülke aktarma yok (5.3C; 3. adımdaki (ii) maddesi geri alındı) |

K1-b ayrıntıları (`notlar/02` S2–S6). **Kapandı (09.12.2026);** verilen kararlar yukarıdaki satırda ve `notlar/10`'da. Aşağıdaki tablo ilk önerileri tarihî kayıt olarak gösterir:
| Soru | Seçenekler | Öneri |
|---|---|---|
| S2 · Evren | UK: normal bölme / zorla keşif / dışarıda. LI: normal / yalnız betimsel | UK zorla keşif (2020 sonrası yok); LI bölme dışı (2022–2025) |
| S3 · Tabakalama | Büyüklük: eğitim dönemi toplam N ya da nüfus. Bölge: M49 dört bölge ya da iki bölge. Tek sayılı tabakada fazla ülke: rastgele ya da doğrulamaya | Eğitim dönemi N + iki bölge = 4 tabaka; fazla ülke rastgele |
| S4 · Görülmüş ülkeler | Saf rastgele / NL ve DE zorla keşfe / görülen yedi ülke keşfe | NL ve DE zorla keşfe (sonuç değişkeninde H1 izi görüldü) |
| S5 · Tohum | Veriye bakmadan, tek seferlik | `20261208`; R varsayılan RNG; algoritma ve liste `00-onkayit/k1_bolme.md` |
| S6 · Yedek kural | Rehberdeki gibi | Kabul |

---

## 6 · Yol seçimi (Ek C)

| Öğe | Rehber 02 | Seçim |
|---|---|---|
| Aşamalar | C1 doğrulama, C2 analiz birimi, C3 kaynak, C4 temel model, C5 bozulma, C6 H1, C7 H2, C8 H3, C9 rakip açıklama, C10 benzetim, C11 çıkarım | ✓ 5. adım (09.12.2026): `notlar/12`, Bölüm 7 ve 12 |
| Ana yol | Karma: Aşama 3'te Yol B (Bayesçi hiyerarşik), H1 ve H2'de Yol C (ekonometrik nedensel), H3'te Yol A ile C, bozulmada Yol A ve C | ✓ Rehberin karması (Paket 1) + iki ayar: geçici hata kalın kuyruklu, varyanslar patojen–grup başına. Beta-binom karma model yardımcı (ayrı duyarlılık); makale modeli köprü (betimsel). Hipotez testleri frekansçı; Bayesçi model yalnız tahmin ve z üretir. Birim: hücre (R, N); farkların farkında ampirik logit. *Acinetobacter*: temel modelde (varyansları Gram-negatiflerle ortak) ve H2'de; bozulma ve H3 birincilinde yok. R = 0 ağırlıklı dört gösterge: logit düzeyli farkların farkı birincilinde yok |
| Tamamlayıcı aileler (E–H) | Birincil olmaz; sağlamlık ve çoklu evren için | ✓ Permütasyon (H) H1, H2, H3 yanında; çok değişkenli (G) bozulma ve H3 için ikincil, keşifsel; E ve F yok |
| C3 kaynak | — | ✓ Bölüm 4 (ATLAS ana; GLASS AB/AEA dışı tekrar) |
| C12–C14 | Uyum kuralları, seçim ölçütleri, çoklu evren | ✓ Uyum kurallarına uygun; çatallar Bölüm 11 |
| Bayesçi önseller | Önseller kilitlenir; duyarlılık raporlanır | ✓ Zayıf bilgili, veriden bağımsız; önsel öngörü kontrolü yalnız denetim; ölçekler ×0,5 ve ×2 duyarlılık; kesin dağılımlar ön kayıt metninde (6. adım, 3.2) |

---

## 7 · Karar noktaları K1–K12

| K | Soru | Rehber varsayılanı | Seçim |
|---|---|---|---|
| K1 | Keşif–doğrulama | b + c: tabakalı ülke yarıları + GLASS AB/AEA dışı tekrar; güç yetmezse a, "keşifsel" | ✓ b + c. c: Bölüm 4. b: 3. adımda yapıldı (Bölüm 5; `output/03_bolme/`) |
| K2 | Küçük / bastırılmış hücreler | Sayımlarıyla modelde; "iki yılda da N ≥ 30" duyarlılık | ✓ Varsayılan (zaten çatal) |
| K3 | Makalenin %5–70 filtresi | Birincilde hayır; duyarlılıkta evet | ✓ Varsayılan |
| K4 | Eşdeğerlik sınırı Δ | Logit ölçeğinde ±0,1 | ✓ ±0,1 logit (logit düzey); z² için ±0,17, rehberin %93–97 kapsama bandından (6. adım, Paket 4: T1, 4.5) |
| K5 | Model ailesi | B: hiyerarşik binom yerel düzey (ana); A: binom GLMM (yardımcı); C: Var(d) (köprü); D (seri başına ARIMA) kullanılmaz; E (GEE) duyarlılık | ✓ Rehberin varsayılanı (5. adım): Bayesçi yerel düzey ana, rehberin eğilim terimiyle (Ö-1A; kalın kuyruklu geçici hata, grup başına varyans; önseller Ö-2A, keşif 2005–2014'te dondurma Ö-3A); beta-binom GLMM yardımcı; Var(d) köprü; ARIMA yok. GEE duyarlılığı: H1 ve H2'nin logit düzey yanıtlarında, AR(1), ülke kümeli (Paket 5, T8) |
| K6 | Zaman ayrımı | 2005–2014 eğitim / 2015–2016 doğrulama / 2017–2025 test; genişleyen pencere | ✓ Bölüm 5 |
| K7 | Kırılma yılı | Önceden yazılı yıllarda (2019, 2020) panel Chow öngörü birincil; sup-Wald ikincil | ✓ 2019 ve 2020 Chow (Holm) + kapsama < %93 koşulu; sup-Wald, kapsama, Christoffersen ikincil (6. adım, 3.3) |
| K8 | Standart geçiş yılı | Ülkenin geçiş yılı (EARS-Net protokolü ve ülke özetleri) | ✓ Ortak 2019 (ülke özetleri sürüm bilgisi vermiyor); 2020 duyarlılık; CLSI→EUCAST geçişleri olay (`notlar/16`, L3) |
| K9 | COVID dönemi | 2020–2021 birincil; 2022 olay çalışmasında ayrı katsayı | ✓ Varsayılan; 2020–2022 çatal (Paket 4, T2) |
| K10 | Dış COVID verisi | Eurostat aşırı ölüm (demo_mexrt) birincil; ECDC yoğun bakım duyarlılık | ✓ Varsayılan; yıllık çevirme, eksik kuralı ve GLASS için DSÖ yıllık P-skoru (`notlar/16`, L5 ve 8.1) |
| K11 | Ayrışma tanımı | b (eğim) + c (kırılma) birincil; a (düzey) betimsel; d (varyans) ikincil | ✓ Eğim küresel testte, kırılma tek tek işaretlemede birincil (Paket 4, T3) |
| K12 | Metaveri doğrulanamazsa | "Bilinmiyor" kodu; yedek: ATLAS'ın N'i (log N, N sıçraması kuklası) | ✓ Varsayılan |

---

## 8 · Hipotezler

### 8.0 · "İyi model" kuralı (Aşama 3, doğrulama diliminde)
1. MASE < 1 (naif tahminden iyi). 2. Diebold-Mariano (HLN düzeltmeli): naif ve doğrusal trendden iyi. 3. Mincer-Zarnowitz (HAC SH): a = 0, b = 1 reddedilmez. 4. %95 aralık kapsaması %93–97 içinde eşdeğer (TOST); Kupiec ve Christoffersen.
Geçemezse Aşama 4'e geçilmez; düzeltme "keşifsel" raporlanır. — Seçim: ✓ Keşif serileri birlikte; grup başına raporlanır; olaylı ülke–yıllar dahil/hariç. Önceden yazılı yedek: Bayesçi model geçemez, karma model geçerse temel model karma model; ikisi de geçemezse keşifsel (6. adım, 3.1)

### 8.1 · H_A: Model bozuldu mu? (ön koşul)
- Kestirilecek büyüklük: standartlaştırılmış tahmin hatası z = (y − ŷ)/SE'nin yıllara göre varyansı ve %95 aralık kapsaması.
- H0: test döneminin z'leri eğitimdekilerle aynı dağılır (varyans 1, kapsama %95). H1: belli bir yıldan sonra hata varyansı ya da yanlılık artar, kapsama düşer.
- Testler: panel Chow öngörü (birincil, yıllar önceden yazılı); panelde sup-Wald (bootstrap p); Giacomini-Rossi; CUSUM (grafik); kapsama + Christoffersen (yıl düzeyi küme bootstrap); varyans bileşeni LRT (χ² karışımı).
- Zamanlama tablosu: 2017 → kompozisyon öne çıkar; 2019 → H1 güçlenir; 2020 → H2 güçlenir; kademeli → H1 ve H_D; bozulma yok → H1, H2 düzey etkisi olarak sınanır.
- GLASS tekrarı: sınanmaz (2017 öncesi yok).
- Seçim: ✓ Yıllar ve karar kuralı K7'de (6. adım, 3.3)

### 8.2 · H1: Standart değişikliği
- Kestirilecek büyüklük: geçişten sonra etkilenen çiftlerde z² varyans artışının etkilenmeyenlerdeki artıştan farkı.
- H0: δ = 0. H1: δ > 0 (tek yönlü).
- Ayırt edici öngörüler: (1) kalıcı basamak; (2) yalnız kırılma noktası / kategori tanımı değişen çiftlerde; (3) I payı sıçrar, R/N sabit kalabilir (Ek 1 K12'de görüldü → keşif); (4) başlangıç yılı ülkeye göre değişir.
- Gruplar: müdahale (EUCAST 2019 v9.0 ve sonraki sürümlerde kırılma noktası ya da I tanımı değişen çiftler; EARS-Net 2020 aminoglikozit grubunun GEN, TOB ile sınırlanması); kısmen etkilenen (ayrı grup); kontrol. Liste sürüm notlarından, veriden değil.
- Model: kademeli olay çalışması; Callaway–Sant'Anna ya da Sun–Abraham. Yanıtlar: z², logit(R/N), I payı (multinom).
- Kontroller: ön trend TOST; plasebo yıllar 2014, 2015; plasebo çiftler; patojen blokları içinde permütasyon.
- Çıkarım: ülke düzeyinde wild cluster bootstrap (H1 metni) / CR2 + Satterthwaite birincil, wild bootstrap duyarlılık (Ek B). ✓ CR2 + Satterthwaite birincil, wild cluster bootstrap duyarlılık (Ek B; Paket 4, T6).
- Karar kuralı: z²'de δ'nın alt GA > 0 **ve** ön trendler eşdeğer **ve** plasebolar boş **ve** dengeli panelde korunuyor.
- GLASS tekrarı: sınanmaz (CLSI kullanan ülkeler; geçiş öncesi yalnız 2018; I payı yok).
- Seçim: ✓ Paket 4 (`notlar/20`, 10.12.2026): *Acinetobacter* birincilde yok (4.1A); müdahale 6 grup (2019: üç karbapenem; 2020: üç aminoglikozit), kontrol hiç değişmeyen 8 grup, henüz değişmemiş kontrol duyarlılık (4.2A); ülke × yıl sabit etkileri + hastane sınıfı × 2020–2021, Sun–Abraham birincil, Callaway–Sant'Anna duyarlılık (4.3A, rehbere ek); 2017 v7.0 florokinolon olay terimi ve bozulma ayrımı kuralı (4.4A); karar kuralı: δ tek yönlü Holm p < 0,05, öncül k = −4..−2 her biri %90 GA ±0,17 içinde, plasebo yıllar 2014–2015 ve 8 plasebo grup boş, dengeli panel ve kompozisyon kovaryatlarıyla korunuyor (4.5A, 4.6A); 2019 bileşim olayı için H1 duyarlılığı (4.13A); doz tablosu işareti kullanılmaz (4.15A)

### 8.3 · H2: COVID
- Kestirilecek büyüklük: 2020–2021'de z² varyans artışının COVID yüküyle eğimi (doz-yanıt).
- H0: COVID yükü × dönem = 0. H1: > 0.
- Öngörüler: (1) nabız ve geri dönüş; (2) hastane kaynaklı patojenlerde (Acinetobacter, E. faecium, K. pneumoniae karbapenem) daha büyük; (3) COVID yükü yüksek ülkelerde daha büyük; (4) N değişir (log N ile ayrılır).
- Tasarım: ortak nabız (yıl sabit etkisi yok); patojen sınıfı × dönem DiD; yoğunluk × dönem (yıl sabit etkisiyle; en güçlü kanıt); olay çalışması 2017–2025.
- Karar kuralı: yoğunluk × dönem alt GA > 0 **ve** olay çalışmasında 2022 sonrası geri dönüş **ve** log N eklendikten sonra sürüyor.
- GLASS tekrarı: **sınanır.** Dönemler 2018–2019 / 2020–2021 / 2022–2024; AB/AEA dışı ülkeler için COVID yükü ayrı kaynaktan (Bölüm 12).
- Seçim: ✓ Paket 4: yoğunluk = o yılın Eurostat aşırı ölüm yüzdesi (2020, 2021; 2022 ayrı), log N birincil modelde (T10); geri dönüş: 2023–2025 olay katsayıları ortalaması 2020–2021 ortalamasından tek yönlü anlamlı küçük (4.7A); ECDC yoğun bakım ≥ 40 hafta, ölçeklemesiz, Avusturya bilinmiyor (4.8A); Cassini duyarlılıkları: yalnız doğrudan 21 grup ve ağırlıksız sınıf (4.9A)

### 8.4 · H3: Ayrışma
- Tanım: bir ülke–serinin Avrupa ortak yörüngesinden, örnekleme hatası ve ortak aşırı yayılımın açıklayamayacağı kadar ve kalıcı biçimde uzaklaşması.
- Küresel (birincil): H0: ülke × seri rastgele eğim varyansı = 0; LRT, χ² karışımı.
- Tek tek (keşifsel): büzdürülmüş sapma (ampirik Bayes), Laney p′ huni grafiği, Benjamini-Yekutieli.
- Üç eleme: kalıcılık (≥ 2 yıl); metaveri olayıyla örtüşme; tür içi tutarlılık. Sonuç sınıfları: epidemiyolojik aday, kompozisyon adayı, tanım adayı, geçici.
- İşaretleme kuralı keşif yarısında ayarlanır, doğrulamada değiştirilmeden uygulanır.
- GLASS tekrarı: **sınırlı sınanır** (küresel varyans testi; seriler ≤ 7 yıl, kalıcılık elemesi dar).
- Seçim: ✓ Paket 4: küresel kural LRT Holm p < 0,05 ve eğim SD × 8 ≥ 0,1 logit (4.10A); işaretleme BY q, kalıcılık (sonraki ≥ 2 yıl, Laney 2σ), metaveri penceresi t ± 1, tür içi nominal %5; ayar yalnız q ∈ {0,01; 0,05; 0,10} ve kalıcılık ∈ {2; 3}, benzetimde yanlış alarm ≤ %5 (4.11A)

### 8.5 · H_D: Kompozisyon (zorunlu rakip)
- Testler: (1) dengeli panelle tekrar; (2) log N kovaryatı; (3) metaveri kovaryatları; (4) olay kuklası ve olaylı ülke–yıllar dışarıda; (5) bir ülke dışarıda (jackknife).
- Bilinen olaylar (Ek 1): UK 2016 ve 2020, İtalya 2018, Yunanistan ve Kıbrıs 2019, Fransa 2020 ve 2023, Almanya 2024. **Eklenen (5. adım, 4. adımın yapısal bulgusu):** İsveç 2009 (toplam N 29.191 → 8).
- Karar kuralı: H1, H2 ya da H3'ün etkisinin GA'sı dengeli panelde ve kompozisyon kovaryatlarıyla da sıfırı dışlamalı; aksi hâlde "kompozisyon değişimiyle karışık".
- GLASS tekrarında da uygulanır (ülke sayısı 65 → 85).
- Seçim: ✓ Paket 4: dengeli panel ve kompozisyon kovaryatlarının tanımı (T12); olay listesi = Ek 1 + İsveç 2009 + CLSI→EUCAST aday A (28) + 2019 bileşim olayı (ayrı tür) + Liste 5 kuralı (laboratuvar oranı ≥ 1,5 ya da ≤ 1/1,5; kapsam ≥ 20 puan; ağ değişimi) + ATLAS N kuralı (iki katı / yarısı) (4.12A–4.14A)

---

## 9 · Benzetim deneyi
- Sorular: Tip I hata (kompozisyon olayı varken), güç (15 ülke), yanlılık (TWFE ile Callaway–Sant'Anna; β kestiricisi), ayrışma kuralının yanlış alarmı.
- Faktörler: standart etkisi (yok / küçük / orta), COVID nabzı (yok / var), kompozisyon olayı (yok / var), aşırı yayılım (düşük / yüksek), geçiş zamanlaması (ortak / kademeli), ülke sayısı (15 / 30).
- Kurallar: parametreler yalnız eğitim döneminden; çok hücrede 2^k tarama sonra çözünürlük V kesirli faktöriyel; hücre başına ≥ 1000 tekrar, tohum raporlanır; ortak rastgele sayılar.
- Karar kuralı: Tip I hatası %5'ten Monte Carlo hata payını aşacak kadar uzak olan yöntem kullanılmaz ya da düzeltilir; benzetim sonuçları gerçek analizden önce raporlanır.
- Seçim: ✓ Paket 5 (`notlar/21`): etki büyüklükleri küçük 0,17 / orta 0,42 (kapsamaya bağlı), COVID ve kompozisyon olayı büyüklükleri, aşırı yayılım çeyrekleri (5.1A); benzetimin tamamı Bayesçi temel modelle (5.2B): tam faktöriyel 96 hücre × 1000 tekrar, Google Cloud (`teori1453`); buluta yalnız yapay veri ve keşif eğitim parametreleri; her makine açılışı ayrıca onaylı. Faktörler ve kurallar T1–T4

---

## 10 · Çoklu test ve raporlama

| Düzey | Hipotezler | Düzeltme |
|---|---|---|
| Ön koşul | H_A | Sabit sıra: H1 ve H2'nin "bozdu" kısmı ancak H_A reddedilirse yorumlanır |
| Birincil | H1 (z² DiD), H2 (yoğunluk × dönem), H3 (küresel ayrışma varyansı) | Holm, aile boyu α = 0,05 |
| İkincil | S/I/R biçimi, patojen sınıfı, olay çalışması katsayıları | Benjamini-Hochberg |
| Keşifsel | Tek tek ülke–seri ayrışmaları | Benjamini-Yekutieli |
| Tekrar | GLASS AB/AEA dışı: H2, H3 | "Tekrar tuttu" ölçütü (Bölüm 4) |

- Etki ölçüleri: odds oranı, yüzde puanı farkı, varyans oranı, kapsama farkı; %95 GA. p-değeri tek başına yorumlanmaz.
- Raporlama: B8 kontrol listesi, RECORD; "verilerle uyumlu ve rakip açıklamalar dışlandı"; sapma tablosu; sınırlılıklar (ekolojik, olasılıksız örneklem, veri kısmen görüldü).
- Seçim: ✓ Tekrar ailesi: H2 ve H3 arasında Holm (5.7A). Diğer satırlar T5–T6 (Paket 5)

---

## 11 · Çoklu evren (C14)
- Birincil yol bu ön kayıtta kilitlenir. Hipotez başına 3–4 çatal ve "sağlam" denme kuralı önceden yazılır.
- Seçilen çatallar (5. adım, 09.12.2026; ayrıntı `notlar/12`, Karar 6):
  - Bozulma: test başlangıcı (2017 / 2019 / 2020–2021 hariç) · küçük N (yok / N ≥ 20 / iki yılda da N ≥ 30) · kompozisyon (yok / log N / olaylı ülke–yıllar dışarıda) · uç değişim (kalın kuyruklu hata / uç ülke–yıllar hariç).
  - H1: yöntem (kademeli farkların farkı / karma model etkileşimi / makalenin ayrı parametreleri) · yanıt (z² / logit düzey) · kompozisyon · test başlangıcı.
  - H2: COVID göstergesi (Eurostat / ECDC) · COVID dönemi (2020–2021 / 2020–2022) · kompozisyon · yanıt.
  - H3: ayrışma tanımı (eğim / kırılma / ortak hareketten kopma) · küçük N · kompozisyon · uç değişim.
  - GLASS tekrarı: ilaç → grup eşleme (temsilci / en dirençli).
  - Bayesçi ve karma model karşılaştırması çatal değil, ayrı duyarlılık analizi. "Sağlam" kuralı 6. adımda yazılır.
- Seçim: ✓ "Sağlam": birincil kuralı sağlıyor, birleşimlerin ≥ %90'ında aynı yön ve ≥ %50'sinde anlamlı (tek yönlü, nominal %5); "yönce sağlam" ve "sağlam değil" sınıfları; birincil sağlanmazsa evren betimsel (Paket 5, 5.4A). Kurgu T7

---

## 12 · Kilitten önce dışarıdan toplanacaklar

| Girdi | Hipotez | Durum |
|---|---|---|
| EUCAST sürüm notlarından etkilenen / kısmen / etkilenmeyen çift listesi | H1 | ✓ Çıkarıldı ve bağımsız denetlendi (`scripts/06a2_dis_liste_denetimi.R`, `notlar/19`) (`scripts/06a_dis_listeler.R`, `data/external/turetilmis/01_*.csv`, `notlar/17`; L2A birincil: 9 etkilenen / 4 kısmen / 13 etkilenmeyen; `v10.0` notu Paket 4'te; `AMR` paketi kontrolü 6c'de) |
| Ülkelerin EUCAST geçiş yılları | H1 (K8) | ✓ Çıkarıldı ve bağımsız denetlendi (`scripts/06a2_dis_liste_denetimi.R`, `notlar/19`) (`02_eucast_gecis_yillari.csv`; ortak 2019, 2020 duyarlılık; CLSI→EUCAST geçiş eşiği onaylanmadı, üç aday kural ve 2019 bileşim olayı Paket 4'te) |
| Patojenlerin hastane bağlantısı sınıflaması, kaynağıyla | H2 | ✓ Çıkarıldı ve bağımsız denetlendi (`scripts/06a2_dis_liste_denetimi.R`, `notlar/19`) (`03_hastane_baglantisi_sinifi.csv`; Cassini 2019 `mmc1.pdf` s. 216 + Tablo 1 vaka-ağırlıklı: 20 hastane / 6 toplum; `notlar/16` 8.1) |
| Ülke–yıl COVID yükü: Eurostat, ECDC; yıllığa çevirme kuralı, eksik ülke–yıl kuralı | H2 (K10, Ek A) | ✓ Çıkarıldı ve bağımsız denetlendi (`scripts/06a2_dis_liste_denetimi.R`, `notlar/19`) (`04a_covid_yuku_eurostat.csv`: 30/30 tam, GBR bilinmiyor; `04b_covid_yuku_ecdc_icu.csv`: 16 ülke + `n_hafta`) |
| AB/AEA dışı ülkeler için ülke–yıl COVID yükü (Eurostat kapsamaz, ayrı kaynak) | H2 GLASS tekrarı | ✓ Çıkarıldı ve bağımsız denetlendi (`scripts/06a2_dis_liste_denetimi.R`, `notlar/19`) (`04c_covid_yuku_dso_glass.csv`; DSÖ 2020–2021 yıllık P-skoru: 54/57 tam, `HKG/PSE/XKX` bilinmiyor) |
| Ek 1 E1.4 metaverisinin ECDC tablolarından doğrulanması | H_D (K12) | ✓ Çıkarıldı ve bağımsız denetlendi (`scripts/06a2_dis_liste_denetimi.R`, `notlar/19`) (`05_metaveri_ecdc.csv`: 5 000 satır, 0 NA/belirsiz; `05b` 63 rapor farkı, `05c` 53 Ek 1 çelişkisi) |
| Ham dosyaların SHA-256 özetleri ve indirme tarihleri | Aşama 1 | ◐ ATLAS ve GLASS tarihleri dosya adında; `dis-veriler/` bilinmiyor; dış dosyalar `data/external/KAYNAKLAR.md` |

---

## 13 · Körlük beyanı: kilitten önce görülenler

Rehber 02, Aşama 0: "Görülen her bilgi ön kayıtta 'görüldü' diye listelenir." Birincil sonuç görülmeyen bir kesimde doğrulanır (K1). Bu liste kilide kadar güncellenir.

### 13.1 · Ek 1 kesitleri (hepsi görülmüş sayılır)

Ek 1 (`rehberler/05-Ek1-veri-onbilgileri.pdf`, 7 Aralık 2026) ham dosyalardan seçilmiş satırları gösterir ve projenin belge setindedir. Analizi yürüten Claude bu belgeyi okudu; araştırmacı (kullanıcı) kesitleri incelemedi, yalnız hipotezleri biliyor (beyan, 09.12.2026). Belge analiz ekibinin elinde olduğu için kesitler ihtiyaten "görüldü" sayılır.
Sonuç değişkenine dokunanlar:
| Kesit | Ne görüldü | Ülke / yıl | İlgili hipotez |
|---|---|---|---|
| K12 | P. aeruginosa piperasilin-tazobaktam: S, I, R ve N sayımları; S'nin bir yılda sıfıra inmesi, R'nin aynı düzeyde kalması | NL, DE · 2016–2023 | **H1** (öngörü 3) |
| K13 | E. coli aminoglikozit: I'nın iki yıl şişip geri inmesi | DE, NL · 2016–2023 | **H1** |
| K10 | Aynı seri iki kaynakta (ATLAS R, ResistanceMap I + R) | Ek 1'de | Kaynak uyumu |
| K11 | S. pneumoniae penisilin: %R yerine PNWT | Ek 1'de | Tanım |
| K9 | Küçük hücreler, "-" ve 10'luk paydalar | Ek 1'de | K2 |
| K21 | İtalya 2019, E. coli, kan: üç dosya, üç payda | IT · 2019 | Kaynak uyumu |
| K22 | Eski GLASS ve yeni döküm farkları (İsveç 2020 idrar, Letonya 2019) | SE, LV | Revizyon |

Yalnız N / metaveri gösterenler (sonuç değil, H_D kovaryatı): K17 (IT: N, laboratuvar, kapsam 2017–2018), K18 (EL laboratuvar düşüşü 2019), K19 (UK, FR, EL, CY: E. coli florokinolon test edilen N, 2014–2025), K20 (FR 2023 yalnız pnömokok). Yapısal: K1–K8, K14–K16, K23.

### 13.2 · Metaveri
- Ek 1 E1.4: bütün ülkeler için 2015–2025 nüfus kapsamı, temsiliyet, laboratuvar sayısı, kan kültürü oranı (ECDC ülke özetlerinden).
- Rehber 01 B10: ATLAS'ta (UK ve LI hariç) test edilen izolat toplamı 2014'te ≈ 746 bin, 2019'da 1,25 milyon, 2024'te 1,9 milyon.

### 13.3 · Makale ve paketten bilinen bulgular (geçersiz sayılsa da görüldü)
- Makale: yıllar arası değişkenlik örnekleme hatasını aşıyor; varyans biçiminde β, 2017 öncesi ≈ 0,95, sonrası ≈ 2,10.
- Paket raporu 90: dünya GLASS'ta örneklemeyi aşan değişkenlik ve tür içi birlikte hareket "doğrulandı"; 2017 sonrası dik varyans biçimi dünyada görülmedi.
- Paket raporu 84: "gürültü rejimi değişikliği" yorumunun iki öngörüsü desteklenmedi.
- Rehber 02 (makaleden): 2000–2017'nin 11 304 kaydının 971'i üçüncü taraf kopyalarla farklı; ECDC kaynağına göre Acinetobacter kan dolaşımı enfeksiyonları 2020–2021'de yarıdan fazla arttı.
- **Kapsam (09.12.2026, değerlendirme üzerine):** Analist doğrulama verisini görmedi; hipotezlere yol açan sonuçlar ekipçe biliniyor (bütün ülkeleri kapsayan makale ve paketin bulguları).
- Not: Bu bulgular kurgunun bazı yıllarını (2017, 2019, 2020) öne çıkarır. Kırılma yılları ve COVID dönemi bu yüzden veriden değil, dış kaynaktan yazılır (K7, K8, K10).

### 13.4 · Bu çalışmada görülenler — yalnız yapısal
- Yapısal envanter (`output/01_yapisal_envanter/`): sütun adları ve türleri, kategori değerleri (ülke, patojen, ilaç, gösterge, örnek türü), anahtar tekilliği; ülke–yıl kapsamı (ATLAS yıl başına ülke sayısı; UK 2000–2019, LI 2022–2025; GLASS yıl başına ülke; GLASS'ta AB/AEA ülkeleri ve yılları); hücre, seri, ülke–yıl sayıları; alt küme başına payda (N) toplamı; "-" işaretlerinin sayısı ve yeri.
- Payda karşılaştırması (08–09.12.2026; `scripts/00_glass_atlas_payda.R`, `output/00_payda/`): 2018–2024 için 20 AB/AEA ülkesi + UK'de (toplam 21 ülke; ilk yazımda "21 AB/AEA ülkesi + UK" diye yanlış sayılmıştı) **ülke × yıl × grup düzeyinde test edilen izolat sayıları (N)** hem ATLAS'ta hem GLASS'ta görüldü; GLASS/ATLAS payda oranları ülke, grup ve yıl kırılımında özetlendi. Bu dönem test dönemidir ve N, H2 karar kuralında ve H_D'de kovaryattır (log N). Ülke–yıl N değerleri `02_ilac_duzeyi_eslesme.csv` ve `03_grup_duzeyi_eslesme.csv` dosyalarında duruyor.
- ATLAS temizliği (09.12.2026; `scripts/02_atlas_temizlik.R`, `output/02_atlas_temizlik/`): bütün ülke ve yıllarda tutarlılık kontrollerinin ihlal **sayıları**; bastırılmış hücrelerin N bantları; seri başlangıç, bitiş ve boş yılları; I ve S'nin hangi gruplarda olmadığı; PNWT'nin 100 (R + I) / N'e eşit olduğu. T3 tanısında yalnız %R − 100 R/N farkının büyüklüğüne bakıldı. Betik R, I, S değerlerini kontrol için okudu ama düzeylerini özetlemedi.
- GLASS temizliği (09.12.2026; `scripts/02_glass_temizlik.R`, `output/02_glass_temizlik/`): bütün ülke ve yıllarda tutarlılık kontrollerinin ihlal **sayıları**; kullanım kümelerinin satır, ülke ve yıl kapsamı; kan hücrelerinin N bantları (en küçük N = 10); seri uzunlukları ve boş yıllar; SDG satırlarının tek ilaç satırlarıyla yan yana durumu; ilaç → grup eşleme tablosunun satır sayıları. G3 tanısında yalnız %R − 100 R/N farkının büyüklüğüne bakıldı (±5·10⁻¹⁰). Betik R ve %R'yi kontrol için okudu ama düzeylerini özetlemedi.
- Ülke bölmesi (09.12.2026; `scripts/03_ulke_bolmesi.R`, `output/03_bolme/`): ülkelerin 2005–2016 toplam N'i ve seri uzunlukları; kuranın sonucu. Direnç değerleri okunmadı. NL ve DE doğrulama grubuna düştü; Ek 1'de görülen iki çiftleri (P. aeruginosa piperasilin-tazobaktam, E. coli aminoglikozitler) H1 doğrulamasında kullanılmaz (Rehber 02, H1 öngörü 3).
- **Betimsel parametreler (09.12.2026; `scripts/04_betimsel.R`, `output/04_betimsel/`, `raporlar/rapor01/`).** Direnç: **yalnız keşif grubunun 15 ülkesi, 2000–2016** — hücre oranlarının dağılımı (yüzde ve ampirik logit), sıfır hücreler, seri içi / seriler arası varyans, yıllar arası değişim ve aşırı yayılım oranı, I ve S payı, en büyük standartlaştırılmış değişimler, grafikler (ülke serileri ve ısı haritaları dahil). Yapısal (bütün ülkeler, bütün yıllar): N dağılımı, küçük hücreler, yıl başına ülke ve toplam N, seri uzunlukları, ülke toplam N sıçramaları, veri kalitesi, GLASS'ın N ve kapsamı. Doğrulama grubunun, 2017–2025'in, Lihtenştayn'ın ve GLASS'ın direnç değerleri görülmedi.
- Betimsel ekler (09.12.2026, aynı kapsam: keşif grubu, 2000–2016): N ≥ 30 alt sınırlı özetler, seri içi ve yıllık değişim fazla varyansı, seri içi standartlaştırılmış sapmalar (`D1d`, `D3`, `D5a_N30`, `D5b_N30`, `D5d`, `D7_N30`, `D8`).
- Dış dosyaların yapısı ve dış listelerin çıkarılması (09.12.2026, 6a; `scripts/06a_dis_listeler.R`, `data/external/turetilmis/`, `notlar/17`): 22 dış dosyadan (EUCAST v5.0–v15.0, EARS-Net 2020–2021 protokolleri, Cassini 2019 `mmc1.pdf` s. 216, Eurostat, ECDC ICU, DSÖ aşırı ölüm, ECDC B1–B4 ülke özetleri) 5 dış liste çıkarıldı. (09.12.2026 düzeltmesi: ilk sürümdeki "çift denetlendi" ifadesi kanıta dayanmıyordu; her satıra sabit "doğrulandı" yazılmıştı. Bağımsız denetim `scripts/06a2_dis_liste_denetimi.R` ile yapıldı (`notlar/19`): sayısal listelerde ikinci çıkarım birebir tuttu (metaveri 5 000/5 000, Eurostat ve ECDC yoğun bakım 93/93); 260 satır elle denetlendi; ilk betikte 2 gerçek hata bulunup düzeltildi; 3 kural netleştirmesi kullanıcı kararıyla uygulandı (doz tablosu ayrı işaret; yalnız endikasyon satırları "kısmen"; DSÖ payı excess.mean).) ECDC B1–B4 ülke özetlerinde yalnız 119 metaveri sayfası (her ülkenin 1. sayfası) okundu; her sayfada direnç/antibiyotik terimi bulunmadığı denetlendi (`0` eşleşme) ve Tablo 3'ten yalnız `Labs (n)` sütunu alındı (`Isolates (n)` ve `ICU (%)` okunmadı). `glass_hucre.csv`'den yalnız AB/AEA dışı tekrar kümesinin 57 ISO3 kodu okundu. Direnç verisine dokunulmadı.
- **Kaza ile görülen iki GLASS hücresi (09.12.2026).** GLASS temizliğinin yöntemi hazırlanırken ham dosyanın başlık satırını okumak için kullanılan `head` komutu ilk iki veri satırını da ekrana yazdı: Arjantin ve Bahreyn, 2018, kan, *Acinetobacter* spp., amikasin. Her ikisinin N, R ve %R değerleri görüldü. İki ülke de AB/AEA dışıdır, yani tekrar kümesindedir (K1-c). Amikasin 2018 için şimdiye kadar hiçbir ATLAS grubuna eşlenmedi. Görülen yalnız bu iki hücredir; başka bir özet çıkarılmadı. Önlem: GLASS dosyası bundan sonra yalnız sütun adları (`fread(nrows = 0)`) ve sayımlarla okunur; ham satır ekrana yazılmaz.
- **Sonuç değişkeni (R, %R, I payı) hiçbir düzeyde özetlenmedi.** (Tek istisna yukarıdaki iki GLASS hücresidir.)

---

## 14 · Kilitleme

Kilitlenecekler:
- Hipotezler ve H0 / H1'leri; her hipotezin testi, α değeri ve karar kuralı (Bölüm 8).
- K1–K12 kararları (Bölüm 7).
- Yol seçimi: Ek C'den birincil yol ve çoklu evren çatalları (Bölüm 6, 11).
- Benzetim planı ve çoklu test düzeltmesi (Bölüm 9, 10).
- Veri kaynaklarının rolleri, GLASS eşleme kuralı, tekrar ölçütü, uyum kontrolünün karar kuralı (Bölüm 4).
- Bölme dosyası: hangi ülke keşif yarısında, hangi ülke doğrulamada (Bölüm 5).
- Dış listeler: EUCAST çiftleri, geçiş yılları, COVID yükü, metaveri (Bölüm 12).
- Körlük beyanının son hâli (Bölüm 13).
- `renv.lock` (paket sürümleri).

Yöntem: taslak `on-kayit/on_kayit.md`; kilit anında kullanıcının o ana ait açık izniyle `00-onkayit/`'e bir kez kopyalama (CLAUDE.md'ye tek seferlik istisna, `output/sapmalar.md`'ye sapma olarak yazılır), SHA-256 + tarih, git etiketi. OSF şimdilik yok (`notlar/13`, Karar 4A ve 5A). Kilitten sonra her sapma `output/sapmalar.md`'ye gerekçesiyle yazılır.

---

## 15 · Destek belgeleri (kurgu değil; arka plan)
| Dosya | İçerik |
|---|---|
| `notlar/00-alan-sozlugu.md` | Mikrobiyoloji ↔ istatistik sözlüğü |
| `notlar/01-taslak-kurgu-ve-rehber-karsilastirmasi.md` | Gemini notları ile rehber karşılaştırması |
| `notlar/02-K1-bolme-karar-sorulari.md` | K1 soruları (S1–S6), seçenekler ve kullanıcı yanıtları |
| `notlar/03-veri-envanteri-ve-standartlastirma.md` | Veri türleri, yapısal bulgular, ortak şema önerisi |
| `notlar/04-atlas-glass-standartlari-ve-literatur.md` | EARS-Net ve GLASS kuralları; literatür |
| `notlar/05-atlas-glass-ayni-kitle-testleri.md` | Aynı kitle tartışması |
| `raporlar/00-atlas-glass-ayni-izolat-havuzu.md`, `raporlar/rapor00/` | Kaynak kararının raporu (Bölüm 4'ün dayanağı) |
| `kisa-notlar/` | Kısa notlar (GLASS tekrarı; uzman yorumu bekleyen yer) |
