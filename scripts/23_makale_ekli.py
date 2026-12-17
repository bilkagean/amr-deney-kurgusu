# scripts/23_makale_ekli.py
# Makalenin (Bölüm A) İngilizce çalışma kopyasına ve ek dosyasına Bölüm B'nin sonuçlarını
# izlenen değişiklik (yazar: Bilgekaan Kaplan) olarak işler; yazara kalan kararları yorum olarak bırakır.
# Girdi : kaynak-paket/earsdeg/03_makale/{Makale,Ek_Dosya}_EN_calisma_kopyasi.docx (git dışı)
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


# ---------------------------------------------------------------- ANA METİN
M = docx.Document(GIRDI / "Makale_EN_calisma_kopyasi.docx")
P = [p._p for p in M.paragraphs]
txt = [p.text for p in M.paragraphs]
assert txt[32].startswith("Four further protocols") and txt[41].startswith("The external datasets")
assert txt[47].startswith("In the analyses that were not blind") and txt[50].startswith("Observed one-year")
assert txt[55].startswith("Of the 18 hypotheses") and txt[58].startswith("The proportionality")
assert txt[61].startswith("Strengths are") and txt[84].startswith("The supplement contains")
ST = {s.name: s.style_id for s in M.styles}
BT, H3 = ST["Body Text"], ST["Heading 3"]

# Yorumlar (mevcut metne bağlanır; değişiklik değil, yazar kararı)
YORUM = [
    (0, "K-6: Başlık iki bölümlü tasarımı (keşif + ön kayıtlı, analisti kör doğrulama) yansıtacak biçimde yazarca belirlenecek."),
    (6, "Özet bu sürümde değiştirilmedi (sözcük sınırı; yazar kararı). Revizyon planına göre eklenecekler: tasarım cümlesi ve B bölümünün sonuçları (Ek-1: sekiz kuraldan beşi sağlandı; H_A: bozulma gösterilemedi; H1–H3: etki gösterilemedi)."),
    (20, "Analiz kümesi (Ç-23): Kıbrıs ve S. pneumoniae–penisilin grubu dışarıda. Yöntem'de açıkça yazılması önerilir. B bölümü 31 ülke kullanır (Kıbrıs dahil; Lihtenştayn bölme dışı)."),
    (39, "β aralıkları farklı bootstrap koşularından geliyor: burada 200 yineleme (0,59–1,33), Bulgular'da 2.000 yineleme (0,56–1,28). Ç-23 önerisi: her yerde 2.000 yinelemeli aralıklar; Tablo 1'e not."),
    (36, "K-5: Araç beyanının kapsamı ve çerçevesi yazara aittir. Eklenen cümlede B bölümünde kullanılan modeller (Claude, Gemini) teyit edilmeli."),
]
for i, metin in YORUM:
    M.add_comment(runs=[M.paragraphs[i].runs[0]], text=metin, author=AUTH, initials=INIT)

# H3 (Rapor 7, H madde 3) + A (Yöntem, Pre-specification and stages sonuna)
replace_par(P[32], "Four further protocols were written with knowledge of the results and are not blind (Supplementary Table S2); one, on fluoroquinolones and aminoglycosides, is examined in a separate manuscript under review. In total, 15 protocols with 72 hypotheses or decision rules were time-stamped.")
A = ("**Replication in held-out countries.** Eight replication rules with thresholds were fixed in advance (Supplementary Table S10). "
     "For this part (part B), the countries with data in the training years were split 15/15 with a fixed seed: the 30 countries above with Cyprus added and Liechtenstein, which reported only from 2022, left out; the United Kingdom, without data after 2019, was assigned to the discovery half. "
     "Constants were estimated in one half and each rule was applied once to the other half. The rules were written with knowledge of the pooled results, so this is a replication under locked rules in held-out countries, not an independent blind validation. "
     "Pre-registered hypotheses on a structural break, the 2020 change in standards, the pandemic and divergence between countries were tested in the same held-out countries with a state-space model fitted to the discovery half in 2005–2014 and frozen. "
     "The analyst of part B did not see resistance values of the held-out countries, or of any country after 2016, until the analysis code had been locked (Supplementary Methods S8; Supplementary Table S11).")
