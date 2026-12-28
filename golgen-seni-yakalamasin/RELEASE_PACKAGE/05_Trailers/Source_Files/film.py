#!/usr/bin/env python3
"""Phantrail reklam filmi kurgu motoru. Kullanım: film.py <kurgu.py adı: 30|60> <en|tr> <V|H|S> <cikti.mp4> [--kare t1,t2,... klasor]"""
import json, math, os, subprocess, sys
import numpy as np, skia
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kurgu
HERE = os.path.dirname(os.path.abspath(__file__)); FPS = 60
SEC, LANG, FMT, OUT = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
W, H = {"V": (1080, 1920), "H": (1920, 1080), "S": (1080, 1080)}[FMT]
P = kurgu.plan(SEC, LANG); DUR = P["sure"]; B = P["bolum"]
CLIPS = kurgu.CLIPS
C = skia.Color
WHITE, TEAL, VIO, GOLD, BLUE = C(255, 255, 255), C(32, 224, 200), C(140, 118, 255), C(255, 196, 84), C(84, 150, 255)
F900 = skia.Typeface.MakeFromFile(f"{HERE}/f/exo-2/package/900Black_Italic/Exo2_900Black_Italic.ttf")
F700 = skia.Typeface.MakeFromFile(f"{HERE}/f/exo-2/package/700Bold/Exo2_700Bold.ttf")
FLOGO = skia.Typeface.MakeFromFile("/tmp/claude-0/media/fonts/Roboto-900.ttf")
FMID = skia.Typeface.MakeFromFile("/tmp/claude-0/media/fonts/Roboto-700.ttf")
LIN = skia.SamplingOptions(skia.CubicResampler.Mitchell()); BIL = skia.SamplingOptions(skia.FilterMode.kLinear, skia.MipmapMode.kLinear)
clamp = lambda x, a=0.0, b=1.0: max(a, min(b, x))
def eo(x, p=3): x = clamp(x); return 1 - (1 - x) ** p
def ei(x, p=3): return clamp(x) ** p
def eb(x, s=1.9): x = clamp(x) - 1; return x * x * ((s + 1) * x + s) + 1
def rnd(i, k=0): v = math.sin(i * 127.1 + k * 311.7) * 43758.5453; return v - math.floor(v)
def alpha(col, a): return skia.ColorSetA(col, int(clamp(a) * 255))
def P_(**k): return skia.Paint(AntiAlias=True, **k)
plus = skia.BlendMode.kPlus

# ------------------------------------------------ görüntü okuma
class Clip:
    """Tek yönlü okuyucu: istenen kaynak kare numarasına kadar ilerler."""
    def __init__(s, name, start):
        s.name, s.w, s.h = name, 1080, 1920; path = CLIPS(name, LANG)
        s.p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-ss", f"{start:.4f}", "-i", path, "-f", "rawvideo", "-pix_fmt", "rgba", "-"], stdout=subprocess.PIPE, bufsize=1 << 24)
        s.i = -1; s.img = None; s.arr = None
    def at(s, idx):
        while s.i < idx:
            b = s.p.stdout.read(s.w * s.h * 4)
            if len(b) < s.w * s.h * 4:
                if s.arr is None and s.i < 0: print('UYARI kısa klip', s.name, file=sys.stderr); s.__init__(s.name, 0); idx = 0; continue
                break
            s.arr = np.frombuffer(b, np.uint8).reshape(s.h, s.w, 4); s.i += 1; s.img = None
        if s.img is None: s.img = skia.Image.fromarray(s.arr, skia.kRGBA_8888_ColorType)
        return s.img
    def close(s): s.p.kill(); s.p.stdout.close(); s.p.wait()
OPEN = {}
def frame(si, ci, shot, t):
    name, start = shot["klip"][ci]; key = (si, ci)
    if key not in OPEN: OPEN[key] = Clip(name, start)
    dt = max(0, t - shot["t0"] + 0.2 * 0); sp = shot.get("hiz", 1.0)
    src = sp(dt) if callable(sp) else dt * sp
    return OPEN[key].at(int(round(src * FPS)))

CH = [skia.ColorFilters.Matrix([1 if (r == c and r == k) or (r == 3 and c == 3) else 0 for r in range(4) for c in range(5)]) for k in range(3)]
def grade(g=1.0, sat=1.12, con=1.08):
    lr, lg, lb = .2126 * (1 - sat), .7152 * (1 - sat), .0722 * (1 - sat); k = con * g; o = (1 - con) * 0.35
    return skia.ColorFilters.Matrix([k * (lr + sat), k * lg, k * lb, 0, o, k * lr, k * (lg + sat), k * lb, 0, o, k * lr, k * lg, k * (lb + sat), 0, o, 0, 0, 0, 1, 0])
def put(c, img, dst, a=1.0, cf=None, split=0.0, src=None):
    src = src or skia.Rect.MakeWH(img.width(), img.height())
    if split > 0.6:
        c.saveLayer(None, P_(ColorFilter=cf, Alphaf=a)) if cf else c.saveLayerAlpha(None, int(a * 255))
        c.drawRect(dst, P_(Color=C(0, 0, 0)))
        for k, d in ((0, -split), (1, 0), (2, split)): c.drawImageRect(img, src, dst.makeOffset(d, d * 0.25), BIL, P_(ColorFilter=CH[k], BlendMode=plus))
        c.restore()
    else: c.drawImageRect(img, src, dst, BIL, P_(ColorFilter=cf, Alphaf=a))
def cover(iw, ih, w, h, cy=0.5):
    s = max(w / iw, h / ih); nw, nh = iw * s, ih * s; return skia.Rect.MakeXYWH((w - nw) / 2, (h - nh) * cy, nw, nh)

