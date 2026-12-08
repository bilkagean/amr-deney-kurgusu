# 09 · Baştan sona yol haritası (08.12.2026)

> **Yerini `DENEY-KURGUSU.md` aldı (09.12.2026).** Bu dosya artık güncellenmez; yalnız geçmiş kaydı olarak duruyor.


Bu belge çalışma sırasını belirler. Ayrıntılı rehber karşılıkları notlar/06 ve notlar/07'de.

| # | Adım | Ne yapılır | Çıktı | Rehber |
|---|---|---|---|---|
| 1 | **Standartlaştırma ve temizlik** | Her veri kümesi ayrı: ortak şema (ülke ISO3, yıl, patojen, ilaç / grup, örnek, N, R, I, S); R + I + S = N, R ≤ N, %R = R/N kontrolleri; bayraklar (bastırma, S/I yok, PNWT, türetilmiş, SDG); veri sözlüğü. Hiçbir satır silinmez. GLASS'ta kullanım alt kümesi bayrakla işaretlenir: `Specimen = BLOOD`; S. aureus SDG satırı tutulur; E. coli 3. kuşak sefalosporin SDG satırı tek ilaç satırlarıyla birlikte sayılmaz; UK 2020–2024 ayrı işaretlenir. | `data/derived/` temiz tablolar, temizlik raporu | Aşama 1; B1, B27 |
| 2 | **Betimsel parametreler** | Her veri kümesi için: N dağılımı; %R'nin ortalaması, medyanı, varyansı, standart sapması, çarpıklığı, basıklığı; eksik ve aykırı değerler; ülke, patojen–ilaç ve yıl kırılımında; grafikler (histogram, kutu, Q-Q). Sonuç değişkeni özetleri **eğitim dönemi (2005–2016)** için; yapısal özetler bütün yıllar için. | Betimsel rapor ve grafikler | B1; Aşama 1 |
| 3a | **Kaynak kararı: tanımsal kısım** — ✓ **yapıldı (09.12.2026)** | Rehber B9 (1)–(2) ve 02 Aşama 2a: aynı şey mi ölçülüyor, aynı birim iki kez mi var? Belgeler + **payda karşılaştırması** (yalnız test edilen izolat sayıları; direnç okunmadı). Karar: ATLAS ana veri; GLASS AB/AEA dışı ayrı tekrar kümesi (H2, H3 sınırlı; H_A ve H1 yok); GLASS AB/AEA yalnız uyum kontrolü; GLASS'tan yalnız kan; UK 2020–2024 ve kan dışı örnekler kullanılmaz. Ayrıntı: notlar/07 Bölüm A2. | `raporlar/00-atlas-glass-ayni-izolat-havuzu.md`, `raporlar/rapor00/rapor.pdf`, `output/00_payda/` | B9; Aşama 2a; K1-c |
| 3b | **GLASS AB/AEA uyum kontrolü** (4b'deki kilitten sonra) | Eşleşen hücrelerde logit farkı: TOST (Δ = K4), Bland-Altman, Lin; ülke düzeyinde kümelenmiş SH. GLASS ilaç → ATLAS grup eşlemesinin (temsilci / en dirençli) ATLAS grup değerine yakınlığı. Karar kuralı 4b'de yazılır. AB/AEA dışı GLASS havuzlanmadığı için B9 (3)–(7) havuzlama testleri yerine K1-c tekrar ölçütü uygulanır (9. adım). Neden kilitten sonra: GLASS yalnız 2018–2024 (test dönemi); karşılaştırma ATLAS'ın 2018–2024 direnç değerlerini açar. | Uyum raporu | B9; B13; B26; Aşama 2b |
| 4a | **Yol seçimi (Ek C, C1–C11 × A–H)** | Her aşama için yol: C1 doğrulama, C2 analiz birimi, C3 kaynak, C4 temel model, C5 bozulma, C6 H1, C7 H2, C8 H3, C9 rakip açıklama, C10 benzetim, C11 çıkarım. C12 uyum kurallarıyla geçersiz birleşimler elenir; C13 seçim ölçütleri; C14 çoklu evren çatalları. 2. adımın bulguları (seri uzunluğu, küçük N, sıfır hücreler, eksik hücreler) yolların uygulanabilirliğine girdi olur. | Yol tablosu (birincil yol + çatallar) | Ek C |
| 4b | **Ön kayıt ve kilit** | Hipotezler (H_A, H1, H2, H3, H_D), testler, α, karar kuralları, K1–K12; GLASS ilaç → grup birincil eşleme kuralı; "tekrar tuttu" ölçütü; 3b uyum kontrolünün karar kuralı; dış listeler (EUCAST çiftleri, geçiş yılları, COVID yükü — AB/AEA dışı ülkeler dahil, metaveri). | `00-onkayit/` + SHA-256 | Aşama 0 |
| 5 | **Keşif–doğrulama bölmesi** | Ülkeler tabakalı, tek tohumla ikiye. | Bölme dosyası | K1 |
| 6 | **Temel model** | Eğitimde kurulur, dondurulur; "iyi model" 4 testi. | Model ve doğrulama raporu | Aşama 3 |
| 7 | **Benzetim** | Tip I hata, güç, yanlılık. | Benzetim raporu | Benzetim |
| 8 | **Bozulma testi (H_A)** | Model 2017 sonrası bozuldu mu, hangi yılda? | H_A sonucu | Aşama 4 |
| 9 | **H1, H2, H3 ve rakip açıklama (H_D)** | Standart, COVID, ayrışma; kompozisyon kontrolleri. Ardından GLASS AB/AEA dışı tekrar: H2 ve H3 (sınırlı), kilitli analiz değiştirilmeden; H_D kontrolleriyle. | Hipotez sonuçları | H1–H3, H_D |
| 10 | **Çoklu test, rapor, yorum** | Holm / BH / BY; etki büyüklükleri ve GA; "verilerle uyumlu" dili; sınırlılıklar. | Son rapor | Raporlama |

## Tek ödün
Rehber ön kaydı (4) temizlikten önce koyar. Biz 1–3'ü önce yapıyoruz. Doğrulayıcı tasarımı korumak için 2. adımda direnç özetleri yalnız 2017 öncesi için çıkarılır; 2017 sonrası direnç özetleri 4. adımdaki kilitten sonra gelir. Görülen her şey körlük beyanına (notlar/08) yazılır. 3a'daki payda karşılaştırması 2018–2024 için ülke–yıl–grup düzeyinde N gösterdi (sonuç değişkeni değil); notlar/08 D bölümüne yazıldı.
