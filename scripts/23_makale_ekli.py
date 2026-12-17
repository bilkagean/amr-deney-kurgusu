# scripts/23_makale_ekli.py
# Makalenin (Bölüm A) İngilizce çalışma kopyasına ve Türkçe inceleme kopyasına, ek dosyalarıyla birlikte, Bölüm B'nin sonuçlarını
# izlenen değişiklik (yazar: Bilgekaan Kaplan) olarak işler; yazara kalan kararları yorum olarak bırakır.
# Girdi : kaynak-paket/earsdeg/03_makale/{Makale,Ek_Dosya}_{EN_calisma,TR_inceleme}_kopyasi.docx (git dışı)
# Çıktı : kaynak-paket/earsdeg/06_bolumB_ekli/ (git dışı)
# Metinler: raporlar/rapor06 (Rapor 7) "Makaleye önerilen metinler" A–H, notlar/43 madde 1–7;
# sayılar Rapor 6/7 tablolarından ve output/ dosyalarından (kaynakları 00_DEGISIKLIKLER.md'de).
# Yeni test ya da hesap yapılmaz. Rastgelelik yok; tohum kural gereği sabitlendi.
import copy, re, sys, random
from pathlib import Path
import docx
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.text.run import Run

random.seed(20261217)
KOK = Path.cwd()
GIRDI = KOK / "kaynak-paket/earsdeg/03_makale"
CIKTI = KOK / "kaynak-paket/earsdeg/06_bolumB_ekli"
CIKTI.mkdir(parents=True, exist_ok=True)
AUTH, INIT, DATE = "Bilgekaan Kaplan", "BK", "2026-12-17T12:00:00Z"
_rid = [9000]


def nid():
    _rid[0] += 1
    return str(_rid[0])


def rev(tag):
    el = OxmlElement(tag)
    el.set(qn("w:id"), nid()); el.set(qn("w:author"), AUTH); el.set(qn("w:date"), DATE)
    return el


def segs(text):
    """*italik* ve **kalın** işaretlerini ayrıştırır."""
    out = []
    for part in re.split(r"(\*\*[^*]+\*\*|\*[^*]+\*)", text):
        if not part:
            continue
        if part.startswith("**"):
            out.append((part[2:-2], False, True))
        elif part.startswith("*"):
            out.append((part[1:-1], True, False))
        else:
            out.append((part, False, False))
    return out


def mkrun(text, italic=False, bold=False, sz=None):
    r = OxmlElement("w:r")
    if italic or bold or sz:
        rPr = OxmlElement("w:rPr")
        if bold: rPr.append(OxmlElement("w:b"))
        if italic: rPr.append(OxmlElement("w:i"))
        if sz:
            s = OxmlElement("w:sz"); s.set(qn("w:val"), str(sz)); rPr.append(s)
            s = OxmlElement("w:szCs"); s.set(qn("w:val"), str(sz)); rPr.append(s)
        r.append(rPr)
    t = OxmlElement("w:t"); t.set(qn("xml:space"), "preserve"); t.text = text
    r.append(t)
    return r


def ins_runs(text, sz=None, bold_all=False):
    ins = rev("w:ins")
    for s, i, b in segs(text):
        ins.append(mkrun(s, i, b or bold_all, sz))
    return ins


def mark_par_inserted(p_el):
    pPr = p_el.get_or_add_pPr()
    rPr = pPr.find(qn("w:rPr"))
    if rPr is None:
        rPr = OxmlElement("w:rPr"); pPr.append(rPr)
    rPr.insert(0, rev("w:ins"))


def new_par(style_id, text):
    p = OxmlElement("w:p")
    pPr = OxmlElement("w:pPr"); ps = OxmlElement("w:pStyle"); ps.set(qn("w:val"), style_id)
    pPr.append(ps); p.append(pPr)
    rPr = OxmlElement("w:rPr"); rPr.append(rev("w:ins")); pPr.append(rPr)
    if text:
        p.append(ins_runs(text))
    return p


def after(ref_el, *els):
    cur = ref_el
    for e in els:
        cur.addnext(e); cur = e
    return cur


def merge_runs(p_el):
    """Aynı biçimli komşu düz run'ları birleştirir (yalnız w:rPr + w:t içerenler)."""
    from lxml import etree
    def simple(r):
        return all(c.tag in (qn("w:rPr"), qn("w:t")) for c in r) and r.find(qn("w:t")) is not None
    def k(r):
        rp = r.find(qn("w:rPr"))
        return b"" if rp is None else etree.tostring(rp)
    changed = True
    while changed:
        changed = False
        kids = list(p_el)
        for a, b in zip(kids, kids[1:]):
            if a.tag == b.tag == qn("w:r") and simple(a) and simple(b) and k(a) == k(b):
                ta, tb = a.find(qn("w:t")), b.find(qn("w:t"))
                ta.text = (ta.text or "") + (tb.text or ""); ta.set(qn("xml:space"), "preserve")
                p_el.remove(b); changed = True
                break


def del_run(r):
    for t in r.findall(qn("w:t")):
        t.tag = qn("w:delText")
    d = rev("w:del"); r.addprevious(d); d.append(r)


def replace_par(p_el, text):
    for r in [c for c in p_el if c.tag == qn("w:r")]:
        del_run(r)
    p_el.append(ins_runs(text))


def delete_par(p_el):
    for r in [c for c in p_el if c.tag == qn("w:r")]:
        del_run(r)
    pPr = p_el.get_or_add_pPr()
    rPr = pPr.find(qn("w:rPr"))
    if rPr is None:
        rPr = OxmlElement("w:rPr"); pPr.append(rPr)
    rPr.insert(0, rev("w:del"))


def append_par(p_el, text):
    p_el.append(ins_runs(text))


def _split_at(p_el, s, start_only=False):
    """Paragrafta s'yi içeren run'ı bulur, (önce, s, sonra) üç run'a böler, orta run'ı döndürür."""
    merge_runs(p_el)
    for r in [c for c in p_el if c.tag == qn("w:r")]:
        t = r.find(qn("w:t"))
        if t is not None and t.text and s in t.text:
            i = t.text.index(s); before, after_ = t.text[:i], t.text[i + len(s):]
            mid = copy.deepcopy(r); mid.find(qn("w:t")).text = s
            mid.find(qn("w:t")).set(qn("xml:space"), "preserve")
            t.set(qn("xml:space"), "preserve")
            if before:
                t.text = before; r.addnext(mid)
            else:
                r.addprevious(mid); r.getparent().remove(r); r = None
            if after_:
                a = copy.deepcopy(mid); a.find(qn("w:t")).text = after_; mid.addnext(a)
            for x in (mid,):
                x.find(qn("w:t")).set(qn("xml:space"), "preserve")
            return mid
    raise ValueError("bulunamadı: " + s[:60])


def replace_sub(p_el, old, new):
    mid = _split_at(p_el, old)
    ins = ins_runs(new); mid.addnext(ins); del_run(mid)


def insert_after_sub(p_el, anchor, text):
    mid = _split_at(p_el, anchor)
    mid.addnext(ins_runs(text))


def make_table(doc, ref_tbl, header, rows, widths, sz=18):
    n = len(header)
    t = doc.add_table(rows=0, cols=n)
    tbl = t._tbl
    tbl.remove(tbl.tblPr); tbl.insert(0, copy.deepcopy(ref_tbl._tbl.tblPr))
    total = 9072
    w = [int(total * x / sum(widths)) for x in widths]
    grid = tbl.find(qn("w:tblGrid"))
    for gc, wi in zip(grid.findall(qn("w:gridCol")), w):
        gc.set(qn("w:w"), str(wi))
    for ri, vals in enumerate([header] + rows):
        tr = OxmlElement("w:tr"); trPr = OxmlElement("w:trPr")
        if ri == 0:
            h = OxmlElement("w:tblHeader"); h.set(qn("w:val"), "true"); trPr.append(h)
        trPr.append(rev("w:ins")); tr.append(trPr)
        for ci, v in enumerate(vals):
            tc = OxmlElement("w:tc"); tcPr = OxmlElement("w:tcPr")
            tw = OxmlElement("w:tcW"); tw.set(qn("w:w"), str(w[ci])); tw.set(qn("w:type"), "dxa"); tcPr.append(tw)
            if ri == 0:
                b = OxmlElement("w:tcBorders"); bb = OxmlElement("w:bottom")
                for a, val in (("w:val", "single"), ("w:sz", "6"), ("w:space", "0"), ("w:color", "000000")):
                    bb.set(qn(a), val)
                b.append(bb); tcPr.append(b)
            tc.append(tcPr)
            p = new_par("Compact", "")
            p.append(ins_runs(str(v), sz=sz, bold_all=(ri == 0)))
            tc.append(p); tr.append(tc)
        tbl.append(tr)
    return tbl



