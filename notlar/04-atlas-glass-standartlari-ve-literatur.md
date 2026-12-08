# 04 · ATLAS (EARS-Net) ve GLASS standartları; iki veriyi birlikte kullananlar (08.12.2026)

Durum: taslak. Kaynaklara 8 Aralık 2026'da bakıldı.

## 1. ATLAS / EARS-Net standartları

Kaynak: ECDC, *Antimicrobial resistance (AMR) reporting protocol 2025 — EARS-Net surveillance data for 2024* (EpiPulse Cases), https://www.ecdc.europa.eu/sites/default/files/documents/EARS-Net-reporting-protocol.pdf ; karşılaştırma için 2023 protokolü (2022 verisi).

| Konu | Kural (protokol 2025) |
|---|---|
| Kitle | 8 tür: S. pneumoniae, S. aureus, E. faecalis, E. faecium, E. coli, K. pneumoniae, P. aeruginosa, Acinetobacter spp. Duyarlılık testi yapılmış **bütün kan ve/veya BOS izolatları**. |
| Birim | Hasta değil, **laboratuvar izolatı**; ülke düzeyinde toplanır. |
| Tekilleştirme | Aynı hastanın tekrarları atılır: yıl içinde hasta–mikroorganizma için **ilk tarih**; aynı gün kan ve BOS varsa **BOS öncelikli**; aynı ilaç birden çok kayıttaysa **R → I → S** önceliği. Sonuç: yıl başına hasta / mikroorganizma / örnek / ilaç için tek kayıt. |
| Yorum standardı | **EUCAST** klinik kırılma noktaları. 2020'den (2019 verisi) itibaren EUCAST dışı yorum kabul edilmiyor; diğer kılavuzu kullanan ülke/laboratuvar katılamıyor. |
| S / I / R tanımı | 2019 verisinden itibaren yeni EUCAST tanımı: **I = "duyarlı, artırılmış maruziyet"**. |
| Direnç ölçüsü | **%R = R / AST sonucu olan izolatlar**. I dirençli sayılmaz. |
| Grup düzeyi | Çoğu gösterge grup düzeyinde. Aynı tür–grup için birden çok ilaç raporlanmışsa **yalnız biri sayılır, R → I → S önceliğiyle**: grup içinde herhangi bir ilaca R olan izolat grupta R sayılır. |
| Grup tanımları (Tablo 9) | E. coli ve K. pneumoniae: florokinolon = CIP, OFX, LVX; 3. kuşak sefalosporin = CTX, CRO, CAZ; aminoglikozit = GEN, TOB; karbapenem = IPM, MEM; aminopenisilin (E. coli) = AMX, AMP. P. aeruginosa: aminoglikozit = **yalnız TOB**; florokinolon = CIP, LVX. Acinetobacter: aminoglikozit = GEN, TOB. Enterokok: yüksek düzey aminoglikozit = GEH; vankomisin; aminopenisilin. S. aureus: MRSA = FOX, OXA (FOX öncelikli); S. pneumoniae: penisilin = PEN, OXA (PNWT tanımı); makrolid = ERY, CLR, AZM. |
| Özel kurallar | MRSA hiyerarşisi (FOX → OXA → MET/FLC/CLO/DIC → PCR mecA / PBP2a); S. pneumoniae penisilin "non-wild-type": oksasilin zonu < 20 mm ya da benzilpenisilin MİK > 0,06 mg/L. |
| Küçük sayılar | Bir ülkede bir tür–ilaç için **20'den az izolat** varsa sonuç haritalarda ve etkileşimli veri tabanında (ATLAS) gösterilmez. Bizim verideki "-" işaretleri bununla uyumlu. |
| ECDC'nin kendi eğilim analizi | Son beş yıl; **ki-kare eğilim testi**. Yıl başına 20'den az izolatı olan, dönem içinde **veri kaynağında önemli değişiklik** olan ya da bütün yıllarda verisi olmayan ülkeler dışarıda. Duyarlılık analizi: beş yılın hepsinde raporlayan **laboratuvarlarla** tekrar (seçim yanlılığını dışlamak için). |
| İnsidans | Tahmini olgu = R olgu / kapsam; × 100 000 / nüfus (Eurostat). Kapsam eksikse komşu yılın kapsamı. |
| GLASS'a aktarım | ECDC, EARS-Net verisini DSÖ Avrupa Bölge Ofisi aracılığıyla GLASS'a iletir (ECDC yıllık raporları). |

