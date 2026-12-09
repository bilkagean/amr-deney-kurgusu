# 04_betimsel.R
# Adım 4 (DENEY-KURGUSU.md; karar belgesi notlar/11-adim4-betimsel-parametreler.md, Bölüm 12):
# betimsel parametreler. Hiçbir hipotez ya da varsayım testi yapılmaz; hiçbir model kurulmaz; hiçbir satır silinmez.
#
# İki kısım:
#   A. YAPISAL (bütün ülkeler, bütün yıllar; ATLAS ve GLASS): N, kapsam, seri uzunluğu, N sıçramaları, veri kalitesi.
#      Bu kısımda R, I, S, %R sütunları OKUNMAZ (fread select ile dışarıda bırakılır).
#   B. DİRENÇ (yalnız ATLAS keşif grubu, 2000–2016): oranların dağılımı, sıfır hücreler, seri içi / seriler arası
#      varyans, yıllar arası değişim, aşırı yayılım oranı, I ve S payı, grafikler.
#      Direnç sütunları okunur okunmaz keşif grubu ve 2017 öncesiyle sınırlanır; tam tablo bellekten silinir.
#
# Kararlar (09.12.2026): 1A betimsel yıllar 2000–2016, 2000–2004 ve 2005–2016 ayrıca · 2A S. pneumoniae penisilinde
# R/N ve (R+I)/N · 3A ampirik logit · 4A ağırlıksız ve havuzlanmış · 5A aşırı yayılım oranı (test yok) ·
# 6A aykırı değer: betimsel liste · 7A rapor raporlar/rapor01/.
# Ekler (09.12.2026, makale arkadaşının Rapor 01 değerlendirmesi üzerine; kullanıcı onayıyla):
#   (1) z'ye dayanan özetlerin ve dağılım özetlerinin "N ≥ 30" alt sınırıyla tekrarı (D1d, D5a_N30, D5b_N30, D7_N30);
#   (2) gruplar arası karşılaştırılabilir toplamsal ölçüler: seri içi fazla varyans (D3) ve yıllık logit değişimin fazla varyansı (D5d);
#   (3) 27 panelli şekiller iki sayfaya bölündü; (4) her serinin kendi ortalaması çevresinde standartlaştırılmış huni (D_g8, D8).
# Kullanım (proje kökünden): Rscript scripts/04_betimsel.R

TOHUM <- 20261209
set.seed(TOHUM)   # betikte rastgele işlem yok; kural gereği yazıldı
suppressPackageStartupMessages({ library(data.table); library(digest); library(ggplot2) })

kok    <- getwd()
ham    <- file.path(kok, "data", "raw")
turet  <- file.path(kok, "data", "derived")
bdir   <- file.path(kok, "output", "03_bolme")
cikti  <- file.path(kok, "output", "04_betimsel")
gdir   <- file.path(cikti, "grafikler")
dir.create(gdir, recursive = TRUE, showWarnings = FALSE)
EGITIM_SON <- 2016L

# ---- 0. Mühür ve SHA-256 denetimleri -----------------------------------------------------------
sha_kontrol <- function(liste, klasor) {
  for (s in readLines(liste)) {
    h <- sub("^([0-9a-f]{64}).*$", "\\1", s); f <- trimws(sub("^[0-9a-f]{64}\\s+", "", s))
    if (digest(file = file.path(klasor, f), algo = "sha256") != h) stop("SHA-256 uyuşmazlığı: ", f)
  }
}
sha_kontrol(file.path(ham,   "SHA256SUMS.txt"),       ham)
sha_kontrol(file.path(turet, "SHA256SUMS_atlas.txt"), turet)
sha_kontrol(file.path(turet, "SHA256SUMS_glass.txt"), turet)
sha_kontrol(file.path(bdir,  "SHA256SUMS_bolme.txt"), bdir)

bolme <- fread(file.path(bdir, "k1_bolme.csv"), encoding = "UTF-8")[, .(iso3, yari)]
kesif <- bolme[yari == "kesif", iso3]
if (length(kesif) != 15L) stop("Keşif grubu 15 ülke değil")

