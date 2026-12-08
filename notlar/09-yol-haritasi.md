# 09 · Baştan sona yol haritası (08.12.2026)

Bu belge çalışma sırasını belirler. Ayrıntılı rehber karşılıkları notlar/06 ve notlar/07'de.

| # | Adım | Ne yapılır | Çıktı | Rehber |
|---|---|---|---|---|
| 1 | **Standartlaştırma ve temizlik** | Her veri kümesi ayrı: ortak şema (ülke ISO3, yıl, patojen, ilaç / grup, örnek, N, R, I, S); R + I + S = N, R ≤ N, %R = R/N kontrolleri; bayraklar (bastırma, S/I yok, PNWT, türetilmiş, SDG); veri sözlüğü. Hiçbir satır silinmez. | `data/derived/` temiz tablolar, temizlik raporu | Aşama 1; B1, B27 |
| 2 | **Betimsel parametreler** | Her veri kümesi için: N dağılımı; %R'nin ortalaması, medyanı, varyansı, standart sapması, çarpıklığı, basıklığı; eksik ve aykırı değerler; ülke, patojen–ilaç ve yıl kırılımında; grafikler (histogram, kutu, Q-Q). Sonuç değişkeni özetleri **eğitim dönemi (2005–2016)** için; yapısal özetler bütün yıllar için. | Betimsel rapor ve grafikler | B1; Aşama 1 |
| 3 | **Kaynak kararı (birleştir / ayrı tut)** | Karar henüz verilmedi; notlar/04–05 yalnız öneri. Rehber B9 sırası: (1) aynı şey mi ölçüldü (tanım), (2) aynı birim iki kez mi, (3) dağılımlar benzer mi (KS / AD; ki-kare homojenlik), (4) ortalamalar, (5) varyanslar (Levene / Brown-Forsythe), (6) ilişki her kaynakta aynı mı (kaynak × x), (7) etkiler tutarlı mı (Q, I²). 3–5 için 2. adımın parametreleri kullanılır. Rehber 02 karar tablosu: aynı izolatlar + Δ içinde → tek kaynak; tanım eşitlenebilir → eşitle, tekrar test et; farklı evren + etkileşim yok + I² düşük → **kaynak sabit etkili ortak model ya da meta-analiz**; etkiler tutarsız → ayrı raporla. | Kaynak karar belgesi | B9; Aşama 2a–2b |
| 4a | **Yol seçimi (Ek C, C1–C11 × A–H)** | Her aşama için yol: C1 doğrulama, C2 analiz birimi, C3 kaynak, C4 temel model, C5 bozulma, C6 H1, C7 H2, C8 H3, C9 rakip açıklama, C10 benzetim, C11 çıkarım. C12 uyum kurallarıyla geçersiz birleşimler elenir; C13 seçim ölçütleri; C14 çoklu evren çatalları. 2. adımın bulguları (seri uzunluğu, küçük N, sıfır hücreler, eksik hücreler) yolların uygulanabilirliğine girdi olur. | Yol tablosu (birincil yol + çatallar) | Ek C |
| 4b | **Ön kayıt ve kilit** | Hipotezler (H_A, H1, H2, H3, H_D), testler, α, karar kuralları, K1–K12; dış listeler (EUCAST çiftleri, geçiş yılları, COVID yükü, metaveri). | `00-onkayit/` + SHA-256 | Aşama 0 |
| 5 | **Keşif–doğrulama bölmesi** | Ülkeler tabakalı, tek tohumla ikiye. | Bölme dosyası | K1 |
| 6 | **Temel model** | Eğitimde kurulur, dondurulur; "iyi model" 4 testi. | Model ve doğrulama raporu | Aşama 3 |
| 7 | **Benzetim** | Tip I hata, güç, yanlılık. | Benzetim raporu | Benzetim |
| 8 | **Bozulma testi (H_A)** | Model 2017 sonrası bozuldu mu, hangi yılda? | H_A sonucu | Aşama 4 |
| 9 | **H1, H2, H3 ve rakip açıklama (H_D)** | Standart, COVID, ayrışma; kompozisyon kontrolleri. | Hipotez sonuçları | H1–H3, H_D |
| 10 | **Çoklu test, rapor, yorum** | Holm / BH / BY; etki büyüklükleri ve GA; "verilerle uyumlu" dili; sınırlılıklar. | Son rapor | Raporlama |

## Tek ödün
Rehber ön kaydı (4) temizlikten önce koyar. Biz 1–3'ü önce yapıyoruz. Doğrulayıcı tasarımı korumak için 2. adımda direnç özetleri yalnız 2017 öncesi için çıkarılır; 2017 sonrası direnç özetleri 4. adımdaki kilitten sonra gelir. Görülen her şey körlük beyanına (notlar/08) yazılır.
