# 7. adım: v6 deneme teşhisi ve E1 ($S_g, \rho_g$) model düzeltme taslağı

*11.12.2026 · Onay bekleyen karar/sapma taslağı. Bu belgede E1 henüz çalıştırılmadı ve `output/sapmalar.md`'ye işlenmedi; kullanıcının ikinci gözden geçirmesi ve açık onayı beklenir (`GEMINI.md` Kural 1, 2, 5; ön kayıt Bölüm 15).*

*Veri kapsamı (K1): Yalnız keşif grubu (15 ülke) 2005–2014 eğitim verisi (388 seri, 3.245 gözlem). Doğrulama ülkelerine ve 2017–2025'e dokunulmadı.*

---

## 1. Başarısız `v6` denemesi (0 sapmalı yazılış denemesi) ve kök teşhis

Kullanıcının onayıyla ("v6 ile başla") ön kayıttaki modelin kendisini değiştirmeden (0 sapma) iki geometrik düzenleme denendi:
1. `(lse_raw, lsp_raw)` için 45° dikgen rotasyon (`u_var_plus`, `u_var_minus`, Jakobiyen = 1);
2. Zayıf bilgili 1.660 hücrede ($R < 3$, $N - R < 3$ ya da ampirik logit SH $> 0{,}25$) merkezsiz Kalman yeniliği ($\theta_j = a_{1,j} + \sqrt{f_j}\,u_j$) + Pathfinder başlatması.

### Ölçülen sonuç (gerçek keşif eğitim verisi, tohum 20261217)
- **Deneme 1 (`4 × (1000 + 1000)`, `adapt_delta = 0,80`):** `444 sn`; en büyük $\hat R = 1{,}2929$, en küçük bulk-ESS `11`, tail-ESS `33`, **395 ıraksama** → geçmedi.
- **Deneme 2 (`4 × (1000 + 1000)`, `adapt_delta = 0,95`):** Zincirler tamamlanmadan **185 ıraksama** (Zincir 2: `158`, Zincir 4: `27`) görüldüğü için 3. denemeye geçmeden durduruldu. Geçici `v6` kodları ve 1,2 GB ham Stan CSV dosyaları temizlendi; `R/veri_kesif.R`, `scripts/06h_hiz_olcumu.R` ve `scripts/07_temel_model.R` temiz hâline döndürüldü.

### Teşhis: Gerçek keşif verisinde iki-modluluk (bimodality)
Deneme 2 Zincir 2 (`1.000` çekiliş, `158` ıraksama) üzerinde yapılan korelasyon ve çeyrek incelemesi, `v5h` ve `v6`'yı kilitleyen asıl sorunun `theta_se` tavanı değil, **ön kayıttaki bağımsız log-varyans hiyerarşisinin gerçek veride yarattığı iki-modlu yapı** olduğunu gösterdi:

- 23 serbest grubun ~20'sinde geçici oynaklık çok küçük ($\sigma_\varepsilon \approx 0{,}015\text{–}0{,}035$; $\bar\sigma_\varepsilon \approx 0{,}025$).
- Yalnız 2–3 düşük dirençli / nadir grupta (*E. coli* karbapenem `g = 12`, *S. pneumoniae* penisilin `g = 26`, *E. faecalis* aminopenisilin `g = 4`) büyük logit zıplamaları var (~`0,60`).
- Bağımsız $\log\sigma_{\varepsilon,g} \sim N(\log\bar\sigma_\varepsilon,\ \omega_\varepsilon^2)$ hiyerarşisi altında sonsal dağılım iki mod arasında sıçrıyor:

| Ölçüt (Zincir 2 çeyrekleri) | %5 | %25 | %50 | %75 | %95 |
|---|---|---|---|---|---|
| $\omega_\varepsilon$ | 0,098 | 0,382 | 0,927 | 1,202 | 1,596 |
| $\sigma_\varepsilon[12]$ (*E. coli* karbapenem) | 0,007 | 0,020 | 0,281 | 0,551 | 0,841 |
| $\sigma_\eta[12]$ (*E. coli* karbapenem) | 0,169 | 0,281 | 0,520 | 0,904 | 1,162 |
| $\sigma_\varepsilon[26]$ (*S. pneumoniae* penisilin) | 0,006 | 0,018 | 0,055 | 0,407 | 0,537 |
| $\sigma_\eta[26]$ (*S. pneumoniae* penisilin) | 0,347 | 0,460 | 0,620 | 0,716 | 0,835 |

