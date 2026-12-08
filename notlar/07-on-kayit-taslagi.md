# 07 · Ön kayıt taslağı (Aşama 0)

> **Yerini `DENEY-KURGUSU.md` aldı (09.12.2026).** Bu dosya artık güncellenmez; yalnız geçmiş kaydı olarak duruyor.


Durum: **TASLAK — kilitli değil.** Kilitlenince `00-onkayit/on_kayit.md` dosyasına taşınır, SHA-256 özeti ve tarihi alınır, `renv.lock` eklenir (Rehber 02 Aşama 0; R kılavuzu "Kurulum").
Dayanak: Rehber 02 (Aşama 0–4, H1–H3, H_D, benzetim, çoklu test, Karar özeti, Ek A–C); Rehber 01 B10 (s. 31–37), B27 (s. 93–96).
İşaretler: ✓ karar verildi · ◐ kısmen · ○ açık. Her satırda önce **rehber varsayılanı**, sonra **seçim** yazılır. Boş kalan satır rehber varsayılanını alır (Rehber 02, Karar özeti).

---

## Bölüm A · Araştırma ve hedef kitle
| Öğe | Rehber 02 | Seçim |
|---|---|---|
| Araştırma soruları | H1: ölçüm standartlarının değişmesi tahmin modelini bozdu; H2: COVID etkisi var; H3: bazı ülkeler bazı bakterilerde ayrıştı | ✓ (kullanıcının soruları) |
| Hedef kitle | AB/AEA ülkelerinde kan ve BOS'tan izole edilen invazif bakteriler, 2005–2025 | ○ (başlangıç yılı K6'ya bağlı) |
| Deney birimi | Seri: ülke × patojen–antimikrobiyal grup | ○ |
| Gözlem | Seri × yıl hücresi: R ve N sayımları (yüzde değil) | ○ |
| Yanıtlar | (1) logit düzey; (2) bir adım ileri tahmin hatası ve aralık kapsaması; (3) aşırı yayılım varyansları | ○ |
| Blok | Ülke (rastgele etki, küme); patojen (permütasyon bloğu) | ○ |
| Kovaryatlar | log N, laboratuvar sayısı, nüfus kapsamı, kan kültürü oranı | ○ |
| Tasarım | Rastgele atamasız, bölünmüş parsel yapılı panelde yarı deneysel tasarım (ana parsel ülke; alt parsel seri ve yıl) | ○ |

## Bölüm A2 · Veri kaynakları ve rolleri (09.12.2026)
Dayanak: Rehber 02 Aşama 2a ve K1-c; Rehber 01 B9 (1)–(2), B10. Ayrıntı ve gerekçe: `raporlar/00-atlas-glass-ayni-izolat-havuzu.md` Bölüm 0–1; `kisa-notlar/01-glass-ab-disi-tekrar-h2-h3.md`.