after(P[32], new_par(BT, A))

# İstatistik analiz ve yapay zekâ beyanı, veri erişimi
append_par(P[34], " Part B was analysed in R 4.5.1 with CmdStan 2.40.0; its tests used cluster-robust standard errors with the CR2 correction and Satterthwaite degrees of freedom, and the five primary tests were adjusted by the Holm method (Supplementary Methods S8).")
append_par(P[36], " Part B used the same approach, with Claude (Anthropic) and Gemini (Google), under the direction of the part-B analyst.")
append_par(P[67], " For part B, the pre-registration, the deviation log, the locked code with its SHA-256 list and all result files are available from the corresponding author on request.")

# H4, H2 (silme), H1, H5
replace_par(P[40], "For six-year changes in 422 series, 95% intervals with whole-period constants covered 97.4% (pre-specified 90–98%), but 50% intervals covered 67.8% (42–58%; not supported) (Supplementary Figure S1).")
delete_par(P[41])
replace_par(P[47], "In analyses that were not blind (Supplementary Table S7), β after 2017 ranged from 1.64 to 2.54 across subsets and definitions, and in no model did its interval include 1.")
replace_sub(P[50],
    "Observed one-year changes partly reverted. In the first stage the correlation of successive one-year changes was −0.26 (95% CI: −0.31 to −0.18), the transient error was 1.4 (0.9–1.7) times its binomial expectation, and the persistence coefficient was 0.41 (0.28–0.56), against 0.51 expected if all variability beyond sampling persisted; it was 0.65 and 0.76 when at least 100 and 200 isolates were required in every year (exploratory). Within 2017–2023 the transient error was 0.81 (0.17–1.38) times binomial and the persistence coefficient 0.51 (0.35–0.72), against 0.66 expected;",
    "Observed one-year changes partly reverted: in the first stage the correlation of successive changes was −0.26 (95% CI: −0.31 to −0.18) and the persistence coefficient 0.41 (0.28–0.56), against 0.51 expected if all variability beyond sampling persisted; within 2017–2023 it was 0.51 (0.35–0.72) against 0.66 (Supplementary Table S5);")

# B + hipotezler (Bulgular, yeni alt başlık)
B = ("Five of eight locked rules were met in the 15 held-out countries (Supplementary Table S10). Binomial 95% intervals covered 65.6% of changes (95% CI: 59.2–72.6). "
     "Interval coverage was higher at low than at high resistance by 3.3 percentage points (1.3–5.3), and β rose from 1.12 before 2017 to 1.90 after (difference 0.77; 95% CI: 0.05–1.59). "
     "Correlations of changes were 0.52 within species and 0.03 between species, and trends agreed in 58.2% of series against 50.7% expected. "
     "Three rules were not met: the state-space model's 95% intervals covered 98.7% (target 93–97%); with constants from the discovery countries the standard deviation of standardised changes was 0.82 (target 0.85–1.20) and 95% intervals covered 97.3%; and the additional error after 2017 in the middle band of resistance was not significant (one-sided p = 0.076). "
     "In a post hoc analysis after unblinding, the held-out countries gave a standard deviation of 0.99 and 95.3% coverage with constants from their own years 2011–2016, as in the main analysis (*S. pneumoniae* excluded: its constant could not be estimated). "
     "Across 200 random 15/15 splits, constants transferred between halves gave a mean standard deviation of 1.01 (5th–95th percentile: 0.84–1.17); the pre-specified split was among the lowest 4% (Supplementary Text S4).")
