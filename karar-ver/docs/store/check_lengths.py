"""Mağaza metni uzunluk denetimi: python3 -I check_lengths.py MAGAZA_METINLERI.md"""
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
ok = True
for block in text.split("\n## ")[1:]:
    lang = block.split("\n", 1)[0].strip()
    if not re.match(r"[a-z]{2}-[A-Z]{2}$", lang):
        continue
    name = re.search(r"\*\*(?:Ad|Name|Nom|Nombre|Nome) ?:\*\* ?(.+)", block).group(1).strip()
    short = re.search(r"\*\*(?:Kısa|Short|Kurz|Courte|Corta|Breve) ?:\*\* ?(.+)", block).group(1).strip()
    full = re.search(r":\*\*\n(.*?)\n\*\*", block, re.S).group(1).strip()
    res = (len(name) <= 30, len(short) <= 80, len(full) <= 4000)
    ok &= all(res)
    print(f"{lang}: ad {len(name)}/30, kısa {len(short)}/80, tam {len(full)}/4000 {'OK' if all(res) else 'AŞIM'}")
sys.exit(0 if ok else 1)
