"""libGDX .atlas dosyasından bölge kesme."""
import os
from PIL import Image
def regions(atlas_path):
    lines = open(atlas_path, encoding="utf-8").read().splitlines(); page = None; out = {}; cur = None
    base = os.path.dirname(atlas_path)
    for ln in lines:
        if not ln.strip(): page = None; continue
        if page is None and ln.endswith(".png"): page = Image.open(os.path.join(base, ln.strip())).convert("RGBA"); continue
        if not ln.startswith(" ") and ":" not in ln: cur = ln.strip(); out[cur] = {"page": page}; continue
        if cur and ":" in ln:
            k, v = ln.strip().split(":", 1); out[cur][k] = [x.strip() for x in v.split(",")]
    res = {}
    for name, r in out.items():
        if "xy" not in r: continue
        x, y = map(int, r["xy"]); w, h = map(int, r["size"])
        if r.get("rotate", ["false"])[0] == "true": im = r["page"].crop((x, y, x + h, y + w)).rotate(90, expand=True)
        else: im = r["page"].crop((x, y, x + w, y + h))
        res[name] = im
    return res