HYP = ("The frozen state-space model did not deteriorate after 2017: the pre-registered break test was not significant at 2019 or 2020 (Holm-adjusted p = 0.10 and 0.49), and its 95% intervals covered 97.6% of values from 2019 onwards. "
       "The hypothesis on the 2020 change in standards had been reclassified as exploratory before unblinding, because in simulation its test rejected a true null hypothesis in 20–56% of datasets when the change coincided with the pandemic. "
       "No increase in the squared standardised error was found (−0.03; 95% CI: −0.26 to 0.20), and the logit of resistance shifted in the direction opposite to that hypothesised (−0.14; −0.22 to −0.06; odds ratio 0.87), also in a balanced panel and with composition covariates; "
       "a model in which the pandemic effect scaled with national excess mortality gave the same estimates (−0.02 and −0.14), and one of eight placebo controls also excluded zero, so the shift cannot be attributed to the change in standards alone (exploratory). "
       "In the 2019 carbapenem cohort, whose first year preceded the pandemic, neither estimate was significant (+0.08 and −0.10). "
       "The pre-specified test that variability rose with national excess mortality was not supported (Holm-adjusted p = 1.00 for the squared standardised error and 0.44 for the logit). "
       "Divergence of countries from the common trajectory was not shown: the likelihood-ratio test calibrated on 1,600 datasets simulated without divergence gave a Monte Carlo p of 0.65, whereas the asymptotic test with its practical threshold would have signalled divergence in every simulated dataset. "
       "None of the five primary tests was significant after Holm adjustment (Supplementary Table S11).")
after(P[55], new_par(H3, "Replication and pre-registered hypotheses in held-out countries"), new_par(BT, B), new_par(BT, HYP))

# Tartışma: C, E (+ not 43 madde 1 önerileri), D ve kriz etiketleme paragrafı
insert_after_sub(P[58], "removing the mean change over countries reduced the difference in β from 1.14 to 0.86.",
                 " In 15 held-out countries β again rose after 2017, though by less (0.77 against 1.14) and with a wide interval.")
replace_sub(P[58], "Revisions of clinical breakpoints for fluoroquinolones and aminoglycosides [20,21] may have contributed: β rose more in these two classes, but also in the others.",
            "Revisions of clinical breakpoints for fluoroquinolones and aminoglycosides [20,21] may have contributed (β rose more in these two classes, but also in the others); in 2020 they coincided with the pandemic, and simulation before the data were opened showed that a test of such a change then rejected a true null hypothesis in 20–56% of datasets instead of 5%, so the two effects cannot be separated without a period of parallel reporting under old and new breakpoints, storage of the underlying measurements (minimum inhibitory concentrations, zone diameters) or a staggered introduction across countries.")
D = ("In the held-out countries, the pre-specified test that variability rose with national excess mortality in 2020–2021 was not supported: per 10 percentage points of excess mortality, the squared standardised error changed by −0.15 (95% CI: −0.35 to 0.04) and the odds of resistance by a factor of 1.05 (0.97–1.15). "
     "In secondary analyses (Benjamini–Hochberg, 12 tests; Supplementary Table S12), resistance rose more with excess mortality in hospital-associated than in other pathogens (odds ratio 1.06 per 10 percentage points; 95% CI: 1.02–1.09; q = 0.016; similar under two other classifications), and the squared standardised error was higher in 2020–2021 in all countries (q = 0.016). "
     "These results are consistent with, but do not establish, an effect of the pandemic: the secondary family was defined after unblinding, the pre-specified replication in GLASS was inconclusive, and changes in reporting were not excluded.")
KRIZ = ("The burden of the pandemic had to be reconstructed afterwards from sources outside the resistance data. Surveillance data would allow such effects to be measured directly if they carried, by country and period and with standard definitions, three kinds of context recorded at the time: the start and end of a crisis; a continuous measure of its severity; and changes in the surveillance process itself (testing volume, number of reporting laboratories, case mix and the dates on which new breakpoints took effect). "
        "Context alone would not separate a crisis from a change in standards that occurs at the same time in the same groups; it complements, rather than replaces, parallel reporting and staggered introduction.")
after(P[58], new_par(BT, D), new_par(BT, KRIZ))

