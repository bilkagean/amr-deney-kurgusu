# 48 · Makalenin B bölümü odaklı yeniden kurgusu: plan (17.12.2026)

**İstek (kullanıcı, 17.12.2026):** "ek yap, sözcük sınırını korumaya odaklan. Eklenen araştırmanın makaledeki yerini arttır ve odak noktası olarak daha belirle. Makalede infografik kullan ve daha doğal dil ile ilerlesin. Geri kalanları grafiklerle sağla, rapor 7'deki gibi."

**Kapsam:** Yalnız yazım ve şekil. Yeni test, hesap ya da analiz yok. Şekiller kayıtlı çıktılardan çizilir (Rapor 7 `raporlar/rapor06/betik/sekiller.R` ile aynı kaynak dosyalar). Kod kilidi ve ön kayıt değişmez.

## 1. Sözcük bütçesi

Sınır: özgün metnin boyu (Giriş–Sonuç ≈ 3.450 sözcük, Eurosurveillance tipi ≈ 3.500). Derginin araştırma makalesi sınırı Erkan abice teyit edilecek.

| Bölüm | Şimdi | Hedef | Nasıl |
|---|---|---|---|
| Giriş | 345 | 300 | Literatür kısaltılır; amaç iki bölümlü yazılır |
| Yöntem · veri | 199 | 200 | Pandemi yükü verisi (Eurostat aşırı ölüm, ECDC yoğun bakım) eklenir |
| Yöntem · ölçüler | 411 | 240 | Formüllerin ayrıntısı Ek Yöntem'e |
| Yöntem · eğilim | 127 | 80 | |
| Yöntem · ön kayıt ve B bölümü tasarımı | 429 | 330 | B tasarımı korunur; şema infografikte |
| Yöntem · istatistik | 143 | 110 | |
| Yöntem · yapay zekâ | 146 | 146 | Yazar beyanı, dokunulmaz |
| Bulgular · A bölümü (5 alt bölüm) | 794 | 430 | Sayılar Tablo 1 ve şekillerde, metin yalnız ana mesaj |
| Bulgular · B bölümü | 460 | 450 | Şekillerle desteklenir |
| Tartışma | 1.160 | 680 | Kriz paragrafı ve tekrarlar kısaltılır |
| Sonuç | 108 | 90 | |
| **Toplam** | **≈ 4.320** | **≈ 3.050–3.400** | |

Halk sağlığı mesajı: her yanıt en çok 3–5 satır (dergi şablonu); 351 → ≈ 240 sözcük. Özet ≤ 250 sözcük.

## 2. Şekil ve tablolar (ana metin en çok 6 öge)

| # | Öge | Kaynak |
|---|---|---|
| Şekil 1 | **İnfografik:** iki bölümlü tasarım (A keşif → B doğrulama ülkeleri, kilitli kurallar) ve dört ana sonuç | Yeni çizim; sayılar Rapor 6–7 çıktılarından |
| Tablo 1 | Hipotezler ve sonuçlar, A ve B birlikte (metindeki sayı yükünü alır) | Mevcut Tablo 1 + `output/` B sonuçları |
| Tablo 2 | Kapsama (mevcut) | Değişmez |
| Şekil 2 | Doğrulama ülkelerinde yıllara göre z² ve kapsama + CUSUM (H_A) | Rapor 7 f01 + f12 |
| Şekil 3 | Pandemi ve standart değişikliği: H1 kontrastları, H2 orman grafiği, H3 boş dağılım (üç panel) | Rapor 7 f03, f04, f05 |
| Şekil 4 | β, 2017 öncesi ve sonrası, A ve B | Rapor 7 f09 |

Özgün Şekil 1–4 (A bölümü) Ek dosyaya taşınır (Ek Şekil S2–S5); görüntü dosyaları pakette olmadığından yalnız alt yazılar ve yer işaretleri taşınır.

Şekiller iki dilli çizilir (TR inceleme, EN gönderim). Renk ve biçim Rapor 7 ile aynı.

## 3. Dil

- Kısa cümle, etken çatı, parantez ve kısaltma az.
- Sayılar tabloda ve şekilde; metinde yalnız yorumu taşıyan sayı.
- "Kanıtlandı" yok; "desteklenmedi / gösterilemedi".

## 4. Teslim

- Yeni dosyalar `kaynak-paket/earsdeg/07_bolumB_odakli/` (git dışı): Makale ve Ek, TR ve EN, izli ve temiz; temiz sürümde B bölümü kaynaklı metin sarı fosforlu, açıklamasız.
- Üretici betik `scripts/24_makale_odakli.py`, şekil betiği `scripts/24_makale_sekiller.R` (git'te).
- Sözcük sayısı her bölüm için yazdırılır ve bütçeyle karşılaştırılır.

## 5. Yazara kalan kararlar (kullanıcıya sorulacak)

1. Başlık B bölümünü yansıtacak biçimde değişsin mi (K-6)?
2. Özet B bölümü odaklı yeniden yazılsın mı?
3. Bulgular'da sıra: A sonra B (keşif → doğrulama) mı, B önce mi?

## 6. Kararlar (kullanıcı, 17.12.2026)

1. Başlığa B bölümü eklensin.
2. Özet B bölümü odaklı yeniden yazılsın (≤ 250 sözcük).
3. Bulgular: "ikisinin de en kayda değer yanlarını al" → A/B sırası yerine konu konu, iki bölümün en kayda değer sonuçları birlikte.
4. Plan onaylandı ("Onayla, başla").
