# Makale Sahibine Gönderilecek E-posta Taslağı

**Konu:** EARS-Net Doğrulama Çalışması (Bölüm B) — Körlük Açılışı ve Ana Sonuçlar Özeti

Merhaba Hocam,

Beklettiğim için kusura bakmayın; körlük açılışından sonra yalnızca birincil testleri değil, `Ek-1` tekrar kurallarını, ikincil aile Benjamini–Hochberg (BH) düzeltmelerini ve duyarlılık denetimlerini (`D-10 B` dahil) eksiksiz tamamlayıp net bir tabloyla dönmek istedim.

Bağımsız 15 doğrulama ülkesinde elde edilen tablo hem makalenizin ana bulgularını güçlü biçimde destekliyor hem de önemli yöntemsel sonuçlar veriyor:

1. **Makalenin çekirdek bulguları (ve $\beta$ sıçraması) bağımsız doğrulama setinde doğrulandı (`Ek-1`):** Ön kayıtlı 7 tekrar kuralının 5'i (`K2, K4a, K4b, K5, K6`) daha önce hiç görülmemiş 15 doğrulama ülkesinde geçti. Özellikle makalede kör olmayan analiz olarak kalan **2017 sonrası $\beta$ üssü artışı**, doğrulama grubunda da **1,12'den 1,90'a** yükseldi (fark **+0,77**, %95 GA: `+0,05 / +1,59`). Binom aralık kapsaması (`%65,6`), bantlar arası kapsama farkı (`+3,3` puan), tür içi birlikte hareket (`r = 0,517` vs. türler arası `0,034`) ve 5 yıllık eğilimlerin zayıf öngörü gücü (`%58,2`) birebir yinelendi. Yalnız `K1` (`%98,7`) ve `K3` (`sd = 0,820`) fazla geniş kaldı; bunun nedeni kurada görece daha istikrarlı Batı/Kuzey/Orta Avrupa ülkelerinin doğrulamaya düşmesi (keşif grubunda `K1` `%95,1` ve `K3` `sd = 1,023` ile tam kalibre).
2. **Logit durum-uzay modeli 2017–2025'te bozulmadı (`H_A`):** Makalenin `p(1−p)` modelinde düzeyler arası kalibrasyon kaybına yol açan $\beta \approx 2$ rejimi, logit ölçeğinde sabit varyansa karşılık geldiği için, bizim logit ölçekli temel modelimiz bu değişimi doğal olarak soğurdu (`T = 2019` Holm `p = 0,104`, `T = 2020` Holm `p = 0,487`, kapsama `%97,6`, ort. `z² = 0,937`).
3. **COVID-19 etkisi (H2) genel değil, hastane patojenlerine özgü ve geçici nabız biçiminde:** Beş birincil Holm testinin hiçbiri `%5` eşiğini geçmedi (`H2-logit` ham `p = 0,088`, Holm `p = 0,438`). Ancak 12 testlik ikincil BH ailesinde `q < 0,05` ile geçen 4 testin 4'ü de H2'de: COVID aşırı ölüm yoğunluğu **hastane kaynaklı patojenlerde seçici logit artışı** yaratıyor (`β = +0,0055`, `p = 0,0041`, `q_BH = 0,0164`; alternatif iki sınıflamada da `q_BH = 0,0164` ve `0,0375`). Ayrıca `z²`'de 2020–2021 ortak nabzı anlamlı (`+0,220`, `q_BH = 0,0164`); yıllık `z²` yalnız 2020'de `1,099`'a sıçrayıp 2022–2025'te `0,65–0,75` bandına geri dönüyor. GLASS dış tekrarında da H2-logit pozitif (`p = 0,030`).
4. **İki güçlü metodolojik katkı (`H1` ve `H3`) + veri uyumu:**
   - **H1 (EUCAST):** Körlük açılmadan önce yapılan 96.000 tekrarlı benzetim, 2020 aminoglikozit değişikliği ile COVID'in çakışması nedeniyle sıfır etki altında `%20–56` yanlış alarm oluştuğunu gösterdi (kural gereği keşifsel raporlandı). Gerçek veride logit kestirimi hipotezin tersi yönde küçük ve tutarlı bir düşüşe işaret ediyor (`ATT = −0,139`, %95 GA: `−0,221 / −0,058`, `OR ≈ 0,87`; keşifsel).
   - **H3 (Ayrışma):** Standart asimptotik GLMM LRT'si `LR = 1.855,9` (`p < 0,001`) ile yanıltıcı biçimde ayrışma gösterirken, benzetimle ayarlı Monte Carlo testi (`p = 0,647`, `SS_fazla = 0`) bunun rastgele yürüyüşten doğan bir sahte pozitif olduğunu ortaya koydu (gerçek veride 15 aday vs. ayrışmasız benzetim ortancası 33).
   - **ATLAS–GLASS uyumu:** 21 ülke / 1.002 eşleşmede `Lin CCC = 0,976` (ort. fark `0,009`, `±0,1` eşdeğer).