# ---- Yardımcılar -------------------------------------------------------------------------------
ozet <- function(x) {
  x <- as.numeric(x[!is.na(x)]); n <- length(x)
  if (n == 0) return(list(n = 0L, ortalama = NA_real_, ss = NA_real_, varyans = NA_real_, en_kucuk = NA_real_,
                          q1 = NA_real_, medyan = NA_real_, q3 = NA_real_, en_buyuk = NA_real_,
                          carpiklik = NA_real_, fazla_basiklik = NA_real_))
  m <- mean(x); s <- if (n > 1) sd(x) else NA_real_; m2 <- mean((x - m)^2)
  list(n = n, ortalama = m, ss = s, varyans = s^2, en_kucuk = min(x),
       q1 = unname(quantile(x, 0.25)), medyan = median(x), q3 = unname(quantile(x, 0.75)), en_buyuk = max(x),
       carpiklik      = if (n > 2 && m2 > 0) mean((x - m)^3) / m2^1.5 else NA_real_,   # moment çarpıklığı
       fazla_basiklik = if (n > 3 && m2 > 0) mean((x - m)^4) / m2^2 - 3 else NA_real_) # basıklık − 3 (normalde 0)
}
yaz <- function(d, ad) fwrite(d, file.path(cikti, paste0(ad, ".csv")))
grup_tr <- c("Aminoglycosides" = "Aminoglikozitler", "Carbapenems" = "Karbapenemler", "Fluoroquinolones" = "Florokinolonlar",
             "Aminopenicillins" = "Aminopenisilinler", "High-level gentamicin" = "Yüksek düzey gentamisin",
             "Vancomycin" = "Vankomisin", "Third-generation cephalosporins" = "3. kuşak sefalosporinler",
             "Ceftazidime" = "Seftazidim", "PiperacillinTazobactam" = "Piperasilin-tazobaktam",
             "Meticillin (MRSA)" = "MRSA", "Macrolides" = "Makrolidler", "Penicillins" = "Penisilinler")
pat_kisa <- c("Acinetobacter spp." = "Acinetobacter", "Enterococcus faecalis" = "E. faecalis",
              "Enterococcus faecium" = "E. faecium", "Escherichia coli" = "E. coli",
              "Klebsiella pneumoniae" = "K. pneumoniae", "Pseudomonas aeruginosa" = "P. aeruginosa",
              "Staphylococcus aureus" = "S. aureus", "Streptococcus pneumoniae" = "S. pneumoniae")
etiket <- function(patojen, grup, yanit = "R/N")
  paste0(pat_kisa[patojen], " – ", grup_tr[grup], fifelse(yanit == "R/N", "", paste0(" [", yanit, "]")))
# Grafik aygıtı: bu makinede Cairo yüklenemiyor; Türkçe karakterleri doğru basan macOS quartz PDF aygıtı kullanılır
qpdf <- function(filename, width, height, ...) grDevices::quartz(file = filename, type = "pdf", width = width, height = height)
grafik <- function(p, ad, w = 11, h = 8.5) ggsave(file.path(gdir, paste0(ad, ".pdf")), p, width = w, height = h, device = qpdf)

# =================================================================================================
# A. YAPISAL BETİMSELLER (bütün ülkeler, bütün yıllar) — R, I, S, %R okunmaz
# =================================================================================================
yap <- fread(file.path(turet, "atlas_hucre.csv"),
             select = c("iso3", "yil", "patojen", "grup", "N", "bastirilmis_pct", "seri_kesintili"))
if (any(c("R", "I", "S", "pct_R") %in% names(yap))) stop("Yapısal tabloya direnç sütunu girdi")
yap <- merge(yap, bolme, by = "iso3")
yap[, grup_etiket := etiket(patojen, grup)]

# Y1 · Hücre başına N
yaz(yap[, ozet(N), by = .(patojen, grup, grup_etiket)][order(patojen, grup)], "Y1a_N_grup")
yaz(yap[, ozet(N), by = yil][order(yil)],                                       "Y1b_N_yil")
yaz(yap[, ozet(N), by = .(iso3, yari)][order(iso3)],                            "Y1c_N_ulke")
yaz(yap[, ozet(N), by = yari],                                                  "Y1d_N_grup_bolme")

