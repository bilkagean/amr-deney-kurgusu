# Devir notu: çalışmayı devralacak ajan için

*11.12.2026 · Kullanıcının kararıyla çalışma başka bir ajana (Gemini) devrediliyor. Bu not, nerede kalındığını ve sıradaki adımı özetler. Bağlayıcı metinler: `CLAUDE.md`, `on-kayit/on_kayit.md` (kilitli, 1.0; etiket `onkayit-v1.0`), `output/sapmalar.md`.*

## 1. Kurallar (değişmez)

- **CLAUDE.md'nin tamamı geçerli.** Özellikle:
  - kullanıcıya sormadan hiçbir test ya da analiz çalıştırılmaz;
  - `data/raw/` ve `00-onkayit/`'e yazılmaz; ham verinin SHA-256'sı her betikte denetlenir;
  - **doğrulama ülkelerine ve 2017–2025'e benzetim bitmeden dokunulmaz (K1);**
  - her adım git'e kaydedilir ve push edilir;
  - `kaynak-paket/` ve `data/raw/` git'e girmez.
- **Kararlar yalnız kullanıcının açık seçimiyle kaydedilir.** "Notlara ekle" ya da "deneyelim" bir karar değildir.
- **Ön kayıttan her ayrılış** durdurulur, kullanıcıya sorulur ve `output/sapmalar.md`'ye yazılır (Bölüm 15). Bu çalışmaya özgü kurallar kullanıcının kararıyla değiştirilebilir; usulü Bölüm 15'te.
- **Kayıtlı sapma ve notlar:** S-01–S-05, U-01.
  - S-04: Bölüm 11'deki yazım hatası (keşif 2005–2016).
  - S-05: 7. adım bu Mac'te.
  - U-01: temel modelin Stan yazılışı v5-hızlı.

## 2. Son durum

| Adım | Durum | Kaynak |
|---|---|---|
| 6 (ön kayıt ve kilit) | Bitti. Kilit 10.12.2026 | `on-kayit/KILIT.txt`, `notlar/29` |
| Model yazılışları ve hız (yalnız yapay veri) | Bitti. v5-hızlı (`stan/temel_model_v5h.stan`) seçildi (M-1); ilk sürümle sonsal denkliği yapay veride gösterildi | `notlar/30`–`32` |
| **7 (temel model, gerçek keşif verisi)** | **Yakınsamadı; kullanıcının kararı bekleniyor** | `notlar/33`, `output/07_temel_model/` |
| 7b ("iyi model" sınavı) | Çalıştırılmadı (yakınsayan model gerekiyor) | `scripts/07b_iyi_model.R` hazır |
| 8 (benzetim) | Başlamadı | `notlar/31`, `notlar/32` |

**7. adımın ayrıntısı:**
- `scripts/07_temel_model.R` ön kayıttaki üç denemede yakınsamadı:
  - 4 × (1000 + 1000): en büyük R̂ 1,32;
  - adapt_delta 0,95: 1,10;
  - 2000 + 2000: 1,42 ve 1.488 ıraksama.
