# ATLAS türetilmiş tablolar · veri sözlüğü

Üreten betik: `scripts/02_atlas_temizlik.R` · Tohum: 20261209 · Kaynak: `data/raw/atlas_official_2026-12-01.csv` (SHA-256 doğrulandı)

## Tablolar
| Dosya | Satır birimi | Rol |
|---|---|---|
| `atlas_hucre.csv` | ülke × yıl × patojen × tekil grup | Ana analiz tablosu |
| `atlas_birlesik.csv` | ülke × yıl × patojen × birleşik direnç grubu | Ayrı; tekil grupların izolatlarından türetilir, ana analize girmez (karar: Ek C, C2) |
| `atlas_veri_kalitesi.csv` | ülke × yıl × patojen (grup = Data quality) | Metaveri: yaş ve cinsiyet tamlığı (%); H_D kovaryat adayı |
| `atlas_seri.csv` | ülke × patojen × tekil grup | Seri yapısı: ilk ve son yıl, yıl sayısı, boş yıllar |

## Sütunlar
| Sütun | Anlam | Ham karşılığı |
|---|---|---|
| `iso3` | Ülke, ISO 3166-1 alfa-3 (EL → GRC, UK → GBR, diğerleri ISO2 → ISO3) | `RegionCode` |
| `yil` | Yıl | `Time` |
| `patojen`, `grup` | `Population` alanının '|' ile bölünmüş iki parçası | `Population` |
| `N` | Test edilen izolat sayısı | Total tested isolates |
| `R` | Dirençli izolat sayısı | R - resistant isolates |
| `I` | 'Duyarlı, artırılmış maruziyet' izolat sayısı | I - 'susceptible, increased exposure' isolates |
| `S` | Duyarlı izolat sayısı | S - susceptible isolates |
| `pct_R` | Yayımlanan %R; bastırılmışsa NA | R - resistant isolates, percentage |
| `pnwt` | Penisilin non-wild-type yüzdesi (yalnız S. pneumoniae penisilin); bastırılmamış her hücrede 100 (R + I) / N'e eşit (T6) | Penicillin non-wild-type isolates, percentage |
| `tam_yas`, `tam_cins` | Yaş ve cinsiyet bilgisinin tamlığı (%) | Completeness age / gender |
| `bastirilmis_*` | İlgili yüzde '-' ile bastırılmış | NumValue = '-' |

## Bayraklar (`atlas_hucre.csv`; hiçbir satır silinmedi)
| Bayrak | Tanım |
|---|---|
| `tutarsiz_sayim` | T1: N, R, I ya da S negatif, tamsayı değil, ya da R, I, S > N |
| `tutarsiz_ris` | T2: R, I, S, N dolu ve R + I + S != N |
| `tutarsiz_pct` | T3: N > 0 ve |%R − 100 R/N| > 10^−(ondalık−1). ATLAS yüzdeleri 9 ondalıkla yazılır ama ~1e-8 hassasiyette kesilmiştir (yuvarlanmamış); fark (−1e-8, 0] aralığındadır |
| `n_sifir` | T5: N = 0 |
| `bastirilmis_pct` | T4: yayımlanan %R '-' |
| `tanim_pnwt` | T6: hücrede %R yerine PNWT var (farklı tanım) |
| `si_yok` | T7: I ve S ikisi de yok |
| `seri_kesintili` | T8: serinin ilk ve son yılı arasında boş yıl var |

Atılan sütunlar: `HealthTopic` (tek değer), `TxtValue` (tamamen boş), `RegionName` (iso3 ile aynı bilgi), `Unit` (göstergeyle belirli; `output/02_atlas_temizlik/10_gosterge_birim.csv`).
