# cloud/run4_worker.R
# Run 4a+4b ve Bulut Pilot kalıcı çekirdek işçisi (U-10, U-11, U-12).
# Her CPU çekirdeği başına 1 R süreci açılır; C++ süzgeci 1 kez yüklenir ve verilen
# görev listesindeki (stan_id, dal_idx) dalları atomik checkpoint ile sırayla işlenir.
#
# Kullanım:
#   Rscript /app/cloud/run4_worker.R <gorev_csv> <stan_dir> <out_dir> [cr2_yontem] [p_komp] [pilot_50_200]

Sys.setenv(PKG_CXXFLAGS = "-O3 -ffp-contract=off")

suppressMessages({
  library(data.table)
  library(Rcpp)
  library(fixest)
  library(clubSandwich)
  library(did)
})

setDTthreads(1L)
setFixest_nthreads(1L)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 3L) {
  stop("Kullanım: Rscript run4_worker.R <gorev_csv> <stan_dir> <out_dir> [cr2_yontem] [p_komp] [pilot_50_200]")
}

gorev_csv    <- args[1]
stan_dir     <- args[2]
out_dir      <- args[3]
cr2_yontem   <- if (length(args) >= 4L && nzchar(args[4])) args[4] else "woodbury"
p_komp_arg   <- if (length(args) >= 5L && nzchar(args[5])) as.numeric(args[5]) else NULL
pilot_flag   <- if (length(args) >= 6L && nzchar(args[6])) as.integer(args[6]) == 1L else FALSE

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Dosya yollarını bul (konteyner /app veya yerel repo)
bul <- function(adaylar) {
  x <- adaylar[file.exists(adaylar)][1]
  if (is.na(x)) stop("Dosya bulunamadı: ", paste(adaylar, collapse = ", "))
  x
}
cpp_yol   <- bul(c("/app/R/suzgec_yola.cpp", "R/suzgec_yola.cpp"))
uret_yol  <- bul(c("/app/R/benzetim_veri_uret.R", "R/benzetim_veri_uret.R"))
cr2_yol   <- bul(c("/app/R/cr2_yardimci.R", "R/cr2_yardimci.R"))
isci_yol  <- bul(c("/app/cloud/modal_benzetim_isci.R", "cloud/modal_benzetim_isci.R"))
paket_yol <- bul(c("/app/benzetim_parametre_paketi.rds", "output/08_benzetim/hazirlik/benzetim_parametre_paketi.rds"))

cache_dir <- if (dir.exists("/app/cpp_cache")) "/app/cpp_cache" else tempdir()
sourceCpp(cpp_yol, cacheDir = cache_dir)
source(uret_yol)
source(cr2_yol)
source(isci_yol)

paket <- readRDS(paket_yol)
gorevler <- fread(gorev_csv)
stopifnot(all(c("stan_id", "dal_idx") %in% names(gorevler)))
setorder(gorevler, stan_id, dal_idx)

stan_cache_id  <- -1L
stan_cache_obj <- NULL

n_top <- nrow(gorevler)
n_atla <- 0L
n_yap  <- 0L
t_bas  <- Sys.time()

for (i in seq_len(n_top)) {
  sid <- as.integer(gorevler$stan_id[i])
  dal <- as.integer(gorevler$dal_idx[i])
  out_rds <- file.path(out_dir, sprintf("dal_%03d_%02d.rds", sid, dal))
  if (file.exists(out_rds) && file.info(out_rds)$size > 1000) {
    n_atla <- n_atla + 1L
    next
  }

  if (sid != stan_cache_id) {
    s_yol <- file.path(stan_dir, sprintf("stan_%03d.rds", sid))
    if (!file.exists(s_yol)) stop("Eksik Stan dosyası: ", s_yol)
    stan_cache_obj <- readRDS(s_yol)
    stan_cache_id  <- sid
  }

  t0 <- Sys.time()
  son <- dal_calistir(paket, stan_cache_obj, dal_idx = dal, D_ana = 50L, P = 1000L,
                      pilot_50_200 = pilot_flag, cr2_yontem = cr2_yontem, p_komp = p_komp_arg)
  sure_sn <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  son$sure_sn <- sure_sn
  son$r_surum <- R.version.string
  son$derleme_bayrak <- Sys.getenv("PKG_CXXFLAGS")
  son$makine <- Sys.info()[["nodename"]]

  tmp_rds <- paste0(out_rds, ".tmp.", Sys.getpid())
  saveRDS(son, tmp_rds, compress = "xz")
  file.rename(tmp_rds, out_rds)
  n_yap <- n_yap + 1L
  cat(sprintf("[%s] OK %d/%d | stan=%03d dal=%02d | cr2=%s | %.2f sn\n",
              format(Sys.time(), "%H:%M:%S"), n_atla + n_yap, n_top, sid, dal, cr2_yontem, sure_sn))
  flush.console()
}

gecen <- as.numeric(difftime(Sys.time(), t_bas, units = "secs"))
cat(sprintf("ISCI_BITTI | toplam=%d | yapilan=%d | atlanan=%d | duvar=%.1f sn\n",
            n_top, n_yap, n_atla, gecen))