# Sınırlılıklar: F + çoklu evren (not 43 madde 6)
append_par(P[61], " Excess variability differed several-fold between countries, so pooled constants give conservative intervals in some countries and narrow ones in others. "
                  "In part B, the pre-registered multiverse analysis (179 specifications) was not performed; robustness was assessed only with the pre-specified sensitivity analyses (balanced panel, composition covariates, exclusion of country-years with reporting events, leaving out one country, the Callaway–Sant'Anna estimator and equal country weights).")
# Sonuç: not 43 madde 5
append_par(P[63], " Recording crisis and measurement conditions together with the data would turn the effect of future crises into a measured rather than a reconstructed quantity.")
# Ek içeriği
append_par(P[84], " For part B: Supplementary Methods S8 (design, model and tests); Supplementary Tables S10 (replication rules in held-out countries), S11 (pre-registered hypotheses), S12 (secondary family), S13 (simulation: type I error and power) and S14 (deviations from the pre-registration); and Supplementary Text S4 (post hoc analyses after unblinding) and S5 (independent recomputation of part A).")

M.save(CIKTI / "Makale_EN_BolumB_izli.docx")

# ---------------------------------------------------------------- EK DOSYA
E = docx.Document(GIRDI / "Ek_Dosya_EN_calisma_kopyasi.docx")
Q = [p._p for p in E.paragraphs]
et = [p.text for p in E.paragraphs]
assert et[22].startswith("S7.") and et[24].startswith("The first-stage analyses")
assert et[39].startswith("For the 561 series") and et[40] == "Supplementary text" and et[43].startswith("Supplementary Text S3")
EST = {s.name: s.style_id for s in E.styles}
EBT, EH3 = EST["Body Text"], EST["Heading 3"]
REF = E.tables[3]

S8 = [
    ("Design and blinding. Part B was pre-registered (version 1.0, locked on 10 December 2026) before its analyst saw any resistance value of the held-out countries or of any year after 2016. "
     "The 31 countries with EARS-Net data in the export were split with a fixed seed, stratified by region and size, into 15 discovery and 15 held-out countries; Liechtenstein (data only for 2022–2025) was outside the split and the United Kingdom (no data after 2019) was assigned to the discovery half. "
     "The analyst saw structural information for all countries (numbers of isolates, coverage, metadata), the resistance values of the discovery countries for 2000–2016 and the results of part A at the level of the text. "
     "All analysis code was locked with SHA-256 hashes on 17 December 2026, before the held-out data were opened. Deviations from the pre-registration were logged with their reasons and dates before the analyses they affected (Supplementary Table S14)."),
    ("Base model. The number resistant R in series s and year t is binomial with probability logit⁻¹(θ_st); θ_st = μ_st + ε_st, with a Student-t transient error ε; μ_st = μ_s,t−1 + δ_s + η_st, with a normal persistent innovation η and a drift δ_s with organism, country and series components. "
     "The variances of η and ε are parametrised for each organism–antimicrobial group by a total volatility S_g and a persistent share ρ_g, partially pooled across groups. "
     "The model was fitted in Stan (four chains; R̂ < 1.01, effective sample size > 400, no divergent transitions) to the discovery countries' data for 2005–2014 and frozen. It passed a pre-specified check on 2015–2016 in the discovery countries: in 589 cells without reporting events, 95% prediction intervals covered 95.1% and the mean squared standardised error was 1.11. "
     "For the held-out series, one-step-ahead predictive distributions were obtained with a particle filter (200 posterior draws × 1,000 particles). The standardised error is z = (y − E ỹ)/SD ỹ on the empirical logit scale, y = logit((R + 0.5)/(N + 1)); if the model is calibrated, E z² = 1 and 95% intervals cover 95%."),
    ("Hypotheses and tests. H_A (precondition: did the model deteriorate?): panel Chow test of z² for a step at T = 2019 and at T = 2020, one-sided, Holm-adjusted over the two values of T; deterioration required a Holm-adjusted p < 0.05 and coverage below 93% after T. "
     "H1 (2020 change in standards): event-study estimator of Sun and Abraham with country × year fixed effects, a term for hospital-associated pathogens in 2020–2021 and log N, for z² and for the logit (precision-weighted); support required five conditions (Holm-adjusted p < 0.05, pre-trend equivalence by two one-sided tests with margins ±0.17 for z² and ±0.31 for the logit, placebo tests, a balanced panel and composition covariates). "
     "H2 (pandemic): dose–response of z² and of the logit on national excess mortality in 2020–2021 (Eurostat), with year fixed effects, a separate term for 2022 and log N. "
     "H3 (divergence): binomial generalised linear mixed model with group × year fixed effects and series-specific random slopes after 2016; likelihood-ratio test of the slope variance with a Monte Carlo p-value from datasets simulated without divergence (largest p over eight simulation conditions) and a practical threshold of 0.1 logit for eight times the slope standard deviation in excess of the null median. "
     "H_D (composition, a competing explanation): every effect was re-estimated in a balanced panel and with composition covariates. "
     "Standard errors were cluster-robust by country with the CR2 correction and Satterthwaite degrees of freedom. The primary family (H1 and H2 for both responses, and H3) was adjusted by the Holm method at α = 0.05; the replication rules (Supplementary Table S10) form a separate family outside it."),
    ("Simulation before unblinding. Type I error and power were estimated by simulation from the discovery data. Synthetic training data in four conditions (low or high overdispersion × 15 or 30 countries) were refitted in Stan (140 converged fits); synthetic futures were drawn from each fit (1,000 branches per condition, 20–46 per fit) and each was analysed under 24 scenarios (change in standards none, small or moderate; pandemic yes or no; composition events yes or no; common or staggered timing), giving 96,000 analysed datasets. "
     "H3 was simulated separately in eight conditions without divergence × 200 datasets (1,600). Software: R 4.5.1, CmdStan 2.40.0, fixest 0.13.2, clubSandwich 0.6.1, did 2.1.2 and glmmTMB 1.1.15.2."),
]
cur = after(Q[24], new_par(EH3, "S8. Part B: held-out countries, state-space model and pre-registered tests"))
for s in S8:
    cur = after(cur, new_par(EBT, s))

