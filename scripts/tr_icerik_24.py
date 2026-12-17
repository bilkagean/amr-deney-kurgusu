# -*- coding: utf-8 -*-
"""scripts/24_makale_odakli.py için metinler (EN ve TR). ==...== B bölümü kaynaklı (sarı vurgu).

Sayıların kaynağı: A bölümü sayıları özgün makaleden (03_makale; Ç-23 ile yeniden hesaplandı, output/22_c23).
B bölümü: Ek-1 kuralları output/14b_ek1/Ç15_ek1_k_testleri.csv; H_A output/11_bozulma; H1 output/12_h1/02_kontrastlar.csv;
H2 output/13_h2/01_h2_varyantlar.csv; ikincil aile output/17c_ikincil_bh; H3 output/14_h3/01_toplu_test.csv;
Holm ailesi output/17_evren/01_holm_ailesi.csv; post hoc output/19_posthoc_kalibrasyon, output/21_s22_r_yeniden_uretim.
"""

EN = {}
EN["denetim"] = {0: "Year-to-year", 3: "Background:", 10: "What did you", 13: "Introduction", 62: "Conclusion",
                 63: "National resis", 67: "Data availab", 70: "Table 1.", 78: "Figures", 84: "The supplement"}
EN["baslik"] = ("Year-to-year variability of national antimicrobial resistance percentages beyond sampling error"
                "==, with a pre-registered replication in held-out countries==, Europe, 2000 to 2025")
EN["oz_arka"] = ("**Background:** National resistance percentages are read with binomial confidence intervals and "
                 "five-year trend tests that treat isolates as independent.")
EN["oz_amac"] = ("**Aim:** To measure year-to-year variability beyond sampling error ==and to test, in countries held out "
                 "from the analysis, whether the COVID-19 pandemic or a 2020 change in laboratory standards altered it==.")
EN["oz_yontem"] = ("**Methods:** We analysed changes of the percentage resistant over 1–6 years in 25 organism–antimicrobial "
                   "groups from 30 countries reporting to EARS-Net, 2000–2025, with hypotheses time-stamped and constants "
                   "frozen on data up to 2017. ==In a second part, 31 countries were split 15/15, and an analyst blind to the "
                   "held-out half applied eight locked rules and five pre-registered tests with a frozen state-space model.==")
EN["oz_bulgu"] = ("**Results:** Binomial 95% intervals covered 65.5% of 14,320 changes after 2017; intervals with one "
                  "variance constant per organism covered 94.9%, but 90.5% at high resistance. ==In held-out countries, "
                  "five of eight rules were met and the frozen model held through the pandemic (coverage 97.6%; no "
                  "break). No pandemic effect and no divergence between countries were shown; the effect of the change "
                  "in standards could not be separated from the pandemic. In a secondary analysis, resistance rose more "
                  "with pandemic burden in hospital-associated bacteria.==")
EN["oz_sonuc"] = ("**Conclusion:** National resistance percentages vary between years several times more than sampling "
                  "predicts==, also in held-out countries and through the pandemic==. Intervals for change should allow "
                  "for this==, and crisis and reporting conditions should be recorded with the data==.")
EN["hsm1"] = ("**What did you want to address in this study and why?** Surveillance reports give each country’s yearly "
              "percentage of resistant bacteria with a confidence interval, and test the last five years for a trend. "
              "Both assume that sampling of isolates is the only reason the percentage moves. We measured how far this "
              "holds==, and checked it in countries kept aside, through the pandemic==.")
EN["hsm2"] = ("**What have we learnt from this study?** Percentages moved between years several times more than "
              "sampling predicts. Margins that allow for this contained 95% of later changes, but were too narrow where "
              "resistance was high. ==In countries kept aside, a model fixed on earlier years held through the pandemic. "
              "A pandemic effect was not confirmed, and the 2020 change in laboratory standards could not be told apart "
              "from it.==")
EN["hsm3"] = ("**What are the implications of your findings for public health?** A change between years is less "
              "certain than a single year’s interval suggests. Margins for change can be estimated from surveillance "
              "data and should be checked regularly. ==When standards change during a crisis, reporting under old and "
              "new standards for a transition period would keep both effects measurable.==")

