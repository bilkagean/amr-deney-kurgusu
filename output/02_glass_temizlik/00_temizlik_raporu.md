# Adım 2 · GLASS temizlik raporu (09.12.2026)

Betik: `scripts/02_glass_temizlik.R` · Tohum: 20261209 · Ham dosya: `data/raw/GLASS_AMR_timeseries_all_2026-12-02.csv` (SHA-256 doğrulandı) · Oturum: `99_oturum.txt`.
Bu raporda direnç düzeyi (R, %R) özetlenmez. GLASS'ın bütün yılları (2018–2024) test dönemindedir; AB/AEA dışı kısmı tekrar kümesidir (K1-c). Raporda yalnız kuralı bozan hücre sayıları ve yapısal bilgi (N, yıl, seri, kapsam) var. Hiçbir satır silinmedi. Grup değeri hesaplanmadı: eşleme kuralı açık, "en dirençli ilaç" kuralı R'ye bakmayı gerektirir (kilitten sonra).

## 1. Kullanım etiketleri ve satır denkliği (`01_satir_denkligi.csv`, `02_kullanim_ozeti.csv`)
| `kullanim` | Tanım | Satır | Ülke | Yıl |
|---|---|---|---|---|
| `tekrar` | AB/AEA dışı, kan (BLOOD + SDG) | 8 564 | 57 | 2018–2024 |
| `uyum` | AB/AEA, kan; GBR 2018–2019 dahil | 3 060 | 21 (20 AB/AEA + GBR) | 2018–2024 |
| `disarida_uk` | GBR 2020–2024 | 125 | 1 | 2020–2024 |
| `disarida_kan_disi` | İdrar, dışkı, ürogenital | 7 065 | 70 | 2018–2024 |
| **Toplam** | | **18 814** | | |

Temiz tablo ham dosyayla satır satır aynı (18 814). Hücre birimi: ülke × yıl × enfeksiyon türü × örnek × patojen × ilaç.

## 2. Tutarlılık kontrolleri (`03_kontrol_ozeti.csv`)
| Kontrol | Sonuç |
|---|---|
| G1 · Anahtar tekilliği; ISO3 ↔ ülke adı ↔ DSÖ bölgesi bire bir; yıl 2018–2024; enfeksiyon türü × örnek beklenen biçimde | 0 ihlal |
| Sayıya çevirme (yıl, N_toplam, N, R, %R) | Boş ya da çevrilemeyen değer yok (`05_sayi_donusumu.csv`) |
| G2 · Sayımlar negatif değil, tamsayı; R ≤ N; N ≤ N_toplam | 0 ihlal |
| G3 · %R = 100 R / N (18 814 hücre; tolerans son basamağın bir birimi) | 0 ihlal |
| G4 · N = 0 | 0 hücre |
| G5 · N_toplam aynı ülke × yıl × enf. türü × örnek × patojen içinde tek değer | 3 867 grubun hepsinde tek değer |
| G7 · Kesintili seri (kan) | 360 / 1 929 seri |

**G3 notu** (`06_G3_fark_buyuklugu.csv`; yalnız farkın büyüklüğü). GLASS yüzdeleri yuvarlanmış: fark −5·10⁻¹⁰ ile +5·10⁻¹⁰ arasında, iki yönde de. ATLAS'ta ise kesilmişti. Dar tolerans (son basamağın bir birimi) yetti.

## 3. Bulgular

**Sayımlar tam ve tutarlı.** Her hücrede N_toplam, N, R ve %R var ve birbirleriyle tutarlı. GLASS'ta I ve S yok; bastırma işareti yok.

**GLASS 10'dan küçük paydaları yayımlamıyor** (`10_G6_*.csv`). Bütün kümelerde en küçük N = 10. Kan hücrelerinin N bantları:

| N bandı | `tekrar` | `uyum` |
|---|---|---|
| 0–9 | 0 | 0 |
| 10–19 | 522 | 62 |
| 20–29 | 428 | 52 |
| 30+ | 7 614 | 2 946 |

ATLAS'ta küçük hücreler satır olarak var, yalnız yüzdeleri gizli (N < 20). GLASS'ta N < 10 hücreler hiç yok; bu bir seçilim (kesme). K2'deki küçük N eşiği tekrar analizinde bu alt sınırla birlikte düşünülmeli.

**SDG satırları** (`09_*.csv`, `08_G5_sdg_N_toplam.csv`).
- *S. aureus*: GLASS'ta MRSA yalnız SDG satırında var. 458 ülke-yılın hiçbirinde *S. aureus* için başka kan satırı yok. Kural (SDG satırı kullanılır) zorunlu çıktı.
- *E. coli* 3. kuşak sefalosporin SDG satırı (465 ülke-yıl): 441'inde aynı ülke-yılın *E. coli* kan satırları var ve N_toplam ikisinde de aynı. Yani aynı izolat havuzu. 24 ülke-yılda (tekrarda 6, uyumda 18) SDG satırının yanında tek ilaç sefalosporin satırı hiç yok. Bu ülke-yıllarda 3. kuşak sefalosporin grubu için tek kaynak SDG satırıdır. Bu, 5. adımdaki eşleme kuralı kararına girdi.