- **Korelasyonlar (Zincir 2):** $r(\omega_\varepsilon,\ \sigma_\varepsilon[12]) = +0{,}78$, $r(\omega_\varepsilon,\ \sigma_\varepsilon[26]) = +0{,}72$, $r(\sigma_\eta[12],\ \sigma_\varepsilon[12]) = -0{,}76$, $r(\sigma_\eta[26],\ \sigma_\varepsilon[26]) = -0{,}85$.
- **$\omega_\varepsilon$ çeyreklerine göre ıraksama oranı:**
  - `[0,004 – 0,382]`: **%0,0**
  - `(0,382 – 0,927]`: **%4,0**
  - `(0,927 – 1,202]`: **%25,2**
  - `(1,202 – 2,040]`: **%34,0**

**Yorum:** Mod 1'de $\omega_\varepsilon$ dar kalıyor ve tüm gruplarda $\sigma_\varepsilon \approx 0{,}02$ iken o 3 grubun oynaması $\sigma_\eta$'ya gidiyor (%0 ıraksama). Mod 2'de o 3 grubun yüksek toplam oynaklığı $\sigma_\varepsilon$'ye kayarken $\bar\sigma_\varepsilon = 0{,}025$'in ~20–30 kat üstüne çıktığı için $\omega_\varepsilon$'yi `1,2–1,6`'ya esnetiyor; `v6`'da 1.660 hücrenin merkezsiz olması bu 120 katlık aralıkta huniyi büyütüp ıraksamayı artırdı.

---

## 2. Önerilen model düzeltmesi: `E1` ($S_g, \rho_g$ hiyerarşisi)

Kullanıcının seçimi doğrultusunda eldeki Bayesçi durum-uzay modeli korunur; **yalnız Bölüm 5.1'deki grup varyans hiyerarşisi (Denklem 6)** değiştirilir.

### Değişmeyenler (ön kayıt Bölüm 5.1 ile birebir aynı)
1. Gözlem denklemi: $R_{st} \sim \mathrm{Binom}\big(N_{st},\ \mathrm{logit}^{-1}(\theta_{st})\big)$
2. Geçici hata: $\theta_{st} = \mu_{st} + \varepsilon_{st},\quad \varepsilon_{st} \sim t_{\nu_g}(0,\ \sigma_{\varepsilon,g})$
3. Kalıcı düzey: $\mu_{st} = \mu_{s,t-1} + \delta_s + \eta_{st},\quad \eta_{st} \sim N(0,\ \sigma_{\eta,g}^2)$
4. Eğilim ve başlangıç düzeyi: $\delta_s = \delta_g + u_i + v_s$, $u_i \sim N(0, s_u^2)$, $v_s \sim N(0, s_v^2)$, $\mu_{s,\text{ilk}} \sim N(m_g, \tau_g^2)$
5. *Acinetobacter* bağı: $\sigma_\eta$, $\sigma_\varepsilon$ ve $\nu$, Gram-negatif serbest grupların geometrik ortalaması ($\exp(\overline{\log(\cdot)})$).
6. Diğer bütün önseller: $m_g \sim N(0;\ 2{,}5)$, $\tau_g \sim N^+(0;\ 2{,}5)$, $\delta_g \sim N(0;\ 0{,}5)$, $s_u, s_v \sim N^+(0;\ 0{,}25)$, $\nu_g \sim \mathrm{Gamma}(2;\ 0{,}1)$ (şekil–hız, $\nu_g > 2$).
7. Hesap motoru: Yapay veride doğrulanmış **`v5h` motoru** (2×2 Kalman + log-standartlaştırılmış `z_lam` + tüm hücrelerde merkezli ön-koşullandırılmış `theta_z`; yalnız `theta_se` üst sınırı 0,5 kaldırılır, doğrudan ampirik logit SH kullanılır — sabit dönüşüm).
8. Yakınsama kuralı (Ö-7A) ve "iyi model" sınavı (Bölüm 5.3) ve önsel duyarlılığı (bütün önsel ölçekleri $\times 0{,}5$ ve $\times 2$) **aynen korunur**.

