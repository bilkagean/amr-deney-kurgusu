# 6. adım · Dış veri kaynak tablosu (onay için)

*09.12.2026 · Bu tablo hazırlanırken hiçbir dosya indirilmedi.* Yalnız web'de arama yapıldı, sayfalar okundu ve sunucudan dosya boyutu soruldu (yalnız başlık bilgisi; dosyanın içeriği alınmadı).

6. adımın Karar 3A'sına göre bu tabloyu onaylarsan yalnız buradaki dosyaları indiririm. Tablo dışındaki her dosya için yeniden sorarım.

**Kurallar**
- **Nereye:** dosyalar `data/external/<kaynak>/` altına kaydedilir. Her birinin SHA-256 parmak izi ve indirme tarihi `data/external/SHA256SUMS_external.txt` ve `data/external/KAYNAKLAR.md` dosyalarına yazılır.
- **Git:** büyük ham dosyalar (PDF, XLS/XLSX, ZIP, CSV) git dışında tutulur. Bunlardan türetilen listeler git'e girer: etkilenen çiftler, geçiş yılları, COVID yükü tabloları.
- **Körlük:** bu kaynakların hiçbiri direnç verisi değil. Rehber 02, Ek A: "COVID verisinin kendisine bakmak sorun değildir. Sorun, AMR sonuçlarını görerek gösterge seçmektir." Bütün göstergeler ve kurallar AMR verisiyle eşleştirilmeden önce yazılır.
- **Boyut:** sunucunun bildirdiği değer. "Bildirilmiyor" yazanlarda sunucu boyutu söylemiyor; indirme sonrasında kaydedilir.

---

## A. H1 · Standart değişikliğinden etkilenen ilaç–bakteri çiftleri

Rehber 02: etkilenen çift listesi "EUCAST ve EARS-Net sürüm notlarından alınır, veriden değil." EUCAST'in yıllık kırılma noktası tablolarının her birinde bir önceki sürümden değişiklikleri listeleyen bir sayfa var. 2015–2018 tabloları plasebo yıllarında ve eğitim döneminde değişiklik olmadığını doğrulamak için; 2019–2025 tabloları etkilenen çiftleri belirlemek için.