# ------------------------------------------------ ortak süsler
VIG = skia.GradientShader.MakeRadial((W / 2, H / 2), math.hypot(W, H) * 0.56, [0, 0, C(0, 0, 8, 190)], [0, .52, 1])
_vs = skia.Surface(W, H); _vs.getCanvas().clear(0); _vs.getCanvas().drawPaint(P_(Shader=VIG)); VIGI = _vs.makeImageSnapshot()
def vignette(c, a=1.0): c.drawImage(VIGI, 0, 0, skia.SamplingOptions(), P_(Alphaf=a))
def glow(c, x, y, r, col, a=1.0):
    if a <= 0 or r <= 0: return
    c.drawCircle(x, y, r, P_(Shader=skia.GradientShader.MakeRadial((x, y), r, [alpha(col, a), alpha(col, a * .35), alpha(col, 0)], [0, .3, 1]), BlendMode=plus))
def flash(c, a, col=WHITE):
    if a > 0.004: c.drawPaint(P_(Color=alpha(col, a), BlendMode=plus))
def streak(c, x, y, L, h, col, a):   # anamorfik ışık çizgisi
    if a <= 0: return
    c.save(); c.translate(x, y); c.scale(L / 100, h / 100); glow(c, 0, 0, 100, col, a); glow(c, 0, 0, 55, WHITE, a * .7); c.restore()
def grid(c, t, col=VIO, a=0.5, hy=0.62):
    y0 = H * hy; c.save(); c.clipRect(skia.Rect.MakeLTRB(0, y0, W, H))
    p = P_(Color=alpha(col, a), StrokeWidth=2.2, Style=skia.Paint.kStroke_Style)
    for i in range(-16, 17): c.drawLine(W / 2 + i * W * .03, y0, W / 2 + i * W * .42, H, p)
    for i in range(14):
        z = (i + (t * 1.6) % 1) / 14; c.drawLine(0, y0 + (H - y0) * z ** 2.4, W, y0 + (H - y0) * z ** 2.4, P_(Color=alpha(col, a * (.15 + z)), StrokeWidth=1.2 + 2 * z))
    c.restore()
    c.drawRect(skia.Rect.MakeLTRB(0, y0, W, H), P_(Shader=skia.GradientShader.MakeLinear([(0, y0), (0, y0 + (H - y0) * .55)], [C(3, 5, 16), C(3, 5, 16, 0)])))
    c.save(); c.translate(W / 2, y0); c.scale(W / 100, H * .0011); glow(c, 0, 0, 100, col, a); c.restore()
def dust(c, t, n=46, col=TEAL, a=.5, sp=1.0):
    for i in range(n):
        z = .3 + rnd(i, 3) * .9; x = (rnd(i) * W + math.sin(t * .7 + i) * 24 * z) % W; y = (rnd(i, 1) * H - t * (40 + 120 * rnd(i, 2)) * z * sp) % H
        k = a * (.35 + .65 * abs(math.sin(t * 2 + i))); c.drawCircle(x, y, 1.6 + 2.2 * z, P_(Color=alpha(col if i % 3 else VIO, k), BlendMode=plus))
def burst(c, dt, x, y, n=60, R=900, col=(TEAL, VIO, WHITE), seed=0, life=.9):
    if not 0 <= dt < life: return
    u = dt / life; e = eo(u, 4)
    for i in range(n):
        an = rnd(i, 5 + seed) * 2 * math.pi; r = R * (.25 + .75 * rnd(i, 6 + seed)); q = r * e; q0 = r * max(.16, eo(max(0, u - .07), 4)); q = max(q, q0); co, si = math.cos(an), math.sin(an)
        c.drawLine(x + co * q0, y + si * q0, x + co * q + .5, y + si * q + 120 * u * u, P_(Color=alpha(col[i % len(col)], (1 - u) ** 1.5), StrokeWidth=(2 + 5 * rnd(i, 7)) * (1 - u) + .5, StrokeCap=skia.Paint.kRound_Cap, BlendMode=plus))
def ring(c, dt, x, y, R=1100, col=WHITE, w=26, life=.6):
    if 0 <= dt < life: u = dt / life; c.drawCircle(x, y, R * eo(u, 3) + 1, P_(Color=alpha(col, (1 - u) ** 2 * .8), Style=skia.Paint.kStroke_Style, StrokeWidth=w * (1 - u) + 1, BlendMode=plus))

# ------------------------------------------------ yazı
def text_img(txt, maxw, size, col, face=F900, glowc=None, outline=False):
    f = skia.Font(face, size); f.setEdging(skia.Font.Edging.kAntiAlias); w = f.measureText(txt)
    if w > maxw: size *= maxw / w; f.setSize(size); w = f.measureText(txt)
    pad = int(size * .55); iw, ih = int(w + 2 * pad), int(size * 1.0 + 2 * pad); s = skia.Surface(iw, ih); c = s.getCanvas(); bl = skia.TextBlob.MakeFromString(txt, f); y = pad + size * .82
    c.drawTextBlob(bl, pad, y + size * .03, P_(Color=C(0, 0, 0, 215), MaskFilter=skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, size * .09)))
    g = glowc or col[-1]
    c.drawTextBlob(bl, pad, y, P_(Color=alpha(g, .75), MaskFilter=skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, size * .16)))
    c.drawTextBlob(bl, pad, y, P_(Shader=skia.GradientShader.MakeLinear([(0, y - size * .75), (0, y + size * .05)], col if len(col) > 1 else col * 2)))
    return s.makeImageSnapshot(), size
STY = {"b": ([WHITE, C(214, 222, 255)], VIO), "t": ([C(150, 255, 238), C(24, 206, 184)], TEAL), "v": ([C(214, 204, 255), C(140, 118, 255)], VIO), "g": ([C(255, 240, 190), C(255, 182, 56)], GOLD), "m": ([C(190, 220, 255), C(70, 132, 255)], BLUE)}
CACHE = {}
def gettext(txt, maxw, size, st):
    k = (txt, int(maxw), int(size), st)
    if k not in CACHE: CACHE[k] = text_img(txt, maxw, size, STY[st][0], glowc=STY[st][1])
    return CACHE[k]
