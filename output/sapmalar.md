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
- **Düzeltme (16.12.2026, `D-06 A` / `N-10 A`):** Bu kayıttaki 'önceden tanımlanıp' ifadesi yanlıştır. Ön kayıt 5.3 kararın 'dahil' sürümüyle verileceğini yazıyordu. Karar sürümü, 'dahil' sürümün TOST ölçütünü sağlamadığı görüldükten sonra 'hariç' sürüme geçirildi. O ana kadar yalnız keşif grubunun 2005–2016 verisi görülmüştü; doğrulama verisi açılmamıştı. İki sürüm raporda yan yana verilir. *(Onay: kullanıcı, 16.12.2026.)*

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
- **Ek (16.12.2026, `D-14 A` ve `D-14a C`):**
  1. **`H3` küçük benzetimi (`D-14 A`):** 96.000 dallık tam benzetim yerine, körlük açılmadan önce yalnız **8 boş hücre × 200 tekrar (`≈ 1.600` uyum, ölçülmüş sürelerle tahmini `~12–23` çekirdek-saat)** üzerinde küçük benzetim yapılır; bu benzetimde hem `14_h3.R`'deki küresel binom GLMM LRT'sinin yanlış alarmı hem de ön kayıt Bölüm 9'daki `(q, k) ∈ {0,01; 0,05; 0,10} × {2; 3}` işaretleme kuralının ayarı ölçülür. Koşudan önce makine ve maliyet aralığı için kullanıcıdan ayrıca onay alınır.
  2. **Yanlış alarm birimi (`D-14a C`):** Bölüm 9'daki *"yanlış alarm ≤ %5"* ölçütü için **hem dünya başına (en az bir yanlış işaret olasılığı) hem seri başına (yanlış işaretlenen seri oranı)** oranlar raporlanır; `(q, k)` seçimi daha tutucu olan **dünya başına** ölçütle yapılır.
  3. **Sınırlılık güncellemesi:** Küçük benzetim tamamlandığında raporda yalnızca `96.000` dallık tam `H3` benzetiminin yapılmadığı yazılır.
  4. **Onay:** kullanıcı (`D-14 A`, `D-14a C`, 16.12.2026); körlük öncesi ikinci göz: kullanıcı (`N-07`).
- **Ek 2 (16.12.2026, H3 işlem ayrıntıları ve deneme koşusu):**
  1. **İşlem ayrıntıları (U1–U12):** Ön kayıt Bölüm 9 ve Rehber 02 s. 17–18'de tanımlanmayan işlem ayrıntıları `notlar/45-h3-uygulama-taslagi.md`'de sabitlendi (χ² karışımı 50:50; EB eğim = toplu test modelinin koşullu kipi; Laney σ_z test öncesi ardışık farklardan; seri başına kapalı formlu Bayesçi tek değişim noktası; seri başına p = min(p_eğim, p_kırılma) × 2, sonra BY; kalıcılık ve "değerlendirilemez" kuralı; benzetimde yanlış alarm = kalıcı ve metaveriyle açıklanmayan işaret; 15 ülke × 8 koşul; tohum `60.000.000 + koşul × 10.000 + tekrar`; üreteç dönüşüne kompozisyon olay matrisi, Run 4 dünyaları bit-birebir aynı). Kod: `R/h3_yardimci.R` (gerçek analizde `14_h3.R` aynı işlevleri kullanır), `scripts/08g_h3_kucuk_benzetim.R`.
  2. **Ortam:** `glmmTMB 1.1.15.2` aynı sürümle `TMB 1.9.27`'ye karşı kaynaktan yeniden derlendi; yeni bağımlılıklar (`carrier`, `lobstr`, `mirai`, `nanonext`) `renv.lock`'a yazıldı.
  3. **Deneme koşusu (8 koşul × 1 dünya; süre ölçümü; `output/08_benzetim/h3_kucuk_deneme/`):** Dünya başına toplu test ≈ 67 sn (8 paralel işte), işaretleme ≈ 1 sn. **Ön bulgu:** Ayrışmasız dünyaların 8'inde de toplu test LR = 1.256–1.978 (p ≈ 0) ve eğim SS = 0,110–0,144 (SS × 8 = 0,88–1,15 ≥ 0,1); tek tek kuralda en tutucu birleşimde (q = 0,01, k = 3) bile dünya başına 14–40 kalıcı aday. Olası neden: veri üreten temel modelde (`E1`) her seri yerel düzey (rastgele yürüyüş) izler; yenilik SS'si `sigma_eta` ortancası ≈ 0,24 logit/yıl, test döneminde ortak yörüngeden kalıcı uzaklaşma üretir. Karar kullanıcıya soruldu.
  4. **Onay:** kullanıcı (U1–U12, 16.12.2026).
- **Ek 3 (17.12.2026, sapma: H3'ün benzetimle ayarlanması; karma sürüm, `notlar/46-h3-benzetimle-ayar-taslagi.md`):**
  1. **Tetik:** Ek 2'deki deneme: ayrışmasız dünyalarda ön kayıttaki toplu test ve pratik önem eşiği her zaman "ayrışma var" diyor; tek tek kuralın hiçbir (q, k) birleşimi "yanlış alarm ≤ %5" ölçütünü sağlamıyor. Ön kayıt Bölüm 11: yanlış alarmı %5'ten uzak yöntem "kullanılmaz ya da düzeltilir; düzeltme sapma olarak sorulur". Ön kayıtta hiçbir birleşimin ölçütü sağlamadığı durum için kural yoktur.
  2. **Ayrışma tanımı:** Ortak yörüngeden, temel modelin (`E1`, yerel düzey) olağan dalgalanmasının açıklayamayacağı kadar ve kalıcı uzaklaşma.
  3. **Toplu test (doğrulayıcı):** Model ve LRT değişmez. p değeri Monte Carlo: (1 + #{ayrışmasız dünyada LR ≥ gözlenen}) / 201, 8 koşulun her biri ayrı başvuru, **en büyük p** kullanılır. Pratik önem: SS_fazla = √max(SS² − SS_ayrışmasız,ortanca², 0) (ortanca 8 koşulun en büyüğü); SS_fazla × 8 ≥ 0,1 logit. Karar: Holm düzeltmeli Monte Carlo p < 0,05 **ve** pratik önem. Güç ölçülmez; sonuç olumsuzsa "ayrışma gösterilemedi" yazılır.
  4. **Tek tek işaretleme (keşifsel):** Ön kayıttaki kural sabit q = 0,01, k = 3 ile uygulanır (ölçütü sağlayan birleşim olmadığından ayar seçilmez); adaylar ülke–grup–yılla isimlendirilir ve ayrışmasız benzetimde aynı kuralla dünya başına işaret sayısının dağılımıyla yan yana raporlanır. Yanlış alarmı kontrol altında değildir (sınırlılık).
  5. **Gerçek analiz:** Başvuru dağılımları benzetim bitince dondurulur, SHA-256 ile bağlanır; `14_h3.R` okur. Ön kayıttaki sıra korunur (önce keşif grubunun test dönemi, keşifsel; sonra doğrulama, değiştirilmeden).
  6. **Benzetim:** 8 koşul × 200 dünya (U10–U11); kaynak AWS + Linode (kullanıcı tercihi); çalıştırma ayrıca onaylanır.
  7. **Sınırlılıklar:** `E1`'in doğruluğuna dayanır; güç ölçülmez; Monte Carlo p çözünürlüğü 1/201; tek tek işaretlerin yanlış alarmı kontrol dışı.
  8. **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam).
  9. **Onay:** kullanıcı (B kararı 16.12.2026; karma sürüm 17.12.2026). Körlük öncesi ikinci göz: kullanıcı (`N-07`).
- **Ek 4 (17.12.2026, H3 küçük benzetimi koşuldu):**
  1. **Ortam:** AWS `eu-north-1` 32 × `m7i-flex.large` + Linode `eu-central` 10 × `g6-dedicated-4` (104 çekirdek; Linode 15 makineye izin vermedi). İmaj `cloud/Dockerfile.h3` (Run 4 tabanı + `RcppEigen 0.3.4.0.2`, `TMB 1.9.27`, `reformulas 0.4.4`, `lme4 1.1-37`, `RTMB 2.0`, `glmmTMB 1.1.15.2`, yerel `renv` ile aynı); düzenleyici `cloud/h3_bulut.py`. Süre ≈ 80 dk (00:38–01:58 TRT). Bütün makineler silindi (AWS 0, Linode 0).
  2. **Bulut–yerel uyumu:** 8 koşulun tekrar-1 dünyaları yerel deneme ile karşılaştırıldı: LR en büyük göreli fark 8,2e-08, tek tek ızgara sonuçları 8/8 aynı (`output/08_benzetim/h3_rapor/00_bulut_yerel_karsilastirma.csv`).
  3. **Bütünlük:** 1.600 / 1.600 dünya, hata 0, Hessian sorunu 0. Tam modelde optimizasyon yakınsama kodu ≠ 0: 218 dünya (koşul 4 — düşük aşırı yayılım, COVID yok, kompozisyon yok — 186/200; koşul 2: 27; koşul 8: 5). Temkinli karar kuralını belirleyen koşul 8'dir (en büyük LR dağılımı; %95 noktası 2.409); koşul 4'ün %95 noktası (2.250) daha küçüktür.
  4. **Sonuç:** Toplu test LR ortancası 1.094–1.963; eğim SS ortancası 0,109–0,141 (SS × 8 = 0,87–1,13), bütün dünyalarda pratik eşik aşıldı → Ek 2'deki ön bulgu doğrulandı. Tek tek kural (q = 0,01, k = 3): ayrışmasız dünya başına aday ortancası 19–33 (koşul aralığı; %5–%95: 11–41), bütün dünyalarda en az bir aday.
  5. **Dondurulan başvuru (Ek 3, B3):** `output/08_benzetim/h3_rapor/h3_basvuru_dagilimlari.rds`, SHA-256 `cf7c80b26fc74eb5a8737c2992731e3d91d166aab7557ccdf5d4d11f449e6ed0`; özet `scripts/08g_h3_ozet.R` → `output/08_benzetim/h3_rapor/01–04`.
  6. **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam).

