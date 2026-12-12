# scripts/08b_gorev_listesi_olustur.R
# M = 50, 4 eğitim koşulu = 200 bağımsız E1 Stan uyumu için deterministik görev listesi (S-08).
# Run 1 (Pilot): ID 1..10 (15 ülke, yüksek aşırı yayılım) + ID 101 (30 ülke, yüksek aşırı yayılım).
# Run 3 (Ana):   Kalan 189 ID (Run 1 çıktıları tekrar kullanılır, sıfır israf).

suppressMessages(library(data.table))
kok <- normalizePath(".")
stopifnot(file.exists(file.path(kok, "CLAUDE.md")))

haz <- file.path(kok, "output", "08_benzetim", "hazirlik")
dir.create(haz, showWarnings = FALSE, recursive = TRUE)

gorev <- rbind(
  data.table(stan_id =   1:50,  I_ulke = 15L, asiri_duzey = "yuksek", m_idx = 1:50),
  data.table(stan_id =  51:100, I_ulke = 15L, asiri_duzey = "dusuk",  m_idx = 1:50),
  data.table(stan_id = 101:150, I_ulke = 30L, asiri_duzey = "yuksek", m_idx = 1:50),
  data.table(stan_id = 151:200, I_ulke = 30L, asiri_duzey = "dusuk",  m_idx = 1:50)
)
gorev[, tohum_egitim := 3100000L + stan_id * 100L]
gorev[, tohum_stan   := 3200000L + stan_id * 100L]
gorev[, pilot_run1   := stan_id %in% c(1:10, 101L)]

fwrite(gorev, file.path(haz, "stan_gorev_listesi.csv"))
cat(sprintf("Görev listesi yazıldı: %d Stan uyumu (%d pilot Run 1 + %d ana Run 3)\n",
            nrow(gorev), sum(gorev$pilot_run1), sum(!gorev$pilot_run1)))
