# 6a dış listelerinin bağımsız denetimi · sonuçlar (09.12.2026)

Betikler: `scripts/06a_dis_listeler.R` (çıkarım, düzeltilmiş) ve `scripts/06a2_dis_liste_denetimi.R` (denetim, tohum 20261210).
Çıktılar: `data/external/turetilmis/90*_denetim_*.csv`, `90_denetim_ozet.txt`, `91_elle_denetim_listesi.csv` (boş form), `92_elle_denetim_sonuclari.csv` (doldurulmuş form). Önceki bağlam: `notlar/18` (Gemini oturumunun denetimi).

Hiçbir hipotez testi yapılmadı, hiçbir direnç verisi okunmadı.

---

## 1. Önce terimler

| Terim | Anlamı |
|---|---|
| **Bağımsız ikinci çıkarım** | Aynı kaynak dosyanın, ilk betiğin hiçbir kodu kullanılmadan, başka bir okuma yöntemiyle yeniden okunması. İki sonuç satır satır karşılaştırılır. |
| **Elle denetim** | Bir satırın kaynağın kendisine (PDF sayfası, Excel hücresi) bakılarak tek tek doğrulanması. |
| **Tohumlu örneklem** | Büyük listelerden, sabit bir rastgele sayı tohumuyla seçilen satırlar. Aynı tohumla herkes aynı satırları seçer. |
| **Yanlış alarm** | İki yöntemin ayrıştığı ama kaynağa bakınca ilk betiğin doğru çıktığı durum. |
| **Üçler kuralı** | n satırda hiç hata bulunmazsa, gerçek hata oranının %95 üst sınırı yaklaşık 3/n'dir. |
| **Changes sayfası** | EUCAST tablolarındaki, o sürümde neyin değiştiğini yazan sayfa. Liste 1 buradan çıkarılır. |
| **Dosages satırı** | Changes sayfasında, ilaç dozlarının değiştiğini yazan satır (kırılma noktası değil). |
| **Endikasyon** | Kırılma noktasının hangi hastalık için geçerli olduğu (ör. "menenjit", "oral, idrar yolu"). |

---

## 2. Bağımsız ikinci çıkarımın sonuçları

| Liste | Karşılaştırılan | Aynı | Fark | Açıklama |
|---|---|---|---|---|
| Liste 5 · ECDC metaverisi | 5 000 satır | **5 000** | 0 | İlk betik PDF'i sözcük koordinatlarıyla, ikinci yöntem satır düzeniyle okur |
| Liste 2 · EUCAST payları | (Liste 5'in içinde) | tümü | 0 | |
| Liste 4a · Eurostat | 93 | **93** | 0 | |
| Liste 4b · ECDC yoğun bakım | 93 | **93** | 0 | |
| Liste 4c · DSÖ P-skoru | 114 | 77 | 37 | Çıkarım hatası değil, kaynağın tanım farkı (aşağıda, karar 3) |
| Liste 1 · EUCAST (Changes ile sayısal tablolar) | 286 grup-yıl | 277 | 9 | 7'si ikinci yöntemin yanlış alarmı; 2'si ilk betiğin gerçek hatasıydı, düzeltildi |

**İkinci okuyucunun düzeltilmesi (dürüstlük notu).** Metaveride ilk karşılaştırmada 317 fark çıktı. Hepsi ikinci okuyucumun hatasıydı ve dört düzeltme yaptım:
- 2023 sütunu B4 raporunda kayıyordu.
- Satır düzeninde bitişik sütunlar birleşiyordu ("Medium Medium").
- Danimarka'da "Patient and isolate *sample* representativeness" etiketi desene uymuyordu.
- Lüksemburg'da yıl başlığında dipnot vardı ("2020c").

Her düzeltmeyi ilk betiğin çıktısına değil, PDF'in kendisine bakarak yaptım. Örneğin Yunanistan 2015'te ikinci okuyucu *S. pneumoniae* için 28 okumuştu; PDF'te satır boştu. Yani o durumda doğru olan ilk betikti. Okuyucuyu ayarlarken ilk betiğe yaklaşmış olma riskine karşı, aynı çıkan satırlardan 30'u ayrıca rastgele seçilip PDF'le elle karşılaştırıldı; 30'u da doğru.

**DSÖ farkı.** DSÖ dosyasında "aşırı ölüm" ortalaması (`excess.mean*`), "tüm ölümler − beklenen ölümler" (`acm.mean − expected.mean`) farkına tam eşit değil. Fark daha çok "reported" türündeki ülke-yıllarda; medyan 0,06 puan, en büyüğü Irak 2020'de 2,3 puan. Dosya bu farkı açıklamıyor. İlk betiğin kullandığı pay (DSÖ'nün kendi aşırı ölüm tahmini) yıllık sayfayla milyonda birler düzeyinde tutuyor; yani doğru okunmuş.