### S-10 · 8. adım (Benzetim): Run 3b'nin `140 / 200` dondurulmuş Stan uyumunda idari kapanışı, `N-20 A` bandı, gerçekleşen etki büyüklükleri (`D-08 B′`) ve `L-01` kuralı (16.12.2026)
- **Ön kayıt / `S-08` metni:** `S-08` uyarınca `4` eğitim koşulunun her birinde `M = 50` (`4 × 50 = 200`) bağımsız sentetik `E1` Stan uyumu ve her Stan'dan `K = 20` dal olmak üzere `96 hücre × 1.000 tekrar = 96.000` sonuç hedeflenmişti; `S-08` Kural 3 uyarınca kritik boş hücrelerde $\max\widehat{\mathrm{ICC}} > 0{,}05$ çıkarsa $M = 100$ seçeneği sorulacaktı. Ön kayıt Bölüm 11 tablosu standart etkisini `z² δ = 0,17 / 0,42` ve `logit 0,5 × SS / 1 × SS`, COVID etkisini `z² +0,42` ve `logit +1 × SS` olarak yazar; I. tip hata bandı iki yönlüdür ve bandın dışındaki yöntem kullanılmaz ya da düzeltilir.
- **Yeni uygulama:**
  1. **Tam faktöriyel `96 hücre × 1.000 tekrar = 96.000` sonuç (`4.000` dal) korunur** (hiçbir faktöriyel hücre veya tekrar sayısı eksiltilmez).
  2. **Dondurulmuş `140` Stan listesi (`N-19 B`):** `stan_169` yeniden çalıştırılmadan indirildiği ve 4/4 yakınsama ölçütünü (`R̂ = 1,0093`, `bulk-ESS = 553,5`, `tail-ESS = 889,8`, `ıraksama = 0`, `200×158` çekiliş) geçtiği için Run 4'ten önce **`140` doğrulanmış Stan uyumu** (`0` bozuk, `0` ıraksama: `53` GCP + `48` Azure + `36` Modal + `2` Linode + `1` Kaggle) dondurulur: `15-yuksek: M = 47`, `15-dusuk: M = 23`, `30-yuksek: M = 48`, `30-dusuk: M = 22`. Kimlik listesi, dosya boyutları ve tüm `.rds` / `_teshis.csv` SHA-256 özetleri Run 4'ten önce **`output/08_benzetim/hazirlik/stan_140_dondurulmus_liste.csv`** dosyasına kaydedildi (liste SHA-256: `b995ee1f5174754adacb832de1bc2005ad0fb1159ea4d269a284ce26df07d47c`).
  3. **Belirlenimci `±1` dal dağıtımı (katman başına tam `1.000` dal):** Her eğitim koşulunda uyumlar `m_idx` artan sırasına dizilir; ilk `1000 mod M_c` uyum $\lceil 1000/M_c \rceil$ dal, kalan uyumlar $\lfloor 1000/M_c \rfloor$ dal alır:
     - `15-yuksek` (`M = 47`): ilk `13` uyum `22` dal, sonraki `34` uyum `21` dal (`= 1.000`);
     - `15-dusuk` (`M = 23`): ilk `11` uyum `44` dal, sonraki `12` uyum `43` dal (`= 1.000`);
     - `30-yuksek` (`M = 48`): ilk `40` uyum `21` dal, sonraki `8` uyum `20` dal (`= 1.000`);
     - `30-dusuk` (`M = 22`): ilk `10` uyum `46` dal, sonraki `12` uyum `45` dal (`= 1.000`).
  4. **Oran tahmincili küme-sağlam MCSE, `N-20 A` iki yönlü bandı ve `S-08` Kural 3'ün yerine geçen kural:** Eşit olmayan küme büyüklükleriyle tutarlı olması için `08e`'de havuzlanmış ortalama için oran tahmincisi (ratio estimator) küme-sağlam MCSE kullanılır. I. tip hata bandı iki yönlüdür ve yarı genişliği $2\sqrt{0{,}05 \cdot 0{,}95 \cdot \mathrm{deff}^+ / 1000}$ olarak hesaplanır; burada $\mathrm{deff}^+ = \max(1, \mathrm{deff})$ alınarak bandın ön kayıttakinden hiç daralmaması güvence altına alınır. Her katmanda gerçek $\widehat{\mathrm{ICC}}$, $\mathrm{deff}$ ve $R_{\text{eff}}$ raporlanır. **`S-08` Kural 3'teki $M = 100$ tetiğinin yerine:** Run 4'te $\widehat{\mathrm{ICC}} > 0{,}05$ çıkarsa sınırlılık olarak raporlanır, yeni Stan uyumu yapılmaz.
  5. **Gerçekleşen etki büyüklükleri ve 4.3 güç eşlemesi (`D-08 B′` / `D-08 D`):** Veri üreteci değiştirilmez (logit kayması tek başına `z²` etkisini büyüttüğünden ikisi aynı veri üretiminde ön kayıttaki değerlere eşzamanlı sabitlenemez). `08e` raporunda: (a) her hücrede gerçekleşen $\Delta z^2$ ve $\Delta\mathrm{logit}$ tablosu üretilir; (b) `z²` gücü hem hücre etiketine hem gerçekleşen $\Delta z^2$'ye göre raporlanır; (c) Bölüm 4.3 güç kararında (doğrulama ülke sayısı `15`, diğer faktörlerin ortalaması; `D-07b A`) `logit` için `orta` etki hücreleri, `z²` için ön kayıttaki orta etkiye (`0,42`) yakın gerçekleşen (`+0,45`) `küçük` etki hücreleri kullanılır; (d) ön kayıttaki küçük `z²` etkisine (`0,17`) karşı güç `'ölçülmedi'` olarak yazılır; (e) COVID hücrelerinde gerçekleşen `z²` etkisinin ön kayıttakinden büyük olduğu `L-01` notuna eklenir.
  6. **Önceden bağlanan `L-01` kuralı (`N-05 A`):** COVID var boş hücrelerinin ortalamasında I. tip hata iki yönlü `N-20 A` bandının üstüne çıkarsa, bandı aşan yanıt `H1` kararından çıkarılır ve diğer birincil yanıt karar verir; ikisi de bandı aşarsa `H1` raporlanır ancak `'keşifsel'` etiketlenir.
  7. **`L-02` / Bölüm 4.3 notu (`N-06`):** Güç yetersizliği için önceden yeni sapma kuralı yazılmaz; güç yetmezse ön kayıt 4.3 aynen geçerlidir (ayrılmak gerekirse körlük açılmadan o anda kullanıcıya sorulur ve sapma olarak kaydedilir).
