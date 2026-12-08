# 00 · Alan sözlüğü: mikrobiyoloji kavramlarının istatistiksel karşılığı

Bu sözlük alan bilgisi olmayan bir istatistikçi için yazıldı. Örneklerdeki sayılar uydurmadır, veriden alınmadı.

## Gözlem nasıl oluşuyor? (bir izolatın yolu)
1. Hastanede yatan bir hastadan **örnek** alınır (ör. kan).
2. Laboratuvar örnekten bakteriyi üretir. Üretilen bu tek bakteri kültürüne **izolat** denir.
3. Bakterinin türü belirlenir: bu, **patojendir** (ör. E. coli).
4. İzolat birkaç **antibiyotiğe** karşı test edilir (**duyarlılık testi**, İng. AST).
5. Her antibiyotik için sonuç üç kategoriden biridir: **S, I ya da R**.
6. Laboratuvar sonuçları ulusal ağa, ağ da ECDC'ye (ATLAS) ya da DSÖ'ye (GLASS) gönderir. Gönderilen birey düzeyi değil, **toplu sayımdır**.

İstatistik karşılığı: her izolat bir **Bernoulli denemesidir** (dirençli mi, değil mi). Bir ülkenin bir yıldaki bir patojen–ilaç birleşimi için N deneme ve R başarı vardır; R ~ Binom(N, π). π, o ülkede o yıl o birleşimdeki direnç olasılığıdır (kitle parametresi). Elimizde birey verisi yok; yalnız (R, N) çiftleri var.

## Kavramlar

