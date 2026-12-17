# Makaleye eklenecekler (yan sohbet notları)

Bu dosya, kullanıcının sohbette "ekle" dediği maddeleri toplar. Her madde: ne söylenecek, nereye girecek, dayanağı ve dikkat edilecekler. Makale sayıları kuralı (CLAUDE.md kural 2) geçerlidir; buradaki sayılar yalnız benzetimden gelir.

---

## 1. COVID ile standart değişikliğinin çakışması: tanımlanabilirlik sorunu ve yöntemsel ders

**Eklenme:** 16.12.2026

**Ana mesaj:** Standart değişikliği bir kriz dönemiyle (COVID) aynı yıla ve büyük ölçüde aynı gruplara denk geldiğinde, iki etki veride birbirinden ayrılamaz. Bu durumda değişikliğin etkisine ilişkin kestirimler istatistiksel olarak anlamlı yorumlanamaz.

**Nereye:** Tartışma bölümü (birinci sorunun neden keşifsel kaldığı ve yöntemsel dersi); Sınırlılıklar bölümüne kısa not.

**Dayanak (benzetim):**
- 2020 kohortundaki standart değişikliği (aminoglikozitler) COVID şokuyla aynı yıla denk geliyor; iki etki büyük ölçüde aynı grupları (hastane kaynaklı bakteriler) etkiliyor.
- Etki konmamış yapay verilerde, COVID varken test %20–56 oranında "etki var" dedi (beklenen yaklaşık %5).
- Bu nedenle birinci soru ön kayıtta önceden bağlanmış kurala göre "keşifsel" raporlanır; COVID'i ayrıca hesaba katan model ek duyarlılık analizi olarak yanında gösterilir.
- Kaynak: `output/08_benzetim/rapor/09a_l01_covid_tip1_karari.csv`, `output/sapmalar.md` S-11.

**Dikkat edilecekler:**
1. Kanıt benzetimden gelir, gerçek veriden değil; benzetimdeki COVID modeli etkiyi abartıyor olabilir. Önerilen ifade: "Bu tasarımda, bu zamanlama çakışmasıyla, iki etki güvenilir biçimde ayrıştırılamıyor."
2. Genelleme yapılmaz: karbapenemlerdeki 2019 değişikliğinin yalnız ilk yılı COVID'den öncedir; sonraki yılları (2020–2021) yine çakışır. Çakışma iki kohortu da etkiler, farkı derecededir (bkz. madde 2).
3. "Kriz zamanında değişiklik yapılmasın" yerine uygulanabilir öneriler (krizler önceden bilinemez):
   - Geçiş döneminde eski ve yeni kesim noktalarıyla bir süre paralel raporlama;
   - Sınıflandırmanın yanında ham ölçümlerin (MIC, zon çapı) saklanması;
   - Ülkeler arasında kademeli uygulama.

**Çerçeve:** Olumsuz sonuç katkıya dönüşür: "bu veri yapısında etkinin neden ayrıştırılamadığını gösterdik ve gelecekte bunun nasıl önlenebileceğini öneriyoruz."

---

## 2. 2019 kohortunun ilk yıl etkisi: "en temiz pencere"

**Eklenme:** 16.12.2026

**Ana mesaj:** 2019 kohortunda (karbapenemler) değişikliğin ilk yılı COVID'den öncedir. Bu kohortun ilk yıl etkisi ayrıca gösterilirse okur, standart değişikliğinin COVID karışmadan gözlenebildiği tek pencereyi görür.

**Nereye:** Bulgular (birinci sorunun ikincil sonuçları), Tartışma'da madde 1'in yanında.

**Dayanak:** Ön kayıtta kohort başına etkiler zaten ikincil analiz olarak var (Bölüm 7.4). Yeni test eklenmez; var olan ikincil sonucun ilk yıl katsayısı ayrıca vurgulanır.