**İlaç → ATLAS grubu eşleme tablosu** (`13_ilac_grup_esleme_tablosu.csv`). Payda karşılaştırmasındaki 21 çift eşlendi. Grup başına kan satırları:
- *E. coli*, *K. pneumoniae*: florokinolon (siprofloksasin, levofloksasin), 3. kuşak sefalosporin (sefotaksim, seftriakson, seftazidim), karbapenem (imipenem, meropenem).
- *Acinetobacter*: karbapenem (imipenem, meropenem), aminoglikozit (gentamisin), florokinolon (siprofloksasin, levofloksasin).
- *S. aureus*: MRSA (SDG satırı). *S. pneumoniae*: penisilin (penisilin G).

5. adımda karar verilecek, eşlenmemiş ilaçlar:
- *E. coli*, *K. pneumoniae*: ertapenem, doripenem, sefepim, kolistin, ko-trimoksazol; *E. coli* ampisilin.
- *Acinetobacter*: amikasin, doripenem, kolistin, minosiklin, tigesiklin.
- *S. pneumoniae*: sefotaksim, seftriakson, oksasilin, ko-trimoksazol.

*Salmonella* spp.'nin ATLAS'ta karşılığı yok (kan satırları kullanılmaz). Not: GLASS'ta oksasilin *S. aureus*'a değil *S. pneumoniae*'ya ait; *E. coli* ve *K. pneumoniae* için aminoglikozit satırı yok.

**Kapsam** (`12_*.csv`). Kan verisi olan ülke sayısı, tekrar kümesinde 2018'de 39'dan 2024'te 55'e çıkıyor. Uyum kümesinde 2018–2019'da 19, 2020'den sonra 20. GLASS'ta 10 AB/AEA ülkesi yok: BGR, EST, HUN, PRT, ROU, SVK, SVN, ESP, ISL, LIE. Kurgu belgesinde yazan "21 AB/AEA ülkesi" sayısı aslında 20 AB/AEA ülkesi + GBR'dir.

**GBR.** Uyum kümesindeki GBR serileri esasen tek yıllık: 2019'da bütün ilaçlar; 2018'de yalnız iki SDG satırı (MRSA, *E. coli* 3GC). Uyum kontrolüne GBR'nin katkısı 2019 ile sınırlı.

**Seri yapısı** (`11_G7_*.csv`, `data/derived/glass_seri.csv`). Seri = ülke × enfeksiyon türü × patojen × ilaç (kan).

| Yıl sayısı | `tekrar` (eşlenen) | `uyum` (eşlenen) |
|---|---|---|
| 1–2 | 0 | 19 (hepsi GBR) |
| 5 | 173 | 81 |
| 6 | 172 | 230 |
| 7 | 419 | 26 |

Tekrar kümesinde eşlenen seri 764, hepsi 5–7 yıl. Kesintili seriler: tekrarda 284, uyumda 76. Tek yıllık boşluklar çoğunlukta (en sık 2022, 2021). Tekrarda boşluk en çok MYS, EGY, KHM, PSE ve LBN'de; uyumda FRA ve NOR'da.

## 4. Kurguya etkiler
1. **H3 tekrarı.** Seriler 5–7 yıl (DENEY-KURGUSU Bölüm 4'teki "≤ 7 yıl" doğrulandı); boş yıllar da var. Rastgele eğim varyansı tahmini bu uzunlukta zayıf kalır. "Sınırlı sınanır" ifadesi yerinde.
2. **K2 · küçük N.** GLASS'ta N ≥ 10 alt sınırı var. Ana analizde (ATLAS) seçilecek eşik tekrarda bu sınırın altına inemez. Bu fark ön kayıtta yazılmalı.
3. **Eşleme kuralı (5. adım).** Açık kalan sorular:
   - eşlenmemiş ilaçların gruplara girip girmeyeceği (ertapenem, doripenem, amikasin, oksasilin ve diğerleri);
   - 24 ülke-yılda tek kaynak olan *E. coli* 3GC SDG satırının nasıl kullanılacağı;
   - birincil kural: temsilci ilaç mı, en dirençli ilaç mı.
4. **Uyum kümesi.** 20 AB/AEA ülkesi + GBR (yalnız 2019, iki SDG satırı için 2018). Kurgu belgesinde 21 AB/AEA ifadesi düzeltildi.

## 5. Dosyalar
- `data/derived/glass_hucre.csv`: 18 814 satır, ilaç düzeyi; etiketler ve bayraklar. Git dışı, üçüncü taraf verisi.
- `data/derived/glass_seri.csv`: seri yapısı. Git dışı.
- `data/derived/SHA256SUMS_glass.txt`, `data/derived/sozluk_glass.md`: git'te.
- `output/02_glass_temizlik/01–14`: kontrol sayımları, eşleme tablosu, kapsam.
