# Dış veri kaynakları (6. adım, 6a)

Onay: kullanıcı, `notlar/15-adim6-dis-veri-kaynak-tablosu.md`'deki 21 dosyalık tabloyu 09.12.2026'da onayladı. Bu klasöre yalnız o tablodaki dosyalar konur. Tablo dışı her dosya için yeniden onay alınır.

SHA-256 parmak izleri: `SHA256SUMS_external.txt`. Büyük ham dosyalar git dışındadır; bu belge ve parmak izleri git'tedir.

| # | Dosya | Kaynak | İndirme tarihi | Boyut (bayt) | Durum |
|---|---|---|---|---|---|
| A1–A11 | `eucast/` (11 kırılma noktası tablosu, v5.0–v15.0) | EUCAST Document Archive | — | — | **Bekliyor.** EUCAST sunucusu otomatik indirmeyi engelliyor (403); uygulamanın tarayıcı paneli de indiremiyor. Kullanıcı elle indirecek |
| A13 | `ecdc/EARS-Net-reporting-protocol-2020.pdf` | ECDC | 2026-12-09 | 1.327.980 | ✓ |
| A14 | `ecdc/ears-net-reporting-protocol-2021.pdf` | ECDC | 2026-12-09 | 829.564 | ✓ |
| B1 | `ecdc/Country_summaries-AER-EARS-Net_2019.pdf` | ECDC (özgün ad: `Country summaries-AER-EARS-Net 202019.pdf`) | 2026-12-09 | 29.817.907 | ✓ |
| B2 | `ecdc/AER_EARS-Net_2020_country-summaries.pdf` | ECDC (özgün ad: `AER_EARS-Net 2020 country-summaries.pdf`) | 2026-12-09 | 1.444.699 | ✓ |
| B3 | `ecdc/antimicrobial-resistance-annual-epidemiological-report-country-summaries-2024-data.pdf` | ECDC | 2026-12-09 | 1.788.809 | ✓ |
| B4 | `ecdc/EARS-Net-AER-All-Countries-2026.pdf` | ECDC | 2026-12-09 | 1.892.097 | ✓ |
| C1 | `eurostat/demo_mexrt.tsv` | Eurostat API (`demo_mexrt`, TSV) | 2026-12-09 | 15.817 | ✓ |
| C2 | `ecdc/hosp_icu_admission_rates.csv` | ECDC opendata (özgün ad: `data.csv`) | 2026-12-09 | 2.275.510 | ✓ |
| C3 | `ecdc/2021-01-13_Variable_Dictionary_and_Disclaimer_hosp_icu_all_data.pdf` | ECDC | 2026-12-09 | 559.415 | ✓ |
| C4 | `who/2023-05-19_covid-19_gem.zip` | DSÖ | 2026-12-09 | 3.084.119 | ✓ (henüz açılmadı) |

Web sayfası olarak okunacaklar (indirme yok): A12 EUCAST "Definition of S, I and R"; D1 Cassini ve ark. 2019; D2 Kinross ve ark. 2022.

## Ham veri dosyalarının indirme tarihleri (`data/raw/`)
| Dosya | İndirme tarihi |
|---|---|
| `atlas_official_2026-12-01.csv` | 2026-12-01 (dosya adından) |
| `GLASS_AMR_timeseries_all_2026-12-02.csv` | 2026-12-02 (dosya adından) |
| `dis-veriler/` (4 dosya) | Bilinmiyor (kullanıcıya soruldu) |
