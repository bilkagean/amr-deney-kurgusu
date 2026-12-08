# 01 · Taslak kurgu notları ve rehberlerle karşılaştırma (08.12.2026)

## Kullanıcının taslak notları (Gemini sohbetinden)

1. **Veri birleştirme ve ön hazırlık:** Farklı kaynakların homojenleştirilip tek havuzda birleştirilebilirliği; ortak değişkenler ve zaman serileri; örneklem türü, hedef kitle ve direnç tanımlarının eşitlenmesi; GLASS standartlarına göre asgari izolat eşiğiyle eleme; gerekirse TOST.
2. **Heterojenlik ve dağılım:** Cochran Q ve I²; standart binomun aşırı yayılım nedeniyle yetersizliği; beta-binom ya da karma modeller; sandviç standart hata.
3. **Kaynak farkını kontrol eden modeller:** GLASS asgari izolat eşiği; ANCOVA; karma etkili modeller; panel (sabit / rastgele etkiler).
4. **Panel modeli:** kaynağa özgü α, genel eğilim β; EKK / GEKK; katsayılarda t testi.
5. **Doğrulama:** ilişkilerin testi, duyarlılık analizi, raporlama.

Kullanıcının yönü: önce her veri kümesi ayrı ayrı incelenecek (parametreler, istatistikler), sonra kurguya odaklanılacak.

## Rehberlerle karşılaştırma

| Not | Rehber ne diyor | Durum |
|---|---|---|
| Tek havuzda birleştirme | Kaynakların çoğu ya aynı izolatlar (GLASS'ın AB kısmı, ResistanceMap Avrupa) ya da farklı kitle (GLASS AB dışı); basit havuzlama ikisinde de yanlış. Önce tanımsal kontrol (Aşama 2a), sonra kaynak × etki etkileşimi (B9 s. 31). Beklenen: ATLAS ana veri, GLASS AB dışı ayrı tekrar. | Birleştirme varsayılmaz, Aşama 2'de karar verilir |
| GLASS asgari izolat eşiğiyle eleme | K2: küçük hücreler sayımlarıyla modele girer; atmak rastgele olmayan eksiklik (MNAR) yaratır (s. 39). N ≥ 30 yalnız duyarlılık analizi. K3: %5–70 filtresi yalnız duyarlılık. | **Çelişki:** eleme birincil analizde yapılmaz |
| TOST | Aşama 2b: logit ölçeğinde TOST, Δ = ±0,1 (K4), ülke düzeyinde küme SE; Bland-Altman + Lin | Uyumlu |
| Cochran Q / I² | Etki tutarlılığı için, kaynak × etki etkileşiminden sonra (s. 29–31). 2–3 kaynakla I² belirsiz (C3-D). | Uyumlu, rolü daraltılmış |
| Aşırı yayılım, beta-binom, GLMM | K5-A (beta-binom GLMM) yardımcı model; varsayılan ana model K5-B hiyerarşik binom yerel düzey | Uyumlu |
| Sandviç SE | ~30 ülke az küme: CR2 + Satterthwaite (Ek B), duyarlılıkta wild cluster bootstrap | Uyumlu, CR2 olmalı |
| ANCOVA | Yüzde üzerinde OLS / t / ANOVA yanlış: sınırlı değer, değişen varyans (B11 s. 40). Kovaryatlar binom GLM / GLMM'e girer. | **Çelişki:** ANCOVA yerine binom GLM(M) + kovaryat |
| Panel FE / RE + Hausman | Yol C: ülke×seri ve yıl FE, ampirik logit, 1/varyans ağırlığı + Mundlak. Kümelenmiş hatada klasik Hausman geçersiz → Mundlak / dayanıklı Hausman (s. 41). Yıl FE tahmin üretmez; ayrı tahmin modeli gerekir (C12). | Kısmen uyumlu |
| Kaynağa özgü α | Kaynağı üst düzey yapmak (Aşama 2 B) Aşama 3 B'yi gerektirir; 2–3 kaynakla varyans bileşeni anlamsız (C12). Az kaynakta kaynak sabit etki (B9). | Kaynak sabit etki olarak |
| Katsayıda t testi | CR2 + Satterthwaite ya da wild cluster bootstrap | Düzeltme gerekli |
| Duyarlılık, raporlama | Uyumlu; ayrıca çoklu evren (C14), "verilerle uyumlu" dili | Uyumlu |

### Notlarda olmayıp rehberin zorunlu saydıkları
- Aşama 0: ön kayıt (hipotez, H0/H1, test, α, karar kuralı veriye bakmadan kilitlenir), körlük beyanı, keşif–doğrulama ayrımı (K1: tabakalı ülke yarıları + GLASS AB dışı).
- Hipotezler: H_A (bozulma, ön koşul), H1 standart, H2 COVID, H3 ayrışma, H_D kompozisyon (zorunlu rakip).
- Benzetim deneyi: Aşama 3'ten sonra, hipotez testlerinden önce.
- Dış veriler: EUCAST etkilenen çift listesi, ülke geçiş yılları, COVID yükü (Eurostat), doğrulanmış metaveri.

## "Önce her veri kümesini ayrı incele" yönü

Rehberle uyumlu: Aşama 1 (veri tanıma, temizlik) ve B27 adım 2–5. Sınırı:
- **Serbest:** envanter ve SHA-256, veri sözlüğü, yapısal kontroller (R + I + S = N, %R yeniden üretimi, bastırma işaretleri, SDG kopyaları, bileşik satırlar), ülke / yıl / seri kapsamı, N dağılımı, eksik hücre deseni, metaveri (Kapı 1, temsiliyet).
- **Riskli (körlüğü bozar):** sonuç değişkeninin yıllara göre seyri, dönem varyansları, 2017 / 2019 / 2020 çevresindeki davranış, kırılma ya da ayrışma aramak. Bunlar ön kayıt kilitlenmeden bakılırsa "görüldü" listesine yazılmalı ve hipotez o veride "kanıtlanamaz" (B18 adım 7, HARKing).
- **K1 bölmesi:** Doğrulama yarısının ülkelerine Aşama 3 ve benzetim bitene kadar dokunulmaz (R kılavuzu kural 4). Bölme sabit tohumla ve tabakalanarak keşiften önce yapılırsa, ayrıntılı keşif yalnız keşif yarısında yapılabilir.

## Açık karar
- Ülke bölmesi (K1) veri incelemesinden önce mi kilitlensin?
