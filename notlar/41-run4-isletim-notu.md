# Run 4a+4b işletim notu (16.12.2026, Claude devraldıktan sonra)

Bu not ön kaydı değiştirmez; `sapmalar.md` kaydı değildir. Yalnız tekrarlanabilirlik için işletim olaylarını kaydeder.

## Sayısal tutarlılık

Run 4 dallarının bir kısmı `p_komp`'un 16 basamaklı, bir kısmı tam 68/868 biçimiyle ve farklı işlemcilerde (Intel/AMD) koşmuştur. Sonuçlar arasındaki fark ≤ 10⁻¹² düzeyindedir ve hiçbir çıkarımı etkilemez.

- `p_komp` biçimleri: `0.0783410138248848` (ilk koşu ve pilot) ve tam `68/868` (20:30 TRT yeniden başlatmasından sonraki dallar). Fark 1,4 × 10⁻¹⁷; `dal_001_01` kontrolünde sonuç farkı ≤ 2 × 10⁻¹³. Kullanıcı kararı: olduğu gibi devam (yeniden hesap yok). Son sayım: 3.122 dal 16 basamaklı biçim, 878 dal tam 68/868.

## Bitiş doğrulaması (22:40 TRT)

- `output/08_benzetim/ana_run4_raw/`: beklenen 4.000 dalın 4.000'ü var, eksik 0, fazla 0, okunamayan 0; her dalda 24 senaryo satırı; `h1z_p` NA = 0; katman başına 1.000 dal (`15-dusuk`, `15-yuksek`, `30-dusuk`, `30-yuksek`).
- Bulut: Vultr 0, Linode 0, AWS `eu-north-1` 0 çalışan makine.
- İşlemciler: AWS Intel Xeon Platinum 8488C; Linode AMD EPYC 7713; Vultr AMD EPYC-Rome. Aynı imajla Intel–AMD arası fark `dal_001_01`'de ≤ 5,4 × 10⁻¹³. Aynı işlemci modelindeki makineler birebir aynı sonucu verir.

## İşletim olayları (saatler TRT)

1. **20:02** — `amr-run4-v01` (Vultr) Ubuntu otomatik güncellemesiyle yeniden açıldı; işçiler durdu. Yarım yazılan `dal_181_28.rds` okunamıyordu; kenara alındı ve yeniden hesaplandı. Makine 20:25'te aynı görev listesiyle yeniden başlatıldı, otomatik güncelleme kapatıldı.
2. **20:30** — Kalan 878 dal 22 makineye ölçülen hızlarına göre yeniden dağıtıldı (işçiler durduruldu, son 15 dk dosyaları okunarak doğrulandı, bozuk dosya yok). Yarıda kalan dallar yeniden hesaplandı.
3. **20:45–20:56** — 21 yardımcı makine açıldı (AWS `m7i-flex.large` ×16, Linode `g6-dedicated-4` ×5; Vultr aylık ücret sınırı nedeniyle açılamadı). Yardımcılar çalışan makinelerin kuyruk sonlarındaki dalları aldı; çıktılar yerele ve dalın sahibi makineye aktarıldı (sahip makine dalı atladı). Her yardımcı önce `dal_001_01`'i yeniden hesapladı ve aynı işlemci modelindeki referansla birebir aynı çıkmadan çıktısı kullanılmadı.
4. Pilotun 72 Woodbury dalı (`output/08_benzetim/pilot_run4_wb/`) ana koşuya kopyalanarak kullanıldı (aynı imaj, aynı tohum, aynı `p_komp`); makinelere dağıtılan iş 3.928 dal.

Betikler (geçici): `run4_dengele.py`, `run4_yardimci.py`, `run4_es.py`; durum dosyaları `/tmp/amr_run4_state/`.
