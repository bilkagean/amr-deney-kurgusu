# Devir Notu: Antigravity → Claude (`16.12.2026 20:15 TRT`)

**Körlük Durumu (`K1`):** **%100 TAM.** Doğrulama grubunun (`15` ülke) ve `2017–2025` verisinin hiçbir hücresine dokunulmamıştır.

---

## 1. Son Commit ve Yapılanlar (`HEAD = 59c3bb7`, `origin/main` ile güncel)

Claude paketindeki (`44-son-asama-cevaplari-ve-antigravity-paketi.md`) **A, B ve C (Pilot + Run 4 başlatma)** adımlarının tamamı uygulanıp doğrulanmıştır:

1. **Kayıtlar ve Depo Düzeni (`703c141`):**
   - `output/08_benzetim/hazirlik/stan_140_dondurulmus_liste.csv` (SHA-256: `b995ee1f5174754adacb832de1bc2005ad0fb1159ea4d269a284ce26df07d47c`): `140 / 140` `.rds` (`200×158` sonlu, `0` bozuk, `0` ıraksama) ve `N-19 B` belirlenimci `±1` dal dağılımı (`15-yuksek: 47`, `15-dusuk: 23`, `30-yuksek: 48`, `30-dusuk: 22` → katman başına tam `1.000` = `4.000` dal).
   - `output/sapmalar.md`: `S-07` düzeltmesi (`N-10 A`), `S-09` eki (`D-14 A`, `D-14a C`), `S-10` son metni (`N-01`, `N-05 A`, `N-06`, `N-07`, `N-19 B`, `N-20 A`, `N-21 A`, `D-08 B′`), `U-10`, `U-11`, `U-12` eklendi.
   - `CLAUDE.md` ve `GEMINI.md` Kural 2 `N-09 A` metniyle güncellendi. `D-16 A` (3 silinen dosya geri getirildi, `.gitignore` güncellendi, pilot özetleri ve `kisa-notlar/03, 05, 06` commit edildi) ve `D-17 A` (`kaynak-paket/earsdeg/` git dışı) tamamlandı.
2. **`N-21 A` Sentetik Temsil Kontrolü (`02b14f6`):**
   - `scripts/08d_temsil_kontrolu.R` → `output/08_benzetim/hazirlik/03_n21_temsil_ozet.csv`.
   - 4 katmanda 7 metriğin tamamında 3-grup Kruskal–Wallis `p >= 0,165` ve `özgün vs kesilen` Wilcoxon `p >= 0,181`. Bulgular `S-10` sınırlılık metnine eklendi.
3. **Kod Düzeltmeleri ve `U-11` Woodbury CR2 (`7c8e1de`):**
   - `R/benzetim_veri_uret.R` (`A3` ayrı `z_std` matrisi), `R/suzgec_yola.cpp` (`A5` 7b kesin kesikli `le/lt`, `B4` bit-ayrık `splitmix64` tohum karması, `-O3 -ffp-contract=off`, `-march=native` yok), `cloud/modal_benzetim_isci.R` (`A4` nominal kohort `2019/2020`, `A6-2` gerçek Holm, `A6-3` hata yakalama, `B5 / D-12 A` `allow_unbalanced_panel = TRUE, xformla = ~1`, `B7` sürüm kaydı, `D-07a B`, `D-08 B′`).
   - `R/cr2_yardimci.R` (`U-11` Woodbury CR2 + `yontem = "ikisi"` modu) ve `scripts/08c_cr2_denklik_testi.R`: 8 modelde maks göreli fark `3,38e-14`, genelleştirilmiş ters (`1 - λ = 0`) uç durumunda `1,68e-18`, 1 dal × 24 senaryoda `3,15e-13` ve `%100` ret kararı uyumu doğrulandı.
   - `scripts/08e_benzetim_raporu.R` güncellendi (`N-20 A` oran tahmincisi + iki yönlü bant, `L-01`, `4.3`, `D-18 C` duyarlılık).
4. **`D-11 A` Kompozisyon Olay Sıklığı (`0d2bf64`):**
   - Kullanıcı onayıyla `scripts/08d_kompozisyon_sikligi.R` (yalnız keşif `2005–2014`, `K1` kör) koşuldu: birincil `O7` (`ülke × patojen × yıl sum(N)`) = **`68 / 868 = 0,078341` (`%7,83`)**. `R/benzetim_veri_uret.R` varsayılanı ve `U-10` güncellendi.
5. **`N-02 A` Bulut Pilotu — `7 / 7 GEÇTİ` (`59c3bb7`):**
   - `22` VM / `80` vCPU üzerinde `72` dal × `24` senaryo (`1.728` sonuç) hem `woodbury` hem `clubSandwich` ile koşuldu.
   - `scripts/08d_run4_pilot_kapisi.R` çıktı: `output/08_benzetim/pilot_run4_rapor/00_n02_7_kosul_kapisi.csv`.
   - Özeti: `NA = 0`, `22/22` VM'de `bit_fark = 0,0`, temiz boş `8/8` (`16/16`) `N-20 A` bandında, Woodbury vs `clubSandwich` maks göreli fark `2,80e-12` (`ret05/01 = %100` aynı), `ginv = 1,68e-18`, `4.000` dal `0` çakışma, tahmin cepten **`$0,00`** (`N-04 C` `$60` tavanının çok altında).

