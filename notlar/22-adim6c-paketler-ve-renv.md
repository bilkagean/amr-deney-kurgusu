# 6c · R paketleri ve sürüm kilidi (`renv.lock`)

*Karar belgesi · 10.12.2026 · Hiçbir paket kurulmadı, hiçbir test ya da analiz yapılmadı.*

Bu belge için yalnız okuma yapıldı: R sürümü, kurulu paketlerin listesi, CmdStan sürümü ve CRAN'daki paket sürümleri (`available.packages`). Hiçbir dosya indirilmedi.

---

## 1. Terimler

| Terim | Anlamı |
|---|---|
| **CRAN** | R paketlerinin resmî deposu. Paketler oradan indirilir |
| **`renv`** | Projeye özel bir paket kütüphanesi kuran ve her paketin tam sürümünü `renv.lock` dosyasına yazan araç. Analiz yıllar sonra `renv::restore()` ile aynı sürümlerle yeniden kurulabilir (R kılavuzu, "Kurulum") |
| **Proje kütüphanesi / genel kütüphane** | Proje kütüphanesi yalnız bu klasörde geçerlidir. Genel kütüphane bilgisayardaki bütün R oturumlarınındır; şu an bütün paketler orada |
| **Bağımlılık** | Bir paketin çalışmak için ihtiyaç duyduğu başka paketler. Kurulumda kendiliğinden gelir |
| **Geliştirme sürümü (.9000)** | CRAN'dan değil, geliştiricinin deposundan kurulmuş ara sürüm. Sürüm kaydı belirsiz kalabilir |
| **CmdStan, cmdstanr** | Bayesçi modeli çalıştıran Stan programı ve onun R arayüzü |

---

## 2. Mevcut ortam

| Öğe | Durum |
|---|---|
| R | 4.5.1 (2025-06-13), Apple M3, 8 çekirdek, 16 GB |
| CmdStan | **2.40.0 kurulu** |
| cmdstanr | 0.9.0 kurulu (Stan'in kendi deposundan; CRAN'da yok) |
| `renv` | **Kurulu değil**; projede `renv.lock` yok |
| Şimdiye kadar kullanılan paketler | data.table 1.17.0, readxl 1.4.5, digest 0.6.37, knitr 1.50, ggplot2 3.5.2. 1.–6a. adımların bütün çıktıları bu sürümlerle üretildi |
| Geliştirme sürümleri | bayesplot 1.17.0.9000, loo 2.10.1.9000. CRAN'da 1.17.0 ve 2.10.1 var |

---

## 3. Gereken paketler: hangi karar için

Kurulu olmayanlar **kalın**. Liste, verilen kararlara göre çıkarıldı; her satırın karşısında onu gerektiren karar var.

| Paket (CRAN sürümü) | Ne için | Dayanak |
|---|---|---|
| **renv** 1.3.1 | Sürüm kilidi | R kılavuzu; `notlar/13` 6c |
| cmdstanr 0.9.0, CmdStan 2.40.0, posterior 1.8.1 | Bayesçi temel model, benzetim | K5; Paket 3 (3.2); Paket 5 (5.2B) |
| bayesplot, loo | Önsel ve sonsal öngörü kontrolü, model karşılaştırması | Paket 3 (3.2) |
| **glmmTMB** 1.1.15.2 | Beta-binom karma model (yardımcı temel model, "iyi model" yedeği); H3'ün rastgele eğimli GLMM'i | K5; Paket 3 (3.1); Paket 4 (4.10) |
| lme4 (kurulu) | H3 için ikinci kestirici, kontrol | Paket 4 (4.10) |
| **fixest** 0.14.2 | Sun–Abraham olay çalışması; ülke × yıl sabit etkileri | Paket 4 (4.3A) |
| **did** 2.5.1 | Callaway–Sant'Anna (duyarlılık) | Paket 4 (4.3A) |
| **clubSandwich** 0.7.1 | CR2 + Satterthwaite (birincil çıkarım) | Ek B; Paket 4 T6 |
| **sandwich** 3.1-3, **lmtest** 0.9-40 | HAC standart hata (Mincer-Zarnowitz) | "İyi model" kuralı (8.0) |
| **forecast** 9.0.2 | Diebold-Mariano (HLN düzeltmeli) | "İyi model" kuralı (8.0) |
| **strucchange** 1.6-0 | sup-Wald, CUSUM (ikincil bozulma testleri) | K7; 8.1 |
| **geepack** 1.3.13 | GEE duyarlılığı | Paket 5 T8 |
| nnet (R ile gelir) | I payı için multinom | Paket 4 T7 |
| **metafor** 5.2-1 | Tekrarda ortak etki, Cochran Q, I² | Paket 5 (5.7A) |
| **AMR** 3.1.0 | Liste 1'in bağımsız kontrolü (makinece okunur EUCAST kırılma noktaları) | L1 (`notlar/16`, Liste 1 yöntemi, madde 4) |
| future, future.apply (kurulu) | Benzetimi paralel çalıştırma | Paket 5 |
| data.table, readxl, digest, knitr, ggplot2 (kurulu) | Veri, SHA-256, rapor tabloları, grafikler | Bütün adımlar |

