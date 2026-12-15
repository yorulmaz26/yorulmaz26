#!/usr/bin/env python3
"""Gizlilik politikasını GitHub Pages için durağan HTML'e çevirir.

Kaynak: RELEASE_PACKAGE/09_Privacy_And_Legal/privacy_policy_<dil>.md (6 dil).
Çıktı (--out klasörü, gh-pages dalının kökü):
    .nojekyll
    index.html                        -> geliştirici sayfası (yalnızca yoksa ya da --root-index verilirse yazılır;
                                         gh-pages dalını başka projeler de kullanıyor, onların kök sayfasını ezmeyiz)
    prismway/privacy/index.html       -> İngilizce politika (Play Console'a girilen adres)
    prismway/privacy/<dil>.html       -> her dil (oyun içindeki "Web'de Aç" seçili dili açar)

Sayfalar dış kaynak yüklemez (yazı tipi, betik, sayaç yok): gizlilik sayfasının kendisi veri toplamasın.
İletişim bölümünde köşeli parantezli yer tutucu kalmışsa betik durur; yer tutuculu sayfa yayımlanmaz.

Kullanım: python3 tools/magaza/privacy_site.py --out /yol/gh-pages
"""
import argparse
import html
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "RELEASE_PACKAGE", "09_Privacy_And_Legal")
LANGS = ["tr", "en", "de", "it", "fr", "es"]
NATIVE = {"tr": "Türkçe", "en": "English", "de": "Deutsch", "it": "Italiano", "fr": "Français", "es": "Español"}
PLACEHOLDER = re.compile(r"\[[^\]]*\]")
URL = re.compile(r"https?://[^\s<>()]+[^\s<>().,;:]")
EMAIL = re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")

CSS = """
:root{--bg:#fbfaf7;--fg:#1d1f24;--muted:#5d6470;--line:#e2e0da;--accent:#3a5bd9;--chip:#f0eee8}
@media (prefers-color-scheme:dark){:root{--bg:#14161b;--fg:#e8e9ec;--muted:#a3a9b4;--line:#2b2f38;--accent:#8fa6ff;--chip:#20242c}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--fg);font:16px/1.6 system-ui,-apple-system,"Segoe UI",Roboto,"Noto Sans",sans-serif}
main{max-width:46rem;margin:0 auto;padding:1.5rem 1rem 3rem}
nav{display:flex;flex-wrap:wrap;gap:.4rem;margin:0 0 1.5rem}
nav a{padding:.25rem .7rem;border-radius:999px;background:var(--chip);color:var(--fg);text-decoration:none;font-size:.9rem}
nav a[aria-current]{background:var(--accent);color:var(--bg)}
h1{font-size:1.6rem;line-height:1.25;margin:.2rem 0 .3rem}
h2{font-size:1.15rem;margin:2rem 0 .5rem;padding-top:1rem;border-top:1px solid var(--line)}
.updated{color:var(--muted);margin:0 0 1.2rem}
ul{padding-left:1.2rem}li{margin:.3rem 0}
a{color:var(--accent);overflow-wrap:anywhere}
code{font-size:.9em;background:var(--chip);padding:.05rem .3rem;border-radius:.3rem}
footer{margin-top:2.5rem;color:var(--muted);font-size:.85rem}
"""


def inline(text):
    """Satır içi biçim: önce HTML kaçışı, sonra **kalın**, `kod`, adres ve e-posta bağlantıları."""
    out, pos = [], 0
    # kod parçaları içine dokunulmasın
    for m in re.finditer(r"`([^`]+)`", text):
        out.append(_links(text[pos:m.start()]))
        out.append("<code>" + html.escape(m.group(1)) + "</code>")
        pos = m.end()
    out.append(_links(text[pos:]))
    s = "".join(out)
    return re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)


def _links(text):
    parts, pos = [], 0
    for m in re.finditer(URL.pattern + "|" + EMAIL.pattern, text):
        parts.append(html.escape(text[pos:m.start()], quote=False))
        t = m.group(0)
        href = t if t.startswith("http") else "mailto:" + t
        parts.append('<a href="%s">%s</a>' % (html.escape(href), html.escape(t, quote=False)))
        pos = m.end()
    parts.append(html.escape(text[pos:], quote=False))
    return "".join(parts)