**Dikkat edilecekler:**
1. Yalnız ilk yıl temizdir; 2019 kohortunun sonraki yılları (2020–2021) yine COVID'le çakışır.
2. Tek yıl, tek kohort: belirsizlik geniş olacaktır; sonuç keşifsel ve betimleyici sunulur, doğrulayıcı karar diline çevrilmez.
3. Logit yanıtta 2019 kohortunda yalnız *P. aeruginosa* karbapenem kalır (Bölüm 7.2); bu sınırlılık aynı yerde belirtilir.
4. Bu vurgu, sonuç görülmeden önce burada kayda geçmiştir; gerçek sonuca göre seçilmiş bir pencere olmadığı böylece gösterilebilir.

---

## 3. Ön kayıtlı benzetimin işlevi: yöntem katkısı olarak sunulması

**Eklenme:** 16.12.2026

**Ana mesaj (önerilen cümle):** "Tasarımı veri açılmadan önce benzetimle denetledik; denetim, bu zamanlama çakışmasında etkinin ayrıştırılamayacağını gösterdi ve önceden bağlanmış kural uygulandı."

**Nereye:** Yöntem bölümünün benzetim alt başlığı ve Tartışma'da yöntem katkıları; Özet'te tek cümle düşünülebilir.

**Neden önemli:** Ön kayıtlı benzetimin ne işe yaradığını gösteren somut bir örnek. Benzetim olmasaydı gerçek veride çıkacak bir "etki" COVID'den mi standart değişikliğinden mi geldiği bilinmeden yorumlanacaktı. Benzetim sorunu veri açılmadan yakaladı; karar kuralı sonuçtan önce yazılmış olduğu için uygulanması keyfi değildir.

**Dayanak:** Kural sonuç görülmeden önce bağlandı (`output/sapmalar.md` S-10 madde 6); benzetim sonucu ve kuralın uygulanması S-11; kayıtların tarihleri git geçmişinde.

**Dikkat edilecekler:**
1. Sıra açıkça yazılmalı: önce kural (S-10), sonra benzetim sonucu, sonra uygulama (S-11). Katkının değeri bu sıradan gelir.
2. Ayarlı kritik değerle düzeltme denemesinin reddedildiği de (güç kaybı) dürüstçe belirtilir; "sorun çıktı, kuralı uyguladık" kadar "düzeltmeyi denedik, olmadı" da önemli.
3. Madde 1 ve 2 ile birlikte tek bir anlatı oluşturur: sorun (çakışma) → nasıl bulundu (benzetim) → ne yapıldı (keşifsel + temiz pencere) → öneri.

---

## 4. Duyarlılık analizine köprü: kısmi ayrıştırma

**Eklenme:** 16.12.2026

**Önerilen cümle:** "Çakışmayı tamamen çözen bir yöntem yok; ülkeler arası COVID şiddeti farkı kısmi bir ayrıştırma sağlar ve sonuçlarını yanında gösteriyoruz."

**Nereye:** Tartışma; madde 1'deki sorunun ardından, COVID'li ek analizin sonuçlarına geçişte.

**Mantık:** COVID her ülkeyi aynı şiddette vurmadı (aşırı ölüm oranları farklı). Standart değişikliği ise bütün ülkelerde aynı yıl oldu. Bu fark, iki etkiyi tamamen değil ama kısmen ayırmaya izin verir: COVID'in hafif geçtiği ülkelerde görülen değişim, standart değişikliğine daha fazla yüklenebilir. İkinci kaynak COVID sonrası yıllardır (2022–2025): COVID terimi bu yıllarda sıfırdır, standart değişikliğinin etkisi ise sürer.

**Dayanak:** COVID yoğunluğu (Eurostat aşırı ölüm) × grup terimli ek model; körlük öncesi kilitlendi (`output/sapmalar.md` S-11, Karar 2).

