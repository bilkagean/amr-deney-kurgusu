# Üçüncü soru (H3): benzetimle ayarlanmış karar kuralı (karma sürüm)

16.12.2026 · Hazırlayan: Claude · Durum: **kullanıcı onayladı (17.12.2026, "karma sürümü kaydet"); sapmalar.md S-09 Ek 3** · K1 kapalı
Dayanak: kullanıcı kararı "benzetimle ayarla" (B), 16.12.2026 ve yan sohbette aktarılan ifade: "gücü bilinmesin, doğrulayıcı olarak ayrışma olup olmadığına baksın, keşifsel olarak da ülkeleri isimlendirsin"; karma sürüm: toplu test bu taslağın B1'i, tek tek işaretleme yan sohbetin sade önerisi; deneme bulgusu S-09 Ek 2 (ayrışmasız 8 dünyanın hepsinde toplu test p ≈ 0, SS × 8 = 0,88–1,15; tek tek kuralda dünya başına 14–40 aday).

## Değişen tanım

**Ayrışma:** bir ülke–serinin Avrupa ortak yörüngesinden, temel modelin (`E1`, yerel düzey / rastgele yürüyüş) olağan dalgalanmasının açıklayamayacağı kadar ve kalıcı biçimde uzaklaşması. Ön kayıttaki "örnekleme hatası ve ortak aşırı yayılımın açıklayamayacağı" ölçütü, `E1`'in yıllık yeniliklerini (`sigma_eta`) de kapsayacak biçimde genişletilir. Bu bir sapmadır (benzetim sonucu görüldükten sonra, veri açılmadan önce); S-09 Ek 3 olarak yazılır.

## B1 · Toplu test (doğrulayıcı kalır)

- İstatistik ve model değişmez (U1: LRT, aynı iki GLMM).
- **p değeri:** Monte Carlo p = (1 + #{ayrışmasız dünyada LR ≥ gözlenen LR}) / (n + 1). Her koşulun 200 dünyası ayrı başvuru dağılımıdır; gerçek verideki aşırı yayılım, COVID ve kompozisyon durumu bilinmediği için **8 koşulun en büyük p'si** kullanılır (temkinli). En küçük ulaşılabilir p = 1/201 ≈ 0,005 < 0,01 (Holm'un en katı basamağı).
- **Pratik önem:** ön kayıttaki eşik (8 yılda 0,1 logit) olağan dalgalanmanın **fazlası** üzerinde uygulanır: SS_fazla = √max(SS_gözlenen² − SS_ayrışmasız,ortanca², 0); koşul SS_fazla × 8 ≥ 0,1. SS_ayrışmasız,ortanca, yine 8 koşulun en büyüğü alınır.
- Karar: Holm düzeltmeli Monte Carlo p < 0,05 **ve** pratik önem koşulu.

## B2 · Tek tek işaretleme (keşifsel kalır; ülke–seri–yıl isimlendirilir)

- Kural ön kayıttaki ve U2–U8'deki gibi, **sabit ayarla** uygulanır: ızgaranın en katı birleşimi **q = 0,01, k = 3**. Ayrışmasız benzetimde hiçbir birleşim "dünya başına yanlış alarm ≤ %5" ölçütünü sağlamadığı için ayar ölçütle seçilmez (deneme: en katı birleşimde bile dünya başına 14–40 aday); Monte Carlo seri ayarı yapılmaz.
- Raporda işaretlenen seriler ülke, grup ve başlangıç yılıyla "aday" olarak verilir; yanında **ayrışmasız benzetimde aynı kuralla dünya başına işaret sayısının dağılımı** (8 koşulun her biri için ortanca ve %5–%95 aralığı; ayrıca temkinli olarak en yüksek koşul) verilir. Okur, gerçek verideki aday sayısını olağan dünyada beklenen sayıyla karşılaştırabilir.
- Metaveri, tür içi tutarlılık ve sınıflar (epidemiyolojik / kompozisyon / tanım adayı / geçici) ön kayıttaki gibi.

## B3 · Gerçek analizde kullanım

- Başvuru dağılımları (8 koşul × LR ve eğim SS'si; ayrıca q = 0,01, k = 3 kuralıyla dünya başına işaret sayısı) benzetim bitince dondurulur, SHA-256 ile kayda bağlanır; `14_h3.R` bunları okur, yeniden üretmez.
- Ön kayıttaki sıra korunur: seçilen kural önce keşif grubunun test dönemine uygulanır (keşifsel), sonra doğrulamaya değiştirilmeden.

## Sınırlılıklar (raporda yazılır)

1. Ayar temel modelin (`E1`) doğru olmasına dayanır; `E1` olağan dalgalanmayı olduğundan büyük gösteriyorsa test gereğinden temkinli olur.
2. Gerçek bir ayrışmayı yakalama gücü bu benzetimde ölçülmez (ayrışmalı dünya üretilmez).
3. Monte Carlo p'nin çözünürlüğü 1/201; çok küçük p'ler ayırt edilemez.
4. Tek tek işaretlemenin yanlış alarmı kontrol altında değildir; adaylar yalnız olağan dünyadaki sayıyla karşılaştırmalı ve keşifsel olarak sunulur.

## Hesap planı (ayrı çalıştırma onayıyla)

- 8 koşul × 200 dünya = 1.600 dünya; dünya başına ≈ 45–70 sn (M3'te 8 paralel işte 67 sn ölçüldü; bulut çekirdeğinde benzer ya da biraz yavaş beklenir) → ≈ 20–30 çekirdek-saat.
- Kaynak (kullanıcı tercihi): AWS `eu-north-1` (kota 64 vCPU; ≈ $118 kredi) + Linode `eu-central` (≈ $100 promosyon kredisi) ≈ 124 çekirdek → hesap ≈ 10–15 dk; imaj kurulumu ve düzenle toplam ≈ 40–50 dk.
- İmaj: Run 4 imajına `TMB 1.9.27` + `glmmTMB 1.1.15.2` (yerel `renv` ile aynı sürüm) eklenir; ilk dünyalarda yerel deneme sonuçlarıyla karşılaştırılır (aynı tohum → LR farkı ≤ 1e-6 beklenir).
- Run 4 dersleri: otomatik güncelleme kapatılır; parametreler tek biçimde geçilir; işler gruplanarak dağıtılır, boşalan makine kuyruktan iş alır.
- Tahmini maliyet: kredilerden ≈ $3–6 (AWS saatlik fiyat bu taslakta doğrulanmadı); cepten $0.
