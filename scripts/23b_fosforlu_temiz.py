# -*- coding: utf-8 -*-
"""S-27 eki: Türkçe B bölümü temiz sürümlerinde B bölümü eklemeleri sarı fosforlu.

Girdi : kaynak-paket/earsdeg/06_bolumB_ekli/{Makale,Ek_Dosya}_TR_BolumB_izli.docx (23_makale_ekli.py çıktısı)
Çıktı : kaynak-paket/earsdeg/06_bolumB_ekli/{Makale,Ek_Dosya}_TR_BolumB_temiz.docx
İzlenen eklemelerin (w:ins) bütün run'larına sarı vurgu verilir, yorumlar çıkarılır,
sonra değişiklikler kabul edilir (docx becerisinin accept_changes.py aracı). Hesap yok.
Kullanım: python scripts/23b_fosforlu_temiz.py <accept_changes.py yolu>
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import docx
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

KOK = Path(__file__).resolve().parent.parent
KLASOR = KOK / "kaynak-paket/earsdeg/06_bolumB_ekli"
ACCEPT = sys.argv[1]

# w:rPr içinde w:highlight'tan önce gelmesi gereken öğeler (OOXML sırası)
ONCE = {qn("w:" + t) for t in (
    "rStyle rFonts b bCs i iCs caps smallCaps strike dstrike outline shadow emboss imprint "
    "noProof snapToGrid vanish webHidden color spacing w kern position sz szCs").split()}
YORUM = {qn("w:commentRangeStart"), qn("w:commentRangeEnd")}


def fosforla(r):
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


for ad in ("Makale_TR_BolumB", "Ek_Dosya_TR_BolumB"):
    d = docx.Document(KLASOR / f"{ad}_izli.docx")
    body = d.element.body
    n = 0
    for ins in body.iter(qn("w:ins")):
        for r in ins.iter(qn("w:r")):
            fosforla(r); n += 1
    # yorumlar: işaretler, başvuru run'ları ve ilişki çıkarılır
    for e in [e for e in body.iter() if e.tag in YORUM]:
        e.getparent().remove(e)
    for ref in list(body.iter(qn("w:commentReference"))):
        r = ref.getparent(); r.getparent().remove(r)
    for rid, rel in list(d.part.rels.items()):
        if rel.reltype.endswith("/comments"):
            d.part.drop_rel(rid)
    with tempfile.TemporaryDirectory() as td:
        ara = Path(td) / f"{ad}_fosforlu_izli.docx"
        d.save(ara)
        subprocess.run([sys.executable, ACCEPT, str(ara), str(KLASOR / f"{ad}_temiz.docx")], check=True)
    print(ad, "fosforlu run:", n)