# Ek tablolar S10–S14 (S9 bloğundan sonra, "Supplementary text" başlığından önce)
TAB = []
TAB.append(("**Supplementary Table S10. Replication rules of part A applied once in the 15 held-out countries (part B).** Rules and thresholds were fixed before unblinding, with knowledge of the pooled results of part A.",
    ["Rule", "Threshold", "Held-out countries (95% CI)", "Discovery countries", "Met (held-out)"],
    [["K1 State-space model, coverage of 95% intervals, 2015–2016 (cells without reporting events)", "93–97% (equivalence)", "98.7% (98.2–99.2)", "95.1%", "No"],
     ["K2 Binomial 95% intervals, coverage", "< 75%", "65.6% (59.2–72.6)", "65.8%", "Yes"],
     ["K3 Simple model with constants from the discovery countries, 2011–2016: SD of standardised changes; coverage", "SD 0.85–1.20; coverage 91–97%", "SD 0.82 (0.72–0.93); 97.3%", "SD 1.02; 94.1%", "No"],
     ["K4a Coverage at low minus high resistance", "> 0, CI excludes 0", "0.033 (0.013–0.053)", "0.054", "Yes"],
     ["K4b β after minus before 2017", "≥ 0.5, CI excludes 0", "0.77 (0.05–1.59); 1.12 → 1.90", "1.01; 0.83 → 1.84", "Yes"],
     ["K4c Additional error after 2017 in the middle band (state-space model)", "θ > 0, one-sided 5%", "0.25 (−0.04 to 0.54); p = 0.076", "1.00 (−0.51 to 2.50)", "No"],
     ["K5 Correlation of changes within / between species (pooled)", "≥ 0.35 / ≤ 0.15", "0.52 (0.28–0.62) / 0.03", "0.76 / 0.14", "Yes"],
     ["K6 Same direction to 2022 after a significant trend in 2013–2017", "≤ 62%", "58.2% (49.1–65.9); expected 50.7%", "52.6%", "Yes"]],
    [3.2, 1.7, 2.0, 1.4, 0.9],
    "CI: confidence interval; SD: standard deviation. Five of eight rules were met. Discovery values are shown for comparison; the decision uses the held-out countries."))
