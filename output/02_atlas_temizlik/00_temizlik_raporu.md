# Adım 2 · ATLAS temizlik raporu (09.12.2026)

Betik: `scripts/02_atlas_temizlik.R` · Tohum: 20261209 · Ham dosya: `data/raw/atlas_official_2026-12-01.csv` (SHA-256 doğrulandı) · Oturum: `99_oturum.txt`.
Bu raporda direnç düzeyi (R, %R, I payı) özetlenmez; yalnız kuralı bozan hücre sayıları ve yapısal bilgi (N, yıl, seri) var. Hiçbir satır silinmedi.

## 1. Dönüştürme ve satır denkliği (`01_satir_denkligi.csv`)
| Tablo | Ham satır | Hücre |
|---|---|---|
| `atlas_hucre` (26 tekil grup) — ana analiz tablosu | 77 683 | 16 375 |
| `atlas_birlesik` (4 birleşik direnç grubu) — ayrı | 6 912 | 2 304 |
| `atlas_veri_kalitesi` (yaş, cinsiyet tamlığı) — metaveri | 10 272 | 5 136 |
| **Toplam** | **94 867** | 23 815 |

Her ham satır tam bir hücre × göstergeye düştü; yinelenen ya da açıkta kalan satır yok. Seri sayısı (ülke × tekil grup): 803.

## 2. Tutarlılık kontrolleri (`02_kontrol_ozeti.csv`)
| Kontrol | Sonuç |
|---|---|
| T1 · Sayımlar negatif değil, tamsayı, R, I, S ≤ N | 0 ihlal |
| T2 · R + I + S = N (14 279 bakılabilen hücre) | 0 ihlal |
| T3 · %R = 100 R / N (14 779 bakılabilen hücre) | 0 ihlal (aşağıdaki nota bakın) |
| T5 · N = 0 | 0 hücre |
| T4 · %R bastırılmış ("-") | 993 hücre |
| T6 · %R yerine PNWT | 603 hücre |
| T7 · I ve S yok | 2 096 hücre |
| T8 · Kesintili seri | 103 seri (1 984 hücre) |

**T3 notu.** İlk çalıştırmada 11 023 hücre "uyumsuz" çıktı. Tanı (`fark = %R − 100 R/N`'in yalnız büyüklüğüne bakıldı): ATLAS yüzdeleri 9 ondalıkla yazıyor ama yuvarlanmamış, yaklaşık 10⁻⁸ hassasiyette kesilmiş; fark her hücrede (−10⁻⁸, 0] aralığında. Tolerans buna göre bir basamak genişletildi. Sonuç: yayımlanan %R, sayımlardan hesaplananla birebir aynı.

## 3. Bulgular

**Sayımlar tam ve tutarlı.** Bütün tekil hücrelerde R ve N var; I ve S olan her hücrede R + I + S = N. Model yüzdeyi değil sayımları kullanacağı için (K2) bastırma ve PNWT veri kaybı yaratmıyor.

**T4 · Bastırma kuralı N < 20** (`06_T4_*.csv`). Bastırılmış hücrelerde en büyük N = 19; bastırılmamışlarda en küçük N = 20; istisna yok. Bastırılmış 993 hücrenin 463'ünde N 1–9, 530'unda 10–19. R ve N sayımları bu hücrelerde de var. En çok E. faecium'da (yüksek düzey gentamisin 121, aminopenisilin 104, vankomisin 102) ve Acinetobacter'de (52–54) (`03_bayrak_patojen_grup.csv`).

**T6 · S. pneumoniae penisilin serisinin tamamı PNWT** (603 hücre, 2005–2025, 31 ülke; `07_T6_pnwt.csv`). Bastırılmamış 551 hücrenin hepsinde PNWT = 100 (R + I) / N. Yani yayımlanan yüzde "dirençli + artırılmış maruziyet" payıdır; R sayımı ayrıca var. Bu seri için R/N sayımlardan hesaplanabilir. **H1 için önemli:** I tanımı EUCAST 2019'da değişti ve bu serinin yayımlanan yüzdesi I'yı içeriyor.

**T7 · I ve S'nin olmaması tanımsal** (`08_T7_si_yok.csv`). 2 096 hücrenin tamamı üç grupta: E. faecalis yüksek düzey gentamisin (675), E. faecium yüksek düzey gentamisin (672), S. aureus MRSA (749). Bu grupların hiçbir hücresinde I ve S yok. Bunlar "var / yok" belirteçleri; I kategorisi tanımlı değil. Sonuç: H1'in "I payı sıçrar" öngörüsü bu üç grupta sınanamaz.

**T8 · Seri yapısı** (`09_T8_*.csv`, `data/derived/atlas_seri.csv`).
- Uzunluk: 803 serinin 227'si 21 yıl, 152'si 25 yıl, 105'i 20 yıl, 62'si 26 yıl. 4 yıl ve altı: 25 seri — hepsi LIE (2022–2025) ve GRC S. pneumoniae (2022–2025).
- Kesintili 103 seri; boş yıllar ülkeye göre (seri sayısı):
  - Tek yıllık ülke çapında boşluklar: FRA 2023 (22; pnömokok dışındaki bütün gruplar, Ek 1 K20 ile uyumlu), HRV 2009 (22 + 1), SWE 2009 (13 + 2), LIE 2024 (5), EST 2011 (3).
  - Çok yıllık boşluklar: SVK 2006–2010 (14), MLT 2006–2010 (2), GBR 2014–2018 (2; enterokok yüksek düzey gentamisin), ROU 2010–2015 arası (3), ISL 2010–2020 arası dağınık (6), ITA 2020–2021 (1), HRV 2020–2024 (1).
  - Tekil: CZE (2002–2004; 2007, 2008, 2010), DNK 2021 (2), LVA 2007, POL 2003 ve 2007.
  - Tam liste: `09_T8_kesintili_seriler.csv`.
- Bu bilgiler K1 bölmesine (S2: LIE ve GBR), K2'ye ve Ek C'ye (seri uzunluğu, yerel düzey modeli) girdi olur.

## 4. Kurguya etkiler (karar değil, girdi)
1. Ana analiz tablosu `atlas_hucre` (16 375 hücre, 803 seri) hazır; sayımlar tutarlı, düzeltme gerekmiyor.
2. S. pneumoniae penisilin için yanıt R/N mi, (R + I)/N mi? Ön kayıtta yazılmalı (H1 bağlantısı).
3. MRSA ve enterokok yüksek düzey gentamisinde I yok; H1'in I payı öngörüsü bu gruplar dışında sınanır.
4. LIE (≤ 4 yıl, eğitim döneminde yok) ve GRC S. pneumoniae (2022'den) eğitim dönemine katkı vermez; bölme evreni (S2) için girdi.
5. Birleşik direnç tablosunun rolü 5. adımda (Ek C, C2).

## 5. Türetilmiş dosyalar
`data/derived/`: `atlas_hucre.csv`, `atlas_birlesik.csv`, `atlas_veri_kalitesi.csv`, `atlas_seri.csv` (git dışında; üçüncü taraf verinin kopyası), `SHA256SUMS_atlas.txt`, `sozluk_atlas.md` (git'te).