EN["govde"] = [
    ("h2", "Introduction"),
    ("p", "National percentages of resistant isolates are the headline indicators of antimicrobial resistance "
          "surveillance. They feed burden estimates [1–3], regional reports and targets, and are usually read in two "
          "ways: a confidence interval around each annual percentage, and a test for trend over the last five years. "
          "The European Antimicrobial Resistance Surveillance Network (EARS-Net) uses a chi-square test for trend at "
          "the 5% level [4]. A confidence interval describes the precision of one year. Comparing years needs the "
          "uncertainty of the change, which is larger if the percentage also moves for other reasons."),
    ("p", "Both tools treat isolates as independent. This is optimistic for clustered data, and corrections exist "
          "[5,6]. Surveillance counts often show overdispersion and autocorrelation [7], and extra-binomial variation "
          "has been modelled between centres, sampling sites and countries [8–11] and between years in food animals "
          "[12]. Studies of resistance in humans have focused on the shape of trajectories and on forecasting [13–18]; "
          "we found no description of the variability itself (Supplementary Text S1)."),
    ("p", "==Two events after 2017 make the question pressing. In 2020 the COVID-19 pandemic changed hospital care, "
          "and breakpoints for several antimicrobial classes were revised [20,21]. If either changed how national "
          "percentages vary, intervals fixed on earlier years would fail.=="),
    ("p", "We aimed to measure the year-to-year variability of national resistance percentages beyond sampling error, "
          "to test the findings on years not analysed when the hypotheses were fixed, ==and to test in countries held "
          "out from the analysis whether the pandemic, the change in standards or divergence between countries altered "
          "this variability.=="),
    ("h2", "Methods"),
    ("h3", "Study design and data"),
    ("p", "This is a retrospective analysis of aggregated, publicly available surveillance data. EARS-Net data on "
          "invasive isolates by country, organism–antimicrobial group and year (isolates tested and resistant) were "
          "exported from the Surveillance Atlas of Infectious Diseases of the European Centre for Disease Prevention "
          "and Control (ECDC) on 1 December 2026 [19]. The analysis set covered 25 groups of eight organisms in 30 "
          "countries, 2000–2025; 29 countries had data up to 2017. ==Pandemic burden was measured as the annual mean "
          "of Eurostat monthly excess mortality, with ECDC intensive-care data in a sensitivity analysis (Supplementary "
          "Methods S8).== Datasets used for comparison in the first stage are described in the Supplement; sources "
          "and checksums are in Supplementary Table S1."),
    ("p", "A series is one organism–antimicrobial group in one country. The change between years t and t + h is "
          "d = p₁ − p₀, where p₀ and p₁ are the proportions resistant among n₀ and n₁ isolates tested. We kept changes "
          "with at least 30 isolates in both years and p₀ from 5% to below 70%, and used lags of one to three years "
          "for estimation and of one to six years for calibration."),
    ("h3", "Measures"),
    ("p", "Binomial sampling gives a variance s = p₀q₀/n₀ + p₁q₁/n₁, with q = 1 − p. We summarised the extra "
          "variability with one constant N in Var(d) = s + p₀q₀ · h/N: the excess grows with elapsed time and with "
          "p₀q₀, and a small N means large variability. N was estimated overall and for each organism, and an "
          "interval for a change is ±z √Var(d). A prospective form replaces s by 2p₀q₀/n₀, which uses start-year "
          "information only."),
    ("p", "To check this form we estimated the exponent β in Var(d) = s + c · h · (p₀q₀)^β, with a constant c for "
          "each organism; β = 1 is the simple model and β = 2 a constant variance on the logit scale. Because p₀ "
          "ranged from 5% to 70%, β is estimated over a narrow range. Intervals were judged by their coverage and by "
          "the standard deviation (SD) of standardised changes, d/√Var(d), which is 1 when intervals are calibrated. "
          "Co-movement between groups, persistence of changes and a component model are described in the Supplement."),
    ("p", "We applied the EARS-Net chi-square test for trend [4] to 2013–2017 and compared the direction of "
          "significant trends with the change from 2017 to later years. One-year-ahead predictions by the last value, "
          "a five-year linear trend and a local-level predictor were compared by mean absolute error."),
    ("h3", "Pre-specification: two parts"),
    ("p", "**Part A.** The analysis had two stages. In the first, EARS-Net values for 2000–2017 and 2023 from "
          "third-party copies of the Atlas data had been seen. Each block of analyses had a protocol with hypotheses, "
          "numerical thresholds and falsification criteria, hashed with SHA-256 and time-stamped before results were "
          "computed. Calibration with whole-period constants was not supported in this stage, and constants from "
          "2011–2017 were then chosen in an exploratory analysis. In the second stage, before the official export was "
          "obtained, three protocols fixed 18 hypotheses for the years it would add (2018–2022, 2024 and 2025), with "
          "constants frozen at values estimated up to 2017 (Table 1). Values for 2017 and 2023 had been seen, so "
          "changes with both ends in newly added years are reported separately. Four further protocols were written "
          "with knowledge of the results and are not blind; one is examined in a separate manuscript. In total, 15 "
          "protocols with 72 hypotheses or decision rules were time-stamped (Supplementary Table S2)."),
    ("p", "==**Part B: replication in held-out countries.** Because the part A hypotheses were written with knowledge "
          "of the pooled results, we added a replication under locked rules (Figure 1). The 31 countries with data in "
          "the training years (the 30 above plus Cyprus, without Liechtenstein, which reported only from 2022) were "
          "split 15/15 with a fixed seed; the United Kingdom, without data after 2019, was placed in the discovery "
          "half. Eight replication rules with thresholds were fixed in advance (Supplementary Table S10) and applied "
          "once to the held-out half with constants from the discovery half. Four hypotheses were pre-registered and "
          "tested in the same countries with a state-space model fitted to the discovery half in 2005–2014 and then "
          "frozen: that the model deteriorates after 2017 (precondition H_A); that the 2020 change in standards (H1) "
          "or the burden of the pandemic (H2) increased variability or shifted resistance; and that countries diverge "
          "from the common trajectory (H3). The analyst of part B saw no resistance values of the held-out countries, "
          "or of any country after 2016, until the analysis code had been locked (Supplementary Methods S8; "
          "Supplementary Table S11). H1 was reclassified as exploratory before unblinding, because in simulation its "
          "test rejected a true null hypothesis in 20–56% of datasets when the change coincided with the pandemic.=="),
    ("h3", "Statistical analysis"),
    ("p", "Confidence intervals (CI) are percentile intervals from bootstrap resampling of countries, with 200 to "
          "2,000 replicates fixed in each protocol. First-stage analyses were recomputed on the official export, in "
          "which 10,333 of 11,304 records for 2000–2017 had the same counts. Part A was analysed in Python 3.13.18. "
          "==Part B was analysed in R 4.5.1 with CmdStan 2.40.0, with cluster-robust standard errors (CR2 correction, "
          "Satterthwaite degrees of freedom) and Holm adjustment of the five primary tests.== The report follows the "
          "RECORD statement [22] (Supplementary Table S3)."),
    ("h3", "Use of generative artificial intelligence"),
    ("p", "Generative artificial intelligence (Claude; Anthropic; mainly the Claude Fable 5.2 model, with Claude Opus "
          "5.5 for part of the work) was used to search the literature, draft protocols and analysis code, and run "
          "the computations. The models were used without additional training; the developer describes their "
          "training data only in general terms. Tasks were given in natural language within written study and "
          "writing rules prepared by the authors. Some steps ran between the authors’ reviews, and every report was "
          "approved before the next stage. All numerical results are produced from the public data by the code "
          "provided as supplementary material, and key results were recomputed with separately written code, also "
          "produced with the tool. All authors checked and supervised the work and are responsible for its content. "
          "==Part B used the same approach, with Claude (Anthropic) and Gemini (Google), under the direction of the "
          "part-B analyst.=="),
    ("h2", "Results"),
    ("h3", "Variability beyond sampling"),
    ("p", "Up to 2017, 13,347 changes in 538 series from 29 countries gave N = 107 (95% CI: 92–126), similar at lags "
          "of one to five years, so the excess variance grew roughly in proportion to elapsed time. N differed "
          "between organisms, from 39 for *Enterococcus faecium* to 305 for *Streptococcus pneumoniae*."),
    ("p", "After 2017, binomial 95% intervals covered only 65.5% of 14,320 changes (Table 2). Intervals with one "
          "constant per organism, frozen beforehand, covered 94.9% (95% CI: 93.0–96.4), with an SD of standardised "
          "changes of 0.99, and 94.8% when both years were newly added. Coverage fell with the level of resistance, "
          "from 98.6% at 5–10% to 90.5% at 50–70%. ==The held-out countries showed the same picture: binomial "
          "intervals covered 65.6% (95% CI: 59.2–72.6), and coverage was 3.3 percentage points (1.3–5.3) higher at "
          "low than at high resistance.=="),
    ("h3", "A change in the form of the variance after 2017"),
    ("p", "β was 0.95 (95% CI: 0.56–1.28) for changes up to 2017 and 2.10 (1.68–2.44) for changes starting in 2017 "
          "or later, so the hypothesis that β would stay compatible with 1 was not supported. Series with low "
          "resistance had become less variable and series with high resistance more variable. β after 2017 was "
          "similar without 2020 and 2021 (1.89), within 2017–2019 (1.78) and within 2022–2025 (1.86). ==In held-out "
          "countries β also rose, from 1.12 to 1.90 (difference 0.77; 95% CI: 0.05–1.59) (Figure 4).=="),
    ("h3", "==The frozen model through the pandemic=="),
    ("p", "==Five of the eight locked rules were met in the held-out countries (Supplementary Table S10). The "
          "state-space model, frozen on 2005–2014, did not deteriorate after 2017: the pre-registered break test was "
          "not significant at 2019 or 2020 (Holm-adjusted p = 0.10 and 0.49), its 95% intervals covered 97.6% of "
          "values from 2019, and the cumulative squared error stayed below its expectation in every year (Figure 2). "
          "Its intervals were, if anything, too wide: they covered 98.7% against a target of 93–97%, one of the three "
          "rules not met. The other two were a slightly low SD with constants from the discovery countries (0.82; "
          "target 0.85–1.20) and a non-significant extra error in the middle band of resistance (one-sided "
          "p = 0.076). In a post hoc analysis, constants from the held-out countries’ own years 2011–2016 gave an SD "
          "of 0.99 and 95.3% coverage, and across 200 random 15/15 splits the pre-specified split was among the "
          "lowest 4% (Supplementary Text S4).=="),
    ("h3", "==Pandemic, change in standards and divergence between countries=="),
    ("p", "==None of the five primary tests was significant after Holm adjustment (Table 1; Figure 3). Variability "
          "did not rise with national excess mortality: per 10 percentage points, the squared standardised error "
          "changed by −0.15 (95% CI: −0.35 to 0.04) and the odds of resistance by a factor of 1.05 (0.97–1.15). In a "
          "secondary analysis, resistance rose more with excess mortality in hospital-associated than in other "
          "bacteria (odds ratio 1.06 per 10 percentage points; 95% CI: 1.02–1.09; q = 0.016), with similar results "
          "under two other classifications. After the 2020 change in standards the squared error did not increase "
          "(−0.03; 95% CI: −0.26 to 0.20), and the logit of resistance shifted in the direction opposite to that "
          "hypothesised (−0.14; −0.22 to −0.06). The same shift appeared when the pandemic was modelled through "
          "excess mortality, and one of eight placebo controls also shifted, so it cannot be attributed to the change "
          "in standards. Countries were not shown to diverge from the common trajectory (Monte Carlo p = 0.65, "
          "calibrated on 1,600 datasets simulated without divergence).=="),
    ("h3", "Shared changes and trend tests"),
    ("p", "Changes were shared within species but hardly between species: after 2017 the mean correlation of "
          "three-year changes was 0.63 (95% CI: 0.51–0.69) between antimicrobial classes of the same species and "
          "0.11 (0.04–0.17) between species==, and 0.52 and 0.03 in held-out countries==. Observed one-year changes "
          "partly reverted (correlation of successive changes −0.26; Supplementary Table S5)."),
    ("p", "In 2013–2017, 37% of 612 series had a significant trend; with the observed variability and no "
          "systematic direction, 49% would have. Of 214 series with a significant trend, 56.4% (95% CI: 49.5–62.9) "
          "changed in the same direction from 2017 to 2022, against 51.2% expected if the directions were "
          "unrelated==; in held-out countries the figures were 58.2% and 50.7%==. An extrapolated five-year trend "
          "predicted the next year worse than the last value (error ratio 1.16; 95% CI: 1.10–1.23). Of the 18 part A "
          "hypotheses, those on β (two) and on the advantage of the local-level predictor were not supported "
          "(Table 1)."),
    ("h2", "Discussion"),
    ("p", "National resistance percentages in EARS-Net changed between years several times more than sampling error "
          "predicts. Intervals with one constant per organism, fixed on data up to 2017, covered 95% of later "
          "changes, but were too wide at low and too narrow at high resistance. ==In countries held out from the "
          "analysis these findings largely replicated, and a model frozen before 2015 kept its calibration through "
          "the pandemic. Neither the pandemic nor the 2020 change in standards was shown to have changed how "
          "percentages vary, and no country was shown to drift from the common trend.=="),
    ("p", "A variance proportional to p(1 − p) is what one expects when a national percentage is carried by a finite "
          "number of independent units, whether isolates, hospitals or lineages: it is the form of binomial sampling, "
          "of a design effect and of genetic drift [5,23]. It held up to 2017. After 2017 the variance rose more "
          "steeply with resistance, partly because many highly resistant series fell: removing the mean change over "
          "countries reduced the difference in β from 1.14 to 0.86. ==The rise was smaller, but present, in held-out "
          "countries.== Breakpoint revisions [20,21] may have contributed, but β was also high within 2017–2019 and "
          "2022–2025. The p(1 − p) form describes a period rather than a fixed property of surveillance."),
    ("p", "==The pandemic left no detectable mark on how much national percentages vary, but secondary analyses "
          "point to hospital-associated bacteria, in line with the rise of bloodstream infections with "
          "carbapenem-resistant *Acinetobacter* species in 2020–2021 [24]. This is consistent with, but does not "
          "establish, a pandemic effect: the secondary family was defined after unblinding, the replication in GLASS "
          "was inconclusive and changes in reporting were not excluded. The 2020 breakpoint revision coincided with "
          "the pandemic, and simulation before unblinding showed that a test of such a change then rejects a true "
          "null hypothesis in 20–56% of datasets instead of 5%. The two effects cannot be separated afterwards. "
          "Parallel reporting under old and new breakpoints for a transition period, storage of the underlying "
          "measurements or a staggered introduction across countries would make them measurable. More generally, "
          "surveillance data could measure crisis effects directly if they carried, by country and period, the dates "
          "and severity of a crisis and changes in the reporting process itself: testing volume, number of reporting "
          "laboratories and the dates on which new breakpoints took effect.=="),
    ("p", "==That no country was shown to diverge does not make countries alike;== excess variability differed "
          "several-fold between countries, so pooled constants give conservative intervals in some and narrow ones "
          "in others. Nor is the excess necessarily error. A persistent change may be a real change in resistance or "
          "a lasting change in which laboratories and hospitals report, and aggregated data cannot tell these apart. "
          "Correlated changes in several classes of one species can arise from shared sampling, case mix or "
          "multiresistant strains [25,26], and are not independent pieces of evidence."),
    ("p", "Three practical points follow. Binomial intervals understate the uncertainty of change; adding "
          "p(1 − p) · h/N with constants re-estimated on recent years and checked by level of resistance gives "
          "calibrated intervals. Significant five-year trends are common without any systematic direction and "
          "predict later change only slightly better than chance. Showing the number of isolates tested, and its "
          "change, next to each percentage helps readers judge a change, because small series varied more."),
    ("p", "Hypotheses and falsification criteria were fixed in advance and are reported in full, including those "
          "that failed==, and the key findings were tested in held-out countries by an analyst blind to them==. The "
          "data are aggregated, so interpretation is indirect. The later years were not new in every respect, EARS-Net "
          "data after 2017 had been used in other work by the author (details omitted for anonymised review), and the "
          "part A protocols were time-stamped but not publicly registered. β was estimated over a narrow range of "
          "p(1 − p), and 2017 is an analysis boundary, so the timing of the change cannot be located. With 29–31 "
          "countries, bootstrap intervals may be too narrow, and the frozen part A constants came from a third-party "
          "copy of the data. ==The part B replication rules were written with knowledge of the pooled results, and "
          "its pre-registered multiverse analysis (179 specifications) was not performed; robustness rests on the "
          "pre-specified sensitivity analyses.=="),
    ("h2", "Conclusion"),
    ("p", "National resistance percentages in EARS-Net vary between years several times more than sampling error "
          "predicts==, in held-out countries as in the whole set, and this held through the COVID-19 pandemic==. "
          "Intervals for change should allow for this variability, with constants re-estimated and checked by level "
          "of resistance, and the number of isolates tested should be shown next to every percentage. ==When "
          "standards change during a crisis, the two effects cannot be separated afterwards; recording crisis and "
          "reporting conditions with the data would make such effects measured rather than reconstructed.=="),
]