# İngilizce içerik (scripts/23_makale_ekli.py ilk sürümünden aynen)
C_EN = {'A': '**Replication in held-out countries.** Eight replication rules with thresholds were fixed in advance '
      '(Supplementary Table S10). For this part (part B), the countries with data in the training years were split '
      '15/15 with a fixed seed: the 30 countries above with Cyprus added and Liechtenstein, which reported only from '
      '2022, left out; the United Kingdom, without data after 2019, was assigned to the discovery half. Constants were '
      'estimated in one half and each rule was applied once to the other half. The rules were written with knowledge '
      'of the pooled results, so this is a replication under locked rules in held-out countries, not an independent '
      'blind validation. Pre-registered hypotheses on a structural break, the 2020 change in standards, the pandemic '
      'and divergence between countries were tested in the same held-out countries with a state-space model fitted to '
      'the discovery half in 2005–2014 and frozen. The analyst of part B did not see resistance values of the held-out '
      'countries, or of any country after 2016, until the analysis code had been locked (Supplementary Methods S8; '
      'Supplementary Table S11).',
 'B': 'Five of eight locked rules were met in the 15 held-out countries (Supplementary Table S10). Binomial 95% '
      'intervals covered 65.6% of changes (95% CI: 59.2–72.6). Interval coverage was higher at low than at high '
      'resistance by 3.3 percentage points (1.3–5.3), and β rose from 1.12 before 2017 to 1.90 after (difference 0.77; '
      '95% CI: 0.05–1.59). Correlations of changes were 0.52 within species and 0.03 between species, and trends '
      "agreed in 58.2% of series against 50.7% expected. Three rules were not met: the state-space model's 95% "
      'intervals covered 98.7% (target 93–97%); with constants from the discovery countries the standard deviation of '
      'standardised changes was 0.82 (target 0.85–1.20) and 95% intervals covered 97.3%; and the additional error '
      'after 2017 in the middle band of resistance was not significant (one-sided p = 0.076). In a post hoc analysis '
      'after unblinding, the held-out countries gave a standard deviation of 0.99 and 95.3% coverage with constants '
      'from their own years 2011–2016, as in the main analysis (*S. pneumoniae* excluded: its constant could not be '
      'estimated). Across 200 random 15/15 splits, constants transferred between halves gave a mean standard deviation '
      'of 1.01 (5th–95th percentile: 0.84–1.17); the pre-specified split was among the lowest 4% (Supplementary Text '
      'S4).',
 'HYP': 'The frozen state-space model did not deteriorate after 2017: the pre-registered break test was not '
        'significant at 2019 or 2020 (Holm-adjusted p = 0.10 and 0.49), and its 95% intervals covered 97.6% of values '
        'from 2019 onwards. The hypothesis on the 2020 change in standards had been reclassified as exploratory before '
        'unblinding, because in simulation its test rejected a true null hypothesis in 20–56% of datasets when the '
        'change coincided with the pandemic. No increase in the squared standardised error was found (−0.03; 95% CI: '
        '−0.26 to 0.20), and the logit of resistance shifted in the direction opposite to that hypothesised (−0.14; '
        '−0.22 to −0.06; odds ratio 0.87), also in a balanced panel and with composition covariates; a model in which '
        'the pandemic effect scaled with national excess mortality gave the same estimates (−0.02 and −0.14), and one '
        'of eight placebo controls also excluded zero, so the shift cannot be attributed to the change in standards '
        'alone (exploratory). In the 2019 carbapenem cohort, whose first year preceded the pandemic, neither estimate '
        'was significant (+0.08 and −0.10). The pre-specified test that variability rose with national excess '
        'mortality was not supported (Holm-adjusted p = 1.00 for the squared standardised error and 0.44 for the '
        'logit). Divergence of countries from the common trajectory was not shown: the likelihood-ratio test '
        'calibrated on 1,600 datasets simulated without divergence gave a Monte Carlo p of 0.65, whereas the '
        'asymptotic test with its practical threshold would have signalled divergence in every simulated dataset. None '
        'of the five primary tests was significant after Holm adjustment (Supplementary Table S11).',
 'D': 'In the held-out countries, the pre-specified test that variability rose with national excess mortality in '
      '2020–2021 was not supported: per 10 percentage points of excess mortality, the squared standardised error '
      'changed by −0.15 (95% CI: −0.35 to 0.04) and the odds of resistance by a factor of 1.05 (0.97–1.15). In '
      'secondary analyses (Benjamini–Hochberg, 12 tests; Supplementary Table S12), resistance rose more with excess '
      'mortality in hospital-associated than in other pathogens (odds ratio 1.06 per 10 percentage points; 95% CI: '
      '1.02–1.09; q = 0.016; similar under two other classifications), and the squared standardised error was higher '
      'in 2020–2021 in all countries (q = 0.016). These results are consistent with, but do not establish, an effect '
      'of the pandemic: the secondary family was defined after unblinding, the pre-specified replication in GLASS was '
      'inconclusive, and changes in reporting were not excluded.',
 'KRIZ': 'The burden of the pandemic had to be reconstructed afterwards from sources outside the resistance data. '
         'Surveillance data would allow such effects to be measured directly if they carried, by country and period '
         'and with standard definitions, three kinds of context recorded at the time: the start and end of a crisis; a '
         'continuous measure of its severity; and changes in the surveillance process itself (testing volume, number '
         'of reporting laboratories, case mix and the dates on which new breakpoints took effect). Context alone would '
         'not separate a crisis from a change in standards that occurs at the same time in the same groups; it '
         'complements, rather than replaces, parallel reporting and staggered introduction.',
 'S8': ['Design and blinding. Part B was pre-registered (version 1.0, locked on 10 December 2026) before its analyst '
        'saw any resistance value of the held-out countries or of any year after 2016. The 31 countries with EARS-Net '
        'data in the export were split with a fixed seed, stratified by region and size, into 15 discovery and 15 '
        'held-out countries; Liechtenstein (data only for 2022–2025) was outside the split and the United Kingdom (no '
        'data after 2019) was assigned to the discovery half. The analyst saw structural information for all countries '
        '(numbers of isolates, coverage, metadata), the resistance values of the discovery countries for 2000–2016 and '
        'the results of part A at the level of the text. All analysis code was locked with SHA-256 hashes on 17 '
        'December 2026, before the held-out data were opened. Deviations from the pre-registration were logged with '
        'their reasons and dates before the analyses they affected (Supplementary Table S14).',
        'Base model. The number resistant R in series s and year t is binomial with probability logit⁻¹(θ_st); θ_st = '
        'μ_st + ε_st, with a Student-t transient error ε; μ_st = μ_s,t−1 + δ_s + η_st, with a normal persistent '
        'innovation η and a drift δ_s with organism, country and series components. The variances of η and ε are '
        'parametrised for each organism–antimicrobial group by a total volatility S_g and a persistent share ρ_g, '
        'partially pooled across groups. The model was fitted in Stan (four chains; R̂ < 1.01, effective sample size > '
        "400, no divergent transitions) to the discovery countries' data for 2005–2014 and frozen. It passed a "
        'pre-specified check on 2015–2016 in the discovery countries: in 589 cells without reporting events, 95% '
        'prediction intervals covered 95.1% and the mean squared standardised error was 1.11. For the held-out series, '
        'one-step-ahead predictive distributions were obtained with a particle filter (200 posterior draws × 1,000 '
        'particles). The standardised error is z = (y − E ỹ)/SD ỹ on the empirical logit scale, y = logit((R + 0.5)/(N '
        '+ 1)); if the model is calibrated, E z² = 1 and 95% intervals cover 95%.',
        'Hypotheses and tests. H_A (precondition: did the model deteriorate?): panel Chow test of z² for a step at T = '
        '2019 and at T = 2020, one-sided, Holm-adjusted over the two values of T; deterioration required a '
        'Holm-adjusted p < 0.05 and coverage below 93% after T. H1 (2020 change in standards): event-study estimator '
        'of Sun and Abraham with country × year fixed effects, a term for hospital-associated pathogens in 2020–2021 '
        'and log N, for z² and for the logit (precision-weighted); support required five conditions (Holm-adjusted p < '
        '0.05, pre-trend equivalence by two one-sided tests with margins ±0.17 for z² and ±0.31 for the logit, placebo '
        'tests, a balanced panel and composition covariates). H2 (pandemic): dose–response of z² and of the logit on '
        'national excess mortality in 2020–2021 (Eurostat), with year fixed effects, a separate term for 2022 and log '
        'N. H3 (divergence): binomial generalised linear mixed model with group × year fixed effects and '
        'series-specific random slopes after 2016; likelihood-ratio test of the slope variance with a Monte Carlo '
        'p-value from datasets simulated without divergence (largest p over eight simulation conditions) and a '
        'practical threshold of 0.1 logit for eight times the slope standard deviation in excess of the null median. '
        'H_D (composition, a competing explanation): every effect was re-estimated in a balanced panel and with '
        'composition covariates. Standard errors were cluster-robust by country with the CR2 correction and '
        'Satterthwaite degrees of freedom. The primary family (H1 and H2 for both responses, and H3) was adjusted by '
        'the Holm method at α = 0.05; the replication rules (Supplementary Table S10) form a separate family outside '
        'it.',
        'Simulation before unblinding. Type I error and power were estimated by simulation from the discovery data. '
        'Synthetic training data in four conditions (low or high overdispersion × 15 or 30 countries) were refitted in '
        'Stan (140 converged fits); synthetic futures were drawn from each fit (1,000 branches per condition, 20–46 '
        'per fit) and each was analysed under 24 scenarios (change in standards none, small or moderate; pandemic yes '
        'or no; composition events yes or no; common or staggered timing), giving 96,000 analysed datasets. H3 was '
        'simulated separately in eight conditions without divergence × 200 datasets (1,600). Software: R 4.5.1, '
        'CmdStan 2.40.0, fixest 0.13.2, clubSandwich 0.6.1, did 2.1.2 and glmmTMB 1.1.15.2.'],
 'T4': '**Supplementary Text S4. Post hoc analyses after unblinding (part B).** These analyses were defined after the '
       'held-out data had been opened and are exploratory. (i) Transfer of constants: with constants from their own '
       'years 2011–2016, the held-out countries gave a standard deviation of standardised changes of 0.99 and 95.3% '
       'coverage (*S. pneumoniae* excluded because its constant could not be estimated in the held-out half); across '
       '200 random 15/15 splits, constants transferred between halves gave a mean standard deviation of 1.01 (5th–95th '
       'percentile: 0.84–1.17), and the pre-specified split was among the lowest 4%. (ii) Drift of held-out series: '
       'drawing the drift of each held-out series from its own 2005–2016 data instead of the prior changed the mean '
       'squared standardised error from 0.806 to 0.790 in 2015–2016 and from 0.937 to 0.936 in the test period; no '
       'decision changed. (iii) Minimum detectable effects: with 15 countries the design had 80% power (one-sided α = '
       '0.01) to detect an increase of 0.32 in the squared standardised error or an odds ratio of 1.15 per 10 '
       'percentage points of excess mortality (0.22 and 1.10 at α = 0.05). (iv) Size of divergence: it could not be '
       'bounded. The standard deviation of series slopes (0.078 logit per year) was smaller than in all 1,600 datasets '
       'simulated without divergence (smallest 0.086), so the simulation model was more variable than the data; the '
       'likelihood-ratio statistic exceeded the 95th percentile of the null distribution in four of eight simulation '
       'conditions, and the pre-specified conservative rule uses the largest Monte Carlo p (0.65). (v) Relative '
       'accuracy: the Giacomini–Rossi statistic was negative in every year, that is, the frozen model predicted better '
       'than the last observed value, significantly in three-year windows ending in 2017–2022.',
 'T5': '**Supplementary Text S5. Independent recomputation of part A.** The analyst of part B recomputed 34 numbers of '
       'part A in R from the official export with separately written code, against tolerances written in advance (the '
       'tolerance for correlations, ±0.01, was set in the code); all 34 were within tolerance. The code of part A was '
       'consulted only to resolve discrepancies: the analysis set excludes Cyprus and the *S. pneumoniae*–penicillin '
       'group, and the frozen constants were used unrounded. The bootstrap intervals for β in the manuscript come from '
       'runs with 200, 300 and 2,000 replicates; with 2,000 country-bootstrap replicates the recomputation gave '
       '0.58–1.30 before 2017, 1.71–2.42 after 2017 and 0.71–1.58 for the difference.',
 'H3': 'Four further protocols were written with knowledge of the results and are not blind (Supplementary Table S2); '
       'one, on fluoroquinolones and aminoglycosides, is examined in a separate manuscript under review. In total, 15 '
       'protocols with 72 hypotheses or decision rules were time-stamped.',
 'ist': ' Part B was analysed in R 4.5.1 with CmdStan 2.40.0; its tests used cluster-robust standard errors with the '
        'CR2 correction and Satterthwaite degrees of freedom, and the five primary tests were adjusted by the Holm '
        'method (Supplementary Methods S8).',
 'yz': ' Part B used the same approach, with Claude (Anthropic) and Gemini (Google), under the direction of the part-B '
       'analyst.',
 'veri': ' For part B, the pre-registration, the deviation log, the locked code with its SHA-256 list and all result '
         'files are available from the corresponding author on request.',
 'H4': 'For six-year changes in 422 series, 95% intervals with whole-period constants covered 97.4% (pre-specified '
       '90–98%), but 50% intervals covered 67.8% (42–58%; not supported) (Supplementary Figure S1).',
 'H1': 'In analyses that were not blind (Supplementary Table S7), β after 2017 ranged from 1.64 to 2.54 across subsets '
       'and definitions, and in no model did its interval include 1.',
 'H5_eski': 'Observed one-year changes partly reverted. In the first stage the correlation of successive one-year '
            'changes was −0.26 (95% CI: −0.31 to −0.18), the transient error was 1.4 (0.9–1.7) times its binomial '
            'expectation, and the persistence coefficient was 0.41 (0.28–0.56), against 0.51 expected if all '
            'variability beyond sampling persisted; it was 0.65 and 0.76 when at least 100 and 200 isolates were '
            'required in every year (exploratory). Within 2017–2023 the transient error was 0.81 (0.17–1.38) times '
            'binomial and the persistence coefficient 0.51 (0.35–0.72), against 0.66 expected;',
 'H5_yeni': 'Observed one-year changes partly reverted: in the first stage the correlation of successive changes was '
            '−0.26 (95% CI: −0.31 to −0.18) and the persistence coefficient 0.41 (0.28–0.56), against 0.51 expected if '
            'all variability beyond sampling persisted; within 2017–2023 it was 0.51 (0.35–0.72) against 0.66 '
            '(Supplementary Table S5);',
 'C_capa': 'removing the mean change over countries reduced the difference in β from 1.14 to 0.86.',
 'C': ' In 15 held-out countries β again rose after 2017, though by less (0.77 against 1.14) and with a wide interval.',
 'E_eski': 'Revisions of clinical breakpoints for fluoroquinolones and aminoglycosides [20,21] may have contributed: β '
           'rose more in these two classes, but also in the others.',
 'E': 'Revisions of clinical breakpoints for fluoroquinolones and aminoglycosides [20,21] may have contributed (β rose '
      'more in these two classes, but also in the others); in 2020 they coincided with the pandemic, and simulation '
      'before the data were opened showed that a test of such a change then rejected a true null hypothesis in 20–56% '
      'of datasets instead of 5%, so the two effects cannot be separated without a period of parallel reporting under '
      'old and new breakpoints, storage of the underlying measurements (minimum inhibitory concentrations, zone '
      'diameters) or a staggered introduction across countries.',
 'sinir': ' Excess variability differed several-fold between countries, so pooled constants give conservative '
          'intervals in some countries and narrow ones in others. In part B, the pre-registered multiverse analysis '
          '(179 specifications) was not performed; robustness was assessed only with the pre-specified sensitivity '
          'analyses (balanced panel, composition covariates, exclusion of country-years with reporting events, leaving '
          "out one country, the Callaway–Sant'Anna estimator and equal country weights).",
 'sonuc': ' Recording crisis and measurement conditions together with the data would turn the effect of future crises '
          'into a measured rather than a reconstructed quantity.',
 'ek_liste': ' For part B: Supplementary Methods S8 (design, model and tests); Supplementary Tables S10 (replication '
             'rules in held-out countries), S11 (pre-registered hypotheses), S12 (secondary family), S13 (simulation: '
             'type I error and power) and S14 (deviations from the pre-registration); and Supplementary Text S4 (post '
             'hoc analyses after unblinding) and S5 (independent recomputation of part A).',
 'baslik': 'Replication and pre-registered hypotheses in held-out countries',
 'S8_baslik': 'S8. Part B: held-out countries, state-space model and pre-registered tests',
 'TAB': [('**Supplementary Table S10. Replication rules of part A applied once in the 15 held-out countries (part '
          'B).** Rules and thresholds were fixed before unblinding, with knowledge of the pooled results of part A.',
          ['Rule', 'Threshold', 'Held-out countries (95% CI)', 'Discovery countries', 'Met (held-out)'],
          [['K1 State-space model, coverage of 95% intervals, 2015–2016 (cells without reporting events)',
            '93–97% (equivalence)',
            '98.7% (98.2–99.2)',
            '95.1%',
            'No'],
           ['K2 Binomial 95% intervals, coverage', '< 75%', '65.6% (59.2–72.6)', '65.8%', 'Yes'],
           ['K3 Simple model with constants from the discovery countries, 2011–2016: SD of standardised changes; '
            'coverage',
            'SD 0.85–1.20; coverage 91–97%',
            'SD 0.82 (0.72–0.93); 97.3%',
            'SD 1.02; 94.1%',
            'No'],
           ['K4a Coverage at low minus high resistance', '> 0, CI excludes 0', '0.033 (0.013–0.053)', '0.054', 'Yes'],
           ['K4b β after minus before 2017',
            '≥ 0.5, CI excludes 0',
            '0.77 (0.05–1.59); 1.12 → 1.90',
            '1.01; 0.83 → 1.84',
            'Yes'],
           ['K4c Additional error after 2017 in the middle band (state-space model)',
            'θ > 0, one-sided 5%',
            '0.25 (−0.04 to 0.54); p = 0.076',
            '1.00 (−0.51 to 2.50)',
            'No'],
           ['K5 Correlation of changes within / between species (pooled)',
            '≥ 0.35 / ≤ 0.15',
            '0.52 (0.28–0.62) / 0.03',
            '0.76 / 0.14',
            'Yes'],
           ['K6 Same direction to 2022 after a significant trend in 2013–2017',
            '≤ 62%',
            '58.2% (49.1–65.9); expected 50.7%',
            '52.6%',
            'Yes']],
          [3.2, 1.7, 2.0, 1.4, 0.9],
          'CI: confidence interval; SD: standard deviation. Five of eight rules were met. Discovery values are shown '
          'for comparison; the decision uses the held-out countries.'),
         ('**Supplementary Table S11. Pre-registered hypotheses of part B, 15 held-out countries, 2015–2025.**',
          ['Hypothesis', 'Decision rule (pre-registered)', 'Result', 'Holm-adjusted p', 'Conclusion'],
          [['H_A Model deterioration (precondition)',
            'Step in z² at T = 2019 or 2020: Holm p < 0.05 and coverage after T < 93%',
            '2019: 0.070 (SE 0.040); 2020: 0.002 (SE 0.046); coverage 97.6%',
            '0.104; 0.487',
            'Deterioration not shown'],
           ['H1 Change in standards, z² (exploratory)',
            'Five conditions (see Methods S8)',
            'ATT −0.030 (−0.259 to 0.198); pre-trend equivalence not shown',
            '1.000',
            'Effect not shown'],
           ['H1 Change in standards, logit (exploratory)',
            'Five conditions',
            'ATT −0.139 (−0.221 to −0.058), opposite to the hypothesised direction',
            '1.000',
            'Effect not shown; shift in the opposite direction'],
           ['H2 Pandemic, z²',
            'β > 0 with Holm p < 0.05; reversal; balanced panel and composition',
            '−0.154 per 10 pp (−0.348 to 0.040)',
            '1.000',
            'Effect not shown'],
           ['H2 Pandemic, logit', 'As above', 'OR 1.053 per 10 pp (0.968–1.146)', '0.438', 'Effect not shown'],
           ['H3 Divergence',
            'Monte Carlo p < 0.05 (Holm) and 8 × excess slope SD ≥ 0.1',
            'LR 1,855.9; Monte Carlo p 0.647; slope SD 0.078, excess 0',
            '1.000',
            'Divergence not shown'],
           ['H_D Composition',
            'Effect CI excludes 0 in a balanced panel and with covariates',
            'H1 logit shift not explained by composition; other estimates mixed',
            '—',
            '—'],
           ['GLASS replication (outside Europe; own family)',
            'Four classes: replicated … not replicated',
            'H2: β 0.168 (SE 0.084), p = 0.030; source × effect interaction p = 0.040',
            '0.030',
            'Inconclusive']],
          [1.8, 2.2, 2.6, 1.0, 1.6],
          'ATT: average treatment effect on the treated; LR: likelihood ratio; OR: odds ratio; pp: percentage points '
          'of excess mortality; SE: standard error. Tests are one-sided; an estimate opposite to the hypothesis gives '
          'p close to 1. The primary Holm family has five tests (H1 and H2 for both responses, H3).'),
         ('**Supplementary Table S12. Secondary family of part B (Benjamini–Hochberg, 12 tests).** The family was '
          'defined after unblinding, before its p-values were examined.',
          ['Hypothesis', 'Contrast', 'Response', 'Estimate', 'p', 'q'],
          [['H2', 'Common pulse in 2020–2021 (interrupted time series)', 'z²', '0.220', '0.003', '0.016'],
           ['H2',
            'Hospital-associated minus other pathogens, unweighted classification',
            'logit',
            '0.0059',
            '0.004',
            '0.016'],
           ['H2', 'Hospital-associated minus other pathogens', 'logit', '0.0055', '0.004', '0.016'],
           ['H2', 'Hospital-associated minus other, 21 directly matched groups', 'logit', '0.0078', '0.012', '0.037'],
           ['H2', 'Hospital-associated minus other, unweighted classification', 'z²', '0.0090', '0.232', '0.557'],
           ['H1 (exploratory)', 'ATT, 2019 cohort', 'z²', '0.084', '0.313', '0.557'],
           ['H2', 'Hospital-associated minus other, 21 directly matched groups', 'z²', '0.0058', '0.325', '0.557'],
           ['H1 (exploratory)', 'ATT, 2020 cohort', 'z²', '−0.170', '0.773', '0.999'],
           ['H1 (exploratory)', 'ATT, 2019 cohort', 'logit', '−0.096', '0.825', '0.999'],
           ['H2', 'Hospital-associated minus other pathogens', 'z²', '−0.016', '0.947', '0.999'],
           ['H1 (exploratory)', 'ATT, 2020 cohort', 'logit', '−0.149', '0.996', '0.999'],
           ['H2', 'Common pulse in 2020–2021 (interrupted time series)', 'logit', '−0.069', '0.999', '0.999']],
          [1.3, 3.6, 0.9, 1.0, 0.8, 0.8],
          'Estimates for the hospital contrasts are per percentage point of excess mortality (odds ratio per 10 '
          'points: 1.06; 95% CI: 1.02–1.09). p: one-sided; q: Benjamini–Hochberg adjusted.'),
         ('**Supplementary Table S13. Simulation before unblinding: type I error and power of the tests of part B.**',
          ['Test',
           'Type I error, 15 countries (%)',
           'Type I error, 30 countries (%)',
           'False alarm with a pandemic, 15 / 30 countries (%)',
           'Power, 15 countries (α = 0.01)'],
          [['H_A (Holm and coverage < 93%)', '0.0–5.6', '0.0–6.6', '—', '—'],
           ['H1, z²', '7.0–11.6', '7.2–9.9', '37.9 / 55.8', '0.34 (small effect)'],
           ['H1, logit', '5.9–8.3', '5.4–8.0', '20.3 / 27.5', '0.92 (moderate effect)'],
           ['H2, z²', '2.1–5.1', '3.4–5.1', '—', '0.71'],
           ['H2, logit', '3.1–5.1', '3.2–6.1', '—', '0.89'],
           ['Holm family of five tests (family-wise error)', '3.6–5.6', '3.7–5.5', '—', '—']],
          [2.6, 1.5, 1.5, 1.8, 1.6],
          'Type I error at α = 0.05 in cells without a change in standards or a pandemic; ranges over low or high '
          'overdispersion and with or without composition events, 1,000 branches per cell (Monte Carlo band about '
          '3.6–6.4%). The H_A rule never fired without composition events because coverage did not fall below 93%. '
          'False alarms with a pandemic are means over cells with a pandemic and no change in standards; they '
          'triggered the pre-registered rule that reclassified H1 as exploratory.'),
         ('**Supplementary Table S14. Deviations from the pre-registration of part B.** All were logged with reasons '
          'and dates; those marked post hoc were made after unblinding.',
          ['Code', 'Date (2026)', 'Deviation', 'Reason'],
          [['S-06',
            '11 Dec',
            'Variance hierarchy of the base model reparametrised as total volatility and persistent share',
            'The pre-specified hierarchy did not converge (bimodal posterior) on the training data'],
           ['S-07',
            '11 Dec',
            'Model check decided on the version without reporting-event country-years; both versions reported',
            'The pre-specified version met three of four criteria, failing by over-coverage'],
           ['S-08',
            '11–13 Dec',
            'Branching simulation (Stan refitted to each synthetic training dataset) instead of one frozen model with '
            'separate calibration',
            'Computational feasibility; carries estimation uncertainty into every cell'],
           ['S-09',
            '12–17 Dec',
            'H3 decision calibrated by simulation (Monte Carlo p, excess slope SD); single-series flags reported as '
            'exploratory',
            'The asymptotic test and threshold signalled divergence in every simulated dataset without divergence'],
           ['S-10',
            '16 Dec',
            'Simulation closed at 140 of 200 Stan fits, 1,000 branches per condition',
            'Fits stalled at convergence thresholds; completed and stopped datasets did not differ'],
           ['S-11',
            '16 Dec',
            'H1 reclassified as exploratory; model with pandemic intensity locked as sensitivity analysis',
            'Pre-registered rule L-01: false alarms of H1 in simulated pandemic cells 20–56%'],
           ['S-13',
            '17 Dec',
            'Placebo condition of H1 applied to each of eight controls separately',
            'The pre-specified average of the controls is zero by construction'],
           ['S-14',
            '17 Dec',
            'Multiverse analysis (179 specifications) not performed',
            'Decision before unblinding; results carry no robustness label'],
           ['S-15',
            '17 Dec',
            'Secondary analyses written only for the confirmatory hypotheses (H_A, H2)',
            'Decision before unblinding'],
           ['S-16, S-17', '17 Dec', 'Code lock with SHA-256 hashes; unblinding', '—'],
           ['S-18',
            '17 Dec',
            'Iteration limits of the H3 model raised to 5,000',
            'Convergence warnings; result unchanged'],
           ['S-20',
            '17 Dec',
            'Drift of held-out series drawn from their own 2005–2016 data (post hoc)',
            'Sensitivity of the z-scores to the drift prior; no decision changed'],
           ['S-21',
            '17 Dec',
            'Benjamini–Hochberg adjustment of 12 secondary tests (post hoc)',
            'Multiplicity of secondary results'],
           ['S-22, S-23',
            '17 Dec',
            'Transfer of constants and minimum detectable effects (post hoc), reproduced independently in R',
            'Interpretation of the failed rule K3 and of null results'],
           ['S-24',
            '17 Dec',
            'Independent recomputation of 34 numbers of part A',
            'Planned check of part A (Supplementary Text S5)']],
          [0.9, 1.0, 3.8, 3.3],
          'Codes refer to the deviation log of part B (available on request).')],
 'denetim_m': {32: 'Four further protocols',
               41: 'The external datasets',
               47: 'In the analyses that were not blind',
               50: 'Observed one-year',
               55: 'Of the 18 hypotheses',
               58: 'The proportionality',
               61: 'Strengths are',
               84: 'The supplement contains'},
 'denetim_e': {22: 'S7.',
               24: 'The first-stage analyses',
               39: 'For the 561 series',
               40: 'Supplementary text',
               43: 'Supplementary Text S3'}}