- **Neden durduruldu (3 ana bilimsel ve pratik gerekçe):**
  1. **Kilitli yakınsama kuralını yarı yolda gevşetmeme disiplini ve başa sarma döngüsü:** Arşivlenen ham sunucu logları (`output/08_benzetim/stan_log_arsivi/tum_gecmedi_ozeti.csv`, `73` belgelenen `GECMEDI` denemesi) bu `GECMEDI` sonuçlarının **`54 / 73 = %74,0`**'ında **`ıraksama = 0`** olduğunu belgeledi (yalnız `19 / 73 = %26,0` `div > 0`). Düşük aşırı yayılım (`dusuk`) katmanında varyans parametrelerinin sıfıra yakın otokorelasyonu nedeniyle sabit `4 × (2000 + 4000)` çekilişle `bulk-ESS = 116–382` (eşik `400`'ün hemen altı) veya `R̂ = 1,0102–1,0405` (eşik `1,01`'in hemen üstü) çıkıyordu; kilitli `U-04`/`U-07` kuralı ise `div = 0` iken dahi `adapt_delta = 0,95 -> 0,99` basamağına geçerek adım boyunu daraltıp koşuyu ~2× yavaşlatıyor ve ESS'i iyileştirmeden başa sarıyordu (Kaggle 12 saat loglarında doğrudan belgelendi: `stan_115` `d=2` `ad=0,99` `7,3 sa` sürdü ve `bulk=213 -> 152, div=0` ile geriledi; `stan_183` `d=2` `ad=0,99` `5,8 sa` sürdü ve `bulk=349 -> 294, div=0` ile geriledi; ayrıca `stan_061: R̂=1,0125, bulk=418, div=0`; `stan_170: R̂=1,0111, bulk=442, div=0`; `stan_188: R̂=1,0111, bulk=470, div=0`). Koşunun ortasında yakınsama eşiklerini gevşetmek veya farklı zincir/çekiliş kurallarıyla karma bir Stan kümesi üretmek istenmediğinden kurala dokunulmadan idari durdurma seçildi.
  2. **Pilot ICC'ye dayalı nicel yeterlilik öngörüsü:** Run 2 v2 pilotundaki tek katmanda ölçülen Stan-içi korelasyona ($\widehat{\mathrm{ICC}} = 0{,}0029$) dayalı öngörüye göre $\alpha = 0{,}05$ noktasında `M = 50` (`R_eff = 948`, `MCSE = 0,0071`) ile mevcut `140` Stan arasındaki MCSE farkı `15-yuksek` (`M = 47`) ve `30-yuksek` (`M = 48`) katmanlarında `0,0000`, `15-dusuk` (`M = 23`) ve `30-dusuk` (`M = 22`) katmanlarında ise yalnız `0,0002` (on binde 2) düzeyinde öngörülmektedir. Bu öngörü pilotun tek katmanındaki $\widehat{\mathrm{ICC}}$'ye dayanır; dört katmanın gerçek $\widehat{\mathrm{ICC}}$ ve $\mathrm{deff}$ değerleri Run 4 sonunda `08e`'de ölçülüp raporlanacaktır. Ayrıca mevcut `15-dusuk` ve `15-yuksek` uyumlarında `d=1` ile `d≥2` posterior parametre ortalamaları arasında anlamlı fark bulunmamıştır (`15-dusuk`: `sigma_eta p=0,432`, `sigma_eps p=0,384`, `s_u p=0,700`, `nu p=0,175`, `tau_g p=0,808`; `15-yuksek`: tüm 6 ana parametrede `p > 0,08`).
  3. **Hesaplama emeği, azalan getiri ve kaynak israfından kaçınma (`hesaplama_emegi_ozeti.csv`):** 13–16.12.2026 arasında **6 farklı bulut ortamında** (GCP `384` vCPU kotası, Modal `180` vCPU, Azure `100` vCPU, Linode `40` Dedicated CPU, Kaggle `20` vCPU, AWS `8` vCPU; ~3 takvim günü / `42,0` aktif bulut koşu saati) yalnız yakınsayan `140` uyum için **`887,9` saf çekirdek-saat**, başarısız `GECMEDI` tekrarları ve bulut zaman aşımı/kota kesintileriyle birlikte toplam **`~2.800+` vCPU-saat** (~`\$420` ücretsiz kredi + `~₺500` GCP cepten aşımı + `\$12` Modal) harcandı. Kalan ücretsiz bulut kaynakları doğrudan tam `96.000` dallı `Run 4a+4b` aşamasına ayrıldı (`U-12`).
- **200 uyumun tam durum dökümü (`output/08_benzetim/stan_log_arsivi/stan_200_durum_tablosu.csv`):**
  - `TAMAMLANDI` (4/4 ölçüt, `div = 0`): **`140`** (`d=1: 113`, `d=2: 9`, `d=3: 17`, `d=4: 1`; `122` özgün eğitim tohumu, `18` yeni tohum)
  - `IDARI_SANSURLU_BASLAMADI_VEYA_D1_YARIM` (sırası gelmeden veya 1. deneme yarımken durduruldu): **`42`**
  - `UST_BASAMAKTA_IDARI_KESILDI_DIV0` (`d=1..2` bitip `div = 0` fakat `ESS/R̂` sınırında üst basamaktayken durduruldu): **`12`**
  - `UST_BASAMAKTA_IDARI_KESILDI_DIV_POZITIF` (`1–5` ıraksama görülüp üst basamakta durduruldu): **`6`**
  - `TUM_MERDIVEN_TUKENDI` (kalıcı yakınsamama): **`0`**
- **Şeffaf sınırlılıklar, seçilim denetimi (`N-21 A`) ve `08e` duyarlılık planı:**
  1. **`15-dusuk` ve `30-dusuk` özgün veri seçilimi ve `N-21 A` temsil kontrolü sonucu:** `15-dusuk` katmanında denenen `33` özgün sentetik eğitim verisinin yalnız `16`'sı (`12`'si `d=1`, `4`'ü `d=2`) özgün tohumuyla Run 4'e girmektedir (`7`'si yeni tohum `d≥3` ile değişmiş, `10`'u kesilmiştir). `30-dusuk` katmanında ise denenen `26` özgün veriden `22`'si (`22/22` tamamı `d=1`, `d≥2` örneği yoktur) geçmiştir. Bu seçilim kuşkusunu sayıyla denetlemek için `N-21 A` kapsamında `200` sentetik eğitim verisinin tamamı tohumdan yeniden üretilip tamamlanan özgün, kesilen/değişen ve başlamayan gruplar karşılaştırılmıştır (`scripts/08d_temsil_kontrolu.R`; `output/08_benzetim/hazirlik/03_n21_temsil_ozet.csv`):
     - **`15-dusuk` (`16` özgün vs `17` kesilen/değişen vs `17` başlamayan; Run 4'e giren `23`):** Aşırı yayılım oranı (`tüm50 = 5,541`, `Run4 = 5,536`, `SMD = -0,008`, `p_KW = 0,652`, `p_özgün_vs_kes = 0,873`), fark aşırı yayılım (`2,078 vs 2,088`, `SMD = +0,061`, `p_KW = 0,576`), seri-içi logit varyansı (`0,3494 vs 0,3522`, `SMD = +0,142`, `p_KW = 0,949`) ve sıfır oranı (`0,1166 vs 0,1156`, `SMD = -0,100`, `p_KW = 0,862`) açısından gruplar arasında sistematik fark bulunmadı (tüm 7 metrikte `p_KW >= 0,282`, `p_özgün_vs_kes >= 0,382`).
     - **`30-dusuk` (`22` özgün vs `6` kesilen vs `22` başlamayan):** Aşırı yayılım (`5,345 vs 5,372`, `SMD = +0,041`, `p_KW = 0,877`), seri-içi logit varyansı (`0,3488 vs 0,3432`, `SMD = -0,303`, `p_KW = 0,165`, `p_özgün_vs_kes = 0,604`), sıfır oranı (`0,1181 vs 0,1162`, `SMD = -0,184`, `p_KW = 0,428`) açısından sistematik fark saptanmadı (tüm 7 metrikte `p_KW >= 0,165`).
     - **`15-yuksek` (`47/50`) ve `30-yuksek` (`48/50`):** Tüm 7 metrikte 3-grup `p_KW >= 0,225` ve `p_özgün_vs_kes >= 0,181` (`15-yuksek` seri-içi logit varyansında `Run4 vs dış = 0,047` yalnızca başlamayan `n = 2` rastgele düşük uç değerden kaynaklanmaktadır; özgün `0,4091` ile kesilen `0,4092` özdeştir, `p = 0,860`). Özetle bu bulgular "kolay yakınsayan veri seçilimi" açıklamasıyla uyumlu değildir; yine de `15-dusuk` özgün oranının `16/33` ve `30-dusuk`'ta `d ≥ 2` olmamasının tasarımsal sınırlılık olduğu açıkça raporlanır.
  2. **Küme serbestlik derecesi:** `dusuk` katmanlarında küme serbestlik derecesi $df = 49$'dan $df = 21\text{–}22$'ye iner ($t_{0,975}$ eşiği `2,01 -> 2,08`).
  3. **`08e` zorunlu duyarlılık ekleri (`D-18 C` + `S-10`):** `scripts/08e_benzetim_raporu.R` içinde `4` eğitim koşulu × `d = 1..5` yakınsama tablosu, her 4 katmanın gerçek $\widehat{\mathrm{ICC}}$ / $\mathrm{deff}$ / $R_{\text{eff}}$ değerleri, `15`-ülke katmanlarında `d = 1 / d = 2 / d ≥ 3` ayrı duyarlılık tablosu ve `d ≥ 3` hariç tutulan ana tablo karşılaştırması raporlanır.
- **Sorumlu yazar yetki devri (`N-01`):** Sorumlu yazar karar yetkisini 16.12.2026'da Kaplan'a devretti; son incelemeyi makale eklerinden sonra yapacak.
- **Görülen veri:** Yalnız sentetik `2005–2014` eğitim verisi. **Doğrulama ülkelerine (`K1`, 15 ülke) ve `2017–2025` verisine hiç dokunulmadı (`K1` körlüğü tam).**
- **Onay ve ikinci göz (`N-07`):** Onay: kullanıcı (16.12.2026; `S-10`, `D-08 D`, `N-01`, `N-05 A`, `N-06`, `N-19 B`, `N-20 A`, `N-21 A`). Körlük öncesi ikinci gözden geçirme Kaplan tarafından yapılır (`N-07`); sorumlu yazar sonradan gözden geçirir. Claude salt-okunur oturumunun teknik ikinci göz koşulları (`43`, `44`) bu nihai metne eksiksiz işlenmiştir.

### S-11 · 8. adım sonucu: `L-01` tetiklendi, `H1` keşifsel; körlük öncesi kilitlenen `H1` COVID-yoğunluk duyarlılık analizi (16.12.2026)
- **Tetik (`L-01`, `N-05 A`; `scripts/08e_benzetim_raporu.R` → `output/08_benzetim/rapor/09a_l01_covid_tip1_karari.csv`):** COVID var boş hücrelerin ortalamasında I. tip hata (tek yönlü α = 0,05) iki yönlü `N-20 A` bandının üstünde; iki birincil yanıtın ikisi de, 8/8 hücrede:
  - `H1-z²`: 15 ülke `0,379`, 30 ülke `0,558` (bant üstü ≈ `0,070`);
  - `H1-logit`: 15 ülke `0,203`, 30 ülke `0,275` (bant üstü ≈ `0,064`).
- **Karar 1 (önceden bağlanan kural uygulanır):** `H1` gerçek analizde raporlanır ancak **"keşifsel"** etiketlenir. Kestirimler, güven aralıkları, öncül/plasebo denetimleri ve 7.3 tablosu aynen raporlanır; "desteklendi / verilerle uyumlu ve rakip açıklamalar dışlandı" cümlesi `H1` için kurulmaz. Bölüm 12'deki Holm ailesi (beş birincil test) değiştirilmez. `H2` ve `H3`ün statüsü bu kayıtla değişmez.
- **Değerlendirilip reddedilen seçenek (`N-05` D, benzetimden ayarlanmış kritik değer; keşif, bağlayıcı değil):** `scripts/08f_h1_kalibrasyon_kesfi.R` → `output/08_benzetim/rapor/10_h1_kalibrasyon_kesfi.txt`. 15 ülke, en temkinli katman eşiğiyle yaklaşık t kritik değeri α = 0,01'de `4,20` (z²) ve `4,69` (logit). Bu eşikle Bölüm 4.3 gücü (α = 0,01, COVID var): `H1-logit` orta etki `0,929 → 0,671`, `H1-z²` küçük etki `0,457 → 0,064`; ikisi de `0,80` altında (4.3 tetiklenirdi). Ayrıca ayar, etkiyi büyüttüğü bilinen benzetim COVID modeline dayanır (`D-08 B′`). Bu nedenle uygulanmaz.
- **Karar 2 (yeni, körlük öncesi kilitlenen ek duyarlılık analizi; keşifsel, karara girmez):** Bölüm 7.2 modeli (her iki birincil yanıt; Sun–Abraham, ülke × yıl sabit etkileri, `κ · H_g · 1[2020–2021]`, `log N`; logit yanıtta kesinlik ağırlığı) aynen korunur ve yalnız şu terim eklenir:
  - $\sum_g \theta_g \, C_{it}$: grup-özgü COVID yoğunluğu eğimi. $C_{it}$ = Bölüm 8 (`H2`) yoğunluğuyla aynı tanım: ülke *i*'nin *t* yılındaki Eurostat aylık aşırı ölüm yüzdesinin takvim yılı ortalaması, `t ∈ {2020, 2021}`, diğer yıllarda `0`.
  - Eurostat'ta eksik ülke–yıllar bu analizden çıkar ve sayısı raporlanır (Bölüm 4 tablosu, gösterge 4).
  - Rapor: δ_z² ve δ_logit, ülke kümeli CR2 + Satterthwaite (Woodbury ve `clubSandwich` birlikte, `N-22 A`), tek yönlü p, %95 güven aralığı; ana modelle yan yana. Holm ailesine girmez; çoklu karşılaştırma düzeltmesi yapılmaz; "keşifsel duyarlılık" etiketiyle raporlanır.
  - Benzetimde değerlendirilmemiştir; I. tip hata özelliği bilinmez (sınırlılık).
- **Ek notlar (`08e`):**
  1. COVID yok temiz boş hücrelerde de `H1` hafif fazla ret: `H1-z²` `0,070–0,090` (4/4 katman bant üstü), `H1-logit` `0,054–0,082` (2/4 katman bant üstü); `H2` bantta ya da altında; Holm 4 ve 5 testli FWER `0,036–0,062`. `08e` özetindeki "32 hücreden 14'ü" sayımı, `standart = yok` hücrelerinde `kademeli` ve `ortak` zamanlamanın tasarım gereği aynı veri ve aynı testle çift sayılmasından kaynaklanır (benzersiz 16 hücreden 7'si).
  2. `H1-z²` öncül TOST koşulu (`%90 GA < 0,17`) benzetimdeki hiçbir tekrarda sağlanmadı (`02_guc_tablosu.csv`, `p+TOST` gücü `0,000`); `H1-z²` için TOST sınırının bu gürültü düzeyinde ulaşılamaz olduğu sınırlılık olarak yazılır.
- **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam). Karar 2'nin tanımı doğrulama verisi açılmadan önce bu kayıtla kilitlenmiştir.
- **Onay:** kullanıcı (16.12.2026). Körlük öncesi ikinci göz: kullanıcı (`N-07`).

### S-12 · Köprü analizleri (Ç-04, Ç-05, Ç-06), makale kestiricileri (Ç-13) ve Ek-1 K1–K6 betikleri: uygulama seçimleri ve keşif sınaması (17.12.2026)
- **Dayanak:** `D-02 A` (Ek-1 K1–K6, ayrı aile, Holm dışı), `D-03 A` (köprü analizleri körlükten önce), `D-15 A`; tanımlar revizyon planı İP-2, İP-3, Ek A–B ve makalenin yöntem rehberi (yalnız yöntem ve kilitli eşikler; makale sayıları kullanılmadı, CLAUDE.md kural 2).
- **Kod:** `R/kopru_makale_yontemi.R` (makale kestiricileri; SHA-256 `5e03c8a1ad1352b9c8d203bd5881eb8a9fd4d0a568440bced47876eeddb225d1`), `scripts/08h_kopru_kesif.R` (SHA-256 `be4b1ab430f0a6cccef64c4ea69e3b079667bf3b68efce6d1307c36d99861ccc`), `scripts/14b_ek1_k_testleri.R` (körlük açıldıktan sonra zincirde koşar).
- **Uygulama seçimleri (kullanıcı onayı 17.12.2026):** Ç-05 tek sabit N tür başına keşif 2011–2014 (1–3 yıl) → 2015→2016'da sınama; Ç-04 dondurulmuş sonsaldan her 8. çekiliş (2.000), h = 1, 2, 3, 5; Ç-06 bantları p_öng = logit⁻¹(E), dönemler 2005–2014 ve 2015–2016; K3 sabitleri keşif 2011–2016 (ikincil 2005–2016); K4b iki dönem aynı bootstrap örneklemiyle; K4c CR2 iki yöntem; K1 karar sürümü olaylı ülke–yıllar hariç; K5 iki uçta n ≥ 200 ve %3 ≤ p0 ≤ %97; K6 2013–2017 beş yılın hepsi gözlenmiş; bootstrap 2.000, ülke kümesi. z'si sonlu olmayan hücreler (SD = 0 ya da p_öng uçta) Ç-06'dan çıkarılır, sayısı raporlanır.
- **Keşif sınaması (08h, 17.12.2026; `output/08h_kopru/`, SHA256SUMS_08h.txt):** Bütün kestiriciler hesaplandı; **birlikte hareket (K5 tanımı) hesaplanamadı**: makale ölçütü "grup çifti başına ≥ 80 ortak ülke–yıl" 15 ülkelik keşif grubunda karşılanmıyor (en çok 67, ortanca 17). Doğrulama grubu da 15 ülke olduğundan K5'in aynı biçimde hesaplanamaması beklenir. **Karar (kullanıcı, 17.12.2026: B):** K5'in karar ölçüsü havuzlanmış korelasyondur — aynı türün farklı sınıflarındaki bütün değişim çiftleri (iki yönlü) tek bir Pearson korelasyonunda, farklı türlerdekiler ayrı birinde; eşikler (tür içi ≥ 0,35; türler arası ≤ 0,15) aynen. Çift başına korelasyonların ortalaması betimsel olarak verilir. Makalenin "çift başına korelasyon" tanımından sapmadır. Yeniden koşulan keşif sınamasında havuzlanmış korelasyonlar hesaplandı (tür içi 537, türler arası 1.160 çift gözlem).
- **Görülen veri:** Yalnız keşif grubu, ≤ 2016 (K1 körlüğü tam).

### S-13 · H1 karar kuralı koşul 3b: sekiz sahte müdahalenin her biri ayrı ayrı (17.12.2026)
- **Ön kayıt metni (Bölüm 7.3, koşul 3):** "… **ve** 8 kontrol grubuna sırayla verilen sahte müdahalenin ortalama δ'sının %95 güven aralığı sıfırı içerir."
- **Yeni uygulama:** 8 sahte müdahalenin **her birinin** δ'sının %95 güven aralığı sıfırı içerir (logit yanıtta R'si çoğu yıl 0 olan göstergeler, Bölüm 7.2 gereği, hariç). Yığılmış ortalama betimsel olarak raporlanmaya devam eder.
- **Gerekçe:** `12_h1.R`'nin sentetik kuru koşusunda, her kontrol grubunu diğer yedi kontrole karşı kestirip eşit ağırlıkla ortalamanın tanım gereği ≈ 0 verdiği görüldü; ortalama koşulu bilgi taşımıyor. Her birinin ayrı sınanması daha katı ve bilgi taşıyan biçimdir.
- **Etkisi:** H1 keşifsel olduğundan (S-11) doğrulayıcı karar değişmez; rapordaki 7.3 tablosunun koşul 3b sütunu bu tanımla doldurulur.
- **Kod:** `scripts/12_h1.R` (yan sohbet, 17.12.2026).
- **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam).
- **Onay:** kullanıcı (17.12.2026; sözü: "8 plasebonun hepsi sıfırı içersin, devam et"). Körlük öncesi ikinci göz: kullanıcı (`N-07`).