EN["veri_erisimi"] = ("Data availability: All data are publicly available from the sources listed in Supplementary "
                      "Table S1. The analysis code, the result files and a list of the SHA-256 hashes and time stamps "
                      "of the protocols and locked scripts are provided as supplementary material; the protocol files "
                      "are available from the corresponding author on request. ==For part B, the pre-registration, the "
                      "deviation log, the locked code with its SHA-256 list and all result files are available from the "
                      "corresponding author on request.==")
EN["tablo1_baslik"] = ("Table 1. Pre-specified hypotheses and outcomes in all countries (part A, n = 18 hypotheses, "
                       "fixed before the official export was obtained) ==and in 15 held-out countries (part B, n = 5 "
                       "tests and 8 replication rules)==, EARS-Net, Europe, 2017–2025")
EN["tablo1_B_ust"] = ["Part B: 15 held-out countries, analyst blind", "", "", "", ""]
EN["tablo1_B"] = [
    ["Replication rules, constants from the discovery half", "Thresholds in Supplementary Table S10",
     "None in held-out countries", "5 of 8 met", "partly supported"],
    ["H_A: frozen state-space model deteriorates after 2019 or 2020 (precondition)",
     "Break test significant (Holm) and coverage < 93%", "None", "Holm p = 0.10 and 0.49; coverage 97.6%",
     "deterioration not shown"],
    ["H1: 2020 change in standards raises z² and shifts the logit (exploratory)", "Holm-adjusted p < 0.05", "None",
     "z²: −0.03 (−0.26 to 0.20); logit: −0.14 (−0.22 to −0.06)", "not supported"],
    ["H2: z² and logit rise with excess mortality, per 10 percentage points", "Holm-adjusted p < 0.05", "None",
     "z²: −0.15 (−0.35 to 0.04); odds ratio 1.05 (0.97–1.15)", "not supported"],
    ["H3: countries diverge from the common trajectory", "Monte Carlo p < 0.05 (Holm) and practical importance",
     "None", "Monte Carlo p = 0.65", "divergence not shown"],
]
EN["tablo1_not"] = ("==Part B: z², squared standardised error of the frozen state-space model; logit, logit of the "
                    "proportion resistant. Holm adjustment over the five primary tests (H1 and H2, two responses each, "
                    "and H3); H_A is a precondition outside this family. Details in Supplementary Tables S10–S11.==")
EN["sekil_alt"] = [
    "==Figure 1. Study design and main findings: discovery in all countries (part A) and replication in held-out "
    "countries (part B), EARS-Net, Europe, 2000–2025==",
    "==Figure 2. Calibration of the frozen state-space model in 15 held-out countries, by year, EARS-Net, Europe, "
    "2006–2025 (n = 318–388 series per year). (A) Mean squared standardised error (1 if calibrated); (B) coverage of "
    "95% intervals; (C) cumulative sum of (z² − 1) from 2015, with its 95% band. Shading: test years 2017–2025.==",
    "==Figure 3. Pre-registered tests of the 2020 change in standards (A), pandemic burden (B) and divergence between "
    "countries (C), 15 held-out countries, EARS-Net, Europe, 2017–2025. (A) Event-study contrasts with 95% CI; (B) "
    "effects per 10 percentage points of excess mortality in primary, sensitivity and secondary (orange) analyses; "
    "(C) distributions in 1,600 datasets simulated without divergence (8 conditions × 200), red line: observed.==",
    "==Figure 4. Exponent β of p(1 − p) for changes up to 2017 and from 2017, in all 30 countries (part A) and in the "
    "discovery and held-out halves (part B), EARS-Net, Europe, 2000–2025. Dotted lines: β = 1 (variance "
    "proportional to p(1 − p)) and β = 2 (constant variance on the logit scale).==",
]
EN["ek_liste"] = ("The supplement contains supplementary methods (S1 to S7); Supplementary Tables S1 (data sources and "
                  "checksums), S2 (all pre-specified hypotheses and decision rules with outcomes), S3 (RECORD items), "
                  "S4 (form and size of the variance in the first stage, with the external datasets), S5 (transient "
                  "error and persistent change), S6 (coverage by organism and lag), S7 (exponent by period and model), "
                  "S8 (practical consequences by organism) and S9 (direction of later change after a trend in "
                  "2013–2017, by target year); Supplementary Text S1 (literature search), S2 (sensitivity analyses of "
                  "the first stage) and S3 (exponent by start year, exploratory); and Supplementary Figures S1 "
                  "(calibration from 2017 to 2023), S2 (co-movement in the datasets of the first stage), S3 (simulated "
                  "trend tests) and S4 (variability by period)==, S5 (intervals in three example series), S6 (N and "
                  "coverage by level of resistance), S7 (co-movement after 2017) and S8 (direction of change after a "
                  "significant trend). For part B: Supplementary Methods S8 (design, model and tests); Supplementary "
                  "Tables S10 (replication rules in held-out countries), S11 (pre-registered hypotheses), S12 "
                  "(secondary family), S13 (simulation: type I error and power) and S14 (deviations from the "
                  "pre-registration); and Supplementary Text S4 (post hoc analyses after unblinding) and S5 "
                  "(independent recomputation of part A)==.")
