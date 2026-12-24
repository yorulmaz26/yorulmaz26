"""Kayıtta oyuncu karakterinin yerini bulur (şablon eşleme; ters yer çekimi için dikey çevrilmiş şablonlar da denenir)."""
import os, subprocess, numpy as np, cv2
from atlas_util import regions
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
_tpl = None
def templates(scale_h):
    global _tpl
    if _tpl is None:
        r = regions(os.path.join(ROOT, "assets", "atlas", "hero_pati.atlas")); out = []
        for k in ["f0", "f2", "f4", "f6", "f8", "f9", "f15"]:
            im = np.array(r[k]); a = im[..., 3] > 40; ys, xs = np.where(a)
            im = im[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
            for h in scale_h:
                w = int(im.shape[1] * h / im.shape[0]); t = cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA)
                for flip in (False, True):
                    tt = t[::-1] if flip else t
                    out.append((tt[..., :3][..., ::-1].astype(np.float32), (tt[..., 3] > 100).astype(np.uint8)))
        _tpl = out
    return _tpl

def frame_at(path, t, w=960):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", f"{t:.3f}", "-i", path, "-frames:v", "1", "-vf", f"scale={w}:-1", "-f", "rawvideo", "-pix_fmt", "bgr24", "-"], capture_output=True).stdout
    h = len(raw) // (w * 3); return np.frombuffer(raw, np.uint8).reshape(h, w, 3)

def locate(path, t, w=960):
    f = frame_at(path, t, w).astype(np.float32); H = f.shape[0]
    best = (-1, None)
    for tpl, m in templates([int(H * k) for k in (0.075, 0.09, 0.105)]):
        r = cv2.matchTemplate(f, tpl, cv2.TM_CCOEFF_NORMED, mask=m)
        r = np.nan_to_num(r, nan=-1, posinf=-1, neginf=-1)
        x0 = int(w * 0.18 - tpl.shape[1] / 2); x1 = int(w * 0.46 - tpl.shape[1] / 2)
        r[:, :max(0, x0)] = 0; r[:, max(0, x1):] = 0  # kamera oyuncuyu ekranın ~%30'unda tutar
        _, v, _, loc = cv2.minMaxLoc(r)
        if v > best[0]: best = (v, ((loc[0] + tpl.shape[1] / 2) / w, (loc[1] + tpl.shape[0] / 2) / H))
    return best[1], best[0]
