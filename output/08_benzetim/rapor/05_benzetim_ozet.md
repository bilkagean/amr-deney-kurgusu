# 8. Adım (Benzetim) Özet Raporu

- **Üretim tarihi:** 2026-12-16 23:27:48 MSK
- **Kaynak betik:** `scripts/08e_benzetim_raporu.R` (tohum `20261216`)
- **Veri kapsamı:** `4000` dal / `96000` hücre-tekrar (`140` dondurulmuş Stan kalıbı; tam tasarım `96.000`)
- **CR2 yöntemi (`U-11`):** `woodbury` | **Paket sürümleri (`B7`):** `data.table=1.17.8; Rcpp=1.1.0; fixest=0.13.2; clubSandwich=0.6.1; did=2.1.2`
- **Birincil test NA sayısı (`A6-3`):** `0` / `576000`

## 1. I. Tip Hata, İki Yönlü `N-20 A` Bandı ve Holm FWER
- Temiz küresel boş hücrelerde (`standart = yok`, `covid = yok`, `kompozisyon = yok`; 4 birincil test): `16` benzersiz hücre (zamanlama boş hücrede çift sayılmaz) | İki yönlü `N-20 A` bandının dışında kalan: **`7`**
- Kompozisyon varken (`standart = yok`, `covid = yok`, `kompozisyon = var`; 4 birincil test): `16` benzersiz hücre | Bandın dışında kalan: **`13`**
- `H_A` bileşik kuralı (Holm + kapsama < %93; `standart = yok, covid = yok`): maks yanlış alarm = **`0.0660`**
- En büyük `ICC`: **`0.0866`** | `ICC > 0,05` satır sayısı: **`4`** (`S-10`: yeni Stan yapılmaz, sınırlılık olarak raporlanır)
- En küçük `R_eff` (`N / deff+`): **`356.5`** | Maks `deff`: **`2.805`**
- Küresel boş hücrelerde ortalama 4-test Holm FWER (`α = 0,05`): **`0.0561`** | 5-test tutarlı Holm FWER: **`0.0436`**

## 2. `L-01` (`N-05 A`) COVID Sızıntısı Kararı
- **Karar:** İKİ YANIT DA BANDI AŞTI -> H1 raporlanır ancak 'keşifsel' etiketlenir (N-05 A).
- *`D-08 B'` Notu:* Yapay veri üretecinde COVID hücrelerinde gerçekleşen $\Delta z^2$ etkisi ön kayıttaki değerden büyüktür (`06_gerceklesen_etki_tablosu.csv`).

## 3. Bölüm 4.3 Güç Kararı (`D-07a B`, `D-07b A`, `D-08 B'`, `N-06`)
- **Karar:** SAĞLANDI: Hem H1 hem H2 için en az bir birincil yanıtta orta etkiye karşı güç >= 0,80 (Bölüm 4.3 tetiklenmedi).
- `I = 15` ortalama güçler (`α = 0,01`): `H1-logit (orta)` = **`0.919`** (`p+TOST`: `0.398`) | `H1-z² (küçük ≈ 0,42)` = **`0.335`** (`p+TOST`: `0.000`) | `H1-z² (ön kayıt küçük 0,17)` = **ölçülmedi** | `H2-logit` = **`0.887`** | `H2-z²` = **`0.707`**
- Eksik öncül yıl (`k = -4,-3,-2` herhangi biri NA -> TOST geçmedi, `D-07a B`): `H1-z²` = `0` satır, `H1-logit` = `0` satır.

## 4. ATT Ağırlıkları (`D-13 A`) ve `d >= 3` Duyarlılığı (`D-18 C` + `S-10`)
- **`D-13 A` Ağırlık Notu:** `H1-z²` ATT hücre sayısıyla, `H1-logit` ATT kesinlik (WLS) ağırlığıyla hesaplanmıştır (ön kayıt Bölüm 7.2); ülke-eşit ağırlıklı duyarlılık gerçek doğrulamada ayrıca raporlanır.
- **`D-18 C` Duyarlılık (`d >= 3` hariç `122` özgün Stan vs tüm `140` Stan):** I. tip hata hücrelerindeki en büyük mutlak fark = **`0.0376`** (`07c_duyarlilik_d3_haric_tip1_fark.csv`).
- **`H3` Notu (`S-09` + `D-14 A`):** `H3` küresel GLMM ve `(q, k)` ayarı ayrı küçük benzetimde (`8 boş hücre × 200 tekrar`) yürütülür; `H3` gücü ölçülmez.

> **K1 Körlük ve İkinci Göz Notu (`N-07`):** Bu raporun tamamı sentetik verilerle üretilmiştir; doğrulama grubu (15 ülke) ve 2017–2025 verisi hâlâ kapalıdır. Körlük öncesi ikinci gözden geçirme Kaplan tarafından yapılır; sorumlu yazar sonradan gözden geçirir.
