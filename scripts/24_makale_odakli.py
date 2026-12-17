# -*- coding: utf-8 -*-
"""Makalenin B bölümü odaklı sürümü (notlar/48; kullanıcı kararları 17.12.2026).

Girdi : kaynak-paket/earsdeg/03_makale/Makale_{EN_calisma,TR_inceleme}_kopyasi.docx (biçim, tablolar, kaynakça)
        kaynak-paket/earsdeg/06_bolumB_ekli/Ek_Dosya_{EN,TR}_BolumB_izli.docx (ek dosya)
        kaynak-paket/earsdeg/07_bolumB_odakli/sekiller/{en,tr}/sekil{1..4}.png (scripts/24_makale_sekiller.R)
Çıktı : kaynak-paket/earsdeg/07_bolumB_odakli/
        Makale_{EN,TR}_BolumB_odakli_fosforlu.docx  (B bölümü kaynaklı metin sarı vurgulu)
        Makale_{EN,TR}_BolumB_odakli.docx           (vurgusuz)
        Ek_Dosya_{EN,TR}_BolumB_odakli_fosforlu.docx / Ek_Dosya_{EN,TR}_BolumB_odakli.docx
Hesap yok. Sayılar özgün makaleden (A) ve Rapor 6–7 / output/ dosyalarından (B); kaynakları 00_DEGISIKLIKLER.md'de.
Makale metni git dışında: kaynak-paket/earsdeg/07_bolumB_odakli/icerik_24.py.
Metin işaretleri: ==...== sarı vurgu (B bölümü), **...** kalın, *...* italik.
Kullanım: python scripts/24_makale_odakli.py <accept_changes.py yolu>
"""
import copy
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import docx
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm


KOK = Path(__file__).resolve().parent.parent
GIRDI = KOK / "kaynak-paket/earsdeg/03_makale"
EKLI = KOK / "kaynak-paket/earsdeg/06_bolumB_ekli"
CIKTI = KOK / "kaynak-paket/earsdeg/07_bolumB_odakli"
ACCEPT = sys.argv[1] if len(sys.argv) > 1 else None
# Makale metni git dışında tutulur (kullanıcı kararı 17.12.2026): kaynak-paket/earsdeg/07_bolumB_odakli/icerik_24.py
sys.path.insert(0, str(CIKTI))
from icerik_24 import EN, TR  # noqa: E402

ONCE = {qn("w:" + t) for t in (
    "rStyle rFonts b bCs i iCs caps smallCaps strike dstrike outline shadow emboss imprint "
    "noProof snapToGrid vanish webHidden color spacing w kern position sz szCs").split()}


def vurgula(r):
    rPr = r.find(qn("w:rPr"))
    if rPr is None:
        rPr = OxmlElement("w:rPr"); r.insert(0, rPr)
    if rPr.find(qn("w:highlight")) is not None:
        return
    h = OxmlElement("w:highlight"); h.set(qn("w:val"), "yellow")
    k = 0
    for i, c in enumerate(rPr):
        if c.tag in ONCE:
            k = i + 1
    rPr.insert(k, h)


def parcala(text):
    """==vurgu==, **kalın**, *italik* -> [(metin, italik, kalın, vurgu)]"""
    out, hl = [], False
    for blok in re.split(r"(==)", text):
        if blok == "==":
            hl = not hl; continue
        for part in re.split(r"(\*\*[^*]+\*\*|\*[^*]+\*)", blok):
            if not part:
                continue
            if part.startswith("**"):
                out.append((part[2:-2], False, True, hl))
            elif part.startswith("*") and len(part) > 1:
                out.append((part[1:-1], True, False, hl))
            else:
                out.append((part, False, False, hl))
    return out


