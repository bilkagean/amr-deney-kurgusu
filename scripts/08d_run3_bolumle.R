# scripts/08d_run3_bolumle.R
# Run 3 için kalan Stan görevlerini (190 uyum: 91x15-ülke + 99x30-ülke) Run 1'de
# ölçülen gerçek sürelerle (15-ülke = 41.5 dk, 30-ülke = 67.5 dk) us-central1'deki
# 4 paralel VM'e (280 vCPU = 70 Stan aynı anda) LPT dengelemesiyle dağıtır.
# Bu betik HİÇBİR VM başlatmaz; yalnız plan tablosunu (output/08_benzetim/hazirlik/run3_vm_plani.csv)
# ve kullanıcı onayından sonra çalıştırılacak komutları üretir.

suppressMessages(library(data.table))

kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

haz_dir   <- file.path(kok, "output", "08_benzetim", "hazirlik")
pilot_dir <- file.path(kok, "output", "08_benzetim", "stan_pilot")
ana_dir   <- file.path(kok, "output", "08_benzetim", "stan_uyumlar")

gorev <- fread(file.path(haz_dir, "stan_gorev_listesi.csv"))

# Halihazırda başarıyla bitmiş Stan .rds dosyalarını tespit et
mevcut_dosyalar <- c(
  if (dir.exists(pilot_dir)) list.files(pilot_dir, pattern = "^stan_[0-9]{3}\\.rds$") else character(),
  if (dir.exists(ana_dir))   list.files(ana_dir,   pattern = "^stan_[0-9]{3}\\.rds$") else character()
)
tamam_ids <- sort(unique(as.integer(gsub("^stan_([0-9]{3})\\.rds$", "\\1", mevcut_dosyalar))))
kalan <- gorev[!(stan_id %in% tamam_ids)]

cat(sprintf("Toplam Stan: %d | Tamamlanan: %d | Kalan Run 3: %d (15-ülke: %d, 30-ülke: %d)\n",
            nrow(gorev), length(tamam_ids), nrow(kalan),
            sum(kalan$I_ulke == 15L), sum(kalan$I_ulke == 30L)))

if (nrow(kalan) == 0L) {
  cat("Tüm 200 Stan uyumu zaten tamamlanmış!\n")
  quit(save = "no", status = 0)
}

# Run 1 gerçek ölçülen süreler (ozet_batch_20261212_231839.csv)
kalan[, agirlik_dk := fifelse(I_ulke == 30L, 67.5, 41.5)]
# LPT sırası: 30-ülke önce (uzun kuyruk sıfırlanır), sonra 15-ülke
setorder(kalan, -I_ulke, stan_id)

# 6 VM filosu (2 bölge: us-central1 184 vCPU + us-east1 184 vCPU = 368/384 vCPU = 92 paralel Stan!)
vms <- data.table(
  batch_name = c("vm1_usc_c2d56", "vm2_usc_c2d32", "vm3_usc_n2_96",
                 "vm4_use_c2d56", "vm5_use_c2d32", "vm6_use_n2_96"),
  vm_name    = c("amr-run3-vm1", "amr-run3-vm2", "amr-run3-vm3",
                 "amr-run3-vm4", "amr-run3-vm5", "amr-run3-vm6"),
  zone       = c("us-central1-a", "us-central1-b", "us-central1-c",
                 "us-east1-b",    "us-east1-c",    "us-east1-d"),
  mtype      = c("c2d-highcpu-56", "c2d-highcpu-32", "n2-highcpu-96",
                 "c2d-highcpu-56", "c2d-highcpu-32", "n2-highcpu-96"),
  vcpu       = c(56L, 32L, 96L, 56L, 32L, 96L),
  n_par      = c(14L, 8L, 24L, 14L, 8L, 24L),
  hiz_kats   = c(1.00, 1.00, 0.90, 1.00, 1.00, 0.90),  # N2 için muhafazakâr %10 pay
  saat_usd   = c(2.10, 1.20, 3.44, 2.10, 1.20, 3.44)   # isteğe bağlı saatlik tahmini
)

yuk_dk <- numeric(nrow(vms))
atanan <- vector("list", nrow(vms))
for (r in seq_len(nrow(kalan))) {
  tahmini_duvar <- (yuk_dk + kalan$agirlik_dk[r]) / (vms$n_par * vms$hiz_kats)
  sec <- which.min(tahmini_duvar)
  yuk_dk[sec] <- yuk_dk[sec] + kalan$agirlik_dk[r]
  atanan[[sec]] <- c(atanan[[sec]], kalan$stan_id[r])
}

vms[, n_gorev  := sapply(atanan, length)]
vms[, n_30     := sapply(atanan, function(ids) sum(kalan[stan_id %in% ids, I_ulke == 30L]))]
vms[, n_15     := sapply(atanan, function(ids) sum(kalan[stan_id %in% ids, I_ulke == 15L]))]
vms[, tah_dk   := round(yuk_dk / (n_par * hiz_kats), 1)]
vms[, tah_dk_u04 := round(tah_dk * 1.12, 1)] # %12 U-04 adapt_delta=0.99 tekrar payı
vms[, tah_usd  := round((tah_dk_u04 / 60) * saat_usd, 2)]
vms[, stan_ids := sapply(atanan, function(ids) paste(ids, collapse = "_"))]

plan_yol <- file.path(haz_dir, "run3_vm_plani.csv")
fwrite(vms, plan_yol)

cat("\n=== RUN 3 6-VM YÜK DENGELİ PLAN (368 vCPU = 92 STAN PARALEL) ===\n")
print(vms[, .(vm_name, zone, mtype, n_par, n_gorev, n_30, n_15, tah_dk, tah_dk_u04, tah_usd)])
cat(sprintf("\nToplam atanan görev: %d | Tahmini duvar süresi: %.1f–%.1f dk (%.2f–%.2f saat) | Tahmini GCP kredi: $%.2f\n",
            sum(vms$n_gorev), max(vms$tah_dk), max(vms$tah_dk_u04),
            max(vms$tah_dk) / 60, max(vms$tah_dk_u04) / 60, sum(vms$tah_usd)))
cat("Plan kaydedildi:", plan_yol, "\n")
