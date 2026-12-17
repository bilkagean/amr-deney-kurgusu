# AMR deney kurgusu: R ile yeniden analiz

Avrupa (EARS-Net / ECDC ATLAS) ve dünya (WHO GLASS) antimikrobiyal direnç verisi üzerinde, istatistikçi rehberlerine göre baştan kurulan, ön kayıtlı ve ülke bölmeli doğrulama çalışması (Bölüm B).

**Durum: tamamlandı (17.12.2026).** Doğrulayıcı analizler, ikincil ve post hoc analizler ve makale sayılarının bağımsız yeniden hesabı (Ç-23) bitti. Bulut hesaplarında açık kaynak yok. Proje git etiketi `arastirma-sonu` ile kapatıldı.

## Önce bunları okuyun

| Belge | İçerik |
|---|---|
| [`raporlar/rapor06/rapor.pdf`](raporlar/rapor06/rapor.pdf) | **Rapor 7 (son rapor):** sonuçlar, bütün tablolar ve grafikler, makale metinleri, kayıtlar |
| [`raporlar/rapor05/rapor.pdf`](raporlar/rapor05/rapor.pdf) | Rapor 6: model ve test formülleri, seçimlerin dayanağı, hakem istekleri ve sonuçları, doğrulanmış kaynakça |
| [`00-onkayit/on_kayit.md`](00-onkayit/on_kayit.md) | Kilitli ön kayıt (hipotezler, testler, α, karar kuralları) |
| [`output/sapmalar.md`](output/sapmalar.md) | Ön kayıttan her sapma, gerekçesi ve onayı (S-01 … S-25, U-xx) |
| [`DENEY-KURGUSU.md`](DENEY-KURGUSU.md) | Kurgunun kilit öncesi tek belgesi (çalışma sırası, veri rolleri, K1–K12) |
| [`notlar/47-hipotezler-sonuclar-esikler.html`](notlar/47-hipotezler-sonuclar-esikler.html) | Hipotezler, karar eşikleri ve sonuçlar tek sayfada |

Raporların ilk beşi `raporlar/rapor00/` – `rapor04/` klasörlerindedir (ham veri, betimseller, ön kayıt, model hesaplanışı, temel model).

## Klasörler

| Klasör | İçerik |
|---|---|
| `rehberler/` | Esas rehberler (01, 02) ve eşlikçi belgeler (03–05) |
| `00-onkayit/` | Kilitli ön kayıt ve SHA-256 özeti (yazılmaz) |
| `data/raw/` | Ham veri (**git dışı**, üçüncü taraf); git'te yalnız `SHA256SUMS.txt` |
| `data/external/` | Dış listeler (EUCAST, ECDC, Eurostat, WHO); büyük ham dosyalar git dışı, kaynak tablosu `KAYNAKLAR.md` ve özetler git'te |
| `data/derived/` | Temizlenmiş tablolar (git dışı; `02_*` betikleri ham veriden üretir) |
| `R/` | Ortak fonksiyonlar (`analiz_ortak.R`, `h3_yardimci.R`, `benzetim_veri_uret.R` …) |
| `stan/` | Stan modelleri (`temel_model_e1_egitim.stan` asıl model; derlenmiş dosyalar git dışı) |
| `scripts/` | Aşama betikleri (aşağıdaki sıra) |
| `cloud/` | Benzetimin bulut düzenleyicileri ve imaj tanımları (GCP, Azure, AWS, Linode, Vultr, Modal, Kaggle) |
| `output/` | Bütün çıktılar; her alt klasörde betiğin oturum bilgisi (`99_oturum_*.txt`) ve çoğunda SHA-256 özeti |
| `output/kod_kilidi/` | Körlük öncesi kod kilidinin SHA-256 listesi (S-16, git etiketi `kilit-korluk-oncesi`) |
| `raporlar/` | Rapor 1–7 (LaTeX kaynağı, PDF, tablo ve grafik betikleri) |
| `notlar/`, `kisa-notlar/` | Karar belgeleri, adım kayıtları, makaleye eklenecekler |
| `geminiTasks/` | Gemini'nin körlük sonrası incelemesi (esas metin değil; bkz. `OKUBENI.md`) |

## Yeniden üretmek için

**Git'te olmayanlar.** Gizlilik ve lisans nedeniyle şunlar depoda yoktur: ham veri (`data/raw/`), dış ham dosyalar (`data/external/`'daki PDF/XLS/CSV), gönderilmemiş makale paketi (`kaynak-paket/`). Ham sentetik benzetim dalları (`output/08_benzetim/ana_run4_raw/` ve pilot ham klasörleri) da git dışıdır; GitHub sürümü `arastirma-sonu`'na ek dosya olarak konmuştur.