---

## 3. Elle denetimin sonuçları (`92_elle_denetim_sonuclari.csv`)

| Liste | Satır | Nasıl seçildi | Sonuç |
|---|---|---|---|
| 01a grup-ilaç eşlemesi | 26 | tamamı | 26 doğru (EARS-Net 2020 ve 2021 protokol tabloları) |
| Liste 1, "etkilenen" | 33 | tamamı | 33 kaynakla aynı; 10'u kural yorumu gerektiriyor (karar 2) |
| Liste 1, "kısmen etkilenen" | 30 | örneklem (20 + düzeltme öncesi örneklemden 10) | 30 doğru |
| Liste 1, "etkilenmeyen" | 20 | örneklem | 20 kaynakla aynı; 2'si kural yorumu gerektiriyor (karar 1) |
| 01b EUCAST değişiklik satırları | 41 | örneklem (40 + 1) | 41 doğru |
| Liste 1 çapraz ayrışmalar | 11 | tamamı | 9 yanlış alarm; 2 gerçek hata (düzeltildi) |
| Liste 3 Cassini | 26 | tamamı | 26 doğru (ek dosya s. 216 ve makalenin Tablo 1'i) |
| Liste 5 metaveri (aynı çıkanlar) | 30 | örneklem | 30 doğru |
| Liste 2 geçiş adayları | 28 | tamamı | 28 doğru |
| Liste 4a, 4b, 4c | 15 | her birinden 5 | 15 doğru |
| **Toplam** | **260** | | 237 doğru · 12 doğru ama kural yorumu gerekli · 9 yanlış alarm · 2 gerçek hata (düzeltildi) |

Üçler kuralıyla: 01b örnekleminde 41 satırda 0 hata, yani hata oranı büyük olasılıkla %7'nin altında; "kısmen etkilenen" sınıfında 30 satırda 0 hata, yani %10'un altında. Cassini (26), grup eşlemesi (26), "etkilenen" (33) ve geçiş adayları (28) tamamen denetlendi.

---

## 4. İlk betikte bulunan hatalar

| # | Hata | Etki | Durum |
|---|---|---|---|
| 1 | Sabit "doğrulandı" sütunu (`notlar/18`) | Kanıtsız denetim iddiası | Kaldırıldı |
| 2 | Ham veri SHA-256 denetimi yoktu (CLAUDE.md kuralı) | Usul | Eklendi |
| 3 | Sayısal çapraz tabloda (01c) ilaç adına yapışık dipnot işaretleri ("Piperacillin-tazobactam1", "GentamicinHE") yüzünden 22 ilaç-aile birleşiminde eksik yıllar | Yalnız çapraz kontrol tablosu; sınıflamaya girmiyor | Düzeltildi (503 → 592 satır) |
| 4 | Changes sayfasında ilaç adı yerine sınıf adı geçen kırılma noktası satırı kaçırılıyordu: v15.0 *Enterococcus* "Several penicillin breakpoints" | *E. faecalis* ve *E. faecium* aminopenisilin 2025: "kısmen" yerine "etkilenen" olmalıydı. Bağımsız okuma: ampisilin/amoksisilin iv R sınırı 8 → 4. Bütün sürümler tarandı; bu tek örnek | Düzeltildi. Yalnız bu iki hücre değişti; 2019–2020 ana sınıflar aynı |
| 5 | Changes sayfasının "Dosages" satırı hiç okunmuyor | Kural yorumuna bağlı (karar 1) | Karar bekliyor |

---

## 5. Usul sapmaları (`output/sapmalar.md`'ye de yazıldı)

1. **Körlük kuralında küçük bir kayma.** İki sayfada (B2 s.37 Lüksemburg, B2 s.51 Slovakya) Tablo 3'ün bir satırı maskelenmeden ekrana yazdırıldı. Bu satırlar laboratuvar sayısının yanında izolat sayısını ve yoğun bakım yüzdesini de gösteriyordu. Bunlar direnç verisi değil, ama 6a kuralı bu sütunların okunmamasını istiyor. Değerler hiçbir yerde kullanılmadı ve yazılmadı.
2. **Tarih hatası.** Notlarda ve betik yorumlarında 09.12.2026 yerine "10.12.2026" yazılmıştı; düzeltildi. Denetim betiğinin tohumu (20261210) yalnız bir sayı olarak kaldı.
3. **İkinci okuyucu sonuçlar görüldükten sonra düzeltildi.** Bkz. Bölüm 2; 30 satırlık rastgele elle denetimle dengelendi.

---

## 6. Paket 4 için yeni not

- **Yoğun bakım (Liste 4b).** Avusturya'da haftalık yoğun bakım yatışı göstergesi hiç yok; yalnız günlük yoğun bakım doluluğu (`Daily ICU occupancy`) var. Macaristan göstergeyi taşıyor ama 2020 ve 2022'de değer yok. Bu, `notlar/13`'teki "kısmi yıl" maddesiyle birlikte ele alınacak.

---

## 7. Karar soruları

Üçü de 6a listelerinin kural netleştirmesi; hipotez testi değil. Hiçbiri birincil sınamanın tanımını değiştirmiyor, ama 1. karar H1'in kontrol grubunu doğrudan belirliyor.

### Karar 1 · EUCAST "Dosages" (doz tablosu) değişiklikleri sınıflamaya girsin mi?

Onaylı L1A kuralı: "Kısmen etkilenen: yalnız disk zonu, **doz notu ('yüksek doz')** ya da yorum değişti." İlk betik yalnız organizma satırlarını okuyor, doz tablosu satırını okumuyor. 2019 (v9.0) doz tablosunda grup ilaçlarından ampisilin, amoksisilin, oksasilin, seftazidim, seftriakson ve meropenem için doz değişikliği var. Ayrıca benzilpenisilin, sefotaksim, seftriakson, imipenem, meropenem, siprofloksasin, levofloksasin, ofloksasin ve vankomisin için "özel durum" yorumları değişmiş.

| Seçenek | Ne yapılır | Rehber açısından | Betimsel / veri açısından | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Doz tablosu değişiklikleri sınıfı değiştirmez; ayrı bir işaret sütunu olarak listelenir ve duyarlılık analizinde kullanılabilir | Rehber H1'i "kırılma noktası ya da I tanımı değişen çiftler" diye yazar; doz tablosu kırılma noktasını değiştirmez | Doz değişikliği izolatın S/I/R sınıfını değiştirmez; ölçüm aynı kalır | 2019 ana sınıflar aynı kalır: 9 etkilenen, 4 kısmen, 13 etkilenmeyen |
| B | Doz tablosu değişiklikleri de "kısmen etkilenen" sayılır | L1A'daki "doz notu" ifadesinin geniş okuması | Kontrol grubu çok küçülür | 2019'da 13 etkilenmeyen gruptan yaklaşık 10'u "kısmen"e geçer, 3'ü kalır (iki *Enterococcus* yüksek düzey gentamisin, *S. pneumoniae* makrolid). H1'in kontrol grubu 3 gruba iner (sayı seçilirse betikle kesinleştirilir) |

**Önerim: A.** L1A'daki "doz notu", kırılma noktası tablosunun içindeki "yüksek doz" işaretlerini kastediyordu; ayrı doz tablosu kırılma noktasını değiştirmez.

### Karar 2 · Yalnız yeni bir endikasyon için eklenen kırılma noktaları "etkilenen" mi?

10 grup-yıl "etkilenen" sayılıyor. Ama bu yıllarda genel kırılma noktası değişmedi; değişen tek şey yalnız menenjit ya da oral kullanım için eklenen yeni satırlar. Örnekler: 2021'de karbapenem ve 3. kuşak sefalosporinlerde menenjit; 2023'te florokinolonlarda menenjit ve aminopenisilinlerde oral endikasyonlar; 2025'te amoksisilin oral. Hepsi 2021 ve sonrası, yani ikincil yıllar.

| Seçenek | Ne yapılır | Rehber açısından | Betimsel / veri açısından | Seçersen sonucu |
|---|---|---|---|---|
| **A** | Yalnız yeni endikasyon satırı eklenen ve genel kırılma noktası değişmeyen yıllar "kısmen etkilenen" sayılır | H1'in öngörüsü ölçümün değiştiği çiftlerle ilgili | Bu veri kan kültürü izolatları; menenjit ve oral sınırlar genel sınıflamayı değiştirmez (bağımsız sayısal okuma genel sınırların aynı kaldığını gösteriyor) | 10 grup-yıl "etkilenen"den "kısmen"e geçer; 2019–2020 ana sınıflar değişmez |
| B | Kuralın kelimesi korunur: yeni MIC kırılma noktası satırı = etkilenen | Kuralın harfiyen okuması | İkincil yıllarda "olay" sayısı şişer | Şimdiki liste aynen kalır |

**Önerim: A.**

### Karar 3 · DSÖ P-skorunun payı

| Seçenek | Ne yapılır | Seçersen sonucu |
|---|---|---|
| **A** | DSÖ'nün kendi yayımladığı aşırı ölüm tahmini (`excess.mean*`) / beklenen ölüm (şimdiki uygulama) | Değişiklik yok. DSÖ'nün yıllık tablosuyla tutarlı |
| B | (tüm ölümler − beklenen) / beklenen | 37 ülke-yılda değer değişir; medyan 0,06, en çok 2,3 puan |

**Önerim: A.** Bu, `notlar/18`'de teyidin beklediği "DSÖ P-skoru" maddesinin içine girer.

---

## 8. Karar formu

| Karar | Seçim |
|---|---|
| 1 · Doz tablosu değişiklikleri | [x] A  [ ] B |
| 2 · Yalnız yeni endikasyon satırı | [x] A  [ ] B |
| 3 · DSÖ P-skoru payı | [x] A  [ ] B |

Kullanıcının cevabı (09.12.2026): "Hepsi önerinle".

---

## 9. Kararların uygulanması (09.12.2026)

`scripts/06a_dis_listeler.R` değiştirildi ve yeniden çalıştırıldı. Önceki çıktılarla tam karşılaştırma yapıldı:

- **Karar 1A.** Changes sayfasının "Dosages" satırı (ve etiketsiz devam satırları) artık okunuyor. Grup ilaçlarından biri anılıyorsa `doz_tablosu_degisti = TRUE` ve `doz_tablosu_ozeti` yazılıyor; sınıf değişmiyor. Grup özetine `doz_tablosu_2019` eklendi. İşaretli grup-yıl sayısı: 2019'da 18, 2020'de 15, 2021'de 4, 2022'de 3, 2023'te 7, 2025'te 1. 2019 ana sınıflarında: 13 etkilenmeyen grubun 10'u, 4 kısmen grubun 3'ü, 9 etkilenen grubun 5'i işaretli. Bu işaret ileride bir duyarlılık analizinde kullanılabilir; kullanılıp kullanılmayacağı Paket 4–5'te sorulacak.
- **Karar 2A.** Endikasyon deseni `(meningitis)`, `oral (other indications)` ve `iv and oral` ifadelerini kapsıyor. Sınıf kuralı: "etkilenen" için genel (endikasyon dışı) bir MIC değişikliği ya da EARS-Net tanım değişikliği gerekiyor. Yalnız endikasyon satırındaki MIC değişikliği "kısmen etkilenen" sayılıyor. Yeni sütunlar: `mic_genel`, `mic_yalniz_endikasyon`. Tam olarak denetimde belirlenen 10 grup-yıl "etkilenen"den "kısmen etkilenen"e geçti. Hepsi 2021, 2023 ve 2025'te; yıllık sınıflar artık 23 etkilenen, 95 kısmen, 168 etkilenmeyen.
- **Karar 3A.** Değişiklik yok; DSÖ'nün `excess.mean*` tahmini pay olarak kalıyor.
- **Değişmeyen:** 2019–2020 ana (L2A birincil) sınıflar aynı: 9 etkilenen, 4 kısmen, 13 etkilenmeyen. Diğer bütün listeler birebir aynı.
- **Denetim betiği yeniden çalıştırılmadı.** `06a2`'nin karşılaştırdığı listeler (metaveri, Eurostat, yoğun bakım, DSÖ, EUCAST MIC sütunu) bu kararlarla değişmedi. Yeniden çalıştırmak yalnız tohumlu örneklemi değiştirirdi. `90*`, `91` ve `92` dosyaları karar öncesi sürümün denetim kaydıdır. Karar sonrası değişiklikler yukarıdaki tam karşılaştırmayla doğrulandı.
