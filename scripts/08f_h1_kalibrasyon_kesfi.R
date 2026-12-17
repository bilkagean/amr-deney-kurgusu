# scripts/08f_h1_kalibrasyon_kesfi.R
# S-11 (16.12.2026) keşif hesabı, karara bağlayıcı değil: N-05 seçeneği D ("benzetimden ayarlanmış kritik değer")
# eldeki Run 4 çıktısıyla değerlendirildi ve reddedildi. Girdi yalnız output/08_benzetim/ana_run4_raw (sentetik); K1 kapalı.
# Çıktı: output/08_benzetim/rapor/10_h1_kalibrasyon_kesfi.txt
set.seed(20261216L)
suppressMessages(library(data.table))
kok <- getwd()  # depo kökünden çalıştırılır (17.12.2026: sabit yerel yol kaldırıldı; hesap değişmedi)
fs <- list.files(file.path(kok, "output/08_benzetim/ana_run4_raw"), full.names = TRUE)
ana <- rbindlist(lapply(fs, function(f) readRDS(f)$ana), fill = TRUE)
ana[, `:=`(tost_z = h1z_pre_n == 3L & is.finite(h1z_pre_ci90) & h1z_pre_ci90 < 0.17,
           tost_l = h1l_pre_n == 3L & is.finite(h1l_pre_ci90) & h1l_pre_ci90 < 0.31)]
# 1) Kritik p eşikleri: COVID=var boş hücreler (standart=yok; zamanlama boşta kopya -> yalnız 'ortak')
bos <- ana[standart == "yok" & covid == "var" & zamanlama == "ortak"]
esik <- bos[, .(z05 = quantile(h1z_p, 0.05, type = 1), z01 = quantile(h1z_p, 0.01, type = 1),
                l05 = quantile(h1l_p, 0.05, type = 1), l01 = quantile(h1l_p, 0.01, type = 1), n = .N),
            by = .(I_ulke, asiri_duzey, kompozisyon)]
cat("== Katman bazında ayarlanmış p eşikleri (COVID var, etkisiz; tek yönlü) ==\n"); print(esik)
# Gerçek veri için en temkinli eşik: I=15, aşırı düzey ve kompozisyon bilinmediği için en küçük eşik
e15 <- esik[I_ulke == 15, .(z05 = min(z05), z01 = min(z01), l05 = min(l05), l01 = min(l01))]
cat("\n== I=15 için kullanılacak (en temkinli) eşikler ==\n"); print(e15)
tq <- function(p, df) qt(1 - p, df)  # bilgi amaçlı: yaklaşık t karşılığı (medyan df ile)
cat(sprintf("Yaklaşık t karşılığı (medyan df): z² a=0,05 -> %.2f | a=0,01 -> %.2f ; logit a=0,05 -> %.2f | a=0,01 -> %.2f\n",
    tq(e15$z05, median(bos$h1z_df, na.rm=TRUE)), tq(e15$z01, median(bos$h1z_df, na.rm=TRUE)),
    tq(e15$l05, median(bos$h1l_df, na.rm=TRUE)), tq(e15$l01, median(bos$h1l_df, na.rm=TRUE))))
# 2) Kontrol: bu eşiklerle I=15 COVID=var boş hücrelerde I. tip hata
k <- bos[I_ulke == 15, .(z05 = mean(h1z_p < e15$z05), z01 = mean(h1z_p < e15$z01),
                         l05 = mean(h1l_p < e15$l05), l01 = mean(h1l_p < e15$l01)), by = .(asiri_duzey, kompozisyon)]
cat("\n== Ayarlı eşiklerle I. tip hata (I=15, COVID var) ==\n"); print(k)
# 3) Güç: I=15 etki hücreleri. 4.3 eşlemesi: logit 'orta', z² 'kucuk' (D-08 B'); alfa=0,01 (Holm en katı)
g <- ana[I_ulke == 15 & standart != "yok"]
guc <- g[, .(z2_nominal_01 = mean(h1z_p < 0.01), z2_ayarli_01 = mean(h1z_p < e15$z01),
             z2_ayarli_01_tost = mean(h1z_p < e15$z01 & tost_z),
             logit_nominal_01 = mean(h1l_p < 0.01), logit_ayarli_01 = mean(h1l_p < e15$l01),
             logit_ayarli_01_tost = mean(h1l_p < e15$l01 & tost_l),
             z2_ayarli_05 = mean(h1z_p < e15$z05), logit_ayarli_05 = mean(h1l_p < e15$l05)),
         by = .(standart, covid)]
setorder(guc, standart, covid)
cat("\n== Güç, I=15 (diğer faktörlerin ortalaması) ==\n"); print(guc, digits = 3)
cat("\n4.3 kararı için ilgili satırlar: logit -> standart=orta ; z² -> standart=kucuk. Gerçek veride COVID var.\n")