| Veri | Kullanılan kısım | Rol | Seçim |
|---|---|---|---|
| ATLAS (ECDC, EARS-Net) | AB/AEA + UK; kan ve BOS; grup hücreleri (R, I, S, N) | **Ana veri.** H_A, H1, H2, H3, H_D burada sınanır | ✓ |
| GLASS, AB/AEA dışı | Kan (`Specimen = BLOOD`); 2018–2024; tek ilaç → ATLAS grubuna eşlenir | **Ayrı kitle, tekrar kümesi (K1-c).** Kilitli analiz değiştirilmeden uygulanır. H2 sınanır; H3 sınırlı sınanır (seriler ≤ 7 yıl); H_A ve H1 sınanmaz (2017 öncesi yok; CLSI kullanan ülkeler; I payı yok) | ✓ |
| GLASS, AB/AEA (21 ülke) | Kan; 2018–2024 | **Yalnız uyum kontrolü.** Ana analize ve tekrara girmez (ATLAS ile aynı izolat havuzunun kan kesiti; havuzlamak aynı izolatları iki kez sayar) | ✓ |
| GLASS, UK 2020–2024 | 50 hücre | Kullanılmaz (ATLAS'ta karşılığı yok, ayrı veri akışı) | ✓ |
| GLASS, kan dışı örnekler | İdrar, dışkı, ürogenital | Kullanılmaz (hedef kitle invazif izolatlar; ayrı vaka tanımları) | ✓ |
| Emons, ResistanceMap | — | Duyarlılık (tanım I + R'ye eşitlenerek) | ○ |
| GLASS eski derleme | — | Yalnız revizyon kontrolü | ○ |
| WHO TB drroutine | — | — | ○ (kapsam dışı önerisi onaylanmadı) |

| Öğe | Seçim |
|---|---|
| GLASS SDG satırları | ✓ S. aureus yalnız SDG altında olduğu için tutulur; E. coli 3. kuşak sefalosporin SDG satırı tek ilaç satırlarıyla birlikte sayılmaz |
| GLASS ilaç → ATLAS grubu eşleme | ◐ İki yol: temsilci ilaç (karbapenemde imipenem ya da meropenem; GLASS el kitabı Tablo 7.2 dipnot c) ya da en dirençli ilaç. **Birincil kural açık**; birincil olmayan kural C14 çatalı olur |
| "Tekrar tuttu" ölçütü | ◐ Öneri: aynı yön **ve** %95 GA'ların örtüşmesi; kesin ölçüt açık. Tutmazsa "Avrupa'ya ya da EARS-Net ölçüm sistemine özgü olabilir" diye raporlanır |
| Tekrarda kompozisyon | ✓ GLASS'ta ülke sayısı 2018'de 65, 2024'te 85; H_D kontrolleri tekrar analizinde de uygulanır |
| AB/AEA uyum kontrolü (kilitten sonra) | ○ Eşleşen hücrelerde logit farkı için TOST (Δ = K4), Bland-Altman, Lin; ülke düzeyinde kümelenmiş SH; eşleme kuralının ATLAS grup değerine yakınlığı. Karar kuralı kilitten önce yazılır |
| BOS farkı | ✓ ATLAS kan + BOS, GLASS yalnız kan; fark küçük (payda oranı medyanı 0,98–1,00), sınırlılık olarak yazılır |

## Bölüm B · Yol seçimi (Ek C)
| Öğe | Rehber 02 | Seçim |
|---|---|---|
| Ana yol | Karma: Aşama 3'te Yol B (Bayesçi hiyerarşik), H1 ve H2'de Yol C (ekonometrik nedensel), H3'te Yol A ile C, bozulmada Yol A ve C | ○ |
| Tamamlayıcı aileler (E–H) | Birincil olmaz; sağlamlık ve çoklu evren için | ○ |

## Bölüm C · Karar noktaları K1–K12
| K | Soru | Rehber varsayılanı | Seçim |
|---|---|---|---|
| K1 | Keşif–doğrulama | b + c: tabakalı ülke yarıları + GLASS AB/AEA dışı tekrar; güç yetmezse a, "keşifsel" | ◐ b + c seçildi (doğrulayıcı tasarım). c: GLASS AB/AEA dışı, kan, 2018–2024; H2 ve H3 (sınırlı) için (Bölüm A2). b: tabakalama, görülen ülkeler, tohum, yedek kural açık |
| K2 | Küçük / bastırılmış hücreler | Sayımlarıyla modelde; "iki yılda da N ≥ 30" duyarlılık | ○ |
| K3 | Makalenin %5–70 filtresi | Birincilde hayır; duyarlılıkta evet | ○ |
| K4 | Eşdeğerlik sınırı Δ | Logit ölçeğinde ±0,1 | ○ |
| K5 | Model ailesi | B: hiyerarşik binom yerel düzey (ana); A: binom GLMM (yardımcı); C: Var(d) (köprü); D (seri başına ARIMA) kullanılmaz; E (GEE) duyarlılık | ○ |
| K6 | Zaman ayrımı | 2005–2014 eğitim / 2015–2016 doğrulama / 2017–2025 test; genişleyen pencere | ◐ Test 2017–2025 seçildi; başlangıç yılı ve doğrulama dilimi açık |
| K7 | Kırılma yılı | Önceden yazılı yıllarda (2019, 2020) panel Chow öngörü birincil; sup-Wald ikincil | ○ |
| K8 | Standart geçiş yılı | Ülkenin geçiş yılı (EARS-Net protokolü ve ülke özetleri) | ○ |
| K9 | COVID dönemi | 2020–2021 birincil; 2022 olay çalışmasında ayrı katsayı | ○ |
| K10 | Dış COVID verisi | Evet: Eurostat aşırı ölüm (demo_mexrt) birincil; ECDC yoğun bakım duyarlılık | ○ |
| K11 | Ayrışma tanımı | b (eğim) + c (kırılma) birincil; a (düzey) betimsel; d (varyans) ikincil | ○ |
| K12 | Metaveri doğrulanamazsa | "Bilinmiyor" kodu; yedek: ATLAS'ın N'i (log N, N sıçraması kuklası) | ○ |

## Bölüm D · Hipotezler (Rehber 02 metninden)

### D0 · "İyi model" kuralı (Aşama 3, doğrulama döneminde)
1. MASE < 1 (naif tahminden iyi). 2. Diebold-Mariano (HLN düzeltmeli): naif ve doğrusal trendden iyi. 3. Mincer-Zarnowitz (HAC SH): a = 0, b = 1 reddedilmez. 4. %95 aralık kapsaması %93–97 içinde eşdeğer (TOST); Kupiec ve Christoffersen.
Geçemezse Aşama 4'e geçilmez; düzeltme "keşifsel" raporlanır. — Seçim: ○

### D1 · H_A: Model bozuldu mu? (ön koşul)
- Kestirilecek büyüklük: standartlaştırılmış tahmin hatası z = (y − ŷ)/SE'nin yıllara göre varyansı ve %95 aralık kapsaması.
- H0: test döneminin z'leri eğitimdekilerle aynı dağılır (varyans 1, kapsama %95). H1: belli bir yıldan sonra hata varyansı ya da yanlılık artar, kapsama düşer.
- Testler: panel Chow öngörü (birincil, yıllar önceden yazılı); panelde sup-Wald (bootstrap p); Giacomini-Rossi; CUSUM (grafik); kapsama + Christoffersen (yıl düzeyi küme bootstrap); varyans bileşeni LRT (χ² karışımı).
- Zamanlama tablosu: 2017 → kompozisyon öne çıkar; 2019 → H1 güçlenir; 2020 → H2 güçlenir; kademeli → H1 ve H_D; bozulma yok → H1, H2 düzey etkisi olarak sınanır.
- Seçim: ○

### D2 · H1: Standart değişikliği
- Kestirilecek büyüklük: geçişten sonra etkilenen çiftlerde z² varyans artışının etkilenmeyenlerdeki artıştan farkı.
- H0: δ = 0. H1: δ > 0 (tek yönlü).
- Ayırt edici öngörüler: (1) kalıcı basamak; (2) yalnız kırılma noktası / kategori tanımı değişen çiftlerde; (3) I payı sıçrar, R/N sabit kalabilir (Ek 1 K12'de görüldü → keşif); (4) başlangıç yılı ülkeye göre değişir.
- Gruplar: müdahale (EUCAST 2019 v9.0 ve sonraki sürümlerde kırılma noktası ya da I tanımı değişen çiftler; EARS-Net 2020 aminoglikozit grubunun GEN, TOB ile sınırlanması); kısmen etkilenen (ayrı grup); kontrol. Liste sürüm notlarından, veriden değil.
- Model: kademeli olay çalışması; Callaway–Sant'Anna ya da Sun–Abraham. Yanıtlar: z², logit(R/N), I payı (multinom).
- Kontroller: ön trend TOST; plasebo yıllar 2014, 2015; plasebo çiftler; patojen blokları içinde permütasyon.
- Çıkarım: ülke düzeyinde wild cluster bootstrap (H1 metni) / CR2 + Satterthwaite birincil, wild bootstrap duyarlılık (Ek B). **Rehberde iki ifade var → karar gerekli.**
- Karar kuralı: z²'de δ'nın alt GA > 0 **ve** ön trendler eşdeğer **ve** plasebolar boş **ve** dengeli panelde korunuyor.
- Seçim: ○

### D3 · H2: COVID
- Kestirilecek büyüklük: 2020–2021'de z² varyans artışının COVID yüküyle eğimi (doz-yanıt).
- H0: COVID yükü × dönem = 0. H1: > 0.
- Öngörüler: (1) nabız ve geri dönüş; (2) hastane kaynaklı patojenlerde (Acinetobacter, E. faecium, K. pneumoniae karbapenem) daha büyük; (3) COVID yükü yüksek ülkelerde daha büyük; (4) N değişir (log N ile ayrılır).
- Tasarım: ortak nabız (yıl sabit etkisi yok); patojen sınıfı × dönem DiD; yoğunluk × dönem (yıl sabit etkisiyle; en güçlü kanıt); olay çalışması 2017–2025.
- Karar kuralı: yoğunluk × dönem alt GA > 0 **ve** olay çalışmasında 2022 sonrası geri dönüş **ve** log N eklendikten sonra sürüyor.
- Seçim: ○

### D4 · H3: Ayrışma
- Tanım: bir ülke–serinin Avrupa ortak yörüngesinden, örnekleme hatası ve ortak aşırı yayılımın açıklayamayacağı kadar ve kalıcı biçimde uzaklaşması.
- Küresel (birincil): H0: ülke × seri rastgele eğim varyansı = 0; LRT, χ² karışımı.
- Tek tek (keşifsel): büzdürülmüş sapma (ampirik Bayes), Laney p′ huni grafiği, Benjamini-Yekutieli.
- Üç eleme: kalıcılık (≥ 2 yıl); metaveri olayıyla örtüşme; tür içi tutarlılık. Sonuç sınıfları: epidemiyolojik aday, kompozisyon adayı, tanım adayı, geçici.
- İşaretleme kuralı keşif yarısında ayarlanır, doğrulamada değiştirilmeden uygulanır.
- Seçim: ○

### D5 · H_D: Kompozisyon (zorunlu rakip)
- Testler: (1) dengeli panelle tekrar; (2) log N kovaryatı; (3) metaveri kovaryatları; (4) olay kuklası ve olaylı ülke–yıllar dışarıda; (5) bir ülke dışarıda (jackknife).
- Bilinen olaylar (Ek 1): UK 2016 ve 2020, İtalya 2018, Yunanistan ve Kıbrıs 2019, Fransa 2020 ve 2023, Almanya 2024.
- Karar kuralı: H1, H2 ya da H3'ün etkisinin GA'sı dengeli panelde ve kompozisyon kovaryatlarıyla da sıfırı dışlamalı; aksi hâlde "kompozisyon değişimiyle karışık".
- Seçim: ○

## Bölüm E · Benzetim deneyi
- Sorular: Tip I hata (kompozisyon olayı varken), güç (15 ülke), yanlılık (TWFE ile Callaway–Sant'Anna; β kestiricisi), ayrışma kuralının yanlış alarmı.
- Faktörler: standart etkisi (yok / küçük / orta), COVID nabzı (yok / var), kompozisyon olayı (yok / var), aşırı yayılım (düşük / yüksek), geçiş zamanlaması (ortak / kademeli), ülke sayısı (15 / 30).
- Kurallar: parametreler yalnız eğitim döneminden; çok hücrede 2^k tarama sonra çözünürlük V kesirli faktöriyel; hücre başına ≥ 1000 tekrar, tohum raporlanır; ortak rastgele sayılar.
- Karar kuralı: Tip I hatası %5'ten Monte Carlo hata payını aşacak kadar uzak olan yöntem kullanılmaz ya da düzeltilir; benzetim sonuçları gerçek analizden önce raporlanır.
- Seçim: ○

## Bölüm F · Çoklu test ve raporlama
| Düzey | Hipotezler | Düzeltme |
|---|---|---|
| Ön koşul | H_A | Sabit sıra: H1 ve H2'nin "bozdu" kısmı ancak H_A reddedilirse yorumlanır |
| Birincil | H1 (z² DiD), H2 (yoğunluk × dönem), H3 (küresel ayrışma varyansı) | Holm, aile boyu α = 0,05 |
| İkincil | S/I/R biçimi, patojen sınıfı, olay çalışması katsayıları | Benjamini-Hochberg |
| Keşifsel | Tek tek ülke–seri ayrışmaları | Benjamini-Yekutieli |
- Etki ölçüleri: odds oranı, yüzde puanı farkı, varyans oranı, kapsama farkı; %95 GA. p-değeri tek başına yorumlanmaz.
- Raporlama: B8 kontrol listesi, RECORD; "verilerle uyumlu ve rakip açıklamalar dışlandı"; sapma tablosu; sınırlılıklar (ekolojik, olasılıksız örneklem, veri kısmen görüldü).
- Seçim: ○

## Bölüm G · Çoklu evren (C14)
- Birincil yol bu ön kayıtta kilitlenir. Hipotez başına 3–4 çatal ve "sağlam" denme kuralı önceden yazılır.
- Aday çatallar: dönem bölmesi, kaynak, küçük N eşiği, kompozisyon kontrolü, H1 yöntemi, yanıt ölçeği, COVID göstergesi, ayrışma tanımı, yöntem ailesi.
- Seçim: ○

## Bölüm H · Kilitlemeden önce dışarıdan toplanacaklar
| Girdi | Durum |
|---|---|
| EUCAST sürüm notlarından etkilenen / kısmen / etkilenmeyen çift listesi (H1) | ○ |
| Ülkelerin EUCAST geçiş yılları (K8) | ○ |
| Patojenlerin hastane bağlantısı sınıflaması, kaynağıyla (H2) | ○ |
| Ülke–yıl COVID yükü: Eurostat, ECDC; yıllığa çevirme kuralı, eksik ülke–yıl kuralı (K10, Ek A) | ○ |
| AB/AEA dışı ülkeler için ülke–yıl COVID yükü (GLASS tekrarında H2; Eurostat bu ülkeleri kapsamaz, ayrı kaynak gerekir) | ○ |
| Ek 1 E1.4 metaverisinin ECDC tablolarından doğrulanması (K12) | ○ |
| Ham dosyaların SHA-256 özetleri ve indirme tarihleri | ◐ |

## Bölüm I · Körlük beyanı (görülenler)
Bkz. `notlar/08-korluk-beyani.md`.

## Bölüm J · Kilitleme
- Kilitlenecekler: bu metin (son hâli), K1 bölme dosyası, dış listeler, `renv.lock`.
- Yöntem: `00-onkayit/` altına taşıma, SHA-256 + tarih, git etiketi. İsteğe bağlı: OSF'de herkese açık ön kayıt.
- Kilitten sonra her sapma `output/sapmalar.md`'ye gerekçesiyle yazılır.