# Türkçe içerik (İngilizce içeriğin karşılığı; Türkçe inceleme kopyasının terimleriyle)
C_TR = {
 "denetim_m": {32: "Dört protokol daha", 41: "Dış veriler", 47: "Kör olmayan analizlerde", 50: "Gözlenen bir yıllık",
               55: "Resmî dosya alınmadan önce sabitlenen 18", 58: "Varyansın p(1 − p)", 61: "Çalışmanın güçlü", 84: "Ek dosya ek yöntemleri"},
 "denetim_e": {22: "S7.", 24: "İlk aşama analizleri", 39: "2022 ve 2023 verisi", 40: "Ek metin", 43: "Ek Metin S3"},
 "H3": "Dört protokol daha sonuçlar bilinerek yazıldı ve kör değildir (Ek Tablo S2); bunlardan florokinolonlar ve aminoglikozitlere ilişkin olanı, değerlendirmede olan ayrı bir makalede incelenmektedir. Toplam 15 protokol ve 72 hipotez ya da karar kuralı zaman damgasıyla kaydedildi.",
 "A": ("**Doğrulama ülkelerinde tekrar.** Eşikleriyle birlikte sekiz tekrar kuralı önceden sabitlendi (Ek Tablo S10). "
       "Bu bölüm (B bölümü) için eğitim yıllarında verisi olan ülkeler sabit bir tohumla 15/15 bölündü: yukarıdaki 30 ülkeye Kıbrıs eklendi, yalnız 2022’den itibaren veri bildiren Lihtenştayn dışarıda bırakıldı; 2019’dan sonra verisi olmayan Birleşik Krallık keşif yarısına atandı. "
       "Sabitler bir yarıda kestirildi ve her kural öteki yarıya bir kez uygulandı. Kurallar toplu sonuçlar bilinerek yazıldığından bu, bağımsız ve kör bir doğrulama değil, doğrulama ülkelerinde kilitli kurallarla yapılmış bir tekrardır. "
       "Yapısal kırılma, 2020 standart değişikliği, pandemi ve ülkeler arası ayrışmaya ilişkin ön kayıtlı hipotezler aynı doğrulama ülkelerinde, keşif yarısının 2005–2014 verisiyle kestirilip dondurulan bir durum-uzay modeliyle sınandı. "
       "B bölümünün analisti, analiz kodu kilitlenene kadar doğrulama ülkelerinin ya da 2016 sonrasında herhangi bir ülkenin direnç değerlerini görmedi (Ek Yöntem S8; Ek Tablo S11)."),
 "ist": " B bölümü R 4.5.1 ve CmdStan 2.40.0 ile analiz edildi; sınamalarında CR2 düzeltmeli ve Satterthwaite serbestlik dereceli küme sağlam standart hatalar kullanıldı ve beş birincil sınama Holm yöntemiyle düzeltildi (Ek Yöntem S8).",
 "yz": " B bölümünde aynı yaklaşım, B bölümü analistinin yönetiminde Claude (Anthropic) ve Gemini (Google) ile uygulandı.",
 "veri": " B bölümünün ön kaydı, sapma kaydı, SHA-256 listesiyle kilitli kodu ve bütün sonuç dosyaları istek üzerine sorumlu yazardan sağlanır.",
 "H4": "422 serideki altı yıllık değişimlerde tüm dönem sabitli %95 aralıkları %97,4 kapsadı (önceden belirlenen %90–98), ancak %50 aralıkları %67,8 kapsadı (%42–58; desteklenmedi) (Ek Şekil S1).",
 "H1": "Kör olmayan analizlerde (Ek Tablo S7) 2017 sonrası β alt kümelere ve tanımlara göre 1,64 ile 2,54 arasında değişti ve hiçbir modelde aralığı 1’i içermedi.",
 "H5_isaret": "(beklenen 0,66);",
 "H5_yeni": "Gözlenen bir yıllık değişimler kısmen geri döndü: ilk aşamada ardışık değişimlerin korelasyonu −0,26 (%95 GA: −0,31 ile −0,18), kalıcılık katsayısı 0,41 (0,28–0,56) idi (örneklemeyi aşan değişkenliğin tamamı kalıcı olsaydı beklenen 0,51); 2017–2023 içinde katsayı 0,51 (0,35–0,72) idi (beklenen 0,66; Ek Tablo S5);",
 "baslik": "Doğrulama ülkelerinde tekrar ve ön kayıtlı hipotezler",
 "B": ("Kilitli sekiz kuraldan beşi 15 doğrulama ülkesinde sağlandı (Ek Tablo S10). Binom %95 aralıkları değişimlerin %65,6 kadarını kapsadı (%95 GA: 59,2–72,6). "
       "Aralık kapsaması düşük dirençte yüksek dirençtekinden 3,3 yüzde puanı fazlaydı (1,3–5,3) ve β 2017 öncesinde 1,12 iken sonrasında 1,90 oldu (fark 0,77; %95 GA: 0,05–1,59). "
       "Değişimlerin korelasyonu tür içinde 0,52, türler arasında 0,03 idi; eğilimler serilerin %58,2 kadarında uydu (beklenen %50,7). "
       "Üç kural sağlanmadı: durum-uzay modelinin %95 aralıkları %98,7 kapsadı (hedef %93–97); keşif ülkelerinin sabitleriyle ölçünlenmiş değişimlerin standart sapması 0,82 idi (hedef 0,85–1,20) ve %95 aralıkları %97,3 kapsadı; orta direnç bandında 2017 sonrası ek hata anlamlı değildi (tek yönlü p = 0,076). "
       "Körlük açıldıktan sonra yapılan bir post hoc analizde doğrulama ülkeleri, kendi 2011–2016 yıllarından kestirilen sabitlerle ana analizdeki gibi 0,99 standart sapma ve %95,3 kapsama verdi (*S. pneumoniae* dışarıda: sabiti kestirilemedi). "
       "Rastgele 200 adet 15/15 bölünmede yarılar arasında aktarılan sabitler ortalama 1,01 standart sapma verdi (%5–95 yüzdelik: 0,84–1,17); önceden belirlenen bölünme en düşük %4 içindeydi (Ek Metin S4)."),
 "HYP": ("Dondurulan durum-uzay modeli 2017 sonrasında bozulmadı: ön kayıtlı kırılma sınaması 2019 ve 2020’de anlamlı değildi (Holm düzeltmeli p = 0,10 ve 0,49) ve %95 aralıkları 2019’dan itibaren değerlerin %97,6 kadarını kapsadı. "
         "2020 standart değişikliğine ilişkin hipotez körlük açılmadan önce keşifsel statüye alınmıştı; çünkü benzetimde, değişiklik pandemiyle çakıştığında, sınaması doğru bir sıfır hipotezini veri kümelerinin %20–56 kadarında reddetti. "
         "Ölçünlenmiş hatanın karesinde artış bulunmadı (−0,03; %95 GA: −0,26 ile 0,20) ve direncin logiti hipotezin tersi yönde kaydı (−0,14; −0,22 ile −0,06; olasılık oranı 0,87); dengeli panelde ve bileşim kovaryatlarıyla da sonuç aynı yöndeydi. "
         "Pandemi etkisinin ulusal aşırı ölümle ölçeklendiği bir model aynı kestirimleri verdi (−0,02 ve −0,14); sekiz plasebo kontrolünden biri de sıfırı dışladı, bu nedenle kayma yalnız standart değişikliğine bağlanamaz (keşifsel). "
         "İlk yılı pandemiden önceye düşen 2019 karbapenem kohortunda iki kestirim de anlamlı değildi (+0,08 ve −0,10). "
         "Değişkenliğin ulusal aşırı ölümle arttığına ilişkin ön kayıtlı sınama desteklenmedi (Holm düzeltmeli p, ölçünlenmiş hatanın karesi için 1,00, logit için 0,44). "
         "Ülkelerin ortak yörüngeden ayrıştığı gösterilemedi: ayrışmasız benzetilmiş 1.600 veri kümesiyle ayarlanan olabilirlik oranı sınaması 0,65 Monte Carlo p değeri verdi; oysa pratik eşiğiyle birlikte asimptotik sınama, benzetilmiş her veri kümesinde ayrışma işareti verirdi. "
         "Beş birincil sınamanın hiçbiri Holm düzeltmesinden sonra anlamlı değildi (Ek Tablo S11)."),
 "C_capa": "ülkeler ortalaması çıkarıldığında β farkı 1,14 değerinden 0,86 değerine indi.",
 "C": " 15 doğrulama ülkesinde de β 2017 sonrasında yükseldi; ancak daha az (1,14’e karşı 0,77) ve geniş bir aralıkla.",
 "E_eski": "Florokinolon ve aminoglikozit sınır değerlerindeki revizyonlar [20,21] katkıda bulunmuş olabilir: β bu iki sınıfta daha çok, ancak diğerlerinde de yükseldi.",
 "E": ("Florokinolon ve aminoglikozit sınır değerlerindeki revizyonlar [20,21] katkıda bulunmuş olabilir (β bu iki sınıfta daha çok, ancak diğerlerinde de yükseldi); 2020’de bu revizyonlar pandemiyle çakıştı. "
       "Veri açılmadan önce yapılan benzetim, böyle bir değişikliğin sınamasının o koşulda doğru bir sıfır hipotezini veri kümelerinin %5 yerine %20–56 kadarında reddettiğini gösterdi; bu nedenle iki etki, eski ve yeni sınır değerlerle bir süre paralel raporlama, alttaki ölçümlerin (minimum inhibitör konsantrasyonları, zon çapları) saklanması ya da ülkeler arasında kademeli uygulama olmadan ayrıştırılamaz."),
 "D": ("Doğrulama ülkelerinde, değişkenliğin 2020–2021’deki ulusal aşırı ölümle arttığına ilişkin önceden belirlenmiş sınama desteklenmedi: aşırı ölümdeki her 10 yüzde puanı için ölçünlenmiş hatanın karesi −0,15 (%95 GA: −0,35 ile 0,04) değişti, direncin olasılığı 1,05 (0,97–1,15) katına çıktı. "
       "İkincil analizlerde (Benjamini–Hochberg, 12 sınama; Ek Tablo S12) direnç, aşırı ölümle hastane kaynaklı patojenlerde diğerlerinden daha çok arttı (10 yüzde puanı başına olasılık oranı 1,06; %95 GA: 1,02–1,09; q = 0,016; iki başka sınıflamada da benzer) ve ölçünlenmiş hatanın karesi 2020–2021’de bütün ülkelerde daha yüksekti (q = 0,016). "
       "Bu sonuçlar pandeminin bir etkisiyle uyumludur, ama onu kanıtlamaz: ikincil aile körlük açıldıktan sonra tanımlandı, GLASS’taki önceden belirlenmiş tekrar belirsiz sonuçlandı ve raporlamadaki değişiklikler dışlanmadı."),
 "KRIZ": ("Pandeminin yükü sonradan, direnç verisinin dışındaki kaynaklardan kurulmak zorunda kalındı. Sürveyans verisi, ülke ve dönem bazında ve standart tanımlarla, kayıt anında üç tür bağlam bilgisini taşısaydı bu tür etkiler doğrudan ölçülebilirdi: krizin başlangıcı ve bitişi; şiddetinin sürekli bir ölçüsü; ve sürveyans sürecinin kendisindeki değişiklikler (test hacmi, raporlayan laboratuvar sayısı, hasta karışımı ve yeni sınır değerlerin yürürlük tarihleri). "
          "Bağlam bilgisi tek başına, aynı anda ve aynı gruplarda gerçekleşen bir krizi bir standart değişikliğinden ayıramaz; paralel raporlama ve kademeli uygulamanın yerine değil, yanına konur."),
 "sinir": (" Fazla değişkenlik ülkeler arasında birkaç kat farklıydı; bu nedenle havuzlanmış sabitler bazı ülkelerde temkinli, bazılarında dar aralıklar verir. "
           "B bölümünde ön kayıtlı çoklu evren analizi (179 belirtim) yapılmadı; sağlamlık yalnız önceden belirlenmiş duyarlılık analizleriyle (dengeli panel, bileşim kovaryatları, raporlama olaylı ülke–yılların dışarıda bırakılması, bir ülkenin dışarıda bırakılması, Callaway–Sant’Anna kestiricisi ve ülkelerin eşit ağırlıklandırılması) değerlendirildi."),
 "sonuc": " Kriz ve ölçüm koşullarının veriyle birlikte kaydedilmesi, gelecekteki krizlerin etkisini sonradan kurulan değil, doğrudan ölçülen bir büyüklüğe dönüştürür.",
 "ek_liste": " B bölümü için: Ek Yöntem S8 (tasarım, model ve sınamalar); Ek Tablo S10 (doğrulama ülkelerinde tekrar kuralları), S11 (ön kayıtlı hipotezler), S12 (ikincil aile), S13 (benzetim: I. tip hata ve güç) ve S14 (ön kayıttan sapmalar); Ek Metin S4 (körlük sonrası analizler) ve S5 (A bölümünün bağımsız yeniden hesabı).",
 "S8_baslik": "S8. B bölümü: doğrulama ülkeleri, durum-uzay modeli ve ön kayıtlı sınamalar",
 "S8": [
  ("Tasarım ve körlük. B bölümü, analisti doğrulama ülkelerinin ya da 2016 sonrasındaki herhangi bir yılın direnç değerini görmeden önce ön kayda alındı (sürüm 1.0, 10 Aralık 2026’da kilitlendi). "
   "Dışa aktarımda EARS-Net verisi olan 31 ülke sabit bir tohumla, bölge ve büyüklüğe göre tabakalanarak 15 keşif ve 15 doğrulama ülkesine bölündü; Lihtenştayn (veri yalnız 2022–2025) bölmenin dışında kaldı, Birleşik Krallık (2019 sonrasında veri yok) keşif yarısına atandı. "
   "Analist bütün ülkelerin yapısal bilgisini (izolat sayıları, kapsam, metaveri), keşif ülkelerinin 2000–2016 direnç değerlerini ve A bölümünün sonuçlarını metin düzeyinde gördü. "
   "Bütün analiz kodu, doğrulama verisi açılmadan önce, 17 Aralık 2026’da SHA-256 özetleriyle kilitlendi. Ön kayıttan sapmalar, etkiledikleri analizlerden önce gerekçe ve tarihleriyle kaydedildi (Ek Tablo S14)."),
  ("Temel model. s serisinde ve t yılında dirençli sayısı R, logit⁻¹(θ_st) olasılıklı binom dağılır; θ_st = μ_st + ε_st, burada ε Student-t dağılımlı geçici hatadır; μ_st = μ_s,t−1 + δ_s + η_st, burada η normal dağılımlı kalıcı yenilik, δ_s ise tür, ülke ve seri bileşenli eğilimdir. "
   "η ve ε’nin varyansları her tür–antimikrobiyal grubu için toplam oynaklık S_g ve kalıcı pay ρ_g ile parametrelendirilir ve gruplar arasında kısmen havuzlanır. "
   "Model Stan’de (dört zincir; R̂ < 1,01, etkin örneklem büyüklüğü > 400, ıraksayan geçiş yok) keşif ülkelerinin 2005–2014 verisiyle kestirildi ve donduruldu. Keşif ülkelerinde 2015–2016 için önceden belirlenmiş bir sınavı geçti: raporlama olayı olmayan 589 hücrede %95 öngörü aralıkları %95,1 kapsadı ve ölçünlenmiş hatanın karesinin ortalaması 1,11 idi. "
   "Doğrulama serileri için bir adım ileri öngörü dağılımları parçacık süzgeciyle elde edildi (200 sonsal çekiliş × 1.000 parçacık). Ölçünlenmiş hata ampirik logit ölçeğinde z = (y − E ỹ)/SS ỹ, y = logit((R + 0,5)/(N + 1)) olarak hesaplanır; model kalibre ise E z² = 1’dir ve %95 aralıklar %95 kapsar."),
  ("Hipotezler ve sınamalar. H_A (ön koşul: model bozuldu mu?): T = 2019 ve T = 2020’de z²’de basamak için panel Chow sınaması, tek yönlü, iki T arasında Holm düzeltmeli; bozulma için Holm düzeltmeli p < 0,05 ve T sonrası kapsamanın %93’ün altında olması gerekiyordu. "
   "H1 (2020 standart değişikliği): Sun ve Abraham olay çalışması kestiricisi; ülke × yıl sabit etkileri, 2020–2021’de hastane kaynaklı patojenler için bir terim ve log N ile, z² ve logit için (kesinlik ağırlıklı). Destek için beş koşul gerekiyordu: Holm düzeltmeli p < 0,05, öncül eğilimin iki tek yönlü sınamayla eşdeğerliği (z² için ±0,17, logit için ±0,31), plasebo sınamaları, dengeli panel ve bileşim kovaryatları. "
   "H2 (pandemi): z² ve logitin 2020–2021 ulusal aşırı ölümüne (Eurostat) doz–yanıtı; yıl sabit etkileri, 2022 için ayrı bir terim ve log N ile. "
   "H3 (ayrışma): grup × yıl sabit etkili ve 2016 sonrası seriye özgü rastgele eğimli binom genelleştirilmiş doğrusal karma model; eğim varyansının olabilirlik oranı sınaması, ayrışmasız benzetilmiş veri kümelerinden elde edilen Monte Carlo p değeriyle (sekiz benzetim koşulunun en büyük p’si) ve eğim standart sapmasının sıfır ortancasını aşan kısmının sekiz katı için 0,1 logitlik pratik eşikle. "
   "H_D (bileşim, rakip açıklama): her etki dengeli panelde ve bileşim kovaryatlarıyla yeniden kestirildi. "
   "Standart hatalar ülke düzeyinde, CR2 düzeltmeli ve Satterthwaite serbestlik dereceli küme sağlam hatalardı. Birincil aile (iki yanıt için H1 ve H2, ve H3) α = 0,05’te Holm yöntemiyle düzeltildi; tekrar kuralları (Ek Tablo S10) bu ailenin dışında ayrı bir aile oluşturur."),
  ("Körlük açılmadan önce benzetim. I. tip hata ve güç, keşif verisinden benzetimle kestirildi. Dört koşulda (düşük ya da yüksek aşırı yayılım × 15 ya da 30 ülke) sentetik eğitim verilerine Stan yeniden uyarlandı (140 yakınsayan uyum); her uyumdan sentetik gelecekler çekildi (koşul başına 1.000 dal, uyum başına 20–46) ve her biri 24 senaryoda analiz edildi (standart değişikliği yok, küçük ya da orta; pandemi var ya da yok; bileşim olayları var ya da yok; ortak ya da kademeli zamanlama); toplam 96.000 veri kümesi analiz edildi. "
   "H3 ayrıca, ayrışmasız sekiz koşulda 200’er veri kümesiyle (1.600) benzetildi. Yazılım: R 4.5.1, CmdStan 2.40.0, fixest 0.13.2, clubSandwich 0.6.1, did 2.1.2 ve glmmTMB 1.1.15.2."),
 ],
 "TAB": [
  ("**Ek Tablo S10. A bölümünün tekrar kurallarının 15 doğrulama ülkesine bir kez uygulanması (B bölümü).** Kurallar ve eşikler körlük açılmadan önce, A bölümünün toplu sonuçları bilinerek sabitlendi.",
   ["Kural", "Eşik", "Doğrulama ülkeleri (%95 GA)", "Keşif ülkeleri", "Sağlandı (doğrulama)"],
   [["K1 Durum-uzay modeli, %95 aralıkların kapsaması, 2015–2016 (raporlama olayı olmayan hücreler)", "%93–97 (eşdeğerlik)", "%98,7 (98,2–99,2)", "%95,1", "Hayır"],
    ["K2 Binom %95 aralıkları, kapsama", "< %75", "%65,6 (59,2–72,6)", "%65,8", "Evet"],
    ["K3 Keşif ülkelerinin sabitleriyle yalın model, 2011–2016: ölçünlenmiş değişimlerin SS’si; kapsama", "SS 0,85–1,20; kapsama %91–97", "SS 0,82 (0,72–0,93); %97,3", "SS 1,02; %94,1", "Hayır"],
    ["K4a Düşük eksi yüksek dirençte kapsama", "> 0, GA 0’ı dışlar", "0,033 (0,013–0,053)", "0,054", "Evet"],
    ["K4b 2017 sonrası eksi öncesi β", "≥ 0,5, GA 0’ı dışlar", "0,77 (0,05–1,59); 1,12 → 1,90", "1,01; 0,83 → 1,84", "Evet"],
    ["K4c Orta bantta 2017 sonrası ek hata (durum-uzay modeli)", "θ > 0, tek yönlü %5", "0,25 (−0,04 ile 0,54); p = 0,076", "1,00 (−0,51 ile 2,50)", "Hayır"],
    ["K5 Değişimlerin tür içi / türler arası korelasyonu (havuzlanmış)", "≥ 0,35 / ≤ 0,15", "0,52 (0,28–0,62) / 0,03", "0,76 / 0,14", "Evet"],
    ["K6 2013–2017’de anlamlı eğilimden sonra 2022’ye aynı yön", "≤ %62", "%58,2 (49,1–65,9); beklenen %50,7", "%52,6", "Evet"]],
   [3.2, 1.7, 2.0, 1.4, 0.9],
   "GA: güven aralığı; SS: standart sapma. Sekiz kuraldan beşi sağlandı. Keşif değerleri karşılaştırma içindir; karar doğrulama ülkelerinde verilir."),
  ("**Ek Tablo S11. B bölümünün ön kayıtlı hipotezleri, 15 doğrulama ülkesi, 2015–2025.**",
   ["Hipotez", "Karar kuralı (ön kayıtlı)", "Sonuç", "Holm düzeltmeli p", "Karar"],
   [["H_A Modelin bozulması (ön koşul)", "T = 2019 ya da 2020’de z²’de basamak: Holm p < 0,05 ve T sonrası kapsama < %93", "2019: 0,070 (SH 0,040); 2020: 0,002 (SH 0,046); kapsama %97,6", "0,104; 0,487", "Bozulma gösterilemedi"],
    ["H1 Standart değişikliği, z² (keşifsel)", "Beş koşul (bkz. Ek Yöntem S8)", "ATT −0,030 (−0,259 ile 0,198); öncül eşdeğerlik gösterilemedi", "1,000", "Etki gösterilemedi"],
    ["H1 Standart değişikliği, logit (keşifsel)", "Beş koşul", "ATT −0,139 (−0,221 ile −0,058), hipotezin tersi yönde", "1,000", "Etki gösterilemedi; ters yönde kayma"],
    ["H2 Pandemi, z²", "β > 0 ve Holm p < 0,05; geri dönüş; dengeli panel ve bileşim", "10 yp başına −0,154 (−0,348 ile 0,040)", "1,000", "Etki gösterilemedi"],
    ["H2 Pandemi, logit", "Yukarıdaki gibi", "10 yp başına OO 1,053 (0,968–1,146)", "0,438", "Etki gösterilemedi"],
    ["H3 Ayrışma", "Monte Carlo p < 0,05 (Holm) ve 8 × fazla eğim SS’si ≥ 0,1", "LR 1.855,9; Monte Carlo p 0,647; eğim SS’si 0,078, fazlası 0", "1,000", "Ayrışma gösterilemedi"],
    ["H_D Bileşim", "Etkinin GA’sı dengeli panelde ve kovaryatlarla 0’ı dışlar", "H1 logit kayması bileşimle açıklanmıyor; diğer kestirimler karışık", "—", "—"],
    ["GLASS tekrarı (Avrupa dışı; kendi ailesi)", "Dört sınıf: tuttu … tutmadı", "H2: β 0,168 (SH 0,084), p = 0,030; kaynak × etki etkileşimi p = 0,040", "0,030", "Belirsiz"]],
   [1.8, 2.2, 2.6, 1.0, 1.6],
   "ATT: etkilenenlerde ortalama etki; LR: olabilirlik oranı; OO: olasılık oranı; SH: standart hata; yp: aşırı ölümde yüzde puanı. Sınamalar tek yönlüdür; hipotezin tersi yöndeki bir kestirim 1’e yakın p verir. Birincil Holm ailesinde beş sınama vardır (iki yanıt için H1 ve H2, ve H3)."),
  ("**Ek Tablo S12. B bölümünün ikincil ailesi (Benjamini–Hochberg, 12 sınama).** Aile körlük açıldıktan sonra, p değerlerine bakılmadan tanımlandı.",
   ["Hipotez", "Karşılaştırma", "Yanıt", "Kestirim", "p", "q"],
   [["H2", "2020–2021 ortak nabzı (kesintili zaman serisi)", "z²", "0,220", "0,003", "0,016"],
    ["H2", "Hastane kaynaklı eksi diğer patojenler, ağırlıksız sınıflama", "logit", "0,0059", "0,004", "0,016"],
    ["H2", "Hastane kaynaklı eksi diğer patojenler", "logit", "0,0055", "0,004", "0,016"],
    ["H2", "Hastane kaynaklı eksi diğer, doğrudan eşleşen 21 grup", "logit", "0,0078", "0,012", "0,037"],
    ["H2", "Hastane kaynaklı eksi diğer, ağırlıksız sınıflama", "z²", "0,0090", "0,232", "0,557"],
    ["H1 (keşifsel)", "ATT, 2019 kohortu", "z²", "0,084", "0,313", "0,557"],
    ["H2", "Hastane kaynaklı eksi diğer, doğrudan eşleşen 21 grup", "z²", "0,0058", "0,325", "0,557"],
    ["H1 (keşifsel)", "ATT, 2020 kohortu", "z²", "−0,170", "0,773", "0,999"],
    ["H1 (keşifsel)", "ATT, 2019 kohortu", "logit", "−0,096", "0,825", "0,999"],
    ["H2", "Hastane kaynaklı eksi diğer patojenler", "z²", "−0,016", "0,947", "0,999"],
    ["H1 (keşifsel)", "ATT, 2020 kohortu", "logit", "−0,149", "0,996", "0,999"],
    ["H2", "2020–2021 ortak nabzı (kesintili zaman serisi)", "logit", "−0,069", "0,999", "0,999"]],
   [1.3, 3.6, 0.9, 1.0, 0.8, 0.8],
   "Hastane karşılaştırmalarının kestirimleri aşırı ölümün yüzde puanı başınadır (10 puan başına olasılık oranı: 1,06; %95 GA: 1,02–1,09). p: tek yönlü; q: Benjamini–Hochberg düzeltmeli."),
  ("**Ek Tablo S13. Körlük açılmadan önce benzetim: B bölümü sınamalarının I. tip hatası ve gücü.**",
   ["Sınama", "I. tip hata, 15 ülke (%)", "I. tip hata, 30 ülke (%)", "Pandemide yanlış alarm, 15 / 30 ülke (%)", "Güç, 15 ülke (α = 0,01)"],
   [["H_A (Holm ve kapsama < %93)", "0,0–5,6", "0,0–6,6", "—", "—"],
    ["H1, z²", "7,0–11,6", "7,2–9,9", "37,9 / 55,8", "0,34 (küçük etki)"],
    ["H1, logit", "5,9–8,3", "5,4–8,0", "20,3 / 27,5", "0,92 (orta etki)"],
    ["H2, z²", "2,1–5,1", "3,4–5,1", "—", "0,71"],
    ["H2, logit", "3,1–5,1", "3,2–6,1", "—", "0,89"],
    ["Beş sınamalı Holm ailesi (aile hata oranı)", "3,6–5,6", "3,7–5,5", "—", "—"]],
   [2.6, 1.5, 1.5, 1.8, 1.6],
   "I. tip hata, standart değişikliği ve pandemi olmayan hücrelerde α = 0,05 içindir; aralıklar düşük ya da yüksek aşırı yayılım ve bileşim olayı olan ya da olmayan hücreler üzerindendir, hücre başına 1.000 dal (Monte Carlo bandı yaklaşık %3,6–6,4). H_A kuralı bileşim olayı yokken hiç tetiklenmedi, çünkü kapsama %93’ün altına inmedi. Pandemide yanlış alarm, pandemi olup standart değişikliği olmayan hücrelerin ortalamasıdır; H1’i keşifsel statüye alan ön kayıtlı kuralı tetikledi."),
  ("**Ek Tablo S14. B bölümünün ön kaydından sapmalar.** Hepsi gerekçe ve tarihleriyle kaydedildi; post hoc olarak işaretlenenler körlük açıldıktan sonra yapıldı.",
   ["Kod", "Tarih (2026)", "Sapma", "Gerekçe"],
   [["S-06", "11 Ara", "Temel modelin varyans hiyerarşisi toplam oynaklık ve kalıcı pay olarak yeniden parametrelendirildi", "Önceden belirlenen hiyerarşi eğitim verisinde yakınsamadı (iki modlu sonsal)"],
    ["S-07", "11 Ara", "Model sınavı, raporlama olaylı ülke–yılların dışarıda olduğu sürümle karara bağlandı; iki sürüm de raporlandı", "Önceden belirlenen sürüm dört ölçütten üçünü sağladı; aşırı kapsama yönünde kaldı"],
    ["S-08", "11–13 Ara", "Tek dondurulmuş model ve ayrı kalibrasyon yerine dallanmalı benzetim (her sentetik eğitim verisine Stan yeniden uyarlandı)", "Hesap yapılabilirliği; kestirim belirsizliği her hücreye taşınır"],
    ["S-09", "12–17 Ara", "H3 kararı benzetimle ayarlandı (Monte Carlo p, fazla eğim SS’si); tek tek seri işaretleri keşifsel raporlandı", "Asimptotik sınama ve eşik, ayrışmasız her benzetilmiş veri kümesinde ayrışma işareti verdi"],
    ["S-10", "16 Ara", "Benzetim 200 Stan uyumunun 140’ında kapatıldı; koşul başına 1.000 dal", "Uyumlar yakınsama eşiklerinde takıldı; tamamlanan ve durdurulan veri kümeleri farklı değildi"],
    ["S-11", "16 Ara", "H1 keşifsel statüye alındı; pandemi yoğunluklu model duyarlılık analizi olarak kilitlendi", "Ön kayıtlı L-01 kuralı: benzetimde pandemili hücrelerde H1’in yanlış alarmı %20–56"],
    ["S-13", "17 Ara", "H1’in plasebo koşulu sekiz kontrolün her birine ayrı uygulandı", "Önceden belirlenen kontrol ortalaması tanım gereği sıfırdır"],
    ["S-14", "17 Ara", "Çoklu evren analizi (179 belirtim) yapılmadı", "Karar körlük açılmadan önce verildi; sonuçlar sağlamlık etiketi taşımaz"],
    ["S-15", "17 Ara", "İkincil analizler yalnız doğrulayıcı hipotezler (H_A, H2) için yazıldı", "Karar körlük açılmadan önce verildi"],
    ["S-16, S-17", "17 Ara", "SHA-256 ile kod kilidi; körlüğün açılması", "—"],
    ["S-18", "17 Ara", "H3 modelinin yineleme sınırları 5.000’e çıkarıldı", "Yakınsama uyarıları; sonuç değişmedi"],
    ["S-20", "17 Ara", "Doğrulama serilerinin eğilimi kendi 2005–2016 verisinden çekildi (post hoc)", "z değerlerinin eğilim önseline duyarlılığı; hiçbir karar değişmedi"],
    ["S-21", "17 Ara", "12 ikincil sınamanın Benjamini–Hochberg düzeltmesi (post hoc)", "İkincil sonuçların çokluğu"],
    ["S-22, S-23", "17 Ara", "Sabitlerin aktarımı ve saptanabilir en küçük etki (post hoc), R’de bağımsız olarak yeniden üretildi", "Sağlanmayan K3 kuralının ve sıfır sonuçların yorumu"],
    ["S-24", "17 Ara", "A bölümünün 34 sayısının bağımsız yeniden hesabı", "A bölümünün planlı denetimi (Ek Metin S5)"]],
   [0.9, 1.0, 3.8, 3.3],
   "Kodlar B bölümünün sapma kaydına göndermedir (istek üzerine sağlanır)."),
 ],
 "T4": ("**Ek Metin S4. Körlük açıldıktan sonra yapılan analizler (B bölümü).** Bu analizler doğrulama verisi açıldıktan sonra tanımlandı ve keşifseldir. "
        "(i) Sabitlerin aktarımı: kendi 2011–2016 yıllarından kestirilen sabitlerle doğrulama ülkeleri, ölçünlenmiş değişimlerin standart sapması için 0,99 ve %95,3 kapsama verdi (*S. pneumoniae* dışarıda; sabiti doğrulama yarısında kestirilemedi); rastgele 200 adet 15/15 bölünmede yarılar arasında aktarılan sabitler ortalama 1,01 standart sapma verdi (%5–95 yüzdelik: 0,84–1,17) ve önceden belirlenen bölünme en düşük %4 içindeydi. "
        "(ii) Doğrulama serilerinin eğilimi: her doğrulama serisinin eğilimi önsel yerine kendi 2005–2016 verisinden çekildiğinde ölçünlenmiş hatanın karesinin ortalaması 2015–2016’da 0,806’dan 0,790’a, sınama döneminde 0,937’den 0,936’ya değişti; hiçbir karar değişmedi. "
        "(iii) Saptanabilir en küçük etkiler: 15 ülkeyle tasarım, ölçünlenmiş hatanın karesinde 0,32’lik bir artışı ya da aşırı ölümdeki 10 yüzde puanı başına 1,15’lik bir olasılık oranını %80 güçle (tek yönlü α = 0,01) saptayabiliyordu (α = 0,05’te 0,22 ve 1,10). "
        "(iv) Ayrışmanın büyüklüğü: sınırlanamadı. Seri eğimlerinin standart sapması (yılda 0,078 logit), ayrışmasız benzetilmiş 1.600 veri kümesinin hepsindekinden küçüktü (en küçüğü 0,086), yani benzetim modeli veriden daha oynaktı; olabilirlik oranı istatistiği sekiz benzetim koşulunun dördünde sıfır dağılımının 95. yüzdeliğini aştı ve önceden belirlenen temkinli kural en büyük Monte Carlo p’sini (0,65) kullanır. "
        "(v) Göreli doğruluk: Giacomini–Rossi istatistiği her yıl negatifti, yani dondurulan model son gözlenen değerden daha iyi öngördü; fark 2017–2022’de biten üç yıllık pencerelerde anlamlıydı."),
 "T5": ("**Ek Metin S5. A bölümünün bağımsız yeniden hesabı.** B bölümünün analisti A bölümünün 34 sayısını, önceden yazılmış toleranslara karşı, ayrı yazılmış kodla R’de resmî dosyadan yeniden hesapladı (korelasyonlar için ±0,01 toleransı kodda sabitlendi); 34 sayının hepsi tolerans içinde kaldı. "
        "A bölümünün koduna yalnız uyuşmazlıkları gidermek için bakıldı: analiz kümesi Kıbrıs’ı ve *S. pneumoniae*–penisilin grubunu dışarıda bırakır ve dondurulan sabitler yuvarlanmadan kullanıldı. "
        "Makaledeki β bootstrap aralıkları 200, 300 ve 2.000 yinelemeli koşulardan gelir; 2.000 yinelemeli ülke bootstrap’ıyla yeniden hesap 2017 öncesi için 0,58–1,30, 2017 sonrası için 1,71–2,42 ve fark için 0,71–1,58 verdi."),
}


