# 03 · Veri envanteri ve standartlaştırma önerisi (08.12.2026)

Kaynak: `scripts/01_yapisal_envanter.R`, `scripts/01b_yapisal_anahtar.R` → `output/01_yapisal_envanter/`.
Yalnız yapısal bilgi; sonuç değişkeni (R, %R, I payı) özetlenmedi. Test yapılmadı. Altı dosyanın SHA-256'sı doğrulandı.

## 1. Dosyalar ve veri türleri

| Dosya | Satır × sütun | Biçim | Birim (bir satır) | Yıllar | Ülke | Pay / payda |
|---|---|---|---|---|---|---|
| ATLAS (ECDC, EARS-Net) | 94 867 × 9 | **Uzun**: her gösterge ayrı satır, değer `NumValue` (karakter; "-" işareti) | ülke × yıl × patojen\|grup × gösterge | 2000–2025 | 31 kod (30 + LI) | R, S, I, Total tested (N) ayrı satırlar; %R ayrı satır |
| GLASS yeni döküm | 18 814 × 12 | Geniş | enfeksiyon türü × ülke × yıl × örnek × patojen × **tek ilaç** | 2018–2024 | 85 | Resistant / InterpretableAST; TotalSpecimenIsolates payda değil |
| GLASS eski derleme (2022) | 6 402 × 11 | Geniş | ülke × yıl × örnek × patojen × tek ilaç | 2017–2020 | 71 | Resistant / InterpretableAST |
| ResistanceMap | 11 344 × 14 | Geniş | ülke × yıl × organizma × ilaç grubu | 1998–2017 | 66 | `value` tamsayı % (I + R), `IsolatesTested`; sayım yok |
| Emons | 11 876 × 18 | Geniş | ülke × yıl × patojen × **tek ilaç**, yalnız yatan hasta | 1999–2019 | 29 | `N_I_R` (I + R), `N_S`, `N`; `p` = (I + R)/N; `N_tested` hepsi NA |
| drroutine (WHO TB) | 6 790 × 151 | Geniş, 151 gösterge | ülke × yıl × alan (tüberküloz rutin ilaç direnci) | — | 217 | Olgu sayıları (yeni / tedavi görmüş), bakteri izolatı değil |

### Ölçek düzeyleri
- **Nominal**: ülke, patojen, ilaç / grup, örnek türü, enfeksiyon türü, kaynak, WHO bölgesi.
- **Aralık (kesikli zaman)**: yıl.
- **Oran ölçeği, sayım**: N, R, S, I, N_I_R, N_S, IsolatesTested, TotalSpecimenIsolates.
- **Oran (0–100)**: %R, PercentResistant, value, p — türetilmiş; analizde sayımlardan yeniden kurulur.
- **Bileşimsel**: ATLAS'ta S + I + R = N (Rehber B14).

## 2. Yapısal bulgular

**ATLAS**
- Anahtar (Population, Indicator, Unit, RegionCode, Time) tekil; tam yinelenen satır yok.
- 8 gösterge: R (N), S (N), I (N), Total tested (N), %R, Penicillin non-wild-type % (603), Completeness age %, Completeness gender %.
- 38 Population değeri: 29 tekil patojen|grup + 3 "Combined resistance" (türetilmiş; yalnız R, %R, N) + 8 "Data quality" (yalnız completeness).
- Tekil gruplarda 16 375 hücrede R ve N var, 14 279'unda S ve I de var: **2 096 hücrede S/I yok**.
- **S. pneumoniae Penicillins**: 603 hücrede %R yerine PNWT % yayımlanmış (Ek 1, K11).
- "-" işareti yalnız % satırlarında: %R'de 1 115, PNWT'de 52, completeness'ta 14. Sayım satırlarında "-" yok.
- `TxtValue` tamamen boş.
- Kodlar ISO değil: **EL** (Yunanistan), **UK** (Birleşik Krallık).
- Yıl başına ülke: 2000'de 21, 2005–2010'da 28–29, 2011–2019'da 30, 2020–2021'de 29, 2022–2025'te 30. **UK 2000–2019**, **LI 2022–2025**.

**GLASS yeni**
- Anahtar tekil. `InfectionType = SDG` olan 923 satırın hepsi `Specimen = BLOOD`: E. coli × "Third-generation cephalosporins" (465) ve S. aureus × "Methicillin resistance" (458).
- **Düzeltme (01c sonrası):** SDG satırları tam kopya değil. E. coli 3. kuşak sefalosporin satırı, kandaki tek ilaç satırlarıyla (sefotaksim, seftriakson, seftazidim) aynı izolatları sınıf düzeyinde çakıştırır. **S. aureus ise dosyada yalnız SDG altında var** (458 satır); SDG satırları atılırsa S. aureus tamamen kaybolur. SDG "kopya" diye silinmez; gösterge bazında ele alınır.
- Yıl başına ülke 65 → 85 (2018–2024).
- İlaç tek ilaç düzeyinde (24 değer); sınıf adı yalnız SDG'de.

