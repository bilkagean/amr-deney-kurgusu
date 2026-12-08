# 05 · "ATLAS ve GLASS aynı kitle mi?" — test önerisi ve Gemini önerisinin rehberle karşılaştırması (08.12.2026)

Durum: öneri. Hiçbir test yapılmadı. Dayanak: Rehber 02 Aşama 2 (2a, 2b), K4, Ek B; Rehber 01 B9 (s. 27–31), B11 (s. 38–41), B13, B26; notlar/04.

## 1. Soru iki ayrı sorudur
| | Hangi veri | Soru | Rehber |
|---|---|---|---|
| **S-A · Ölçüm uyumu** | AB/AEA ülkeleri (iki kaynakta da var), 2018–2024, kan | Aynı ülke–yıl–birleşimde iki kaynak aynı şeyi mi ölçüyor? | 2a: "büyük olasılıkla aynı izolatlar" → uyum kontrolü, bağımsız doğrulama sayılmaz |
| **S-B · Etki tutarlılığı** | GLASS AB/AEA dışı vs ATLAS | Farklı ülkelerde bulunan etki (H1, H2, H3) aynı yönde ve büyüklükte mi? | 2a: "farklı evren; ayrı analiz, tekrar"; B9 s. 31: önce kaynak × etki etkileşimi, sonra ortak etki |

AB dışı ülkeler ATLAS'ta yok; "aynı kitle" testi tanım gereği anlamsız. Orada sorulabilecek tek şey etkinin tutarlılığıdır, o da hipotez testlerinden sonra yapılır.

## 2. Gemini önerisinin değerlendirmesi
| Öneri | Rehber / bulgularımız | Karar |
|---|---|---|
| TOST, Δ = ±5 yüzde puanı | K4 varsayılanı **logit ±0,1**; yüzde puanı sınırı düşük dirençte çok geniş, yüksekte dar. SH: Aşama 2b ülke kümesi bootstrap, Ek B birincil olarak CR2 (bootstrap duyarlılık) | TOST evet; Δ ve SH rehberden |
| "TOST anlamlıysa aynı kitle kanıtlanır" | Rapor dili: "Δ içinde eşdeğer", "verilerle uyumlu" (s. 37) | Dil düzeltilir |
| Hücre başına ki-kare / iki oran z, CMH + Breslow-Day | Milyonlarca izolatta her küçük fark anlamlı (s. 40); z izolatları bağımsız sayar, veri kümeli (Aşama 2 tablosu). **AB/AEA hücrelerinde iki kaynak aynı izolatları paylaşır → bağımsız iki örneklem değildir**, iki örneklem testleri geçersiz | Kullanılmaz |
| S/I/R ki-kare + Cramér V | Rehberde var, ama **GLASS dosyamızda S ve I yok** (yalnız R ve payda) | Bu çiftte yapılamaz |
| KS, Anderson-Darling, Mann-Whitney (oran dağılımları) | B9'da "dağılımlar benzer mi" için var; ama eşleşen veride eşleşme kaybolur, farklı ülke kümelerinde fark ülke farkıdır; oranların N'leri farklı, özdeş dağılımlı değil | Birincil değil; en çok betimsel |
| Bland-Altman, ICC | Rehber: **logit ölçeğinde Bland-Altman + Lin uyum katsayısı** (B26, s. 41, 93) | Bland-Altman + Lin |
| Cochran Q, I² | Etki tutarlılığı içindir (S-B), kaynak × etki etkileşiminden sonra; 2 kaynakla I² kararsız (C3-D) | Yalnız S-B'de |
| Tek havuz + kaynak kuklası + LRT / AIC | Aşama 2 B / 2 karar tablosu: kaynak sabit etki ya da meta-analiz. Ama **AB/AEA'da iki kaynağı havuzlamak aynı izolatları iki kez saymaktır.** Anlamsız katsayı "fark yok" demek değildir (s. 29) | Yalnız S-B'de, AB/AEA tek kaynaktan |
| "ATLAS seçilmiş sentinel hastaneler, izolat kotası" | **Yanlış**: bu Pfizer'in ATLAS veri tabanı (endüstri sürveyansı). Bizim ATLAS = ECDC Surveillance Atlas (EARS-Net): katılan laboratuvarların duyarlılık testi yapılmış bütün kan/BOS izolatları, kota yok | Düzeltilir |
| Yalnız yatan hasta seç, asgari izolat eşiği uygula | ATLAS dosyamızda hasta tipi yok, filtrelenemez. K2: eşik birincil analizde yok, yalnız duyarlılık | Rehber K2 uygulanır |

## 3. Önerilen akış

