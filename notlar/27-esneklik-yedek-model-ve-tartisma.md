# Esneklik kuralı, yedek model ve tartışma konuları

*10.12.2026 · Karar belgesi ve tartışma notu. Hiçbir hesap yapılmadı. Bölüm 2.1'deki kapsama sayıları normal dağılım üzerinde saf aritmetiktir, veriye dokunmaz.*

Kullanıcının 10.12.2026 tarihli isteği:
1. Bu çalışmaya özgü kural ve ölçütler (`notlar/26`, Bölüm C'deki 🔴 kurallar) esnetilebilsin; bu, kilide eklensin.
2. İki model denendikten sonra otomatik olarak keşifsele geçilmesin; eldeki verilere bakılarak yeni bir model denenebilsin.
3. Dört konu tartışılacak: z², olay listesinin eşikleri, etki büyüklükleri ve güç, Bölüm 12.

1. ve 2. maddeler rehberlerin ve CLAUDE.md'nin sapma kurallarına dokunuyor. CLAUDE.md'ye göre bu durumda önce sorulur. Bu yüzden ikisi aşağıda seçenekleriyle soruluyor. **Ön kayda henüz bir şey eklenmedi.**

---

## 1. Kilide eklenecek iki kural (karar bekliyor)

### 1.1 Bu çalışmaya özgü kuralların değiştirilebilmesi

**Rehberler ne diyor?**
- R kılavuzu, "Claude Code için kurallar" madde 2: "Yalnız ön kayıtta yazılı hipotezleri, testleri, α'yı ve karar kurallarını uygula. Bir sapma gerekiyorsa durdur ve sor; sapmayı `output/sapmalar.md`'ye gerekçesiyle yaz."
- Rehber 02, s. 22: ön kayıttan her sapma raporda ayrı bir tabloda, gerekçesiyle verilir.
- K1: doğrulama ülkelerine temel model ve benzetim bitmeden dokunulmaz.

Yani rehberler kuralların değiştirilmesini **yasaklamıyor**. İstedikleri tek şey, değişikliğin görünür olması: durulur, sorulur, yazılır, raporlanır.

**Asıl önemli olan: değişikliğin ne zaman yapıldığı.**
- **Doğrulama verisi açılmadan önce** (ön kayıt Bölüm 14, adım 4'ten önce) yapılan bir değişiklik sonucu görmeden yapılmıştır. Doğrulayıcılığı bozmaz.
- **Açıldıktan sonra** yapılan bir değişiklik sonuç görülerek yapılmış olabilir. Ön kaydın önlemeye çalıştığı şey tam olarak bu: kuralı, sonucu anlamlı yapacak yöne çekmek [L2, L3]. Böyle bir değişiklikle verilen karar doğrulayıcı sayılamaz.

**Literatür.** Sapmalar ön kayıtlı çalışmalarda yaygındır ve çoğu zaman raporlanmaz [L68]. Bugünkü öneri sapmayı yasaklamak değil; ne zaman ve neden yapıldığını standart bir biçimde raporlamaktır:
- Lakens (2024), *Collabra: Psychology* 10(1): ne zaman sapılabileceğine dair ilkeli bir yaklaşım ([TU/e kaydı](https://research.tue.nl/en/publications/when-and-how-to-deviate-from-a-preregistration/)).
- Willroth ve Atherton (2024), *AMPPS*: sapma raporlama şablonu ([dergi](https://journals.sagepub.com/doi/10.1177/25152459231213802)).

| | Ne yazılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Değişiklik penceresi.** `notlar/26` Bölüm C'deki 15 kural değiştirilebilir. Her değişiklikte durulur, sana sorulur ve `output/sapmalar.md`'ye gerekçe, tarih ve **o ana kadar hangi verinin görüldüğü** yazılır. **Doğrulama verisi açılmadan önceki** değişiklik ön kayda "ek" olarak işlenir ve birincil kural olur. **Açıldıktan sonraki** değişiklikte iki kuralın sonucu yan yana raporlanır; doğrulayıcı karar ön kayıttaki kuralla verilir, yeni kural "sapma sonrası" etiketiyle yanında gösterilir | ✓ R kılavuzu madde 2, Rehber 02 s. 22 ve K1 ile birebir uyumlu | İstediğin esneklik var: kurallar değişebilir. Açılmadan önceki değişiklikler hiçbir şey kaybettirmez. Açıldıktan sonra değişiklik yine yapılabilir ve raporlanır, ama doğrulayıcı iddiayı taşımaz |
| **B** | Değişiklik her zaman yapılabilir ve **yeni kural birincil olur**. Doğrulama verisi açıldıktan sonra değişen bir kuralla verilen karar "keşifsel" etiketlenir; eski kuralın sonucu da raporlanır | ~ İzinli, ama açılmadan sonraki değişikliklerde çalışmanın doğrulayıcı niteliği o hipotez için kaybolur | Daha esnek. Bedeli: açılmadan sonra kural değişirse o hipotezin sonucu "keşifsel"e düşer |
| **C** | Yeni bir kural yazılmaz. Bugünkü hâliyle her sapma tek tek sorulur ve yazılır | ✓ | Esneklik yine var, ama önceden yazılmış bir usulü yok |

**Önerim: A.** İstediğin esnekliği verir. Doğrulama verisi açılana kadar kuralların hepsini serbestçe tartışıp değiştirebiliriz; tartışacağımız dört konu da bu pencerenin içinde. Açıldıktan sonra da değişiklik yapılabilir; yalnız doğrulayıcı karar ön kayıttaki kuralla verilir. Bu, seni "sonuca bakıp kural değiştirdi" eleştirisine karşı korur.

**Değişmeyenler (her seçenekte):** hipotezler (H_A, H1–H3, H_D), α = 0,05 ve birincil testlerin kendisi. Bunlar "bu çalışmaya özgü kural" değil, çalışmanın sorusu. Bunların değişmesi her zaman olağan sapma usulüyle sorulur.

### 1.2 Temel model geçemezse: otomatik keşifsel yerine yeni model

**Ön kayıt bugün ne diyor (Bölüm 5.4):**
- Bayesçi model "iyi model" kuralını geçemezse karma model denenir.
- İkisi de geçemezse bütün sonuçlar keşifsel etiketlenir.

**Rehber 02 ne diyor (s. 11):** "Model bu testleri geçemezse Aşama 4'e geçilmez. Önce model düzeltilir ve bu düzeltme 'keşifsel' diye raporlanır."

Yani rehber modelin **düzeltilmesini** öngörüyor; "iki denemede dur" demiyor. İsteğin rehberle uyumlu. Ön kayıttaki kural rehberden daha katı kalmış.

**Hangi veriye bakılabilir?**
- ✓ **Keşif ülkelerinin 2005–2016 verisi:** eğitim dönemi ve iç doğrulama dilimi. Keşif grubunun var olma nedeni zaten bu: model burada kurulur ve düzeltilir.
- ✗ **Doğrulama ülkeleri ve 2017–2025:** K1 ve CLAUDE.md gereği temel model ve benzetim bitmeden dokunulmaz. Model seçimi için bunlara bakılırsa hipotez testleri doğrulayıcı olmaktan çıkar.

**Bir dikkat noktası.** Yeni model 2015–2016 dilimindeki başarısına bakılarak seçilirse, "iyi model" sınavı artık bağımsız bir sınav olmaz; model o iki yıla uydurulmuş olabilir (aşırı uyum). Rehberin "düzeltme keşifsel raporlanır" demesinin nedeni bu. Hipotez testleri ise etkilenmez: onlar hâlâ hiç görülmemiş doğrulama ülkelerinde yapılır.

| | Ne yazılır | Rehbere göre | Seçersen sonucu |
|---|---|---|---|
| **A** | **Model düzeltme döngüsü.** Bayesçi model ve karma model geçemezse durulur ve sana sorulur. Keşif verisine (2005–2016) bakılarak yeni bir model önerilir; her deneme ayrı onayınla çalışır ve kaydedilir (kaçıncı deneme, ne değişti, neden). Deneme sayısına sınır yok. Geçen model "düzeltilmiş temel model" olur. Rehber gereği düzeltme ve kaç deneme yapıldığı keşifsel olarak raporlanır. Hipotez testleri doğrulama ülkelerinde ön kayıttaki biçimde, doğrulayıcı olarak yapılır | ✓ Rehber 02 s. 11 ("önce model düzeltilir") ve K1 | Otomatik keşifsel yok. Model kurulana kadar denenir. Raporda "temel model n. denemede kuruldu; düzeltme keşifsel" satırı olur |
| **B** | A ile aynı; ek olarak bir aşırı uyum koruması: düzeltilmiş model "iyi model" kuralını keşif ülkelerinde **bir ülke dışarıda** biçiminde de geçmelidir (her seferinde bir ülkenin 2015–2016'sı, o ülke olmadan kurulan modelle tahmin edilir) | ✓ Rehber 02 s. 11; jackknife rehberde var (s. 27) | Daha güvenilir bir "iyi model" sınavı. Bedeli: her deneme 15 kat daha çok model uyumu, yani bulutta daha çok hesap |
| **C** | Bugünkü kural kalır: iki model geçemezse keşifsel | ✓ ama rehberden katı | Senin istediğin değil |

**Önerim: A.** İstediğin şey bu ve rehberin kendi cümlesine dayanıyor. B daha sağlam ama hesap yükünü 15 katına çıkarıyor. İstersen A'yı seçip B'yi "deneme sayısı 3'ü geçerse" diye koşula bağlayabiliriz.

**Bir yorum notu.** Rehberin cümlesi "düzeltme keşifsel raporlanır" diyor, "hipotez sonuçları keşifsel olur" demiyor. A'daki "hipotez testleri doğrulayıcı kalır" ifadesi benim yorumum. Gerekçesi şu: model seçimi doğrulama verisi görülmeden yapılıyor. Bu yorumu kabul etmezsen A'nın son cümlesi "hipotez sonuçları da 'düzeltilmiş modelle' notuyla raporlanır" diye yazılabilir.

---

## 2. Tartışma konuları (karar yok; önce anlatım)

Önerdiğim sıra: önce z² (her şeyin temeli), sonra etki büyüklüğü ve güç (z²'ye dayanıyor), sonra Bölüm 12, en son olay eşikleri. Dördü de doğrulama verisi açılmadan önceki pencerede; 1.1 A seçilirse hepsi serbestçe değiştirilebilir.

### 2.1 z²: ne ölçüyor, neden kullanıyoruz?

**Bir benzetmeyle.** Bir hava tahmincisi her gün "yarın 20 °C, ±3 derece" diyor. Bir gün sıcaklık 26 °C çıkıyor.
- Tahmincinin hatası 6 derece; kendi söylediği belirsizlik 3 derece.
- **z = 6 / 3 = 2**: hata, tahmincinin kendi beklediğinin 2 katı.
- **z² = 4**.

Tahminci dürüstse (belirsizliği doğru söylüyorsa) z² uzun vadede ortalama **1** çıkar.
- Ortalama 1'in üstüne çıkarsa tahminci kendine fazla güveniyor demektir: aralıkları dar.
- Altına inerse aralıkları gereksiz geniş.

**Bizim çalışmada.** Tahminci, 2014'e kadarki veriyle kurulup dondurulmuş temel model. Her ülke, her seri, her yıl için şunu yapıyor:
- Bu yılın direnç oranını geçen yıla kadarki veriyle tahmin ediyor.
- Tahminin belirsizliğini söylüyor. Bu belirsizlik az izolattan gelen şans oynamasını, serinin kendi oynaklığını ve modelin kendi belirsizliğini içeriyor.

z = (gözlenen − tahmin) / belirsizlik. z² bunun karesi.

**z²'nin ortalaması ile tahmin aralıklarının doğruluğu arasındaki bağ** (normal dağılım varsayımıyla saf aritmetik):

| z²'nin ortalaması | Gerçek hata, modelin söylediğinin kaç katı | Modelin "%95" aralığı gerçekte yüzde kaç tutuyor |
|---|---|---|
| 1,00 | 1,00 | %95,0 |
| 1,17 | 1,08 | %93,0 |
| 1,42 | 1,19 | %90,0 |
| 2,00 | 1,41 | %83,4 |
| 4,00 | 2,00 | %67,3 |

Bu tablo, ön kayıttaki iki eşiğin nereden geldiğini gösteriyor: 0,17'lik artış kapsamanın %93'e, 0,42'lik artış %90'a düşmesi demek.

**Neden doğrudan direnç oranı değil de z²?** Dört gerekçe var:
1. **Araştırmanın sorusu bu.** Soru "direnç arttı mı" değil, "direnç değişimleri öngörülebilir mi, ve bir yıldan sonra öngörülemez mi oldu". Makale de yıllar arası değişkenliğin yapısını soruyordu. z² doğrudan öngörülebilirliği ölçer.
2. **Ölçek farkını yok eder.** İzlanda'da 30 izolatlık bir seride 5 puanlık oynama sıradandır; Almanya'da 5000 izolatlık bir seride olağanüstüdür. z, her hücreyi kendi beklenen belirsizliğine böler. Böylece küçük ve büyük ülkeler, oynak ve sakin seriler aynı ölçekte karşılaştırılabilir.
3. **Yöne bakmaz.** Bir standart değişikliği bazı serilerde oranı artırabilir, bazılarında azaltabilir; COVID de öyle. z² iki yöndeki şaşırmayı da "bozulma" olarak sayar. Düzeye bakan bir ölçüde ise zıt yönler birbirini götürebilir.
4. **Tahmin aralıklarına doğrudan bağlı.** Yukarıdaki tablo bunu gösteriyor; "model bozuldu" sözü bir sayıya dönüşüyor.

**Zayıf yanları:**
- **Çok çarpık.** Model doğruyken bile z²'lerin yarısı 0,455'in altında, yaklaşık %5'i 3,84'ün üstündedir. Ortalama birkaç büyük değere çok duyarlıdır. Bu yüzden ön kayıtta CR2, wild bootstrap, permütasyon ve "uç ülke–yıl" çatalı var.
- **Modele bağlı.** Model en başta kötüyse her yerde z² büyür ve "bozulma" anlamsızlaşır. "İyi model" kuralı bunun için var.
- **Yorumu dolaylı.** "z² 0,42 arttı" bir hekim için bir şey ifade etmez. Bu yüzden ön kayıt düzey yanıtını (logit oran) ikincil olarak da raporluyor ve etkileri kapsamaya çeviriyor.
- **Literatürdeki karşılığı.** Standartlaştırılmış tahmin hatası ve kalibrasyon standart kavramlar [L23]. Ama z²'yi farkların farkında yanıt olarak kullanmak bu çalışmanın bir uyarlaması (`notlar/26`, 🟡).

**Seçenekler (tartışma için):**

| Ölçü | Neyi ölçer | Artısı | Eksisi |
|---|---|---|---|
| **z²** (bugünkü) | Şaşırmanın karesi | Kapsamaya doğrudan bağlı; varyans sorusuna birebir | Çok çarpık; uçlara duyarlı |
| \|z\| | Şaşırmanın büyüklüğü | Uçlara daha az duyarlı | Ortalaması kapsamaya daha dolaylı bağlı |
| log z² | Şaşırmanın logaritması | Çarpıklığı büyük ölçüde giderir | z = 0'a yakın değerlerde kararsız; yorumu zor |
| Kapsama (0/1) | Gözlem aralığın içinde mi | En kolay yorum | Bilgi kaybı: "biraz dışarıda" ile "çok dışarıda" aynı |
| PIT | Gözlemin tahmin dağılımındaki yüzdeliği | Tahmin değerlendirmesinde en genel ölçü [L23] | Farkların farkına yanıt olarak alışılmadık |
| Logit düzey | Oranın kendisi | Hekim için doğrudan anlamlı | Başka bir soruyu yanıtlar ("arttı mı", "öngörülebilir mi" değil) |

**Tartışmada konuşmak istediğim sorular:**
- Araştırmanın sorusu "öngörülebilirlik" mi, yoksa "direnç düzeyi" mi? Hangisi birincil olmalı?
- z²'nin çarpıklığı için mevcut önlemler yeterli mi, yoksa birincil yanıt \|z\| ya da log z² mi olmalı?

### 2.2 Etki büyüklükleri (0,17 ve 0,42) ve güç ölçütü

**Ne diyor:** Benzetimde iki etki büyüklüğü kullanılıyor:
- **Küçük:** z² ortalamasında 0,17 artış. Modelin %95 aralığı gerçekte %93 tutuyor; bu, "iyi model" kuralının alt sınırı.
- **Orta:** 0,42 artış. Aralık gerçekte %90 tutuyor; her 10 tahminden biri dışarıda.

**Güç ölçütü:** Orta etki gerçekten varsa, H1 ve H2'nin testinin bunu en az %80 olasılıkla bulması gerekiyor. Bu, tek yönlü α = 0,05 / 3 ≈ 0,0167 ile hesaplanıyor.

**Neden 0,05 / 3?** Üç birincil hipotez Holm'la düzeltiliyor. Holm'un en katı basamağında eşik 0,05 / 3'tür. Güç bu en kötü durumda hesaplanırsa, gerçek güç ondan düşük olamaz. Bu ihtiyatlı bir seçim.

**Neden %80?** Cohen'in (1988) önerdiği ve en yaygın kullanılan eşik [L70]. Bilimsel bir zorunluluk değil, bir gelenek.

**Neden küçük etkiye değil de orta etkiye?** 15 ülkeyle küçük etkiyi %80 güçle bulmak büyük olasılıkla mümkün değil. O zaman yedek kurallar (eğitim 2000'den, sonra keşifsel) hemen devreye girer (Paket 5, 5.1'de seçenek B). Küçük etkinin gücü de raporlanır, ama kural ona bağlı değil.

**Bu kararın geldiği yer:** Paket 5, Karar 5.1A (`notlar/21`).

**Tartışmada konuşmak istediğim sorular:**
- %93 ve %90 kapsama, uygulamada "önemli bozulma" için doğru sınırlar mı? Örneğin bir hekim için %90 kapsama kabul edilebilir mi?
- Güç ölçütü H3'ü de kapsamalı mı? Bugün H3 için yalnız yanlış alarm denetleniyor.
- α / 3 yerine Holm'un beklenen basamağıyla mı hesaplanmalı? Bu, 2.3'teki tartışmaya bağlı.

### 2.3 Bölüm 12: çoklu test, raporlama, çoklu evren

**Sorun basitçe.** Her test %5 yanlış pozitif riski taşır. Üç bağımsız test yapılırsa en az birinin şansla anlamlı çıkma olasılığı yaklaşık %14'tür (1 − 0,95³). Düzeltme bu riski yeniden %5'e indirir.

**Ön kayıttaki düzenin her katmanı:**

| Düzey | Ne | Düzeltme | Neden bu düzeltme |
|---|---|---|---|
| Ön koşul | H_A (2019 ve 2020) | İki yıl arasında Holm; sonra sabit sıra | H_A "kapı": H1 ve H2'nin "modeli bozdu" yorumu ancak H_A reddedilirse yapılır |
| Birincil | H1, H2, H3 | Holm (aile boyu %5) | Üç ana iddianın en az birinin şansla doğru çıkmasını %5'te tutar |
| İkincil | Kohort etkileri, olay etkisi, patojen sınıfı… | Benjamini–Hochberg | Karar vermez; "yanlış keşiflerin oranını" %5'te tutmak yeterli |
| Keşifsel | Tek tek ülke–seriler (yüzlerce) | Benjamini–Yekutieli | Seriler aynı izolatları paylaşır, bağımlıdır; BY bağımlılığa dayanıklı |
| Tekrar | GLASS | Kendi ailesi, Holm | Ayrı bir veri kaynağı, ayrı bir soru ("tekrar etti mi") |

**Tartışmalı nokta: H1, H2 ve H3 arasında Holm gerekli mi?** Literatürde iki görüş var:
- **Gerekli:** Bulgular "çalışma bir şey buldu" diye tek bir iddia olarak sunulacaksa, yani "H1 **ya da** H2 **ya da** H3", aile boyu hata denetlenmelidir [L57].
- **Gerekli değil:** Üç hipotez ayrı ayrı ve kendi başına yorumlanacaksa düzeltme gerekmez. Rubin (2021) düzeltmenin yalnız "ayrışık" (disjunction) iddialarda gerektiğini savunur ([Synthese](https://www.doi.org/10.1007/S11229-021-03276-4)).

Bugünkü ön kayıt birinci görüşü uyguluyor. Bu ihtiyatlı: anlamlılığı zorlaştırır ve güç hesabını α / 3'e bağlar. İkinci görüş seçilirse her hipotez α = 0,05 ile sınanır ve güç artar. Ama raporda "üç hipotezden en az biri desteklendi" diye bir toplu cümle kurulamaz.

**Çoklu evren ve "sağlam" eşikleri:** `notlar/25`'te konuştuk. %90 / %50 eşikleri bu çalışmaya özgü; literatürde standart bir eşik yok [L61].

**Tartışmada konuşmak istediğim sorular:**
- Rapor üç hipotezi ayrı ayrı mı yorumlayacak, yoksa toplu bir sonuç cümlesi mi kurulacak? Holm'un gerekip gerekmediğini bu belirliyor.
- H_A'nın "kapı" rolü korunmalı mı?
- "Sağlam" eşikleri (%90 / %50) uygun mu?

### 2.4 Olay listesinin eşikleri

**Ne diyor:** Kompozisyon olayı sayılan değişiklikler ve eşikleri:

| Olay | Eşik | Basitçe | Nereden geldi |
|---|---|---|---|
| O4 · Laboratuvar sayısı | Önceki yıla göre oran ≥ 1,5 ya da ≤ 1/1,5; ya da 0 ↔ pozitif | Laboratuvar sayısı en az %50 arttı ya da en az %33 azaldı | Paket 4, 4.14A |
| O5 · Nüfus kapsamı | Aynı ağda ≥ 20 puan değişim | Ağın kapsadığı nüfus payı, ör. %60'tan %80'e | Paket 4, 4.14A |
| O6 · Ağ değişimi | Raporlayan ağlar değişti | Ör. Belçika 2018'de iki ağa ayrıldı | Paket 4, 4.14A |
| O7 · ATLAS N (kilitten sonra) | Ülke × patojen N'i iki katı ya da yarısı | İzolat sayısı iki katına çıktı ya da yarıya indi | Paket 4, 4.14A |
| E1 · Temsiliyet | En az 1 basamak değişim (Poor–Low–Medium–High) | ECDC'nin temsiliyet notu değişti | `notlar/24`, E1 |
| E2 · Kan kültürü | Oran ≥ 1,5 ya da ≤ 1/1,5 | Hasta başına alınan kan kültürü en az %50 arttı ya da %33 azaldı | `notlar/24`, E2 |

**1,5 neden?**
- Oran ölçeğinde simetrik bir eşik: %50 artış ile %33 azalış log ölçekte eşit büyüklüktedir (log 1,5 ≈ 0,41).
- Rehber sayı vermiyor; yalnız örnek olaylar veriyor (Birleşik Krallık 2016, İtalya 2018…). 4.14A'da, eşiğin rehberin örneklerinin hepsini yakalayacak kadar düşük olması ölçütü kullanıldı.

**Sonuç:** 216 olay; olaylı ülke–yıl sayısı doğrulama grubunda 38, keşif grubunda 55 (Ek C).

**Eşiğin etkisi:**
- **Eşik düşerse** (ör. 1,25): daha çok olay yakalanır. "Olaylı ülke–yıllar dışarıda" düzeyi daha çok veri atar; gerçek olmayan "olaylar" da işaretlenir.
- **Eşik yükselirse** (ör. 2): yalnız büyük değişimler yakalanır; orta büyüklükteki kompozisyon değişimleri kaçar.

**Önemli bir avantaj.** Bu eşikler yalnız **metaveriye** (laboratuvar sayısı, kapsam, kan kültürü) bakıyor, direnç sonuçlarına değil. Bu yüzden doğrulama verisi açılmadan önce değiştirilmeleri sonuca bakmak anlamına gelmez; 1.1 A'ya göre serbestçe değiştirilebilirler.

**Tartışma için olası yollar:**

| Yol | Ne yapılır | Not |
|---|---|---|
| Bugünkü | Sabit eşikler (1,5; 20 puan; 1 basamak) | Basit, tekrar üretilebilir |
| Dağılıma dayalı | Her metaveri değişkeninde, bütün ülke–yılların yıllık değişimlerinin en uç %10'u olay sayılır | Eşik veriden gelir ama yalnız metaveriden. Görmek için metaverinin dağılımına bakmak gerekir; bu betimsel bir hesap, onayınla yapılır |
| Duyarlılık çatalı | İki eşik (ör. 1,5 ve 2) çoklu evrende ayrı düzey olur | Kararı veriye bırakır; birleşim sayısı artar |
| Olay etkisi analiziyle | Olay etkisi analizi (ön kayıt Bölüm 10) hangi olay türlerinin gerçekten ölçümü değiştirdiğini gösterir; sonuç raporda eşiklerin yorumuna eklenir | Eşiği değiştirmez; yorumunu güçlendirir |

**Tartışmada konuşmak istediğim sorular:**
- 1,5 eşiği sana makul geliyor mu, yoksa metaverinin gerçek dağılımını görmek ister misin? Bu yalnız metaverinin betimsel bir özeti olur; onayınla yapılır.
- Temsiliyette "1 basamak" fazla mı hassas? Örneğin "Medium → Medium/High" (yarım basamak) bugün olay sayılmıyor.

---

## 3. Karar formu

### 1.1 · Bu çalışmaya özgü kuralların değiştirilebilmesi
Önerim: **A** (değişiklik penceresi)
- [ ] A · açılmadan önce serbest; açıldıktan sonra iki sonuç yan yana, karar ön kayıttaki kuralla
- [ ] B · her zaman serbest; açıldıktan sonraki değişiklikte o hipotez keşifsel
- [ ] C · yeni kural yazılmaz

### 1.2 · Temel model geçemezse
Önerim: **A** (model düzeltme döngüsü)
- [x] A · keşif verisine bakılarak yeni model; her deneme onayla; düzeltme keşifsel raporlanır
- [ ] B · A + bir ülke dışarıda "iyi model" sınavı
- [ ] C · bugünkü kural (iki modelden sonra keşifsel)

Tartışma konuları (2.1–2.4) için karar formu yok; her biri konuşulduktan sonra gerekirse ayrı bir form hazırlanır.

---

## Kaynaklar

Numaralar `notlar/26` ile ortaktır. Bu belgede yeni olanlar:
- Lakens D (2024). When and how to deviate from a preregistration. *Collabra: Psychology* 10(1). Kayıt doğrulandı ([TU/e](https://research.tue.nl/en/publications/when-and-how-to-deviate-from-a-preregistration/)); tam metni görmedim.
- Willroth EC, Atherton OE (2024). Best laid plans: a guide to reporting preregistration deviations. *AMPPS*. [Dergi](https://journals.sagepub.com/doi/10.1177/25152459231213802); kayıt doğrulandı.
- Rubin M (2021). When to adjust alpha during multiple testing: a consideration of disjunction, conjunction, and individual testing. *Synthese* 199:10969–11000. [DOI](https://www.doi.org/10.1007/S11229-021-03276-4); kayıt doğrulandı.
- [L70] Cohen J (1988). *Statistical Power Analysis for the Behavioral Sciences*, 2. baskı. Lawrence Erlbaum.

---

## 4. Verilen kararlar (10.12.2026)

Kullanıcının sözleri: "Kendi kurallarımızı kendimiz istediğimiz zaman değiştirebiliriz. Model sorunlu çıkarsa 17–25 verisine bakmadan yeni modeli deneyerek bulabilirim. Tartışmaya başlayalım."

- **1.1 · Kurallar her zaman değiştirilebilir.** Kullanıcı A, B ya da C'yi adıyla seçmedi; kararı kendi sözleriyle verdi: bu çalışmaya özgü kurallar istenen zaman değiştirilebilir.
  - Usul değişmez, çünkü CLAUDE.md ve R kılavuzunun kuralı: her değişiklik sorulur; `output/sapmalar.md`'ye eski ve yeni kural, gerekçe, tarih ve o ana kadar görülen veriyle yazılır; raporda gösterilir.
  - Doğrulama verisi açıldıktan sonra bir değişiklik olursa eski kuralın sonucu da raporlanır. "Keşifsel" etiketinin gerekip gerekmediği o değişiklik sorulurken kararlaştırılır.
  - Ön kayıt 0.8, Bölüm 15.
- **1.2 · A.** Temel model geçemezse model düzeltme döngüsü; otomatik keşifsel yok.
  - Model seçiminde 2017–2025 verisine bakılmaz. K1 gereği doğrulama ülkelerinin 2005–2016 verisine de bakılmaz; yalnız keşif ülkelerinin 2005–2016 verisi kullanılır.
  - Ön kayıt 0.8, Bölüm 5.4.