## 2. GLASS standartları (kısmen doğrulandı)

Esas belge: WHO, *GLASS manual for antimicrobial resistance surveillance in common bacteria causing human infection*, 31 Ağustos 2023, ISBN 978-92-4-007660-0, https://www.who.int/publications/i/item/9789240076600. Tam metin (IRIS, 842,9 kB) otomatik indirmeye 403 verdi; **okunamadı**. Aşağıdakiler ikincil kaynaklardan ve kendi dosyamızın yapısından:

| Konu | Bilgi | Kaynak / güven |
|---|---|---|
| Örnek türleri | Kan, idrar, dışkı, üretra / serviks sürüntüsü | İkincil kaynak (PMC7319286); dosyamızda BLOOD, URINE, STOOL, UROGENITAL |
| Tekilleştirme | Patojen türü başına; hasta, sürveyans dönemi, **örnek türü** ve yaş grubu başına ilk izolat | Hirabayashi vd. 2020, PMC7319286 (GLASS–JANIS karşılaştırması); el kitabından doğrulanmadı |
| Payda | `InterpretableAST` (yorumlanabilir AST sonucu olan hasta / izolat); `TotalSpecimenIsolates` payda değil | Dosya yapısı + Ek 1; el kitabından doğrulanmadı |
| Yorum standardı | EUCAST ya da CLSI (ülke seçer) | Ek 1 ve ikincil kaynak; doğrulanmadı |
| Düzey | Tek ilaç; SDG göstergeleri sınıf düzeyinde (E. coli 3. kuşak sefalosporin, MRSA) | Dosya yapısı |
| AB/AEA verisi | ECDC, EARS-Net verisini DSÖ Avrupa üzerinden GLASS'a iletir → GLASS'ın AB/AEA kısmı **bağımsız değildir** | ECDC yıllık raporları; aktarımın ilaç / grup düzeyi doğrulanmadı (Ek 1, E1.10) |
| Pano | 8 patojen, 11 sınıfta 23 antibiyotik; 2016–2023 verisi, 141 ülke (2025 güncellemesi); bölgesel seri için ≥ 5 ülke raporluyorsa medyan ve ÇAA | DSÖ duyuruları (13.02.2024, 25.09.2025) |

## 3. İki veriyi birlikte kullananlar

Ana sonuç: **ATLAS (EARS-Net) dışa aktarımı ile GLASS dışa aktarımını ülke düzeyinde eğilim analizi için havuzlayan hakemli çalışma bulunamadı.** Birlikte kullanan iki tür kaynak var. Kaynak 3.1–3.3'ün ekleri bir alt ajan tarafından okundu; doğrudan okunmadı.

