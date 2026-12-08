# 08 · Körlük beyanı: kilitten önce görülenler (taslak, 08.12.2026)

> **Yerini `DENEY-KURGUSU.md` aldı (09.12.2026).** Bu dosya artık güncellenmez; yalnız geçmiş kaydı olarak duruyor.


Rehber 02, Aşama 0: "Görülen her bilgi ön kayıtta 'görüldü' diye listelenir." Birincil sonuç görülmeyen bir kesimde doğrulanır (K1). Bu liste kilide kadar güncellenir.

## A. Ek 1 kesitleri (kullanıcı tarafından hazırlandı / görüldü)
Ek 1'in 23 kesiti (K1–K23) ham dosyalardan satır seçilerek hazırlandı; hepsi görülmüş sayılır. Sonuç değişkenine dokunanlar:
| Kesit | Ne görüldü | Ülke / yıl | İlgili hipotez |
|---|---|---|---|
| K12 | P. aeruginosa piperasilin-tazobaktam: S, I, R ve N sayımları; S'nin bir yılda sıfıra inmesi, R'nin aynı düzeyde kalması | NL, DE · 2016–2023 | **H1** (öngörü 3) |
| K13 | E. coli aminoglikozit: I'nın iki yıl şişip geri inmesi | DE, NL · 2016–2023 | **H1** |
| K10 | Aynı seri iki kaynakta (ATLAS R, ResistanceMap I + R) | Ek 1'de | Kaynak uyumu |
| K11 | S. pneumoniae penisilin: %R yerine PNWT | Ek 1'de | Tanım |
| K9 | Küçük hücreler, "-" ve 10'luk paydalar | Ek 1'de | K2 |
| K21 | İtalya 2019, E. coli, kan: üç dosya, üç payda | IT · 2019 | Kaynak uyumu |
| K22 | Eski GLASS ve yeni döküm farkları (İsveç 2020 idrar, Letonya 2019) | SE, LV | Revizyon |
Yalnız N / metaveri gösterenler (sonuç değil, H_D kovaryatı): K17 (IT: N, laboratuvar, kapsam 2017–2018), K18 (EL laboratuvar düşüşü 2019), K19 (UK, FR, EL, CY: E. coli florokinolon test edilen N, 2014–2025), K20 (FR 2023 yalnız pnömokok). Yapısal: K1–K8, K14–K16, K23.

## B. Metaveri
- Ek 1 E1.4: bütün ülkeler için 2015–2025 nüfus kapsamı, temsiliyet, laboratuvar sayısı, kan kültürü oranı (ECDC ülke özetlerinden).
- Rehber 01 B10: ATLAS'ta (UK ve LI hariç) test edilen izolat toplamı 2014'te ≈ 746 bin, 2019'da 1,25 milyon, 2024'te 1,9 milyon.

## C. Makale ve paketten bilinen bulgular (geçersiz sayılsa da görüldü)
- Makale: yıllar arası değişkenlik örnekleme hatasını aşıyor; varyans biçiminde β, 2017 öncesi ≈ 0,95, sonrası ≈ 2,10 (`00-OKU.md`).
- Paket raporu 90: dünya GLASS'ta örneklemeyi aşan değişkenlik ve tür içi birlikte hareket "doğrulandı"; 2017 sonrası dik varyans biçimi dünyada görülmedi.
- Paket raporu 84: "gürültü rejimi değişikliği" yorumunun iki öngörüsü desteklenmedi.
- Rehber 02 (makaleden): 2000–2017'nin 11 304 kaydının 971'i üçüncü taraf kopyalarla farklı; ECDC kaynağına göre Acinetobacter kan dolaşımı enfeksiyonları 2020–2021'de yarıdan fazla arttı.
Not: Bu bulgular kurgunun bazı yıllarını (2017, 2019, 2020) öne çıkarır. Kırılma yılları ve COVID dönemi bu yüzden veriden değil, dış kaynaktan (EUCAST sürüm notları, Eurostat) yazılır (Rehber 02 K7, K8, K10).

## D. Bu çalışmada (Claude ile) görülenler — yalnız yapısal
Kaynak: `output/01_yapisal_envanter/`.
- Sütun adları ve türleri, kategori değerleri (ülke, patojen, ilaç, gösterge, örnek türü), anahtar tekilliği.
- Ülke–yıl kapsamı (ATLAS yıl başına ülke sayısı; UK 2000–2019, LI 2022–2025; GLASS yıl başına ülke; GLASS'ta AB/AEA ülkeleri ve yılları).
- Hücre, seri, ülke–yıl sayıları; alt küme başına payda (N) toplamı (ülke–yıl düzeyinde değil).
- "-" işaretlerinin sayısı ve hangi göstergede olduğu.
- **Payda karşılaştırması (yan deney, 08–09.12.2026):** `scripts/00_glass_atlas_payda.R`, `output/00_payda/`. 2018–2024 için 21 AB/AEA ülkesi + UK'de **ülke × yıl × grup düzeyinde test edilen izolat sayıları (N)** hem ATLAS'ta hem GLASS'ta görüldü; GLASS/ATLAS payda oranları ülke, grup ve yıl kırılımında özetlendi. Bu dönem test dönemidir ve N, H2 karar kuralında ve H_D'de kovaryattır (log N). Raporda yalnız oran özetleri var; ülke–yıl N değerleri `02_ilac_duzeyi_eslesme.csv` ve `03_grup_duzeyi_eslesme.csv` dosyalarında duruyor.
- **Sonuç değişkeni (R, %R, I payı) hiçbir düzeyde özetlenmedi.**