# Temel halk sağlığı mesajı (17.12.2026, kullanıcı isteği: araştırmacının özetinden verinin desteklediği kısımlar;
# Rapor 7 "Araştırmacının özeti ve verinin karşılığı" diliyle). Desteklenmeyenler (ölçüm hatası, düzensiz raporlama
# açıklaması) eklenmedi.
C_EN["denetim_m"].update({11: "What have we learnt", 12: "What are the implications"})
C_TR["denetim_m"].update({11: "Bu çalışmadan ne öğrendik?", 12: "Bulgularınızın halk sağlığı"})
C_EN["phm2"] = (" In countries held out from the analysis, a model fixed on earlier years still held after 2017, through the pandemic. "
                "In secondary analyses resistance rose more with the burden of the pandemic in hospital bacteria, but the pre-specified test did not confirm a pandemic effect, "
                "and the effect of a 2020 change in laboratory standards could not be separated from it. No country was shown to drift away from the common European trend.")
C_EN["phm3"] = (" When a change in laboratory standards coincides with a crisis, the two effects cannot be told apart afterwards; reporting under old and new standards for a transition period, "
                "and recording crisis and reporting conditions with the data, would make them measurable.")
C_TR["phm2"] = (" Analize alınmayan ülkelerde, önceki yıllarla sabitlenen bir model pandemi dönemi de dahil 2017 sonrasında geçerliliğini korudu. "
                "İkincil analizlerde direnç, pandeminin yükü arttıkça hastane kaynaklı bakterilerde daha çok yükseldi; ancak önceden belirlenen sınama pandemi etkisini doğrulamadı "
                "ve 2020’deki laboratuvar standardı değişikliğinin etkisi pandeminkinden ayrılamadı. Ortak Avrupa eğiliminden ayrışan bir ülke gösterilemedi.")
