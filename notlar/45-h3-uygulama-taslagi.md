# Üçüncü soru (H3) uygulama ayrıntıları (U1–U12)

16.12.2026 · Hazırlayan: Claude · Durum: **U1–U12 kullanıcı tarafından onaylandı (16.12.2026); sapmalar.md S-09 Ek 2** · K1 kapalı

Ön kayıt Bölüm 9, Paket 4 Karar 4.10–4.11 (A) ve Rehber 02 s. 17–18 kuralın çerçevesini veriyor, ama kodu yazmak için gereken birkaç işlem ayrıntısını tanımlamıyor. Aşağıdaki seçimler körlük açılmadan önce onaylanıp kayda (S-12 ya da S-09 eki) bağlanmalı; aynı kod hem küçük benzetimde hem gerçek analizde (`14_h3.R`) kullanılacak.

## Kesin olan (ön kayıtta yazılı)

- **Veri:** doğrulama grubu 15 ülke, *Acinetobacter*'siz 23 grup, 2005–2025; test dönemi eğimi (t − 2016)₊.
- **Toplu test:** binom GLMM, grup × yıl sabit etkileri (Avrupa ortak yörüngesi), seri rastgele kesişimi ve test dönemi eğimi, gözlem düzeyinde rastgele etki. H0: eğim varyansı = 0; LRT, χ² karışımı. Karar: Holm düzeltmeli p < 0,05 **ve** eğim SS × 8 ≥ 0,1 logit.
- **Tek tek:** büzdürülmüş eğim ya da kırılma sapması; Laney p′ ölçeği; seriler arasında BY (q); kalıcılık k yıl; metaveri (t−1, t, t+1); tür içi tutarlılık; sınıflar. Ayar ızgarası q ∈ {0,01; 0,05; 0,10} × k ∈ {2; 3}; ölçüt: ayrışmasız benzetimde dünya başına yanlış alarm ≤ %5 olan en duyarlı birleşim (D-14a C).

## Tanımlanmamış işlem ayrıntıları ve önerilen seçimler