### 3.1 ECDC + DSÖ Avrupa ortak raporu (kurumsal yöntem)
*Antimicrobial resistance surveillance in Europe 2023 – 2021 data* (ECDC / WHO Europe), https://www.ecdc.europa.eu/sites/default/files/documents/Antimicrobial%20resistance%20surveillance%20in%20Europe%202023%20-%202021%20data.pdf
- EARS-Net (AB/AEA) + CAESAR (Avrupa Bölgesi'nin geri kalanı). Ülkeler çakışmıyor → **havuzlama yok, yan yana sunum**.
- Tanım eşitleme: yalnız kan + BOS; 2019'dan itibaren EARS-Net her tür için iki örneği de kabul ediyor ("ağları uyumlaştırmak için"); hasta–yıl–tür başına ilk izolat; **yalnız R dirençli**; grup = gruptaki en dirençli sonuç; < 20 izolatta yüzde gösterilmez.
- CAESAR EUCAST dışı kılavuzları kabul ediyor, S/I/R'yi aynı biçimde işliyor.
- İstatistik: AB/AEA ortalaması nüfus ağırlıklı; ülke eğilimi 5 yıl ki-kare eğilim testi; eksik yıl, < 20 izolat ya da düşük temsiliyet varsa eğilim dışı; sürekli raporlayan laboratuvarlarla duyarlılık.

### 3.2 GBD 2021 AMR (Lancet 2024), https://doi.org/10.1016/S0140-6736(24)01867-1
- TESSy/EARS-Net + GLASS + CAESAR + ~18 ağ, tek girdi havuzu.
- **I dirençli sayılır (I + R)**; sınıf = sınıfta herhangi bir ilaca dirençli (toplu veride en yüksek yüzde).
- Kırılma noktaları CLSI 2023'e yıl ve kılavuza özgü katsayılarla yeniden ölçeklenir.
- Ağ için sabit etki yok; tek açık yanlılık düzeltmesi üçüncü basamak / değil çaprazlaması (MR-BRT, logit ölçek).
- Model: aykırı değer ayıklama → yığılmış topluluk (GAM, elastik ağ, rastgele orman…) → ST-GPR.
- **Belirtilmemiş:** AB ülkelerinin hem EARS-Net hem GLASS'ta olmasından doğan çift sayımın nasıl ele alındığı; asgari izolat eşiği.

### 3.3 European Antimicrobial Resistance Collaborators (Lancet Public Health 2022), https://doi.org/10.1016/S2468-2667(22)00225-0
- WHO Avrupa Bölgesi 2019 yükü; TESSy/EARS-Net, GLASS, CAESAR tek havuzda; aynı işleme kuralları (I + R, sınıf kuralı). Kaynak çakışması belirtilmemiş.

### 3.4 Yakın ama aynı olmayan
- Rahbé vd., Wellcome Open Res 2024, https://doi.org/10.12688/wellcomeopenres.21181.2 — yalnız GLASS; endüstri verisiyle uyum: ülke–yıl–birleşim çiftlerinde mutlak fark < 0,1 payı (Catalán vd., Nat Commun 2022, https://doi.org/10.1038/s41467-022-30635-7).
- Allel vd., Lancet Planet Health 2023 — ResistanceMap + GLASS 2018 boşluk doldurma.

## 4. Bizim kurgu için çıkarımlar
1. **ATLAS'ın kuralı = bizim birincil tanım**: R / N, grup = en dirençli sonuç, kan + BOS, hasta–yıl–tür ilk izolat, EUCAST. Bu, rehber 02'nin Aşama 2a beklentisiyle aynı.
2. **GLASS'ın AB/AEA kısmı EARS-Net'in kopyası** → bağımsız doğrulama sayılmaz; yalnız uyum kontrolü (rehber 02, Aşama 2a). AB/AEA ülkeleri tek kaynaktan alınır.
3. **GLASS AB/AEA dışı = farklı kitle** (farklı ağlar, EUCAST ya da CLSI, örnek türü tekilleştirmesi) → havuzlanmaz; ayrı tekrar (K1-c). ECDC–DSÖ ortak raporu da havuzlamıyor, yan yana sunuyor.
4. GBD'nin I + R tanımı ve CLSI'ye yeniden ölçekleme bizim tanımla uyumsuz; yalnız duyarlılık için.
5. ECDC'nin kendi eğilim kuralı ("veri kaynağında önemli değişiklik" olan ülke dışarıda; sürekli raporlayan laboratuvarlarla duyarlılık) rehberin H_D kontrolleriyle (dengeli panel, olay kuklası) aynı mantıkta.
6. GLASS'ı ATLAS grubuna eşlemek için EARS-Net Tablo 9'daki ilaç listesi kullanılır; ama GLASS'ta grup içindeki ilaçlar aynı izolatları paylaştığından grup değeri tek ilaç satırlarından toplanamaz ("en dirençli" kuralı birey verisi ister). En fazla temsilci ilaç seçilebilir; bu bir karar noktasıdır.
