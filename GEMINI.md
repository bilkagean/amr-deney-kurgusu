# Çalışma kuralları (AMR deney kurgusu, R)

## Kullanıcının kuralları
1. Kullanıcıya sormadan hiçbir test ya da analiz çalıştırılmaz. Her adım önce açıklanır, onay alınır.
2. `kaynak-paket/` içindeki makalenin yöntem bölümleri ve önceden kilitlenmiş protokol eşikleri okunabilir ve kullanılabilir. Makalenin sayısal sonuçları (Özet, Bulgular, tablo ve şekillerdeki sayılar) Bölüm B'nin bütün doğrulayıcı sonuçları üretilip kaydedilene kadar hiçbir hesapta, karşılaştırmada ya da öneride kullanılmaz. Ondan sonra yalnız bağımsız yeniden hesap (Ç-23) ve karşılaştırma için açılır. *(Güncelleme: 16.12.2026, `D-01 B` / `N-09 A`, `U-10`.)*
3. Esas belgeler iki tanedir ve sonuna kadar sadık kalınır:
   - `rehberler/01-ANA-istatistiksel-cikarim-rehberi.pdf` (İstatistiksel Çıkarım Rehberi, "B" atıfları)
   - `rehberler/02-ANA-deney-kurgusu-rehberi.pdf` (AMR deney kurgusu rehberi, "K1–K12", Aşama 0–4)
   Diğer belgeler (03 R kılavuzu, 04 rehber uygulaması, 05 Ek 1 veri önbilgileri) eşlikçidir. Rehberle çelişen bir öneri varsa uygulanmaz; kullanıcıya sorulur.
4. Her adım git'e kaydedilir ve GitHub'a gönderilir.

## R kılavuzundaki kurallar (03, "Claude Code için çalışma düzeni")
1. `data/raw/` ve `00-onkayit/` klasörlerine yazılmaz; ham dosyaların SHA-256 özetleri (`data/raw/SHA256SUMS.txt`) her çalışmada kontrol edilir.
2. Yalnız `00-onkayit/on_kayit.md`'de yazılı hipotezler, testler, α ve karar kuralları uygulanır. Sapma gerekiyorsa durulur ve sorulur; sapma `output/sapmalar.md`'ye gerekçesiyle yazılır.
3. Her betik `set.seed` ile başlar; tohum ve paket sürümleri çıktıya yazılır.
4. Doğrulama yarısının ülkelerine (K1) Aşama 3 ve benzetim bitmeden dokunulmaz.
5. Raporda her sayının hangi betik ve hangi çıktı dosyasından geldiği yazılır.
6. "Kanıtlandı" değil, "verilerle uyumlu ve rakip açıklamalar dışlandı" denir.

## Gizlilik
`kaynak-paket/` (gönderilmemiş makale) ve `data/raw/` (üçüncü taraf veri) git'e eklenmez. Depo özeldir (private).

## Devralan ajan için ek kurallar (11.12.2026)
Bu dosya `CLAUDE.md`'nin birebir kopyasıdır; yukarıdaki kuralların hepsi aynen geçerlidir. Ek olarak:
1. **Başlamadan önce okunacaklar:** `notlar/34-devir-notu.md` (son durum, açık kararlar, sıradaki adım), `on-kayit/on_kayit.md` (kilitli ön kayıt, 1.0), `output/sapmalar.md` (kayıtlı sapmalar ve uygulama notları).
2. **Kararlar yalnız kullanıcının açık seçimiyle kaydedilir.** "Notlara ekle" ya da "deneyelim" bir karar değildir; seçenekler sunulur, kullanıcı açıkça seçince kaydedilir.
3. **Doğrulama verisi (K1):** `data/derived/` altındaki tablolar doğrulama ülkelerinin ve 2017–2025'in verisini de içerir. Bu dosyalar doğrudan açılmaz; yalnız körlük denetimi olan betiklerle okunur (ör. `R/veri_kesif.R`). Doğrulama verisi ancak benzetim (8. adım) bittikten sonra ve kullanıcının onayıyla açılır.
4. **Aynı anda tek ajan:** Bu klasöre aynı anda yalnız bir ajan yazar.
5. **İkinci göz:** Doğrulama verisinin açılmasından (9. adım) ve ön kayda dokunan her değişiklikten önce kullanıcıdan ikinci bir gözden geçirme istenir.
6. Kilitten sonra ön kayıttan her ayrılış Bölüm 15'teki usulle yapılır (dur, sor, `output/sapmalar.md`'ye yaz). Model değişmeden yalnız hesaplanış değişiyorsa "uygulama notu" (U-…) olarak yazılır.
