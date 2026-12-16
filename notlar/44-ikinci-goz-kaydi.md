# İkinci göz incelemesi kaydı (körlük öncesi)

- **İnceleyen:** Kaplan (ikinci göz; sorumlu yazarın yetki devriyle, N-01 / N-07)
- **Tarih:** 16.12.2026
- **Durum:** Tamamlandı (16.12.2026, inceleyenin sohbetteki onayı: "tamamdır yeterli").
- **Körlük:** Doğrulama grubu (15 ülke) ve 2017–2025 verisi kapalı. Bu kayıt körlüğün açılması için onay **değildir**; o onay ayrıca ve açılış anında verilir.

## 1. İncelenen belgeler

| Belge | Ne için |
|---|---|
| `output/08_benzetim/rapor/` (08e, 15 dosya; özet `05_benzetim_ozet.md`) | Benzetim sonuçları |
| `output/sapmalar.md` S-10, S-11, U-10, U-11, U-12 | Körlük öncesi kayıtlar |
| `notlar/41-run4-isletim-notu.md` | Run 4 işletim olayları ve bitiş doğrulaması |
| `scripts/08f_h1_kalibrasyon_kesfi.R` → `rapor/10_h1_kalibrasyon_kesfi.txt` | Reddedilen düzeltme seçeneği |
| `notlar/43-makaleye-eklenecekler.md` | Makaleye taşınacak bulgular |

## 2. Bulgular ve değerlendirme

**2.1 Hesabın bütünlüğü.** 4.000 / 4.000 tekrar; eksik, bozuk ya da boş sonuç yok (birincil testlerde NA 0 / 576.000). İki ayar biçimi ve iki işlemci türü sonuçlarda ≤ 10⁻¹² fark yaratır; çıkarımı etkilemez (`notlar/41`).
→ Değerlendirme: yeterli.

**2.2 Yanlış alarm (etki yokken "etki var").**
- İkinci soru (COVID): temiz boş hücrelerde bantta ya da altında.
- Birinci soru (standart değişikliği), COVID varken: %20–56 → önceden bağlanmış kural uygulandı, birinci soru keşifsel (S-11 Karar 1). Ayarlı kritik değer denendi, güç kaybı nedeniyle reddedildi. COVID yoğunluklu ek model duyarlılık analizi olarak kilitlendi (S-11 Karar 2).
- Birinci soru, COVID yokken: %5,4–9,0. Temiz boş hücrelerde 16 benzersiz hücreden 7'si bant dışında: 6'sı birinci sorunun testlerinde bandın üstünde, 1'i ikinci sorunun z² ölçüsünde bandın biraz altında (%3,3; temkinli).
- Kompozisyon olayları varken: 16 benzersiz hücreden 13'ü bant dışında; birinci soru yukarıda (ortalama %7,4–9,4), ikinci soru aşağıda (ortalama %3,2–3,5; temkinli). Birinci soru zaten keşifsel; ikinci sorunun bu koşulda temkinli olması yanlış alarmı artırmaz.
- Beş testlik düzeltilmiş aile: toplam yanlış alarm %3,6–6,2.
- Not: Gerçek veride birinci sorunun yapay olarak küçük p-değerleri, düzeltme ailesinde diğer testlerin eşiğini gevşetebilir; hiçbir testin kendi yanlış alarmı %5'i aşmaz. Aile değiştirilmez; makalede tek cümle.
→ Değerlendirme: birinci sorunun keşifsel kalması gerekli ve yeterli; ikinci soru sağlıklı.

**2.3 Güç.** Ön kayıttaki eşik (her soru için en az bir ölçüde orta etkiye karşı güç ≥ 0,80, α = 0,01): birinci soru 0,92; ikinci soru 0,89 ve 0,71 → kural sağlandı, pahalı yol (Bölüm 4.3) tetiklenmedi.
→ Değerlendirme: yeterli.

**2.4 Benzetim tasarımının zayıflıkları.**
- Tekrarlar arası benzerlik: en büyük ICC 0,087; 0,05'i aşan dört satırın hepsi birinci sorunun COVID'li hücrelerinde. En kötü durumda 1.000 tekrar ≈ 357 bağımsız tekrar değerinde. Sınırlılık olarak raporlanır (S-10).
- Zor uyan modeller dışarıda bırakılınca en büyük fark 3,8 puan (birinci sorunun COVID'li hücresinde, %58 → %54); diğer yerlerde ≤ 1,3 puan.
- Birinci sorunun z² ölçüsünde öncül eşdeğerlik koşulu benzetimde hiç sağlanmadı; sınırlılık olarak yazılır.
→ Değerlendirme: uyarı işaretleri birinci sorunun COVID'li hücrelerinde toplanıyor; orası zaten keşifsel.

**2.5 Düzeltilen kayıt hatası.** 08e özetindeki çift sayım (boş hücrelerde iki zamanlama aynı veri) düzeltildi: "32 satırdan 14 / 26" → "16 hücreden 7 / 13". Hiçbir oran değişmedi (commit `6f4c5ac`).

## 3. Sonuç

- [x] İkinci göz incelemesi tamamlandı; yukarıdaki bulgular ve kararlar onaylandı.
- [ ] İtiraz / düzeltme isteği: yok.

## 4. Körlük açılmadan önce kalan adımlar (bu kayıttan bağımsız)

1. Üçüncü soru için küçük benzetim (ayrı çalıştırma onayıyla).
2. Köprü ve Ek-1 keşif betikleri; kilit kaydı S-12.
3. 09–18 analiz betiklerinin yazılması, sentetik veride sınanması (S-11 ek modeli `12_h1.R` içinde).
4. Kod kilidi ve son kontrol.