### Özet Sonuç Tablosu (Doğrulama Grubu, 15 Ülke)

| Alan / Test | Statü | Ana Kestirim (%95 GA / Ölçü) | p / q Değeri | Karar / Yorum |
|---|---|---|---|---|
| `Ek-1` · K2, K4a, K4b, K5, K6 | Ön kayıtlı tekrar | $\beta: 1,12 \to 1,90$ (`+0,77`; `0,05–1,59`), binom `%65,6` | 5/7 kural geçti | Makalenin ana bulguları ve $\beta$ artışı doğrulandı |
| `H_A` · Model bozulması (`T=2019, 2020`) | Ön koşul (Holm) | Ort. `z² = 0,937`, kapsama `%97,6` | Holm `p = 0,104` / `0,487` | Logit durum-uzay modeli bozulmadı |
| `H1` / `H2` / `H3` · 5 birincil test | Birincil (Holm) | `H2-logit` ham `p = 0,088`; diğerleri `p > 0,60` | Holm `p ≥ 0,438` | Birincil ailede etki gösterilemedi |
| `H2` · Hastane patojenleri × COVID (logit) | İkincil (BH, 12 test) | `β = +0,0055` (`SE = 0,0015`, 3 sınıflamada sağlam) | `p = 0,0041`, **`q_BH = 0,0164`** | Seçici hastane patojeni artışı |
| `H2` · 2020–2021 ortak nabız (ITS, `z²`) | İkincil (BH, 12 test) | `+0,220` (`SE = 0,070`; 2020 `z² = 1,099`) | `p = 0,0035`, **`q_BH = 0,0164`** | Kalıcı bozulma değil, geçici 2020 nabzı |
| `H3` · GLMM ayrışma (MC ayarlı) | Doğrulayıcı (Holm) | `LR = 1.855,9`, `SS_fazla = 0,000` (15 vs. 33 aday) | `p_MC = 0,647` | Asimptotik `p < 0,001` yanılsaması elendi |
| `H1` · EUCAST değişikliği (logit) | Keşifsel (`S-11`) | `ATT = −0,139` (`−0,221 / −0,058`, `OR ≈ 0,87`) | Tek yönlü `p = 0,998` | Beklenenin tersi yönde kayma; tanımlanabilirlik sınırı |

Ek olarak doğrulama sonuçlarının Eurosurveillance sözcük sınırları (Özet ≤ 250, Ana metin ≤ 3.500) içinde işlendiği EN/TR makale ve ek dosya taslaklarını (`Makale_EN_dogrulama_ekli.docx`, `Makale_TR_dogrulama_ekli.docx`, `Ek_Dosya_EN_dogrulama_ekli.docx`, `Ek_Dosya_TR_dogrulama_ekli.docx`) ekte iletiyorum.

Uygun olduğunuzda hem bu bulguların makale metnine yansımasını hem de ek tabloyu kısaca üzerinden geçebiliriz.

Saygılarımla,  
Bilgekaan