EN["ek_sekil_onek"] = "Supplementary Figure S"
EN["ek_sekiller"] = [
    "==Supplementary Figure S5.== Percentage resistant in three series selected by a rule fixed in advance, with 95% "
    "intervals for the change from 2017, EARS-Net, Europe, 2013–2025 (n = 3 series). Series at the lower quartile, "
    "median and upper quartile of the departure of the 2018–2023 values from the 2017 value, scaled by the binomial "
    "error, among 388 eligible series. Points: annual percentage resistant with 95% confidence intervals; shading: "
    "95% intervals for 2018–2023 built from the 2017 value with binomial variance (dark) and with one constant per "
    "organism (light). (fig8_examples)",
    "==Supplementary Figure S6.== Constant N (A) and coverage of nominal 95% intervals for change (B) by band of the "
    "percentage resistant at the start, EARS-Net, Europe, 2000–2025 (n = 13,347 and 9,111 changes over one to three "
    "years up to 2017 and starting in 2017 or later (A); 8,600 changes within 2011–2017 and 14,320 starting in 2017 "
    "or later (B)). Under the p(1 − p) form N is the same in every band. (B) Intervals with one constant per "
    "organism within 2011–2017, where the constants were estimated, and after 2017, and intervals of exponent 2 "
    "after 2017 (not blind); bars are 95% confidence intervals; the horizontal line marks 95%. (fig7_form)",
    "==Supplementary Figure S7.== Mean correlation of standardised three-year changes between groups of the same "
    "species (different antimicrobial classes) and of different species, EARS-Net, Europe, 2000–2025 (n = 19 and 94 "
    "pairs of groups for changes within 2000–2017; 15 and 73 for changes starting in 2017 or later). Bars are 95% "
    "confidence intervals. (fig5b_comovement_eu)",
    "==Supplementary Figure S8.== Share of series with a significant trend in 2013–2017 in which the change from 2017 "
    "to the target year had the direction of the trend, EARS-Net, Europe, 2018–2025 (n = 202–226 series with a "
    "significant trend per target year). Non-significant trends and the share expected if the two directions were "
    "unrelated are shown for comparison; bars are 95% confidence intervals. (fig9_direction)",
]

# ------------------------------------------------------------------------------------------------ TÜRKÇE
TR = {}
TR["denetim"] = {0: "Ulusal antimik", 3: "Arka plan:", 10: "Bu çalışmada", 13: "Giriş", 62: "Sonuç",
                 63: "EARS-Net", 67: "Veri erişimi", 70: "Tablo 1.", 78: "Şekiller", 84: "Ek dosya"}
TR["baslik"] = ("Ulusal antimikrobiyal direnç yüzdelerinin örnekleme hatasını aşan yıldan yıla değişkenliği"
                "==, analiz dışı bırakılan ülkelerde ön kayıtlı tekrarla==, Avrupa, 2000–2025")
TR["oz_arka"] = ("**Arka plan:** Ulusal direnç yüzdeleri binom güven aralıkları ve izolatları bağımsız sayan beş "
                 "yıllık eğilim sınamalarıyla okunur.")
TR["oz_amac"] = ("**Amaç:** Örnekleme hatasını aşan yıldan yıla değişkenliği ölçmek ==ve analiz dışı bırakılan "
                 "ülkelerde COVID-19 pandemisinin ya da 2020’deki laboratuvar standardı değişikliğinin bu "
                 "değişkenliği etkileyip etkilemediğini sınamak==.")
TR["oz_yontem"] = ("**Yöntem:** EARS-Net’e veri bildiren 30 ülkenin 25 tür–antimikrobiyal grubunda, 2000–2025 "
                   "döneminde direnç yüzdesinin bir–altı yıllık değişimlerini analiz ettik; hipotezler zaman "
                   "damgasıyla kaydedildi, sabitler 2017’ye kadarki veriyle donduruldu. ==İkinci bölümde 31 ülke 15/15 "
                   "bölündü; ayrılmış yarıya kör bir analist, dondurulmuş bir durum-uzay modeliyle sekiz kilitli kural "
                   "ve beş ön kayıtlı sınama uyguladı.==")
TR["oz_bulgu"] = ("**Bulgular:** 2017 sonrasındaki 14.320 değişimin %65,5 kadarını binom %95 aralıkları kapsadı; tür "
                  "başına bir varyans sabitli aralıklar %94,9 kapsadı, ancak yüksek dirençte %90,5. ==Ayrılmış "
                  "ülkelerde sekiz kuraldan beşi sağlandı ve dondurulan model pandemi boyunca tuttu (kapsama %97,6; "
                  "kırılma yok). Pandemi etkisi de ülkeler arası ayrışma da gösterilemedi; standart değişikliğinin "
                  "etkisi pandemiden ayrılamadı. İkincil bir analizde direnç, hastane kaynaklı bakterilerde pandemi "
                  "yüküyle daha çok arttı.==")
TR["oz_sonuc"] = ("**Sonuç:** Ulusal direnç yüzdeleri yıllar arasında örneklemenin öngördüğünün birkaç katı kadar "
                  "oynar==; bu, ayrılmış ülkelerde ve pandemi boyunca da geçerliydi==. Değişim aralıkları bunu hesaba "
                  "katmalı==; kriz ve raporlama koşulları veriyle birlikte kaydedilmelidir==.")
TR["hsm1"] = ("**Bu çalışmada neyi ele almak istediniz ve neden?** Sürveyans raporları her ülkenin yıllık dirençli "
              "bakteri yüzdesini bir güven aralığıyla verir ve son beş yılda eğilim olup olmadığını sınar. İkisi de "
              "yüzdenin oynamasının tek nedeninin izolat örneklemesi olduğunu varsayar. Bunun ne ölçüde tuttuğunu "
              "ölçtük==; sonucu, analiz dışında tutulan ülkelerde, pandemi dönemi boyunca sınadık==.")
TR["hsm2"] = ("**Bu çalışmadan ne öğrendik?** Yüzdeler yıllar arasında örneklemenin öngördüğünün birkaç katı kadar "
              "oynadı. Bunu hesaba katan paylar sonraki değişimlerin %95’ini kapsadı, ancak direncin yüksek olduğu "
              "yerlerde dar kaldı. ==Analiz dışında tutulan ülkelerde, önceki yıllarla sabitlenen bir model pandemi "
              "boyunca geçerliliğini korudu. Pandemi etkisi doğrulanmadı ve 2020’deki laboratuvar standardı "
              "değişikliğinin etkisi pandeminkinden ayrılamadı.==")
TR["hsm3"] = ("**Bulgularınızın halk sağlığı açısından anlamı nedir?** İki yıl arasındaki bir değişim, tek bir yılın "
              "güven aralığının düşündürdüğünden daha belirsizdir. Değişim payları sürveyans verisinden kestirilebilir "
              "ve düzenli olarak denetlenmelidir. ==Standartlar bir kriz sırasında değişirse, bir geçiş döneminde eski "
              "ve yeni standartlarla birlikte raporlama iki etkiyi de ölçülebilir kılar.==")

