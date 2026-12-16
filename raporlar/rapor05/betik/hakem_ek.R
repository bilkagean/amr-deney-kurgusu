set.seed(20261216)
O <- "raporlar/rapor05/tablolar"; dir.create("raporlar/rapor05/sekiller", showWarnings=FALSE)
## 4: PIT ve QQ (keşif grubu, iç doğrulama 2015-2016)
h <- read.csv("output/07b_iyi_model/01_hucre_tahminleri.csv")
h <- h[h$gozlendi %in% TRUE & is.finite(h$z) & is.finite(h$Fle), ]
pit <- h$Flt + runif(nrow(h)) * (h$Fle - h$Flt)
ks_pit <- ks.test(pit, "punif"); ks_z <- ks.test(h$z, "pnorm")
br <- seq(0,1,0.1); tab <- table(cut(pit, br, include.lowest=TRUE))
cairo_pdf("raporlar/rapor05/sekiller/pit_qq.pdf", width=10, height=4.5); par(mfrow=c(1,2))
hist(pit, breaks=br, freq=FALSE, main=sprintf("Rastgeleleştirilmiş PIT (n=%d)", length(pit)), xlab="PIT", col="grey85")
abline(h=1, col="red", lwd=2)
qqnorm(h$z, main="z için normal QQ", pch=16, cex=.5); qqline(h$z, col="red", lwd=2); dev.off()
oz4 <- data.frame(n=length(pit), z_ort=mean(h$z), z_sd=sd(h$z), Ez2=mean(h$z^2),
  carpiklik=mean((h$z-mean(h$z))^3)/sd(h$z)^3, basiklik_fazla=mean((h$z-mean(h$z))^4)/sd(h$z)^4-3,
  kapsama95=mean(h$kapsandi, na.rm=TRUE), KS_pit_D=unname(ks_pit$statistic), KS_pit_p=ks_pit$p.value,
  KS_z_D=unname(ks_z$statistic), KS_z_p=ks_z$p.value,
  pit_uc_pay=mean(pit<.025|pit>.975))
write.csv(oz4, file.path(O,"01_pit_ozet.csv"), row.names=FALSE)
write.csv(data.frame(aralik=names(tab), n=as.vector(tab), beklenen=length(pit)/10), file.path(O,"02_pit_histogram.csv"), row.names=FALSE)
## 3: MC hatası (D=50 vs D=200, aynı dal, aynı veri)
f <- list.files("output/08_benzetim/pilot_run2_v2_raw", "^dal_.*\\.rds$", full.names=TRUE)
k <- do.call(rbind, lapply(f, function(p) as.data.frame(readRDS(p)$kars_50_200)))
m <- c("ort_z2","kaps19","h1z_est","h1z_t","h2z_t","ha19_t")
mc <- do.call(rbind, lapply(split(k, k$kompozisyon), function(d) do.call(rbind, lapply(m, function(v){
  a <- d[[paste0(v,"_50")]]; b <- d[[paste0(v,"_200")]]; fd <- a-b
  data.frame(kompozisyon=d$kompozisyon[1], metrik=v, n_dal=length(fd), ort_200=mean(b),
    dallar_arasi_sd=sd(b), fark_ort=mean(fd), fark_sd=sd(fd),
    mcse_D200=sd(fd)/sqrt(3), mcse_D50=sd(fd)*2/sqrt(3),
    mcse_payi_pct=100*(sd(fd)/sqrt(3))/sd(b))}))))
## 200 çekiliş ilk 50yi içerir (iç içe): a-b=(3/4)(ort50-ort150) => Var(a-b)=3*s2/200 => MCSE(D=200)=sd/sqrt(3), MCSE(D=50)=2sd/sqrt(3)
pv <- function(x,y) mean((x<.05)!=(y<.05))*100
uy <- do.call(rbind, lapply(split(k,k$kompozisyon), function(d) data.frame(kompozisyon=d$kompozisyon[1],
  h1z_ret_uyusmaz_pct=pv(d$h1z_p_50,d$h1z_p_200), h2z_ret_uyusmaz_pct=pv(d$h2z_p_50,d$h2z_p_200),
  ha19_ret_uyusmaz_pct=pv(d$ha19_p_50,d$ha19_p_200))))
write.csv(mc, file.path(O,"03_mc_hata_tablosu.csv"), row.names=FALSE)
write.csv(uy, file.path(O,"04_ret_uyusmazligi.csv"), row.names=FALSE)
writeLines(c(paste("tohum 20261216 |", R.version.string), capture.output(sessionInfo())[1:3]), file.path(O,"99_oturum.txt"))
print(oz4); print(tab); print(mc, digits=3); print(uy)
