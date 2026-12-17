# Rapor 6 güncellemesi (17.12.2026): mevcut benzetim çıktısından az küme I. tip hata tablosu.
# Yeni test ya da benzetim yapılmaz; yalnız output/08_benzetim/rapor/01_tip1_hata_ve_icc.csv yeniden düzenlenir.
set.seed(20261217)
suppressMessages(library(data.table))
kok <- getwd()  # depo kökünden çalıştırılır
stopifnot(file.exists(file.path(kok, "output")))
d <- fread(file.path(kok, "output/08_benzetim/rapor/01_tip1_hata_ve_icc.csv"))
x <- unique(d[standart == "yok" & covid == "yok",
              .(I_ulke, asiri_duzey, kompozisyon, test, oran, bant_ust, bant_alt)])
etiket <- c(ret_ha_05 = "H\\textsubscript{A} (Holm + kapsama $<$\\%93)",
            ret_h1z_05 = "H1-$z^2$", ret_h1l_05 = "H1-logit",
            ret_h2z_05 = "H2-$z^2$", ret_h2l_05 = "H2-logit",
            fwer_holm5_05 = "5 testli Holm ailesi (FWER)")
x <- x[test %in% names(etiket)]
x[, kol := paste0(I_ulke, "_", asiri_duzey)]
hucre <- function(o, u, a) {
  s <- formatC(100 * o, format = "f", digits = 1); s <- sub("\\.", "{,}", s)
  if (o > u) paste0("\\textbf{", s, "}") else if (o < a) paste0("\\textit{", s, "}") else s
}
x[, h := mapply(hucre, oran, bant_ust, bant_alt)]
g <- dcast(x, test + kompozisyon ~ kol, value.var = "h")
g[, sira := match(test, names(etiket))]
setorder(g, sira, kompozisyon)
satir <- g[, paste0(etiket[test], " & ", kompozisyon, " & ", `15_dusuk`, " & ", `15_yuksek`, " & ",
                    `30_dusuk`, " & ", `30_yuksek`, "\\\\")]
dir.create(file.path(kok, "raporlar/rapor05/tablolar"), showWarnings = FALSE)
writeLines(satir, file.path(kok, "raporlar/rapor05/tablolar/05_tip1_az_kume.tex"))
fwrite(x[, .(I_ulke, asiri_duzey, kompozisyon, test, oran, bant_alt, bant_ust)],
       file.path(kok, "raporlar/rapor05/tablolar/05_tip1_az_kume.csv"))
writeLines(c(paste("tohum 20261217;", format(Sys.time())), capture.output(sessionInfo())),
           file.path(kok, "raporlar/rapor05/tablolar/99_oturum_guncelleme.txt"))
cat(satir, sep = "\n")