TR["govde"] = [
    ("h2", "Giriş"),
    ("p", "Ulusal dirençli izolat yüzdeleri antimikrobiyal direnç sürveyansının başlıca göstergeleridir. Yük "
          "tahminlerini [1–3], bölgesel raporları ve hedefleri beslerler ve genellikle iki biçimde okunurlar: her "
          "yıllık yüzdenin çevresine bir güven aralığı konur ve son beş yıla bir eğilim sınaması uygulanır. Avrupa "
          "Antimikrobiyal Direnç Sürveyans Ağı (EARS-Net) %5 düzeyinde ki-kare eğilim sınaması kullanır [4]. Güven "
          "aralığı tek bir yılın kesinliğini anlatır. Yılları karşılaştırmak değişimin belirsizliğini gerektirir; "
          "yüzde başka nedenlerle de oynuyorsa bu belirsizlik daha büyüktür."),
    ("p", "İki araç da izolatları bağımsız sayar. Bu, kümelenmiş veri için iyimser bir varsayımdır ve düzeltmeler "
          "vardır [5,6]. Sürveyans sayımları çoğu kez aşırı yayılım ve otokorelasyon gösterir [7]; binom ötesi "
          "değişkenlik merkezler, örnekleme noktaları ve ülkeler arasında [8–11], gıda hayvanlarında da yıllar "
          "arasında [12] modellenmiştir. İnsanlarda direnç çalışmaları gidişatın biçimine ve öngörüye yoğunlaşmıştır "
          "[13–18]; değişkenliğin kendisini betimleyen bir çalışma bulamadık (Ek Metin S1)."),
    ("p", "==2017 sonrasındaki iki olay soruyu acil kılıyor. 2020’de COVID-19 pandemisi hastane bakımını değiştirdi ve "
          "birkaç antimikrobiyal sınıfının klinik sınır değerleri revize edildi [20,21]. Bunlardan biri ulusal "
          "yüzdelerin oynamasını değiştirdiyse, önceki yıllarla sabitlenen aralıklar tutmazdı.=="),
    ("p", "Amacımız, ulusal direnç yüzdelerinin örnekleme hatasını aşan yıldan yıla değişkenliğini ölçmek, bulguları "
          "hipotezler sabitlenirken analiz edilmemiş yıllarda sınamak ==ve analiz dışı bırakılan ülkelerde pandeminin, "
          "standart değişikliğinin ya da ülkeler arası ayrışmanın bu değişkenliği değiştirip değiştirmediğini "
          "sınamaktı.=="),
    ("h2", "Yöntem"),
    ("h3", "Çalışma tasarımı ve veri"),
    ("p", "Bu çalışma, kamuya açık, toplulaştırılmış sürveyans verisinin geriye dönük analizidir. İnvaziv izolatlara "
          "ilişkin EARS-Net verisi ülke, tür–antimikrobiyal grubu ve yıl bazında (test edilen ve dirençli izolat "
          "sayıları) Avrupa Hastalık Önleme ve Kontrol Merkezi’nin (ECDC) Bulaşıcı Hastalıklar Sürveyans Atlası’ndan "
          "1 Aralık 2026’da dışa aktarıldı [19]. Analiz kümesi sekiz türün 25 grubunu ve 30 ülkeyi, 2000–2025 "
          "dönemini kapsadı; 29 ülkenin 2017’ye kadar verisi vardı. ==Pandemi yükü Eurostat’ın aylık aşırı ölüm "
          "yüzdesinin yıllık ortalamasıyla ölçüldü; duyarlılık analizinde ECDC yoğun bakım verisi kullanıldı (Ek "
          "Yöntem S8).== İlk aşamada karşılaştırma için kullanılan veriler ek dosyada anlatılır; kaynaklar ve "
          "sağlama değerleri Ek Tablo S1’dedir."),
    ("p", "Seri, bir ülkedeki bir tür–antimikrobiyal grubudur. t ve t + h yılları arasındaki değişim d = p₁ − p₀’dır; "
          "p₀ ve p₁, test edilen n₀ ve n₁ izolattaki dirençli oranlardır. İki yılda da en az 30 izolatı olan ve p₀’ı "
          "%5 ile %70’in altı arasında olan değişimleri aldık; kestirimde bir–üç yıllık, kalibrasyonda bir–altı "
          "yıllık gecikmeler kullandık."),
    ("h3", "Ölçüler"),
    ("p", "Binom örnekleme s = p₀q₀/n₀ + p₁q₁/n₁ varyansını verir (q = 1 − p). Fazla değişkenliği Var(d) = s + "
          "p₀q₀ · h/N bağıntısındaki tek bir N sabitiyle özetledik: fazlalık geçen süreyle ve p₀q₀ ile büyür; küçük "
          "N büyük değişkenlik demektir. N toplamda ve her tür için kestirildi; bir değişimin aralığı ±z √Var(d)’dir. "
          "İleriye dönük biçimde s yerine yalnız başlangıç yılının bilgisini kullanan 2p₀q₀/n₀ konur."),
    ("p", "Bu biçimi denetlemek için Var(d) = s + c · h · (p₀q₀)^β bağıntısındaki β üssünü, her tür için bir c "
          "sabitiyle kestirdik; β = 1 yalın modele, β = 2 logit ölçeğinde sabit varyansa karşılık gelir. p₀ %5 ile "
          "%70 arasında olduğundan β dar bir aralıkta kestirilir. Aralıklar kapsamalarıyla ve ölçünlenmiş "
          "değişimlerin (d/√Var(d)) standart sapmasıyla (SS) değerlendirildi; aralıklar kalibre ise bu değer 1’dir. "
          "Gruplar arası birlikte hareket, değişimlerin kalıcılığı ve bileşenli model ek dosyada anlatılır."),
    ("p", "EARS-Net’in ki-kare eğilim sınamasını [4] 2013–2017’ye uyguladık ve anlamlı eğilimlerin yönünü 2017’den "
          "sonraki yıllara değişimle karşılaştırdık. Son değer, beş yıllık doğrusal eğilim ve yerel düzey "
          "öngörücüsüyle yapılan bir yıl sonrası öngörüleri ortalama mutlak hatayla karşılaştırıldı."),
    ("h3", "Önceden belirleme: iki bölüm"),
    ("p", "**A bölümü.** Analiz iki aşamalıydı. İlk aşamada 2000–2017 ve 2023 EARS-Net değerleri (Atlas verisinin "
          "üçüncü taraf kopyalarından) görülmüştü. Her analiz kümesi için hipotezleri, sayısal eşikleri ve çürütme "
          "ölçütlerini belirten bir protokol yazıldı, SHA-256 ile özetlendi ve sonuçlar hesaplanmadan önce zaman "
          "damgasıyla kaydedildi. Bu aşamada tüm dönem sabitleriyle kalibrasyon desteklenmedi; 2011–2017 sabitleri "
          "bunun üzerine keşifsel bir analizle seçildi. İkinci aşamada, resmî dosya alınmadan önce, eklenecek yıllar "
          "(2018–2022, 2024 ve 2025) için üç protokol 18 hipotez sabitledi; sabitler 2017’ye kadarki veriyle "
          "kestirilen değerlerde donduruldu (Tablo 1). 2017 ve 2023 değerleri görülmüş olduğundan, iki ucu da yeni "
          "eklenen yıllarda olan değişimler ayrıca verilir. Dört protokol daha sonuçlar bilinerek yazıldı ve kör "
          "değildir; bunlardan biri ayrı bir makalede incelenmektedir. Toplam 15 protokol ve 72 hipotez ya da karar "
          "kuralı zaman damgasıyla kaydedildi (Ek Tablo S2)."),
    ("p", "==**B bölümü: analiz dışı bırakılan ülkelerde tekrar.** A bölümünün hipotezleri toplu sonuçlar bilinerek "
          "yazıldığından, kilitli kurallarla bir tekrar ekledik (Şekil 1). Eğitim yıllarında verisi olan 31 ülke "
          "(yukarıdaki 30 ülkeye Kıbrıs eklendi; yalnız 2022’den itibaren veri bildiren Lihtenştayn dışarıda kaldı) "
          "sabit bir tohumla 15/15 bölündü; 2019’dan sonra verisi olmayan Birleşik Krallık keşif yarısına kondu. "
          "Eşikleriyle sekiz tekrar kuralı önceden sabitlendi (Ek Tablo S10) ve keşif yarısının sabitleriyle ayrılmış "
          "yarıya bir kez uygulandı. Dört hipotez ön kayda alındı ve aynı ülkelerde, keşif yarısının 2005–2014 "
          "verisiyle kurulup dondurulan bir durum-uzay modeliyle sınandı: modelin 2017’den sonra bozulduğu (ön koşul "
          "H_A); 2020 standart değişikliğinin (H1) ya da pandemi yükünün (H2) değişkenliği artırdığı veya direnci "
          "kaydırdığı; ve ülkelerin ortak gidişattan ayrıştığı (H3). B bölümünün analisti, analiz kodu kilitlenene "
          "kadar ayrılmış ülkelerin ya da 2016 sonrasında herhangi bir ülkenin direnç değerlerini görmedi (Ek Yöntem "
          "S8; Ek Tablo S11). H1, körlük açılmadan önce keşifsele çevrildi; çünkü benzetimde, değişiklik pandemiyle "
          "aynı zamana denk geldiğinde sınaması doğru bir sıfır hipotezini veri kümelerinin %20–56’sında "
          "reddediyordu.=="),
    ("h3", "İstatistiksel analiz"),
    ("p", "Güven aralıkları (GA), ülkelerin bootstrap yöntemiyle yeniden örneklenmesinden elde edilen yüzdelik "
          "aralıklardır; yineleme sayısı her protokolde sabitlendi (200–2.000). İlk aşama analizleri resmî dosyada "
          "yeniden hesaplandı; resmî dosyada 2000–2017 için 11.304 kaydın 10.333 tanesi aynı sayıları taşıyordu. A "
          "bölümü Python 3.13.18 ile analiz edildi. ==B bölümü R 4.5.1 ve CmdStan 2.40.0 ile analiz edildi; küme "
          "sağlam standart hatalar (CR2 düzeltmesi, Satterthwaite serbestlik derecesi) kullanıldı ve beş birincil "
          "sınama Holm yöntemiyle düzeltildi.== Rapor RECORD bildirgesine [22] uygundur (Ek Tablo S3)."),
    ("h3", "Üretken yapay zekâ kullanımı"),
    ("p", "Üretken yapay zekâ (Claude; Anthropic; çoğunlukla Claude Fable 5.2 modeli, işin bir bölümünde Claude Opus "
          "5.5) literatür taramasında, protokollerin ve analiz kodunun taslağının yazılmasında ve hesaplamaların "
          "yürütülmesinde kullanıldı. Modeller ek eğitim yapılmadan kullanıldı; geliştirici eğitim verilerini yalnız "
          "genel olarak tanımlar. Görevler, yazarların hazırladığı yazılı çalışma ve yazım kuralları çerçevesinde "
          "doğal dille verildi. Bazı adımlar yazarların incelemeleri arasında yürütüldü ve her rapor bir sonraki "
          "aşamadan önce onaylandı. Bütün sayısal sonuçlar, ek olarak verilen kodla kamuya açık veriden üretilir; "
          "önemli sonuçlar, yine bu araçla yazılmış ayrı bir kodla yeniden hesaplandı. Bütün yazarlar çalışmayı "
          "kontrol etti ve denetledi; içeriğin sorumluluğu bütün yazarlara aittir. ==B bölümünde aynı yaklaşım, B "
          "bölümü analistinin yönetiminde Claude (Anthropic) ve Gemini (Google) ile uygulandı.=="),
    ("h2", "Bulgular"),
    ("h3", "Örneklemeyi aşan değişkenlik"),
    ("p", "2017’ye kadar 29 ülkenin 538 serisindeki 13.347 değişim N = 107 (%95 GA: 92–126) verdi; N bir ila beş "
          "yıllık gecikmelerde benzerdi, yani fazla varyans kabaca geçen süreyle orantılı büyüdü. N türler arasında "
          "farklıydı: *Enterococcus faecium* için 39, *Streptococcus pneumoniae* için 305."),
    ("p", "2017 sonrasında binom %95 aralıkları 14.320 değişimin yalnız %65,5 kadarını kapsadı (Tablo 2). Önceden "
          "dondurulmuş, tür başına bir sabitli aralıklar %94,9 kapsadı (%95 GA: 93,0–96,4); ölçünlenmiş "
          "değişimlerin SS’si 0,99 idi; iki yılı da yeni eklenen değişimlerde kapsama %94,8 oldu. Kapsama direnç "
          "düzeyiyle düştü: %5–10’da %98,6, %50–70’te %90,5. ==Ayrılmış ülkelerde tablo aynıydı: binom aralıkları "
          "%65,6 kapsadı (%95 GA: 59,2–72,6) ve kapsama düşük dirençte yüksek dirençtekinden 3,3 puan (1,3–5,3) "
          "fazlaydı.=="),
    ("h3", "2017 sonrasında varyansın biçiminde değişim"),
    ("p", "β, 2017’ye kadarki değişimlerde 0,95 (%95 GA: 0,56–1,28), 2017 ya da sonrasında başlayan değişimlerde "
          "2,10 (1,68–2,44) idi; β’nın 1 ile uyumlu kalacağı hipotezi desteklenmedi. Direnci düşük seriler daha az, "
          "yüksek seriler daha çok değişken hâle gelmişti. 2017 sonrasında β, 2020 ve 2021 olmadan (1,89), 2017–2019 "
          "içinde (1,78) ve 2022–2025 içinde (1,86) benzerdi. ==Ayrılmış ülkelerde de β yükseldi: 1,12’den 1,90’a "
          "(fark 0,77; %95 GA: 0,05–1,59) (Şekil 4).=="),
    ("h3", "==Dondurulan model pandemi boyunca=="),
    ("p", "==Sekiz kilitli kuraldan beşi ayrılmış ülkelerde sağlandı (Ek Tablo S10). 2005–2014 verisiyle dondurulan "
          "durum-uzay modeli 2017’den sonra bozulmadı: ön kayıtlı kırılma sınaması 2019’da ve 2020’de anlamlı değildi "
          "(Holm düzeltmeli p = 0,10 ve 0,49), %95 aralıkları 2019’dan itibaren değerlerin %97,6’sını kapsadı ve "
          "birikimli kare hata her yıl beklentisinin altında kaldı (Şekil 2). Aralıklar olsa olsa fazla genişti: "
          "%93–97 hedefine karşı %98,7 kapsadı; sağlanmayan üç kuraldan biri buydu. Öbür ikisi, keşif ülkelerinin "
          "sabitleriyle biraz düşük kalan SS (0,82; hedef 0,85–1,20) ve orta direnç bandında anlamlı olmayan ek "
          "hataydı (tek yönlü p = 0,076). Post hoc bir analizde ayrılmış ülkelerin kendi 2011–2016 yıllarından "
          "sabitler SS 0,99 ve %95,3 kapsama verdi; 200 rastgele 15/15 bölünme içinde önceden belirlenen bölünme en "
          "düşük %4’teydi (Ek Metin S4).=="),
    ("h3", "==Pandemi, standart değişikliği ve ülkeler arası ayrışma=="),
    ("p", "==Beş birincil sınamanın hiçbiri Holm düzeltmesinden sonra anlamlı değildi (Tablo 1; Şekil 3). "
          "Değişkenlik ulusal aşırı ölümle artmadı: 10 puan başına kare standart hata −0,15 (%95 GA: −0,35 ile 0,04) "
          "değişti, direnç odds’u 1,05 (0,97–1,15) katına çıktı. İkincil bir analizde direnç, aşırı ölümle hastane "
          "kaynaklı bakterilerde ötekilerden daha çok arttı (10 puan başına odds oranı 1,06; %95 GA: 1,02–1,09; "
          "q = 0,016); iki başka sınıflamada da sonuç benzerdi. 2020 standart değişikliğinden sonra kare hata artmadı "
          "(−0,03; %95 GA: −0,26 ile 0,20) ve direncin logiti hipotezin tersi yönde kaydı (−0,14; −0,22 ile −0,06). "
          "Aynı kayma, pandemi aşırı ölümle modellendiğinde de görüldü ve sekiz plasebo kontrolünden biri de kaydı; "
          "bu nedenle kayma standart değişikliğine bağlanamaz. Ülkelerin ortak gidişattan ayrıştığı gösterilemedi "
          "(ayrışmasız benzetilmiş 1.600 veriyle ayarlanan Monte Carlo p = 0,65).=="),
    ("h3", "Paylaşılan değişimler ve eğilim sınamaları"),
    ("p", "Değişimler türlerin içinde paylaşıldı, türler arasında ise neredeyse hiç: 2017 sonrasında üç yıllık "
          "değişimlerin ortalama korelasyonu aynı türün antimikrobiyal sınıfları arasında 0,63 (%95 GA: 0,51–0,69), "
          "türler arasında 0,11 (0,04–0,17) idi==; ayrılmış ülkelerde 0,52 ve 0,03==. Gözlenen bir yıllık değişimler "
          "kısmen geri döndü (ardışık değişimlerin korelasyonu −0,26; Ek Tablo S5)."),
    ("p", "2013–2017’de 612 serinin %37 kadarında anlamlı eğilim vardı; gözlenen değişkenlikle ve sistematik bir yön "
          "olmadan bu pay %49 olurdu. Anlamlı eğilimi olan 214 serinin %56,4 kadarı (%95 GA: 49,5–62,9) 2017’den "
          "2022’ye aynı yönde değişti; yönler ilişkisiz olsaydı beklenen %51,2 idi==; ayrılmış ülkelerde %58,2 ve "
          "%50,7==. Uzatılmış beş yıllık eğilim bir sonraki yılı son değerden daha kötü öngördü (hata oranı 1,16; "
          "%95 GA: 1,10–1,23). A bölümünün 18 hipotezinden β’ya ilişkin ikisi ve yerel düzey öngörücüsünün "
          "üstünlüğüne ilişkin olanı desteklenmedi (Tablo 1)."),
    ("h2", "Tartışma"),
    ("p", "EARS-Net’teki ulusal direnç yüzdeleri yıllar arasında örnekleme hatasının öngördüğünün birkaç katı kadar "
          "değişti. 2017’ye kadarki veriyle sabitlenen tür başına bir sabitli aralıklar sonraki değişimlerin %95’ini "
          "kapsadı, ancak düşük dirençte fazla geniş, yüksek dirençte fazla dardı. ==Analiz dışı bırakılan ülkelerde "
          "bu bulgular büyük ölçüde tekrarlandı ve 2015’ten önce dondurulan bir model pandemi boyunca kalibre kaldı. "
          "Ne pandeminin ne de 2020 standart değişikliğinin yüzdelerin oynamasını değiştirdiği gösterilebildi; ortak "
          "eğilimden ayrışan bir ülke de gösterilemedi.=="),
    ("p", "Varyansın p(1 − p) ile orantılı olması, ulusal bir yüzdenin izolatlar, hastaneler ya da soylar gibi sonlu "
          "sayıda bağımsız birim tarafından taşındığı durumda beklenen biçimdir: binom örneklemenin, tasarım "
          "etkisinin ve genetik sürüklenmenin biçimidir [5,23]. Bu biçim 2017’ye kadar tuttu. 2017 sonrasında varyans "
          "direnç düzeyiyle daha dik yükseldi; bunun bir bölümü yüksek dirençli birçok serinin düşmesindendir: "
          "ülkeler ortalaması çıkarıldığında β farkı 1,14’ten 0,86’ya indi. ==Artış ayrılmış ülkelerde daha küçük, "
          "ama vardı.== Sınır değeri revizyonları [20,21] katkıda bulunmuş olabilir; ancak β 2017–2019 ve 2022–2025 "
          "içinde de yüksekti. p(1 − p) biçimi sürveyansın değişmez bir özelliğini değil, bir dönemi betimler."),
    ("p", "==Pandemi, ulusal yüzdelerin ne kadar oynadığında saptanabilir bir iz bırakmadı; ancak ikincil analizler "
          "hastane kaynaklı bakterileri işaret ediyor. Bu, karbapeneme dirençli *Acinetobacter* türlerine bağlı kan "
          "dolaşımı enfeksiyonlarının 2020–2021’deki artışıyla uyumludur [24]. Sonuç bir pandemi etkisiyle uyumludur, "
          "ancak onu kanıtlamaz: ikincil aile körlük açıldıktan sonra tanımlandı, GLASS’taki tekrar sonuçsuz kaldı ve "
          "raporlamadaki değişiklikler dışlanmadı. 2020 sınır değeri revizyonu pandemiyle aynı zamana denk geldi; "
          "körlük açılmadan önceki benzetim, böyle bir değişikliğin sınamasının bu durumda doğru bir sıfır hipotezini "
          "%5 yerine veri kümelerinin %20–56’sında reddettiğini gösterdi. İki etki sonradan ayrılamaz. Bir geçiş "
          "döneminde eski ve yeni sınır değerleriyle birlikte raporlama, altta yatan ölçümlerin saklanması ya da "
          "ülkeler arasında kademeli geçiş bunları ölçülebilir kılar. Daha genel olarak, sürveyans verisi ülke ve "
          "dönem bazında krizin tarihlerini ve şiddetini ve raporlama sürecinin kendisindeki değişiklikleri (test "
          "hacmi, bildirim yapan laboratuvar sayısı, yeni sınır değerlerinin yürürlüğe girdiği tarihler) taşısa, kriz "
          "etkileri doğrudan ölçülebilirdi.=="),
    ("p", "==Ayrışan bir ülkenin gösterilememesi ülkelerin birbirine benzediği anlamına gelmez;== fazla değişkenlik "
          "ülkeler arasında birkaç kat farklıydı, dolayısıyla havuzlanmış sabitler bazı ülkelerde temkinli, bazılarında "
          "dar aralıklar verir. Fazlalık mutlaka hata da değildir. Kalıcı bir değişim, dirençteki gerçek bir değişim "
          "de olabilir, bildirim yapan laboratuvar ve hastanelerdeki kalıcı bir değişim de; toplulaştırılmış veri "
          "bunları ayıramaz. Bir türün birkaç sınıfındaki ilişkili değişimler paylaşılan örneklemeden, olgu "
          "karmasından ya da çoklu dirençli suşlardan [25,26] doğabilir ve birbirinden bağımsız kanıtlar değildir."),
    ("p", "Bundan üç pratik sonuç çıkar. Binom aralıkları değişimin belirsizliğini küçük gösterir; yakın yıllarda "
          "yeniden kestirilip direnç düzeyine göre denetlenen sabitlerle p(1 − p) · h/N terimini eklemek kalibre "
          "aralıklar verir. Anlamlı beş yıllık eğilimler sistematik bir yön olmadan da sık görülür ve sonraki "
          "değişimi rastlantıdan yalnız biraz daha iyi öngörür. Küçük seriler daha çok oynadığından, her yüzdenin "
          "yanında test edilen izolat sayısını ve bu sayıdaki değişimi göstermek okurun bir değişimi "
          "değerlendirmesine yardım eder."),
    ("p", "Hipotezler ve çürütme ölçütleri önceden sabitlendi ve desteklenmeyenler de dahil eksiksiz raporlandı==; "
          "ana bulgular, onlara kör bir analist tarafından ayrılmış ülkelerde sınandı==. Veri toplulaştırılmıştır, bu "
          "nedenle yorum dolaylıdır. Sonraki yıllar her bakımdan yeni değildi, 2017 sonrasına ait EARS-Net verisi "
          "yazarın başka çalışmalarında kullanılmıştı (ayrıntılar anonim değerlendirme nedeniyle verilmemiştir) ve A "
          "bölümünün protokolleri zaman damgalıydı ama kamuya açık bir sisteme kaydedilmedi. β dar bir p(1 − p) "
          "aralığında kestirildi ve 2017 bir analiz sınırıdır; bu nedenle değişimin zamanı belirlenemez. 29–31 "
          "ülkeyle bootstrap aralıkları olması gerekenden dar olabilir; A bölümünün dondurulan sabitleri verinin "
          "üçüncü taraf bir kopyasında kestirildi. ==B bölümünün tekrar kuralları toplu sonuçlar bilinerek yazıldı ve "
          "ön kayıtlı çoklu evren analizi (179 birleşim) yapılmadı; sağlamlık önceden belirlenen duyarlılık "
          "analizlerine dayanır.=="),
    ("h2", "Sonuç"),
    ("p", "EARS-Net’teki ulusal direnç yüzdeleri yıllar arasında örnekleme hatasının öngördüğünün birkaç katı kadar "
          "değişir==; bu, analiz dışı bırakılan ülkelerde de geçerliydi ve COVID-19 pandemisi boyunca sürdü==. "
          "Değişim aralıkları bu değişkenliği hesaba katmalı, sabitler yeniden kestirilip direnç düzeyine göre "
          "denetlenmeli ve her yüzdenin yanında test edilen izolat sayısı gösterilmelidir. ==Standartlar bir kriz "
          "sırasında değişirse iki etki sonradan ayrılamaz; kriz ve raporlama koşullarını veriyle birlikte kaydetmek "
          "bu tür etkileri sonradan kurulan değil, ölçülen büyüklükler yapar.=="),
]

