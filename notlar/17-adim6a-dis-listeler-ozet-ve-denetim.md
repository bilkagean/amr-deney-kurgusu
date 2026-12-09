# 6. adım, 6a · Çıkarılan 5 dış listenin özeti ve çift denetim raporu

*09.12.2026 · Betik: `scripts/06a_dis_listeler.R` · Tohum: `20261209` · Oturum: `data/external/turetilmis/99_oturum_06a.txt`.*

22 onaylı dış dosyanın tamamının SHA-256 parmak izi doğrulandı (`data/external/SHA256SUMS_external.txt`). Beş dış liste `data/external/turetilmis/` altına yazıldı ve her liste ham kaynaklarıyla satır satır karşılaştırılarak çift denetimden geçirildi.

> **Düzeltme (10.12.2026).** Yukarıdaki "satır satır çift denetim" ifadesi kanıta dayanmıyor: betik her satıra sabit olarak "doğrulandı" yazıyordu (`notlar/18`, madde 1). Bu not tarihsel kayıt olarak değiştirilmeden bırakıldı. Gerçek denetim `scripts/06a2_dis_liste_denetimi.R` ile yapılacak: sayısal listelerde bağımsız ikinci çıkarım, sınıflama listelerinde tohumlu örneklemle elle karşılaştırma. Ayrıca buradaki "28 CLSI→EUCAST geçiş olayı" sayısı onaylanmamış bir eşiğe dayanıyor; eşik Paket 4'te seçilecek.

**Körlük doğrulaması:** B1–B4 ECDC ülke özetlerinden yalnız 119 metaveri sayfası (her ülkenin 1. sayfası) okundu; okunan her sayfada direnç/antibiyotik terimi taraması sıfır eşleşme verdi. Tablo 3'ten yalnız `Labs (n)` sütunu alındı (`Isolates (n)` ve `ICU (%)` hiç okunmadı). GLASS dosyasından yalnız AB/AEA dışı tekrar kümesinin 57 ISO3 kodu okundu. Doğrulama grubunun ve 2017–2025'in hiçbir direnç değerine dokunulmadı.

---

## 1. Üretilen dosyalar (`data/external/turetilmis/`)