# Y2 · Küçük hücreler
bant <- function(x) cut(x, c(-Inf, 9, 19, 29, Inf), labels = c("N<10", "10-19", "20-29", "30+"))
yaz(dcast(yap[, .N, by = .(grup_etiket, b = bant(N))], grup_etiket ~ b, value.var = "N", fill = 0), "Y2a_N_bandi_grup")
yaz(dcast(yap[, .N, by = .(yil, b = bant(N))], yil ~ b, value.var = "N", fill = 0),                 "Y2b_N_bandi_yil")

# Y3 · Kompozisyon: yıl başına ülke sayısı, hücre sayısı, toplam N
y3 <- yap[, .(ulke = uniqueN(iso3), hucre = .N, toplam_N = sum(N)), by = .(yil, yari)][order(yil, yari)]
yaz(y3, "Y3_kompozisyon_yil")

# Y4 · Seri uzunluğu ve eğitim dönemindeki yıl sayısı
seri <- fread(file.path(turet, "atlas_seri.csv"), select = c("iso3", "patojen", "grup", "ilk_yil", "son_yil", "yil_sayisi", "seri_kesintili"))
seri <- merge(seri, bolme, by = "iso3")
egit <- yap[yil <= EGITIM_SON, .(egitim_yil_2000 = uniqueN(yil), egitim_yil_2005 = uniqueN(yil[yil >= 2005])), by = .(iso3, patojen, grup)]
seri <- merge(seri, egit, by = c("iso3", "patojen", "grup"), all.x = TRUE)
seri[is.na(egitim_yil_2000), `:=`(egitim_yil_2000 = 0L, egitim_yil_2005 = 0L)]
seri[, grup_etiket := etiket(patojen, grup)]
yaz(seri[, .(seri = .N, yil_sayisi_medyan = as.numeric(median(yil_sayisi)), yil_sayisi_en_kucuk = min(yil_sayisi),
             kesintili = sum(seri_kesintili), egitim_yili_medyan_2000 = as.numeric(median(egitim_yil_2000)),
             egitim_yili_medyan_2005 = as.numeric(median(egitim_yil_2005)),
             egitimde_5_yildan_az_2005 = sum(egitim_yil_2005 < 5), egitimde_hic_yok = sum(egitim_yil_2000 == 0)),
         by = .(grup_etiket, yari)][order(grup_etiket, yari)], "Y4_seri_uzunlugu")

# Y5 · Ülke-yıl toplam N ve yıllar arası log N değişimi (kompozisyon olaylarının izi)
uy <- yap[, .(toplam_N = sum(N), grup_sayisi = .N), by = .(iso3, yari, yil)][order(iso3, yil)]
uy[, `:=`(yil0 = shift(yil), N0 = shift(toplam_N)), by = iso3]
uy[, fark_logN := fifelse(!is.na(yil0) & yil - yil0 == 1L, log(toplam_N) - log(N0), NA_real_)]
yaz(uy[!is.na(fark_logN), ozet(fark_logN), by = yil][order(yil)], "Y5a_logN_degisim_yil")
yaz(uy[!is.na(fark_logN)][order(-abs(fark_logN))][1:40, .(iso3, yari, yil0, yil, N0, toplam_N, fark_logN, kat = exp(fark_logN))],
    "Y5b_en_buyuk_N_sicramalari")

# Y6 · Veri kalitesi (yaş ve cinsiyet bilgisinin tamlığı, %)
vk <- fread(file.path(turet, "atlas_veri_kalitesi.csv"), select = c("iso3", "yil", "patojen", "tam_yas", "tam_cins"))
vk <- merge(vk, bolme, by = "iso3")
yaz(vk[, .(hucre = .N, tam_yas_medyan = median(tam_yas, na.rm = TRUE), tam_cins_medyan = median(tam_cins, na.rm = TRUE),
           tam_yas_eksik = sum(is.na(tam_yas))), by = yil][order(yil)], "Y6a_veri_kalitesi_yil")
yaz(vk[, .(hucre = .N, tam_yas_medyan = median(tam_yas, na.rm = TRUE), tam_cins_medyan = median(tam_cins, na.rm = TRUE)),
       by = .(iso3, yari)][order(iso3)], "Y6b_veri_kalitesi_ulke")

