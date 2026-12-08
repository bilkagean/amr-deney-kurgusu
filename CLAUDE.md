# Çalışma kuralları (AMR deney kurgusu, R)

## Kullanıcının kuralları
1. Kullanıcıya sormadan hiçbir test ya da analiz çalıştırılmaz. Her adım önce açıklanır, onay alınır.
2. `kaynak-paket/` içindeki önceki hesaplar, sonuçlar, raporlar ve makale sayıları geçersiz sayılır; kullanılmaz, karşılaştırma için de alınmaz. Analiz `data/raw/` içindeki ham veriden baştan yapılır.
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