**Dikkat edilecekler:**
1. "Kısmi" vurgusu korunmalı: ek model benzetimde sınanmadı, I. tip hatası bilinmiyor; sonuçları keşifsel duyarlılık olarak sunulur, karar vermez.
2. Ayrıştırma, COVID etkisinin aşırı ölümle doğrusal ölçeklendiği varsayımına dayanır; bu varsayım açıkça yazılır.
3. Ana modelle yan yana tablo: iki kestirim benzerse "COVID düzeltmesi sonucu değiştirmiyor", farklıysa "çakışma sonucu belirleyici biçimde etkiliyor" yorumu yapılır; hangisinin çıkacağı önceden bilinmez.

---

## 5. Gözetim verisine kriz ve ölçüm koşullarının etiketlenmesi (öneri)

**Eklenme:** 16.12.2026

**Ana mesaj:** Krizler önceden bilinemez, ama etkileri ölçülebilir kılınabilir: gözetim verisi kriz ve ölçüm koşullarını kayıt anında kendi içinde taşımalı.

**Nereye:** Tartışma bölümünün öneriler kısmı (madde 1'deki üç önerinin yanına dördüncü öneri olarak); Sonuç bölümünde tek cümle.

**Tartışma için taslak paragraf:**
"Bu çalışmada COVID döneminin etkisini, direnç verisinin kendisinde bulunmayan dış kaynaklardan (aşırı ölüm istatistikleri) sonradan kurmak zorunda kaldık. Gelecekteki salgın ve krizlerde bu durumun önüne geçmek için, direnç gözetim verisinin ülke ve dönem bazında üç tür bağlam bilgisini kayıt anında ve standart tanımlarla taşımasını öneriyoruz: (i) kriz döneminin başlangıç ve bitişi; (ii) krizin şiddetini gösteren sürekli bir ölçü; (iii) gözetim sürecindeki değişiklikler, yani test hacmi, raporlayan laboratuvar sayısı, hasta karışımı ve standart değişikliklerinin yürürlük tarihleri. Bu bilgiler, kriz etkisinin modele doğrudan girmesini, şiddete göre derecelendirilmesini ve direncin gerçek değişimiyle ölçüm sürecindeki değişimin birbirinden ayrılmasını sağlar. Ancak bağlam bilgisi tek başına yeterli değildir: kriz ile standart değişikliği aynı anda ve aynı gruplarda gerçekleşirse iki etki yine ayrıştırılamaz. Bu nedenle öneri, geçiş döneminde paralel raporlama ve kademeli uygulama önerilerinin yerine değil, yanına konmalıdır."

**Sonuç için tek cümle:**
"Gözetim sistemlerinin kriz ve ölçüm koşullarını veriyle birlikte kaydetmesi, gelecekteki krizlerin etkisini sonradan tahmin edilen değil, doğrudan ölçülen bir büyüklüğe dönüştürür."

**Dayanak:** Bu çalışmada COVID şiddeti direnç verisinde yoktu; Eurostat aşırı ölümünden kuruldu (ön kayıt Bölüm 4 tablosu gösterge 4 ve Bölüm 8; S-11 Karar 2).

**Dikkat edilecekler:**
1. Kurum adı (ECDC, DSÖ) verilmez; öneri genel tutulur.
2. Ayrıntılı alan listesi gerekirse ek tabloya konur; ana metinde üç başlık yeterli.
3. "Sorunu çözer" iddiası kurulmaz; sınır cümlesi korunur (madde 1 ve madde 4 ile tutarlı).

---

## 6. Ön kayıtlı çoklu evren analizinin yapılmaması (sapma)

**Eklenme:** 17.12.2026

**Ana mesaj:** Ön kayıt Bölüm 12'de planlanan çoklu evren analizi (Ek D'deki 179 geçerli birleşim; "sağlam / yönce sağlam / sağlam değil" etiketleri; spesifikasyon eğrisi ve çatal başına varyans payı) yapılmadı. Bu, gerekçesiyle birlikte sapma olarak raporlanır.

