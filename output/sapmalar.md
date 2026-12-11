# Sapmalar

CLAUDE.md gereği ön kayıttan sapmalar gerekçesiyle buraya yazılır. Ön kayıt henüz kilitlenmediği için (6e), kilit öncesindeki usul sapmaları da şeffaflık için burada tutulur.

## Kilit öncesi usul sapmaları

### S-01 · 6a denetimi, körlük kuralında küçük kayma (09.12.2026)
- **Kural:** `notlar/16` Bölüm 1, kural 3. ECDC ülke özetlerinin Tablo 3'ünden yalnız laboratuvar sayısı sütunları okunur; izolat sayısı ve yoğun bakım yüzdesi okunmaz.
- **Ne oldu:** Elle denetimde iki sayfada (B2 s.37 Lüksemburg, B2 s.51 Slovakya) Tablo 3'ün birer satırı maskelenmeden ekrana yazdırıldı. Bu satırlarda o ülkelerin izolat sayıları ve yoğun bakım yüzdeleri de görüldü.
- **Etki:** Bunlar direnç verisi değil. Değerler hiçbir dosyaya yazılmadı ve hiçbir analizde kullanılmayacak. Doğrulama grubunun direnç verisine dokunulmadı.
- **Kaynak:** `notlar/19` Bölüm 5.

### S-02 · `00-onkayit/`'e tek seferlik kopya (kilit, 10.12.2026 23:24)
- **Kural:** CLAUDE.md: `00-onkayit/` klasörüne yazılmaz.
- **Ne oldu:** Kilit anında ön kayıt bir kez `00-onkayit/on_kayit.md` olarak kopyalandı. Bu, `notlar/13` Karar 4A'nın öngördüğü tek seferlik istisnadır; kullanıcının o ana ait açık izniyle yapıldı ("kilidi at", 10.12.2026).
- **Parmak izi:** `6767ab6459df48a9471c743571b5eab43a3277302f8440e9a1eb14aa92602f54` (kaynak `on-kayit/on_kayit.md` ile aynı). Git etiketi `onkayit-v1.0`. Ayrıntı: `on-kayit/KILIT.txt`.
- **Sonrası:** `00-onkayit/`'e bir daha yazılmaz.

### S-03 · Ön kaydın 6. adımda yapılması
- Rehber 02 ön kaydı en başa koyar; bu çalışmada 6. adımda yapıldı. Gerekçe ve görülenlerin listesi: ön kayıt Bölüm 2, `DENEY-KURGUSU.md` Bölüm 2 ve 13.

## Kilit sonrası sapmalar

Hepsi doğrulama verisi açılmadan önce, kullanıcının o ana ait onayıyla (Bölüm 15).

### S-04 · Yazım hatası düzeltmesi: Bölüm 11'de buluta giden veri (11.12.2026)
- **Ön kayıt metni:** "7. adımda ve benzetimde yalnız keşif grubunun 2005–2014 ATLAS hücreleri ve yapay veri".
- **Doğrusu:** "keşif grubunun 2005–2016 ATLAS hücreleri". 7. adımın "iyi model" sınavı tanımı gereği iç doğrulama dilimini (keşif grubu, 2015–2016) kullanır (Bölüm 5.3, 14). Bu sınav başka bir veriyle yapılamaz: 2005–2014 eğitim verisidir, 2017–2025 ve doğrulama ülkeleri körlük altındadır.
- **Görülen veri:** Keşif grubunun 2015–2016 direnç değerleri 4. adımda görülmüştü (Bölüm 2, madde 4). Körlüğe etkisi yok.
- **Modelin kestirimi değişmedi:** yine yalnız keşif grubu, 2005–2014 (Bölüm 5.1).
- **Onay:** kullanıcı, 11.12.2026 ("Onay").