def draw_line(c, img, cx, cy, a=1, sc=1.0, split=0, slices=0, seed=0, blurx=0):
    w, h = img.width(), img.height(); c.save(); c.translate(cx, cy); c.scale(sc, sc); d = skia.Rect.MakeXYWH(-w / 2, -h / 2, w, h); src = skia.Rect.MakeWH(w, h)
    if blurx > .5: c.saveLayer(None, P_(ImageFilter=skia.ImageFilters.Blur(blurx, 0.1, skia.TileMode.kDecal), Alphaf=a)); c.drawImageRect(img, src, d, BIL); c.restore()
    elif slices:
        n = 9
        for i in range(n):
            y0, y1 = h * i / n, h * (i + 1) / n; ox = (rnd(i, seed) - .5) * slices
            c.drawImageRect(img, skia.Rect.MakeLTRB(0, y0, w, y1), skia.Rect.MakeLTRB(-w / 2 + ox, -h / 2 + y0, w / 2 + ox, -h / 2 + y1), BIL, P_(Alphaf=a))
            if i % 2: c.drawImageRect(img, skia.Rect.MakeLTRB(0, y0, w, y1), skia.Rect.MakeLTRB(-w / 2 - ox, -h / 2 + y0, w / 2 - ox, -h / 2 + y1), BIL, P_(Alphaf=a * .5, ColorFilter=CH[i % 3], BlendMode=plus))
    elif split > .6:
        for k, o in ((0, -split), (2, split)): c.drawImageRect(img, src, d.makeOffset(o, 0), BIL, P_(Alphaf=a * .8, ColorFilter=CH[k], BlendMode=plus))
        c.drawImageRect(img, src, d, BIL, P_(Alphaf=a))
    else: c.drawImageRect(img, src, d, BIL, P_(Alphaf=a))
    c.restore()
def texts(c, t, side):
    for bi, b in enumerate(P["yazi"]):
        if not b["t0"] <= t < b["t1"]: continue
        big = b.get("buyuk"); ln = b["satir"]
        if FMT == "V": cx, cy, mw, sz = W / 2, H * .262, W * .88, (270 if big else 190)
        elif FMT == "S": cx, cy, mw, sz = W / 2, H * .22, W * .88, (210 if big else 146)
        else: cx, cy, mw, sz = (W * (.29 if side > 0 else .71)), H * .5, W * .50, (250 if big else 172)
        tri = FMT == "H" and big and len(P["sahne"][next(i for i, q in enumerate(P["sahne"]) if q["t0"] <= t < q["t1"])]["klip"]) >= 3
        if tri: cx, cy, mw, sz = W / 2, H * .80, W * .8, 270
        if b.get("orta"): cx, cy, mw = W / 2, H * (.45 if FMT != "V" else .42), W * .84; sz *= 1.12
        dim = eo((t - b["t0"]) / .15) * eo((b["t1"] - t) / .12)
        if FMT != "H" or b.get("orta") or tri:
            hh = H * (.27 if FMT == "V" else .4); c.drawRect(skia.Rect.MakeLTRB(0, cy - hh, W, cy + hh), P_(Shader=skia.GradientShader.MakeLinear([(0, cy - hh), (0, cy + hh)], [C(2, 4, 14, 0), C(2, 4, 14, int(175 * dim)), C(2, 4, 14, 0)], [0, .5, 1])))
        im = [gettext(x[1], mw, sz, x[2]) for x in ln]; hs = [s * .98 for _, s in im]; y = cy - sum(hs) / 2
        for i, ((t0, tx, st), (img, s)) in enumerate(zip(ln, im)):
            yy = y + hs[i] / 2; y += hs[i]; dt = t - t0
            if dt < 0: continue
            rem = b["t1"] - t; q = clamp(dt / .11); beat = math.exp(-((t % .5) * 9)) * (.02 if t >= B["drop"] else .008)
            if rem < .09: draw_line(c, img, cx, yy, clamp(rem / .09) ** .5, 1.02 + .1 * (1 - rem / .09), slices=170 * (1 - rem / .09) + 24, seed=int(t * 60))
            elif dt < .11:
                if b.get("yan"): draw_line(c, img, cx + (1 - eo(q)) * W * .5 * (-1) ** i, yy, 1, 1, blurx=70 * (1 - q) + 1)
                else: draw_line(c, img, cx, yy, .35 + .65 * q, 1 + 1.5 * (1 - eo(q)), split=26 * (1 - q) + 4)
            else: draw_line(c, img, cx, yy, 1, 1 + beat + .035 * math.exp(-(dt - .11) * 9) + .012 * dt, split=9 * math.exp(-(dt - .11) * 14))

# ------------------------------------------------ 1) Magic Lumos açılışı
_a = np.asarray(Image.open("/tmp/claude-0/media/ml.png")).astype(np.float32)
from scipy.ndimage import gaussian_filter
_L = _a.copy(); _bg = np.array([4, 26, 52], np.float32) * 1.0
_h, _w = _a.shape[:2]; yy, xx = np.mgrid[0:_h, 0:_w]
_edge = np.clip(np.minimum(np.minimum(xx, _w - xx) / 150, np.minimum(yy, _h - yy) / 110), 0, 1)
_low = np.stack([gaussian_filter(_a[..., k], 26) for k in range(3)], -1)
def _layer(box, base, gain, feather=5):
    x0, y0, x1, y1 = box; m = np.clip(np.minimum(np.minimum(xx - x0, x1 - xx), np.minimum(yy - y0, y1 - yy)) / feather, 0, 1) if box != (0, 0, 0, 0) else np.zeros((_h, _w))
    return m