# Y7 · GLASS yapısal (kan; R ve %R okunmaz)
gl <- fread(file.path(turet, "glass_hucre.csv"),
            select = c("iso3", "yil", "kullanim", "patojen", "ilac", "atlas_grup", "N", "N_toplam"))
if (any(c("R", "pct_R") %in% names(gl))) stop("GLASS yapısal tabloya direnç sütunu girdi")
gl <- gl[kullanim %in% c("tekrar", "uyum")]
yaz(gl[, ozet(N), by = .(kullanim, patojen, ilac, atlas_grup)][order(kullanim, patojen, ilac)], "Y7a_GLASS_N_ilac")
yaz(gl[, c(list(ulke = uniqueN(iso3), hucre = .N, toplam_N = sum(N)), ozet(N)), by = .(kullanim, yil)][order(kullanim, yil)], "Y7b_GLASS_yil")
gs <- fread(file.path(turet, "glass_seri.csv"), select = c("kullanim", "atlas_grup", "yil_sayisi", "seri_kesintili"))
yaz(gs[kullanim %in% c("tekrar", "uyum"), .(seri = .N, yil_sayisi_medyan = as.numeric(median(yil_sayisi)), kesintili = sum(seri_kesintili)),
       by = .(kullanim, eslenen = !is.na(atlas_grup) & atlas_grup != "")][order(kullanim, eslenen)], "Y7c_GLASS_seri")

# Grafik: kompozisyon (iki ayrı panel; çift y ekseni yok)
y3l <- melt(y3, id.vars = c("yil", "yari"), measure.vars = c("ulke", "toplam_N"))
y3l[, variable := fifelse(variable == "ulke", "Raporlayan ülke sayısı", "Toplam test edilen izolat (N)")]
y3l[, yari := c(kesif = "Keşif", dogrulama = "Doğrulama", bolme_disi = "Bölme dışı (LIE)")[yari]]
grafik(ggplot(y3l, aes(yil, value, colour = yari)) + geom_line() + geom_point(size = 1) +
         facet_wrap(~variable, ncol = 1, scales = "free_y") + labs(x = "Yıl", y = NULL, colour = NULL) +
         theme_minimal(base_size = 11), "Y_kompozisyon", w = 9, h = 7)
rm(gl, gs, vk)

# =================================================================================================
# B. DİRENÇ BETİMSELLERİ (yalnız keşif grubu, 2000–2016)
# =================================================================================================
d <- fread(file.path(turet, "atlas_hucre.csv"), select = c("iso3", "yil", "patojen", "grup", "N", "R", "I", "S"))[
       iso3 %in% kesif & yil <= EGITIM_SON]
invisible(gc())
if (!all(d$iso3 %in% kesif) || max(d$yil) > EGITIM_SON) stop("KÖRLÜK: direnç tablosunda keşif dışı ülke ya da 2016 sonrası yıl")

# Yanıtlar (Karar 2A): her grupta R/N; S. pneumoniae penisilinde ayrıca (R+I)/N
spn <- d$patojen == "Streptococcus pneumoniae" & d$grup == "Penicillins"
dd <- rbind(d[, .(iso3, yil, patojen, grup, N, pay = R, yanit = "R/N")],
            d[spn & !is.na(I), .(iso3, yil, patojen, grup, N, pay = R + I, yanit = "(R+I)/N")])
spn_I_yok <- sum(spn & is.na(d$I))
dd[, p := pay / N]
dd[, logit := log((pay + 0.5) / (N - pay + 0.5))]           # Karar 3A: ampirik logit
dd[, gosterge := etiket(patojen, grup, yanit)]
dd[, donem := fifelse(yil <= 2004, "2000–2004", "2005–2016")]
gosterge_sirasi <- unique(dd[order(patojen, grup, yanit != "R/N"), gosterge])

# D1 · Dağılım özetleri (Karar 1A, 4A): yüzde (p) ve ampirik logit; ağırlıksız ve havuzlanmış
betimle <- function(x, by) rbind(
  x[, c(list(olcek = "p (R/N)",       havuzlanmis_p = sum(pay) / sum(N), toplam_N = sum(N)), ozet(p)),     by = by],
  x[, c(list(olcek = "ampirik logit", havuzlanmis_p = sum(pay) / sum(N), toplam_N = sum(N)), ozet(logit)), by = by])