def run_el(t, it, b, hl, sz=None):
    r = OxmlElement("w:r"); rPr = OxmlElement("w:rPr")
    if b:
        rPr.append(OxmlElement("w:b"))
    if it:
        rPr.append(OxmlElement("w:i"))
    if sz:
        s = OxmlElement("w:sz"); s.set(qn("w:val"), str(sz)); rPr.append(s)
    if hl:
        h = OxmlElement("w:highlight"); h.set(qn("w:val"), "yellow"); rPr.append(h)
    if len(rPr):
        r.append(rPr)
    te = OxmlElement("w:t"); te.text = t; te.set(qn("xml:space"), "preserve"); r.append(te)
    return r


def par(style_id, text, sz=None):
    p = OxmlElement("w:p"); pPr = OxmlElement("w:pPr"); ps = OxmlElement("w:pStyle")
    ps.set(qn("w:val"), style_id); pPr.append(ps); p.append(pPr)
    for t, it, b, hl in parcala(text):
        p.append(run_el(t, it, b, hl, sz))
    return p


def metni_degistir(p_el, text):
    for r in [c for c in p_el if c.tag in (qn("w:r"), qn("w:hyperlink"))]:
        p_el.remove(r)
    for t, it, b, hl in parcala(text):
        p_el.append(run_el(t, it, b, hl))


def resim_par(doc, yol, genislik_cm=16):
    p = doc.add_paragraph(); p.add_run().add_picture(str(yol), width=Cm(genislik_cm))
    el = p._p; el.getparent().remove(el)
    return el


def tablo_satir(tbl, ref_tr, degerler, kalin=False):
    tr = copy.deepcopy(ref_tr)
    for tc, v in zip(tr.findall(qn("w:tc")), degerler):
        ps = tc.findall(qn("w:p"))
        for p in ps[1:]:
            tc.remove(p)
        metni_degistir(ps[0], f"=={'**' + v + '**' if (kalin and v) else v}==" if v else "")
    tbl.append(tr)


def sozcuk(metinler):
    return sum(len(re.findall(r"\S+", re.sub(r"==|\*", "", m))) for m in metinler)


def kur(C, giris, dil):
    M = docx.Document(GIRDI / giris)
    P = [p._p for p in M.paragraphs]
    t0 = [p.text for p in M.paragraphs]
    for i, bas in C["denetim"].items():
        assert t0[i].startswith(bas), (giris, i, t0[i][:50])
    ST = {s.name: s.style_id for s in M.styles}
    H2, H3, FP, BT = ST["Heading 2"], ST["Heading 3"], ST["First Paragraph"], ST["Body Text"]

    metni_degistir(P[0], C["baslik"])
    P[1].getparent().remove(P[1])  # taslak notu ("Working draft v0.8 ...") gönderim kopyasında olmaz
    for i, k in zip(range(3, 8), ("oz_arka", "oz_amac", "oz_yontem", "oz_bulgu", "oz_sonuc")):
        metni_degistir(P[i], C[k])
    for i, k in zip(range(10, 13), ("hsm1", "hsm2", "hsm3")):
        metni_degistir(P[i], C[k])

    # Giriş'ten Sonuç'a gövde: eski paragraflar (13–63) çıkar, yenileri 12'den sonra
    govde = P[13:64]
    cur = P[12]
    ilk = True
    for tur, metin in C["govde"]:
        if tur == "h2":
            el = par(H2, metin); ilk = True
        elif tur == "h3":
            el = par(H3, metin); ilk = True
        else:
            el = par(FP if ilk else BT, metin); ilk = False
        cur.addnext(el); cur = el
    for el in govde:
        el.getparent().remove(el)

    metni_degistir(P[67], C["veri_erisimi"])
    # Tablo 1: başlık, B paneli, not
    metni_degistir(P[70], C["tablo1_baslik"])
    T1 = M.tables[0]._tbl
    satirlar = T1.findall(qn("w:tr"))
    tablo_satir(T1, satirlar[1], C["tablo1_B_ust"], kalin=True)
    for s in C["tablo1_B"]:
        tablo_satir(T1, satirlar[1], s)
    P[72].addnext(par(BT, C["tablo1_not"]))
    # Şekiller: eski dört alt yazı çıkar (ek dosyaya taşındı), yenileri resimle
    cur = P[78]
    for k in range(4):
        cap = par(BT if k else FP, C["sekil_alt"][k])
        img = resim_par(M, CIKTI / "sekiller" / dil / f"sekil{k + 1}.png", 16 if k < 3 else 11)
        cur.addnext(cap); cap.addnext(img); cur = img
    for i in (79, 80, 81, 82):
        P[i].getparent().remove(P[i])
    metni_degistir(P[84], C["ek_liste"])

    # sözcük sayısı (Giriş–Sonuç, başlıklar hariç)
    ana = [m for t, m in C["govde"] if t == "p"]
    oz = [C[k] for k in ("oz_arka", "oz_amac", "oz_yontem", "oz_bulgu", "oz_sonuc")]
    hsm = [C["hsm1"], C["hsm2"], C["hsm3"]]
    bolum, ad, n = [], None, 0
    for t, m in C["govde"]:
        if t in ("h2", "h3"):
            if ad:
                bolum.append((ad, n))
            ad, n = m.replace("=", ""), 0
        else:
            n += sozcuk([m])
    bolum.append((ad, n))
    return M, sozcuk(ana), sozcuk(oz), sozcuk(hsm), bolum


