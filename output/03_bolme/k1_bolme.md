# Ülke bölmesi (keşif / doğrulama) · mühürlü kayıt

Tarih: 2026-12-09 14:25 · Betik: `scripts/03_ulke_bolmesi.R` · Tohum: 20261208 · Üreteç: Mersenne-Twister, Inversion, Rejection · R version 4.5.1 (2025-06-13)
Bölme dosyası: `output/03_bolme/k1_bolme.csv` · SHA-256: `70776325eb7b7ae09e37235a44ead08db27f9ea8e34a95eec1d8fa145b89a1cb`

Kararlar: `notlar/10-adim3-ulke-bolmesi.md`, Bölüm 9–10. Girdi yalnız yapısaldı (ülke, yıl, N, seri uzunluğu); direnç değerleri okunmadı.

## Algoritma
1. Evren: ATLAS'ın 31 ülkesinden Lihtenştayn çıkarıldı (30 ülke). Birleşik Krallık zorunlu olarak keşfe.
2. Bölge: başkent boylamına göre batıdan doğuya sıralanıp 10'arlı üç grup (Batı, Orta, Doğu).
3. Büyüklük: 2005–2016 toplam N; her bölgede ilk 5 'büyük', son 5 'küçük'. 6 tabaka × 5 ülke.
4. Kura: `set.seed(20261208)`; önce `sample.int(6, 3)` ile 3 keşif yeri alacak 3 tabaka seçildi; sonra her tabakada (sıra: Batı büyük, Batı küçük, Orta büyük, Orta küçük, Doğu büyük, Doğu küçük) zorunlu olmayan ülkeler alfabetik dizilip kalan keşif yerleri `sample.int` ile dolduruldu.
5. Aynı tohumla yeniden çalıştırma aynı sonucu verdi (denetim). Kura bir kez çekildi.

## Sonuç
| ISO3 | Ülke | Bölge | Tabaka | Grup | Atama |
|---|---|---|---|---|---|
| FRA | Fransa | Batı | Batı büyük | doğrulama | kura |
| GBR | Birleşik Krallık | Batı | Batı büyük | keşif | zorunlu: 2020 sonrası ATLAS'ta veri yok (Karar 1) |
| ESP | İspanya | Batı | Batı büyük | keşif | kura |
| NLD | Hollanda | Batı | Batı büyük | doğrulama | kura |
| PRT | Portekiz | Batı | Batı büyük | doğrulama | kura |
| BEL | Belçika | Batı | Batı küçük | keşif | kura |
| NOR | Norveç | Batı | Batı küçük | doğrulama | kura |
| IRL | İrlanda | Batı | Batı küçük | doğrulama | kura |
| LUX | Lüksemburg | Batı | Batı küçük | doğrulama | kura |
| ISL | İzlanda | Batı | Batı küçük | keşif | kura |
| DEU | Almanya | Orta | Orta büyük | doğrulama | kura |
| SWE | İsveç | Orta | Orta büyük | keşif | kura |
| AUT | Avusturya | Orta | Orta büyük | doğrulama | kura |
| DNK | Danimarka | Orta | Orta büyük | doğrulama | kura |
| ITA | İtalya | Orta | Orta büyük | keşif | kura |
| CZE | Çekya | Orta | Orta küçük | doğrulama | kura |
| SVN | Slovenya | Orta | Orta küçük | doğrulama | kura |
| HRV | Hırvatistan | Orta | Orta küçük | keşif | kura |
| SVK | Slovakya | Orta | Orta küçük | keşif | kura |
| MLT | Malta | Orta | Orta küçük | keşif | kura |
| FIN | Finlandiya | Doğu | Doğu büyük | doğrulama | kura |
| GRC | Yunanistan | Doğu | Doğu büyük | keşif | kura |
| HUN | Macaristan | Doğu | Doğu büyük | keşif | kura |
| POL | Polonya | Doğu | Doğu büyük | doğrulama | kura |
| LTU | Litvanya | Doğu | Doğu büyük | keşif | kura |
| EST | Estonya | Doğu | Doğu küçük | doğrulama | kura |
| BGR | Bulgaristan | Doğu | Doğu küçük | doğrulama | kura |
| ROU | Romanya | Doğu | Doğu küçük | keşif | kura |
| CYP | Kıbrıs | Doğu | Doğu küçük | keşif | kura |
| LVA | Letonya | Doğu | Doğu küçük | keşif | kura |
| LIE | Lihtenştayn | — | — | bölme dışı | bölme dışı: Veri yalnız 2022–2025; eğitim döneminde yok (Karar 1) |

## Denge (yalnız yapısal)
| Grup | Ülke | 2005–2016 N toplamı | N medyanı | Seri sayısı | Seri uzunluğu medyanı |
|---|---|---|---|---|---|
| dogrulama | 15 | 3854692 | 243742 | 390 | 21 |
| kesif | 15 | 2572690 |  90599 | 390 | 21 |

## Bundan sonraki kurallar
- Doğrulama grubunun direnç değerlerine (R, I, S, %R) temel model (7. adım) ve benzetim (8. adım) bitmeden dokunulmaz.
- 4. adımın direnç özetleri yalnız keşif grubundan ve eğitim döneminden çıkarılır; yapısal özetler bütün ülkelerden.
- Ek 1'de görülen iki ilaç–bakteri çifti (P. aeruginosa piperasilin-tazobaktam, E. coli aminoglikozitler) H1'in doğrulamasında kullanılmaz (Rehber 02, H1 öngörü 3).
- Güç yetmezse: önce eğitim 2000'den başlatılır; yetmezse keşiften doğrulamaya ülke aktarılır (sapma; kuralı ön kayıtta).