d1a <- rbind(betimle(copy(dd)[, donem := "2000–2016"], c("gosterge", "donem")), betimle(dd, c("gosterge", "donem")))
yaz(d1a[order(match(gosterge, gosterge_sirasi), olcek, donem)], "D1a_dagilim_gosterge_donem")
yaz(betimle(dd, c("gosterge", "yil"))[order(match(gosterge, gosterge_sirasi), olcek, yil)], "D1b_dagilim_gosterge_yil")
yaz(betimle(dd, c("gosterge", "iso3"))[order(match(gosterge, gosterge_sirasi), olcek, iso3)], "D1c_dagilim_gosterge_ulke")
# D1d · Aynı özet yalnız N ≥ 30 hücrelerde (küçük hücrelerin uç değerlerinin etkisini göstermek için; hiçbir hücre silinmez)
yaz(betimle(copy(dd)[N >= 30][, donem := "2000–2016"], c("gosterge", "donem"))[order(match(gosterge, gosterge_sirasi), olcek)],
    "D1d_dagilim_gosterge_N30")

# D2 · p = 0 ve p = 1 hücreleri
yaz(dd[, .(hucre = .N, p_sifir = sum(pay == 0), p_bir = sum(pay == N), p_sifir_oran = mean(pay == 0), p_bir_oran = mean(pay == N)),
       by = .(gosterge)][order(match(gosterge, gosterge_sirasi))], "D2_sifir_bir_hucreler")

# D3 · Seri içi ve seriler arası varyans (logit; 2000–2016)
sv <- dd[, .(yil_sayisi = .N, seri_ort = mean(logit), seri_ici_var = if (.N > 1) var(logit) else NA_real_,
             beklenen_binom_var = mean(1 / (pay + 0.5) + 1 / (N - pay + 0.5))), by = .(gosterge, iso3)]
sv[, fazla_var := seri_ici_var - beklenen_binom_var]   # toplamsal ölçü: gruplar arasında karşılaştırılabilir (oran N ile büyür)
yaz(sv[, .(seri = .N, seriler_arasi_varyans = var(seri_ort), seri_ici_varyans_ort = mean(seri_ici_var, na.rm = TRUE),
           seri_ici_beklenen_binom_var_ort = mean(beklenen_binom_var),
           seri_ici_gozlenen_bolu_beklenen = mean(seri_ici_var, na.rm = TRUE) / mean(beklenen_binom_var),
           seri_ici_fazla_varyans_ort = mean(fazla_var, na.rm = TRUE), seri_ici_fazla_varyans_medyan = median(fazla_var, na.rm = TRUE)),
       by = gosterge][order(match(gosterge, gosterge_sirasi))], "D3_seri_ici_seriler_arasi_varyans")

# D4 · Yıllar arası değişim (ardışık yıllar)
setorder(dd, iso3, gosterge, yil)
dd[, `:=`(yil0 = shift(yil), pay0 = shift(pay), N0 = shift(N), p0 = shift(p), logit0 = shift(logit)), by = .(iso3, gosterge)]
dg <- dd[!is.na(yil0) & yil - yil0 == 1L]
dg[, `:=`(fark_p = p - p0, fark_logit = logit - logit0, p_ort = (pay + pay0) / (N + N0))]
dg[, binom_var := p_ort * (1 - p_ort) * (1 / N + 1 / N0)]   # yalnız örnekleme hatası olsaydı farkın varyansı
dg[, z := fifelse(binom_var > 0, fark_p / sqrt(binom_var), NA_real_)]
yaz(rbind(dg[, c(list(olcek = "p farkı"),     ozet(fark_p)),     by = .(gosterge, donem)],
          dg[, c(list(olcek = "logit farkı"), ozet(fark_logit)), by = .(gosterge, donem)])[order(match(gosterge, gosterge_sirasi), olcek, donem)],
    "D4a_yillar_arasi_degisim_gosterge")
yaz(dg[, c(list(olcek = "logit farkı"), ozet(fark_logit)), by = yil][order(yil)], "D4b_yillar_arasi_degisim_yil")