| # | Konu | Önerilen seçim | Gerekçe | Alternatif |
|---|---|---|---|---|
| U1 | Toplu testte χ² karışımı | Tek varyans bileşeni için 50:50 karışım: p = ½·P(χ²₁ > LR) | Standart sonuç (sınırda parametre); rehberin "χ² karışımı" ifadesinin en yaygın biçimi | Benzetimle (parametrik bootstrap) p — çok pahalı |
| U2 | Büzdürülmüş eğim | Toplu testteki modelin seri eğimlerinin koşullu kipi (ampirik Bayes tahmini) ve koşullu SS'si; z = eğim / SS | Toplu testle aynı model; büzme küçük N'li serilerin uç değerlerini bastırır (Rehber 02 s. 17, madde 1) | Ayrı seri başına regresyon + elle büzme |
| U3 | "Laney p′ ölçeği" | Gözlem düzeyindeki rastgele etki aşırı yayılımı modellediği için U2'deki z zaten aşırı yayılıma göre ölçeklenmiş sayılır. Kırılma için: ortak yörüngeden standart artıklar, Laney σ_z (seri içi ardışık farkların ortalaması / 1,128) ile bölünür | Laney p′'nün özü: binom SH'yi aşırı yayılım çarpanıyla genişletmek | σ_z'yi bütün seriler için tek sayı almak |
| U4 | Bayesçi değişim noktası | Seri başına, test döneminde (2017–2024 arası olası kırılma yılı τ) Laney-ölçekli artıklarda tek ortalama kayması; τ için düz önsel, kayma için N(0, 1) önsel; τ'nun sonsal kipi kırılma yılı, o yıldaki kayma/SS → z | Rehberin "Bayesçi değişim noktası"na en sade uygun biçim; kapalı form, hızlı | Çok kırılmalı model; `bcp` paketi |
| U5 | Eğim ve kırılmanın birleştirilmesi | Seri başına p = min(p_eğim, p_kırılma) × 2 (Bonferroni, iki yol); sonra 345 seride BY, q | "eğim ya da kırılma" ifadesi; seri başına tek p ile BY'nin varsayımı korunur | İki yol için ayrı BY |
| U6 | İşaret yılı t | Kırılma yolunda τ; eğim yolunda test döneminde artığın eğim yönünde ilk kez 2σ'yı aştığı yıl | Kalıcılık ve metaveri elemesi bir başlangıç yılı ister | Eğim yolu için sabit t = 2017 |
| U7 | Kalıcılık | t+1 … t+k yıllarının hepsinde artık aynı yönde ve |r| > 2 (Laney 2σ). t + k > 2025 ise "değerlendirilemez": yanlış alarm sayımına girmez, ayrıca raporlanır | Ön kayıt metni birebir | — |
| U8 | Benzetimde "yanlış alarm" | Birincil: kalıcılık elemesinden geçen ve metaveri olayıyla (t−1, t, t+1'de benzetimdeki kompozisyon olayı) açıklanmayan işaret — yani gerçek analizde "epidemiyolojik aday" ya da "tanım adayı" olarak raporlanacak olan. İkincil: elemeden önceki bütün işaretler. Dünya başına (en az bir) ve seri başına oran (D-14a C) | Yanlış alarm, raporda "ayrışma adayı" diye sunulacak şeyin olasılığıdır; metaveri elemesi kuralın parçasıdır | Bütün işaretleri yanlış alarm saymak (çok daha tutucu) |
| U9 | Toplu testin yanlış alarmı | p < 0,05 ve p < 0,01 (Holm'un en katı basamağı) ayrı ayrı; ayrıca pratik önem eşiğiyle birlikte (SS × 8 ≥ 0,1) | Gerçek karar kuralı Holm sırasına bağlı; iki uç raporlanır | — |
| U10 | Benzetim koşulları | 15 ülke; aşırı yayılım (yüksek/düşük) × COVID (var/yok) × kompozisyon (var/yok) = 8 koşul; standart değişikliği yok; koşul başına 200 dünya | Kullanıcı önerisi onayladı (16.12) | — |
| U11 | Tohumlar | `60.000.000 + koşul × 10.000 + tekrar` (mevcut 3,1 M / 3,2 M / 5 M / 7 M / 8 M / 50 M aralıklarıyla çakışmaz) | Çakışmasız, belgelenebilir | Run 4 dünyalarını yeniden kullanmak |
| U12 | Üreteçte değişiklik | `uret_dogrulama_dunyasi()` dönüş listesine kompozisyon olay matrisi eklenir (yalnız döndürülür; rastgele sayı sırası değişmez, Run 4 dünyaları bit-birebir aynı kalır) | U8'deki metaveri elemesini benzetimde uygulamak için | — |

## Bilinen ön not

- Kompozisyon olayları benzetimde tek yıllık (ülke × yıl) şoklar; kalıcılık elemesi çoğunu eler. COVID 2020–2021'de ülkeye göre değişen şiddette, 2022'den sonra geri döner; kalıcılık elemesi bunları da büyük ölçüde elemeli. Benzetim bunu sayıyla gösterecek.
- R ortamında `glmmTMB` ile `TMB` arasında sürüm uyumsuzluğu uyarısı var; `renv` içinde yeniden kurulum gerekecek (paket sürümleri `renv.lock`'a yazılır).

## Sıra (onaydan sonra)

1. U1–U12 onayı ve kayda bağlanması.
2. `R/h3_yardimci.R` (işlevler) + `scripts/08g_h3_kucuk_benzetim.R` (aynı işlevlerle benzetim); ileride `14_h3.R` aynı işlevleri çağırır.
3. Yapay veride kısa deneme: 8 koşulun her birinde 1 dünya → süre ölçümü.
4. Makine ve maliyet planı → çalıştırma onayı → koşu → (q, k) seçimi → kayıt.
