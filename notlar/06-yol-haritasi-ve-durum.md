# 06 · Yol haritası ve durum: H1, H2, H3'ün sınanmasından yorumuna (08.12.2026)

> **Yerini `DENEY-KURGUSU.md` aldı (09.12.2026).** Bu dosya artık güncellenmez; yalnız geçmiş kaydı olarak duruyor.


Dayanak: Rehber 02 (aşamalar, K1–K12, "Kilitlemeden önce dışarıdan toplanacaklar", çoklu test ve yorum bölümü). Durum: ✓ netleşti · ◐ kısmen · ○ açık.

## 1. Aşamalar (11 adım)
| # | Adım | Ne üretir | Durum |
|---|---|---|---|
| 0 | Ön kayıt, körlük, keşif–doğrulama ayrımı | Kilitli plan: kestirilecek büyüklükler, H0/H1, testler, α, karar kuralları, K1–K12 | ◐ Taslak yazıldı (notlar/07), körlük beyanı taslağı (notlar/08); kararlar açık |
| 1 | Veri tanıma, temizlik, hata ayıklama | Veri sözlüğü, yapısal kontroller, bayraklar, metaveri, olay bayrakları | ◐ Envanter, SHA-256, sütun türleri, kapsam sayıları; temizlik yok |
| 2 | Kaynaklar aynı evrenden mi? | 2a tanımsal karar, 2b eşdeğerlik / uyum belgesi | ◐ 2a büyük ölçüde (notlar/04–05); 2b ön kayıttan sonra; S-A / S-B bekletiliyor |
| 3 | Temel model (değişimin modeli) | Eğitimde kurulan, dondurulan model; "iyi model" 4 testi | ○ |
| 4 | Benzetim deneyi | Tip I hata, güç (15 ülke), yanlılık, yanlış alarm | ○ |
| 5 | H_A: model bozuldu mu? | Bozulmanın varlığı ve yılı (ön koşul) | ○ |
| 6 | H1: standart değişikliği | Kademeli DiD / olay çalışması, plasebolar | ○ |
| 7 | H2: COVID | Yoğunluk × dönem, nabız, doz-yanıt | ○ |
| 8 | H3: ayrışma | Küresel varyans testi, aday seriler, 3 eleme | ○ |
| 9 | H_D: kompozisyon (zorunlu rakip) | Dengeli panel, log N, metaveri, olay kuklası, jackknife | ○ |
| 10 | Çoklu test, raporlama, yorum | Holm / BH / BY, etki ölçüleri, "sonuç deseni → ifade" tablosu, sapma tablosu, çoklu evren | ○ |

## 2. Kilitlemeden önce verilecek 12 karar
| K | Soru | Rehber varsayılanı | Durum |
|---|---|---|---|
| K1 | Keşif / doğrulama | Tabakalı ülke yarıları + GLASS AB dışı tekrar | ◐ Seçildi; başlangıç yılı, tabakalama, görülen ülkeler, tohum, güç kuralı açık |
| K2 | Küçük / bastırılmış hücreler | Sayımlarıyla modelde; N ≥ 30 duyarlılık | ○ |
| K3 | %5–70 filtresi | Yalnız duyarlılık | ○ |
| K4 | Eşdeğerlik sınırı Δ | Logit ±0,1 | ○ |
| K5 | Model ailesi | Hiyerarşik binom yerel düzey; GLMM yardımcı; Var(d) köprü | ○ |
| K6 | Zaman ayrımı | 2005–2014 / 2015–2016 / 2017–2025, genişleyen pencere | ◐ Test 2017–2025; başlangıç yılı ve doğrulama dilimi açık |
| K7 | Kırılma yılı | Önceden yazılı yıllarda Chow öngörü; sup-Wald ikincil | ○ |
| K8 | Standart geçiş yılı | Ülkenin geçiş yılı (metaveri) | ○ |
| K9 | COVID dönemi | 2020–2021; 2022 ayrı katsayı | ○ |
| K10 | Dış COVID verisi | Eurostat aşırı ölüm birincil; ECDC yoğun bakım duyarlılık | ○ |
| K11 | Ayrışma tanımı | Eğim ve kırılma ayrışması | ○ |
| K12 | Metaveri doğrulanamazsa | "Bilinmiyor"; yedek ATLAS N | ○ |

## 3. Kilitlemeden önce dışarıdan toplanacak 6 girdi
| Girdi | Hangi hipotez | Durum |
|---|---|---|
| EUCAST sürüm notlarından etkilenen / kısmen / etkilenmeyen çift listesi | H1 | ○ |
| Ülkelerin EUCAST geçiş yılları | H1 (K8) | ○ |
| Patojenlerin hastane bağlantısı sınıflaması (kaynaklı) | H2 | ○ |
| Ülke–yıl COVID yükü (Eurostat, ECDC) | H2 (K10) | ○ |
| Ek 1 E1.4 metaverisinin ECDC tablolarından doğrulanması | H_D (K12) | ○ |
| Ham dosyaların SHA-256 ve indirme tarihleri | Aşama 1 | ◐ SHA-256 var; indirme tarihleri tabloda yok |

## 4. Özet
- 11 aşamanın hiçbiri tamamlanmadı; 3'ü kısmen (0, 1, 2).
- 12 kararın 2'si kısmen (K1, K6); 10'u açık.
- 6 dış girdinin 1'i kısmen.
- Ayrıca netleşen yöntem kararları: doğrulayıcı tasarım; sıra (yapısal temizlik → bölme → ön kayıt → analiz); ATLAS'ın standart ve kaynak rolleri belgelendi (notlar/04); standartlaştırma = tanım eşitleme.
