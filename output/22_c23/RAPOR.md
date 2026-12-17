# Ç-23 · Makale sayılarının bağımsız yeniden hesabı (İP-11) — 17.12.2026

**Betik:** `scripts/22_c23_yeniden_hesap.R` (R; kestiriciler `R/kopru_makale_yontemi.R`). **Çıktılar:** `B23_yeniden_hesap.csv`, `B23_beta_ga.csv`. Kayıt: `output/sapmalar.md` S-24.

## Sonuç
İP-11'in bütün hedef sayıları (34 sayı) önceden yazılı toleranslar içinde yeniden üretildi: sayımlar birebir (13.347 değişim, 538 seri, 29 ülke; 14.320; 8.737; 612; 583; 214), yüzdeler ± 0,1 puan içinde, N ve β ± %1 içinde, korelasyonlar ± 0,01 içinde.

## Uyuşmazlıklar ve çözümleri (makalenin koduna yalnız bunlar için bakıldı)
1. **Analiz kümesi.** Makale "30 ülke, 25 grup" diyor ama hangilerinin dışarıda kaldığını yazmıyor. Kod: dışarıda kalan ülke **Kıbrıs** (`config/included_regions_official.txt`; Birleşik Krallık ve Lihtenştayn dahil), dışarıda kalan grup *S. pneumoniae* penisilin (`plateau.py`, `PRIMARY_EXCLUDE`). **Makaleye öneri:** Yöntem'de iki dışlama ve gerekçesi yazılmalı.
2. **Eğilimden sonraki yön (%56,4 ve %51,2).** İlk hesapta %55,6 / %50,2 çıktı; Ek Tablo S9'un tanımı (değişimi sıfır olan seriler dışarıda; beklenen pay anlamlı seriler içinden) uygulanınca %56,40 / %51,15. Kod gerekmedi; ek dosyada yazılı.

## β güven aralıkları (kullanıcının sorusu)
Makalede üç ayrı bootstrap koşusu var (`expected/ms_numbers.json`):
| Kaynak | Yineleme | 2017 öncesi | 2017 sonrası | Fark | Makalede nerede |
|---|---|---|---|---|---|
| `xr` (explore_r2.py, keşifsel) | 200 | 0,59–1,33 | 1,69–2,42 | — | "2017 yılına kadar değişkenlik" paragrafı (0,59–1,33) |
| `o46.R2` (protokol 46'nın testi) | 300 | — | 1,76–2,44 | — | Tablo 1 |
| `rv62.E4` (protokol 62, ortak ülke örneklemi) | 2.000 | 0,56–1,28 | 1,68–2,44 | 0,70–1,61 | "Varyansın biçimi" bölümü, Özet (fark) |
| **Bu yeniden hesap (R, ülke bootstrap)** | 2.000 | **0,58–1,30** | **1,71–2,42** | **0,71–1,58** | — |

**Öneri:** Yöntem "2017 öncesi ve sonrası β için 2.000 yineleme kullanıldı" diyor; bu yüzden metnin her yerinde `rv62.E4` aralıkları kullanılmalı (öncesi 0,56–1,28; sonrası 1,68–2,44; fark 0,70–1,61). "2017 yılına kadar" paragrafındaki 0,59–1,33 (200 yinelemeli keşifsel koşu) 0,56–1,28 olmalı. Tablo 1'in kendi notu "aralıklar protokollerin hesapladığı aralıklardır" dediği için 1,76–2,44 orada savunulabilir, ama nota "300 yineleme; metindeki 2.000 yinelemeli aralık 1,68–2,44" diye bir yarım cümle eklenmeli. R aralıkları üç koşunun da bootstrap gürültüsü içinde (± 0,03).

## Bölüm B için not
Bölüm B (ön kayıt) 31 ülkeyle çalıştı: Kıbrıs dahil (keşif yarısında), Lihtenştayn bölme dışı. Makalenin A bölümü Kıbrıs'ı dışarıda bırakıp Lihtenştayn'ı alıyor. Birleşik makalede iki bölümün ülke kümeleri farklı olduğu açıkça yazılmalı.
