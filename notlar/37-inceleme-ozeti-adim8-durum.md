# İnceleme Paketi Özeti: Nerede Kaldık? (14.12.2026)

Bu belge, **AMR Deney Kurgusu** projesinin 0. adımdan bugüne (14.12.2026) kadar yapılan tüm işlerini, alınan kilitli kararları, şu an bulunduğumuz tam noktayı ve inceleme için özellikle dikkat edilmesi gereken teknik bulguları tek yerde özetler.

> **Körlük (K1) ve Gizlilik Beyanı:**
> - **Doğrulama grubunun (15 ülke) ve 2017–2025 döneminin direnç verilerine bu ana kadar hiç dokunulmamıştır (`K1` körlüğü tamdır).**
> - Bu inceleme ZIP paketinde **0 bayt ham ATLAS/GLASS verisi**, **0 bayt türetilmiş mikrobiyal veri (`data/derived/*.csv`)** ve **0 bayt yayımlanmamış eski çalışma (`kaynak-paket/`)** bulunur. Yalnız yöntem belgeleri, kilitli ön kayıt, açık kaynak/kamuya açık dış metaveri listeleri (`data/external/turetilmis/`), kodlar, sentetik/keşif özet raporları ve teşhis tabloları yer alır.
> - **İfade kuralı:** Bu çalışmada hiçbir sonuç için "kanıtlandı" denmez; "verilerle uyumlu ve rakip açıklamalar dışlandı" dili kullanılır.

---

## 1. Hızlı Durum Tablosu (Adım 0 – Adım 18)

| Adım | İçerik | Durum | Temel Çıktı / Rapor |
|---|---|---|---|
| **0–2** | Payda/envanter, ATLAS & GLASS temizlik, aynı izolat havuzu denetimi | **Tamamlandı ✓** | `raporlar/rapor00/rapor.pdf`, `raporlar/00-atlas-glass-ayni-izolat-havuzu.md` |
| **3** | Ülke bölmesi: 15 keşif / 15 doğrulama (tabakalı; K1 körlük kilidi) | **Tamamlandı ✓** | `output/03_bolme/`, `notlar/10-adim3-ulke-bolmesi.md` |
| **4** | Keşif grubu (`2005–2016`) betimsel analizleri | **Tamamlandı ✓** | `raporlar/rapor01/rapor.pdf`, `output/04_betimsel/` |
| **5** | Yol seçimi ve deney kurgusu kararları | **Tamamlandı ✓** | `DENEY-KURGUSU.md`, `notlar/12-adim5-yol-secimi.md` |
| **6** | Dış metaveri listeleri (EUCAST, Eurostat, ECDC, DSÖ GLASS), iki-yöntem + elle denetim, `renv` kilit, **Ön Kayıt Kilidi (`onkayit-v1.0`)** | **Tamamlandı ✓** | `on-kayit/on_kayit.md`, `on-kayit/KILIT.txt`, `raporlar/rapor02/rapor.pdf`, `raporlar/rapor03/rapor.pdf`, `raporlar/rapor04/rapor.pdf` |
| **7** | Temel Bayesçi durum-uzay modeli (`E1`, `S-06`, `U-02`): yalnız keşif `2005–2014` eğitimi + önsel duyarlılığı + 4-ülke sonsal denklik kontrolü | **Tamamlandı ✓** | `notlar/36-adim7-e1-sonuc-ve-denklik.md`, `output/07_temel_model/` |
| **7b** | Keşif `2015–2016` iç doğrulama **"İyi Model" sınavı** (`S-07`: olaylı ülke–yıllar hariç **4/4 geçti**) | **Tamamlandı ✓** | `output/07b_iyi_model/02_iyi_model_kurali.csv`, `output/sapmalar.md` (`S-07`) |
| **8** | **Benzetim (`96 × 1.000 = 96.000`, `S-08`, `S-09`, `U-04`)** | **ŞU AN BURADAYIZ** | **Run 0 ✓ · Run 1 (GCP Pilot) ✓ · Run 2 (Modal Pilot) ✓ → `clubSandwich` CR2 hatası yakalandı, düzeltme onayı bekleniyor** |
| **9–18** | Körlüğün açılması (ikinci göz sonrası), gerçek doğrulama (`z` süzgeci, `H_A`, `H1`, `H2`, `H3`, çoklu evren, nihai rapor) | **Kör / Bekliyor** | Doğrulama verisi 8. adım bitip ikinci göz onayı alınana kadar açılmaz. |

