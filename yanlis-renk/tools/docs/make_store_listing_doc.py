#!/usr/bin/env python3
"""Play Store mağaza kaydı (TR + EN) — kopyala/yapıştır Word belgesi."""
import os, sys
from docx import Document
from docx.shared import Pt, RGBColor, Cm
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SD = os.path.join(ROOT, "RELEASE_PACKAGE/06_Store_Descriptions")
NAVY = RGBColor(0x25, 0x38, 0x58)
doc = Document()
for s in doc.sections: s.left_margin = s.right_margin = Cm(2.2)
doc.styles["Normal"].font.name = "Calibri"; doc.styles["Normal"].font.size = Pt(11)
for l in (1, 2): doc.styles[f"Heading {l}"].font.color.rgb = NAVY

def shade(c, col):
    p = c._tc.get_or_add_tcPr(); sh = OxmlElement("w:shd"); sh.set(qn("w:val"), "clear"); sh.set(qn("w:fill"), col); p.append(sh)

def box(text):
    t = doc.add_table(rows=1, cols=1); t.style = "Table Grid"; c = t.cell(0, 0); shade(c, "F4F7FC"); c.text = ""
    lines = text.split("\n")
    p = c.paragraphs[0]
    for i, ln in enumerate(lines):
        if i: p = c.add_paragraph()
        r = p.add_run(ln); r.font.size = Pt(10)
    doc.add_paragraph()

def read(lang, name): return open(os.path.join(SD, lang, name), encoding="utf-8").read().strip()

def table(rows):
    t = doc.add_table(rows=len(rows), cols=len(rows[0])); t.style = "Table Grid"
    for i, r in enumerate(rows):
        for j, v in enumerate(r):
            c = t.cell(i, j); c.text = ""; run = c.paragraphs[0].add_run(v); run.font.size = Pt(10)
            if i == 0: run.bold = True; shade(c, "DCE8FA")
    doc.add_paragraph()

doc.add_heading("Miscolor · Yanlış Renk — Play Store Mağaza Kaydı (TR + EN)", 0)
doc.add_paragraph("Play Console → Büyüme → Mağazadaki varlık → Ana mağaza kaydı. Kutulardaki metinleri olduğu gibi kopyalayıp yapıştırın.")
table([["Alan", "Değer"],
       ["Paket adı", "com.magiclumos.miscolor"],
       ["Uygulama türü / kategori", "Oyun → Gündelik (Casual)"],
       ["Etiketler (en fazla 5)", "Casual, Puzzle/Brain games, Runner, Offline, Cute/Colorful"],
       ["İletişim e-postası", "magiclumossoftware@gmail.com"],
       ["Gizlilik politikası", "https://yorulmaz26.github.io/yorulmaz26/miscolor/privacy/"],
       ["Reklam içerir", "Evet"], ["Uygulama içi satın alma", "Evet"],
       ["Uygulama erişimi", "Tüm işlevler kısıtlamasız (giriş yok)"],
       ["Hedef yaş", "13–15, 16–17, 18+ (Aile politikası taahhüdü İŞARETLENMEZ)"],
       ["Yapay zekâ ile içerik üreten özellik", "Hayır (oyun çalışırken YZ içerik üretmez)"]])

for lang, title in (("TR", "Türkçe (tr-TR) — varsayılan dil"), ("EN", "İngilizce (en-US)")):
    doc.add_heading(title, 1)
    t = read(lang, "title.txt"); s = read(lang, "short_description.txt"); f = read(lang, "full_description.txt"); r = read(lang, "release_notes.txt")
    doc.add_heading(f"Uygulama adı ({len(t)}/30)", 2); box(t)
    doc.add_heading(f"Kısa açıklama ({len(s)}/80)", 2); box(s)
    doc.add_heading(f"Tam açıklama ({len(f)}/4000)", 2); box(f)
    doc.add_heading(f"Sürüm notları 1.5.0 ({len(r)}/500)", 2); box(r)
    doc.add_heading("Görseller", 2)
    L = lang.lower()
    table([["Alan", "Dosya (ZIP içinde)"],
           ["Uygulama simgesi 512×512", "02_PlayStore_Gorseller/App_Icon/app_icon_512.png"],
           ["Özellik grafiği 1024×500", f"02_PlayStore_Gorseller/Feature_Graphics/feature_graphic_{L}.png"],
           ["Telefon ekran görüntüleri (8)", f"02_PlayStore_Gorseller/Phone_Screenshots/{lang}/"],
           ["7 inç tablet (isteğe bağlı, 5)", f"02_PlayStore_Gorseller/Tablet_7_Inch/*_{L}_1200x1920.png"],
           ["10 inç tablet (isteğe bağlı, 5)", f"02_PlayStore_Gorseller/Tablet_10_Inch/*_{L}_1600x2560.png"]])

doc.add_heading("Uygulama içi ürünler", 1)
table([["Ürün kimliği", "Ad (TR / EN)", "Açıklama (TR)", "Açıklama (EN)", "Türkiye / varsayılan"],
       ["miscolor_remove_ads", "Reklamsız Sürüm / Ad-Free Version", "Banner ve bölüm arası reklamları kalıcı olarak kaldırır. Ödüllü reklamlar isteğe bağlı kalır.", "Permanently removes banner ads and ads between levels. Rewarded ads stay optional.", "₺89,99 / $2,99"],
       ["miscolor_lives_refill", "Tam Can / Full Lives", "Tüm canlarını hemen doldurur. Canlar doluysa envanterine 1 Tam Can eklenir.", "Instantly refills all your lives. If they are already full, 1 Full Lives item is added to your inventory.", "₺14,99 / $0,99"],
       ["miscolor_lives_pack5", "5 Tam Can Paketi / 5× Full Lives Pack", "Envanterine 5 Tam Can ekler; dilediğin zaman kullan.", "Adds 5 Full Lives items to your inventory to use whenever you like.", "₺49,99 / $2,99"]])
doc.add_paragraph("Diğer 4 dilin (DE, IT, FR, ES) metinleri: Miscolor_Guncelleme_Kilavuzu_1.5.0.docx, Bölüm 3.2.1.")
doc.save(sys.argv[1])
print("ok")