1. **Ortam.** R 4.5.1; paketler `renv.lock`'ta (`renv::restore()`). Stan için CmdStan 2.40.0 (`cmdstanr`). LaTeX raporları XeLaTeX ile derlenir (`latexmk -xelatex rapor.tex`), Times New Roman yazı tipi gerekir. Bütün betikler **depo kökünden** çalıştırılır.
2. **Ham veri.** ECDC Surveillance Atlas (ATLAS, EARS-Net) dışa aktarımı ve WHO GLASS AMR zaman serisi, ayrıca dış derlemeler (`data/raw/dis-veriler/`). Dosya adları ve SHA-256 özetleri `data/raw/SHA256SUMS.txt`'te; dış listelerinki `data/external/SHA256SUMS_external.txt`'te ve kaynakları `data/external/KAYNAKLAR.md`'de. Dosyalar yerine konduktan sonra özetler denetlenir:
   ```bash
   shasum -a 256 -c data/raw/SHA256SUMS.txt
   ```
3. **Sıra.**

| Aşama | Betikler | Not |
|---|---|---|
| Envanter, temizlik, bölme, betimsel | `00`–`04`, `06a`, `06a2`, `06d`, `06f`, `06g` | Bölme `03_ulke_bolmesi.R` (tohum dosyada) |
| Ortam ve hız ölçümleri | `06c` (renv kurulumu), `06h`–`06n` | Karar girdisi; yeniden üretim için gerekmez |
| Temel model | `07_temel_model.R`, `07b_iyi_model.R` | Dondurulmuş sonsal: `output/07_temel_model/dondurulmus_sonsal.rds` (git'te) |
| Benzetim | `08a`–`08g` (+ `cloud/`) | Bulutta koşuldu; 140 dondurulmuş Stan uyumu `output/08_benzetim/stan_uyumlar/` (git'te) |
| Köprü analizleri | `08h_kopru_kesif.R` | Keşif verisi, körlük öncesi |
| Doğrulayıcı analiz | `09_suzgec_z.R` → `10` … `18` | Kod kilidi altında (S-16); `09` uzun sürer (parçacık süzgeci) |
| Duyarlılık ve ikincil | `09b`, `11b`–`13b` (D-10 B), `14b_ek1`, `17c_ikincil_bh.R` | |
| Post hoc ve Ç-23 | `19`, `20` (Python), `21`, `22` | Körlük sonrası, keşifsel |
| Rapor tabloları | `raporlar/*/betik/*.R`, `scripts/r0*` | Mevcut çıktılardan tablo ve grafik üretir |

Her betik `set.seed` ile başlar; tohum ve paket sürümleri çıktı klasöründeki oturum dosyasına yazılır.

**Bütünlük denetimi** (17.12.2026'da GitHub'dan temiz klonda yapıldı):
```bash
shasum -a 256 -c output/kod_kilidi/SHA256SUMS_kod_kilidi.txt
shasum -a 256 -c output/kod_kilidi/SHA256SUMS_kod_kilidi_ek_S18.txt
```
- Ana kilit listesinde `scripts/14_h3.R` ve `R/h3_yardimci.R` **beklendiği gibi uyuşmaz**: ikisi S-18'de (optimizasyon limitleri) değişti ve yeni hâlleri ek listede mühürlüdür; ek liste tam uyar.
- Çıktı klasörlerindeki `SHA256SUMS_*.txt` dosyaları kendi klasörlerinin içinden denetlenir (`cd output/11_bozulma && shasum -a 256 -c SHA256SUMS_11.txt`); temiz klonda hepsi uydu. Tek istisna `output/06c_ortam/`: bu liste depo kökünden denetlenir ve içindeki `renv.lock` satırı uymaz, çünkü `renv.lock` sonradan güncellendi (S-09 Ek 2, H3 bağımlılıkları).
- Bütün R dosyaları (71) hatasız ayrıştırıldı; Python betikleri derlendi. Temiz klonda paketler kurulu olmadığından önce `renv::restore()` gerekir.

## Çalışma kuralları

[`CLAUDE.md`](CLAUDE.md) (yapay zekâ yardımcıları için kurallar; [`GEMINI.md`](GEMINI.md) aynı kurallar ve devralan ajan için ekler). Sonuç dili: "kanıtlandı" değil, "verilerle uyumlu ve rakip açıklamalar dışlandı".