C_TR["phm3"] = (" Laboratuvar standartlarındaki bir değişiklik bir krizle aynı zamana denk geldiğinde iki etki sonradan birbirinden ayrılamaz; bir geçiş döneminde eski ve yeni standartlarla "
                "birlikte raporlama yapılması ve kriz ile raporlama koşullarının veriyle birlikte kaydedilmesi bu etkileri ölçülebilir kılar.")

C_TR["ozet_sil"] = " Analiz kodu, yazarların denetiminde büyük bir dil modeliyle (Claude; Anthropic) yazıldı ve çalıştırıldı."

# ---------------------------------------------------------------- ORTAK İŞLEMLER
# Türkçe ve İngilizce kopyaların paragraf sırası birebir aynıdır (denetlenir).
YORUM = [
    (0, "K-6: Başlık iki bölümlü tasarımı (keşif + ön kayıtlı, analisti kör doğrulama) yansıtacak biçimde yazarca belirlenecek."),
    (6, "Özet bu sürümde değiştirilmedi (sözcük sınırı; yazar kararı). Revizyon planına göre eklenecekler: tasarım cümlesi ve B bölümünün sonuçları (Ek-1: sekiz kuraldan beşi sağlandı; H_A: bozulma gösterilemedi; H1–H3: etki gösterilemedi)."),
    (20, "Analiz kümesi (Ç-23): Kıbrıs ve S. pneumoniae–penisilin grubu dışarıda. Yöntem'de açıkça yazılması önerilir. B bölümü 31 ülke kullanır (Kıbrıs dahil; Lihtenştayn bölme dışı)."),
    (39, "β aralıkları farklı bootstrap koşularından geliyor: burada 200 yineleme (0,59–1,33), Bulgular'da 2.000 yineleme (0,56–1,28). Ç-23 önerisi: her yerde 2.000 yinelemeli aralıklar; Tablo 1'e not."),
    (11, "Temel halk sağlığı mesajı: eklenen cümleler B bölümünden (araştırmacının özeti, verinin desteklediği dille; desteklenmeyen 'ölçüm hatası' ve 'düzensiz raporlama' açıklamaları eklenmedi). Dergiye yüklenen sürümde bu yanıt 5 satıra kısaltılmıştı; yer sınırı için yazar kısaltmalı."),
    (36, "K-5: Araç beyanının kapsamı ve çerçevesi yazara aittir. Eklenen cümlede B bölümünde kullanılan modeller (Claude, Gemini) teyit edilmeli."),
]