mM, mL, mS = _layer((270, 308, 676, 446), 0, 0), _layer((688, 308, 1108, 446), 0, 0), _layer((470, 430, 908, 510), 0, 0)
_txt = np.clip(np.clip(_a - _bg * 1.15 - 14, 0, 255) * 1.18, 0, 255); _cir = np.clip(np.clip(_a - _low - 2, 0, 255) * 3.1 * np.array([.8, 1.0, 1.15]), 0, 255)
def _im(rgb, m): a = np.dstack([rgb * m[..., None], np.full((_h, _w), 255.)]).astype(np.uint8); return skia.Image.fromarray(np.ascontiguousarray(a), skia.kRGBA_8888_ColorType, copy=True)
IM_M, IM_L = _im(_txt, mM), _im(_txt, mL); IM_S = _im(_txt, mS * (1 - np.maximum(mM, mL))); IM_C = _im(_cir, _edge * (1 - np.clip(mM + mL + mS, 0, 1)))
_full = np.clip(mM + mL + mS, 0, 1); IM_T = _im(_txt, _full)
def lumos(c, t, L):
    c.clear(C(2, 9, 24)); k = {"V": 1.13, "H": 1.55, "S": 1.13}[FMT] * (1 + .05 * t / L); cx, cy = W / 2, H / 2
    glow(c, cx, cy, max(W, H) * .75, C(16, 74, 150), .55 * eo(t / .9))
    out = ei((t - (L - .42)) / .42, 3); z = k * (1 + 9 * out); hit = L * .40; hd = t - hit; sh = 15 * math.exp(-hd * 8) if hd >= 0 else 0
    c.save(); c.translate(cx + math.sin(t * 90) * sh, cy + math.cos(t * 73) * sh); c.scale(z, z); c.translate(-_w / 2, -407)
    D = skia.Rect.MakeWH(_w, _h)
    for rot, a in ((0, 1), (1, .5)):            # devre yolları: merkezden dışa yayılan ışık; ikinci kopya kadrajı doldurur
        r = 1050 * eo((t - .12) / (L * .62), 2);
        if r < 5: continue
        c.save()
        if rot: c.translate(_w / 2, 407); c.rotate(90); c.scale(1.35, 1.35); c.translate(-_w / 2, -407)
        c.saveLayer(None, P_(BlendMode=plus, Alphaf=a)); c.drawImageRect(IM_C, D, D, BIL)
        c.drawPaint(P_(BlendMode=skia.BlendMode.kDstIn, Shader=skia.GradientShader.MakeRadial((_w / 2, 407), r, [C(0, 0, 0, 120), C(0, 0, 0, 150), C(0, 0, 0, 255), 0], [0, .72, .93, 1]))); c.restore()
        for j in range(2):                       # ışık darbesi
            rr = 1000 * ((t - .5 - j * .62) / .85)
            if 20 < rr < 1000:
                c.saveLayer(None, P_(BlendMode=plus)); c.drawImageRect(IM_C, D, D, BIL); lo = max(0, (rr - 150) / rr)
                c.drawPaint(P_(BlendMode=skia.BlendMode.kDstIn, Shader=skia.GradientShader.MakeRadial((_w / 2, 407), rr, [0, 0, C(0, 0, 0, 255), 0], [0, lo, lo + (1 - lo) * .8, 1]))); c.restore()
        c.restore()
    for i in range(70):                          # merkeze toplanan kıvılcımlar
        s = rnd(i, 1) * hit * .55; u = (t - s) / (hit - s)
        if 0 < u < 1:
            def pos(u): an = rnd(i, 2) * 6.283 + 2.4 * u; R = (420 + 520 * rnd(i, 3)) * (1 - ei(u, 2)); return _w / 2 + math.cos(an) * R, 378 + math.sin(an) * R
            x0, y0 = pos(max(0, u - .06)); x1, y1 = pos(u); c.drawLine(x0, y0, x1, y1, P_(Color=alpha(GOLD if i % 2 else C(120, 200, 255), .9 * u + .1), StrokeWidth=1 + 2.4 * rnd(i, 4), StrokeCap=skia.Paint.kRound_Cap, BlendMode=plus))
    q = clamp((t - (hit - .3)) / .3)
    if q > 0:
        d = (1 - eo(q, 3)) * 620; bl = 42 * (1 - q)
        for im, s in ((IM_M, -1), (IM_L, 1)):
            pp = P_(BlendMode=plus, Alphaf=min(1, q * 1.4))
            if bl > 1: pp.setImageFilter(skia.ImageFilters.Blur(bl, .1, skia.TileMode.kDecal))
            c.drawImageRect(im, D, D.makeOffset(s * d, 0), BIL, pp)
    s = clamp((t - hit - .12) / .35)
    if s > 0: c.save(); c.translate(_w / 2, 470); c.scale(1.35 - .35 * eo(s), 1); c.translate(-_w / 2, -470); c.drawImageRect(IM_S, D, D, BIL, P_(BlendMode=plus, Alphaf=eo(s))); c.restore()
    g = (t - hit - .3) / .75                     # metal üzerinde gezen ışık
    if 0 < g < 1:
        x = 180 + 1050 * g; c.saveLayer(None, P_(BlendMode=plus)); c.drawImageRect(IM_T, D, D, BIL); c.drawPaint(P_(BlendMode=skia.BlendMode.kDstIn, Shader=skia.GradientShader.MakeLinear([(x - 95, 380), (x + 95, 430)], [0, C(0, 0, 0, 255), 0]))); c.restore()
    if hd >= 0: burst(c, hd, _w / 2, 380, 90, 640, (GOLD, C(120, 200, 255), WHITE), 3, 1.1); ring(c, hd, _w / 2, 380, 760, C(150, 205, 255), 12, .7)
    c.restore()
    if hd >= 0: streak(c, cx, cy - 20 * k, W * 1.1, 34, C(120, 190, 255), math.exp(-hd * 3.2)); flash(c, .5 * math.exp(-hd * 14), C(150, 205, 255))
    vignette(c, .8); flash(c, ei((t - (L - .16)) / .16, 2))