**GLASS eski**
- Adlar yeniyle farklı: Salmonella / Salmonella spp., Acinetobacter / Acinetobacter spp., GENITAL / UROGENITAL, Trimethoprim/sulfamethoxazole / Co-trimoxazole, Meticillin / Methicillin resistance, Benzylpenicillin / Penicillin G; "Tinidazole" satırları var (Ek 1, K22).

**ResistanceMap**
- Organizma adları ATLAS'tan farklı (Acinetobacter **baumannii**, Enterobacter aerogenes/cloacae, Salmonella Typhi/Paratyphi). İlaç grup düzeyinde, adları ATLAS'a yakın.
- 28 kaynak; EARS-Net 7 664 satır (ATLAS kopyası, Ek 1, K10).
- `code` = ISO2.

**Emons**
- Tek ilaç WHONET kısaltmaları (36), ATC sınıfları (8), patojen kodları; ülke adları tam ad.
- `test` = "yıl|ISO2|patojen|ilaç|INPAT" anahtarı; `combR` = "patojen|ülke|ilaç".
- Anahtar tekil.

**drroutine**
- Tüberküloz (M. tuberculosis) rutin ilaç direnci; izolat değil olgu tabanlı; hedef kitleyle (kan/BOS invazif bakteri) örtüşmüyor.
- `pi.name`, `pi.email` kişisel veri içeriyor; türetilmiş tablolara asla yazılmaz.

## 3. Standartlaştırma: ne demek, ne demek değil

Bu aşamadaki standartlaştırma **tanım ve biçim eşitlemedir** (harmonizasyon): aynı kavramın her kaynakta aynı ad, kod, birim ve tanımla durması. İstatistiksel standartlaştırma (logit dönüşümü, z puanı, standartlaştırılmış tahmin hatası) model aşamasının işidir (Rehber 02, Aşama 3–4).

## 4. Önerilen ortak şema (hücre düzeyi, uzun)

| Sütun | Açıklama |
|---|---|
| `kaynak` | atlas / glass / glass_eski / resistmap / emons |
| `ulke_iso3`, `ulke_iso2`, `ulke_kaynak_kodu` | ISO3 ortak anahtar; EL → GRC, UK → GBR |
| `yil` | tamsayı |
| `patojen` | tek standart ad (sözlük tablosu) + `patojen_kaynak_adi` |
| `ilac`, `ilac_duzeyi` | grup ya da tek ilaç; tek ilaç → grup eşlemesi ayrı sözlükte |
| `ornek_turu`, `hasta_tipi` | kan/BOS, idrar, dışkı, ürogenital; yatan hasta |
| `N` | payda: Total tested / InterpretableAST / N / IsolatesTested |
| `R`, `I`, `S` | mevcutsa sayım; yoksa NA |
| `IR` | I + R (Emons, ResistanceMap uyumu için; ATLAS'ta I + R'den kurulur) |
| `direnc_tanimi` | "R" ya da "I+R" |
| `test_hacmi` | GLASS TotalSpecimenIsolates (payda değil) |
| Bayraklar | `yuzde_bastirilmis`, `sir_yok`, `pnwt_gostergesi`, `turetilmis` (Combined), `sdg_kopya`, `R_yaklasik` (ResistanceMap'te %'den geri kurulan) |
| `kaynak_satir` | ham dosyadaki satır no (izlenebilirlik) |

Ayrı tablolar: ATLAS completeness (metaveri), Combined (türetilmiş), GLASS SDG (kopya). Hiçbir satır silinmez (Rehber 02, Aşama 1).

## 5. Kaynak bazında rol önerisi (Rehber 02, Aşama 2a)
- **ATLAS**: ana veri.
- **GLASS yeni**: AB/AEA dışı kısmı ayrı tekrar (K1-c); AB/AEA kısmı ATLAS'la uyum kontrolü.
- **Emons, ResistanceMap**: uyum ve duyarlılık (tanım I + R'ye eşitlenerek).
- **GLASS eski**: analiz dışı; yalnız yeni dökümle çakışan yıllarda revizyon kontrolü (Ek 1, E1.9).
- **drroutine**: kapsam dışı (farklı organizma, farklı birim, kişisel veri). Rehber 02'nin tanımsal kontrol tablosunda yer almıyor.

## 6. Dışarıdan gerekecek sözlükler (`data/external/`)
- Ülke kodu sözlüğü (ISO2/ISO3, ATLAS EL/UK, Emons tam adları).
- Patojen sözlüğü (kaynak adları → standart ad).
- İlaç sözlüğü: tek ilaç → EARS-Net grubu (EARS-Net raporlama protokolünden, kaynak gösterilerek).

## 7. Satır, hücre ve seri sayıları (`scripts/01c_satir_hucre_sayilari.R` → `output/01_yapisal_envanter/05_satir_hucre_sayilari.csv`)
- Hücre = ülke × yıl × patojen × ilaç (GLASS'ta × örnek türü). Seri = ülke × patojen × ilaç (× örnek).
- Payda toplamı test sonucu sayısıdır, izolat sayısı değildir: aynı izolat birden çok ilaç / grupta sayılır.
- ATLAS'ta "ilaç" sütunu grup adı sayısıdır (12); patojen–grup birleşimi tekil satırlarda 29.