def isle_makale(C, giris, cikis):
    M = docx.Document(GIRDI / giris)
    P = [p._p for p in M.paragraphs]
    txt = [p.text for p in M.paragraphs]
    for i, bas in C["denetim_m"].items():
        assert txt[i].startswith(bas), (giris, i, txt[i][:60])
    ST = {s.name: s.style_id for s in M.styles}
    BT, H3 = ST["Body Text"], ST["Heading 3"]
    for i, metin in YORUM:
        M.add_comment(runs=[M.paragraphs[i].runs[0]], text=metin, author=AUTH, initials=INIT)
    replace_par(P[32], C["H3"])
    after(P[32], new_par(BT, C["A"]))
    append_par(P[34], C["ist"])
    append_par(P[36], C["yz"])
    append_par(P[67], C["veri"])
    append_par(P[11], C["phm2"])
    append_par(P[12], C["phm3"])
    if "ozet_sil" in C:  # kullanıcı isteği (17.12.2026): Özet'teki araç cümlesi kaldırılır; tam beyan Yöntem'de kalır
        _ = _split_at(P[5], C["ozet_sil"]); del_run(_)
    replace_par(P[40], C["H4"])
    delete_par(P[41])
    replace_par(P[47], C["H1"])
    h5 = C.get("H5_eski")
    if h5 is None:  # eski metin, paragrafın başından işarete kadar
        t50 = txt[50]; h5 = t50[: t50.index(C["H5_isaret"]) + len(C["H5_isaret"])]
    replace_sub(P[50], h5, C["H5_yeni"])
    after(P[55], new_par(H3, C["baslik"]), new_par(BT, C["B"]), new_par(BT, C["HYP"]))
    insert_after_sub(P[58], C["C_capa"], C["C"])
    replace_sub(P[58], C["E_eski"], C["E"])
    after(P[58], new_par(BT, C["D"]), new_par(BT, C["KRIZ"]))
    append_par(P[61], C["sinir"])
    append_par(P[63], C["sonuc"])
    append_par(P[84], C["ek_liste"])
    M.save(CIKTI / cikis)