# ------------------------------------------------ 2) Phantrail logosu
def logo_lines(scale=1.0):
    if LANG == "en": return [("PHANTRAIL", FLOGO, W * {"V": .157, "H": .140, "S": .157}[FMT] * scale, 4, 0.01, 0)]
    s = W * {"V": .215, "H": .150, "S": .20}[FMT] * scale; return [("GÖLGEN", FLOGO, s, 99, .01, 0), ("SENİ YAKALAMASIN", FMID, s * .41, 0, .06, s * .62)]
def glyphs(scale=1.0):
    out = []
    for txt, face, s, nw, ls, dy in logo_lines(scale):
        f = skia.Font(face, s); ws = [f.measureText(ch) + s * ls for ch in txt]; x = -sum(ws) / 2
        for i, ch in enumerate(txt): out.append((ch, f, s, x, dy, WHITE if i < nw else TEAL, ws[i], face is FLOGO)); x += ws[i]
    return out
def draw_logo(c, cx, cy, scale, state):
    """state(i, n) -> (alfa, ölçek, dx, dy, yankı 0..1, beyazlık)"""
    gl = glyphs(scale); n = len(gl); c.save(); c.translate(cx, cy + (0 if LANG == "en" else -gl[0][2] * .12))
    for ps in range(3):
        for i, (ch, f, s, x, dy, col, w, big) in enumerate(gl):
            if ch == " ": continue
            a, sc, ox, oy, ec, wh = state(i, n)
            if a <= 0: continue
            bl = skia.TextBlob.MakeFromString(ch, f); base = s * .355; c.save(); c.translate(x + w / 2 + ox, dy + oy); c.scale(sc, sc); gx, gy = -w / 2, base
            if ps == 0 and big and ec > 0: c.drawTextBlob(bl, gx - s * .055 * ec, gy + s * .06 * ec, P_(Color=alpha(C(148, 136, 255), .85 * a * ec), Style=skia.Paint.kStroke_Style, StrokeWidth=s * .022))
            if ps == 1: g = C(109, 93, 251) if col == WHITE else TEAL; c.drawTextBlob(bl, gx, gy, P_(Color=alpha(g, .85 * a), MaskFilter=skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, s * (.09 + .12 * wh)), BlendMode=plus))
            if ps == 2:
                c.drawTextBlob(bl, gx, gy, P_(Color=alpha(col, a)))
                if wh > 0: c.drawTextBlob(bl, gx, gy, P_(Color=alpha(WHITE, a * wh), BlendMode=plus))
            c.restore()
    c.restore()
def cube(c, x, y, s, rot, ghost=False, a=1.0):
    c.save(); c.translate(x, y); c.rotate(rot); r = skia.RRect.MakeRectXY(skia.Rect.MakeXYWH(-s / 2, -s / 2, s, s), s * .18, s * .18); col = VIO if ghost else TEAL
    c.drawRRect(r, P_(Color=alpha(col, .9 * a), MaskFilter=skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, s * .38)))
    if ghost:
        c.drawRRect(r, P_(Color=alpha(C(14, 10, 40), a))); c.drawRRect(r, P_(Color=alpha(C(160, 140, 255), a), Style=skia.Paint.kStroke_Style, StrokeWidth=s * .07))
        for e in (-1, 1): c.drawRect(skia.Rect.MakeXYWH(e * s * .17 - s * .05, -s * .1, s * .1, s * .15), P_(Color=alpha(WHITE, a)))
    else: c.drawRRect(r, P_(Color=alpha(WHITE, a))); c.drawRRect(r, P_(Color=alpha(C(130, 255, 236), a), Style=skia.Paint.kStroke_Style, StrokeWidth=s * .07))
    c.restore()