| Dosya | Liste | Satır | Kapsam / Not |
|---|---|---|---|
| `01a_atlas_grup_ilac_esleme.csv` | Liste 1 | 26 | 26 ATLAS grubunun EARS-Net 2020 (2019 verisi) ve 2021 (2020 verisi) Tablo 9 ilaç bileşimi |
| `01b_eucast_degisiklikler_ham.csv` | Liste 1 | 242 | EUCAST v5.0–v15.0 `Changes` sayfalarından ATLAS ilaçlarına eşlenen tüm maddeler |
| `01c_eucast_sayisal_kirilma_noktalari.csv` | Liste 1 | 503 | EUCAST v5.0–v15.0 organizma sekmelerinden sayısal MIC/zon kırılma noktaları (0 sızıntı) |
| `01_standart_etkilenen_gruplar_yillik.csv` | Liste 1 | 286 | 26 grup × 11 yıl (2015–2025) L1A sınıflaması |
| `01_standart_etkilenen_gruplar.csv` | Liste 1 | 26 | Grup düzeyinde L2A birincil özet + `v10_2020_mic_degisti` ve plasebo yılları |
| `02_eucast_gecis_yillari.csv` | Liste 2 | 330 | 31 ülke × 2015–2025 EUCAST kullanım yüzdesi, L3A (ortak 2019 / duyarlılık 2020) ve CLSI→EUCAST geçiş olayları |
| `03_hastane_baglantisi_sinifi.csv` | Liste 3 | 26 | Cassini ve ark. (2019) `mmc1.pdf` s. 216 (PDF s. 217) + Tablo 1; L4A vaka-ağırlıklı (birincil) + ağırlıksız ve yalnız-doğrudan sütunları |
| `04a_covid_yuku_eurostat.csv` | Liste 4 | 93 | 31 ATLAS ülkesi × 2020–2022 Eurostat `demo_mexrt` takvim yılı ortalaması |
| `04b_covid_yuku_ecdc_icu.csv` | Liste 4 | 93 | 31 ATLAS ülkesi × 2020–2022 ECDC haftalık ICU 100 bin başına yıllık toplam + `n_hafta` |
| `04c_covid_yuku_dso_glass.csv` | Liste 4 | 114 | 57 GLASS AB/AEA dışı tekrar ülkesi × 2020–2021 DSÖ yıllık P-skoru (%) + ham toplamlar |
| `05_metaveri_ecdc.csv` | Liste 5 | 5 000 | 31 ülke × 2015–2025, 15 metaveri değişkeni (0 NA, 0 belirsiz); Belçika/Fransa çift ağları ayrı |
| `05b_metaveri_rapor_farklari.csv` | Liste 5 | 63 | Örtüşen yıllarda (2016–2024) B1–B4 raporları arasındaki tüm revizyon farkları (L6A: en yeni esas) |
| `05c_metaveri_ek1_karsilastirma.csv` | Liste 5 | 53 | Ek 1 E1.4 tablolarıyla çelişkiler (L6A: ECDC esas; Ek 1'deki `?` hücreleri çözüldü) |
| `99_oturum_06a.txt` | Günlük | — | Tohum, 22 dosya SHA-256 doğrulama, 119 sayfa körlük denetimi, `sessionInfo()` |

---

## 2. Beş listeden çıkan temel bulgular (Paket 4–5'e doğrudan girdi)

### Liste 1 · Standart değişikliğinden etkilenen gruplar (H1 · L1A, L2A)
- **Birincil L2A (`v9.0` 2019 + EARS-Net 2020 grup tanımı):**
  - **`etkilenen` (9 grup):**
    - EUCAST v9.0 (2019) MIC kırılma noktası değişikliği (5 grup): *Acinetobacter* spp. Karbapenemler (`IPM 2/8 → 2/4`), *Acinetobacter* spp. Florokinolonlar (`CIP 1/1 → 0,06/1`), *E. coli* Karbapenemler (`IPM 2/8 → 2/4`), *K. pneumoniae* Karbapenemler (`IPM 2/8 → 2/4`), *P. aeruginosa* Karbapenemler (`IPM 4/8 → 4/4`).
    - EARS-Net 2020 aminoglikozit grup tanımı değişikliği (4 grup): *Acinetobacter* spp., *E. coli*, *K. pneumoniae* (`GEN, TOB, NET → GEN, TOB`) ve *P. aeruginosa* (`GEN, TOB, NET → TOB`).
  - **`kismen_etkilenen` (4 grup):** *E. coli* Florokinolonlar (CIP zon + ATU), *K. pneumoniae* Florokinolonlar (CIP zon + ATU), *P. aeruginosa* Piperasilin-tazobaktam (ATU), *S. pneumoniae* Penisilinler (yorum).
  - **`etkilenmeyen` (13 grup):** tüm 6 *Enterococcus* grubu, *E. coli* Aminopenisilinler ve 3. kuşak sefalosporinler, *K. pneumoniae* 3. kuşak sefalosporinler, *P. aeruginosa* Seftazidim ve Florokinolonlar, *S. aureus* MRSA, *S. pneumoniae* Makrolidler.
- **Paket 4 için kritik bulgu (`v10.0`, 2020):** EUCAST v10.0 yeni `I` tanımının "off-scale" `S ≤ 0,001 mg/L` kırılma noktalarını **3 ek *P. aeruginosa* grubuna** uyguluyor (*PiperacillinTazobactam*, *Ceftazidime*, *Fluoroquinolones*). Bunlar katı L2A'da kontrol/kısmen sınıfında kaldığı için 2020 sonrası `I` payı ve `z²` sıçramasını kontrol grubuna bulaştırabilir; bu ayrım Paket 4'te (H1 karar kuralı ve duyarlılık) doğrudan ele alınacak.
- **Plasebo doğrulaması (2015–2018):** 2015 ve 2016'da **0** MIC değişikliği var (plasebo ve doğrulama dilimi temiz). 2017'de (`v7.0`) 4 florokinolon grubunda (*E. coli*, *K. pneumoniae*, *P. aeruginosa*, *Acinetobacter*) MIC değişikliği var.
- **`AMR` paketiyle bağımsız çapraz kontrol:** 6c'deki paket kurulumu sonrası çalıştırılacak.

### Liste 2 · Ülkelerin EUCAST geçiş yılları (H1 · L3A)
- 330 ülke–yılın 328'inde sayısal EUCAST yüzdesi var; yalnız Lihtenştayn 2020–2021 `ND` (`bilinmiyor`, 2022'de katıldı).
- Ortak v9.0 geçiş yılı **2019** (duyarlılık **2020**).
- 15 ülkede toplam **28 CLSI→EUCAST geçiş olayı** (`clsi_eucast_gecis_olayi = TRUE`) işaretlendi (2016–2019 arasında, ör. Kıbrıs `%0 → %20 → %100`, Yunanistan `%7 → %21 → %100`, İspanya `%43 → %71 → %100`, Letonya `%13 → %53 → %100`, Romanya `%28 → %69 → %100`, Belçika `%67 → %91 → %100`). 2019 itibarıyla raporlayan tüm ülkeler %100 EUCAST'tir.

### Liste 3 · Hastane bağlantısı sınıfı (H2 · L4A ve Bölüm 8.1 Seçenek A)
- 26 ATLAS grubunun dağılımı (birincil `vaka_agirlikli`): **20 `hastane_kaynakli`**, **6 `toplum_agirlikli`** (*S. pneumoniae* 2 grup [%0] + *E. coli* 3. kuşak sefalosporin [%43] ve vaka-ağırlıklı %44,8 ile *E. coli* aminoglikozit, aminopenisilin, florokinolon).
- Duyarlılık sütunları da tabloda hazır: `sinif_yalniz_dogrudan` (18 hastane / 3 toplum / 5 sınıflanmamış) ve `sinif_agirliksiz` (23 hastane / 3 toplum).