- Sorunlu gruplar: *E. coli* karbapenem (R'si çoğu yıl 0), *S. pneumoniae* penisilin, *Acinetobacter* (Gram-negatiflere bağlı).
- Betik ön kayda uygun olarak durdu. Önsel duyarlılığı ve dondurulmuş sonsal hesaplanmadı.
- Çalışan bir iş yok.
- Üç denemenin ham Stan çıktıları (1,3 GB) `output/07_temel_model/stan_csv/`'de duruyor; git dışında (`.gitignore`), silinebilir.

## 3. Açık kararlar

1. **Yakınsama sorunu** (`notlar/33` Bölüm 4). Kullanıcıya sunuldu, yanıt bekleniyor:
   - **A (öneri):** Aynı modelin yazılış düzeltmesi, en çok 2 deneme. `R/veri_kesif.R`'de `theta_se <- pmin(..., 0.5)` sınırı R = 0 hücrelerinde gerçek belirsizliği (yaklaşık 1,4) çok küçük gösteriyor. Sınır kaldırılır ya da bu hücrelerde θ merkezsiz yazılır. Model değişmez; uygulama notu olarak yazılır.
   - **B (ön kayıttaki sıra, Bölüm 5.4):** Yardımcı karma model (beta-binom GLMM; ülke × seri rastgele düzey ve eğim; dispersiyon grup başına; `glmmTMB`) "iyi model" sınavına girer.
   - **C:** Model değişikliği (sapma).
2. **v_raw denklik kontrolü** (kullanıcı onayladı: "Evet, önce kontrol"). Yakınsayan bir model elde edilince, "iyi model" sınavından **önce** yapılır:

   ```
   Rscript scripts/06h_hiz_olcumu.R 4 1000 1000 4 2 temel_model hizli 0.2 0.99
   Rscript scripts/06h_hiz_olcumu.R 4 1000 1000 4 2 temel_model_v5h hizli 0.2
   Rscript scripts/06j_sonsal_denklik2.R temel_model_I4_w1000_s1000_c4_hizli_init0.2_ad0.99 temel_model_v5h_I4_w1000_s1000_c4_hizli_init0.2
   ```

   Model A ya da C ile değişirse kontrol yeni yazılışla yapılmalı.
3. **M-3, benzetim tasarımı** (`notlar/31` K-2, `notlar/32` 6.4): 7. adımdan sonra. Not: 200 tekrarlık kalibrasyonun %5'lik I. tip hata için hata payı ±3,1 puan; kalibrasyon tekrar sayısı artırılmalı.
4. **Yan oturumun aktardığı "N büyüklüğüne göre denetim önerisi".** Ayrıntısı bu oturumda yok; `raporlar/rapor03/` ya da kullanıcıyla teyit edilmeli.
5. **Onaylar:**
   - Google Cloud'da "CPUs (all regions)" kotasının artırılması: proje `teori1453`, şu an 32; kullanıcı yapar.
   - Bulut kurulumu ve benzetimin makine açılışları.
   - 9. adımda doğrulama verisinin açılması (ancak benzetimden sonra).

## 4. Sıradaki adım

Kullanıcıdan Bölüm 3, madde 1 için seçim alınır.
- **A seçilirse:**
  - `R/veri_kesif.R`'deki `theta_se` sınırı düzeltilir;
  - değişiklik `sapmalar.md`'ye uygulama notu (U-02) olarak yazılır;
  - `scripts/07_temel_model.R` yeniden çalıştırılır (bu Mac'te birkaç dakika);
  - yakınsarsa önce v_raw kontrolü (madde 2), sonra `scripts/07b_iyi_model.R` çalıştırılır.
- **B seçilirse:** Karma model için yeni bir betik yazılır, kullanıcıya gösterilir ve onayla çalıştırılır.

## 5. Dosya haritası

- **Model:**
  - `stan/temel_model_v5h.stan` (ana);
  - `stan/temel_model_v5h_onsel.stan` (önsel ölçekleri × k);
  - `stan/temel_model.stan` (ön kaydın dönüşümsüz yazılışı, referans).
- **Süzgeç:**
  - `R/suzgec_hizli.cpp`: benzetim için;
  - `R/suzgec_iyi_model.cpp`: "iyi model" sınavı için; kapsama sayıları da hesaplanıyor.
- **Veri hazırlığı:** `R/veri_kesif.R`. Yalnız keşif ve ≤ 2016; körlük denetimli.
- **7. adım:** `scripts/07_temel_model.R`, `scripts/07b_iyi_model.R`.
- **Ölçüm ve denklik (yalnız yapay veri):** `scripts/06h_hiz_olcumu.R`, `06i_sonsal_denklik.R`, `06j_sonsal_denklik2.R`.
- **Karar belgeleri:** `notlar/26` (ön kaydın açıklamalı okuması), `27`–`29` (kilitten önceki kararlar), `30`–`33` (model ve 7. adım).

## 6. Devralacak ajan için güvenlik önerileri (yan oturumun önerisi; kullanıcıya iletildi)

- `CLAUDE.md`'nin içeriği devralan ajanın talimat dosyasına (ör. `GEMINI.md`) kopyalanmalı.
- `data/raw/` ve `kaynak-paket/` ajanın okuma kapsamından çıkarılmalı (ör. `.geminiignore`). Analiz betikleri ham veriyi zaten yalnız `data/derived/` üzerinden okuyor.
- Aynı anda yalnız bir ajan bu klasöre yazmalı.
- Doğrulama verisinin açılması (9. adım) ve ön kayda dokunan her değişiklik için ikinci bir göz.
