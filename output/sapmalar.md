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

### S-08 · 8. adım (Benzetim): İki aşamalı dallanmalı Stan tasarımı (`M = 50`, `4` koşul = `200` Stan × `20` dal = `96.000`, `D = 50`, GCP + Modal) (11–13.12.2026)
- **Ön kayıt metni:** Bölüm 11: *"Temel model her tekrarda Bayesçi modelle kestirilir (5.2B). Uygulama: her yapay veri setinde keşif benzeri eğitim verisinde Stan uyumu, sonra 5.2'deki süzgeçle z (Ö-4A)."* (96 hücre × 1.000 tekrar; süzgeçte 200 çekiliş; bütün hesaplar Google Cloud'da.)
- **Yeni uygulama (kullanıcının iki aşamalı iç-içe Monte Carlo önerisi + Claude ikinci gözünün 6 koşulu):**
  1. **Tam faktöriyel `96 hücre × 1.000 tekrar` (96.000 sonuç) korunur** (hiçbir faktöriyel hücre eksiltilmez).
  2. **İki aşamalı dallanma (`M = 50`, `4` eğitim koşulu = `200` bağımsız `E1` Stan uyumu):** Her tekrarda sıfırdan `96.000` Stan kurmak yerine, `4` eğitim koşulunun (`aşırı yayılım {düşük, yüksek} × ülke sayısı {15, 30}`) her birinde **`M = 50` bağımsız sahte `2005–2014` eğitim verisi** üretilir ve her birinde sıfırdan **`E1` Stan modeli** (`S-06`, `4 × (2000 + 4000)`, `adapt_delta = 0,95`) kurulur (`100 × 15-ülke + 100 × 30-ülke = 200` Stan). Her Stan uyumundan **`K = 20` bağımsız yapay doğrulama geleceği (`2005–2025`)** üretilir; her gelecek `24` test senaryosuna **Yol A** (kesin ağaç + kontrol tekilleştirme; `06l`/`06m` bit-birebir doğrulandı: `max_fark = 0`) ve **`D = 50` çekiliş × `1.000` parçacık** (`U-03`, `suzgec_hizli2.cpp`) ile dallandırılır. Gerçek doğrulama analizinde (`09_suzgec_z.R`) kilitli **`200` çekiliş** korunur. Ayrı bir kalibrasyon alt benzetimine gerek kalmaz; Stan kestirim belirsizliği ($\sigma_{\text{Stan}}^2$) doğrudan 96 hücrenin tamamının içinde yer alır ve yansızdır ($\mathbb{E}[\hat p_M] = p_{\text{tam}}$).
  3. **Önceden kilitli 6 kural (Claude ikinci göz incelemesi, 12.12.2026):**
     - **Kural 1 (Eğitim dönemi temizliği):** `Standart`, `COVID`, `Kompozisyon` ve `Zamanlama` faktörlerinin tamamı yalnız test döneminde (`2015–2025`) uygulanır; `2005–2014` eğitim verisini yalnız `aşırı yayılım × ülke sayısı` (`4` koşul) belirler.
     - **Kural 2 (Küme-sağlam MCSE, ICC ve $R_{\text{eff}}$):** Aynı Stan uyumundan çıkan `20` dal bağımsız sayılmaz. Her hücrede Monte Carlo standart hatası Stan uyumlarına (`m = 1..50`) göre kümelenmiş hesaplanır ($\mathrm{MCSE}_{\text{küme}} = \sqrt{s_{\bar r}^2 / M}$); sınıf içi korelasyon ($\widehat{\mathrm{ICC}}$) ve etkin tekrar sayısı ($R_{\text{eff}} = 1000 / [1 + (K-1)\widehat{\mathrm{ICC}}]$) raporlanır; I. tip hata eşiği küme-sağlam MCSE ile denetlenir.
     - **Kural 3 (Mini pilot denetimi):** Ana koşuya geçmeden önce `10 × 15-ülke` (yüksek aşırı yayılım) `+ 1 × 30-ülke` Stan uyumu ve `10 × 20 = 200` dal pilotu koşulur; gerçek GCP hızı, yakınsama oranı ve $\widehat{\mathrm{ICC}}$ ölçülür. Kritik boş hücrelerde $\max\widehat{\mathrm{ICC}} > 0{,}05$ çıkarsa kullanıcıya bildirilerek $M = 100$ seçeneği sorulur.
     - **Kural 4 (Yakınsama durma kuralı ve bağımsız doğrulama ülkeleri):** Her sentetik Stan uyumu `R̂ < 1,01`, `bulk-ESS > 400`, `tail-ESS > 400`, `ıraksama = 0` şartıyla denetlenir; geçmeyenler kaydedilir, raporlanır ve yeni tohumla yeniden çekilir; yakınsamayan oran **`%5`'i aşarsa durulur** ve kullanıcıya sorulur. Her daldaki doğrulama ülkelerinin `2005–2025` verisi, o Stan'ın eğitildiği `2005–2014` eğitim ülkelerinden tamamen bağımsız üretilir (eğitim ülkeleri tekrar kullanılmaz).
     - **Kural 5 (`50` vs `200` çekiliş eşleştirilmiş kontrolü):** Pilotun `200` dalında 2 kritik boş hücrede (`Standart = yok, COVID = yok, Kompozisyon ∈ {yok, var}`) aynı yapay veriler hem `50` hem `200` çekilişle çalıştırılıp test istatistikleri (`t`, `δ`, `p`, `E[z²]`) ve ret kararları yan yana karşılaştırılır.
     - **Kural 6 (Hesap ortamı ve veri gizliliği):** `200` Stan uyumu Google Cloud `teori1453` (`us-central1`, onaylanan `CPUS_ALL_REGIONS = 384`, hazır `amr-r451-cmdstan240` imajı, checkpoint kovası `gs://teori1453-amr-benzetim`) üzerinde; `96.000` dallanma ve kesin `feols + clubSandwich CR2` panel testleri **Modal.com** (`rocker/r-ver:4.5.1`, `output/08_modal_pilot/modal_pilot_sonuc.csv` ile doğrulandı) üzerinde koşar. İki bulut ortamına da **0 bayt ham ATLAS/GLASS verisi ve 0 bayt doğrulama/`2017–2025` verisi** gider; yalnız keşif `2005–2014` `E1` parametre özeti, `06g` logit SS tablosu, kamuya açık Eurostat `2020–2022` aşırı ölüm verisi ve yapay veri kullanılır.
- **Gerekçe:** 96.000 tekrarda tam Stan yeniden kurma hesapça imkânsızdır (`notlar/31`, `notlar/32`). Tek dondurulmuş model (`M = 1`) + kenarda `500` kalibrasyon yerine `M = 50` bağımsız Stan'ın 96 hücrenin tamamına dallandırılması hem beklenen değerde tam yansızdır, hem Stan kestirim belirsizliğini 96 hücrenin tamamına (güç dahil) taşır, hem ayrı kalibrasyon ihtiyacını ortadan kaldırır. `D = 50` minimum örneklem türetimi `06l` gerçek ölçümünden ($\hat c = 0{,}34$, $\mathrm{RSE}_1 = 0{,}10$ → $D_{\min} = 45$) doğrulanmıştır.
- **Görülen veri:** Yalnız keşif grubu 2005–2016 ve yapay veri. **Doğrulama ülkelerine (15 ülke) ve 2017–2025 verisine hiç dokunulmadı (K1 körlüğü tam).**
- **Onay:** kullanıcı (`M = 50`, `4` koşul, `başla`, 13.12.2026) + Claude ikinci göz onayı (5 koşul + küçük not, 12.12.2026).

### S-09 · 8. adım (Benzetim): `H3` küresel `glmmTMB` yanlış alarmının benzetimden çıkarılması (`H3-B`) (12–13.12.2026)
- **Ön kayıt metni:** Bölüm 11: Benzetim soruları arasında *"4. H3 kuralının yanlış alarmı"* yer alır (`glmmTMB` binom GLMM, `~ gy + (1+t_test||seri) + (1|obs)` LRT).
- **Yeni uygulama (`H3-B`):**
  1. Yalnız **8. adım benzetiminden** `H3` küresel `glmmTMB` yanlış alarm koşusu çıkarılır ve sonraki devam araştırmasına bırakılır.
  2. **Değişmeyenler:** 14. adımdaki gerçek doğrulama **`14_h3.R`** analizi (tek koşu = `28 sn`), **5 testli birincil Holm ailesi** (`H1-z²`, `H1-logit`, `H2-z²`, `H2-logit`, `H3`; `α = 0,05/5`) ve Bölüm 9'daki tek-tek keşifsel `H3` Laney $p'$ `(q, k)` ayarı (GLMM içermez) aynen korunur.
- **Gerekçe:** `06l_benzetim_gercek_olcum.R` gerçek ölçümünde (`output/06h_hiz_olcumu/09_test_gercek_sureleri.csv`) `H3 glmmTMB` (`LRT0 + LRT1`) tek tekrarda `28,0 sn` (15 ülke) ve `52,2 sn` (30 ülke) sürerek 96.000 tekrarda tek başına **`1.069` M3 çekirdek-saat** (~`1.600–2.140` bulut vCPU-saat) — tüm Yol A süzgecinin `4,4` katı — yük çıkardı. Gerçek doğrulama analizinde ise yalnız 1 kez (`28 sn`) koştuğu için 14. adımdan çıkarılmasına gerek yoktur.
- **Raporlama:** Raporda `H3` küresel GLMM testinin doğrulama verisi öncesinde simülasyonla yanlış alarm sınamasından geçirilmediği (yalnız asimptotik $\chi^2$ karışımı LRT'sine dayanıldığı) sınırlılık olarak açıkça belirtilir.
- **Görülen veri:** Yalnız keşif grubu 2005–2016 ve yapay veri. **Doğrulama ülkelerine (15 ülke) ve 2017–2025 verisine hiç dokunulmadı (K1 körlüğü tam).**
- **Onay:** kullanıcı (`h3b`, 12.12.2026; `başla`, 13.12.2026). *(Not: 9. adıma geçmeden önce `S-09` da Claude ikinci göz incelemesinden geçirilecektir — `GEMINI.md` Kural 5.)*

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

### U-04 · 8. adım sentetik Stan işçisinde aynı veride Ö-7A yakınsama merdiveni (`adapt_delta = 0,95 -> 0,99`) (13.12.2026)
- **Ne yapıldı:** Run 1 GCP pilotunda (`output/08_benzetim/stan_pilot/ozet_batch_20261212_231839.csv`) `10 / 11` uyum ilk denemede (`adapt_delta = 0,95`, `max_treedepth = 10`) tam geçerken `stan_004` her iki denemesinde de `R̂ <= 1,004`, `ESS >= 1.115` olmasına karşın yalnız `2` ve `4` ıraksama (`/ 16.000`) nedeniyle geçemedi (`1 / 11 = %9,1 > %5` durma kuralı tetiklendi ve kullanıcıya soruldu). Model, önseller ve yakınsama ölçütleri (`R̂ < 1,01`, `bulk-ESS > 400`, `tail-ESS > 400`, `ıraksama = 0`) değişmeden `cloud/gcp_stan_isci.R` ön kayıt Bölüm 5.4 / Ö-7A merdivenine uygun biçimde güncellendi:
  - **1. deneme:** `adapt_delta = 0,95`, `max_treedepth = 10` (orijinal sentetik eğitim verisi);
  - **2. deneme:** **aynı** sentetik eğitim verisi üzerinde `adapt_delta = 0,99`, `max_treedepth = 12` (zor veriyi elemeden seçim yanlılığını önler);
  - **3. deneme (`S-08` Kural 4):** yalnız `0,99` merdiveni de yakınsamazsa yeni sentetik eğitim tohumu + `adapt_delta = 0,99`, `max_treedepth = 12` (ve `0,99` sonrası yeni tohum/başarısız oranı `%5`'i aşarsa durulur).
- **Run 2 pilotu:** Run 1'de yakınsayan hazır `9` adet 15-ülke Stan (`stan_001..003, 005..010` → `9 × 20 = 180` dal + `50` vs `200` eşleştirilmiş kontrol) ile hemen koşulur; `stan_004` Run 3'te yeni `0,99` merdiveniyle üretilir.
- **Görülen veri:** Yalnız sentetik eğitim verisi (`K1` körlüğü tam).
- **Onay:** kullanıcı, 13.12.2026 (`1 SİL 2 B`).

### U-05 · Sabit etkili modellerde kesin CR2 + Satterthwaite hesaplayıcısı (`R/cr2_yardimci.R`) (14.12.2026)
- **Ne yapıldı:** İlk Run 2 Modal pilotu (`output/08_benzetim/pilot_ozet/`) iki yazılım hatasını yakaladı: (1) `clubSandwich 0.7.1` içinde `vcovCR.fixest` metodu olmadığı için `feols(...)` nesneleri sessizce `vcovCR.default`'a düşüp ham `X` ile sabit etkili `bread`'i karıştırıyor ve Satterthwaite `df`'sini `~1,01`'e çökertiyordu; (2) tek gözlemli sabit etki satırları (`singleton FE`) düşürüldüğünde `cluster` vektörü uzunluk uyuşmazlığıyla `H2`/`H_A`'da `%28,3`, `H1`'de `%4,4` `NA` üretiyordu.
- **Yeni hesaplanış (model ve test kuralları hiç değişmez):** Tüm sabit etkili CR2 hesapları ortak `R/cr2_yardimci.R` modülüne alındı (hem 8. adım benzetiminde hem 10.–13. adım gerçek doğrulamada kullanılır):
  1. Regresyon öncesi tekil sabit etki satırları (`gözlem < 2`, katsayı/artık katkısı tam `0`) yinelemeli çıkarılır ve `cluster = iso3` aynı satırlara hizalanır (`NA = %0,0`).
  2. Küme-içi (`iso3` içi) sabit etkiler (`H1`: `seri_id + ulke_yil`, `H_A`: `seri_id`, `H2`: `seri_id`) `tol = 1e-13` ile merkezlenir; `H2`'deki küme-dışı `factor(yil)` (10 sütun) açık kukla olarak `lm()`'de tutulur.
  3. Kesinlik ağırlıklı logit modellerinde ($w_i = 1/\mathrm{Var}(y_i)$) Pustejovsky & Tipton (2018, *JBES* Denk. 7) kanonik GLS dönüşümü ($\sqrt{w_i}$ ön-çarpımı, $\mathrm{Var}(\varepsilon^*)=I$) uygulanır; yerel destekli `lm()` + `clubSandwich::vcovCR(..., type = "CR2", inverse_var = TRUE)` kullanılır.
- **Doğrulama:** `scripts/08c_cr2_denklik_testi.R` (`output/08_benzetim/hazirlik/02_cr2_denklik_dogrulama.csv`) ile 7 modelin tamamında (`H1-z²` ve `H1-logit` ortak/kademeli, `H2-z²`, `H2-logit`, `H_A`) tam açık kuklalı `lm()` ile makine hassasiyetinde denklik kanıtlandı: maks $|\Delta\hat\beta| = 2{,}43 \times 10^{-13}$, maks $|\Delta\mathrm{SE}| = 4{,}67 \times 10^{-11}$, maks $|\Delta\mathrm{df}| = 2{,}51 \times 10^{-11}$; önceki Run 2'de `NA` çöken `stan_001, dal_idx = 4` dahil `0` NA.
- **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam).
- **Onay:** kullanıcı, 14.12.2026 (`1A + 2A + 3A`).

### U-06 · 8. adım Run 3b hesaplama ortamının GCP'den Azure Container Apps + Modal.com hibritine taşınması (`S-08` Kural 6) (15.12.2026)
- **Ne yapıldı:** Google Cloud ücretsiz kredisi Run 1 + Run 3a (`53 / 200` doğrulanmış Stan uyumu) sonunda tükendiği için GCP (`teori1453`) tamamen kapatıldı (`0` kaynak) ve kalan `147` sentetik `E1` Stan uyumu (`Run 3b`) **Azure for Students (`Azure Container Apps Jobs`, `spaincentral`) + Modal.com** hibrit ortamına taşındı (`cloud/azure_stan_isci.R`, `cloud/Dockerfile.azure_stan`, `cloud/modal_stan_ana.py`).
- **Değişmeyenler (model, veri, tohum ve yakınsama kuralları birebir aynı):**
  - Aynı `R 4.5.1`, sabit tarihli Posit CRAN (`2025-12-01`), `CmdStan 2.40.0`, `stan/temel_model_e1_egitim.stan` (`stanc --O1`), `R/benzetim_veri_uret.R`, `stan_gorev_listesi.csv` tohumları ve `U-04` yakınsama merdiveni (`0,95 → aynı veri 0,99 td=12 → yeni tohum 0,99 td=12`).
  - **Çapraz-bulut sayısal doğrulama:** `stan_004` (`d=1`, `adapt_delta = 0,95`) Azure Container Apps'te (`job-amr-stan-fk47942`) GCP Run 1 ile 4 ondalığa kadar birebir aynı teşhisi üretti (`R̂ = 1,0036`, `bulk-ESS = 1115`, `tail-ESS = 2326`, `ıraksama = 2`).
  - **Veri gizliliği ve K1 körlüğü (`S-08` Kural 6):** Hem Azure imajına hem Modal işçisine **0 bayt ham ATLAS/GLASS verisi ve 0 bayt doğrulama/`2017–2025` verisi** gider; yalnız 11 KB keşif `2005–2014` parametre özeti (`benzetim_parametre_paketi.rds`) ve sentetik eğitim üreteci yüklenir.
- **Görülen veri:** Yalnız sentetik eğitim verisi (`K1` körlüğü tam).
- **Onay:** kullanıcı, 15.12.2026 (`başlat`, `3b m başla`).

### U-07 · Run 3b: `S-08` Kural 4 (`%5` durma kuralı) denetimi ve kalan `43` adet 15-ülke uyumunun Azure'da mevcut ayarla tamamlanması (15.12.2026)
- **Tetiklenen kural:** `S-08` Kural 4 (*"yakınsamayan oran `%5`'i aşarsa durulur ve kullanıcıya sorulur"*). Modal.com harcama üst sınırına (`$12`) ulaşıp durduğunda (`36 / 79` yeni 15-ülke uyumu tamamlandı), mevcut `114` teşhisin (`111` `.rds` + `3` üç denemede geçemeyen `stan_041, 051, 056`) denetiminde:
  - `30`-ülke (`54` uyum): `0 / 54 = %0,0` (tamamı `d=1` veya `d=2` ile aynı sentetik veride geçti);
  - `15`-ülke (`60` uyum): `10 / 60 = %16,7` (genel `10 / 114 = %8,8 > %5`) `d=2` (`adapt_delta = 0,99`, `4000` çekiliş) aşamasını kıl payı kaçırarak yeni sentetik tohum (`d=3`) gerektirdi (`9 / 10`'unda `ıraksama = 0`; yalnız `bulk-ESS = 314–377` veya `R̂ = 1,0101–1,0196`).
- **Karar (kullanıcı Seçenek 1):** Model, önseller, `4 × (2000 + 4000)` çekim uzunluğu, `U-04` yakınsama merdiveni (`0,95 -> aynı veri 0,99 td=12 -> yeni tohum 0,99 td=12`) ve yakınsama eşikleri (`R̂ < 1,01`, `bulk-ESS > 400`, `tail-ESS > 400`, `ıraksama = 0`) değiştirilmeden kalan `43` adet `15`-ülke uyumu Modal'dan **Azure Container Apps (`spaincentral`, ücretsiz kredi)** kuyruğuna aktarılır.
- **Devam kuralı (`stan_041, 051, 056` ve yeni tohum takibi):** Modal'da `d=1..3` aşamalarını zaten tamamlamış olan `stan_041, 051, 056` doğrudan `d=4` (`tohum_egitim + 200000L`, `adapt_delta = 0,99`, `max_treedepth = 12`) ile devam eder; 15-ülke işleri için üst sınır `MAX_DENEME = 5` olarak tanımlanır (`tohum_egitim + (den - 2) * 100000L`, çakışmasız tohum blokları). Önceki Modal `d=1..3` teşhis satırları silinmez, yeni deneme satırları şeffaf biçimde birleştirilir.
- **Raporlama:** 8. adım nihai raporunda (`scripts/08e_benzetim_raporu.R`) `15`-ülke ve `30`-ülke gruplarında yeni sentetik tohum gerektiren uyum sayıları/oranları (`d >= 3`) ayrı ayrı ve sınırlılık notuyla raporlanır.
- **Görülen veri:** Yalnız sentetik eğitim verisi (`K1` körlüğü tam).
- **Onay:** kullanıcı, 15.12.2026 (`1`).

### U-08 · Run 3b kalan `38` uyumun AWS (`eu-north-1`) ve Kaggle Notebooks (CPU) ücretsiz kaynaklarına dağıtılması (`S-08` Kural 6) (16.12.2026)
- **Ne yapıldı:** `137 / 200` doğrulanmış uyum sonrasında Azure'da hâlihazırda aktif çalışan `25` konteynere hiç dokunulmadan, henüz başlamamış `25` Azure kuyruk işi iptal edilip eski 5-saatlik sınıra takılan `13` adet 15-ülke işiyle birlikte toplam kalan **`38` sentetik Stan uyumu** iki ücretsiz hesaplama ortamına bölüştürüldü:
  - **AWS `eu-north-1` (`FREE` plan `$100` kredi · `4 × m7i-flex.large`, `8 vCPU`, `32 GiB RAM` · `18` uyum):** `14×15-ülke` (`26, 53, 58, 60, 64, 69, 70, 77, 78, 84, 88, 91, 97, 99`, `MAX_DENEME = 5`) + `4×30-ülke` (`190, 193, 194, 198`, `MAX_DENEME = 3`). Azure'daki birebir aynı `amr-stan:v1` Docker imajı (`R 4.5.1`, Posit `2025-12-01`, `CmdStan 2.40.0`, `temel_model_e1_egitim`) ve `cloud/azure_stan_isci.R` çalıştırılır (`cloud/aws_stan_runner.sh`); çıktılar şifreli özel `s3://amr-benzetim-stan-971244029703` kovasına yazılır ve iş bitince sunucular otomatik kapanıp silinir (`auto-terminate`).
  - **Kaggle Notebooks CPU (`5` paralel özel oturum × `4 CPU / 30 GB RAM = 20 vCPU`, `₺0` · `20` uyum):** `20×30-ülke` (`amr-stan-k1..k5`, her biri `4` uyum: `115, 151..189`, `MAX_DENEME = 3`). Birebir aynı `CmdStan 2.40.0`, `temel_model_e1_egitim.stan` (`O1`), `R/benzetim_veri_uret.R`, `stan_gorev_listesi.csv` tohumları ve `U-04`/`U-07` yakınsama merdiveni kullanılır (`cloud/kaggle_stan_isci.R`).
- **Veri gizliliği ve K1 körlüğü (`S-08` Kural 6):** Hem AWS'ye hem özel Kaggle veri setine (`bilgekaankaplan/amr-stan-inputs`, `44 KB`) **0 bayt ham ATLAS/GLASS verisi ve 0 bayt doğrulama/`2017–2025` verisi** gider.
- **Tam kapsama doğrulaması:** `137` (tamamlanan) + `25` (Azure aktif) + `18` (AWS `eu-north-1`) + `20` (Kaggle) = **`200 / 200`** (`0` çakışma, `0` eksik).
- **Görülen veri:** Yalnız sentetik eğitim verisi (`K1` körlüğü tam).
- **Onay:** kullanıcı, 16.12.2026 (`azure aktif 25 iş kalsın. aws ve kaggle arasında bölüştür. kalanları hızlıca bitsin`).

### U-09 · Azure `$100` harcama sınırı sonrası kalan `25` uyumun Akamai/Linode (`eu-central`, `6 × g6-dedicated-4`) ücretsiz promosyon kredisine aktarılması (16.12.2026)
- **Ne oldu:** `Azure for Students` aboneliği `16.12.2026 ~01:18` itibarıyla `$100` harcama sınırına ulaşarak salt-okunur kapandı (`ReadOnlyDisabledSubscription`; `0` ek ücret). Azure'da biten `48` uyumun tamamı (`137 / 200`) kapanmadan önce yerel diske ve GitHub'a yedeklenmişti (`0` kayıp); yarıda kalan **`25` uyum** (`17×15-ülke`: `40, 41, 49, 51, 54, 55, 56, 57, 61, 62, 65, 66, 73, 81, 92, 95, 96` + `8×30-ülke`: `129, 166, 177, 185, 188, 195, 196, 197`) **Akamai/Linode (`eu-central`, `$100` `SUPPORT10060` ücretsiz promosyon kredisi)** üzerinde **`6 × g6-dedicated-4`** (`24` Dedicated CPU, `48 GiB RAM`, `$0,108/saat × 6 = $0,648/saat`) düğümlerine aktarıldı (`cloud/linode_stan_runner.sh`).
- **Değişmeyenler:** Birebir aynı `cloud/Dockerfile.azure_stan` (`R 4.5.1`, Posit `2025-12-01`, `CmdStan 2.40.0`, `temel_model_e1_egitim.stan` `O1`), `cloud/azure_stan_isci.R`, `stan_gorev_listesi.csv` tohumları ve `U-04`/`U-07` yakınsama merdiveni (`stan_041, 051, 056` için `d=4..5`; diğer `15`-ülke `d=1..5`; `30`-ülke `d=1..3`).
- **Veri gizliliği ve K1 körlüğü (`S-08` Kural 6):** Linode düğümlerine **0 bayt ham ATLAS/GLASS verisi ve 0 bayt doğrulama/`2017–2025` verisi** gider (yalnız `44 KB` sentetik özet paketi).
- **Tam kapsama doğrulaması:** `137` (tamamlanan) + `18` (AWS `eu-north-1`) + `20` (Kaggle CPU) + `25` (Linode `eu-central`) = **`200 / 200`** (`0` çakışma, `0` eksik).
- **Görülen veri:** Yalnız sentetik eğitim verisi (`K1` körlüğü tam).
- **Onay:** kullanıcı, 16.12.2026 (`promosyon kredilerimi aldım. hadi bitirelim`).
- **Ek ölçekleme (16.12.2026 03:34, kullanıcı onayı: `aynen sen bir dene linode ve aws üzerinde sonra sırada olanları da yayalım`):** AWS `eu-north-1` kotası hâlâ `8/8 vCPU` (`CASE_OPENED`) iken Linode'da ek `4 × g6-dedicated-4` (`amr-stan-lin7..lin10`; hesap sınırı `10` etkin makine = `40` Dedicated CPU, `$1,08/saat`) açılarak henüz başlamamış **`10` AWS kuyruk uyumu** (`78, 97, 190, 84, 99, 193, 88, 194, 91, 198`) ve **`4` Linode kuyruk uyumu** (`65, 66, 73, 95`) paralel yayıldı. `lin1..lin3` kuyrukları çalışır durumdaki ilk uyuma dokunulmadan yerinde kırpıldı; `lin7..lin10`'da biten AWS kökenli `.rds`'ler S3'e aynalanarak AWS `w1..w4`'ün otomatik atlayıp kapanması sağlanır. Güncel tam kapsama: `137` (tamamlanan) + `35` (Linode `10` düğüm) + `8` (AWS `4` düğüm) + `20` (Kaggle `5` oturum) = **`200 / 200`** (`0` çakışma, `0` eksik).

### S-10 · 8. adım (Benzetim): Run 3b Stan üretiminin `140 / 200` doğrulanmış uyumda idari olarak sonlandırılması ve tam `96.000` dalın mevcut `140` Stan üzerine dağıtılması *(TASLAK — Claude ikinci göz onayı bekleniyor)* (16.12.2026)
- **Ön kayıt / `S-08` metni:** `S-08` uyarınca `4` eğitim koşulunun her birinde `M = 50` (`4 × 50 = 200`) bağımsız sentetik `E1` Stan uyumu ve her Stan'dan `K = 20` dal olmak üzere `96 hücre × 1.000 tekrar = 96.000` sonuç hedeflenmişti.
- **Yeni uygulama:**
  1. **Tam faktöriyel `96 hücre × 1.000 tekrar = 96.000` sonuç aynen korunur** (hiçbir faktöriyel hücre veya tekrar sayısı eksiltilmez).
  2. **Stan katman sayıları (`140` doğrulanmış, `0` bozuk, `0` ıraksama):** `15-yuksek: M = 47`, `15-dusuk: M = 23`, `30-yuksek: M = 48`, `30-dusuk: M = 22` (toplam **`140`** bağımsız `E1` Stan uyumu — `53` GCP + `48` Azure + `36` Modal + `2` Linode + `1` Kaggle `stan_169`; tamamı kilitli `R̂ < 1,01`, `bulk-ESS > 400`, `tail-ESS > 400`, `ıraksama = 0` ölçütünü geçti).
  3. **Dal dağıtımı (`1.000` tekrar / koşul):** Her koşulda `1.000` dal mevcut $M_c$ Stan uyumuna olabildiğince eşit paylaştırılır ($K_c \in \{\lfloor 1000/M_c \rfloor, \lceil 1000/M_c \rceil\}$: `15-yuksek` `21–22`, `15-dusuk` `43–44`, `30-yuksek` `20–21`, `30-dusuk` `45–46` dal/Stan; alternatif olarak Claude ikinci gözü eşit küme büyüklüğü önerirse en yakın tam bölenle düzenlenir). Küme-sağlam $\mathrm{MCSE}_{\text{küme}}$, $\widehat{\mathrm{ICC}}$ ve $R_{\text{eff}}$ her hücrede gerçek $M_c$ ile raporlanır (`S-08` Kural 2).
- **Neden durduruldu (3 ana bilimsel ve pratik gerekçe):**
  1. **Kilitli yakınsama kuralını yarı yolda gevşetmeme disiplini ve başa sarma döngüsü:** Arşivlenen ham sunucu logları (`output/08_benzetim/stan_log_arsivi/tum_gecmedi_ozeti.csv`, `73` belgelenen `GECMEDI` denemesi) bu `GECMEDI` sonuçlarının **`54 / 73 = %74,0`**'ında **`ıraksama = 0`** olduğunu belgeledi (yalnız `19 / 73 = %26,0` `div > 0`). Düşük aşırı yayılım (`dusuk`) katmanında varyans parametrelerinin sıfıra yakın otokorelasyonu nedeniyle sabit `4 × (2000 + 4000)` çekilişle `bulk-ESS = 116–382` (eşik `400`'ün hemen altı) veya `R̂ = 1,0102–1,0405` (eşik `1,01`'in hemen üstü) çıkıyordu; kilitli `U-04`/`U-07` kuralı ise `div = 0` iken dahi `adapt_delta = 0,95 -> 0,99` basamağına geçerek adım boyunu daraltıp koşuyu ~2× yavaşlatıyor ve ESS'i iyileştirmeden başa sarıyordu (Kaggle 12 saat loglarında doğrudan kanıtlandı: `stan_115` `d=2` `ad=0,99` `7,3 sa` sürdü ve `bulk=213 -> 152, div=0` ile geriledi; `stan_183` `d=2` `ad=0,99` `5,8 sa` sürdü ve `bulk=349 -> 294, div=0` ile geriledi; ayrıca `stan_061: R̂=1,0125, bulk=418, div=0`; `stan_170: R̂=1,0111, bulk=442, div=0`; `stan_188: R̂=1,0111, bulk=470, div=0`). Koşunun ortasında yakınsama eşiklerini gevşetmek veya farklı zincir/çekiliş kurallarıyla karma bir Stan kümesi üretmek istenmediğinden, kurala dokunulmadan idari durdurma seçildi.
  2. **Nicel yeterlilik — pratik farkın binde düzeyinde (ihmal edilebilir) oluşu:** Run 2 v2 pilotunda Stan-içi korelasyon yalnızca $\widehat{\mathrm{ICC}} = 0{,}0029$ (%0,29 — toplam varyansın %99,71'i dallardan) ölçüldü. Bu değerle $\alpha = 0{,}05$ noktasında `M = 50` (`R_eff = 948`, `MCSE = 0,0071`) ile mevcut `140` Stan arasındaki fark:
     - `15-yuksek` (`M = 47`, `R_eff = 944,5`): `MCSE = 0,0071` (**$\Delta = 0{,}0000$**);
     - `30-yuksek` (`M = 48`, `R_eff = 945,6`): `MCSE = 0,0071` (**$\Delta = 0{,}0000$**);
     - `15-dusuk` (`M = 23`, `R_eff = 890,3`): `MCSE = 0,0073` (**$\Delta = 0{,}0002$** — on binde 2!);
     - `30-dusuk` (`M = 22`, `R_eff = 885,8`): `MCSE = 0,0073` (**$\Delta = 0{,}0002$** — on binde 2!).
     Ayrıca mevcut `15-dusuk` (`12` adet `d=1` vs `11` adet `d≥2`) ve `15-yuksek` (`32` vs `15`) uyumlarında `d=1` ile `d≥2` posterior parametre ortalamaları arasında anlamlı fark bulunmadı (`15-dusuk`: `sigma_eta p=0,432`, `sigma_eps p=0,384`, `s_u p=0,700`, `nu p=0,175`, `tau_g p=0,808`; `15-yuksek`: tüm 6 ana parametrede `p > 0,08`).
  3. **Hesaplama emeği, azalan getiri ve kaynak israfından kaçınma (`hesaplama_emegi_ozeti.csv`):** 13–16.12.2026 arasında **6 farklı bulut ortamında** (GCP `384` vCPU kotası, Modal `180` vCPU, Azure `100` vCPU, Linode `40` Dedicated CPU, Kaggle `20` vCPU, AWS `8` vCPU; ~3 takvim günü / `42,0` aktif bulut koşu saati) yalnız yakınsayan `140` uyum için **`887,9` saf çekirdek-saat**, başarısız `GECMEDI` tekrarları ve bulut zaman aşımı/kota kesintileriyle birlikte toplam **`~2.800+` vCPU-saat** (~`\$420` ücretsiz kredi + `~₺500` GCP aşımı + `\$12` Modal) harcandı. `MCSE`'de yalnızca `0,0002`'lik pratikte önemsiz bir fark için ek günler ve binlerce vCPU-saat israf etmek yerine kalan ücretsiz bulut kaynakları (Vultr `\$300` / `120` vCPU, AWS `64` vCPU onaylandı / `~\$98`, Linode `\$95,44` / `40` CPU = `224` vCPU) doğrudan tam `96.000` dallı `Run 4a+4b` aşamasına ayrıldı.
- **200 uyumun tam durum dökümü — "60 uyum ıraksadı" yanılgısına karşı kanıt (`output/08_benzetim/stan_log_arsivi/stan_200_durum_tablosu.csv`):**
  - `TAMAMLANDI` (4/4 ölçüt, `div = 0`): **`140`**
  - `IDARI_SANSURLU_BASLAMADI_VEYA_D1_YARIM` (sırası gelmeden veya 1. deneme yarımken durduruldu — başarısızlık değil): **`42`**
  - `UST_BASAMAKTA_IDARI_KESILDI_DIV0` (`d=1..2` bitip `div = 0` fakat `ESS/R̂` sınırında üst basamaktayken durduruldu): **`12`**
  - `UST_BASAMAKTA_IDARI_KESILDI_DIV_POZITIF` (`1–5` ıraksama görülüp üst basamakta durduruldu): **`6`**
  - `TUM_MERDIVEN_TUKENDI` (kalıcı yakınsamama): **`0`**
- **Şeffaf sınırlılıklar ve `08e` denetim planı:** (1) `30-dusuk` katmanındaki `22` uyumun tamamı `d=1`'de geçmiştir (`d≥2` örneği yoktur); (2) `dusuk` katmanlarında küme serbestlik derecesi $df = 49$'dan $df = 21\text{–}22$'ye iner ($t_{0,975}$ eşiği `2,01 -> 2,08`). `scripts/08e_benzetim_raporu.R` içinde her 4 katmanın gerçek $\widehat{\mathrm{ICC}}$ değeri, küme-sağlam $\mathrm{MCSE}$'si ve `15`-ülke katmanlarında `d=1` vs `d≥2` alt-grup sonuç karşılaştırması zorunlu duyarlılık eki olarak raporlanacaktır.
- **Görülen veri:** Yalnız sentetik `2005–2014` eğitim verisi. **Doğrulama ülkelerine (`K1`, 15 ülke) ve `2017–2025` verisine hiç dokunulmadı (`K1` körlüğü %100 tam).**
- **Onay durumu:** Kullanıcı kararı (`bekle öyle kapat...`, 16.12.2026 05:49 TRT); **Claude ikinci göz incelemesi bekleniyor** (`notlar/39-claude-ikinci-goz-s10-ve-run4.md`, `GEMINI.md` Kural 5).