TAB.append(("**Supplementary Table S11. Pre-registered hypotheses of part B, 15 held-out countries, 2015–2025.**",
    ["Hypothesis", "Decision rule (pre-registered)", "Result", "Holm-adjusted p", "Conclusion"],
    [["H_A Model deterioration (precondition)", "Step in z² at T = 2019 or 2020: Holm p < 0.05 and coverage after T < 93%", "2019: 0.070 (SE 0.040); 2020: 0.002 (SE 0.046); coverage 97.6%", "0.104; 0.487", "Deterioration not shown"],
     ["H1 Change in standards, z² (exploratory)", "Five conditions (see Methods S8)", "ATT −0.030 (−0.259 to 0.198); pre-trend equivalence not shown", "1.000", "Effect not shown"],
     ["H1 Change in standards, logit (exploratory)", "Five conditions", "ATT −0.139 (−0.221 to −0.058), opposite to the hypothesised direction", "1.000", "Effect not shown; shift in the opposite direction"],
     ["H2 Pandemic, z²", "β > 0 with Holm p < 0.05; reversal; balanced panel and composition", "−0.154 per 10 pp (−0.348 to 0.040)", "1.000", "Effect not shown"],
     ["H2 Pandemic, logit", "As above", "OR 1.053 per 10 pp (0.968–1.146)", "0.438", "Effect not shown"],
     ["H3 Divergence", "Monte Carlo p < 0.05 (Holm) and 8 × excess slope SD ≥ 0.1", "LR 1,855.9; Monte Carlo p 0.647; slope SD 0.078, excess 0", "1.000", "Divergence not shown"],
     ["H_D Composition", "Effect CI excludes 0 in a balanced panel and with covariates", "H1 logit shift not explained by composition; other estimates mixed", "—", "—"],
     ["GLASS replication (outside Europe; own family)", "Four classes: replicated … not replicated", "H2: β 0.168 (SE 0.084), p = 0.030; source × effect interaction p = 0.040", "0.030", "Inconclusive"]],
    [1.8, 2.2, 2.6, 1.0, 1.6],
    "ATT: average treatment effect on the treated; LR: likelihood ratio; OR: odds ratio; pp: percentage points of excess mortality; SE: standard error. Tests are one-sided; an estimate opposite to the hypothesis gives p close to 1. The primary Holm family has five tests (H1 and H2 for both responses, H3)."))
TAB.append(("**Supplementary Table S12. Secondary family of part B (Benjamini–Hochberg, 12 tests).** The family was defined after unblinding, before its p-values were examined.",
    ["Hypothesis", "Contrast", "Response", "Estimate", "p", "q"],
    [["H2", "Common pulse in 2020–2021 (interrupted time series)", "z²", "0.220", "0.003", "0.016"],
     ["H2", "Hospital-associated minus other pathogens, unweighted classification", "logit", "0.0059", "0.004", "0.016"],
     ["H2", "Hospital-associated minus other pathogens", "logit", "0.0055", "0.004", "0.016"],
     ["H2", "Hospital-associated minus other, 21 directly matched groups", "logit", "0.0078", "0.012", "0.037"],
     ["H2", "Hospital-associated minus other, unweighted classification", "z²", "0.0090", "0.232", "0.557"],
     ["H1 (exploratory)", "ATT, 2019 cohort", "z²", "0.084", "0.313", "0.557"],
     ["H2", "Hospital-associated minus other, 21 directly matched groups", "z²", "0.0058", "0.325", "0.557"],
     ["H1 (exploratory)", "ATT, 2020 cohort", "z²", "−0.170", "0.773", "0.999"],
     ["H1 (exploratory)", "ATT, 2019 cohort", "logit", "−0.096", "0.825", "0.999"],
     ["H2", "Hospital-associated minus other pathogens", "z²", "−0.016", "0.947", "0.999"],
     ["H1 (exploratory)", "ATT, 2020 cohort", "logit", "−0.149", "0.996", "0.999"],
     ["H2", "Common pulse in 2020–2021 (interrupted time series)", "logit", "−0.069", "0.999", "0.999"]],
    [1.3, 3.6, 0.9, 1.0, 0.8, 0.8],
    "Estimates for the hospital contrasts are per percentage point of excess mortality (odds ratio per 10 points: 1.06; 95% CI: 1.02–1.09). p: one-sided; q: Benjamini–Hochberg adjusted."))
