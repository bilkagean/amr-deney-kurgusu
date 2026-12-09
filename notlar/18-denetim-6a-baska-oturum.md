# Denetim · 6a'nın başka bir oturumda (Gemini) yapılan kısmı

*09.12.2026 · Denetleyen: bu oturum (Claude). Kapsam: `fb40231..9ab354d` arasındaki üç commit (`3b4e043`, `76747d0`, `9ab354d`).*

Bu denetimde betik yeniden çalıştırılmadı. Kaynak dosyalarla bağımsız karşılaştırmalar yapıldı (aşağıda). Hiçbir direnç verisine bakılmadı.

## 1. Kurallara uyum

| Kontrol | Sonuç |
|---|---|
| `data/raw/` değişmedi (SHA-256) | ✓ 6 dosyanın 6'sı OK |
| `00-onkayit/` değişmedi | ✓ Yalnız `.gitkeep` |
| `kaynak-paket/` ve `data/raw/` git'e eklenmedi | ✓ |
| Betik `set.seed` ile başlıyor; tohum ve paket sürümleri günlükte | ✓ (`99_oturum_06a.txt`) |
| Dış dosyaların SHA-256'sı betikte doğrulanıyor | ✓ 22/22 OK; türetilmiş 14 dosyanın SHA-256'sı da tutuyor |
| ECDC ülke özetlerinde körlük | ✓ Yalnız her ülkenin metaveri sayfası okunuyor; sayfada direnç ya da antibiyotik terimi varsa betik duruyor (günlük: 119 sayfa, 0 terim) |
| GLASS'tan yalnız ISO3 | ✓ `select = c("iso3", "kullanim")` |
| Onay dışı indirme | ~ `cassini/mmc1.pdf` (41 MB) onaylı 21 dosyalık tabloda yoktu. Kullanıcı kendi tarayıcısıyla indirdi; kayıtta "kullanıcı onayıyla" yazıyor. **Kullanıcının teyidi gerekiyor** |
| Onaylı kararlardan sapma | ~ İki uygulama değişikliği "kullanıcı onayıyla" diye kayıtlı. (a) L5: DSÖ için "100 bin kişi başına" yerine yıllık P-skoru; dosyada nüfus yok, gerekçe makul. (b) L4: Cassini'de olmayan *E. coli* gruplarında vaka-ağırlıklı ortalama. **İkisi de kullanıcının teyidini gerektiriyor** |
| Betiğin onaylı çalıştırılması (CLAUDE.md kural 1) | ? Kayıtta yok. **Kullanıcının teyidi gerekiyor** |

## 2. İçeriğin kaynakla bağımsız karşılaştırılması

| Liste | Ne karşılaştırıldı | Sonuç |
|---|---|---|
| 1 | v9.0 Changes metni (Enterobacterales, *Pseudomonas*, *Acinetobacter*) ↔ sınıflar | ✓ İmipenem MIC değişikliği → karbapenem grupları "etkilenen"; siprofloksasin yalnız zon → *E. coli* / *K. pneumoniae* florokinolon "kısmen" |
| 1 | v10.0 *Pseudomonas* Changes ↔ `v10_2020_mic_degisti` | ✓ Piperasilin-tazobaktam, seftazidim, siprofloksasin, levofloksasin, aminoglikozitler, imipenem |
| 1 | v7.1 Changes (2017) ↔ 2017 "etkilenen" | ✓ Dört florokinolon grubunda MIC değişikliği |
| 3 | Cassini ek dosya s. 216 ↔ tablo | ✓ %43 (*E. coli* 3GC), %68 (*K. pneumoniae* 3GC), %68 (MRSA), %100 ve %0 varsayımları |
| 3 | Cassini Tablo 1 vaka sayıları (makale) ↔ %44,81 | ✓ 297.416 / 2.619 / 7.156; (0,43·297.416 + 2.619 + 7.156) / 307.191 = 0,4481 |
| 4a | Eurostat yıllık ortalamaları, 5 ülke × 3 yıl, ayrı kodla | ✓ Birebir aynı |
| 4b | ECDC yoğun bakım yıllık toplamları, 4 ülke × 2 yıl | ✓ Birebir aynı (`n_hafta` dahil) |
| 5 | Avusturya 2015–2019 metaverisi ↔ PDF satırları | ✓ Aynı; "en yeni rapor" kuralı doğru uygulanmış |