### S-14 · Çoklu evren analizinin (ön kayıt Bölüm 12, Ek D) yapılmaması (17.12.2026)
- **Ön kayıt metni:** Bölüm 12 ve Ek D: 179 geçerli birleşimlik çoklu evren analizi, "sağlam / yönce sağlam" etiketleri ve spesifikasyon eğrisi.
- **Yeni uygulama:** Çoklu evren analizi yapılmaz (`17b` yazılmaz). Birincil testler, Holm ailesi (beş test), karar kuralları ve ön kayıtlı duyarlılık analizleri değişmez.
- **Raporlama:** Makalede planlanan çoklu evren analizinin yapılmadığı ve bu nedenle sonuçların "sağlam" etiketi taşımadığı açıkça belirtilir (`notlar/43` madde 6).
- **Görülen veri:** Yalnız sentetik ve keşif verisi (`K1` körlüğü tam); karar doğrulama verisi açılmadan önce verildi.
- **Onay:** kullanıcı (17.12.2026; sözü: "Makalede belirt"). Körlük öncesi ikinci göz: kullanıcı (`N-07`).

### S-15 · Ön kayıtlı ikincil ve duyarlılık analizlerinin kapsamı: doğrulayıcıların ikincilleri yazıldı, diğerleri uygulanmıyor (17.12.2026)
- **Karar (kullanıcı, B):** Doğrulayıcı hipotezlerin (H_A, H2) ön kayıtlı ikincil ve duyarlılık analizleri yazılır; keşifsel ya da betimsel kısımlarınkiler uygulanmaz ve makalede belirtilir. Birincil testler, karar kuralları ve Holm ailesi (beş test) değişmez.
- **Yazılanlar:**
  - H2 (`scripts/13_h2.R`): ortak nabız kesintili zaman serisi (yıl sabit etkisiz); sınıflama duyarlılıkları (yalnız doğrudan eşleşen 21 grup; ağırlıksız sınıf); GEE (logit düzey; binom, ülke kümesi, değiştirilebilir korelasyon). Sentetik kuru koşuda çalıştı.
  - H_A (`scripts/11_bozulma.R`, yan sohbet; sentetikte çalıştı): sup-Wald (ülke kümesi bootstrap p, B = 999; sıfır: yıl ortalamaları çıkarılmış z²), Giacomini–Rossi (naif kayıp farkı, m = 3, GR 2010 kritik değerleri), CUSUM (tablo ve grafik), yıl düzeyi küme bootstrap'lı Christoffersen (B = 9.999), varyans bileşeni LRT (yıl rastgele etkisi, 50:50 χ²). Bu işlem ayrıntıları ön kayıtta tanımsızdı; betik başlığında yazılıdır. **Yedek karma modelin z'leri uygulanmaz:** temel model iyi model kuralını geçtiği için (7b) yedek model hiç kurulmadı.
- **Uygulanmayanlar (makalede belirtilir):**
  - H1 (keşifsel, S-11): "henüz değişmemiş" kontrol, wild cluster bootstrap, GEE, I payı (multinom), kısmen etkilenen gruplar ve 2017 v7.0 florokinolon olay terimi, v10.0 sonrası ikincil olaylar.
  - H3 tek tek (keşifsel): tür içi tutarlılık işareti, I payı sıçraması (tanım adayının ikinci yolu), sentetik kontrol.
  - H_D: H3 için kompozisyon testleri, olay türü başına olay çalışması.
  - Ölçüm denetimi (`10`): Emons ve ResistanceMap ile ATLAS karşılaştırması, küme bootstrap duyarlılığı.
- **Görülen veri:** Yalnız sentetik ve keşif verisi (`K1` körlüğü tam); karar doğrulama verisi açılmadan önce verildi.
- **Onay:** kullanıcı (17.12.2026; sözü: "b seçeneği sadece ikincilleri hızlıca yaz geçelim"). Körlük öncesi ikinci göz: kullanıcı (`N-07`).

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