### Adım 0 · Tanımsal kontrol (2a; hesap yok) — büyük ölçüde yapıldı (notlar/04)
Kalan tanım farkları, test öncesi yazılır:
- ATLAS kan + BOS birlikte; GLASS kan ayrı → yalnız GLASS BLOOD alınır, BOS farkı sınırlılık olarak yazılır.
- Tekilleştirme: ATLAS yıl × hasta × mikroorganizma; GLASS dönem × hasta × örnek türü × patojen.
- Düzey: ATLAS grup = en dirençli sonuç; GLASS tek ilaç → **GLASS değeri ATLAS'tan sistematik olarak küçük ya da eşit beklenir.**
- Ortak birleşimler (kan): E. coli, K. pneumoniae (florokinolon, 3. kuşak sefalosporin, karbapenem), Acinetobacter (karbapenem), S. aureus (MRSA), S. pneumoniae (penisilin, makrolid).

### Adım 1 · Eşleştirme tablosu (yapısal)
AB/AEA × 2018–2024 × ortak birleşim için ATLAS hücresi ↔ GLASS temsilci ilaç hücresi. Yalnız eşleşen hücre sayısı raporlanır.

### Adım 2 · S-A ölçüm uyumu (2b; ön kayıt kilitlendikten sonra)
- d = logit(p_GLASS) − logit(p_ATLAS), eşleşen hücrelerde.
- **TOST**: H0: |E(d)| ≥ Δ, H1: |E(d)| < Δ; Δ = 0,1 (K4); SH ülke düzeyinde kümelenmiş (CR2, Ek B), duyarlılıkta ülke kümesi bootstrap.
- **Bland-Altman** (logit): ortalama fark (sistematik sapma) ve %95 uyum sınırları; farkın düzeye bağlılığı.
- **Lin uyum korelasyon katsayısı**.
- Birleşim bazında ayrı (çünkü ilaç–grup farkı birleşime göre değişir).
- Karar tablosu (Aşama 2): aynı izolatlar + Δ içinde → "aynı veri; resmî dosya (ATLAS) kullanılır, GLASS uyum kanıtı". Δ aşılırsa: tanım farkı (ilaç–grup) açıklıyor mu, belgelenir.

### Adım 3 · S-B etki tutarlılığı (hipotez testlerinden sonra)
GLASS AB dışı ayrı analiz edilir (K1-c). Her hipotez için önce kaynak × etki etkileşimi, sonra ortak etki; Cochran Q, I². Etkileşim varsa ortak etki yorumlanmaz, kaynak bazında raporlanır (B9 s. 31).

## 4. Zamanlama ve körlük
Adım 2, AB/AEA ülkelerinin 2018–2024 düzeylerini (test dönemi, doğrulama yarısı dahil) gösterir. Rehberde eşdeğerlik sınırı ön kayda yazılır ve 2b ön kayıttan sonra gelir. Bu yüzden Adım 2 ön kayıt kilitlendikten sonra çalıştırılır; Adım 0–1 şimdi yapılabilir.

## 5. Açık kararlar
1. Soru ikiye ayrılsın mı (S-A, S-B)?
2. Δ: logit ±0,1 (K4 varsayılanı) mı?
3. SH: CR2 birincil + bootstrap duyarlılık (Ek B) mı, küme bootstrap birincil (Aşama 2b metni) mi? Rehberin kendi içinde iki ifade var.
4. İlaç–grup farkı: (i) temsilci ilaç + beklenen yön ön kayda yazılır; (ii) yalnız tanımı en yakın birleşimler (ör. karbapenem IPM/MEM, MRSA).

## 6. "GLASS ATLAS'ı kapsıyor mu?" — yapısal kontrol (08.12.2026)
Komut: GLASS dosyasında AB/AEA + UK ülkelerinin ve kan verisinin listesi (yalnız ülke, yıl, patojen; sonuç değişkeni yok).
- GLASS'ta 31 AB/AEA + UK ülkesinin **21'i** var. Yok: BGR, EST, HUN, PRT, ROU, SVK, SVN, ESP, ISL, LIE.
- BEL ve DNK yalnız 2020–2024; diğerleri 2018–2024.
- **GBR GLASS'ta 2018–2024 var; ATLAS'ta 2019'da bitiyor** → GLASS'ın Avrupa kısmı salt EARS-Net kopyası değil; UK 2020 sonrası başka yoldan gelmiş.
- AB/AEA kan satırlarında patojen: E. coli, K. pneumoniae, Acinetobacter, S. pneumoniae, S. aureus, Salmonella. **Enterokok ve P. aeruginosa yok.**
- Sonuç: GLASS ATLAS'ı kapsamaz (yıl, ülke, patojen, düzey, S/I eksik). Örtüşen kısım için "aynı izolatlardan yeniden düzenlenmiş" varsayımı ancak S-A eşleştirmesiyle hücre düzeyinde gösterilebilir.

## 7. Düzeltme (08.12.2026)
Yukarıda "GLASS AB dışı havuzlanmaz" ifadesi fazla kesindi. Rehber 02 Aşama 2 karar tablosuna göre farklı evrende kaynak × etki etkileşimi yoksa ve I² düşükse **kaynak sabit etkili ortak model ya da meta-analiz** yapılabilir. Karar, B9 sırasındaki istatistiksel kontrollerden (dağılım, ortalama, varyans, etkileşim, Q / I²) sonra verilir; şu an yalnız tanımsal ön değerlendirme var.