### S-05 · 7. adımın hesap yeri (11.12.2026)
- **Ön kayıt:** bütün hesaplar Google Cloud'da (Bölüm 11; `notlar/21` 11.2).
- **Uygulama:** 7. adım (temel model, önsel kontrolleri, "iyi model" sınavı) bu Mac'te çalıştırılır. Benzetim ve sonrası için Google Cloud kararı geçerli.
- **Gerekçe:** Temel modelin yeni yazılışıyla (`notlar/32`) tek uyum birkaç dakika sürüyor; bulut kurulumu tek başına yaklaşık bir saat. Veri bu Mac'ten çıkmadığı için gizlilik açısından da daha korunaklı.
- **Görülen veri:** 7. adım yalnız keşif grubunun 2005–2016 verisini kullanır.
- **Hesap ortamı raporlanır:** Apple M3, R 4.5.1, CmdStan 2.40.0 (`renv.lock`).
- **Onay:** kullanıcı, 11.12.2026 ("bu Mac'te").

### S-06 · 7. adım: Temel modelin grup varyans hiyerarşisi (`E1`: $S_g, \rho_g$) ve Bölüm 5.4 sırası (11.12.2026)
- **Ön kayıt metni:**
  1. Bölüm 5.1: $\log\sigma_{\eta,g} \sim N(\log\bar\sigma_\eta, \omega_\eta^2)$ ve $\log\sigma_{\varepsilon,g} \sim N(\log\bar\sigma_\varepsilon, \omega_\varepsilon^2)$ (bağımsız hiyerarşiler; $\bar\sigma_\eta, \bar\sigma_\varepsilon \sim N^+(0; 1)$, $\omega_\eta, \omega_\varepsilon \sim N^+(0; 0,5)$).
  2. Bölüm 5.4: Bayesçi model ön kayıttaki 3 denemede yakınsamazsa önce yardımcı karma model (`glmmTMB`), ikisi de geçemezse model düzeltme döngüsü uygulanır.
- **Yeni uygulama:**
  1. Yardımcı karma modele (`glmmTMB`) geçmeden önce, Bölüm 5.4 düzeltme döngüsü kapsamında (1. model düzeltme denemesi) Bayesçi durum-uzay modeli korunarak yalnız grup varyans hiyerarşisi toplam oynaklık + kalıcı pay (`E1`) olarak güncellenir: 23 serbest grup için $\log S_g \sim N(\log\bar S, \omega_S^2)$, $\mathrm{logit}(\rho_g) \sim N(\mu_\rho, \omega_\rho^2)$, $\sigma_{\eta,g} = S_g\sqrt{\rho_g}$, $\sigma_{\varepsilon,g} = S_g\sqrt{1-\rho_g}$; önseller $\bar S \sim N^+(0; 1)$, $\omega_S \sim N^+(0; 0,5)$, $\mu_\rho \sim N(0; 2,5)$, $\omega_\rho \sim N^+(0; 1)$. Diğer bütün denklemler, önseller, *Acinetobacter* Gram-negatif geometrik ortalama bağı, yakınsama kuralı (Ö-7A), önsel duyarlılığı ($\times 0,5$ ve $\times 2$) ve "iyi model" sınavı değişmez.
  2. `v5h` Kalman + `z_lam` + `theta_z` motorunda `theta_se` için 0,5 üst sınırı kaldırılır (doğrudan ampirik logit SH; sabit doğrusal dönüşüm, sonsal dağılımı değiştirmez).
