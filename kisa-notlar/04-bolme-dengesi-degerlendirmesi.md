# Kısa not 04 · Ülke bölmesinin dengesi: sorun mu, hata var mı? (09.12.2026)

**Soru (kullanıcı):** Kurada görülen üç durum istatistiksel olarak sorun mu; tabakalamayı doğru yaptık mı, hata yaptık mı?
1. Doğrulama grubunun 2005–2016 toplam N'i keşif grubunun yaklaşık 1,5 katı (3,85 milyon / 2,57 milyon; medyan 243.742 / 90.599). En büyük ülkeler (Fransa, Almanya, Hollanda) doğrulamaya düştü.
2. Bölgelerde keşif / doğrulama dağılımı: Batı 4 / 6, Orta 5 / 5, Doğu 6 / 4.
3. Hollanda ve Almanya ikisi de doğrulama grubuna düştü.

Kaynak: `output/03_bolme/` (`k1_bolme.csv`, `02_denge_yari.csv`), rapor 00 Bölüm 7.

## Yanıt

**Uygulamada hata yok.** Kura önceden yazılmış kurala birebir uydu: tohum (`20261208`) önceden seçildi, kura bir kez çekildi, aynı tohumla tekrar çekilince aynı sonucu verdi, direnç değerleri okunmadı.

**1,5 kat N farkı yanlılık yaratmaz.** Rastgele atamanın değeri her kurada mükemmel denge vermesinden değil, farkın seçimimizden bağımsız (tesadüfi) olmasından gelir. Etkisini azaltanlar:
- Modeller yüzde değil R ve N sayımlarıyla kurulur; büyük ülkenin kesinliği hesaba girer.
- log N kurguda kovaryattır.
- Ülke modelde rastgele etkidir.

**Asıl risk genelleme:** Model daha küçük ülkelerle kurulup daha büyüklerde sınanacak.
- 7. adımda (temel model) modelin N aralığının tamamında iyi çalışıp çalışmadığı denetlenecek.
- Gerekirse "büyük ülkeler hariç" duyarlılık analizi yapılır.
- Olumlu yanı: doğrulamada hücre başına izolat daha çok, testlerin gücü artar.

**Tasarım daha iyi olabilirdi (sınırlılık).** Medyandan ikiye bölme yalnız büyük ile küçüğü ayırır; sınıfın içindeki farkları dengelemez (ör. Batı büyük: Fransa 835 bin, Portekiz 297 bin). 30 ülkelik bir çalışmada daha uygun yöntem **eşleştirilmiş çift kurasıdır**:
- Her bölgede ülkeler N'e göre sıralanır ve yan yana iki ülke bir çift olur.
- Her çiftte biri kurayla keşfe, öbürü doğrulamaya gider.
- N dengesi neredeyse kendiliğinden sağlanır; 5'li tabakalardaki 2'ye 3 bölünme sorunu da olmazdı.

Bu, Claude'un önerdiği yöntemin zayıf yanıydı; raporun sınırlılıklar kısmına yazılmalı.

**Kura yeniden çekilmez.** Sonucu gördükten sonra kurayı değiştirmek "tek kura" ilkesini bozar. Sapma olarak yazılması gerekir ve okurda "uygun kura aranmış" şüphesi doğurur. Doğru yol:
- dengesizliği raporlamak (rapor 00, Bölüm 7 "Değerlendirme"de yazılı);
- log N'i modelde tutmak;
- 7. adımda N aralığı denetimini yapmak.

**Bölgelerdeki 4/6 ve 6/4 dağılımı sorun değil.** 5'li tabakaların kaçınılmaz sonucu; her bölge iki grupta da temsil ediliyor.

**Hollanda ve Almanya istatistiksel sorun değil.** Rehber 02 (H1, öngörü 3) gereği Ek 1'de görülen iki ilaç–bakteri çifti (*P. aeruginosa* piperasilin-tazobaktam, *E. coli* aminoglikozitler) H1'in doğrulamasından çıkarılır. Bu iki ülkenin diğer serileri kör kalır.

## Yapılacaklar
- [ ] Rapor 00 (ya da son rapor) sınırlılıklarına: medyan bölmesinin N'i sınıf içinde dengelemediği; eşleştirilmiş çift kurasının daha iyi olacağı.
- [ ] 7. adım: modelin büyük N'li ülkelerde uygunluğu denetimi; gerekirse büyük ülkeler hariç duyarlılık analizi (ön kayda yazılır).
- [ ] Ön kayıt: log N kovaryatı ve Hollanda–Almanya çiftlerinin H1 doğrulamasından çıkarılması açıkça yazılır.