def phantrail(c, t, L):
    """t: bölüm içi zaman, L: süre. Küp yazıyı ışıkla çizerek geçer, gölgesi peşinden gelir; sonra çarpma."""
    c.clear(C(3, 5, 16)); cx, cy = W / 2, H * .47; glow(c, cx, cy, max(W, H) * .62, C(46, 32, 130), .55); grid(c, t, VIO, .55, .66); dust(c, t, 60)
    run = L * .42; hit = L * .56; hd = t - hit; out = ei((t - (L - .28)) / .28, 2); sh = 22 * math.exp(-hd * 7) if hd >= 0 else 0; amp = H * (.10 if FMT != "V" else .06)
    def path(u): x = -W * .15 + W * 1.35 * u; return x, cy + math.sin(u * 9.5 + .4) * amp * (1 - .45 * u)
    c.save(); c.translate(W / 2 + math.sin(t * 95) * sh, H / 2 + math.cos(t * 77) * sh); z = 1 + .05 * clamp((t - hit) / 1.5) * (hd >= 0) + 1.6 * out; c.scale(z, z); c.translate(-W / 2, -H / 2)
    u = eo(t / run, 1.25) if t < run else 1.0; lag = .16
    for off, cols, wd in ((0, (TEAL, WHITE), 1.0), (lag, (VIO, C(190, 175, 255)), .8)):
        ue = clamp(t / run - off, 0, 1.25); us = clamp(ue - .5, 0, 1.25); fade = 1 - clamp((t - run - off * run) / .5)
        if ue > us and fade > 0:
            pts = [path(us + (ue - us) * k / 44) for k in range(45)]
            for k in range(44):
                a = (k / 44) ** 1.6 * fade
                c.drawLine(*pts[k], *pts[k + 1], P_(Color=alpha(cols[0], a * .55), StrokeWidth=W * .034 * wd * (k / 44) + 2, StrokeCap=skia.Paint.kRound_Cap, BlendMode=plus)); c.drawLine(*pts[k], *pts[k + 1], P_(Color=alpha(cols[1], a), StrokeWidth=W * .009 * wd * (k / 44) + 1, StrokeCap=skia.Paint.kRound_Cap))
    head = path(clamp(t / run, 0, 1.25))[0]; gl = glyphs()
    def st(i, n):
        gx = cx + gl[i][3] + gl[i][6] / 2;
        ti = run * (gx + W * .15) / (W * 1.35); d = t - ti - (.05 if not gl[i][7] else 0)
        if d <= 0: return (0, 1, 0, 0, 0, 0)
        q = clamp(d / .16); jit = (rnd(i, int(t * 60)) - .5) * 26 * (1 - q); w = math.exp(-d * 7); ec = 0
        if hd >= 0: ec = eb(hd / .35, 3.2); w = max(w, math.exp(-hd * 9))
        pre = clamp((t - (hit - .1)) / .1) if hd < 0 else 0
        return (min(1, d / .05), 1 + .9 * (1 - eo(q)) + .10 * pre + (.10 * math.exp(-hd * 9) if hd >= 0 else 0), jit, -40 * (1 - eo(q)) + jit * .4, ec, w)
    draw_logo(c, cx, cy, 1.0, st)
    if t < run * 1.3: x, y = path(t / run); cube(c, x, y, W * (.085 if FMT != "H" else .05), t * 620); x, y = path(t / run - lag); cube(c, x, y, W * (.08 if FMT != "H" else .047), t * 620 - 90, True)
    if hd >= 0: burst(c, hd, cx, cy, 130, W * .8, (TEAL, VIO, WHITE), 9, 1.0); ring(c, hd, cx, cy, W * .95, TEAL, 30, .7); ring(c, hd - .07, cx, cy, W * .75, VIO, 20, .7)
    c.restore()
    if hd >= 0: streak(c, cx, cy, W * 1.2, 40, C(110, 230, 255), math.exp(-hd * 3)); flash(c, .55 * math.exp(-hd * 13), C(170, 190, 255))
    vignette(c, .7); flash(c, .9 * ei((t - (L - .1)) / .1, 2), C(150, 230, 255))

# ------------------------------------------------ 3) kapanış
BADGE = skia.Image.open(f"{HERE}/a/badge_{LANG}.png"); BGEND = None
def endcard(c, t, L, bg):
    c.clear(C(3, 5, 16))
    if bg is not None:
        r = cover(27, 48, W, H, .5); c.save(); c.translate(W / 2, H / 2); c.scale(1.15 + .02 * t, 1.15 + .02 * t); c.translate(-W / 2, -H / 2); c.drawImageRect(bg, skia.Rect.MakeWH(27, 48), r, LIN, P_(ColorFilter=grade(.2, 1.25))); c.restore()
    glow(c, W / 2, H * .4, max(W, H) * .6, C(60, 44, 170), .55); grid(c, t * .6, TEAL, .4, .74); dust(c, t, 70, sp=.7)
    ly = {"V": .335, "H": .27, "S": .27}[FMT] * H; sc = {"V": 1.0, "H": .92, "S": .95}[FMT] * (.8 if LANG == "tr" and FMT != "V" else 1); sh = 20 * math.exp(-t * 7); q = eo(t / .13)
    c.save(); c.translate(math.sin(t * 95) * sh, math.cos(t * 77) * sh)
    draw_logo(c, W / 2, ly, sc * (1 + 1.3 * (1 - q)) * (1 + .012 * math.sin(t * 2.2)), lambda i, n: (q, 1, 0, 0, eb((t - .08) / .4, 3), max(math.exp(-t * 8), .75 * math.exp(-((t - 1.7 - i * .05) * 9) ** 2))))
    burst(c, t, W / 2, ly, 120, W * .8, (TEAL, VIO, WHITE), 21, 1.0); ring(c, t, W / 2, ly, W * .9, TEAL, 26, .7); c.restore()
    s = min(W, H * 1.2) / 1080
    def ln(txt, y, size, t0, col, face=F700, a=1.0, mw=.9):
        d = t - t0
        if d <= 0: return
        k = ("son", txt, int(size))
        if k not in CACHE: CACHE[k] = text_img(txt, W * mw, size, col, face)
        e = eo(d / .3); draw_line(c, CACHE[k][0], W / 2, y + 30 * (1 - e), a * e, 1, blurx=30 * (1 - e) if e < .97 else 0)
    T = kurgu.SON[LANG]; f = {"V": (.47, .60, .70, .935), "H": (.475, .685, .845, .928), "S": (.46, .655, .80, .915)}[FMT]
    ln(T[0], H * f[0], (84 if FMT == "V" else 74) * s, .55, [WHITE, C(205, 214, 255)], F900)
    d = t - 1.0
    if d > 0:                                      # rozet: resmî çizim değiştirilmeden, yalnızca ölçeklenerek girer
        bw = {"V": 760, "H": 620, "S": 560}[FMT]; bh = bw * 284 / 964; k = eb(d / .38, 2.2) if d < .38 else 1; y = H * f[1]
        glow(c, W / 2, y, bw * .95, TEAL, .34 * eo(d / .4) * (.8 + .2 * math.sin(t * 5)))
        c.drawImageRect(BADGE, skia.Rect.MakeWH(964, 284), skia.Rect.MakeXYWH(W / 2 - bw * k / 2, y - bh * k / 2, bw * k, bh * k), BIL, P_(Alphaf=clamp(d / .1)))
    ln(T[1], H * f[2], (68 if FMT == "V" else 50) * s, 1.35, [C(150, 255, 238), C(60, 220, 200)], F700)
    for k in (0, 1): ln(T[2 + k], H * f[3] + k * 30, 24 if FMT == "V" else 22, 1.5, [C(200, 208, 232)] * 2, F700, .85, .94)
    vignette(c, .55); flash(c, .6 * math.exp(-t * 12), C(170, 220, 255))
    if t > L - .35: c.drawPaint(P_(Color=C(0, 0, 0, int(255 * ei((t - (L - .35)) / .35, 1.5)))))