# D5 · Aşırı yayılım oranı (Karar 5A; test yok): ortalama z² ≈ 1 ise değişim yalnız örnekleme hatası kadar.
#      Not: gerçek eğilim (trend) de z²'yi büyütür; bu oran eğilimi ayırmaz.
yaz(dg[!is.na(z), .(degisim = .N, asiri_yayilim_orani = mean(z^2), z2_medyan = median(z^2),
                    abs_z_1_96_ustu_oran = mean(abs(z) > 1.96)), by = .(gosterge, donem)][order(match(gosterge, gosterge_sirasi), donem)],
    "D5a_asiri_yayilim_gosterge")
ser5 <- dg[!is.na(z), .(degisim = .N, oran = mean(z^2)), by = .(gosterge, iso3)][degisim >= 5]
yaz(ser5[, c(list(seri = .N), ozet(oran)), by = gosterge][order(match(gosterge, gosterge_sirasi))], "D5b_asiri_yayilim_seri_dagilimi")
yaz(dg[is.na(z), .N, by = gosterge], "D5c_z_tanimsiz_degisimler")   # iki yılda da p = 0 ya da 1
# N ≥ 30 alt sınırı (iki yılda da): z normal yaklaşıma dayanır; çok küçük hücrelerde anlamsızdır
dg30 <- dg[!is.na(z) & N >= 30 & N0 >= 30]
yaz(dg30[, .(degisim = .N, asiri_yayilim_orani = mean(z^2), z2_medyan = median(z^2), ort_bolu_medyan = mean(z^2) / median(z^2),
             abs_z_1_96_ustu_oran = mean(abs(z) > 1.96)), by = .(gosterge, donem)][order(match(gosterge, gosterge_sirasi), donem)],
    "D5a_N30_asiri_yayilim_gosterge")
ser30 <- dg30[, .(degisim = .N, oran = mean(z^2)), by = .(gosterge, iso3)][degisim >= 5]
yaz(ser30[, c(list(seri = .N), ozet(oran)), by = gosterge][order(match(gosterge, gosterge_sirasi))], "D5b_N30_asiri_yayilim_seri_dagilimi")
# D5d · Yıllık logit değişimin fazla varyansı (toplamsal; gruplar arasında karşılaştırılabilir):
#       ortalama (logit farkı)² − ortalama beklenen örnekleme varyansı. Eğilimi ayırmaz.
dg[, v_logit := 1 / (pay + 0.5) + 1 / (N - pay + 0.5) + 1 / (pay0 + 0.5) + 1 / (N0 - pay0 + 0.5)]
yaz(rbind(dg[, .(alt_sinir = "yok", degisim = .N, ort_kare_fark = mean(fark_logit^2), beklenen = mean(v_logit),
                 fazla_varyans = mean(fark_logit^2) - mean(v_logit)), by = .(gosterge, donem)],
          dg[N >= 30 & N0 >= 30, .(alt_sinir = "N>=30", degisim = .N, ort_kare_fark = mean(fark_logit^2), beklenen = mean(v_logit),
                 fazla_varyans = mean(fark_logit^2) - mean(v_logit)), by = .(gosterge, donem)])[order(match(gosterge, gosterge_sirasi), donem, alt_sinir)],
    "D5d_logit_degisim_fazla_varyans")

# D6 · I ve S payı (I ve S'nin tanımlı olduğu gruplar; yalnız R/N göstergeleri)
d6 <- d[!is.na(I) & !is.na(S)]
d6[, gosterge := etiket(patojen, grup)]
yaz(d6[, .(hucre = .N, I_pay_ort = mean(I / N), I_pay_havuz = sum(I) / sum(N), S_pay_ort = mean(S / N), S_pay_havuz = sum(S) / sum(N)),
       by = .(gosterge, yil)][order(gosterge, yil)], "D6_I_S_payi")

# Aykırı değer listesi (Karar 6A): en büyük |z| değerli 50 yıllar arası değişim; silme ya da test yok
yaz(dg[!is.na(z)][order(-abs(z))][1:50, .(iso3, gosterge, yil0, yil, N0, N, p0 = round(p0, 4), p = round(p, 4),
                                          fark_p = round(fark_p, 4), z = round(z, 2))], "D7_en_buyuk_standart_degisimler")