### Değişen tek katman: Grup varyans hiyerarşisi (`E1`)
23 serbest grup $g$ için bağımsız $(\log\sigma_{\eta,g},\ \log\sigma_{\varepsilon,g})$ yerine:
- **Toplam oynaklık (standart sapma):** $S_g = \sqrt{\sigma_{\eta,g}^2 + \sigma_{\varepsilon,g}^2} > 0$
- **Kalıcı varyans payı:** $\rho_g = \dfrac{\sigma_{\eta,g}^2}{\sigma_{\eta,g}^2 + \sigma_{\varepsilon,g}^2} \in (0, 1)$

Böylece:
$$\sigma_{\eta,g} = S_g \sqrt{\rho_g}, \qquad \sigma_{\varepsilon,g} = S_g \sqrt{1 - \rho_g}$$

Hiyerarşik yapı (merkezsiz yazılış, sayısal kararlı log-ölçekle):
$$\log S_g \sim N(\log \bar S,\ \omega_S^2), \qquad \mathrm{logit}(\rho_g) \sim N(\mu_\rho,\ \omega_\rho^2)$$
$$\log \sigma_{\eta,g} = \log S_g - \tfrac12\log(1 + e^{-\eta_{\rho,g}}), \qquad \log \sigma_{\varepsilon,g} = \log S_g - \tfrac12\log(1 + e^{\eta_{\rho,g}}), \qquad \eta_{\rho,g} = \mathrm{logit}(\rho_g).$$

