# Hız ölçümü: temel model ve benzetimin gerçek yükü

*10–11.12.2026 · Kullanıcının isteğiyle ("bizim modele benzer bir test verisi üret ve lokalde çalıştırıp ne kadar sürecek görelim"). **Yalnız yapay veri** kullanıldı; gerçek ATLAS ya da GLASS verisi okunmadı.*

## 1. Ne yapıldı?

- **Model:** `stan/temel_model.stan`, ön kayıt Bölüm 5.1'in modeli. Eğilim terimli hiyerarşik binom yerel düzey; Student-t geçici hata; grup başına hiyerarşik varyanslar; *Acinetobacter* varyansları Gram-negatiflerin ortalaması. Bu kod 7. adımda da kullanılacak.
- **Betik:** `scripts/06h_hiz_olcumu.R` (tohum 20261215).
- **Yapay veri:**
  - Ön kayıttaki yapıda: 26 grup; ülkeler grupların yaklaşık %95'ini raporluyor; *Acinetobacter* 2012'de başlıyor; %3 eksik hücre; 2005–2025.
  - Parametre değerleri uydurma ama makul büyüklükte; N log-normal, medyan 150.
- **Uyum:** ön kayıttaki ayarlar: 4 zincir × 1000 ısınma + 1000 örnek, eğitim 2005–2014.
- **Parçacık süzgeci:** Bölüm 5.2'deki gibi, 1000 parçacık, 2005–2025. 20 çekilişte ölçüldü, 200'e doğrusal ölçeklendi; 4 çekirdekte doğrusal hızlandığı görüldü.
- **Makine:** Apple M3 (4 performans + 4 verimlilik çekirdeği), 16 GB. Zincirler performans çekirdeklerinde koştu.

## 2. Sonuçlar (`output/06h_hiz_olcumu/01_olcumler.csv`)

| | 15 ülke (374 seri) | 30 ülke (747 seri) |
|---|---|---|
| Uyumun duvar süresi (4 zincir paralel) | 4,4 dk | 12,2 dk |
| Uyumun çekirdek-saniyesi | 1.017 | 2.594 |
| Süzgeç, 200 çekiliş, çekirdek-saniye | 427 | 822 |
| **Bir tekrarın toplamı** | **1.444 çekirdek-sn (24 dk)** | **3.416 çekirdek-sn (57 dk)** |
| Uyumun çıktı dosyası | 352 MB | 694 MB |
| Iraksama | 2 / 4000 | **267 / 4000 (%7)** |
| En büyük R̂ (üst parametreler) | 1,058 | 1,038 |
| En küçük ESS (üst parametreler) | 85 | 56 |

**Tekrar başına ortalama** (hücrelerin yarısı 15, yarısı 30 ülke): 2.430 çekirdek-saniye, yani **40,5 çekirdek-dakika**. Bunun %74'ü uyum, %26'sı süzgeç.

## 3. Benzetimin toplam yükü (96 hücre × 1000 tekrar)

**Toplam ≈ 64.800 çekirdek-saat** (M3 performans çekirdeği hızında).

Buluttaki bir sanal çekirdeğin (vCPU) M3 performans çekirdeğinden ne kadar yavaş olduğu ölçülmedi. Aşağıda üç senaryo var: aynı hız, 1,5 kat yavaş, 2 kat yavaş.

| Çekirdek | Aynı hız | 1,5 kat yavaş | 2 kat yavaş |
|---|---|---|---|
| 32 | 84 gün | 127 gün | 169 gün |
| 200 | 13,5 gün | 20 gün | 27 gün |
| 360 | 7,5 gün | 11 gün | 15 gün |

Bu sayılara henüz eklenmemiş olanlar:
- **Yakınsama yedeği:** Gerçek veride ön kayıttaki yakınsama kuralı geçilmezse adapt_delta 0,95 ve 2000 + 2000 yineleme devreye girer. Bu, uyum kısmını kabaca 2–3 katına çıkarır.
- **Güç yetmezse:** eğitim 2000'den başlatılıp benzetim tekrarlanır (Bölüm 4.3).
- **H3 ayarının yanlış alarm benzetimi** (Karar 4.11).