TAB.append(("**Supplementary Table S13. Simulation before unblinding: type I error and power of the tests of part B.**",
    ["Test", "Type I error, 15 countries (%)", "Type I error, 30 countries (%)", "False alarm with a pandemic, 15 / 30 countries (%)", "Power, 15 countries (α = 0.01)"],
    [["H_A (Holm and coverage < 93%)", "0.0–5.6", "0.0–6.6", "—", "—"],
     ["H1, z²", "7.0–11.6", "7.2–9.9", "37.9 / 55.8", "0.34 (small effect)"],
     ["H1, logit", "5.9–8.3", "5.4–8.0", "20.3 / 27.5", "0.92 (moderate effect)"],
     ["H2, z²", "2.1–5.1", "3.4–5.1", "—", "0.71"],
     ["H2, logit", "3.1–5.1", "3.2–6.1", "—", "0.89"],
     ["Holm family of five tests (family-wise error)", "3.6–5.6", "3.7–5.5", "—", "—"]],
    [2.6, 1.5, 1.5, 1.8, 1.6],
    "Type I error at α = 0.05 in cells without a change in standards or a pandemic; ranges over low or high overdispersion and with or without composition events, 1,000 branches per cell (Monte Carlo band about 3.6–6.4%). The H_A rule never fired without composition events because coverage did not fall below 93%. False alarms with a pandemic are means over cells with a pandemic and no change in standards; they triggered the pre-registered rule that reclassified H1 as exploratory."))
TAB.append(("**Supplementary Table S14. Deviations from the pre-registration of part B.** All were logged with reasons and dates; those marked post hoc were made after unblinding.",
    ["Code", "Date (2026)", "Deviation", "Reason"],
    [["S-06", "11 Dec", "Variance hierarchy of the base model reparametrised as total volatility and persistent share", "The pre-specified hierarchy did not converge (bimodal posterior) on the training data"],
     ["S-07", "11 Dec", "Model check decided on the version without reporting-event country-years; both versions reported", "The pre-specified version met three of four criteria, failing by over-coverage"],
     ["S-08", "11–13 Dec", "Branching simulation (Stan refitted to each synthetic training dataset) instead of one frozen model with separate calibration", "Computational feasibility; carries estimation uncertainty into every cell"],
     ["S-09", "12–17 Dec", "H3 decision calibrated by simulation (Monte Carlo p, excess slope SD); single-series flags reported as exploratory", "The asymptotic test and threshold signalled divergence in every simulated dataset without divergence"],
     ["S-10", "16 Dec", "Simulation closed at 140 of 200 Stan fits, 1,000 branches per condition", "Fits stalled at convergence thresholds; completed and stopped datasets did not differ"],
     ["S-11", "16 Dec", "H1 reclassified as exploratory; model with pandemic intensity locked as sensitivity analysis", "Pre-registered rule L-01: false alarms of H1 in simulated pandemic cells 20–56%"],
     ["S-13", "17 Dec", "Placebo condition of H1 applied to each of eight controls separately", "The pre-specified average of the controls is zero by construction"],
     ["S-14", "17 Dec", "Multiverse analysis (179 specifications) not performed", "Decision before unblinding; results carry no robustness label"],
     ["S-15", "17 Dec", "Secondary analyses written only for the confirmatory hypotheses (H_A, H2)", "Decision before unblinding"],
     ["S-16, S-17", "17 Dec", "Code lock with SHA-256 hashes; unblinding", "—"],
     ["S-18", "17 Dec", "Iteration limits of the H3 model raised to 5,000", "Convergence warnings; result unchanged"],
     ["S-20", "17 Dec", "Drift of held-out series drawn from their own 2005–2016 data (post hoc)", "Sensitivity of the z-scores to the drift prior; no decision changed"],
     ["S-21", "17 Dec", "Benjamini–Hochberg adjustment of 12 secondary tests (post hoc)", "Multiplicity of secondary results"],
     ["S-22, S-23", "17 Dec", "Transfer of constants and minimum detectable effects (post hoc), reproduced independently in R", "Interpretation of the failed rule K3 and of null results"],
     ["S-24", "17 Dec", "Independent recomputation of 34 numbers of part A", "Planned check of part A (Supplementary Text S5)"]],
    [0.9, 1.0, 3.8, 3.3],
    "Codes refer to the deviation log of part B (available on request)."))