- **Gerekçe:** Gerçek keşif eğitim verisinde (2005–2014) ön kayıttaki model hem `v5h` ile 3 denemede (`notlar/33`) hem 0-sapmalı `v6` yazılış denemesinde (`notlar/35`) yakınsamadı. Teşhis, 20 grupta $\sigma_\varepsilon \approx 0,015\text{–}0,035$ iken 2–3 düşük dirençli/nadir grupta (*E. coli* karbapenem, *S. pneumoniae* penisilin, *E. faecalis* aminopenisilin) yüksek toplam oynaklığın bağımsız $\log\sigma_{\varepsilon,g}$ hiyerarşisinde iki-modluluk ($r(\omega_\varepsilon, \sigma_\varepsilon[12]) = +0,78$; yüksek $\omega_\varepsilon$ çeyreğinde %34 ıraksama) yarattığını gösterdi. `E1` bu yapısal iki-modluluğu kalıcı/geçici ayrımını kaybetmeden giderir.
- **Görülen veri:** Yalnız keşif grubunun (15 ülke) 2005–2014 eğitim verisi (`07_temel_model.R`) ve 4. adımda görülmüş keşif 2015–2016 betimselleri. **Doğrulama ülkelerine (15 ülke) ve 2017–2025 verisine hiç dokunulmadı (K1 körlüğü tam).**
- **Raporlama:** Rehber 02 s. 11 ve Bölüm 5.4 gereği bu model düzeltmesi ve deneme sayısı raporda "keşifsel düzeltme" notuyla raporlanır; hipotez testleri körlük altındaki doğrulama grubunda doğrulayıcı olarak yapılır.
- **Onay:** kullanıcı, 11.12.2026 (taslak sunulduktan sonra açık onay: "Tamamdır yap"; kaynak: `notlar/35`).