TR["veri_erisimi"] = ("Veri erişimi: Bütün veriler Ek Tablo S1’de listelenen kaynaklardan kamuya açıktır. Analiz "
                      "kodu, sonuç dosyaları ve protokollerle kilitli betiklerin SHA-256 özet değerleri ile zaman "
                      "damgalarının listesi ek olarak verilmektedir; protokol dosyaları istek üzerine sorumlu "
                      "yazardan sağlanır. ==B bölümünün ön kaydı, sapma kaydı, SHA-256 listesiyle kilitli kodu ve "
                      "bütün sonuç dosyaları istek üzerine sorumlu yazardan sağlanır.==")
TR["tablo1_baslik"] = ("Tablo 1. Bütün ülkelerde (A bölümü, n = 18 hipotez, resmî dosya alınmadan önce sabitlendi) "
                       "==ve analiz dışı bırakılan 15 ülkede (B bölümü, n = 5 sınama ve 8 tekrar kuralı)== önceden "
                       "belirlenen hipotezler ve sonuçları, EARS-Net, Avrupa, 2017–2025")
TR["tablo1_B_ust"] = ["B bölümü: analiz dışı bırakılan 15 ülke, analist kör", "", "", "", ""]
TR["tablo1_B"] = [
    ["Tekrar kuralları, sabitler keşif yarısından", "Eşikler Ek Tablo S10’da", "Ayrılmış ülkelerde yok",
     "8 kuraldan 5’i sağlandı", "kısmen desteklendi"],
    ["H_A: dondurulan durum-uzay modeli 2019 ya da 2020’den sonra bozulur (ön koşul)",
     "Kırılma sınaması anlamlı (Holm) ve kapsama < %93", "Yok", "Holm p = 0,10 ve 0,49; kapsama %97,6",
     "bozulma gösterilemedi"],
    ["H1: 2020 standart değişikliği z²’yi artırır ve logiti kaydırır (keşifsel)", "Holm düzeltmeli p < 0,05", "Yok",
     "z²: −0,03 (−0,26 ile 0,20); logit: −0,14 (−0,22 ile −0,06)", "desteklenmedi"],
    ["H2: z² ve logit aşırı ölümle artar, 10 puan başına", "Holm düzeltmeli p < 0,05", "Yok",
     "z²: −0,15 (−0,35 ile 0,04); odds oranı 1,05 (0,97–1,15)", "desteklenmedi"],
    ["H3: ülkeler ortak gidişattan ayrışır", "Monte Carlo p < 0,05 (Holm) ve pratik önem", "Yok",
     "Monte Carlo p = 0,65", "ayrışma gösterilemedi"],
]
TR["tablo1_not"] = ("==B bölümü: z², dondurulan durum-uzay modelinin kare standart hatası; logit, dirençli oranın "
                    "logiti. Holm düzeltmesi beş birincil sınama üzerindendir (H1 ve H2 ikişer yanıtla, H3); H_A bu "
                    "ailenin dışında bir ön koşuldur. Ayrıntılar Ek Tablo S10–S11’de.==")
