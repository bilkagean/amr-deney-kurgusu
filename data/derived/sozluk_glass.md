# GLASS türetilmiş tablolar · veri sözlüğü

Üreten betik: `scripts/02_glass_temizlik.R` · Tohum: 20261209 · Kaynak: `data/raw/GLASS_AMR_timeseries_all_2026-12-02.csv` (SHA-256 doğrulandı)

## Tablolar
| Dosya | Satır birimi | Rol |
|---|---|---|
| `glass_hucre.csv` | ülke × yıl × enfeksiyon türü × örnek × patojen × ilaç (ham satırla bire bir) | Temiz tablo; `kullanim` sütunu satırın rolünü belirtir |
| `glass_seri.csv` | kullanım × ülke × enfeksiyon türü × patojen × ilaç (yalnız kan) | Seri yapısı: ilk ve son yıl, yıl sayısı, boş yıllar |

## Sütunlar (`glass_hucre.csv`)
| Sütun | Anlam | Ham karşılığı |
|---|---|---|
| `iso3`, `ulke_adi`, `who_bolge` | Ülke (ISO 3166-1 alfa-3), adı, DSÖ bölgesi | `Iso3`, `CountryTerritoryArea`, `WHORegionName` |
| `yil` | Yıl (2018–2024) | `Year` |
| `enf_turu` | Enfeksiyon türü; SDG = sürdürülebilir kalkınma hedefi göstergesi satırı (örnek türü kan) | `InfectionType` |
| `ornek` | Örnek türü (BLOOD, URINE, STOOL, UROGENITAL) | `Specimen` |
| `patojen`, `ilac` | Patojen; tek ilaç (SDG satırlarında gösterge adı) | `PathogenName`, `AbTargets` |
| `N_toplam` | O örnek türünden o patojenin toplam izolat sayısı; patojen içinde bütün ilaçlarda aynı (G5) | `TotalSpecimenIsolates` |
| `N` | İlaçla test edilip yorumlanabilen izolat sayısı (payda); yayımlanan en küçük değer 10 | `InterpretableAST` |
| `R` | Dirençli izolat sayısı | `Resistant` |
| `pct_R` | Yayımlanan %R; 9 ondalığa yuvarlanmış, 100 R / N ile aynı (G3) | `PercentResistant` |
| `ab_aea` | Ülke AB-27 + İzlanda, Lihtenştayn, Norveç listesinde | — |
| `kullanim` | `tekrar` (AB/AEA dışı, kan) · `uyum` (AB/AEA kan + GBR 2018–2019) · `disarida_uk` (GBR 2020–2024) · `disarida_kan_disi` | — |
| `sdg` | `enf_turu = SDG` | — |
| `sdg_ecoli_3gc` | E. coli 3. kuşak sefalosporin SDG satırı; tek ilaç satırlarıyla birlikte sayılmaz | — |
| `atlas_grup` | Aday ATLAS grubu (payda karşılaştırmasındaki 21 çift); kan dışı, E. coli SDG ve eşlenmemiş ilaçlarda boş | — |
| `esleme_durumu` | Eşlendi / eşlenmedi (5. adımda karar) / patojen ATLAS'ta yok / SDG E. coli 3GC / kan dışı | — |

## Bayraklar (hiçbir satır silinmedi)
| Bayrak | Tanım |
|---|---|
| `tutarsiz_sayim` | G2: N_toplam, N ya da R negatif ya da tamsayı değil; R > N; N > N_toplam |
| `tutarsiz_pct` | G3: N > 0 ve |%R − 100 R/N| > 10^−ondalık |
| `n_sifir` | G4: N = 0 |
| `seri_kesintili` | G7: serinin ilk ve son yılı arasında boş yıl var (yalnız kan) |

Grup düzeyinde değer bu tabloda yoktur; ilaç → grup toplama kuralı kilitten sonra uygulanır.