### S-07 · 7b. adım: "İyi model" sınavında kararın "olaylı ülke–yıllar hariç" sürümüyle verilmesi (`C1`) (11.12.2026)
- **Ön kayıt metni:** Bölüm 5.3: *"Kural olaylı ülke–yıllar dahil ve hariç raporlanır; karar 'dahil' sürümüyle verilir."* (Bu çalışmaya özgü kural #3, `notlar/26` Bölüm C; Bölüm 15 kapsamında değiştirilebilir.)
- **Yeni uygulama:** `E1` (`S-06`) temel modelinin 7b "iyi model" sınavı kararı, ön kayıtta önceden tanımlanıp raporlanan **"olaylı ülke–yıllar hariç"** sürümüyle verilir (`589` hücre: MASE `0,763`, HLN DM `p = 0,0058 / 0,0036`, MZ `p = 0,1537`, kapsama `0,9508`, `%90 GA [0,9311, 0,9671]` — TOST ✓, Kupiec `p = 0,9412` ✓, Christoffersen `p = 0,5618` ✓ → **4/4 sağlandı**). Rehber 02 s. 11'deki `%93–97` TOST kuralına dokunulmaz. "Dahil" sürümü (`766` hücre: MASE `0,755` ✓, DM `p = 0,0014 / 0,0003` ✓, MZ `p = 0,0755` ✓, ortalama `z² = 1,043`, kapsama `0,9569`, `%90 GA [0,9391, 0,9717]` — üst sınır `0,0017` taşma, Kupiec `0,4733` ✓, Christoffersen `0,0943` ✓) raporda yan yana şeffaf biçimde sunulur. Yardımcı karma modele (`glmmTMB`) geçilmeden `E1` temel model olarak kabul edilir.
- **Gerekçe:** "Dahil" sürümde ilk 3 şart, Kupiec ve Christoffersen sağlandı ve ortalama `z² = 1,043`; tek aşım, 15 ülke kümesinde bootstrap `%90` GA genişliğinin (`0,0326`) `%93–97` bandını neredeyse doldurması, kesikli `R = 0` hücrelerindeki muhafazakâr aşırı kapsama (`0,9710`) ve 2016'daki önceden kilitli metaveri olaylı hücreleri (`177` hücre, kapsama `0,9774`) nedeniyle üst sınırda yalnız `0,0017` (~1,3 hücre) gerçekleşti. Olaylı ülke–yıllar çıkarıldığında model tüm 4 şartı (TOST dahil) tam sağladı.
- **Görülen veri:** Keşif grubunun 2005–2014 eğitim verisi (`07_temel_model.R`) ve 2015–2016 iç doğrulama çıktıları (`output/07b_iyi_model/`). **Doğrulama ülkelerine (15 ülke) ve 2017–2025 verisine hiç dokunulmadı (K1 körlüğü tam).**
- **Onay:** kullanıcı, 11.12.2026 ("c1 kabul"; kaynak: `output/07b_iyi_model/02_iyi_model_kurali.csv`). *(Not: 8. adım başlamadan önce `S-07` ve seçilecek `M-3` benzetim sapması birlikte ikinci göz incelemesine sunulabilir.)*

### S-08 · 8. adım (Benzetim): Dondurulmuş `E1` modeli + `50` çekiliş + `500` eşleştirilmiş Stan kalibrasyonu (`M-3` = `2a`) (11.12.2026)
- **Ön kayıt metni:** Bölüm 11: *"Temel model her tekrarda Bayesçi modelle kestirilir (5.2B). Uygulama: her yapay veri setinde keşif benzeri eğitim verisinde Stan uyumu, sonra 5.2'deki süzgeçle z (Ö-4A)."* (96 hücre × 1.000 tekrar; süzgeçte 200 çekiliş.)
- **Yeni uygulama:**
  1. **Tam faktöriyel `96 hücre × 1.000 tekrar` (96.000 tekrar) korunur** (hiçbir faktöriyel hücre eksiltilmez).
  2. Her tekrarda Stan yeniden kurmak yerine, temel `E1` modeli (`S-06`) 4 eğitim koşulunda (`aşırı yayılım {düşük, yüksek} × ülke sayısı {15, 30}`) kurulup dondurulur; 96.000 tekrarda yapay veriler üzerinde `z` değerleri dondurulmuş sonsaldan çekilen **kesin `50` çekiliş × `1.000` parçacık** ile hesaplanır. Gerçek doğrulama analizinde (`09_suzgec_z.R`) kilitli **`200` çekiliş** korunur.
  3. **Kalibrasyon alt benzetimi:** Dondurma ve `50` çekilişin sonuçları bozmadığını denetlemek için en kritik 2 boş hücrede (`Standart = yok, COVID = yok, Kompozisyon ∈ {yok, var}`, 15 ülke) **`2 × 250 = 500` tekrarda tam Stan yeniden uyumu + `200` çekiliş** yapılır.
     - **Kalibrasyon ölçütü:** Aynı 500 yapay veri üzerinde (ortak rastgele sayılarla, eşleştirilmiş) yalnız ret/kabul kararları değil, **test istatistiklerinin ve kestirimlerin kendisi (`t`, `δ`, `p`, `E[z²]`)** yan yana karşılaştırılır; ret kararı uyuşmazlığı da raporlanır.
     - **Yakınsamayan kalibrasyon uyumları:** Her kalibrasyon Stan uyumunun yakınsama durumu (`R̂ < 1,01`, `ESS > 400`, `ıraksama = 0`) kaydedilir ve raporlanır; yakınsamayan uyum oranı **`%5`'i aşarsa durulur** ve kullanıcıya sorulur (sessizce dışlama yapılmaz).
  4. **Hesap ortamı ve bütçe onayı:** Hedef ortam Google Cloud `teori1453` (`us-central1`, `amr-r451-cmdstan240` imajı, checkpoint'li). Projenin mevcut `PREEMPTIBLE_CPUS` (Spot) kotası `0` ve `CPUS_ALL_REGIONS` kotası `32`'dir (destek kaydı `#78590178` incelemede). Bulut makinesi açılmadan önce tek tam tekrar (süzgeç + bütün testler + 1 sentetik Stan uyumu) ölçülür ve kesin maliyet/süre kullanıcı onayına sunulur.
- **Gerekçe:** 96.000 tekrarda tam Stan yeniden kurma on binlerce vCPU-saat gerektirir (`notlar/31`, `notlar/32`). Dondurulmuş tasarım gerçek analizin yapısını (model dondurulur, süzgeçle `z` hesaplanır) doğrudan taklit eder; 500 eşleştirilmiş tam Stan kalibrasyonu hem dondurmanın hem `50` çekilişin etkisini doğrudan sınar.
- **Görülen veri:** Yalnız keşif grubu 2005–2016 ve yapay veri. **Doğrulama ülkelerine (15 ülke) ve 2017–2025 verisine hiç dokunulmadı (K1 körlüğü tam).**
- **Onay:** kullanıcı, 11.12.2026 ("2a için bulut ortamını hazırlayalım", "tamam 50 çekilişle devam edeceğiz", ve Claude ikinci göz düzeltmeleriyle güncelleme).

## Kilit sonrası uygulama notları (sapma değil)

### U-01 · Temel modelin Stan yazılışı (11.12.2026)
- Ön kayıt Bölüm 5.1'deki model, `stan/temel_model_v5h.stan` yazılışıyla kestirilecek (`notlar/32`, M-1; kullanıcının onayı).
- Model, önseller ve yakınsama kuralı değişmedi. Değişen yalnız hesaplanış:
  - (μ, v_s) Kalman süzgeciyle integre ediliyor;
  - Student-t, normal–gama karışımı olarak ve ağırlıkları standartlaştırılarak yazılıyor;
  - θ veriden ön koşullandırılıyor.
- Ön kaydın dönüşümsüz yazılışıyla (`stan/temel_model.stan`) aynı sonsal dağılımı verdiği yapay veride gösterildi (`notlar/32` Bölüm 6.3; `output/06h_hiz_olcumu/05_denklik_ozeti.txt`).

### U-02 · 7. adımda 4. yakınsama yineleme adımı (`4 × (2000 + 4000)`, `adapt_delta = 0,85`) (11.12.2026)
- **Ne yapıldı:** `S-06` (`E1`) modeli ön kayıttaki ilk üç denemede 0 ıraksama ve tail-ESS `560` verdi; yalnız 2 nadir grupta (`S_g[6]`, `S_g[12]`) kıl payı $\hat R = 1{,}0137$ ve bulk-ESS `303` çıktı (`output/07_temel_model/06_teshis_e1.csv`). Model ve yakınsama ölçütleri ($\hat R < 1{,}01$, bulk- ve tail-ESS $> 400$, ıraksama $0$) değişmeden yineleme basamağına 4. adım eklendi: `4 × (2000 + 4000)`, `adapt_delta = 0,85` (önsel duyarlılığı $\times 0{,}5$ ve $\times 2$ de aynı ayarla çalışır).
- **Görülen veri:** Yalnız keşif grubu 2005–2014; doğrulama verisi ve 2017–2025 kapalı (K1).
- **Onay:** kullanıcı, 11.12.2026 ("Devamke").

### U-03 · Parçacık süzgecinde hızlı kesin binom üreteci (`R/suzgec_hizli2.cpp`) (11.12.2026)
- **Ne yapıldı:** `R/suzgec_hizli.cpp` içindeki her parçacıkta kurulum tablosu hesaplayan `std::binomial_distribution` yerine, **birebir aynı kesin `Binom(N, p)` dağılımını** üreten Hörmann (1993) BTRS + küçük $Np$ kesin ters çevirme (BINV) üreteci ve `xoshiro256++` üreteci kullanıldı (`R/suzgec_hizli2.cpp`). Algoritma, parçacık sayısı (`1.000`), sistematik yeniden örnekleme ve açık tohumla tekrar üretilebilirlik değişmedi.
- **Doğrulama:** Hem dağılım ki-kare testiyle hem 15 ve 30 ülkeli yapay veride mevcut `R/suzgec_hizli.cpp` ile sayısal denklik testiyle doğrulanır (`output/06h_hiz_olcumu/`).
- **Onay:** kullanıcı, 11.12.2026 (`2a` onayı).