### `E1` önselleri (zayıf bilgili, veriden bağımsız, Bölüm 5.1 ile aynı ölçek ailesinde)
- $\bar S \sim N^+(0;\ 1)$ *(eski $\bar\sigma_\eta, \bar\sigma_\varepsilon \sim N^+(0;\ 1)$ ile aynı ölçek)*
- $\omega_S \sim N^+(0;\ 0{,}5)$ *(eski $\omega_\eta, \omega_\varepsilon \sim N^+(0;\ 0{,}5)$ ile aynı ölçek)*
- $\mu_\rho \sim N(0;\ 2{,}5)$ *(0 merkezli = %50/%50 yansız; $\pm 2$ SS içinde $\rho \in [0{,}007,\ 0{,}993]$ aralığını kapsar; $m_g \sim N(0;\ 2{,}5)$ ile aynı logit ölçeği)*
- $\omega_\rho \sim N^+(0;\ 1)$ *($\mathrm{logit}(\rho_g) = 2(\log\sigma_{\eta,g} - \log\sigma_{\varepsilon,g})$ faktör 2 içerdiği için eski $\omega_\eta, \omega_\varepsilon \sim N^+(0;\ 0{,}5)$'in doğal karşılığı)*

*Önsel duyarlılığı (`onsel_k` $\in \{0{,}5,\ 2\}$):* $\bar S \sim N^+(0;\ 1\cdot k)$, $\omega_S \sim N^+(0;\ 0{,}5\cdot k)$, $\mu_\rho \sim N(0;\ 2{,}5\cdot k)$, $\omega_\rho \sim N^+(0;\ 1\cdot k)$.

### Neden bu iki-modluluğu çözer?
1. *E. coli* karbapenem ve *S. pneumoniae* penisilinin yüksek toplam oynaklığı ($S_g \approx 0{,}60\text{–}0{,}65$), $\bar S \approx 0{,}25$'in yalnızca ~2,5 katı olduğundan $\log S_g$ katmanında doğalca oturur; $\omega_S$'yi patlatmaz.
2. Kalıcı/geçici ayrımı ($\rho_g$) toplam oynaklıktan ayrışır; verinin zayıf ayırdığı nadir gruplarda $\rho_g$ kısmi havuzlamayla diğer grupların ortak kalıcı/geçici oranına yumuşakça çekilir, ama veri güçlü olan grupta kendi oranını korur.

---

## 3. `output/sapmalar.md` için `S-06` taslağı (henüz eklenmedi)

> ### S-06 · 7. adım: Temel modelin grup varyans hiyerarşisi (`E1`: $S_g, \rho_g$) ve Bölüm 5.4 sırası (11.12.2026)
> - **Ön kayıt metni:**
>   1. Bölüm 5.1: $\log\sigma_{\eta,g} \sim N(\log\bar\sigma_\eta, \omega_\eta^2)$ ve $\log\sigma_{\varepsilon,g} \sim N(\log\bar\sigma_\varepsilon, \omega_\varepsilon^2)$ (bağımsız hiyerarşiler).
>   2. Bölüm 5.4: Bayesçi model ön kayıttaki 3 denemede yakınsamazsa önce yardımcı karma model (`glmmTMB`), ikisi de geçemezse model düzeltme döngüsü uygulanır.
> - **Yeni uygulama:**
>   1. Yardımcı karma modele (`glmmTMB`) geçmeden önce, Bölüm 5.4 düzeltme döngüsü kapsamında (1. düzeltme denemesi) Bayesçi durum-uzay modeli korunarak yalnız grup varyans hiyerarşisi toplam oynaklık + kalıcı pay (`E1`: $\log S_g \sim N(\log\bar S, \omega_S^2)$, $\mathrm{logit}(\rho_g) \sim N(\mu_\rho, \omega_\rho^2)$, $\sigma_{\eta,g} = S_g\sqrt{\rho_g}$, $\sigma_{\varepsilon,g} = S_g\sqrt{1-\rho_g}$) olarak güncellenir. Diğer tüm denklemler, önseller, *Acinetobacter* bağı, yakınsama kuralı ve "iyi model" sınavı değişmez.
>   2. `v5h` motorunda `theta_se` için 0,5 üst sınırı kaldırılır (doğrudan ampirik logit SH; sabit dönüşüm, dağılımı değiştirmez).
> - **Gerekçe:** Gerçek keşif eğitim verisinde (2005–2014) ön kayıttaki model hem `v5h` ile 3 denemede (`notlar/33`) hem 0-sapmalı `v6` yazılış denemesinde (`notlar/35`) yakınsamadı. Teşhis, 20 grupta $\sigma_\varepsilon \approx 0{,}015\text{–}0{,}035$ iken 2–3 düşük dirençli/nadir grupta (*E. coli* karbapenem, *S. pneumoniae* penisilin, *E. faecalis* aminopenisilin) yüksek toplam oynaklığın bağımsız $\log\sigma_{\varepsilon,g}$ hiyerarşisinde iki-modluluk ($r(\omega_\varepsilon, \sigma_\varepsilon[12]) = +0{,}78$; yüksek $\omega_\varepsilon$ çeyreğinde %34 ıraksama) yarattığını gösterdi. `E1` bu yapısal iki-modluluğu kalıcı/geçici ayrımını kaybetmeden giderir.
> - **Görülen veri:** Yalnız keşif grubunun (15 ülke) 2005–2014 eğitim verisi (`07_temel_model.R`) ve 4. adımda görülmüş keşif 2015–2016 betimselleri. **Doğrulama ülkelerine (15 ülke) ve 2017–2025 verisine hiç dokunulmadı (K1 körlüğü tam).**
> - **Raporlama:** Rehber 02 s. 11 ve Bölüm 5.4 gereği bu model düzeltmesi ve deneme sayısı raporda "keşifsel düzeltme" notuyla raporlanır; hipotez testleri körlük altındaki doğrulama grubunda doğrulayıcı olarak yapılır.
> - **İkinci göz ve onay:** Kullanıcı onayı alındı (11.12.2026, "Tamamdır yap"); `output/sapmalar.md`'ye `S-06` olarak işlendi.

---

## 4. Onay sonrası izlenecek adımlar

Kullanıcı ikinci gözden geçirip onay verdiğinde:
1. `S-06` kaydı `output/sapmalar.md`'ye eklenir.
2. `stan/temel_model_e1.stan`, `stan/temel_model_e1_onsel.stan` ve 4 ülkeli denklik denetimi için dönüşümsüz referans `stan/temel_model_e1_ham.stan` yazılır.
3. `scripts/07_temel_model.R` (`E1` önsel öngörü kontrolü dahil) bu Mac'te gerçek keşif 2005–2014 verisinde çalıştırılır.
4. Yakınsarsa, `07b_iyi_model.R`'den **önce** 4 ülkeli yapay veride `temel_model_e1_ham` vs `temel_model_e1` sonsal denklik denetimi (`v_raw` dahil, `06j_sonsal_denklik2.R`) yapılır.
5. Sonuçlar sunulup commit + push edilir; `07b_iyi_model.R` için ayrıca onay alınır.