yaz(dg30[order(-abs(z))][1:50, .(iso3, gosterge, yil0, yil, N0, N, p0 = round(p0, 4), p = round(p, 4),
                                 fark_p = round(fark_p, 4), z = round(z, 2))], "D7_N30_en_buyuk_standart_degisimler")

# D8 · Seri içi standartlaştırılmış sapma: her hücrenin kendi serisinin havuzlanmış oranından sapması / binom SH
sk <- dd[, .(p_s = sum(pay) / sum(N)), by = .(iso3, gosterge)]
hs <- merge(dd, sk, by = c("iso3", "gosterge"))[p_s > 0 & p_s < 1]
hs[, z_seri := (p - p_s) / sqrt(p_s * (1 - p_s) / N)]
yaz(rbind(hs[, .(alt_sinir = "yok", hucre = .N, ort_z2 = mean(z_seri^2), medyan_z2 = median(z_seri^2), abs_z_3_ustu = mean(abs(z_seri) > 3)), by = gosterge],
          hs[N >= 30, .(alt_sinir = "N>=30", hucre = .N, ort_z2 = mean(z_seri^2), medyan_z2 = median(z_seri^2), abs_z_3_ustu = mean(abs(z_seri) > 3)), by = gosterge])[
      order(match(gosterge, gosterge_sirasi), alt_sinir)], "D8_seri_ici_standart_sapma")

# ---- Grafikler (D7) ---------------------------------------------------------------------------
dd[, gosterge := factor(gosterge, levels = gosterge_sirasi)]
tema <- theme_minimal(base_size = 9) + theme(strip.text = element_text(size = 8.5))
# 27 panel tek sayfada okunmuyor: göstergeler iki sayfaya bölünür (14 + 13), sayfa başına 4 sütun
iki_sayfa <- function(f, ad, w = 11, h = 8.5) {
  qpdf(file.path(gdir, paste0(ad, ".pdf")), width = w, height = h)
  print(f(gosterge_sirasi[1:14])); print(f(gosterge_sirasi[15:length(gosterge_sirasi)]))
  invisible(dev.off())
}
iki_sayfa(function(gs) ggplot(dd[gosterge %in% gs], aes(p)) + geom_histogram(bins = 30) + facet_wrap(~gosterge, ncol = 4, scales = "free") + tema +
            labs(x = "Direnç oranı R/N (keşif grubu, 2000–2016)", y = "Hücre"), "D_g1_histogram_p")
iki_sayfa(function(gs) ggplot(dd[gosterge %in% gs], aes(logit)) + geom_histogram(bins = 30) + facet_wrap(~gosterge, ncol = 4, scales = "free") + tema +
            labs(x = "Ampirik logit", y = "Hücre"), "D_g2_histogram_logit")
iki_sayfa(function(gs) ggplot(dd[gosterge %in% gs], aes(sample = logit)) + stat_qq(size = 0.5) + stat_qq_line(colour = "grey40") +
            facet_wrap(~gosterge, ncol = 4, scales = "free") + tema + labs(x = "Normal dağılım nicelikleri", y = "Ampirik logit"), "D_g3_qq_logit")
grafik(ggplot(dd, aes(x = gosterge, y = p)) + geom_boxplot(outlier.size = 0.4) + coord_flip() + theme_minimal(base_size = 9) +
         labs(x = NULL, y = "Direnç oranı R/N (keşif grubu, 2000–2016)"), "D_g4_kutu_p")