TR["sekil_alt"] = [
    "==Şekil 1. Çalışma tasarımı ve ana bulgular: bütün ülkelerde keşif (A bölümü) ve analiz dışı bırakılan ülkelerde "
    "tekrar (B bölümü), EARS-Net, Avrupa, 2000–2025==",
    "==Şekil 2. Dondurulan durum-uzay modelinin analiz dışı bırakılan 15 ülkede yıllara göre kalibrasyonu, EARS-Net, "
    "Avrupa, 2006–2025 (n = yıl başına 318–388 seri). (A) Ortalama kare standart hata (kalibre ise 1); (B) %95 "
    "aralıkların kapsaması; (C) 2015’ten itibaren (z² − 1) birikimli toplamı ve %95 bandı. Gölge: sınama yılları "
    "2017–2025.==",
    "==Şekil 3. 2020 standart değişikliğinin (A), pandemi yükünün (B) ve ülkeler arası ayrışmanın (C) ön kayıtlı "
    "sınamaları, analiz dışı bırakılan 15 ülke, EARS-Net, Avrupa, 2017–2025. (A) Olay çalışması kontrastları ve %95 "
    "GA; (B) birincil, duyarlılık ve ikincil (turuncu) analizlerde 10 puan aşırı ölüm başına etkiler; (C) ayrışmasız "
    "benzetilmiş 1.600 veride dağılımlar (8 koşul × 200), kırmızı çizgi: gözlenen.==",
    "==Şekil 4. 2017’ye kadarki ve 2017’den sonraki değişimlerde p(1 − p) üssü β: bütün 30 ülke (A bölümü) ile keşif "
    "ve ayrılmış yarılar (B bölümü), EARS-Net, Avrupa, 2000–2025. Noktalı çizgiler: β = 1 (varyans p(1 − p) ile "
    "orantılı) ve β = 2 (logit ölçeğinde sabit varyans).==",
]
TR["ek_liste"] = ("Ek dosya ek yöntemleri (S1–S7); Ek Tablo S1 (veri kaynakları ve sağlama değerleri), S2 (önceden "
                  "belirlenen bütün hipotezler ve karar kuralları ile sonuçları), S3 (RECORD maddeleri), S4 (ilk "
                  "aşamada varyansın biçimi ve büyüklüğü, dış verilerle), S5 (geçici hata ve kalıcı değişim), S6 (türe "
                  "ve gecikmeye göre kapsama), S7 (döneme ve modele göre üs), S8 (türe göre uygulama sonuçları) ve S9 "
                  "(2013–2017 eğiliminden sonra sonraki değişimin yönü, hedef yıla göre); Ek Metin S1 (literatür "
                  "araması), S2 (ilk aşamanın duyarlılık analizleri) ve S3 (başlangıç yılına göre üs, keşifsel); Ek "
                  "Şekil S1 (2017’den 2023’e kalibrasyon), S2 (ilk aşama verilerinde birlikte hareket), S3 (eğilim "
                  "sınaması benzetimi) ve S4 (döneme göre değişkenlik)==, S5 (üç örnek seride aralıklar), S6 (direnç "
                  "düzeyine göre N ve kapsama), S7 (2017 sonrasında birlikte hareket) ve S8 (anlamlı eğilimden sonra "
                  "değişimin yönü). B bölümü için: Ek Yöntem S8 (tasarım, model ve sınamalar); Ek Tablo S10 (ayrılmış "
                  "ülkelerde tekrar kuralları), S11 (ön kayıtlı hipotezler), S12 (ikincil aile), S13 (benzetim: I. tip "
                  "hata ve güç) ve S14 (ön kayıttan sapmalar); Ek Metin S4 (körlük açıldıktan sonraki post hoc "
                  "analizler) ve S5 (A bölümünün bağımsız yeniden hesabı)== içerir.")