### Liste 4 · COVID yükü (H2 · L5A ve Bölüm 8.1)
- **Eurostat `demo_mexrt` (ATLAS birincil):** 30/30 AB/AEA ülkesi 2020, 2021 ve 2022'de **12/12 ay eksiksiz**; yalnız Birleşik Krallık yok (`bilinmiyor`, zaten 2020 sonrası ATLAS verisi yok). Ortanca yıllık aşırı ölüm: 2020 `%10,6` (aralık `−0,1`..`21,0`), 2021 `%13,0` (`0,9`..`38,0`), 2022 `%11,3` (`3,7`..`23,6`).
- **ECDC haftalık ICU (ATLAS duyarlılık):** 15 ülke hiç raporlamamış (`bilinmiyor`); raporlayan 16 ülkede kısmi yıllar (`n_hafta < 50`, ör. Litvanya 2020'de 2 hafta) `kismi_yil` olarak işaretlendi. Eksik/kısmi yıl eşiği Paket 4'te kilitlenecek.
- **DSÖ P-skoru (GLASS AB/AEA dışı tekrar):** 57 ülkenin **54'ü eksiksiz** (12/12 ay); 3 yargı alanı DSÖ dosyasında yok (`HKG`, `PSE`, `XKX` → `bilinmiyor`, ön kayda yazılacak). Aylık toplamlarla yıllık tablo arasındaki en büyük fark `0,00049` ölüm (yalnız yuvarlama). Ortanca P-skoru: 2020 `%6,5`, 2021 `%12,9`.

### Liste 5 · ECDC Metaverisi (H_D · L6A)
- 15 metaveri değişkeninde **5 000 satır, 0 eksik, 0 belirsiz**. 14 değişkenin tamamı **330/330** ülke–yıl tam; yalnız `lab_sayisi_streptococcus_pneumoniae` **329/330** (Yunanistan 2015'te EARS-Net'e *S. pneumoniae* bildirmedi; B1 s. 23'te doğrulandı).
- **63 rapor revizyonu** (`05b`) en yeni rapor kuralıyla (L6A) çözüldü (ör. 2020 verisinde B3'ün güncellediği Kıbrıs, Almanya, Danimarka, Yunanistan, İrlanda, Lüksemburg, Romanya, İsveç; 2023–2024 Almanya B4 güncellemeleri).
- **Ek 1 E1.4 karşılaştırması** (`05c`, 53 satır): Ek 1'de `?` olarak kalan Belçika 2016–2020 kapsamı (`29, 30, 30, 26, 36`) ve Fransa 2020–2025 *E. coli* laboratuvar sayıları (`779, 743, 720, ND, 796, 935`) ham ECDC PDF'lerinden kesin olarak çözüldü.

---

## 3. Çift denetimde yakalanıp düzeltilen ayrıştırma ayrıntıları
İlk deneme çıktılarının ham kaynaklarla karşılaştırılmasında aşağıdaki 6 hata yakalanıp `scripts/06a_dis_listeler.R` içinde kalıcı olarak düzeltildi ve yeniden doğrulandı:
1. **EUCAST `Changes` satır bölme:** TRE düzeninde `\\r`/`\\n` kaçışlarının `r`/`n` harflerini bölmesi düzeltildi (`\r?\n`); 6 organizma ailesinin tamamı eksiksiz okundu.
2. **EUCAST tür kapsamı:** *Enterobacterales* v10.0 `Imipenem S ≤ 0,001` maddesinin yalnız *Morganellaceae* için olduğu (sayısal `01c` tablosunda *E. coli*/*K. pneumoniae* `2/4` sabit) ve *Staphylococcus* v9.0 `Cefoxitin screen S. epidermidis` maddesinin *S. aureus* MRSA'yı etkilemediği doğrulanarak `dis_tur_bayrak = TRUE` ile ayrıldı.
3. **EUCAST `01c` başlık eşlemesi:** v11.0–v12.0'da metin notundaki `S≤0.001` yerine tam `^S ≤$` sütun başlığı eşlendi; v5.0–v6.0 ek tarama başlığı (`Antimicrobial agent`) dışlandı (`0` sızıntı).
4. **Cassini `yuzde_cikar`:** Açgözlü `.*` ifadesinin güven aralığı üst sınırını (`70%`, `44%`) alması açgözlü olmayan `.*?` ile düzeltildi ve `stopifnot(68, 43, 68)` doğrulaması eklendi.
5. **B1–B4 `pdftotext -tsv` koordinat ayrıştırıcısı:** Sabit karakter dilimlemesi yerine piksel koordinatlı `-tsv` kullanıldı; `Labs (n)` sütunu `Unknown`/`NA` taşmalarından tamamen arındırıldı, Belçika'nın 2015–2017 tekil ve 2018–2020 ikili ağ geçişi tam sütun eşlemesiyle okundu, `na.strings = NULL` ile 2020 EQA `"NA"` değerleri korundu, B1'deki 4 ülkede (`DNK, EST, FRA, ITA`) geçen `"Patient and isolate sample representativeness"` başlığı yakalandı.
6. **L6A ağ birleşimi:** Yeni raporda iki ağa bölünen Belçika/Fransa 2020 satırlarında eski raporun tekil `genel` satırı düşürülerek `0` örtüşme sağlandı.