**Nereye:** Yöntem bölümünde sapmalar tablosu; Sınırlılıklar'da tek cümle.

**Önerilen cümle:** "Ön kayıtta planlanan çoklu evren analizi yapılmamıştır; birincil sonuçların sağlamlığı bunun yerine önceden belirlenmiş duyarlılık analizleriyle (dengeli panel, kompozisyon kovaryatları, olaylı ülke–yılların dışarıda bırakılması, bir ülke dışarıda, Callaway–Sant'Anna kestiricisi, ülke-eşit ağırlık) değerlendirilmiştir."

**Dayanak:** Kullanıcı kararı, körlük açılmadan önce (17.12.2026); sapma kaydı `output/sapmalar.md`.

**Dikkat edilecekler:**
1. Karar körlük açılmadan önce verildi; sonuç görülerek seçilmiş bir eksiltme olmadığı tarih ve commit ile gösterilir.
2. Çoklu evren hipotez kararlarına girmiyordu (yalnız sağlamlık etiketi); bu yüzden birincil karar kuralları etkilenmez.
3. Okur için kayıp: ön kayıttaki "sağlam" etiketi verilemez. Sağlamlık yalnız yukarıdaki duyarlılık analizleriyle anlatılır; "çoklu evrende sağlam" gibi bir ifade kullanılmaz.

---

## 7. H1-logit: beklenenin tersi yönde küçük ama tutarlı düşüş (keşifsel bulgu)

**Ana mesaj:** Standart değişikliğinden sonra etkilenen gruplarda logit düzeyde ortalama etki (ATT) hipotezin tersi yönde, negatiftir: −0,139 (SE 0,035; %95 GA −0,221 – −0,058; odds oranı ≈ 0,87). Dengeli panelde −0,109, kompozisyon kovaryatlarıyla −0,077; hepsi sıfırın altında. Hipotez tek yönlü (δ > 0) olduğu için H1 testi bunu "etki gösterilemedi" diye sonuçlar (Holm p = 1); ters yönlü kayma ayrı, keşifsel bir bulgu olarak yazılır.

**Nereye:** Bulgular, H1 alt bölümü (keşifsel); Tartışma'da makalenin "standart değişikliği direnci şişirdi" yorumuyla karşılaştırma (Ç-23 sonrası).

**Önerilen cümle:** "H1 ön kayıtlı (keşifsel statülü) testi etkiyi gösteremedi; logit düzeydeki kestirim ise hipotezin tersi yönde küçük bir düşüşe işaret etti (OR ≈ 0,87; %95 GA 0,80–0,94). Bu, ön kayıtlı bir beklentiye dayanmayan, veri görüldükten sonra gözlenen bir bulgudur ve doğrulama gerektirir."

**Dayanak:** `output/12_h1/01_h1_varyantlar.csv`, `output/15_kompozisyon/03_hd_karari.csv` (H1-logit "kompozisyon değişimiyle açıklanmıyor"), `notlar/47-hipotezler-sonuclar-esikler.html`, S-11 (keşifsel statü).

**Dikkat edilecekler:**
1. Ön kayıtlı karar "etki gösterilemedi"dir; ters yönlü kayma karar kuralına girmez ve "etki yok" ya da "direnç azaldı" diye yazılmaz.
2. Çoklu test: H1 keşifsel ve ikincil aileye (S-21) girmez; ters yön tek bir post hoc gözlemdir.
3. Ç-23'te makalenin yönü ve büyüklüğüyle karşılaştırılır; makalenin sayıları bu karşılaştırmadan önce hesaplarda kullanılmaz.
4. Öncül (pre-trend) logit için TOST geçti (en geniş %90 GA 0,096 < 0,31); plasebo kontrollerinden 1/8'i sıfırı dışlıyor (koşul 3b sağlanmadı), yani bu kayma tamamen standart değişikliğine bağlanamaz.