TR["ek_sekil_onek"] = "Ek Şekil S"
TR["ek_sekiller"] = [
    "==Ek Şekil S5.== Önceden belirlenen bir kuralla seçilen üç seride direnç yüzdesi ve 2017’den değişim için %95 "
    "aralıklar, EARS-Net, Avrupa, 2013–2025 (n = 3 seri). Seriler, uygun 388 seri içinde 2018–2023 değerlerinin 2017 "
    "değerinden binom hatasıyla ölçeklenmiş sapmasının alt çeyreği, ortancası ve üst çeyreğidir. Noktalar: yıllık "
    "direnç yüzdesi ve %95 güven aralıkları; gölgeler: 2017 değerinden binom varyansıyla (koyu) ve tür başına bir "
    "sabitle (açık) kurulan 2018–2023 %95 aralıkları. (fig8_examples)",
    "==Ek Şekil S6.== Başlangıçtaki direnç yüzdesi bantlarına göre N sabiti (A) ve değişim için nominal %95 "
    "aralıkların kapsaması (B), EARS-Net, Avrupa, 2000–2025 (n = 2017’ye kadarki ve 2017 ya da sonrasında başlayan "
    "bir–üç yıllık 13.347 ve 9.111 değişim (A); 2011–2017 içindeki 8.600 ve 2017 ya da sonrasında başlayan 14.320 "
    "değişim (B)). p(1 − p) biçiminde N her bantta aynıdır. (B) Tür başına bir sabitli aralıklar 2011–2017 içinde "
    "(sabitlerin kestirildiği dönem) ve 2017 sonrasında, üs 2 biçimli aralıklar 2017 sonrasında (kör değil); "
    "çubuklar %95 güven aralıklarıdır; yatay çizgi %95’i gösterir. (fig7_form)",
    "==Ek Şekil S7.== Aynı türün (farklı antimikrobiyal sınıflar) ve farklı türlerin grupları arasında ölçünlenmiş "
    "üç yıllık değişimlerin ortalama korelasyonu, EARS-Net, Avrupa, 2000–2025 (n = 2000–2017 içindeki değişimlerde "
    "19 ve 94 grup çifti; 2017 ya da sonrasında başlayanlarda 15 ve 73). Çubuklar %95 güven aralıklarıdır. "
    "(fig5b_comovement_eu)",
    "==Ek Şekil S8.== 2013–2017’de anlamlı eğilimi olan serilerde 2017’den hedef yıla değişimin eğilimin yönünde "
    "olduğu serilerin payı, EARS-Net, Avrupa, 2018–2025 (n = hedef yıl başına anlamlı eğilimli 202–226 seri). "
    "Karşılaştırma için anlamlı olmayan eğilimler ve iki yön ilişkisiz olsaydı beklenecek pay gösterilmiştir; "
    "çubuklar %95 güven aralıklarıdır. (fig9_direction)",
]
