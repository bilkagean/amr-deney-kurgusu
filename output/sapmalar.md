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

## Kilit sonrası uygulama notları (sapma değil)

### U-01 · Temel modelin Stan yazılışı (11.12.2026)
- Ön kayıt Bölüm 5.1'deki model, `stan/temel_model_v5h.stan` yazılışıyla kestirilecek (`notlar/32`, M-1; kullanıcının onayı).
- Model, önseller ve yakınsama kuralı değişmedi. Değişen yalnız hesaplanış:
  - (μ, v_s) Kalman süzgeciyle integre ediliyor;
  - Student-t, normal–gama karışımı olarak ve ağırlıkları standartlaştırılarak yazılıyor;
  - θ veriden ön koşullandırılıyor.
- Ön kaydın dönüşümsüz yazılışıyla (`stan/temel_model.stan`) aynı sonsal dağılımı verdiği yapay veride gösterildi (`notlar/32` Bölüm 6.3; `output/06h_hiz_olcumu/05_denklik_ozeti.txt`).