# ------------------------------------------------ 4) oynanış sahneleri
HITS = [(t, g) for t, n, g in P["sfx"] if n in ("darbe", "vur")]
def shake(t):
    a = sum(g * (26 if g > .8 else 14) * math.exp(-(t - h) * 8) for h, g in HITS if 0 <= t - h < 1); return math.sin(t * 91) * a, math.cos(t * 71) * a
def panel(c, img, cx, cy, h, ry, rz, cf, split, rim=TEAL):
    w = h * 9 / 16; c.save(); c.translate(cx, cy); per = skia.M44.Rows(skia.V4(1, 0, 0, 0), skia.V4(0, 1, 0, 0), skia.V4(0, 0, 1, 0), skia.V4(0, 0, -1 / 2600, 1)); c.concat(per); c.concat(skia.M44.Rotate(skia.V3(0, 1, 0), math.radians(ry))); c.concat(skia.M44.Rotate(skia.V3(0, 0, 1), math.radians(rz)))
    r = skia.RRect.MakeRectXY(skia.Rect.MakeXYWH(-w / 2, -h / 2, w, h), 44, 44)
    c.drawRRect(r, P_(Color=alpha(rim, .75), MaskFilter=skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, 42)))
    c.save(); c.clipRRect(r, True); put(c, img, r.rect(), 1, cf, split); c.restore()
    c.drawRRect(r, P_(Color=alpha(WHITE, .9), Style=skia.Paint.kStroke_Style, StrokeWidth=4)); c.drawRRect(r, P_(Color=rim, Style=skia.Paint.kStroke_Style, StrokeWidth=9, MaskFilter=skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, 5))); c.restore()
def small(img, n=27, m=48):
    s = skia.Surface(n, m); s.getCanvas().drawImageRect(img, skia.Rect.MakeWH(img.width(), img.height()), skia.Rect.MakeWH(n, m), BIL); return s.makeImageSnapshot()
RIM = [TEAL, VIO, GOLD, BLUE]
def content(c, si, shot, t):
    """Sahnenin geçiş efekti olmadan hâli."""
    d = t - shot["t0"]; L = shot["t1"] - shot["t0"]; img = frame(si, 0, shot, t); drop = B["drop"] <= t < B["kir"] or t >= B["av"]
    pun = math.exp(-((t % .5) * 8)) * (.035 if drop else .012); z = 1.03 + .07 * clamp(d / max(L, 1)) + pun + shot.get("zoom", 0) * eo(d / L, 2); sx, sy = shake(t); rot = (1.1 if si % 2 else -1.1) * (1 - eo(d / .8)) + .5 * math.sin(t * 1.3)
    slow = B["kir"] <= t < B["av"]; cf = grade(.95 if slow else 1.03, .25 if slow else 1.18, 1.1); split = 4 * math.exp(-((t % .5) * 12)) * drop * 1.5 + max(0, abs(sx) - 3) * .8 + (5 if slow else 0)
    if FMT == "S":
        bg = small(img); c.save(); c.translate(W / 2, H / 2); c.scale(1.2 + pun, 1.2 + pun); c.translate(-W / 2, -H / 2); c.drawImageRect(bg, skia.Rect.MakeWH(27, 48), cover(27, 48, W, H), LIN, P_(ColorFilter=grade(.42 if not slow else .25, 1.4 if not slow else .3))); c.restore(); dust(c, t, 34, RIM[si % 4], .5, 2.2)
        q = eo(d / .4, 4); panel(c, img, W / 2 + sx, H * .455 + sy + (1 - q) * 160, H * 1.24 * (1 + pun + .05 * clamp(d / L) + shot.get("zoom", 0) * .5 * eo(d / L, 2)), (9 if si % 2 else -9) * (1 - .5 * clamp(d / L)), rot * .8, cf, split, RIM[si % 4])
    elif FMT == "H":
        side = 1 if shot["yan"] > 0 else -1; bg = small(img); r = cover(27, 48, W, H, .5); c.save(); c.translate(W / 2 + sx, H / 2 + sy); c.scale(1.12 + pun, 1.12 + pun); c.translate(-W / 2, -H / 2); c.drawImageRect(bg, skia.Rect.MakeWH(27, 48), r, LIN, P_(ColorFilter=grade(.5 if not slow else .28, 1.5 if not slow else .3))); c.restore()
        grid(c, t * 1.4, RIM[si % 4], .32, .72); dust(c, t, 40, RIM[si % 4], .55, 2.2)
        if len(shot["klip"]) >= 3:               # üç eğik panel
            for k, (ox, ry) in enumerate(((-W * .325, 26), (W * .325, -26), (0, 0))):
                ci = [1, 2, 0][k]; im = frame(si, ci, shot, t); q = eo((d - .03 * k) / .28, 4); panel(c, im, W / 2 + ox * (1.35 - .35 * q) + sx, H / 2 + sy + (1 - q) * H * (.3 if k < 2 else -.3), H * (.98 if k == 2 else .84) * (1 + pun), ry, 0, cf, split, RIM[(si + k) % 4])
        else: q = eo(d / .45, 4); panel(c, img, W * (.75 if side > 0 else .25) + sx + side * (1 - q) * 240 - side * d * 6, H / 2 + sy, H * (1.0 + pun + .04 * d / max(1, L)), side * (-24 + 9 * clamp(d / L) + 40 * (1 - q)), side * 1.5, cf, split, RIM[si % 4])
    else:
        cy = .5 if FMT == "V" else .60; r = cover(img.width(), img.height(), W, H, cy); fx, fy = W / 2, H * .6
        c.save(); c.translate(fx + sx, fy + sy); c.rotate(rot); c.scale(z, z); c.translate(-fx, -fy); put(c, img, r, 1, cf, split); c.restore()
    vignette(c, .75 if not slow else 1.0)