def vurgusuz(yol_g, yol_c):
    d = docx.Document(yol_g)
    for h in list(d.element.body.iter(qn("w:highlight"))):
        h.getparent().remove(h)
    d.save(yol_c)


def ek_kur(C, dil):
    """Ek dosya: 06'daki izli sürüm; B eklemeleri vurgulu, değişiklikler kabul; eski Şekil 1–4 Ek Şekil S5–S8 olur."""
    d = docx.Document(EKLI / f"Ek_Dosya_{dil.upper()}_BolumB_izli.docx")
    body = d.element.body
    for ins in body.iter(qn("w:ins")):
        for r in ins.iter(qn("w:r")):
            vurgula(r)
    for e in [e for e in body.iter() if e.tag in (qn("w:commentRangeStart"), qn("w:commentRangeEnd"))]:
        e.getparent().remove(e)
    for ref in list(body.iter(qn("w:commentReference"))):
        r = ref.getparent(); r.getparent().remove(r)
    for rid, rel in list(d.part.rels.items()):
        if rel.reltype.endswith("/comments"):
            d.part.drop_rel(rid)
    ST = {s.name: s.style_id for s in d.styles}
    son_sekil = [p for p in d.paragraphs if p.text.startswith(C["ek_sekil_onek"])][-1]._p
    cur = son_sekil
    for t in C["ek_sekiller"]:
        el = par(ST["Body Text"], t); cur.addnext(el); cur = el
    with tempfile.TemporaryDirectory() as td:
        ara = Path(td) / "ara.docx"; d.save(ara)
        hedef = CIKTI / f"Ek_Dosya_{dil.upper()}_BolumB_odakli_fosforlu.docx"
        subprocess.run([sys.executable, ACCEPT, str(ara), str(hedef)], check=True, capture_output=True)
    vurgusuz(hedef, CIKTI / f"Ek_Dosya_{dil.upper()}_BolumB_odakli.docx")


if __name__ == "__main__":
    CIKTI.mkdir(parents=True, exist_ok=True)
    for C, giris, dil in ((EN, "Makale_EN_calisma_kopyasi.docx", "en"), (TR, "Makale_TR_inceleme_kopyasi.docx", "tr")):
        M, ana, oz, hsm, bolum = kur(C, giris, dil)
        g = CIKTI / f"Makale_{dil.upper()}_BolumB_odakli_fosforlu.docx"
        M.save(g); vurgusuz(g, CIKTI / f"Makale_{dil.upper()}_BolumB_odakli.docx")
        if ACCEPT:
            ek_kur(C, dil)
        print(f"{dil}: ana metin {ana} sözcük · özet {oz} (etiketler dahil) · halk sağlığı mesajı {hsm}")
        for a, n in bolum:
            print(f"   {a:55s} {n:5d}")
