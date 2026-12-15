# cloud/kaggle_stan_isci.R
# Kaggle Notebooks (4 CPU / 30 GB RAM, 12 saat limit) tek/çoklu-Stan işçisi.
# S-08 + U-04 + U-07 kuralları (cloud/azure_stan_isci.R ve cloud/gcp_stan_isci.R ile BİREBİR aynı
# model, tohum, yakınsama merdiveni ve çekiliş inceltmesi):
#   - Model: stan/temel_model_e1_egitim.stan (O1)
#   - Deneme 1: adapt_delta = 0.95, max_treedepth = 10 (orijinal tohum_egitim)
#   - Deneme 2: adapt_delta = 0.99, max_treedepth = 12 (AYNI sentetik veri — Ö-7A)
#   - Deneme 3..MAX_DENEME: adapt_delta = 0.99, max_treedepth = 12 (yeni sentetik veri — S-08 Kural 4)
#   - Yakınsama: R̂ < 1.01, bulk-ESS > 400, tail-ESS > 400, ıraksama = 0
#   - Veri gizliliği: 0 bayt ham ATLAS/GLASS veya doğrulama verisi (yalnız 11 KB sentetik özet).

run_kaggle_stan_batch <- function(stan_ids,
                                  input_dir = "/kaggle/input/amr-stan-inputs",
                                  out_dir = "/kaggle/working",
                                  cmdstan_ver = "2.40.0") {
  Sys.setenv(
    OMP_NUM_THREADS = "1",
    OPENBLAS_NUM_THREADS = "1",
    MKL_NUM_THREADS = "1",
    R_DATATABLE_NUM_THREADS = "1"
  )
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

  cat(sprintf("=== Kaggle Stan İşçisi Başlıyor | R %s | Hedef IDs: %s ===\n",
              as.character(getRversion()), paste(stan_ids, collapse = ", ")))

  # Gerekli paketler (yoksa kur)
  repos_cran <- c(CRAN = "https://cloud.r-project.org")
  for (pkg in c("data.table", "posterior", "jsonlite", "processx", "R6", "checkmate")) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      install.packages(pkg, repos = repos_cran, quiet = TRUE)
    }
  }
  if (!requireNamespace("cmdstanr", quietly = TRUE)) {
    install.packages("cmdstanr",
                     repos = c("https://stan-dev.r-universe.dev", "https://cloud.r-project.org"),
                     quiet = TRUE)
  }

  suppressMessages({
    library(data.table)
    library(cmdstanr)
    library(posterior)
  })

  # CmdStan 2.40.0 kur (4 çekirdek paralel derleme, ~5-6 dk)
  cs_dir <- file.path("/tmp/cmdstan_root", paste0("cmdstan-", cmdstan_ver))
  if (!dir.exists(cs_dir)) {
    dir.create("/tmp/cmdstan_root", showWarnings = FALSE, recursive = TRUE)
    t_cs <- Sys.time()
    cat(sprintf("CmdStan %s kuruluyor (4 çekirdek)...\n", cmdstan_ver))
    install_cmdstan(dir = "/tmp/cmdstan_root", version = cmdstan_ver, cores = 4L, overwrite = TRUE)
    cat(sprintf("CmdStan %s hazır (%.1f dk)\n",
                cmdstan_ver, as.numeric(difftime(Sys.time(), t_cs, units = "mins"))))
  }
  set_cmdstan_path(cs_dir)

  source(file.path(input_dir, "benzetim_veri_uret.R"))
  gorev <- fread(file.path(input_dir, "stan_gorev_listesi.csv"))
  paket <- readRDS(file.path(input_dir, "benzetim_parametre_paketi.rds"))

  stan_src <- file.path("/tmp", "temel_model_e1_egitim.stan")
  file.copy(file.path(input_dir, "temel_model_e1_egitim.stan"), stan_src, overwrite = TRUE)
  t_comp <- Sys.time()
  mod <- cmdstan_model(stan_src, stanc_options = list("O1"))
  cat(sprintf("Stan modeli derlendi (%.1f sn) | CmdStan %s\n",
              as.numeric(difftime(Sys.time(), t_comp, units = "secs")), cmdstan_version()))

  ust_kayit <- c("m_g", "tau_g", "delta_g", "s_u", "s_v", "sigma_eta", "sigma_eps", "nu")

  for (sid in as.integer(stan_ids)) {
    rds_yol <- file.path(out_dir, sprintf("stan_%03d.rds", sid))
    tes_yol <- file.path(out_dir, sprintf("stan_%03d_teshis.csv", sid))
    if (file.exists(rds_yol)) {
      cat(sprintf("[stan_%03d] Zaten mevcut, atlanıyor.\n", sid))
      next
    }

    row <- gorev[stan_id == sid]
    if (nrow(row) != 1L) stop("stan_id bulunamadı: ", sid)
    max_den <- if (row$I_ulke <= 15L) 5L else 3L

    cat(sprintf("\n--- START stan_%03d (I=%d, %s, max_den=%d) | %s ---\n",
                sid, row$I_ulke, row$asiri_duzey, max_den, format(Sys.time(), "%H:%M:%S")))
    flush.console()

    tes_satirlar <- list()
    secilen_fit <- NULL

    for (den in seq.int(1L, max_den)) {
      ad_val <- if (den == 1L) 0.95 else 0.99
      td_val <- if (den == 1L) 10L  else 12L
      t_eg   <- if (den <= 2L) row$tohum_egitim else row$tohum_egitim + (den - 2L) * 100000L
      t_st   <- row$tohum_stan + (den - 1L) * 100000L
      eg <- uret_egitim_verisi(paket, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, tohum = t_eg)

      tmp_csv <- file.path("/tmp", sprintf("tmp_csv_%03d_d%d", sid, den))
      dir.create(tmp_csv, showWarnings = FALSE, recursive = TRUE)

      t0 <- Sys.time()
      fit <- tryCatch(
        mod$sample(
          data = eg$stan_veri,
          chains = 4L, parallel_chains = 4L,
          iter_warmup = 2000L, iter_sampling = 4000L,
          adapt_delta = ad_val, max_treedepth = td_val, init = 0.2, seed = t_st,
          refresh = 1000L, show_messages = TRUE,
          output_dir = tmp_csv
        ),
        error = function(e) e
      )
      wall <- as.numeric(difftime(Sys.time(), t0, units = "secs"))

      if (inherits(fit, "error")) {
        tes_satirlar[[length(tes_satirlar) + 1L]] <- data.table(
          stan_id = sid, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, m_idx = row$m_idx,
          deneme = den, adapt_delta = ad_val, max_treedepth = td_val,
          tohum_egitim = t_eg, tohum_stan = t_st,
          duvar_sn = round(wall, 1), cekirdek_sn = NA_real_,
          max_rhat = NA_real_, min_bulk = NA_real_, min_tail = NA_real_,
          iraksama = NA_integer_, gecti = FALSE,
          not = paste("HATA:", conditionMessage(fit))
        )
        unlink(tmp_csv, recursive = TRUE)
        next
      }

      cek_sn <- sum(fit$time()$chains$total)
      oz <- as.data.table(fit$summary(NULL, "rhat", "ess_bulk", "ess_tail"))[variable != "lp__"]
      dg <- fit$diagnostic_summary(quiet = TRUE)
      rhat   <- max(oz$rhat, na.rm = TRUE)
      bulk   <- min(oz$ess_bulk, na.rm = TRUE)
      tail_e <- min(oz$ess_tail, na.rm = TRUE)
      irak   <- sum(dg$num_divergent)
      gecti  <- is.finite(rhat) && (rhat < 1.01) && (bulk > 400) && (tail_e > 400) && (irak == 0L)

      tes_satirlar[[length(tes_satirlar) + 1L]] <- data.table(
        stan_id = sid, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, m_idx = row$m_idx,
        deneme = den, adapt_delta = ad_val, max_treedepth = td_val,
        tohum_egitim = t_eg, tohum_stan = t_st,
        duvar_sn = round(wall, 1), cekirdek_sn = round(cek_sn, 1),
        max_rhat = round(rhat, 4), min_bulk = round(bulk, 1), min_tail = round(tail_e, 1),
        iraksama = as.integer(irak), gecti = gecti,
        not = if (gecti) "OK" else "YAKINSAMADI"
      )

      cat(sprintf("[stan_%03d | I=%d %s | d=%d ad=%.2f] duvar=%.0fs R̂=%.4f bulk=%.0f tail=%.0f div=%d -> %s\n",
                  sid, row$I_ulke, row$asiri_duzey, den, ad_val, wall, rhat, bulk, tail_e, irak,
                  if (gecti) "GECTI" else "GECMEDI"))
      flush.console()

      if (gecti) {
        dr_mat <- fit$draws(variables = ust_kayit, format = "draws_matrix")
        set.seed(4100000L + sid)
        idx200 <- sample.int(nrow(dr_mat), 200L, replace = FALSE)
        cek200 <- as.matrix(dr_mat[idx200, , drop = FALSE])
        secilen_fit <- list(
          stan_id = sid, I_ulke = row$I_ulke, asiri_duzey = row$asiri_duzey, m_idx = row$m_idx,
          deneme = den, adapt_delta = ad_val, max_treedepth = td_val,
          tohum_egitim = t_eg, tohum_stan = t_st,
          duvar_sn = wall, cekirdek_sn = cek_sn,
          max_rhat = rhat, min_bulk = bulk, min_tail = tail_e, iraksama = irak,
          cek200 = cek200,
          cmdstan_surum = cmdstan_version(),
          r_surum = as.character(getRversion()),
          ortam = "kaggle_cpu"
        )
        unlink(tmp_csv, recursive = TRUE)
        break
      }
      unlink(tmp_csv, recursive = TRUE)
    }

    tes_dt <- rbindlist(tes_satirlar, fill = TRUE)
    fwrite(tes_dt, tes_yol)
    if (!is.null(secilen_fit)) {
      saveRDS(secilen_fit, rds_yol, compress = "xz")
      cat(sprintf("=== TAMAMLANDI: %s kaydedildi ===\n", basename(rds_yol)))
    } else {
      cat(sprintf("=== UYARI: stan_%03d %d denemede yakınsamadı ===\n", sid, max_den))
    }
    flush.console()
  }

  cat("\n=== KAGGLE BATCH TAMAMLANDI ===\n")
  print(list.files(out_dir, pattern = "^stan_"))
}