**Maliyet.** Fiyatı Google'ın fiyat sayfasından doğrulamadım. Ama 65–130 bin vCPU-saat, ₺2.990'lık kredinin çok üstünde.

**Karşılaştırma.** Yan oturumun tahmini 480–670 çekirdek-saatti; gerçek yük bunun yaklaşık 100 katı. O ölçüm tek serilik küçük bir deneme modeliyle yapılmıştı (`notlar/21`, 11.1).

## 4. İkinci bulgu: yakınsama

Model, kendi yapısından üretilmiş yapay veride bile ön kayıttaki yakınsama kuralını geçmedi: R̂ < 1,01, ESS > 400, ıraksama 0 şartlarının hiçbiri tutmadı. 30 ülkede ıraksama %7. Bu, örnekleyicinin modelin bazı bölgelerinde zorlandığını gösteriyor.

Muhtemel kaynaklar (doğrulanmadı):
- Student-t geçici hatanın her hücre için ayrı gizli değişken olması;
- σ_η ile σ_ε'nin birbirinden ayrılmasının zorluğu;
- hiyerarşik varyans katmanındaki huni biçimi.

Bu, 7. adımda gerçek keşif verisinde de görülürse, ön kayıttaki model düzeltme döngüsü (Bölüm 5.4, `notlar/27` 1.2 A) devreye girer. Ama sorun benzetimin maliyetini de doğrudan etkiliyor: daha iyi parametrelenmiş bir model hem daha hızlı örnekler hem daha az yineleme ister.

## 5. Yükü azaltmanın yolları (karar değil; tartışma için)

| Yol | Ne kazandırır | Bedeli / risk |
|---|---|---|
| **a. Modelin yeniden parametrelenmesi** | Yakınsama sorunu çözülürse uyum hızlanabilir; ağaç derinliği ve ıraksama azalır. Kazanç ölçülmeden bilinmez | Model değişmez, yalnız yazılışı değişir; ön kayda uygun kalır. Önce bu denenmeli |
| **b. Süzgecin C++'a taşınması** (Rcpp) | Süzgeç payı %26; 10 kat hızlanırsa toplamda yaklaşık %23 kazanç | Ek kod ve doğrulama; ön kayıt değişmez |
| **c. Hücre başına tekrarın azaltılması** (1000 → 250) | 4 kat kazanç | Monte Carlo hata payı büyür: I. tip hata için ±1,4 puandan ±2,8 puana. Ön kayıttan sapma |
| **d. Kesirli faktöriyel tasarım** | Hücre sayısı 96'dan 24–48'e iner | Bazı etkileşimler kestirilemez. Rehber "hücre sayısı çoksa önce 2^k tarama" diyor. Ön kayıttan sapma |
| **e. Benzetimde frekansçı model, Bayesçi model ile kalibrasyon** (Paket 5'te reddedilen 5.2A) | Yüzlerce kat kazanç: Kalman süzgeci saniyeler sürer | Benzetim birincil Bayesçi modelle değil "aynı yapıdaki" modelle yapılır; bir kalibrasyon alt benzetimi gerekir. Kullanıcının 5.2B kararından sapma |
| **f. Benzetimde süzgecin daha az çekilişle yapılması** (200 → 50) | Süzgeç payında 4 kat; toplamda yaklaşık %20 | z'nin tahmin dağılımı daha gürültülü |

Önerim, sıralı ilerlemek:
1. Önce **a**'yı yapalım: 7. adımın zaten bir parçası ve yakınsama kuralı için de gerekli.
2. Sonra **b**'yi.
3. Ardından yeniden ölçelim.

Ancak bu ikisinden sonra yük hâlâ çok büyükse c, d, e ya da f'yi konuşalım. Onlar ön kayıttan sapma olur ve senin kararını ister.