Bu 12 yeni paket bağımlılıklarıyla birlikte toplam 97 paket eder. Bunların **33'ü kurulu değil** ve CRAN'dan (`cloud.r-project.org`) indirilecek. Kesin indirme boyutu kurulum anında listelenir. Kaba tahmin, derlenmiş macOS paketleri için birkaç yüz MB.

**Elle yazılacaklar, paket gerekmez:** TOST (güven aralığından), Bland-Altman, Lin katsayısı, Laney p′, ampirik Bayes büzme, Kupiec ve Christoffersen testleri, χ² karışımlı LRT, permütasyon testleri, spesifikasyon eğrisi (data.table + ggplot2).

**Kurulması önerilmeyenler:**
- specr, multiverse: spesifikasyon eğrisi elle çizilebilir; ek bağımlılık gerekmez.
- TOSTER, DescTools: yalnız birkaç satırlık hesap için büyük paketler.
- Synth: sentetik kontrol isteğe bağlı ve keşifsel (Paket 4 T11); gerekirse sonra sorulur.
- eurostat: Eurostat verisi zaten indirildi (6a).

---

## 4. Senden beklenen kararlar

### Karar 6c.1 · `renv` nasıl kurulsun?

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | `renv` CRAN'dan kurulur. Proje kütüphanesi şimdiki genel kütüphaneden doldurulur: data.table 1.17.0 ve diğerleri **şimdiki sürümleriyle** kalır, böylece 1.–6a. adımların çıktıları aynı sürümlerle yeniden üretilebilir. Yeni paketler CRAN'ın güncel sürümüyle kurulur. bayesplot ve loo'nun geliştirme sürümleri yerine CRAN sürümleri (1.17.0, 2.10.1) konur. cmdstanr Stan deposundan gelir. CmdStan sürümü (2.40.0) `renv.lock`'un yanına ayrı bir dosyaya yazılır (renv CmdStan'i kaydetmez). Genel kütüphaneye dokunulmaz | Önceki çıktılar ile kilitli ortam aynı sürümleri kullanır. `renv.lock` tam ve yeniden kurulabilir |
| **B** | Bütün paketler CRAN'ın güncel sürümleriyle yeniden kurulur (data.table 1.18.6.1, ggplot2 4.0.5, …) | Güncel ortam. Ama önceki adımların çıktıları başka sürümlerle üretilmiş olur; o betikler yeniden çalıştırılıp SHA-256'ları karşılaştırılmalı |
| **C** | `renv` kurulmaz; genel kütüphanenin listesi bir dosyaya yazılır | R kılavuzuna aykırı; sürümler yeniden kurulamaz |

**Önerim: A.**

### Karar 6c.2 · Wild cluster bootstrap

**Durum.**
- T6 (Paket 4) wild cluster bootstrap'ı CR2'nin yanında duyarlılık olarak istiyor.
- Bunun bilinen R paketi `fwildclusterboot` **CRAN'dan kaldırılmış**; şu an yalnız geliştiricisinin kendi deposunda.

| | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | Elle yazılır: kısıtlı wild cluster bootstrap (WCR), Webb ağırlıkları (15 küme az olduğu için), 9 999 tekrar. **Doğrulama:** benzetimde etki yokken reddetme oranı %5 civarında mı (T4'ün kuralı), ve CR2'yle aynı yönde mi | CRAN dışı kaynak yok. Kod denetlenebilir. Doğrulaması benzetimin içinde |
| **B** | `fwildclusterboot` geliştiricinin deposundan (r-universe) kurulur | Hazır ve yaygın kullanılmış bir araç. Ama CRAN dışı ve bakımı durmuş bir paket; `renv` kaydı CRAN dışı kaynak içerir |
| **C** | Wild cluster bootstrap yapılmaz | T6'dan sapma; `output/sapmalar.md`'ye yazılır |

**Önerim: A.**

### Karar 6c.3 · Kurulum izni

Paket indirmek dosya indirmektir ve onayını gerektiriyor.

| | Ne yapılır |
|---|---|
| **A** | Yukarıdaki listeyi onaylarsın: `renv` ve Bölüm 3'teki 12 yeni paket, bağımlılıklarıyla (33 paket), yalnız CRAN'dan; cmdstanr Stan deposundan, zaten kurulu sürüm. Kurulum betiği (`scripts/06c_renv_kurulum.R`) önce sana gösterilir. Liste dışında bir şey gerekirse yeniden sorarım |
| **B** | Her paket için ayrı onay |

**Önerim: A.**

---

## 5. Kurulumdan sonra (her biri ayrıca onayınla)

1. **`AMR` paketiyle Liste 1'in bağımsız kontrolü.** EUCAST kırılma noktaları 2015–2025, yalnız belge verisi; direnç verisi yok. Uyuşmazlıkta EUCAST'in kendi tablosu esastır (L1).
2. Kilitte `renv.lock` ve CmdStan sürüm dosyası `on_kayit.md` ile birlikte kilitlenir (6e).

---

## 6. Karar formu

| # | Karar | A | B | C | Önerim | Seçimin |
|---|---|---|---|---|---|---|
| 6c.1 | `renv` kurulumu | Mevcut sürümler korunur, yeniler CRAN güncel, geliştirme sürümleri CRAN'a | Hepsi CRAN güncel | renv yok | **A** | [ ] A  [ ] B  [ ] C |
| 6c.2 | Wild cluster bootstrap | Elle yazılır, benzetimde doğrulanır | fwildclusterboot (CRAN dışı) | Yapılmaz | **A** | [ ] A  [ ] B  [ ] C |
| 6c.3 | Kurulum izni | Listeye tek onay; betik önce gösterilir | Her pakete ayrı onay | — | **A** | [ ] A  [ ] B |

---

## 7. Verilen kararlar (10.12.2026)

Kullanıcı ("Hepsi önerinle") üçünde de A'yı seçti:
- **6c.1** `renv` proje kütüphanesi; şimdiye kadar kullanılan paketler mevcut sürümleriyle (genel kütüphaneden kopyalanır), yeni paketler CRAN güncel, bayesplot ve loo CRAN sürümüne (1.17.0, 2.10.1). cmdstanr Stan deposundan. CmdStan sürümü ayrı dosyaya. Genel kütüphaneye dokunulmaz.
- **6c.2** Wild cluster bootstrap elle yazılır (WCR, Webb ağırlıkları, 9 999 tekrar); doğruluğu benzetimde sınanır.
- **6c.3** Listeye tek onay: `renv` + 12 yeni paket ve bağımlılıkları, yalnız CRAN'dan (cmdstanr Stan deposundan, kurulu sürüm). Kurulum betiği `scripts/06c_renv_kurulum.R` çalıştırılmadan önce kullanıcıya gösterilir.

---

## 8. Kurulumun sonucu (10.12.2026)

Betik: `scripts/06c_renv_kurulum.R` (tohum 20261211). Çıktılar: `renv.lock`, `renv/` (`activate.R`, `settings.json`; kütüphane git dışı), `.Rprofile`, `output/06c_ortam/` (`paketler.csv`, `cmdstan_surum.txt`, `99_oturum_06c.txt`, `SHA256SUMS_06c.txt`).

- **Sonuç:** proje kütüphanesinde 123 paket; `renv.lock`'ta 131 paket (R 4.5.1; R ile gelen önerilen paketler dahil). `renv::status()`: "No issues found". CmdStan 2.40.0 (`~/.cmdstan/cmdstan-2.40.0`), cmdstanr 0.9.0.
- **Sürüm denetimi:** önceki adımlarda kullanılan 10 paket mevcut sürümleriyle (data.table 1.17.0, readxl 1.4.5, digest 0.6.37, knitr 1.50, ggplot2 3.5.2, lme4 1.1-37, future 1.83.0, future.apply 1.21.0, posterior 1.8.1, cmdstanr 0.9.0); 13 yeni ya da değişen paket notlar/22 Bölüm 3'teki sürümlerle. Betik farkı denetledi; fark yok.
- **Genel kütüphane değişmedi** (kurulum öncesi ve sonrası parmak izi aynı; bayesplot ve loo'nun geliştirme sürümleri genel kütüphanede duruyor).
- **Kaynaklar:** CRAN (bayesplot ikili paketi Posit'in CRAN yansısından, "RSPM"); posterior ve cmdstanr Stan deposundan (`stan-dev.r-universe.dev`; posterior genel kütüphanede oradan kurulmuştu, sürüm CRAN'la aynı).
- **SHA-256:** `renv.lock` `6bf842b7…6fc6f15` (`output/06c_ortam/SHA256SUMS_06c.txt`).

**Çalıştırma geçmişi (dürüstlük notu).** Betik beşinci çalıştırmada hatasız bitti. Önceki dört durma betiğin kendi hatasıydı; hiçbiri veri ya da analizle ilgili değil:
1. İlk çalıştırmada paketler kuruldu, ama `renv::snapshot` yalnız proje kütüphanesine baktığı için R ile gelen `nnet`i bulamadı ve durdu.
2. Proje artık `renv` altında açıldığı için `install.packages` renv'i geçici klasör yerine proje kütüphanesine kurdu; geçici klasörden yükleme başarısız oldu. Adım koşullu yapıldı.
3. `renv` etkinken `.Library`, renv'in yalnız R ile gelen paketleri içeren "sandbox"ıdır; genel kütüphanenin yolu `R.home()`'dan alınacak şekilde düzeltildi.
4. `installed.packages` "Repository" sütununu ancak istenirse verir; düzeltildi.
Son olarak `renv::status()` henüz betiklerde çağrılmayan paketler için uyarı verdiği için kayıt türü "all" yapıldı ve betik yeniden çalıştırıldı (6. çalıştırma). Genel kütüphane her aşamada değişmeden kaldı. Bundan sonra bu klasörde çalışan her R oturumu proje kütüphanesini kullanır.