cur = Q[39]
for cap, head, rows, widths, note in TAB:
    cp = new_par(EBT, cap)
    cur = after(cur, cp)
    tbl = make_table(E, REF, head, rows, widths)
    cur = after(cur, tbl)
    cur = after(cur, new_par(EBT, note))

T4 = ("**Supplementary Text S4. Post hoc analyses after unblinding (part B).** These analyses were defined after the held-out data had been opened and are exploratory. "
      "(i) Transfer of constants: with constants from their own years 2011–2016, the held-out countries gave a standard deviation of standardised changes of 0.99 and 95.3% coverage (*S. pneumoniae* excluded because its constant could not be estimated in the held-out half); across 200 random 15/15 splits, constants transferred between halves gave a mean standard deviation of 1.01 (5th–95th percentile: 0.84–1.17), and the pre-specified split was among the lowest 4%. "
      "(ii) Drift of held-out series: drawing the drift of each held-out series from its own 2005–2016 data instead of the prior changed the mean squared standardised error from 0.806 to 0.790 in 2015–2016 and from 0.937 to 0.936 in the test period; no decision changed. "
      "(iii) Minimum detectable effects: with 15 countries the design had 80% power (one-sided α = 0.01) to detect an increase of 0.32 in the squared standardised error or an odds ratio of 1.15 per 10 percentage points of excess mortality (0.22 and 1.10 at α = 0.05). "
      "(iv) Size of divergence: it could not be bounded. The standard deviation of series slopes (0.078 logit per year) was smaller than in all 1,600 datasets simulated without divergence (smallest 0.086), so the simulation model was more variable than the data; the likelihood-ratio statistic exceeded the 95th percentile of the null distribution in four of eight simulation conditions, and the pre-specified conservative rule uses the largest Monte Carlo p (0.65). "
      "(v) Relative accuracy: the Giacomini–Rossi statistic was negative in every year, that is, the frozen model predicted better than the last observed value, significantly in three-year windows ending in 2017–2022.")
T5 = ("**Supplementary Text S5. Independent recomputation of part A.** The analyst of part B recomputed 34 numbers of part A in R from the official export with separately written code, against tolerances written in advance (the tolerance for correlations, ±0.01, was set in the code); all 34 were within tolerance. "
      "The code of part A was consulted only to resolve discrepancies: the analysis set excludes Cyprus and the *S. pneumoniae*–penicillin group, and the frozen constants were used unrounded. "
      "The bootstrap intervals for β in the manuscript come from runs with 200, 300 and 2,000 replicates; with 2,000 country-bootstrap replicates the recomputation gave 0.58–1.30 before 2017, 1.71–2.42 after 2017 and 0.71–1.58 for the difference.")
after(Q[43], new_par(EBT, T4), new_par(EBT, T5))

E.save(CIKTI / "Ek_Dosya_EN_BolumB_izli.docx")
print("yazıldı:", CIKTI)