OFF = skia.Surface(W, H)
def game(c, t):
    S = P["sahne"]; si = next(i for i, s in enumerate(S) if s["t0"] <= t < s["t1"]); s = S[si]; d = t - s["t0"]; rem = s["t1"] - t
    for k in [k for k in list(OPEN) if k[0] < si]: OPEN.pop(k).close()
    tin = s.get("gir", "whip"); tout = S[si + 1].get("gir", "whip") if si + 1 < len(S) else "yok"; T_ = .13
    mode, u = (tin, 1 - d / T_) if d < T_ and tin != "yok" else ((tout, -(1 - rem / .08)) if rem < .08 and tout in ("whip", "whipy", "zoom") else (None, 0))
    if mode is None: content(c, si, s, t)
    else:
        content(OFF.getCanvas(), si, s, t); im = OFF.makeImageSnapshot(); a = abs(u); full = skia.Rect.MakeWH(W, H); c.clear(0xFF000000)
        if mode in ("whip", "whipy"):
            o = u ** 3 * .55; v = mode == "whipy"; sg = 90 * a + .1; c.saveLayer(None, P_(ImageFilter=skia.ImageFilters.Blur(.1 if v else sg, sg if v else .1, skia.TileMode.kMirror)))
            for k in (-1, 0, 1): c.drawImage(im, 0 if v else (o + k) * W, (o + k) * H if v else 0)
            c.restore()
        elif mode == "zoom":
            for k in range(7): q = 1 + (.62 * a ** 1.5) * (.35 + k / 7); c.save(); c.translate(W / 2, H / 2); c.scale(q, q); c.translate(-W / 2, -H / 2); c.drawImage(im, 0, 0, BIL, P_(Alphaf=1 if k == 0 else 1 / (k + 1))); c.restore()
        else:                                    # sayısal bozulma
            c.drawImage(im, 0, 0); f = int(t * 60)
            for k in range(16): y = rnd(k, f) * H; h = (.01 + .06 * rnd(k, f + 1)) * H; ox = (rnd(k, f + 2) - .5) * W * .45 * a; r = skia.Rect.MakeXYWH(0, y, W, h); c.drawImageRect(im, r, r.makeOffset(ox, 0), BIL, P_(ColorFilter=CH[k % 3], BlendMode=plus) if k % 3 else None)
        if u > 0: flash(c, .5 * u ** 3 * (1.6 if tin == "zoom" else 1))
    for h, g in HITS:
        if g > .8 and 0 <= t - h < .9 and t >= B["hook"]: flash(c, .55 * math.exp(-(t - h) * 12)); streak(c, W / 2, H * .5, W * 1.2, 30, C(110, 230, 255), .8 * math.exp(-(t - h) * 5))
    texts(c, t, s["yan"])

def main():
    global BGEND
    surf = skia.Surface(W, H); c = surf.getCanvas(); n = int(DUR * FPS)
    if "--kare" in sys.argv: ts = [float(x) for x in sys.argv[sys.argv.index("--kare") + 1].split(",")]; ff = None
    elif "--aralik" in sys.argv:
        a, b = map(int, sys.argv[sys.argv.index("--aralik") + 1].split(",")); ts = [i / FPS for i in range(a, b)]
        ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{W}x{H}", "-r", "60", "-i", "-", "-c:v", "libx264", "-preset", "medium", "-threads", "2", "-profile:v", "high", "-crf", "18", "-maxrate", "11M", "-bufsize", "22M", "-vf", "scale=out_color_matrix=bt709:out_range=tv", "-pix_fmt", "yuv420p", "-color_primaries", "bt709", "-color_trc", "bt709", "-colorspace", "bt709", "-r", "60", OUT], stdin=subprocess.PIPE)
    else:
        ts = [i / FPS for i in range(n)]
        ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{W}x{H}", "-r", "60", "-i", "-", "-i", P["wav"], "-af", "loudnorm=I=-14:TP=-1.2:LRA=11,aresample=48000", "-c:v", "libx264", "-preset", "medium", "-profile:v", "high", "-crf", "19", "-maxrate", "11M", "-bufsize", "22M", "-pix_fmt", "yuv420p", "-color_primaries", "bt709", "-color_trc", "bt709", "-colorspace", "bt709", "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", "-t", str(DUR), OUT], stdin=subprocess.PIPE)
    last = None
    for t in ts:
        t += 1e-5; c.save()
        if t < B["logo"]: lumos(c, t, B["logo"])
        elif t < B["hook"]: phantrail(c, t - B["logo"], B["hook"] - B["logo"])
        elif t < B["son"]: game(c, t); last = True
        else:
            if BGEND is None: s = P["sahne"][-1]; BGEND = small(frame(len(P["sahne"]) - 1, 0, s, B["son"] - .05))
            endcard(c, t - B["son"], DUR - B["son"], BGEND)
        c.restore()
        if ff: ff.stdin.write(surf.toarray(colorType=skia.kRGBA_8888_ColorType).tobytes())
        else: surf.makeImageSnapshot().save(f"{OUT}_{t:06.2f}.jpg", skia.kJPEG, 88)
    if ff: ff.stdin.close(); sys.exit(ff.wait())
main()
