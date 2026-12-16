# Kısa not 06 · Etkileşimli kırılım ağı ve sade dilde ham veri görselleştirmesi (11.12.2026)

**Önem (kullanıcı):** Çalışmanın sonuçlarını alan dışından ve istatistik bilmeyen bir okuyucunun bile tek ekranda rahatça inceleyip yorumlayabilmesi için çok önemli bir son-rapor görselleştirmesi. (`kisa-notlar/03-rapor-apacik-olmali.md` ilkesinin görsel karşılığı.)

---

## 1. Ne gösterilecek? (Tek ekranda etkileşimli kırılım ağı)

Üç ekseni tek bir etkileşimli ağ ekranında birleştiren görselleştirme:
- **Yıllar** (2015–2025; özellikle 2017–2025 test yılları),
- **Ülkeler** (birincil görünüm: 15 doğrulama ülkesi; isteğe bağlı geçiş: tüm 30 ülke, keşif/doğrulama etiketi ayrı renkte),
- **Tür × İlaç eşleşmesi** (26 ATLAS patojen–ilaç grubu).

**Ağ yapısı ve etkileşim:**
- Modelin bulduğu kırılım / kritik sapma noktaları (ör. tahmin aralığı dışı kalan, yüksek $z^2$ üreten ya da H_A / H1 / H2 / H3 tarafından işaretlenen ülke × yıl × tür×ilaç hücreleri) ağ üzerinde yıl–ülke–tür×ilaç bağlantılarıyla görünür.
- Renk kodlaması kırılımın **eşleştiği mekanizmayı** hemen ayırt eder:
  - Standart değişikliğinden etkilenen grup/yıl (H1 · Liste 1: EUCAST v9.0 / EARS-Net 2020),
  - COVID yoğunluğu / hastane kaynaklı patojen nabzı (H2 · Liste 3–4),
  - Kompozisyon / metaveri olayı (H_D · Liste 5: O4–O7, E1–E2),
  - Bilinen standart/COVID/kompozisyon olaylarıyla açıklanamayan ayrışma adayı (H3),
  - Çoklu etken örtüşmesi (ör. hem standart hem kompozisyon olayı).
- Tek tıkla filtreleme: belirli bir yıla, ülkeye, tür×ilaç grubuna ya da mekanizma sınıfına odaklanma.

---

## 2. Üstüne gelince (hover) ve tıklayınca: "Neden kırılım?" + Ham veride X'ten Y'ye

Kullanıcı bir düğümün ya da kırılım bağlantısının üstüne geldiğinde (veya tıkladığında), **soyut istatistiksel değişim ölçütleri (`z²`, `logit`, `SD`) yerine** önce düz, somut ham gerçekler görünmelidir:

1. **Ham direnç değişimi ("X'ten Y'ye çıktı"):**
   - Yüzde direnç: *"Direnç oranı 2018'de **%12,4** iken 2019'da **%26,8**'e çıktı (**+14,4 puan**)."*
   - Ham izolat sayımı ($R / N$): *"Dirençli izolat sayısı **41 / 330**'dan **118 / 440**'a yükseldi (test edilen izolat $N$: 330 → 440)."*
   - Modelin düz yüzde ölçeğindeki beklentisi: *"Geçmiş seyre göre beklenen aralık **%9,8 – %15,6** idi; gözlenen değer bu aralığın belirgin biçimde üstünde."*

2. **Aynı ülke–yılda başka ne değişti? ("A değişti, B değişti"):**
   - **Standart / S-I-R değişimi:** *"EUCAST 2019 'I' tanımı değişti; bu grupta 'I' payı %9,2'den %0,4'e indi."*
   - **Laboratuvar ve kapsam metaverisi (Liste 5):** *"Raporlayan laboratuvar sayısı **42 → 78** (×1,86, O4 olayı); nüfus kapsamı **%55 → %82** (+27 puan, O5 olayı); temsiliyet notu Medium → High (E1); kan kültürü oranı 1,6× arttı (E2)."*
   - **COVID bağlamı (Liste 4):** *"Ülkenin yıllık aşırı ölümü **+%18,4**; grup hastane kaynaklı sınıfta (Cassini HAI payı %76)."*
   - **Açıklanamayan ayrışma ise:** *"Aynı ülke–yılda kayıtlı standart değişikliği ya da metaveri/payda sıçraması yok; gerçek epidemiyolojik ayrışma adayı (H3)."*

3. **Sadeleştirilmiş gerekçe + ham zaman serisi grafiği (tıklayınca yan panelde):**
   - Tek cümlelik "Neden kırılma noktası?" özeti (teknik ölçütler $z$, $z^2$, $p$ yalnız kartın altındaki küçük "Teknik ayrıntı" çekmecesinde).
   - Seçili serinin **2005–2025 arası ham %R zaman serisi** (düz yüzde ölçeği, logit değil) + modelin %95 tahmin bandı + kırılma yılı ve eşlik eden olay işaretleri.

---

## 3. Bilimsel ilkeler, körlük (K1) ve teknik uygulama şartları

- **Zamanlama (K1 körlüğü):** Bu görselleştirme **ancak 8. adım (benzetim) bitip 9–10. adımlarda doğrulama verisi açıldıktan ve H_A, H1–H3, H_D sonuçları üretildikten sonra** oluşturulur (ön kayıt Bölüm 14, adım 9 · raporlama aşaması). Benzetim bitmeden doğrulama ülkeleri ve 2017–2025 için çalıştırılmaz.
- **Karar rolü yok:** Yalnız sunum ve yorumlama aracıdır; ön kayıttaki doğrulayıcı hipotez kararlarını değiştirmez, sonradan kırılım/hipotez seçmek için kullanılmaz.
- **Dil kuralı (`GEMINI.md` / `CLAUDE.md`):** Kartlardaki açıklamalarda *"kanıtlandı"* ya da *"nedeni kesinlikle X"* yerine ***"X ile uyumlu"***, ***"X olayı ile aynı yıla denk geliyor"*** veya ***"kayıtlı olaylarla açıklanamayan ayrışma adayı"*** ifadeleri kullanılır.
- **Teknik biçim ve izlenebilirlik:**
  - Tarayıcıda tek başına açılabilen etkileşimli HTML (`output/17_gorsellestirme/kirilim_agi.html`, sunucu gerektirmez) + statik PDF rapora girecek özet görseller.
  - Verisini ham üçüncü taraf dosyalardan değil, yalnızca 9–15. adımların doğrulanmış çıktı tablolarından (`09_suzgec_z`, `11_bozulma`–`15_kompozisyon`, `data/external/turetilmis/`) ve kendi betiğinden (`set.seed` ve kaynak dosya adı kaydedilerek) alır.
  - Gizlilik: `data/raw/` dosyaları gömülmez; üretilen HTML içinde yalnızca toplulaştırılmış ülke × yıl × grup özetleri bulunur.