---

## 2. Kilitli Ön Kayıt, Sapmalar ve Uygulama Notları

- **Kilitli Ön Kayıt (`10.12.2026`, etiket `onkayit-v1.0`):** `on-kayit/on_kayit.md` (`SHA-256: 6767ab6459df48a9471c743571b5eab43a3277302f8440e9a1eb14aa92602f54`).
- **Esas yöntem belgeleri:** `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` ve `rehberler/02-ANA-deney-kurgusu-rehberi.pdf`.
- **Tüm kilit sonrası sapmalar ve uygulama notları** (`output/sapmalar.md`, hepsi doğrulama verisi açılmadan önce ve kullanıcı onayıyla):
  - **`S-04`:** Yazım hatası düzeltmesi (7b iç doğrulaması keşif `2015–2016` kullanır; kestirim yine `2005–2014`).
  - **`S-05`:** 7. adımın yerel Apple M3 Mac'te çalıştırılması.
  - **`S-06` (`E1`):** Grup varyans hiyerarşisinin toplam oynaklık + kalıcı pay ($S_g, \rho_g$) olarak güncellenmesi (nadir gruplarda bağımsız $\log\sigma_{\varepsilon,g}$ iki-modluluğunu gidermek için; raporda "keşifsel düzeltme" notuyla sunulur).
  - **`S-07` (`C1`):** 7b "iyi model" sınavında kararın önceden tanımlı **"olaylı ülke–yıllar hariç"** sürümüyle verilmesi (`589` hücre: MASE `0,763`, HLN DM `p = 0,0058 / 0,0036`, MZ `p = 0,1537`, `%95` kapsama `0,9508`, `%90 GA [0,9311, 0,9671]` TOST ✓, Kupiec `p = 0,941`, Christoffersen `p = 0,562` → **4/4 geçti**; "dahil" sürüm `766` hücre, kapsama `0,9569`, üst sınır `0,0017` taşmayla yan yana raporlanır — kaynak: `output/07b_iyi_model/02_iyi_model_kurali.csv`).
  - **`S-08`:** 8. adım benzetiminin **iki aşamalı iç-içe Monte Carlo dallanması** ile yürütülmesi (`M = 50 × 4` eğitim koşulu = `200` bağımsız `E1` Stan × `K = 20` bağımsız doğrulama geleceği × `24` senaryo = `96 × 1.000 = 96.000`; süzgeçte `D = 50` çekiliş × `1.000` parçacık; gerçek doğrulama 9. adımda kilitli `D = 200` korunur; Claude ikinci gözünün 6 kuralı eklendi).
  - **`S-09` (`H3-B`):** Yalnız 8. adım benzetiminden `H3` küresel `glmmTMB` yanlış alarm koşusunun çıkarılması (`06l` gerçek ölçümünde tek başına `1.069` M3 çekirdek-saat tuttuğu için; gerçek doğrulamadaki `14_h3.R` tek koşu = `28 sn`, 5 testli Holm ailesi `α = 0,05/5` ve Laney $p'$ aynen korunur).
  - **`U-01` – `U-04` (uygulama notları, model/ölçüt değişmeden):** `v5h` Kalman + `z_lam` + `theta_z` yazılışı (`U-01`; `06j` 756 karşılaştırmada `0` adet `|z| > 3` ile doğrulandı), 7. adımda `4 × (2000 + 4000)` adımı (`U-02`), kesin BTRS+BINV binom üreteci `suzgec_hizli2.cpp` (`U-03`), sentetik Stan işçisinde aynı veride Ö-7A `adapt_delta = 0,95 → 0,99` merdiveni (`U-04`).

---

## 3. Adım 7 (`E1`) Kısa Özeti

Kaynaklar: `scripts/07_temel_model.R`, `output/07_temel_model/02_yakinsama.csv`, `04_ust_parametreler.csv`, `05_onsel_duyarliligi.csv`, `notlar/36-adim7-e1-sonuc-ve-denklik.md`.

- **Veri:** 15 keşif ülkesi, 388 seri, 3.245 gözlem (`2005–2014`).
- **Yakınsama (`4 × (2000 + 4000)`, `adapt_delta = 0,85`, 586 sn):** En büyük $\hat R = 1{,}0080$ (`< 1,01`), en küçük bulk-ESS `513` (`> 400`), en küçük tail-ESS `873` (`> 400`), **`0` ıraksama** — 21 parametre ailesinin tamamı geçti.
- **Sonsal denklik (`scripts/06j_sonsal_denklik2.R`, `output/06h_hiz_olcumu/07_denklik2_ozeti.txt`):** `stan/temel_model_e1.stan` (Kalman + `z_lam` + `theta_z`) ile dönüşümsüz ham `E1` arasında 252 değişken × 3 ölçüt = **756 karşılaştırmada `0` adet `|z| > 3`**, medyan SS oranı `0,999–1,002` (**6,4× hızlı**).

---

## 4. Adım 8 (Benzetim): Şimdiye Kadar Yapılanlar ve Tam Nerede Kaldık?

### 4.1. Tasarım (`S-08`)
- **4 eğitim koşulu** (`aşırı yayılım {düşük, yüksek} × ülke sayısı {15, 30}`) × **`M = 50` bağımsız sahte `2005–2014` eğitim verisi** = **`200` bağımsız `E1` Stan uyumu** (Google Cloud `teori1453`, `us-central1`, onaylanan `CPUS_ALL_REGIONS = 384`).
- Her Stan uyumundan eğitim ülkelerinden **tamamen bağımsız `K = 20` doğrulama geleceği (`2005–2025`)** üretilir (`R/benzetim_veri_uret.R`); her gelecek `24` test senaryosuna kesin ağaç (**Yol A**, `R/suzgec_yola.cpp`, `D = 50` çekiliş × `1.000` parçacık) ile dallandırılır → **`96 × 1.000 = 96.000`** hücre-tekrar (Modal.com).
- Beklenen değerde tam yansızdır ($\mathbb{E}[\hat p_M] = p_{\text{tam}}$); Stan kestirim belirsizliği ($\sigma_{\text{Stan}}^2$) 96 hücrenin tamamının içinde yer alır; her hücrede küme-sağlam MCSE, $\widehat{\mathrm{ICC}}$ ve $R_{\text{eff}}$ hesaplanır.

### 4.2. Run 0 — Hazırlık ve Sahte-Gerçek Karşılaştırması (`Tamamlandı ✓`)
Kaynaklar: `scripts/08a_sahte_veri_kontrolu.R`, `output/08_benzetim/00_sahte_vs_gercek_kesif.csv`, `00_sahte_gercek_bant_kontrolu.csv`.
- 4 ham dosyanın SHA-256 özeti doğrulandı (`data/raw/SHA256SUMS.txt`).
- Buluta yalnız `11,1 KB`'lık ham-verisiz özet parametre paketi (`benzetim_parametre_paketi.rds`) gider.
- **50 sentetik vs gerçek keşif (`2005–2016`) karşılaştırması:** hücre sayısı `4.011` vs `4.010,5`; medyan direnç `%16,67` vs `%16,64`; `R = 0` oranı `%11,92` vs `%11,41`; yıllık logit değişimi SS `0,671` vs `0,650`; `|Δy| > 1,5` kuyruk oranı `%5,96` vs `%5,49`.
- **Yol A bit-birebir doğrulama:** 5/5 senaryoda tam süzgeçle maksimum mutlak fark **`0,00e+00`**.

### 4.3. Run 1 — GCP Stan Pilotu (`Tamamlandı ✓`, VM silindi)
Kaynaklar: `cloud/gcp_run1_baslat.sh`, `cloud/gcp_stan_isci.R`, `output/08_benzetim/stan_pilot/ozet_batch_20261212_231839.csv`, `stan_004_teshis.csv`, `run1_log.txt`.
- `c2d-highcpu-56` üzerinde `11` pilot Stan (`10 × 15-ülke + 1 × 30-ülke`) paralel koşuldu: **`75,5 dk` duvar süresi**, **`~\$2,65`** (ücretsiz `₺2.990` GCP krediden).
- **Ölçülen gerçek hızlar ve yakınsama (`10 / 11` ilk denemede geçti):**
  - `15-ülke` (`9 / 10` geçti): ort. **`41,5 dk`** duvar (`2,48` çekirdek-saat/uyum), $\hat R = 1{,}0026\text{–}1{,}0081$, bulk-ESS `487–2.108`, tail-ESS `706–2.973`, **`0` ıraksama**.
  - `30-ülke` (`stan_101`, `1 / 1` geçti): **`67,5 dk`** duvar (`4,41` çekirdek-saat), $\hat R = 1{,}0042$, bulk-ESS `816`, tail-ESS `2.279`, **`0` ıraksama**.
  - **`stan_004` bulgusu (`S-08` Kural 4):** `R̂ = 1,0036–1,0040` ve `ESS = 1.115–2.326` mükemmel olmasına karşın `adapt_delta = 0,95` ile 1. denemede `2`, yeni verideki 2. denemede `4` ıraksama (`/ 16.000`) verdi (`1 / 11 = %9,1 > %5` durma kuralı çalıştı). Bunun üzerine kullanıcı onayıyla **`U-04`** eklendi: 2. deneme artık veriyi çöpe atmadan **aynı sentetik veride `adapt_delta = 0,99, max_treedepth = 12`** çalıştırıyor (seçim yanlılığı sıfır); yalnız o da geçmezse yeni tohum (`> %5` ise durma).

### 4.4. Run 2 — Modal Pilot (`Tamamlandı ✓`) VE YAKALANAN KRİTİK PAKET HATASI
Kaynaklar: `cloud/modal_benzetim_pilot.py`, `cloud/modal_benzetim_isci.R`, `scripts/08c_pilot_ozet.R`, `output/08_benzetim/pilot_ozet/01_pilot_icc_ve_reff.csv`, `02_pilot_50_vs_200_karsilastirma.csv`, `03_pilot_tum_dallar.csv`.

Hazır olan `9` adet 15-ülke Stan kalıbından `9 × 20 = 180` bağımsız dal + 2 kritik boş hücrede `D = 50` vs `D = 200` kontrolü (`360` çift) Modal'da **`11,3 dk`** ve **`\$1,55`** ile koşuldu.

#### (A) Başarıyla Doğrulanan 3 Temel Bulgumuz
1. **`D = 50` vs `D = 200` (`360` eşleştirilmiş çift):**
   - `t` istatistiği korelasyonu: `H1-z²` **`0,9990`** (`komp = yok`) / **`0,9976`** (`komp = var`); `H2-z²` **`0,9988`** / **`0,9998`**; `H_A` **`0,9992`** / **`0,9998`**.
   - Ortalama `z²` farkı **`+0,00158`**, `%95` kapsama farkı **`-0,028` puan**, ret uyuşmazlığı **`%0,00`**.
2. **`M = 50` dallanma (`ICC` ve $R_{\text{eff}}$):**
   - `H1-z²` (`t`) `ICC = 0,0194` (`R_eff = 731`), `H2-z²` (`t`) `ICC = 0,0000` (`R_eff = 1.000`), `H_A` ret `ICC = 0,0168` (`R_eff = 758,5`, `<= 0,05` ✓ → **`M = 50` uygun**).
   - Küresel `ort_z2` (`1,0051`) için `ICC = 0,6592` çıkması, çoklu Stan dallanmasının gerçek Stan belirsizliğini başarıyla ölçtüğünü ve `H1`/`H2` farklarında bunun sadeleştiğini doğruladı.
3. **Üreteç ve nokta kestirimler:** Boş hücrede `ort_z2 = 1,0051`, `%95` kapsama **`%95,82`**, nokta kestirimler sıfırda (`H1-logit = +0,0029`, `H2-z² = +0,0011`, `H_A = +0,0013`).

#### (B) Yakalanan Kritik Paket Hatası (`clubSandwich 0.7.1` + `fixest::feols`) — ŞU AN BURADA DURDUK
Run 2 çıktısında boş hücrelerde `H1` ve `H2` ret oranlarının **`0,0000`** (`0 / 180`), `orta` gücün ise **`%0,6`** çıkması incelenince `clubSandwich 0.7.1` kaynak kodunda kritik bir sessiz uyumsuzluk tespit edildi:
- **`clubSandwich 0.7.1`'de `fixest` metodu (`vcovCR.fixest`, `model_matrix.fixest`, `augmented_model_matrix.fixest`) mevcut değildir.**
- `feols(... | seri_id + ulke_yil)` veya `feols(... | seri_id + yil)` nesnesi `vcovCR()`'ye verildiğinde paket sessizce `vcovCR.default`'a düşmekte; `model.matrix(obj)` sabit etkileri çıkarmadan **ham `X`** döndürürken, `sandwich::bread(obj)` `fixest`'in **sabit-etki çıkarılmış** matrisini döndürmektedir (`augmented_model_matrix` ise `NULL` dönmektedir).
- Bu tutarsızlık nedeniyle 15 ülkeli panelde Satterthwaite serbestlik derecesi **`df = 1,01 – 1,05`** değerine çökmekte (`~11–14` olmalıydı; `df = 1` ile tek yönlü `α = 0,05` eşiği `t = 1,78` yerine `t = 6,31`'e fırlamakta!), ayrıca `feols` tekil serileri düşürdüğünde satır sayısı uyuşmazlığı nedeniyle `H2`/`H_A`'da `1.224`, `H1`'de `192` satırda **`NA`** oluşmaktadır.
- *(Not: Daha önce `06m` ölçümünde `feols + CR2` ile `demean + lm + CR2` arasında çıkan `13` ve `27,9` `df` farkının gerçek sebebi de budur: yanlış olan `demean + lm` değil, `vcovCR(feols)` imiş!)*
- **Önemi:** Bu hata `\$1,55`'lik pilotta yakalanmasa hem 96.000 benzetim hem de gerçek doğrulama analizleri (`10_h1.R`, `12_h2.R`, `13_ha.R`) geçersiz `df ≈ 1` sonuçları üretecekti.

#### (C) Planlanan Kesin Çözüm (Onay Bekliyor)
Pustejovsky & Tipton (2018, *JBES*) Teoremi uyarınca `clubSandwich`'in tam desteklediği **`lm` (`vcovCR.lm`)** üzerinde, tekil gözlemler önce temizlenerek:
1. **`H1` (`| seri_id + ulke_yil`) ve `H_A` (`| seri_id`):** Her iki sabit etki de `iso3` kümesinin tamamen içinde olduğu için ağırlıklı/ağırlıksız `fixest::demean` + `lm(y_tilde ~ X_tilde - 1)` + `vcovCR(..., type = "CR2")` → tam açık kukla değişkenli `lm(y ~ X + factor(seri_id) + factor(ulke_yil))` ile makine hassasiyetinde (`< 1e-12`) birebir aynı CR2 `SE` ve Satterthwaite `df`.
2. **`H2` (`| seri_id + yil`):** Küme içi `seri_id` `demean` edilir, kümeler arası `factor(yil)` (yalnız 10 sütun) açıkça `lm()` formülüne konur → yine tam açık kuklalı `lm()` ile makine hassasiyetinde birebir aynı `SE` ve `df`.

---

## 5. Kalan Adımlar, Süre ve Maliyet Planı

Kalan bütün betikler şimdiden yazıldı ve sözdizimi doğrulandı (`cloud/gcp_run3_baslat.sh`, `scripts/08d_run3_bolumle.R`, `cloud/modal_benzetim_ana.py`, `scripts/08e_benzetim_raporu.R`), ancak **hiçbiri kullanıcı onayı olmadan başlatılmayacaktır**:

| Sıra | Adım | Ortam | Tahmini Süre | Tahmini Maliyet |
|---|---|---|---:|---:|
| **Şimdi (1)** | Yeni `demean + lm + CR2` fonksiyonunun tam açık kuklalı `lm()` ile `< 1e-12` makine hassasiyeti doğrulaması | Yerel Mac | `~10 sn` | `₺0` |
| **Şimdi (2)** | `cloud/modal_benzetim_isci.R` düzeltmesi + **Run 2 Modal Pilot tekrarı** (`180` dal, gerçek `df ~ 11–14`, I. tip hata `~%5`, güç ve `0` NA doğrulaması) | Modal.com | `~11 dk` | `~\$1,55` (ücretsiz krediden) |
| **Run 3** | Kalan **`190` Stan** (`91 × 15-ülke + 99 × 30-ülke`), 4 paralel VM (`c2d-highcpu-56`, `c2d-highcpu-32`, `2 × n2-highcpu-96` = **`280` vCPU = `70` Stan paralel**, LPT dengeli) | GCP `us-central1` | `~2,7 – 3,1 sa` | `~\$29 – \$34` (kalan `~\$67` ücretsiz GCP krediden) |
| **Run 4a–4b** | Ana **`96.000`** dallanma (`48k` 15-ülke + `48k` 30-ülke; `200` Stan × `20` dal × `24` senaryo) | Modal.com | `~2,3 sa` | `~\$26,70` (kalan `~\$40,9` ücretsiz Modal krediden) |
| **8. Adım Sonu** | `scripts/08e_benzetim_raporu.R` + **İkinci Göz İncelemesi** (doğrulama açılışı öncesi zorunlu kural) | Yerel Mac | `~2 dk` | `₺0` |
| **Adım 9–18** | Körlüğün açılması ve tüm gerçek doğrulama analizleri (`D = 200`, `H_A`, `H1`, `H2`, `H3`, çoklu evren, nihai rapor) | Yerel Mac | `~25–40 dk` | `₺0` |

> **Bütçe özeti:** Mevcut ücretsiz krediler (GCP `~₺2.875 / \$67`, Modal `~\$40,9`) kalan tüm bulut koşularını rahatça karşılamaktadır (**cebinden beklenen harcama `₺0`**).

---

## 6. Araştırma Arkadaşı İçin İnceleme Haritası ve Odak Noktaları

### Paket İçindeki Klasörler
- `00-OKU-BENI-NEREDE-KALDIK.md` (bu dosya; kopyası `notlar/37-inceleme-ozeti-adim8-durum.md`)
- `on-kayit/on_kayit.md` — Kilitli ön kayıt (v1.0)
- `output/sapmalar.md` — Kilit sonrası tüm sapmalar (`S-01..S-09`) ve uygulama notları (`U-01..U-04`)
- `rehberler/` — Esas istatistiksel çıkarım ve AMR deney kurgusu rehberleri (PDF)
- `raporlar/` — Adım 0–6 arası derlenmiş PDF raporlar (`rapor00`–`rapor04`) ve `00-atlas-glass-ayni-izolat-havuzu.md`
- `notlar/` — Adım adım karar kayıtları (`00`–`37`)
- `R/`, `scripts/`, `cloud/`, `stan/*.stan` — Tüm kaynak kodlar (Stan modeli, C++ parçacık süzgeci, sentetik veri üreteci, GCP/Modal işçileri)
- `output/` — Keşif betimselleri, hız/denklik testleri, 7. adım `E1` teşhisleri, 7b iyi model sonuçları, 8. adım Run 0–1–2 teşhis/pilot tabloları
- `data/` — Yalnız SHA-256 özetleri, sözlükler ve kamuya açık dış metaveri tabloları (`data/external/turetilmis/`); **0 bayt ham/doğrulama verisi**
- `gorseller/` — İki aşamalı `M = 50` Stan dallanmasını anlatan etkileşimli HTML özetler (`stan_dallanma_infografik.html`, `coklu_stan_karar_panosu.html`)

### İncelemede Görüş Beklenen 5 Teknik Soru
1. **Sapmalar (`S-06`, `S-07`, `S-08`, `S-09`) ve `U-04`:** Ön kayıt bütünlüğü ve raporlama şeffaflığı açısından eklenmesi/sıkılaştırılması gereken bir koşul var mı?
2. **`clubSandwich` + `feols` bulgusu ve Pustejovsky–Tipton (2018) çözümü:** `H1`/`H_A` için küme içi `demean + lm + vcovCR.lm` ve `H2` için `seri_id` `demean` + açık `factor(yil)` + `lm + vcovCR.lm` yaklaşımı (ağırlıklı `w_logit` dahil) hem benzetimde hem 10.–13. adım gerçek analizlerde uygun mu?
3. **Sentetik `COVID = var` iken `H1-z²` etkileşimi:** Run 2 çıktısında (`output/08_benzetim/pilot_ozet/03_pilot_tum_dallar.csv`), `Standart = yok, COVID = var` iken `h1z_est_ort = +0,49` çıktı; sebebi `R/benzetim_veri_uret.R`'de COVID şokunun her gruba kendi `orta_logit = 1 × ss_logit` ölçeğinde eklenmesi ve `E. coli` / `K. pneumoniae` karbapenemlerinin (`kohort_2019`) `ss_logit`'inin (`1,59` ve `1,26`) kontrol gruplarından (`0,22–0,75`) büyük olması. Bu durum ön kayıt Bölüm 11'deki "COVID `H1`'e sızıyor mu?" sorusunun beklenen bir gerçeği mi, yoksa COVID sentetik şok ölçeği (`z²` veya logit cinsinden) tüm gruplarda homojen mi olmalı?
4. **Tekil sabit etkiler (`feols` vs `demean`):** Sentetik test döneminde (`2015–2025`) yalnızca 1 gözlemi olan seriler (tekil `seri_id`) `demean` öncesi elendiğinde örneklem kaybı önemsiz (`~%0,1`), ancak gerçek doğrulama kodunda da aynı kural açıkça tanımlanmalı mı?
5. **`M = 50` ve `D = 50` pilot sonuçları:** Run 2 pilotunda ölçülen `ICC ≤ 0,019` ve `r(t_50, t_200) ≥ 0,998` ile Run 3'e (`190` Stan, `280` vCPU GCP) geçmeye engel bir durum görüyor musunuz?