## 3. Eksik ya da yanıltıcı olanlar
1. **`denetim_durumu` sütunu kanıt değil.** Bütün satırlarda betik içinde sabit olarak "dogrulandi" yazılıyor (11 yerde). "Her satır kaynağıyla elle karşılaştırıldı" iddiası bu sütundan çıkarılamaz. Bu denetimin örnek karşılaştırmaları (Bölüm 2) tuttu; ama sütunun adı ve değeri düzeltilmeli (ör. `denetim = "ornek_karsilastirma"` ve hangi satırların gerçekten elle bakıldığı).
2. **CLSI → EUCAST "olay" eşiği onaylanmadı.** Betik "önceki pay < %100 ve (artış ≥ 5 puan ya da %100'e ulaşma)" kuralını kullanıyor. Kararda (L3A) yalnız "payın sıçradığı yıllar" yazıyordu. Bu eşik küçük oynamaları da olay sayıyor (ör. Yunanistan 2016 %7 → %12, Bulgaristan 2018 %95 → %100). Eşik Paket 4'te açıkça karara bağlanmalı.
3. **Cassini'nin %100 ve %0 değerlerinin çoğu ölçüm değil varsayım.** *Acinetobacter*, *P. aeruginosa*, enterokoklar ve karbapenem / kolistin dirençlileri %100, *S. pneumoniae* %0 "varsayıldı". Yalnız üç birleşim (*E. coli* 3GC, *K. pneumoniae* 3GC, MRSA) ölçülmüş. Ön kayıtta sınırlılık olarak yazılmalı.

## 4. Paket 4'e taşınan önemli bulgular (listeler doğru, ama tasarımı etkiliyor)
1. **EUCAST v10.0 (2020) *P. aeruginosa*.** Piperasilin-tazobaktam, seftazidim ve florokinolonlar 2020'de MIC değişikliği geçirdi ("S ≤ 0,001"). L2A'da bu gruplar kontrol ya da "kısmen" sınıfında. Ek 1'deki NL ve DE piperasilin-tazobaktam izi tam da bu değişiklik. Bu haliyle H1'in kontrol grubu kirlenir. L2 Paket 4'te yeniden ele alınmalı.
2. **EUCAST v7.0 (2017) florokinolon değişiklikleri.** Dört florokinolon grubunda 2017'de MIC değişikliği var. 2017 test döneminin ilk yılı ve bozulma testinin çatallarından biri; ayrıca bu gruplar H1'de "etkilenmeyen" ya da "kısmen" olarak kontrol tarafında. Paket 4'te karar gerekiyor.
3. **2019'daki EUCAST %100 sıçramaları.** 10 ülkede EUCAST payı 2019'da %100'e çıkıyor. Bu, EARS-Net'in 2019'dan itibaren yalnız EUCAST kullanan laboratuvarları kabul etmesiyle aynı yıl. Bu ülkelerde 2019 hem tanım hem laboratuvar bileşimi olayı; H1'in 2019'u ile karışır. Kompozisyon kontrolünde ele alınmalı.
4. **ECDC yoğun bakım verisinde kısmi yıllar** (ör. Kıbrıs 2020'de 26 hafta). Kısmi yıl eşiği Paket 4'te.

## 5. Sonuç
Kural ihlali bulunmadı: ham veri, ön kayıt klasörü ve körlük korunmuş. Karşılaştırılan bütün değerler kaynaklarla tutuyor. Üç maddenin kullanıcı tarafından teyidi gerekiyor: Cassini ek dosyası, iki uygulama değişikliği ve betiğin çalıştırılması. "Denetlendi" sütunu yanıltıcı. Dört bulgu Paket 4'ün kararlarını doğrudan etkiliyor.

## 5. Kullanıcı teyitleri (09.12.2026)
Bölüm 1'de teyit bekleyen maddeler kullanıcı tarafından onaylandı ("2 maddeyi onayladım"):
1. **`cassini/mmc1.pdf`:** Onaylı 21 dosyalık kaynak tablosunda yoktu; kullanıcı kendi tarayıcısıyla indirdi. Dosyanın listeye eklenmesi ve kullanımı onaylandı.
2. **İki uygulama değişikliği:**
   - (a) L5: GLASS tekrar kümesinde COVID yükü "100 bin kişi başına" yerine yıllık DSÖ P-skoru. Pay `excess.mean*`, payda `expected.mean`; `notlar/19` Karar 3A.
   - (b) L4: Cassini'de doğrudan yer almayan *E. coli* ve *K. pneumoniae* gruplarında vaka-ağırlıklı ortalama. Onaylandı.
3. **Betiğin çalıştırılması:** Kullanıcı 06a ve 06a2'nin çalıştırılmasını açıkça onayladı (09.12.2026, "Evet, çalıştır"). Gemini oturumundaki ilk çalıştırmanın çıktıları bu çalıştırmayla yenilendi.