def parse(md):
    """Kullanılan Markdown alt kümesi: # başlık, ## alt başlık, '- ' madde (girintili devam satırı), paragraf."""
    lines = md.splitlines()
    title, blocks, cur, items = None, [], [], None

    def flush():
        nonlocal cur, items
        if cur:
            blocks.append(("p", " ".join(x.strip() for x in cur)))
        if items is not None:
            blocks.append(("ul", [" ".join(x.strip() for x in it) for it in items]))
        cur, items = [], None

    for ln in lines:
        if not ln.strip():
            flush()
        elif ln.startswith("# "):
            flush(); title = ln[2:].strip()
        elif ln.startswith("## "):
            flush(); blocks.append(("h2", ln[3:].strip()))
        elif ln.startswith("- "):
            if cur:
                blocks.append(("p", " ".join(x.strip() for x in cur))); cur = []
            if items is None:
                items = []
            items.append([ln[2:]])
        elif items is not None and ln.startswith((" ", "\t")):
            items[-1].append(ln)
        else:
            if items is not None:
                flush()
            cur.append(ln)
    flush()
    if not title:
        raise SystemExit("başlık (# ...) yok")
    return title, blocks


def check_contact(lang, blocks):
    """Son başlığın (İletişim) altında yer tutucu kalmamalı ve bir e-posta bulunmalı."""
    last_h2 = max(i for i, b in enumerate(blocks) if b[0] == "h2")
    text = " ".join(b[1] if b[0] == "p" else " ".join(b[1]) for b in blocks[last_h2 + 1:])
    if PLACEHOLDER.search(text):
        raise SystemExit("%s: iletişim bölümünde yer tutucu var: %s" % (lang, text))
    if not EMAIL.search(text):
        raise SystemExit("%s: iletişim bölümünde e-posta adresi yok" % lang)


def page(lang, title, blocks, here):
    nav = "".join(
        '<a href="%s.html" hreflang="%s" lang="%s"%s>%s</a>'
        % (l, l, l, ' aria-current="page"' if l == here else "", NATIVE[l]) for l in LANGS)
    body, updated_done = [], False
    for kind, val in blocks:
        if kind == "h2":
            body.append("<h2>%s</h2>" % inline(val))
        elif kind == "ul":
            body.append("<ul>%s</ul>" % "".join("<li>%s</li>" % inline(x) for x in val))
        elif not updated_done:  # ilk paragraf "Son güncelleme" satırı
            body.append('<p class="updated">%s</p>' % inline(val)); updated_done = True
        else:
            body.append("<p>%s</p>" % inline(val))
    alt = "".join('<link rel="alternate" hreflang="%s" href="%s.html">' % (l, l) for l in LANGS)
    return """<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<meta name="referrer" content="no-referrer">
<title>{title_txt}</title>
{alt}
<style>{css}</style>
</head>
<body>
<main>
<nav aria-label="Language">{nav}</nav>
<h1>{title}</h1>
{body}
<footer>Magic Lumos Software</footer>
</main>
</body>
</html>
""".format(lang=lang, title_txt=html.escape(title), alt=alt, css=CSS.strip(), nav=nav,
           title=inline(title), body="\n".join(body))


def root_page():
    return """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>Magic Lumos Software</title>
<style>{css}</style>
</head>
<body>
<main>
<h1>Magic Lumos Software</h1>
<ul>
<li>Prismway (Işık Yolu): <a href="prismway/privacy/">Privacy Policy</a> ·
{links}</li>
</ul>
</main>
</body>
</html>
""".format(css=CSS.strip(), links=" · ".join(
        '<a href="prismway/privacy/%s.html" hreflang="%s" lang="%s">%s</a>' % (l, l, l, NATIVE[l]) for l in LANGS))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--root-index", action="store_true", help="kök index.html varsa da yeniden yaz")
    a = ap.parse_args()
    dst = os.path.join(a.out, "prismway", "privacy")
    os.makedirs(dst, exist_ok=True)
    for lang in LANGS:
        with open(os.path.join(SRC, "privacy_policy_%s.md" % lang), encoding="utf-8") as f:
            title, blocks = parse(f.read())
        check_contact(lang, blocks)
        html_text = page(lang, title, blocks, lang)
        with open(os.path.join(dst, lang + ".html"), "w", encoding="utf-8") as f:
            f.write(html_text)
        if lang == "en":
            with open(os.path.join(dst, "index.html"), "w", encoding="utf-8") as f:
                f.write(html_text)
    root = os.path.join(a.out, "index.html")
    if a.root_index or not os.path.exists(root):
        with open(root, "w", encoding="utf-8") as f:
            f.write(root_page())
    else:
        print("kök index.html zaten var, dokunulmadı (yeniden yazmak için --root-index)")
    open(os.path.join(a.out, ".nojekyll"), "w").close()
    print("yazıldı:", a.out)


if __name__ == "__main__":
    sys.exit(main())
