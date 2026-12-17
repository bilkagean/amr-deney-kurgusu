# 17c_ikincil_bh.R
# S-21: İkincil testlerin tek ailede Benjamini–Hochberg düzeltmesi (ön kayıt Bölüm 12: "İkincil: ... kohort etkileri ... BH").
# Aile, p-değerlerine bakılmadan kural olarak sabittir (S-21):
#   H2 ikincil (13_h2/01_h2_varyantlar.csv): varyant ∈ {ikincil_hastane_farki, ikincil_hastane_farki_yalniz_dogrudan_21,
#       ikincil_hastane_farki_agirliksiz_sinif, ikincil_ortak_nabiz_ITS} × yanıt {z2, logit}  -> 8 test, p = p_tek.
#   H1 kohort etkileri (12_h1/02_kontrastlar.csv): varyant = birincil, Coef ∈ {att_k2019, att_k2020} × yanıt -> 4 test, p = p_tek.
#   Toplam 12 test; BH q-değerleri. Karara girmez (ikincil); Holm ailesi etkilenmez.
set.seed(20261217)
suppressMessages({ library(data.table) })
kok <- normalizePath("."); stopifnot(file.exists(file.path(kok, "CLAUDE.md")))
h2 <- fread(file.path(kok, "output", "13_h2", "01_h2_varyantlar.csv"))
h2 <- h2[varyant %in% c("ikincil_hastane_farki", "ikincil_hastane_farki_yalniz_dogrudan_21",
                        "ikincil_hastane_farki_agirliksiz_sinif", "ikincil_ortak_nabiz_ITS"),
         .(hipotez = "H2", test = varyant, yanit, est, se, p_tek)]
h1 <- fread(file.path(kok, "output", "12_h1", "02_kontrastlar.csv"))
h1 <- h1[varyant == "birincil" & Coef %in% c("att_k2019", "att_k2020"),
         .(hipotez = "H1 (keşifsel)", test = Coef, yanit, est = Est, se = SE, p_tek)]
a <- rbind(h2, h1); stopifnot(nrow(a) == 12L, !anyNA(a$p_tek))
a[, q_BH := p.adjust(p_tek, method = "BH")]
a[, q_BH_0_05 := q_BH < 0.05]
a <- a[order(p_tek)]
dir.create(cik <- file.path(kok, "output", "17c_ikincil_bh"), showWarnings = FALSE)
fwrite(a, file.path(cik, "01_ikincil_bh.csv"))
writeLines(c(sprintf("İkincil aile (BH, 12 test): q < 0,05 olan %d test", sum(a$q_BH_0_05)),
             sprintf("%s | %s | %s | est %.4g | p_tek %.4g | q_BH %.4g", a$hipotez, a$test, a$yanit, a$est, a$p_tek, a$q_BH)),
           file.path(cik, "00_ozet.txt"))
writeLines(c(sprintf("Betik: scripts/17c_ikincil_bh.R  Tarih: %s", format(Sys.time(), "%Y-%m-%d %H:%M")), "Tohum: 20261217 (rastgelelik yok)",
             capture.output(sessionInfo())), file.path(cik, "99_oturum_17c.txt"))
