# Ek-1 · Keşif bölümünün (A) bulgularının doğrulama grubunda yinelenmesi

Ön kayıt `onkayit-v1.0`'a Bölüm 15 uyarınca eklenmiştir (`D-02 A`; `output/sapmalar.md` S-12). Hipotezler, α ve birincil testler değişmemiştir. Bu ek, doğrulama grubunun (15 ülke) ve 2017–2025 döneminin direnç değerleri açılmadan kilitlenmiştir; kilit SHA-256 değerleri `output/kod_kilidi/` altındadır.

1. **Statü.** "Ön kayıtlı tekrar" ailesi. Birincil Holm ailesine (beş test) girmez. Kurallar ayrı ayrı raporlanır; her kural keşif grubunda da hesaplanır (ikincil).
2. **Beyan.** Kurallar, bütün ülkelerin toplu sonuçlarını bilen ekipçe yazılmıştır. Eşikler makalenin kilitli protokollerinden ve ön kayıt Bölüm 5.3'ten alınmıştır; yeni eşik konmamıştır.
3. **Tanımlar.** Değişim d = p₁ − p₀; s = p₀q₀/n₀ + p₁q₁/n₁. Dahil etme: iki yılda N ≥ 30 ve %5 ≤ p₀ < %70. Tek sabitli model: Var(d) = s + p₀q₀·h/N, N tür başına, N = Σ h·p₀q₀ / Σ (d² − s). Standart değişim d/√Var(d). "2017'ye kadar": iki ucu ≤ 2017; "2017 ve sonrası": başlangıç yılı ≥ 2017.
4. **K1.** Doğrulama grubunda 2015–2016 hücrelerinde E1'in %95 tahmin aralığının kapsaması %93–97 içinde eşdeğerdir (TOST; %90 güven aralığı ülke kümesi bootstrap'ıyla) ve Kupiec ile Christoffersen testleri %5'te reddetmez. Karar sürümü olaylı ülke–yıllar hariç (S-07); öbür sürüm yan yana.
5. **K2.** İki ucu 2017–2025'te olan 1–6 yıllık değişimlerde binom %95 aralığının kapsaması %75'in altındadır.
6. **K3.** N sabitleri keşif grubunun 2011–2016 içindeki 1–3 yıllık değişimlerinden kestirilip dondurulur. Doğrulama grubunda iki ucu 2017–2025'te olan 1–6 yıllık değişimlerde standart değişimlerin standart sapması 0,85–1,20, %95 kapsama %91–97 içindedir. İkincil: 2005–2016 sabitleri.
7. **K4a.** K3 aralıklarının kapsaması %5–<20 bandında %35–<70 bandındakinden büyüktür; farkın %95 güven aralığı sıfırı dışlar.
8. **K4b.** β (Gauss en çok olabilirlik; tür sabitleri; 1–3 yıllık değişimler) 2017 ve sonrasında başlayan değişimlerde 2017'ye kadarkilerden en az 0,5 büyüktür; farkın %95 güven aralığı (iki dönem aynı ülke örneklemiyle) sıfırı dışlar.
9. **K4c.** z²_st = α_s + λ_t + θ·O_st·1[t ≥ 2017] + κ·O_st + hata; O_st modelin öngördüğü oranın %35–<70 bandında olması. Doğrulama grubu, 2005–2025. θ > 0; ülke kümeli CR2 + Satterthwaite (Woodbury ve clubSandwich birlikte), tek yönlü %5.
10. **K5.** En az 200 izolatlı seriler (iki uçta), %3 ≤ p₀ ≤ %97; 2017 ve sonrasında başlayan üç yıllık ölçünlenmiş değişimler, aynı grup ve başlangıç yılında ülkeler ortalaması çıkarılmış (≥ 8 ülke). **Havuzlanmış** korelasyon (S-12, kullanıcı kararı B: 15 ülkede çift başına ≥ 80 gözlem karşılanmıyor): aynı türün farklı sınıflarındaki bütün değişim çiftleri için en az 0,35; farklı türler arasında en çok 0,15. Çift başına korelasyon ortalaması betimsel.
11. **K6.** 2013–2017'de anlamlı eğilimi olan serilerde (ki-kare eğilim testi, %5; beş yılın hepsi gözlenmiş) 2017'den 2022'ye değişimin eğilimle aynı yönde olma payı en çok %62'dir. Taban oranı ve anlamsız eğilimlerdeki uyum yanında verilir.
12. **Belirsizlik.** Güven aralıkları ülke kümesi bootstrap'ıyla (2.000 yineleme; tohum 20261224).
13. **Betikler.** `R/kopru_makale_yontemi.R` (makale kestiricileri; keşif grubunun 2016'ya kadarki verisinde sınanmıştır, `output/08h_kopru/B13_kopru_test.csv`), `scripts/14b_ek1_k_testleri.R`. SHA-256 değerleri kilit listesinde.