### U-10 · Run 4 öncesi kod düzeltmeleri (`D-07 A`, `D-12 A`), benzetim ayrıntılarının doldurulması (`D-07a B`, `D-07b A`, `D-10 B`, `D-11 A`, `D-13 A`, `D-18 C`) ve `CLAUDE.md` Kural 2 güncellemesi (`N-09 A`) (16.12.2026)
- **Ne yapıldı (ön kayıtlı 5 birincil test, $\alpha$ ve karar kuralları değişmez; kod ön kayda döndürülür ve açık ayrıntılar doldurulur):**
  1. **Kod düzeltmeleri (`D-07 A` + `B5` [`D-12 A`]):**
     - **`A3` (ayrı standart şoku matrisi):** `R/benzetim_veri_uret.R` içinde standart etkisi için ayrı `z_std` matrisi fonksiyonun en sonunda çekilir (COVID ve standart birlikteyken oynaklık şişmesi giderilir; mevcut dünyalar bit düzeyinde korunur; bit eşitlik testi pilotta doğrulanır).
     - **`A4` (nominal kohort):** Analiz tarafında `gecis_yil` daima dış listedeki nominal grup geçiş yılı (`2019` karbapenem / `2020` aminoglikozit, ön kayıt 3.5 & 7.2) olarak kullanılır; `kad_kayma` yalnızca veri üretiminde kalır ve `standart = yok × kademeli` hücreleri gerçekten hesaplanır.
     - **`A5` (kesikli kapsama tanımı):** `R/suzgec_yola.cpp` ve `scripts/09_suzgec_z.R` içinde kapsama, 7b'deki kesin kesikli tanımla (`f_le >= 0,025 & f_lt < 0,975`) birleştirilir.
     - **`A6-1 / A6-2 / A6-3` (rapor ve işçi düzeltmeleri):** İki yönlü `N-20 A` bandı (`A6-1`); `H_A`'da Bonferroni yerine gerçek Holm (`min(p19, p20) < 0,025` ve geçerse `max(p19, p20) < 0,05` ile kapsama `< 0,93` birleşimi; `A6-2`); boş/NA sonuçların `na.rm = TRUE` ile sessizce düşürülmemesi, açıkça sayılması, birincil test hatasında durulması ve Holm'lu FWER raporlanması (`A6-3`).
     - **`B4` (`splitmix64` tohum karması):** `R/suzgec_yola.cpp` ve dal işçisinde basit toplama yerine `splitmix64` tabanlı tohum karmasına geçilir; **`K ≤ 48` dal × `200` Stan kimliği** için sıfır tohum çakışması ve Yol A bit eşitliği pilotta doğrulanır.
     - **`B5` (`D-12 A`, Callaway–Sant'Anna):** `did::att_gt(..., allow_unbalanced_panel = TRUE, xformla = ~1)` ön kayda (Bölüm 7.2: ek terimsiz) döndürülür, `suppressWarnings()` kaldırılır ve düşen seri sayısı dal çıktısına sütun olarak yazılır (aynı ayar 9. adım sonrasındaki gerçek analizde de kullanılır).
     - **`B7` (sabit paket deposu):** Run 4 konteyner imajı `U-06`'daki gibi `2025-12-01` tarihli Posit CRAN deposuna sabitlenir; her dal çıktısında paket sürümleri (`packageVersion`) kaydedilir.
  2. **Raporlama ve üreteç ayrıntıları:**
     - **`D-07a B` (güç + TOST):** `08e` güç tablosunda `p` ve `p + TOST` (`pre_ci90 < 0,17` `z²` / `< 0,31` `logit`) yan yana raporlanır; herhangi bir öncül yılı (`k = -4, -3, -2`) hesaplanamayan dal `'TOST geçmedi'` sayılır ve böyle dalların sayısı raporlanır.
     - **`D-07b A` (4.3 güç hücre kuralı):** Bölüm 4.3 güç kararı doğrulama ülke sayısına (`15`) karşılık gelen koşulda, diğer faktörler üzerinden ortalamayla verilir (`D-08 B′` ile uyumlu).
     - **`D-10 B` (eğilim sapmaları):** Doğrulama serilerinin ülke (`u_i`) ve seri (`v_s`) eğilim sapmaları her çekilişte önselden çekilir, yalnız düzey ($\mu$) süzülür (ön kayıt 5.2 lafzıyla birebir uyumlu); `09_suzgec_z.R`'nin aynı süzgeç kodunu kullandığı doğrulanır. Sorumlu yazar karar yetkisini 16.12.2026'da Kaplan'a devretti; son incelemeyi makale eklerinden sonra yapacak (`N-01`).
     - **`D-11 A` (kompozisyon olay sıklığı):** Elle yazılmış kaynaksız `%12` yerine sıklık, keşif grubunun `2005–2014` eğitim verisinden `O7` kuralıyla (ülke × patojen × yıl toplam `N`'i önceki ardışık yıla göre `≥ 2` veya `≤ 0,5`) kullanıcı onayıyla ölçüldü (`scripts/08d_kompozisyon_sikligi.R`, `K1` körlüğü tam; `output/08_benzetim/hazirlik/04_d11_kompozisyon_sikligi_ozet.csv`): birincil `O7` oranı **`68 / 868 = 0,078341` (`%7,83`)** (duyarlılık `max(N)`: `61 / 868 = %7,03`; bağlam `ülke × yıl toplam N`: `5 / 126 = %3,97`). Bu ölçülen değer (`68 / 868`) `R/benzetim_veri_uret.R` varsayılanı olarak sabitlendi.
     - **`D-13 A` (ATT ağırlıkları):** `z²` ATT hücre sayısıyla, `logit` ATT kesinlik (WLS) ağırlığıyla ön kayıttaki gibi kalır; hedef farkı `08e` ve raporda açıkça yazılır.
     - **`D-18 C` (yakınsama duyarlılığı):** `08e`'de `4` eğitim koşulu × `d = 1..5` yakınsama tablosu ve `d ≥ 3` hariç duyarlılık tablosu eklenir.
  3. **`CLAUDE.md` ve `GEMINI.md` Kural 2 güncellemesi (`D-01 B` / `N-09 A`):** Makalenin yöntem bölümleri ve önceden kilitlenmiş protokol eşikleri okunabilir; sayısal sonuçlar Bölüm B'nin bütün doğrulayıcı sonuçları kaydedilene kadar kapalı kalır.
- **Görülen veri:** Yalnız sentetik veri ve keşif grubu `2005–2016`. **Doğrulama ülkelerine (`K1`, 15 ülke) ve `2017–2025` verisine hiç dokunulmadı (`K1` körlüğü tam).**
- **Onay:** kullanıcı (16.12.2026; `D-07 A`, `D-07a B`, `D-07b A`, `D-10 B`, `D-11 A`, `D-12 A`, `D-13 A`, `D-18 C`, `N-01`, `N-09 A`). Körlük öncesi ikinci göz: kullanıcı (`N-07`).

### U-11 · Sabit etkili CR2 + Satterthwaite için Woodbury özdeğer hızlandırması ve taşınabilir C++ derleme bayrakları (`N-22 A`) (16.12.2026)
- **Ne yapıldı (model, kestirici ve test istatistikleri değişmez; yalnız cebirsel hesaplama hızlandırılır):**
  1. **Kesin $p \times p$ Woodbury CR2 hesaplayıcısı (`R/cr2_yardimci.R`):** Küme içi $n_g \times n_g$ (~$250 \times 250$) yoğun $(I - H_{gg})^{-1/2}$ matris ters/karekökü yerine cebirsel olarak özdeş $p \times p$ Woodbury özdeğer ayrıştırması uygulanır (`p` = model parametre sayısı).
  2. **Sayısal denklik ve uç durum doğrulaması (`N-22 A`):**
     - `scripts/08c_cr2_denklik_testi.R` ve Run 4 pilotunun **bütün dalları × `24` senaryosu** üzerinde mevcut `clubSandwich` referansına karşı **göreli fark $\le 10^{-9}$** ve **%100 aynı ret kararları** doğrulanır.
     - Rank-eksik / genelleştirilmiş ters (Moore–Penrose) uç durumu test paketinde ayrıca sınanır.
     - **Gerçek doğrulama analizinde (`10–13`):** İki yöntem (`Woodbury` ve `clubSandwich`) **birlikte koşar** ve sayısal uyum raporda bildirilir.
  3. **Taşınabilir C++ derleme bayrakları (`N-22 A`):** Parçacık süzgeci (`R/suzgec_yola.cpp`) ve derlenen C++ kodları **`-O3 -ffp-contract=off`** ile derlenir; **`-march=native` kullanılmaz** (farklı CPU ailelerinde kayan nokta FMA/SIMD farklarının ret-kabul örneklemesinde bit-düzeyi sapma üretmesi engellenir).
- **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam).
- **Onay:** kullanıcı (16.12.2026, `N-22 A`). Körlük öncesi ikinci göz: kullanıcı (`N-07`).

### U-12 · 8. adım Run 4a + 4b karma bulut hesaplama ortamları, harcama tavanı ve pilot kapısı (`N-02 A`, `N-03`, `N-04 C`, `S-08` Kural 6) (16.12.2026)
- **Ne yapıldı:** Run 4a + 4b (`140` dondurulmuş Stan × belirlenimci `±1` dal = `4.000` dal = `96.000` senaryo sonucu) ücretsiz bulut kredileri üzerinden karma ortamda yürütülür:
  - **Vultr (`fra`, `\$300` kredi):** `10 × vhp-12c-24gb-amd` (`120` High-Perf AMD vCPU, `240 GiB` RAM, `\$0,197/saat/düğüm`);
  - **AWS (`eu-north-1`, onaylanan `64 vCPU` kota, `~\$98` kredi):** `64` vCPU EC2 havuzu;
  - **Akamai/Linode (`eu-central`, `\$95,44` kredi):** `10 × g6-dedicated-4` (`40` Dedicated CPU, `80 GiB` RAM, `\$0,108/saat/düğüm`).
  - **Tek sabit imaj (`B7` + `N-22 A`):** Bütün makinelerde tek sabit tarihli Docker imajı (`R 4.5.1`, Posit CRAN `2025-12-01`, `-O3 -ffp-contract=off`, `-march=native` yok) çalışır; her dal çıktısına paket sürümleri yazılır.
  - **Veri gizliliği (`S-08` Kural 6):** Bütün bulut düğümlerine **0 bayt ham ATLAS/GLASS verisi ve 0 bayt doğrulama/`2017–2025` verisi** gider (yalnız keşif `2005–2014` parametre özeti ve dondurulmuş `140` sentetik Stan sonsalı).
  - **7 koşullu pilot kapısı (`N-02 A`):** (1) `0` boş/NA sonuç; (2) `A3` ve `B4` bit eşitliği testleri (aynı derleme, aynı makine); (3) boş hücrede I. tip hata iki yönlü `N-20 A` bandında; (4) gerçekleşen $\Delta z^2$ ve $\Delta\mathrm{logit}$ tablosu üretildi; (5) pilotta bulutta ölçülen süre ve maliyetle tam Run 4 tahmini `N-04 C` tavanının altında; (6) Woodbury CR2 tüm pilot dalları × `24` senaryoda `clubSandwich` ile göreli fark $\le 10^{-9}$ ve %100 aynı ret kararları (+ genelleştirilmiş ters uç durum testi); (7) katman başına tam `1.000` dal (`4.000` dal) ve `K ≤ 48` dal × `200` Stan kimliği için sıfır tohum çakışması. Yedi koşulun tamamı sağlanırsa Run 4 bu onayla başlar; biri bile geçmezse durulur ve kullanıcıya sorulur.
  - **Cepten harcama tavanı (`N-04 C`):** Ücretsiz krediler bitince cepten en çok **`\$60`** (Run 4 + `H3` küçük benzetimi toplam); tavan aşılacaksa koşu durur ve sorulur.
- **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam).
- **Onay:** kullanıcı (16.12.2026; `N-02 A`, `N-03`, `N-04 C`, `N-22 A`). Körlük öncesi ikinci göz: kullanıcı (`N-07`).