---

## 2. Canlı Run 4a+4b Bulut Durumu (`16.12.2026 20:15 TRT`)

- **Yerel diske indirilen tamamlanmış dallar:** **`3.029 / 4.000` (`%75,7`)** → `output/08_benzetim/ana_run4_raw/dal_<stan_id>_<dal_idx>.rds`.
- **Otomatik kapanan makineler:** `44` VM'den **`22` VM** işini `%100` bitirip senkronize edildikten sonra **otomatik silindi** (`amr-run4-v02`, `l02/04/06/08/10`, ve `16` AWS `eu-north-1` makinesi).
- **Hâlâ çalışan `22` VM (`64` vCPU) — hata yok, tamamı ücretsiz kredide:**
  - **Vultr (`fra`):** `1` VM (`amr-run4-v01`, `12` vCPU) — `570/826` (`%69,0` Vultr toplamı)
  - **Linode (`eu-central`):** `5` VM (`20` Dedicated CPU) — `744/990` (`%75,2` Linode toplamı)
  - **AWS (`eu-north-1`, profil `amr`, `m7i-flex.large`):** `16` VM (`32` vCPU) — `1.644/2.112` (`%77,8` AWS toplamı)
- **Canlı durum dosyası:** `/tmp/amr_run4_state/fleet.json` (SSH anahtarı: `~/.ssh/id_ed25519_amr_linode`, tokenlar `~/.config/vultr_token` ve `~/.config/linode_token`, AWS profili `amr`, bölge `eu-north-1`).
- **Kalan iş:** `971` dal (~`1,5–2 saat`, tahminî bitiş **`~22:00–22:15 TRT`**).

---

## 3. Claude İçin Hemen Sıradaki Komutlar

1. **İlerlemeyi çekmek ve biten VM'leri otomatik kapatmak için (kullanıcı istediğinde):**
   ```bash
   python3 cloud/run4_hizli_durum.py
   ```
2. **4.000 / 4.000 tamamlandığında tam temizlik doğrulaması (`0` aktif VM):**
   ```bash
   python3 cloud/run4_orkestrator.py temizle
   ```
   (Ayrıca Vultr API, Linode API ve `AWS_PROFILE=amr aws ec2 describe-instances --region eu-north-1` ile `0` makine kaldığını teyit et; geçici S3 kovası `s3://amr-benzetim-stan-971244029703` ve IAM/SG kaynaklarının temizliği için kullanıcıya sor.)
3. **Run 4a+4b Tam Raporu (`08e`):**
   ```bash
   Rscript scripts/08e_benzetim_raporu.R
   ```
   (`output/08_benzetim/rapor/` altına üretir; `output/08_benzetim/ana_run4_raw/` büyüklüğü nedeniyle `.gitignore`'a eklenip özet raporlar git'e eklenebilir — kullanıcıya sor.)

---

## 4. Run 4 Sonrası Kalan Yol Haritası (`44` Paketi Bölüm D)

1. **`D-14 A` (`H3` küçük benzetimi, `8 boş hücre × 200 tekrar ≈ 1.600 uyum, `D-14a C` dünya başına ölçüt):** Koşudan önce makine/maliyet planı için **kullanıcıdan ayrı çalıştırma onayı** alınır.
2. **Köprü ve `Ek-1` keşif betikleri (`D-02 A`, `D-03 A`, `D-15 A`):** Yalnız keşif `<= 2016` verisiyle hazırlanır ve körlükten önce kilitlenir (`S-11`).
3. **`08e` Raporu + `N-07` İkinci Göz:** Tüm benzetim raporları ve kayıtlar kullanıcıya (`Kaplan`) ikinci göz incelemesi için sunulur.
4. **`K1` Körlüğünün Açılması (`N-08 A`):**
   - `scripts/09_suzgec_z.R` **ayrı açık onayla** çalıştırılır (önce `A5` kesikli kapsama `le/lt` ve `D-10 B` paritesi kontrol edilir).
   - `10–18` yerel M3'te tek onayla zincir halinde koşar (hata veya sapmada durur). **`10–13` gerçek doğrulama analizlerinde `R/cr2_yardimci.R` `yontem = "ikisi"` (`Woodbury` + `clubSandwich`) ile çalıştırılıp sayısal uyum raporlanır (`N-22 A`).**
5. **Makale ekleri (`N-11…N-18`) ve sorumlu yazar (`Erkan Sanmak`) son incelemesi (`N-01`, `N-07`).**