| Terim | Ne demek | İstatistik karşılığı |
|---|---|---|
| **Patojen** | Hastalık yapan bakteri türü. Veride 8 tür: *E. coli*, *K. pneumoniae*, *P. aeruginosa*, *Acinetobacter* spp., *S. aureus*, *S. pneumoniae*, *E. faecalis*, *E. faecium*. "spp." birden çok yakın türün birlikte sayıldığı anlamına gelir. | Nominal değişken; birimleri gruplayan faktör (blok) |
| **İzolat** | Bir hastanın örneğinden üretilen tek bakteri kültürü. Genel kural olarak aynı hastanın aynı yıldaki ilk izolatı sayılır (aynı kişi iki kez sayılmasın diye). | Deneme (Bernoulli birimi). Kümelidir: aynı laboratuvar ve hastaneden gelenler birbirine benzer |
| **Antibiyotik (ilaç)** | Bakteriyi öldüren ya da üremesini durduran ilaç. Ör. siprofloksasin. | Nominal değişken |
| **İlaç grubu (sınıf)** | Etki biçimi benzer ilaçların ailesi. Ör. florokinolonlar = siprofloksasin, levofloksasin, ofloksasin. **ATLAS grup düzeyinde** raporlar; **GLASS ve Emons tek ilaç düzeyinde**. | Düzey farkı: grup ile tek ilaç aynı ölçüm değildir; eşleme sözlüğü gerekir |
| **Patojen–ilaç grubu** (ATLAS'ta `Population`) | Bir patojenin bir ilaç grubuna karşı direnci. Ör. "E. coli \| Florokinolonlar". ATLAS'ta 29 tekil birleşim var. | Analizin temel "değişken" birimi; seri tanımının parçası |
| **S / I / R** | Duyarlılık testinin sonucu. **S** duyarlı (ilaç standart dozda işe yarar), **R** dirençli (işe yaramaz), **I** arada. Laboratuvar sürekli bir ölçüm yapar (ör. en düşük etkili ilaç derişimi) ve bunu eşiklerle üç kategoriye çevirir. | Sürekli bir ölçümün eşiklerle kategorileştirilmesi; S + I + R = N, multinom (bileşimsel) |
| **Kırılma noktası (breakpoint)** | S / I / R'yi ayıran eşik değerler. Avrupa'da **EUCAST** belirler, zaman zaman değiştirir. | Ölçüm tanımı. Eşik değişirse bakteri aynı kalsa bile R/N değişebilir → yapay kırılma (**H1**) |
| **EUCAST 2019 değişikliği** | 2019'da I'nın anlamı "orta" iken "duyarlı, artırılmış dozda" oldu; bazı birleşimlerde S kategorisi fiilen kalktı. Ülkeler ve laboratuvarlar yeni kurala farklı yıllarda geçti. | Ülkeye göre farklı yılda başlayan ölçüm değişikliği → kademeli müdahale (DiD) |
| **N** (test edilen izolat) | O hücrede test edilen izolat sayısı. | Payda, deneme sayısı. Binom varyansı p(1 − p)/N |
| **R** | Dirençli izolat sayısı. | Pay, başarı sayısı. Analizin yanıtı |
| **%R** | 100 × R/N. | Türetilmiş; analizde sayımlardan kurulur |
| **I + R** | "Duyarlı olmayan" izolatlar. Emons ve ResistanceMap direnci böyle tanımlar. | Farklı yanıt tanımı; ATLAS'ta I + R kurularak eşitlenir |
| **Örnek türü** | Örneğin alındığı vücut bölgesi: **kan**, **BOS** (beyin-omurilik sıvısı), idrar, dışkı, ürogenital. Kan ve BOS **invazif** (normalde mikropsuz bölge, ağır enfeksiyon). ATLAS yalnız invazif örnekleri içerir. | Farklı kitleler. İdrar enfeksiyonu toplumda yaygındır, direnci kandan farklıdır; havuzlanmaz |
| **Hasta tipi** | Yatan hasta (hastanede) ya da ayakta. Emons yalnız yatan hastadır. | Kitle tanımı farkı |
| **Hastane kaynaklı patojen** | Hastanede bulaşmaya yatkın türler (ör. *Acinetobacter*). COVID döneminde hastane yükü arttığı için bunlarda etki daha büyük beklenir (**H2**). | Etkileşim için gruplama değişkeni |
| **Hücre** | Bir ülke, bir yıl, bir patojen–ilaç grubu → bir (R, N) çifti. | Gözlem birimi; binom sayım |
| **Seri** | Aynı ülke ve aynı patojen–ilaç grubunun yıllar boyunca hücreleri. Ör. "Almanya, E. coli \| Florokinolonlar, 2005–2025". ATLAS'ta 803 seri. | Kısa zaman serisi (≈ 20 nokta); panelin birimi (deney birimi) |
| **Sürveyans ağı** | Ülkelerin laboratuvar sonuçlarını toplayan sistem. **EARS-Net** (ECDC, AB/AEA) → ATLAS; **GLASS** (DSÖ, dünya); CAESAR (Orta Asya, Doğu Avrupa). | Veri üretme mekanizması. Rastgele örneklem değil: katılan laboratuvarların rutin verisi (olasılıksız örneklem) |
| **Laboratuvar sayısı, kapsam, temsiliyet** | Ülkede kaç laboratuvarın veri gönderdiği, nüfusun ne kadarının kapsandığı. | Örneklem çerçevesi değişirse kitle değişir → **kompozisyon** (rakip açıklama **H_D**) |
| **MRSA** | Metisiline dirençli *S. aureus*: *S. aureus*'ta direncin standart göstergesi. | Tek gösterge (tek ilaç yerine) |
| **PNWT** | Pnömokokta penisilin "yabani tip olmayan" yüzdesi. ATLAS bu birleşimde %R yerine bunu yayımlıyor. | Farklı yanıt tanımı; ayrı ele alınır |
| **Combined resistance** | Aynı izolatın birden çok gruba aynı anda dirençli olması. Diğer gruplardan türetilir. | Türetilmiş değişken; tekil gruplarla bağımsız değil |
| **Completeness** | Yaş ve cinsiyet alanlarının dolu olma yüzdesi. | Veri kalitesi metaverisi, direnç değil |
| **SDG göstergesi** | DSÖ'nün Sürdürülebilir Kalkınma Hedefi için izlediği iki gösterge: kanda *E. coli* 3. kuşak sefalosporin direnci ve MRSA. | GLASS'ta ayrı etiketli satırlar |
| **Bastırma ("-")** | N küçükken yüzde yayımlanmaz. | Rastgele olmayan eksiklik; sayımlar duruyor |

## Bağımlılık kaynakları (neden basit binom yetmez)
- Aynı ülkenin yılları birbirine bağlı (zaman).
- Aynı izolat birden çok ilaca test edilir: aynı patojenin farklı ilaç grupları aynı izolatları paylaşır.
- İzolatlar laboratuvar ve hastanelerde kümelenir: binom varyansından büyük yayılım (aşırı yayılım).
- Komşu ülkeler benzer olabilir.