def isle_ek(C, giris, cikis):
    E = docx.Document(GIRDI / giris)
    Q = [p._p for p in E.paragraphs]
    et = [p.text for p in E.paragraphs]
    for i, bas in C["denetim_e"].items():
        assert et[i].startswith(bas), (giris, i, et[i][:60])
    EST = {s.name: s.style_id for s in E.styles}
    EBT, EH3 = EST["Body Text"], EST["Heading 3"]
    REF = E.tables[3]
    cur = after(Q[24], new_par(EH3, C["S8_baslik"]))
    for s in C["S8"]:
        cur = after(cur, new_par(EBT, s))
    cur = Q[39]
    for cap, head, rows, widths, note in C["TAB"]:
        cur = after(cur, new_par(EBT, cap))
        cur = after(cur, make_table(E, REF, head, rows, widths))
        cur = after(cur, new_par(EBT, note))
    after(Q[43], new_par(EBT, C["T4"]), new_par(EBT, C["T5"]))
    E.save(CIKTI / cikis)


# ---------------------------------------------------------------- ÇALIŞTIR
for C, mg, mc, eg, ec in [
    (C_EN, "Makale_EN_calisma_kopyasi.docx", "Makale_EN_BolumB_izli.docx", "Ek_Dosya_EN_calisma_kopyasi.docx", "Ek_Dosya_EN_BolumB_izli.docx"),
    (C_TR, "Makale_TR_inceleme_kopyasi.docx", "Makale_TR_BolumB_izli.docx", "Ek_Dosya_TR_inceleme_kopyasi.docx", "Ek_Dosya_TR_BolumB_izli.docx"),
]:
    isle_makale(C, mg, mc)
    isle_ek(C, eg, ec)
    print("yazıldı:", mc, ec)