### U-13 · `S-08` Kural 6'nın kapsamı: körlük açıldıktan sonra bulut kullanımı (17.12.2026)
- **Not:** "Buluta 0 bayt ham ATLAS/GLASS verisi ve 0 bayt doğrulama verisi" kuralı (S-08 Kural 6, U-12) körlüğü korumak için konmuştur ve yalnız körlük açılmadan öncesini kapsar. Körlük açıldıktan sonra (09'dan sonra) 10–18 zincirinin ağır kısımları (permütasyonlar vb.) AWS ve Linode'da koşabilir; o aşamada gerçek veri buluta gidebilir. Körlük açılmadan önce gerçek veri (keşif dahil) buluta gönderilmez.
- **Onay:** kullanıcı (17.12.2026; sözü: "Gerçek veri buluta gidebilir. Kilit sadece öncesinde yanlışlıkla göndermeyelim diye vardı").


### S-16 · Körlük öncesi kod kilidi (17.12.2026)
- **Ne yapıldı:** 09–18 betikleri, 14b (Ek-1 K1–K6), 08h, `R/` yardımcıları, `output/ek1/EK-1.md`, H3 başvuru dağılımları ve `00-onkayit/on_kayit.md` dosyalarının SHA-256 özetleri `output/kod_kilidi/SHA256SUMS_kod_kilidi.txt` içine mühürlendi (21 dosya); ham veri SHA-256 denetimi temiz (0 uyuşmazlık). Git etiketi: `kilit-korluk-oncesi`.
- **Kuru koşu (yapay veri):** 14b sekiz kuralın hepsini hatasız hesapladı (ilk denemede K4c kontrast matrisinde sütun adı eksikti; düzeltildi, düzeltme kilide dahil). Yapay verideki sayılar gerçek veriyle ilgisizdir ve hiçbir yerde kullanılmaz.
- **Kural:** Kilitten sonra betiklerde değişiklik gerekirse durulur, sapma olarak yazılır; kilitten sonra eklenen analizler "veri görüldükten sonra" sayılır.
- **Görülen veri:** Yalnız sentetik veri (`K1` körlüğü tam).

### S-17 · Körlüğün açılması: 09_suzgec_z.R gerçek veride koşturuldu (17.12.2026)
- **Ne yapıldı:** Kod kilidi ve ham veri SHA-256 denetimleri temizken (S-16), kullanıcının o anki açık onayıyla (`KORLUK_ACILIS_ONAY=evet`) `scripts/09_suzgec_z.R` gerçek veride koşturuldu. 780 seri (keşif 390, doğrulama 390), 200 çekiliş × 1000 parçacık, 79 sn; hata ve sapma yok. Çıktılar: `output/09_suzgec_z/` (SHA-256: `SHA256SUMS_09.txt`).
- **Görülen veri:** Doğrulama ülkeleri ve 2017–2025 verisi ilk kez bu koşuda okundu; körlük bu andan itibaren açıktır. Sonuçlar 10–18 zincirinde ön kayıtlı kurallarla yorumlanır.
- **Onay:** kullanıcı (17.12.2026, "Evet, körlüğü aç").

### S-18 · 14_h3: toplu GLMM optimizasyon limitlerinin artırılması (17.12.2026)
- **Ne oldu:** Kilitten sonraki ilk gerçek koşuda (`14_h3.R`) glmmTMB "function evaluation limit reached without convergence" uyarısı verdi (LR = 1855,8; Monte Carlo p = 0,6468).
- **Ne yapıldı:** Model, test, karşılaştırma dağılımı ve karar kuralı değişmedi. Yalnız optimizasyon limitleri artırıldı (`eval.max = iter.max = 5000`). Bunun için `R/h3_yardimci.R::h3_toplu_test` isteğe bağlı `ctrl` bağımsız değişkeni aldı (varsayılan eski değer; benzetim kodunun davranışı aynı) ve `14_h3.R` limitleri geçirir.
- **Sonuç:** Yeniden koşuda uyarı yok; LR = 1855,9; Monte Carlo p ve pratik önem sonucu değişmedi (0,6468; SS_fazla = 0). İlk koşunun çıktıları kaydedilmedi (üzerine yazıldı); yalnız bu not ve sayılar kalır.
- **Kilit:** Değişen iki dosyanın yeni SHA-256 değerleri `output/kod_kilidi/SHA256SUMS_kod_kilidi_ek_S18.txt` içinde; ilk mühür git geçmişinde (`kilit-korluk-oncesi`) durur.
- **Onay:** kullanıcı (17.12.2026; "Daha çok iterasyonla yeniden koştur").

### S-19 · 10–18 zinciri gerçek veride tamamlandı (17.12.2026)
- **Ne yapıldı:** Kod kilidinden (S-16, S-18 eki) sonra 10–18 betikleri gerçek veride koşturuldu (11–14 önce, 10, 14b, 15, 16 aynı anda, sonra 17 ve 18; hepsi Mac'te, hepsi rc = 0). Süreler: 10 = 2 sn, 15 = 4 sn, 16 = 7 sn, 14b = 931 sn, 17 = 1 sn, 18 = 32 sn. Doğrulayıcı kararlar `output/17_evren/` içinde; her sayı ilgili betik ve klasörden gelir.
- **Sapma:** yalnız S-18 (14_h3 optimizasyon limitleri). Çoklu evren (17b) yapılmadı (S-14).
- **Dil:** Kararlar "gösterilemedi / sonuç belirsiz" diliyle yazılır; "kanıtlandı" denmez.

### S-20 · D-10 B duyarlılık analizi (KEŞİFSEL, veri görüldükten sonra) — PLAN, KULLANICI ONAYI BEKLİYOR; henüz kodlanmadı ve koşmadı (17.12.2026)
- **Gerekçe:** 09 çıktısında doğrulama serilerinin iç dilim z²'si 0,806 ve kapsaması %98,8 (keşifte 1,049 ve %95,7); Ek-1 K1 ve K3 de doğrulamada aralıkların geniş olduğunu gösterdi. Olası neden D-10 B: doğrulama serilerinin eğilim sapmaları (u_i, v_s) her çekilişte önselden çekilir, keşif serileri kendi sonsallarını kullanır; tahmin SD'si büyür, z² küçülür, z² testlerinin (H_A, H1-z², H2-z²) gücü düşebilir. Yan sohbetin önerisi, kullanıcı "Evet, planını önce yazıp kayda geçir" dedi.
- **Statü:** doğrulayıcı kararları DEĞİŞTİRMEZ. Ana sonuç `output/09_suzgec_z`, `11`–`17` aynen kalır. Sonuçlar "veri görüldükten sonra yapılmış keşifsel duyarlılık" diye etiketlenir ve yan yana raporlanır. Kilitli betiklere dokunulmaz; yeni betik ve yeni çıktı klasörü.
- **Yöntem (sabit; sonuca bakmadan yazıldı):**
  1. Yalnız eğitimde gözlemi olmayan (doğrulama) seriler etkilenir; keşif serileri aynen kalır. Dondurulmuş sonsalın üst parametreleri (delta_g, s_u, s_v, düzey ve ölçüm parametreleri) her çekilişte değişmez.
  2. Her doğrulama serisi için, o çekilişte, seri eğilimi τ² = s_u² + s_v² önselli yaklaşık normal koşullu sonsal çekilir: önsel ortalaması delta_g; gözlem, serinin 2005–2016 verisinden en küçük kareler eğilimi (ampirik logit, binom örnekleme varyansı) ve onun varyansıdır. Çekiliş başına bir tane çekilir (ortalama değil), böylece belirsizlik korunur. Ülke ve seri ayrıştırması yapılmaz; toplam seri eğilimi tek terim olarak çekilir.
  3. 2017–2025 verisi hiçbir yerde kestirimde kullanılmaz (yalnız ≤ 2016).
  4. 09 mantığı aynı süzgeçle yeniden koşar (200 çekiliş × 1000 parçacık, tohum karması aynı); çıktı `output/09b_d10b_duyarlilik/`.
  5. Aynı dosyalarla, aynı kurallarla yalnız z² tabanlı analizler tekrarlanır: 11 (H_A birincil Chow ve kapsama), 12 (H1-z²), 13 (H2-z²). Logit testleri bu girdiye bağlı değildir, tekrarlanmaz.
- **Raporlama:** iç dilim ve test dönemi ort. z² ve kapsama (ana ve duyarlılık yan yana); H_A, H1-z², H2-z² ham p, ATT/β ve aralıkları. Ana kararlar değişmiş ya da değişmemiş olarak yazılır; Holm ailesi yeniden kurulmaz. Sonuç ne olursa olsun makalede "D-10 B seçimi z² testlerinin gücünü etkilemiş olabilir; duyarlılık analizi (veri görüldükten sonra) şöyle gösterdi" biçiminde yazılır.
- **Sınırlılık:** seçilen kestirim yöntemi (yaklaşık normal koşullu sonsal) tek bir seçimdir; başka bir kestirim farklı sonuç verebilir. Sonuçlara bakıp yöntem değiştirilmez.
- **Maliyet:** kod ≈ 1–2 saat, koşu ≈ 15–20 dk, Mac. Bulut gerekmez.
- **Onay:** BEKLİYOR (kullanıcı yalnız planı yazmamı istedi; kodlama ve çalıştırma ayrı onay).

### S-20 · SONUÇ (17.12.2026; kullanıcı onayı: "Onayla, kodla ve koştur")
- **Ne yapıldı:** Plan aynen uygulandı. `scripts/09b_d10b_duyarlilik.R` (SHA-256 `00faff91b460…`; yapay veride sınandı) gerçek veride koştu (60 sn; aynı 200 çekiliş); sonra z² tabanlı 11, 12, 13 aynı kurallarla yeni girdiyle tekrarlandı. Çıktılar: `output/09b_d10b_duyarlilik/`, `output/11b_d10b/`, `output/12b_d10b/`, `output/13b_d10b/`. Statü: veri görüldükten sonra yapılmış KEŞİFSEL duyarlılık; ana kararlar ve Holm ailesi değişmedi.
- **Sonuç (ana → duyarlılık):**
  - Doğrulama iç dilim ort. z² 0,806 → 0,790; kapsama %98,8 → %98,6. Test dönemi z² 0,937 → 0,936; kapsama %96,6 → %96,6. Keşif aynen. **Aralıkların geniş olması D-10 B kestiriminden kaynaklanmıyor görünüyor**; kestirimi seriye özgü verilerle değiştirmek z²'yi pratikte oynatmadı.
  - H_A (T = 2019): β 0,070 → 0,077, ham p 0,0522 → 0,0317, Holm p 0,104 → 0,063; T = 2020: 0,487 → 0,426. Kapsama (≥T) %97,6 aynı. "Bozuldu" kararı ikisinde de sağlanmaz (Holm p ≥ 0,05 ve kapsama ≥ %93). Karar: bozulma gösterilemedi (değişmedi).
  - H1-z²: ATT −0,030 → −0,028, ham p 0,610 → 0,638; öncül TOST yine geçmedi. Karar değişmedi. H1-logit aynı (girdi z'ye bağlı değil).
  - H2-z²: ham p 0,951 → 0,955; geri dönüş p 0,906 → 0,903. Karar değişmedi. H2-logit aynı.
- **Yorum:** Ana z² sonuçları D-10 B tasarım seçimine duyarlı değil; ana sonuç bu yönde güçlendi. Doğrulamada aralıkların geniş kalması (Ek-1 K1 ve K3) başka bir nedenden geliyor olabilir (açıklama aranmadı; gerekirse ayrı sorulur). Makalede veri görüldükten sonra yapılan keşifsel duyarlılık olarak yazılır.

### S-21 · İkincil testlerin Benjamini–Hochberg düzeltmesi (17.12.2026)
- **Dayanak:** Ön kayıt Bölüm 12: ikincil düzey için BH. 17'de bu adım yoktu; `scripts/17c_ikincil_bh.R` (SHA-256 `45a3666699a0…`) eklendi. Yan sohbetin önerisi; kullanıcı onayı: "1 · İkincil aile BH" (17.12.2026).
- **Aile (p'lere bakılmadan kural olarak sabit; 12 test):** H2 ikincilleri (`ikincil_hastane_farki`, `…_yalniz_dogrudan_21`, `…_agirliksiz_sinif`, `ikincil_ortak_nabiz_ITS`) × {z², logit} = 8; H1 kohort etkileri (`att_k2019`, `att_k2020`) × {z², logit} = 4. p = tek yönlü p_tek. Karara girmez, Holm ailesi etkilenmez.
- **Sonuç (`output/17c_ikincil_bh/`):** BH q < 0,05 olan 4 test: ortak nabız ITS z² (p 0,0035; q 0,016), hastane farkı ağırlıksız sınıf logit (p 0,0036; q 0,016), hastane farkı logit (p 0,0041; q 0,016), hastane farkı yalnız doğrudan 21 grup logit (p 0,0125; q 0,037). Diğer 8 test q ≥ 0,56. Hastane farkının z² karşılıkları anlamsız (q ≥ 0,56).
- **Yorum sınırı:** Birincil H2 kararı değişmez ("etki gösterilemedi · sonuç belirsiz"). İkincil sonuçlar "verilerle uyumlu" diye yazılır, nedensel ifade kurulmaz; ikincil olduğu ve ana H2 testi sonuçsuz olduğu belirtilir. Eşdeğerlik önerisi (etki için) yapılmadı: ön kayıtta etki için sınır tanımlı değil.

### S-22 · Claude Duet: post hoc kalibrasyon tanısı ve etki büyüklüğü (17.12.2026; KÖRLÜK AÇILDIKTAN SONRA, ÖN KAYIT DIŞI)
- **Yapan:** Claude Duet. Kullanıcı onayları: "Başla" (kalibrasyon planı, 03:11), "Etki büyüklüğüne bak" (03:16), "bütün yaptıklarını duet yaptı olarak işaretle main branchte pushla" (03:21).
- **Statü:** Post hoc, keşifsel. Hiçbir ön kayıtlı karar, Ek-1 kuralı (K1–K6) ya da Holm/BH ailesi değişmez. K3 başarısız kalır. Kilitli betiklere dokunulmadı; yeni betikler Python ile yazıldı (bu ortamda R yok), çünkü yalnız moment kestirimi ve mevcut çıktıların okunması gerekiyordu.
- **1. Kalibrasyon (K3) tanısı** — `scripts/19_posthoc_kalibrasyon.py` → `output/19_posthoc_kalibrasyon/`. Ham ATLAS dosyasının SHA-256'sı `data/raw/SHA256SUMS.txt` ile eşleşti; K3 birebir yeniden üretildi (SS 0,820, kapsama %97,3, n 7.436).
  - Doğrulama yarısı kendi 2011–2016 sabitleriyle (makalenin tasarımı): SS 1,08, kapsama %93,8. Ters aktarım (doğrulama sabitleri → keşif): SS 1,33, %89,2.
  - 200 rastgele 15/15 bölünmede aktarım: ortalama SS 1,02 (%5–95: 0,86–1,17); ön kayıtlı bölünmenin 0,82'si bölünmelerin %0,5'i kadar düşük.
  - Neden: ülke başına fazla değişkenlik birkaç kat farklı (medyan φ 2011–2016: doğrulama 0,58, keşif 1,20); bölünme bölge ve büyüklüğe göre tabakalıydı, değişkenliğe göre değil. S-20'de açık bırakılan "doğrulamada aralıkların geniş olmasının başka bir nedeni" sorusuna yanıt olarak önerilir; E1 2015–2016 z² (doğrulama 0,81, keşif 1,05) aynı yöne işaret eder (E1 yeniden koşulmadı).
  - Ülke başına büzülmeli çarpan kararsız (ters yönde SS 1,52); önerilmez.
- **2. Etki büyüklüğü** — `scripts/20_posthoc_etki_buyuklugu.py` → `output/20_posthoc_etki_buyuklugu/`.
  - H2 (10 puan aşırı ölüm başına; GA'lar `output/13_h2`'nin ön kayıtlı çıktısı): z² −0,15 (%95 GA −0,35 – 0,04); odds oranı 1,05 (0,97–1,15). Post hoc MDE (%80 güç, tek yönlü α 0,05 / 0,01): z² 0,22 / 0,32; OR 1,10 / 1,15.
  - H3: gözlenen eğim SS 0,078, ayrışmasız 1.600 benzetim dünyasının hepsinden küçük (en küçük 0,086) → fazla ayrışma sınırlanamıyor. LR, 8 koşulun 4'ünde (kompozisyon var) boş dağılımın %95'ini aşıyor (MC p 0,005–0,65); ön kayıtlı temkinli kural en büyüğünü alır. Güç benzetimi yapılmadı.
- **Dil:** "Verilerle uyumlu" denir; "kanıtlandı" denmez. Makalede "post hoc, after unblinding" diye etiketlenir.

### S-23 · S-22'nin (Claude Duet, Python) R'de bağımsız yeniden üretimi — PLAN (17.12.2026)
- **Gerekçe:** S-22 sayıları Python'da, makale kestiricilerinin yeniden yazılmış bir sürümüyle üretildi. Kullanıcı R'de yeniden üretilip kayda geçmesini onayladı ("Evet"). Amaç sayıların bağımsız ikinci bir uygulamayla doğrulanması; yeni bir analiz değil.
- **Statü:** post hoc, keşifsel (S-22 ile aynı); hiçbir karar değişmez.
- **Yöntem (sonuca bakmadan sabit):** `R/kopru_makale_yontemi.R` işlevleri (14b'deki K3 ile birebir aynı kod: `degisimler`, `N_moment`, `tek_sabit_z`, `tek_sabit_ozet`). Sabitler: grubun 2011–2016 iki uçlu 1–3 yıllık değişimleri; değerlendirme: iki ucu 2017–2025, 1–6 yıllık değişimler.
  - R1: K3 yeniden üretimi (keşif sabitleri → doğrulama). R2: doğrulama kendi sabitleriyle. R3: keşif kendi sabitleriyle. R4: doğrulama sabitleri → keşif.
  - R5: 200 rastgele 15/15 bölünme (Lihtenştayn dışarıda; 30 ülke; tohum 20261223; Duet'ten bağımsız tohum), her bölünmede ilk yarının sabitleri ikinci yarıya: SS ve kapsama dağılımı; ön kayıtlı bölünmenin SS'sinin yüzdelik sırası.
  - R6: H2 MDE (%80 güç, tek yönlü α 0,05 ve 0,01; t dağılımı, Satterthwaite df; `output/13_h2/01_h2_varyantlar.csv`).
- **Karşılaştırma ölçütü:** R1–R4 ve R6 Duet ile aynı tanımlarla aynı veriden olduğu için yuvarlama düzeyinde eşleşmeli; R5 farklı tohumla benzer dağılım vermeli.
- **Betik:** `scripts/21_s22_r_yeniden_uretim.R`; çıktı `output/21_s22_r_yeniden_uretim/`.

### S-23 · SONUÇ: S-22'nin R'de yeniden üretimi (17.12.2026)
- **Betik:** `scripts/21_s22_r_yeniden_uretim.R` (SHA-256 `c7d3e8039f48…`; yapay veride sınandı; 14b'nin K3 kodu). Çıktı: `output/21_s22_r_yeniden_uretim/`.
- **Uygulama ayrıntısı (ilk gerçek koşu NaN hatasıyla durunca, sonuçlar görülmeden eklendi):** bir türün moment sabiti N ≤ 0 çıkarsa o tür "kestirilemedi" sayılır, değişimleri SS ve kapsamadan çıkar, düşen sayı raporlanır.
- **Eşleşenler:** K3 yeniden üretimi birebir (SS 0,820, %97,3, n 7.436); keşif kendi sabitleriyle birebir (1,023, %94,1). H2 MDE birebir (%80 güç; z² 0,224 / 0,322, OR 1,10 / 1,15; α 0,05 / 0,01). Rastgele bölünmeler benzer: 200 bölünmede aktarım ort. SS 1,01 (%5–95: 0,84–1,17); kendi sabitleriyle ort. 1,01 (0,94–1,09).
- **Eşleşmeyenler (S-22 düzeltilmeli):**
  1. Doğrulama grubunda *S. pneumoniae*'nin 2011–2016 sabiti negatif (N = −1.841; o türde örneklemenin ötesinde değişkenlik ölçülmüyor). S-22 bu negatif sabiti hesapta tuttu: 51 değişimde z tanımsız (SS'den sessizce düştü), kalan 368'de varyans küçülüp z şişti (tür SS 2,16). Doğru işlemle doğrulama kendi sabitleriyle **SS 0,99, kapsama %95,3** (n 7.017; 419 değişim kestirilemedi), S-22'deki 1,08 / %93,8 değil. Ters yön (doğrulama sabitleri → keşif) **1,22 / %90,8** (402 düştü), 1,33 / %89,2 değil.
  2. Ön kayıtlı bölünmenin yüzdelik sırası: R'de 200 bölünmenin 8'i ≤ 0,82 (**%4**); S-22'deki %0,5 (en düşük %1) tutmuyor. Fark tohumdan ve S-22'nin Lihtenştayn'ı karıştırmasından da gelebilir; her iki koşu da "alışılmadık düşük, ama aşırı uç değil" ile uyumlu.
- **Yorum:** S-22'nin ana sonucu güçlenerek tutar: doğrulama ülkeleri kendi önceki yıllarının sabitleriyle hedef aralıkta (SS 0,85–1,20, kapsama %91–97) kalibredir; K3'ün başarısızlığı sabitlerin ülke grupları arasında aktarılmasından geliyor. Makaleye girecek sayılar S-23'tekilerdir. Alternatif işlem (negatif sabiti "fazla değişkenlik yok", yani yalnız binom varyansı saymak) hesaplanmadı.

### S-24 · Ç-23: makale sayılarının bağımsız yeniden hesabı (İP-11) — PLAN (17.12.2026)
- **Dayanak:** Revizyon Planı İP-11 (`kaynak-paket/earsdeg/01_Revizyon_Plani_v1.md`): hedef sayılar ve toleranslar orada önceden yazılı (sayımlar birebir; yüzdeler ± 0,1 puan; N ve β ± %1; GA'lar tohuma bağlı, ayrı değerlendirilir). CLAUDE.md kural 2'nin koşulu sağlandı (bütün doğrulayıcı sonuçlar S-19'da kayıtlı). Kullanıcı onayı: "evet Ç-23'ü başlat".
- **Girdi:** Yalnız makalenin Yöntem bölümü ve ek dosyası (S1–S5, Ek Tablo S8'in dondurulmuş sabitleri). Makalenin analiz kodu verilmez; yalnız uyuşmazlık çıkarsa bakılır ve bu kayda yazılır.
- **Kod:** `R/kopru_makale_yontemi.R` (Ç-13'te keşif verisinde sınandı) + yeni `scripts/22_c23_yeniden_hesap.R`; çıktı `output/22_c23/B23_yeniden_hesap.csv` (`sayi_adi`, `makale_degeri`, `R_degeri`, `fark`, `tolerans`, `sonuc`).
- **Analiz kümesi belirsizliği:** Verimizde 31 ülke ve 26 grup var; makale 30 ülke ve 25 grup diyor (Revizyon Planı: "hangi grup farklı, bilinmiyor"). Ülke: AB/AEA 30 (Birleşik Krallık dışarıda; Lihtenştayn'ın 2017 öncesi verisi yok, bu "29 ülkenin 2017'ye kadar verisi vardı" ile uyumlu). Grup: önce 26 grupla hesaplanır; sayımlar tutmazsa her grubu tek tek çıkarıp sayımları eşleyen grup aranır, sonra makalenin kodundaki grup listesiyle teyit edilir. Bu eşleme hedef sayılara bakılarak yapıldığı için raporda açıkça yazılır.
- **Ek soru (kullanıcı):** 2017 sonrası β için metindeki iki aralık (1,68–2,44 ve 1,76–2,44) ve 2017 öncesi β için iki aralık (0,59–1,33 ve 0,56–1,28): kendi 2.000 yinelemeli ülke bootstrap'ımızla hangisine yakın olduğu ve makalenin sonuç dosyalarında hangi koşudan geldiği.

### S-24 · SONUÇ: Ç-23 (17.12.2026)
- **Betik:** `scripts/22_c23_yeniden_hesap.R` (SHA-256 `ecf435dbc062…`); çıktılar `output/22_c23/` (B23_yeniden_hesap.csv, B23_beta_ga.csv, RAPOR.md).
- **Sonuç:** İP-11'in 34 hedef sayısının hepsi önceden yazılı toleranslar içinde yeniden üretildi (korelasyon toleransı ± 0,01 İP-11'de yazılı değildi, betikte sabitlendi).
- **Makalenin koduna bakılan yerler (yalnız uyuşmazlık için, plan gereği):** analiz kümesi (dışarıda kalan ülke Kıbrıs, grup *S. pneumoniae* penisilin; ilk denemede Birleşik Krallık sanılmıştı, sayımlar tutmadı) ve dondurulmuş sabitlerin yuvarlanmamış değerleri (`prereg46.py`, NS). Eğilimden sonraki yön tanımı ek dosya S9'dan alındı (kod gerekmedi).
- **β aralıkları:** makaledeki iki aralık farklı bootstrap koşularından (200, 300, 2.000 yineleme). R (2.000): öncesi 0,58–1,30, sonrası 1,71–2,42, fark 0,71–1,58. Öneri: metinde 2.000 yinelemeli `rv62.E4` aralıkları her yerde; Tablo 1'e not.
- **Bölüm B notu:** Bölüm B 31 ülke (Kıbrıs dahil, Lihtenştayn dışarıda), A bölümü 30 ülke (Kıbrıs dışarıda, Lihtenştayn dahil); birleşik makalede yazılmalı.

### S-25 · Rapor 7 taslağı ve bir yorum düzeltmesi (17.12.2026)
- **Rapor 7:** `raporlar/rapor06/` (rapor.tex, rapor.pdf; 30 tablo `betik/tablolar.R` ile doğrudan çıktı dosyalarından üretildi). Kullanıcı isteği: önceki raporların özetleri, bütün sonuç verileri açıklamalı tablolarla, betimsel "ne gösterdi" bölümü.
- **Yorum düzeltmesi (sonuç değil):** `11_bozulma` Giacomini–Rossi istatistiği bütün yıllarda negatif; kayıp farkı L = model hatası − naif hata olduğundan bu, modelin naif tahminden daha iyi olduğunu gösterir (2017–2022'de biten pencerelerde |GR| > 3,01). Betiğin "göreli performans değişti" etiketi yönü belirtmiyordu; notlar/47 ve önceki sohbet özetlerindeki "birincil Chow testiyle ayrışıyor" yorumu yanlıştı, düzeltildi. Betik kilitli olduğu için değiştirilmedi.

### S-26 · Kapanış: Rapor 6 güncellemesi, bulut temizliği, depo denetimi (17.12.2026)
- **Rapor 6 (`raporlar/rapor05/`, commit `a5cfb48`):** İlk sürümde `[DOLDURULACAK]` bırakılan hakem istekleri mevcut çıktılarla dolduruldu (az kümede I. tip hata, H3 eşiği, gerçek veride eşiklere göre karar kararlılığı, körlük öncesi kayıt dökümü); kaynakçanın 23 künyesi Crossref, Statistics Canada ve JSTOR'da doğrulandı. Kapsama ve z² eşik ızgarasının benzetimde ölçülmesi **yapılmadı**: körlük öncesi kayda yazılmamıştı; yapılırsa körlük sonrası keşifsel analiz olur. Yeni test, benzetim ya da model koşusu yapılmadı.
- **Bulut temizliği (kullanıcı onayı: "silineceklerimizi silelim veri kaybı olmasın"):**
  - Azure: `rg-amr-benzetim` kaynak grubu (kayıt deposu, depolama hesabı, Container Apps ortamı ve işi, log çalışma alanları) ve Azure'un kendiliğinden açtığı `NetworkWatcherRG` silindi; abonelikte 0 kaynak kaldı. Abonelik 16.12.2026'dan beri salt-okunurdu (U-09); depolama hesabının içi okunamadı, ancak oradaki 48 Stan uyumu kapanmadan önce yerel diske ve git'e alınmıştı (U-09); 140 dondurulmuş uyumun hepsi `output/08_benzetim/stan_uyumlar/` altında git'te.
  - Kaggle: `amr-stan-inputs` veri seti ve 5 not defteri silindi. Önce indirildi: veri setinin 5 dosyasının dördü depodaki dosyalarla bayt düzeyinde aynı, `benzetim_veri_uret.R`'nin o sürümü git geçmişinde (`7c8e1de`); 5 başlatıcı `cloud/kaggle_kernels/` altına alındı.
  - AWS (`eu-north-1`): anahtar çifti `amr-run4-ed25519` ve güvenlik grubu `amr-run4-ssh-sg` silindi; başka kaynak yok (us-east-1 hesap politikasıyla kapalı). Vultr: SSH anahtarı silindi. Linode, GCP (`teori1453`) ve Modal'da kaynak kalmamıştı.
- **Depo denetimi:** GitHub'dan temiz klon; gizli ya da üçüncü taraf dosya yok; kod kilidi ek listesi (S-18) ve çıktı klasörlerinin SHA-256 listeleri uydu (istisnalar README'de açıklandı); 71 R dosyası ayrıştı, Python betikleri derlendi. `scripts/08f_h1_kalibrasyon_kesfi.R`'deki sabit yerel yol `getwd()` ile değiştirildi (kod kilidi dışı; hesap değişmez).
- **Git dışı veri:** Sentetik ham benzetim dalları (`output/08_benzetim/ana_run4_raw/` ve pilot ham klasörleri, D-16 A gereği git dışı) GitHub sürümü `arastirma-sonu`'na ek olarak kondu (`benzetim_ham_dallar.tar.gz`, SHA-256 `6abf40957c8e7edfeb871a653e6b71cff521370cf329020b6387ea25c9b66ffe`). Ham veri, dış ham dosyalar ve `kaynak-paket/` gizlilik gereği yalnız yerel diskte kalır.
- **Onay:** kullanıcı (17.12.2026; "projeye son commiti atıp kapatalım").

### S-27 · Makalenin B bölümü eklenmiş hali (17.12.2026; kapanış sonrası)
- **Ne yapıldı:** Makalenin İngilizce çalışma kopyasına ve ek dosyasına B bölümünün sonuçları izlenen değişiklik olarak işlendi (`scripts/23_makale_ekli.py`): Rapor 7'nin önerilen metinleri A–H, notlar/43 madde 1–7, yeni Bulgular paragrafı (H_A, H1, H2, H3), ek dosyada Supplementary Methods S8, Tablo S10–S14, Text S4–S5. Yazara kalan kararlar (başlık, özet, analiz kümesi, β aralıkları, araç beyanı) yorum olarak bırakıldı.
- **Çıktılar:** `kaynak-paket/earsdeg/06_bolumB_ekli/` (gönderilmemiş makale; git dışı), değişiklik listesi `00_DEGISIKLIKLER.md`.
- **Türkçe kopyalar (aynı gün, kullanıcı: "Evet"):** Aynı değişiklikler Türkçe inceleme kopyalarına (makale ve ek dosya) aynı yerlere işlendi; betik iki dilli hale getirildi, İngilizce çıktı metni değişmedi (karşılaştırıldı).
- **Temel halk sağlığı mesajı (aynı gün, kullanıcı isteği):** Araştırmacının özetinden verinin desteklediği kısımlar iki yanıta eklendi (EN ve TR); "ölçüm hatası" ve "düzensiz raporlama" açıklamaları, veriyle desteklenmediği için eklenmedi.
- **Özet'teki araç cümlesi (aynı gün, kullanıcı: "... Kaldır", "Tr bolum b temizi duzelticez"):** Türkçe makalenin Özet'indeki yapay zekâ cümlesi izlenen silme olarak kaldırıldı ve temiz sürüm yeniden üretildi; tam beyan Yöntem'de kaldı. İngilizce makaleye dokunulmadı.
- **Fosforlu temiz sürüm (aynı gün, kullanıcı: "bizim beraber yaptıklarımızı sarı fosforluyla çiz... açıklama yazma"):** Türkçe makale ve ek dosyanın temiz sürümlerinde B bölümü eklemelerinin tamamı sarı vurgulu; yorumlar ve açıklama yok (`scripts/23b_fosforlu_temiz.py`). Vurgulu metin izlenen eklemelerle karakter karakter aynı (makale 9.082, ek 14.060 karakter). İzli sürümler değişmedi.
- **Yeni test ya da hesap yok;** sayılar kayıtlı çıktılardan ve Rapor 6–7'den. Word dosyaları şema ve izlenen değişiklik denetiminden geçti.
- **Onay:** kullanıcı (17.12.2026; "makalenin ekli halini bizim raporlara göre verir misin").

### S-28 · Makalenin B bölümü odaklı yeniden kurgusu (17.12.2026; kapanış sonrası)
- **İstek:** "ek yap, sözcük sınırını korumaya odaklan. eklenen araştırmanın makaledeki yerini arttır ve odak noktası olarak daha belirle. makalede infografik kullan ve daha doğal dil ile ilerlesin. geri kalanları grafiklerle sağla rapor 7 deki gibi". Plan `notlar/48`; kararlar: başlığa B, özet yeniden, bulgular konu konu ("ikisinin de en kayda değer yanlarını al"), plan onaylandı.
- **Ne yapıldı:** `scripts/24_makale_sekiller.R` (infografik + üç şekil, kayıtlı çıktılardan; ham SHA-256 denetimi geçti), `scripts/24_makale_odakli.py` ve `scripts/tr_icerik_24.py` (EN ve TR metin). Çıktılar `kaynak-paket/earsdeg/07_bolumB_odakli/` (git dışı).
- **Sözcük:** ana metin (EN) 2.773 (özgün 3.450; sınır ≈ 3.500), özet 235, ana metinde 6 öge.
- **Yeni test ya da hesap yok;** bütün sayılar özgün makaleden ve Rapor 6–7 çıktılarından. Sekiz Word dosyası şema denetiminden geçti.

### S-29 · Keşif–doğrulama tek hikâyesi ve kriz çerçevesi (17.12.2026; kapanış sonrası)
- **İstek:** yan sohbetten üç iletim (tek hikâye: keşif ve doğrulama; kriz çerçevesi; uzunluk, 15 ülke, açık ön kayıt). Yan sohbet onayı kullanıcıya doğrudan soruldu; kullanıcı: "Uygula, metin yerelde kalsın". Depo görünürlüğü kullanıcı kararıyla açık (PUBLIC) kalıyor.
- **Ne yapıldı:** "Part A/B" etiketi yalnız Yöntem'de bir kez; metin "bütün ülkeler / ayrılmış ülkeler". Bulgular'da "Kriz modeli bozdu mu?" (üç bulgu), aralıklar bölümü genişlik yorumuyla; Tartışma ve Sonuç kriz çerçevesiyle. Taslak notu (ilk satır) çıkarıldı. Model ayarları cümlesi S-06/S-07 ile doğrulandı (yalnız keşif yarısının 2005–2014 eğitim yılları ve 2015–2016 iç dilimi). "Kilitli sınamalardan sonra iki yarı birlikte" cümlesi post hoc bölünme analizine (S-22/S-23) dayanır. Açık ön kayıt: GitHub PublicEvent 08.12.2026, ön kayıt kilidi 10.12.2026; bağlantı anonim değerlendirme için metinde verilmedi.
- **Dil sınırı:** "bozmadı" yerine "bozulduğu gösterilemedi / bozulmadı (kapsama %97,6)"; "kör tekrarlandı" yerine "analist körken ve kurallar kilitliyken tekrarlandı"; "COVID etkisi var" yazılmadı.
- **Sözcük:** ana metin (EN) 3.071, özet 250, halk sağlığı mesajı 193; ana metinde 6 öge.
- **Gizlilik:** makale metni içeren `scripts/tr_icerik_24.py` git'ten çıkarıldı; metin artık `kaynak-paket/earsdeg/07_bolumB_odakli/icerik_24.py` (git dışı). Önceki commit'lerde makale metni geçmişte duruyor (`scripts/23_makale_ekli.py`, eski `scripts/tr_icerik_24.py`, `notlar/48`).
- **Yeni test ya da hesap yok.**
- **Düzeltme (aynı gün, yan sohbet incelemesi; kullanıcı yan sohbette "Evet, ilet"):** İngilizce özette kısaltma sırasında giren aşırı iddia ("confirmed no effect") düzeltildi: "did not confirm an effect" (Türkçe özet zaten "doğrulamadı"). Özet 242 sözcüğe indirildi (etiketler dahil, boşluğa göre). Bulgular'da standart değişikliği paragrafına "keşifsel bir analizde" eklendi (H1, S-11). Sözcük: ana metin (EN) 3.075.
- **Notlar/43–44'ten dört ek (aynı gün; kullanıcı doğrudan: "Dördü + yan cümle"):** (1) güç: H1 logit 0,92, H2 logit 0,89, H2 z² 0,71 (`output/08_benzetim/rapor/09b_bolum43_guc_karari.csv`); beş testlik Holm ailesinin yanlış alarmı %3,6–5,6 (`01_tip1_hata_ve_icc.csv`, `fwer_holm5_05`; notlar/44'teki %6,2 üst ucu dört testlik aileye ait); (2) H1 kuralının benzetimden önce yazıldığı ve ayarlı kritik değer düzeltmesinin güç kaybıyla reddedildiği (S-11, `10_h1_kalibrasyon_kesfi.txt`); (3) 2019 karbapenem kohortu (`output/12_h1/02_kontrastlar.csv`: att_k2019, ilk_yil_2019; logitte yalnız *P. aeruginosa*); (4) logit öncül TOST (en geniş %90 GA 0,096 < 0,31; notlar/43 7.4); yan cümle: körlük öncesi ikinci göz (notlar/44) ve 4.000/4.000 tekrar. Ana metin (EN) 3.250 sözcük.