Kaynak sayfa: [EUCAST Document Archive – Breakpoint tables](https://www.eucast.org/bacteria/document-archive/)

| # | Dosya | Geçerli yıl | Boyut |
|---|---|---|---|
| A1 | `v_5.0_Breakpoint_Table_01.xls` | 2015 | 1,97 MB |
| A2 | `v_6.0_Breakpoint_table.xls` | 2016 | 2,07 MB |
| A3 | `v_7.1_Breakpoint_Tables.xls` | 2017 | 2,51 MB |
| A4 | `v_8.1_Breakpoint_Tables.xlsx` | 2018 | 2,09 MB |
| A5 | `v_9.0_Breakpoint_Tables.xlsx` | 2019 (S, I, R tanımlarının değiştiği sürüm) | 2,78 MB |
| A6 | `v_10.0_Breakpoint_Tables.xlsx` | 2020 | 3,66 MB |
| A7 | `v_11.0_Breakpoint_Tables.xlsx` | 2021 | 4,64 MB |
| A8 | `v_12.0_Breakpoint_Tables.xlsx` | 2022 | 2,49 MB |
| A9 | `v_13.1_Breakpoint_Tables.xlsx` | 2023 | 2,56 MB |
| A10 | `v_14.0_Breakpoint_Tables.xlsx` | 2024 | 2,58 MB |
| A11 | `v_15.0_Breakpoint_Tables.xlsx` | 2025 | 2,60 MB |
| | **Toplam** | | **≈ 30 MB** |

Adresler: A1–A10 `https://www.eucast.org/fileadmin/eucast/pdf/Document_Archive/bacteria/breakpoint_tables/<dosya>`; A11 `https://www.eucast.org/fileadmin/eucast/pdf/breakpoints/v_15.0_Breakpoint_Tables.xlsx`.

**Önemli:** EUCAST sunucusu otomatik indirmeyi engelliyor (komut satırından istek 403 hatası alıyor). Bu engeli aşmaya çalışmam. İki yol var:
- **(i)** Dosyaları uygulamanın içindeki tarayıcı panelinden indiririm; panelde indirme çalışmazsa (ii)'ye geçerim.
- **(ii)** Bu 11 dosyayı sen indirip `data/external/eucast/` klasörüne koyarsın.

| # | Kaynak | Ne için | Adres | Boyut |
|---|---|---|---|---|
| A12 | EUCAST, "Definition of S, I and R" (web sayfası) | 2019 tanım değişikliğinin metni | https://www.eucast.org/bacteria/clinical-breakpoints-and-interpretation/definition-of-s-i-and-r/ | Web sayfası; indirme yok |
| A13 | ECDC, EARS-Net raporlama protokolü 2020 (PDF) | EARS-Net'in 2020'de ilaç gruplarında yaptığı değişiklikler (ör. aminoglikozit grubu) | https://www.ecdc.europa.eu/sites/default/files/documents/EARS-Net-reporting-protocol-2020.pdf | Bildirilmiyor (birkaç MB beklenir) |
| A14 | ECDC, EARS-Net raporlama protokolü 2021 (PDF) | 2021 değişiklikleri | https://www.ecdc.europa.eu/sites/default/files/documents/ears-net-reporting-protocol-2021.pdf | Bildirilmiyor |

## B. H1 ve kompozisyon kontrolü · Ülkelerin EUCAST'e geçiş yılları ve metaveri

ECDC'nin yıllık EARS-Net raporlarının "ülke özetleri" her ülke için şunları verir: EUCAST kullanan laboratuvarların yüzdesi (geçiş yılı), laboratuvar sayısı, nüfus kapsamı, temsiliyet ve kan kültürü oranı. Bu bilgi, Ek 1 E1.4'teki metaverinin kaynağından doğrulanması (karar noktası K12) için de gerekiyor. Her dosya birkaç yılı kapsıyor; hangi yılları kapsadığı indirildikten sonra doğrulanır.

| # | Dosya | Rapor yılı (veri) | Adres | Boyut |
|---|---|---|---|---|
| B1 | `Country summaries-AER-EARS-Net 202019.pdf` | 2019 verisi | https://www.ecdc.europa.eu/sites/default/files/documents/Country%20summaries-AER-EARS-Net%20202019.pdf | 29,8 MB |
| B2 | `AER_EARS-Net 2020 country-summaries.pdf` | 2020 verisi | https://www.ecdc.europa.eu/sites/default/files/documents/AER_EARS-Net%202020%20country-summaries.pdf | Bildirilmiyor |
| B3 | `antimicrobial-resistance-annual-epidemiological-report-country-summaries-2024-data.pdf` | 2024 verisi | https://www.ecdc.europa.eu/sites/default/files/documents/antimicrobial-resistance-annual-epidemiological-report-country-summaries-2024-data.pdf | Bildirilmiyor |
| B4 | `EARS-Net-AER-All-Countries-2026.pdf` | 2025 verisi | https://www.ecdc.europa.eu/sites/default/files/documents/EARS-Net-AER-All-Countries-2026.pdf | Bildirilmiyor |

2015–2018 yılları B1'in kapsamında değilse 2016–2018 raporlarının ülke özetleri için yeniden sorarım.

## C. H2 · COVID yükü

Rehber 02, Ek A: Eurostat aşırı ölüm birincil, ECDC hastaneye ve yoğun bakıma yatış duyarlılık.

| # | Kaynak | Ne için | Adres | Boyut |
|---|---|---|---|---|
| C1 | Eurostat `demo_mexrt`: aylık aşırı ölüm, AB ve EFTA ülkeleri, 2016–2019 tabanına göre yüzde | **Birincil COVID yükü** (keşif ve doğrulama ülkeleri) | https://ec.europa.eu/eurostat/api/dissemination/sdmx/2.1/data/demo_mexrt?format=TSV&compressed=false | Bildirilmiyor (küçük bir tablo; birkaç yüz KB beklenir) |
| C2 | ECDC, hastaneye ve yoğun bakıma yatış oranları (CSV; arşivlenmiş, son veri 2023'ün 47. haftası) | **Duyarlılık** göstergesi | https://opendata.ecdc.europa.eu/covid19/hospitalicuadmissionrates/csv/data.csv | 2,28 MB |
| C3 | C2'nin değişken sözlüğü (PDF) | C2'nin doğru okunması | https://www.ecdc.europa.eu/sites/default/files/documents/2021-01-13_Variable_Dictionary_and_Disclaimer_hosp_icu_all_data.pdf | Bildirilmiyor |
| C4 | DSÖ, COVID-19 ile ilişkili küresel aşırı ölüm tahminleri, 2020–2021 (ZIP) | **GLASS tekrarı** için AB/AEA dışı ülkelerin COVID yükü (Eurostat bu ülkeleri kapsamaz) | https://cdn.who.int/media/docs/default-source/world-health-data-platform/covid-19-excessmortality/2023-05-19_covid-19_gem.zip | ≈ 3,1 MB (sayfada "3088 Kb") |

Not: C4 yalnız 2020–2021'i kapsar; GLASS tekrarındaki COVID dönemi de 2020–2021. Bunun dışındaki yıllar için kural (ör. 2022'nin ayrı katsayısı) Paket 4'te sorulacak.

## D. H2 · Patojenlerin hastane bağlantısı sınıfı

H2'nin öngörülerinden biri: COVID etkisi hastane kaynaklı patojenlerde daha büyük. Hangi patojen–ilaç grubunun "hastane kaynaklı" sayılacağı kaynağıyla yazılmalı. Bunlar web sayfası olarak okunur; ek dosya gerekirse ayrıca sorarım.

| # | Kaynak | Ne için | Adres |
|---|---|---|---|
| D1 | Cassini ve ark. (2019), *Lancet Infect Dis* 19:56–66: AB/AEA'da dirençli enfeksiyonların yükü; patojen–ilaç birleşimlerine göre sağlık hizmetiyle ilişkili enfeksiyon payı | Sınıflamanın birincil kaynağı | https://pmc.ncbi.nlm.nih.gov/articles/PMC6300481 |
| D2 | Kinross ve ark. (2022), *Eurosurveillance* 27(46): COVID döneminde AB/AEA'da karbapeneme dirençli *Acinetobacter* kan enfeksiyonlarında büyük artış | Destekleyici kaynak | https://pmc.ncbi.nlm.nih.gov/articles/PMC9673235 |

## E. Yalnız çapraz kontrol (indirme değil; 6c'de paket kurulumuyla)

| # | Kaynak | Ne için |
|---|---|---|
| E1 | R paketi `AMR` (CRAN): `clinical_breakpoints` veri kümesi; EUCAST kırılma noktaları yıllara göre, makine tarafından okunabilir (WHONET'ten) | A1–A11'den çıkarılan etkilenen çift listesinin bağımsız kontrolü. Paket kurulumu 6c'de ayrıca onayına sunulur |

---

## Toplam
- **İndirilecek dosya:** 21 (A1–A11, A13–A14, B1–B4, C1–C4).
- **Bilinen boyutların toplamı:** yaklaşık 65 MB. B2–B4, A13–A14 ve C3 PDF'lerinin boyutu sunucu tarafından bildirilmiyor; her biri birkaç ile 30 MB arasında beklenir.
- **İndirme gerekmeden okunacak web sayfası:** 3 (A12, D1, D2).
- **Ham dosyaların indirme tarihleri.** Kurgu belgesinin 12. bölümü bunları da istiyor; bu bir indirme değil. ATLAS (`2026-12-01`) ve GLASS (`2026-12-02`) tarihleri dosya adlarında yazılı. `data/raw/dis-veriler/` altındaki dört dosyanın (Emons, ResistanceMap, eski GLASS, drroutine) indirme tarihlerini sen biliyorsan söylemen yeterli; bilmiyorsan "bilinmiyor" diye kaydedilir.
