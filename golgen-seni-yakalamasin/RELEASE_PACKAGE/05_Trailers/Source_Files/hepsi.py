#!/usr/bin/env python3
"""Tüm filmler: her film sahne sınırlarından parçalara bölünür, 4 çekirdekte üretilir, sesle birleştirilir."""
import subprocess, sys, os, glob
from concurrent.futures import ThreadPoolExecutor
import kurgu
os.chdir(os.path.dirname(os.path.abspath(__file__))); O = "cikti"; os.makedirs(O, exist_ok=True); os.makedirs("parca", exist_ok=True)
AD = {"V": "vertical", "H": "horizontal", "S": "square"}; istek = sys.argv[1:] or [f"{s}-{l}-{f}" for s in ("30", "60") for l in ("en", "tr") for f in "VHS"]
ex = ThreadPoolExecutor(4); isler = []
def kos(c): 
    r = subprocess.run(c, capture_output=True, text=True)
    if r.returncode: print("HATA", c, r.stderr[-1500:], flush=True)
    if "UYARI" in r.stderr: print([x for x in r.stderr.split("\n") if "UYARI" in x], c[2:5], flush=True)
    return r.returncode
for k in istek:
    s, l, f = k.split("-"); p = kurgu.plan(s, l); b = p["bolum"]; cut = [0, b["logo"], b["hook"]] + [q["t0"] for q in p["sahne"][1:]] + [b["son"], p["sure"]]
    m = [0]                                    # en az ~2,5 sn'lik parçalar, hep sahne sınırında
    for c in cut[1:]:
        if c - m[-1] >= 2.4 or c == cut[-1]: m.append(c)
    ps = []
    for i in range(len(m) - 1): fn = f"parca/{k}_{i:02d}.mp4"; ps.append(fn); isler.append((k, ex.submit(kos, ["python3", "film.py", s, l, f, fn, "--aralik", f"{round(m[i]*60)},{round(m[i+1]*60)}"])))
    open(f"parca/{k}.txt", "w").write("".join(f"file '{os.path.basename(x)}'\n" for x in ps))
for k in istek:
    if any(j.result() for a, j in isler if a == k): print("BAŞARISIZ", k); continue
    s, l, f = k.split("-"); o = f"{O}/phantrail_{l}_{s}s_{AD[f]}.mp4"
    kos(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-i", f"parca/{k}.txt", "-i", f"a/muzik_{s}.wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-af", "loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000", "-c:a", "aac", "-b:a", "256k", "-t", s, "-movflags", "+faststart", o]); print("ok", o, os.path.getsize(o) // 1000000, "MB", flush=True)
print("BITTI")