# Huni grafiği: grubun havuzlanmış oranı etrafında binom sınırları (±2, ±3 SH) ve aşırı yayılımla genişletilmiş sınırlar
huni_p <- dd[, .(p_h = sum(pay) / sum(N), N_min = min(N), N_max = max(N)), by = gosterge]
phi <- merge(dd, huni_p, by = "gosterge")[p_h > 0 & p_h < 1, .(phi = mean((p - p_h)^2 / (p_h * (1 - p_h) / N))), by = gosterge]
huni <- merge(huni_p, phi, by = "gosterge")[, .(N = exp(seq(log(N_min), log(N_max), length.out = 80))), by = .(gosterge, p_h, phi)]
huni[, se := sqrt(p_h * (1 - p_h) / N)]
iki_sayfa(function(gs) ggplot(dd[gosterge %in% gs], aes(N, p)) + geom_point(size = 0.5, alpha = 0.5) +
         geom_line(data = huni[gosterge %in% gs], aes(N, pmin(1, p_h + 3 * se)), inherit.aes = FALSE, colour = "steelblue", linetype = 2) +
         geom_line(data = huni[gosterge %in% gs], aes(N, pmax(0, p_h - 3 * se)), inherit.aes = FALSE, colour = "steelblue", linetype = 2) +
         geom_line(data = huni[gosterge %in% gs], aes(N, pmin(1, p_h + 3 * se * sqrt(pmax(phi, 1)))), inherit.aes = FALSE, colour = "firebrick") +
         geom_line(data = huni[gosterge %in% gs], aes(N, pmax(0, p_h - 3 * se * sqrt(pmax(phi, 1)))), inherit.aes = FALSE, colour = "firebrick") +
         geom_hline(data = huni_p[gosterge %in% gs], aes(yintercept = p_h), colour = "grey40") +
         scale_x_log10() + facet_wrap(~gosterge, ncol = 4, scales = "free") + tema +
         labs(x = "N (log ölçek)", y = "R/N", caption = "Mavi kesikli: yalnız binom örnekleme hatası, ±3 SH.\nKırmızı: aşırı yayılımla genişletilmiş ±3 SH. Siyah yatay: grubun havuzlanmış oranı."),
       "D_g5_huni")
iki_sayfa(function(gs) ggplot(dd[gosterge %in% gs], aes(yil, p, group = iso3)) + geom_line(colour = "grey45", linewidth = 0.35) +
            facet_wrap(~gosterge, ncol = 4, scales = "free_y") + tema + labs(x = "Yıl", y = "R/N (her çizgi bir keşif ülkesi)"), "D_g6_seriler")
# D_g8 · Seri içi huni: her hücrenin kendi serisinin havuzlanmış oranından standartlaştırılmış sapması, N'e karşı
hs[, gosterge := factor(gosterge, levels = gosterge_sirasi)]
iki_sayfa(function(gs) ggplot(hs[gosterge %in% gs], aes(N, z_seri)) + geom_point(size = 0.5, alpha = 0.5) +
            geom_hline(yintercept = c(-3, 3), colour = "steelblue", linetype = 2) + geom_hline(yintercept = 0, colour = "grey40") +
            scale_x_log10() + facet_wrap(~gosterge, ncol = 4, scales = "free_y") + tema +
            labs(x = "N (log ölçek)", y = "(p − serinin kendi oranı) / binom SH",
                 caption = "Mavi kesikli: ±3; yalnız örnekleme hatası olsaydı noktaların %99,7'si bu bant içinde kalırdı."), "D_g8_seri_ici_huni")
qpdf(file.path(gdir, "D_g7_isi_haritasi.pdf"), width = 9, height = 6)
for (g in gosterge_sirasi) print(ggplot(dd[gosterge == g], aes(yil, iso3, fill = p)) + geom_tile() +
                                   scale_fill_viridis_c(limits = c(0, NA)) + theme_minimal(base_size = 10) +
                                   labs(title = g, x = "Yıl", y = NULL, fill = "R/N"))
invisible(dev.off())

# ---- Son körlük denetimi ve oturum ----------------------------------------------------------------
if (!all(c(dd$iso3, dg$iso3, d6$iso3) %in% kesif) || max(c(dd$yil, dg$yil, d6$yil)) > EGITIM_SON)
  stop("KÖRLÜK: direnç çıktılarında keşif dışı ülke ya da 2016 sonrası yıl")
writeLines(c(paste("Tohum:", TOHUM), paste("Tarih:", format(Sys.time(), "%Y-%m-%d %H:%M")),
             paste("Keşif ülkeleri:", paste(sort(kesif), collapse = " ")),
             paste("Direnç hücreleri (keşif, 2000–2016):", nrow(d)),
             paste("S. pneumoniae penisilinde I olmadığı için (R+I)/N hesaplanamayan hücre:", spn_I_yok),
             capture.output(sessionInfo())), file.path(cikti, "99_oturum.txt"))
cat("Bitti. Yapısal hücre:", nrow(yap), "· direnç hücresi (keşif, 2000–2016):", nrow(d), "· yıllar arası değişim:", nrow(dg), "\n")
