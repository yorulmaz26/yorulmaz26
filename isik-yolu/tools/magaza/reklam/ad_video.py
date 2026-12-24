#!/usr/bin/env python3
"""Prismway reklam fragmanı (30/60 sn; 9:16, 1:1, 16:9; İngilizce/Türkçe). Gerçek oynanış kayıtlarından (PromoCaptureTest.adClips, 60 FPS).

Akış: Magic Lumos Software açılışı (2 sn) → oyun logosu (2 sn) → oynanış → kapanış kartı (resmî Google Play rozeti).
Kullanım (isik-yolu klasöründen; dil başına ayrı kayıt):
  ./gradlew :app:testDebugUnitTest --tests '*PromoCaptureTest.adClips' -PpromoDir=KAYIT_EN -PpromoLang=en -PpromoAd
  python3 tools/magaza/reklam/music.py 30 MUZIK/music30.wav ; python3 tools/magaza/reklam/music.py 60 MUZIK/music60.wav
  AD_LANG=en AD_MUSIC_DIR=MUZIK python3 tools/magaza/reklam/ad_video.py KAYIT_EN 30 v cikti.mp4   # v | h | s ; AD_LANG=tr
Gereken: Python 3, numpy, scipy, Pillow, ffmpeg (libx264, aac).
"""
import json, os, sys, subprocess, math, wave
from multiprocessing import Pool
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
sys.path.insert(0, ROOT + "/tools/magaza")
import logos as LG  # noqa
FONTS = ROOT + "/RELEASE_PACKAGE/05_Trailers/Source_Files/kit/fonts"
SOUNDS = ROOT + "/app/src/main/res/raw"
FPS = 60
LANG = os.environ.get("AD_LANG", "en")
HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.environ.get("AD_ASSETS", os.path.join(HERE, "assets"))
def tr(x): return (x[1] if LANG == "tr" else x[0]) if isinstance(x, tuple) else x
CYAN = (90, 232, 255); GOLD = (255, 200, 70); WHITE = (255, 255, 255); NAVY = (14, 18, 46)

def font(name, size): return ImageFont.truetype(os.path.join(FONTS, name), size)

# ---------- klipler ----------
class Clip:
    def __init__(self, rec, name):
        self.dir = os.path.join(rec, "clips", name)
        m = json.load(open(os.path.join(self.dir, "events.json")))
        self.n, self.w, self.h, self.events = m["frames"], m["w"], m["h"], m["events"]
        self._cache = {}
    def frame(self, i):
        i = max(0, min(self.n - 1, int(i)))
        if i not in self._cache:
            if len(self._cache) > 6: self._cache.pop(next(iter(self._cache)))
            self._cache[i] = Image.open(os.path.join(self.dir, "%05d.jpg" % i)).convert("RGB")
        return self._cache[i]
    def at(self, x):  # kesirli kare: karıştır
        i = math.floor(x); f = x - i
        a = self.frame(i)
        if f < 0.15 or i + 1 >= self.n: return a
        if f > 0.85: return self.frame(i + 1)
        return Image.blend(a, self.frame(i + 1), f)
    def moves(self): return [e for e in self.events if e["k"] in ("rotate", "push")]
    def taps(self): return [e for e in self.events if e["k"] in ("tap", "drag")]
    def win(self):
        w = [e["f"] for e in self.events if e["k"] == "win"]
        return w[0] if w else None

# ---------- yazı ----------
def text_img(txt, size, color=WHITE, glow=CYAN, track=0.02, fname="Roboto-Black.ttf", glow_r=18, glow_a=0.85, maxw=None):
    f = font(fname, size)
    while maxw and size > 30:
        w = sum(f.getlength(c) for c in txt) + track * size * (len(txt) - 1)
        if w <= maxw: break
        size = int(size * 0.94); f = font(fname, size)
    w = int(sum(f.getlength(c) for c in txt) + track * size * (len(txt) - 1))
    asc, desc = f.getmetrics(); h = asc + desc
    pad = glow_r * 3 if glow else 4
    im = Image.new("RGBA", (w + 2 * pad, h + 2 * pad), (0, 0, 0, 0))
    d = ImageDraw.Draw(im); x = pad
    for c in txt:
        d.text((x, pad), c, font=f, fill=color + (255,)); x += f.getlength(c) + track * size
    if glow:
        a = im.split()[3].filter(ImageFilter.GaussianBlur(glow_r))
        g = Image.new("RGBA", im.size, glow + (0,)); g.putalpha(a.point(lambda v: int(v * glow_a)))
        out = Image.alpha_composite(g, im)
        # ikinci geniş hale
        a2 = im.split()[3].filter(ImageFilter.GaussianBlur(glow_r * 3))
        g2 = Image.new("RGBA", im.size, glow + (0,)); g2.putalpha(a2.point(lambda v: int(v * 0.35)))
        return Image.alpha_composite(g2, out)
    return im

def ease_out(t): t = max(0., min(1., t)); return 1 - (1 - t) ** 3
def ease_back(t):
    t = max(0., min(1., t)); c1 = 1.9; c3 = c1 + 1
    return 1 + c3 * (t - 1) ** 3 + c1 * (t - 1) ** 2

class Text:
    """Kinetik yazı: start/end (shot içi kare), stil: slam (büyükten çarpar), rise (alttan kayar), kicker."""
    def __init__(self, txt, start, end, style="slam", size=150, y=None, color=WHITE, glow=CYAN, fname="Roboto-Black.ttf", track=0.02):
        self.txt, self.start, self.end, self.style, self.size, self.y = tr(txt), start, end, style, size, y
        self.color, self.glow, self.fname, self.track = color, glow, fname, track
        self.img = None
    def render(self, canvas, k, W, ybase, maxw):
        if not (self.start <= k < self.end): return
        if self.img is None:
            self.img = text_img(self.txt, self.size, self.color, self.glow, self.track, self.fname,
                                glow_r=max(6, self.size // 8), maxw=maxw)
        t = k - self.start; rem = self.end - k
        a = 1.0; sc = 1.0; dy = 0
        if self.style == "slam":
            p = min(1., t / 8.); sc = 1.0 + 0.45 * (1 - ease_out(p)); a = min(1., t / 4.)
        elif self.style == "rise":
            p = ease_out(t / 12.); dy = int(60 * (1 - p)); a = min(1., t / 8.)
        elif self.style == "pop":
            sc = 0.6 + 0.4 * ease_back(t / 12.); a = min(1., t / 5.)
        if rem < 7:
            a *= rem / 7.; sc *= 1 + 0.06 * (1 - rem / 7.)
        im = self.img
        if abs(sc - 1) > 0.005:
            im = im.resize((max(1, int(im.width * sc)), max(1, int(im.height * sc))), Image.BILINEAR)
        if a < 1: im = im.copy(); im.putalpha(im.split()[3].point(lambda v: int(v * a)))
        y = ybase + (self.y or 0) + dy
        canvas.alpha_composite(im, (int(W / 2 - im.width / 2), int(y - im.height / 2)))

# ---------- efektler ----------
_vign = {}
def vignette(W, H, strength=0.55):
    k = (W, H)
    if k not in _vign:
        y, x = np.ogrid[-1:1:H * 1j, -1:1:W * 1j]
        r = np.sqrt((x * W / max(W, H)) ** 2 + (y * H / max(W, H)) ** 2) / 0.95
        _vign[k] = np.clip(1 - strength * np.clip(r - 0.45, 0, None) ** 1.6, 0, 1).astype(np.float32)[..., None]
    return _vign[k]
_grad = {}
def top_gradient(W, H, h, a=0.75):
    k = (W, H, h, a)
    if k not in _grad:
        g = np.zeros((H, 1), np.float32); hh = min(h, H)
        g[:hh, 0] = a * (1 - np.linspace(0, 1, hh)) ** 1.4
        _grad[k] = g[..., None]
    return _grad[k]

def bloom(img, strength=0.55, thr=150):
    W, H = img.size
    sm = img.resize((W // 6, H // 6), Image.BILINEAR)
    br = sm.point(lambda v: max(0, v - thr) * 255 // (255 - thr))
    b1 = br.filter(ImageFilter.GaussianBlur(4)).resize((W, H), Image.BILINEAR)
    b2 = br.filter(ImageFilter.GaussianBlur(14)).resize((W, H), Image.BILINEAR)
    a = np.asarray(img, np.float32)
    a = a + strength * (np.asarray(b1, np.float32) * 0.7 + np.asarray(b2, np.float32) * 0.9)
    return a

def grade(a, W, H, text_band=0.0, band_h=0):
    a = (a - 128) * 1.06 + 128  # kontrast
    lum = a.mean(axis=2, keepdims=True)
    a = lum + (a - lum) * 1.12  # doygunluk
    a *= vignette(W, H)
    if text_band > 0: a *= 1 - top_gradient(W, H, band_h, 0.9 * text_band)
    return a

def chroma(a, amt):
    s = int(round(amt))
    if s < 1: return a
    out = a.copy(); out[:, s:, 0] = a[:, :-s, 0]; out[:, :-s, 2] = a[:, s:, 2]
    return out

_grain = None
def grain(a, k):
    global _grain
    if _grain is None:
        r = np.random.default_rng(3); _grain = [r.normal(0, 2.5, (540, 540, 1)).astype(np.float32) for _ in range(6)]
    g = _grain[k % 6]; H, W = a.shape[:2]
    reps = (H // 540 + 1, W // 540 + 1, 1)
    return a + np.tile(g, reps)[:H, :W]

def sweep(W, H, p, color=(180, 240, 255), width=0.22, alpha=0.75):
    """Köşegen ışık süpürmesi (p: 0..1)."""
    y, x = np.ogrid[0:H, 0:W]
    u = (x / W + 0.35 * y / H) / 1.35
    c = -width + p * (1 + 2 * width)
    m = np.clip(1 - np.abs(u - c) / width, 0, 1) ** 2.2 * alpha
    return m.astype(np.float32)[..., None] * np.array(color, np.float32)

# ---------- çekim ----------
class Shot:
    def __init__(self, clip, a, b, length, texts=(), zoom=(1.0, 1.12), focus=None, slow=None, flash_in=True, win_fx=True,
                 sweep_in=False, band=True, kind="game", whoosh=False):
        self.clip, self.a, self.b, self.length, self.texts = clip, a, b, length, list(texts)
        self.zoom, self.focus, self.slow, self.flash_in, self.win_fx = zoom, focus, slow, flash_in, win_fx
        self.sweep_in, self.band, self.kind, self.whoosh = sweep_in, band, kind, whoosh
        self.remap()
    def remap(self):
        if self.kind != "game": self.src = None; return
        a, b = self.a, self.b
        w = np.ones(max(2, b - a), np.float64)
        win = self.clip.win()
        if self.slow and win is not None and a <= win < b:
            f, pre, post = self.slow
            lo, hi = max(a, win - pre), min(b, win + post)
            w[lo - a:hi - a] = 1.0 / f
        cum = np.concatenate([[0], np.cumsum(w)])
        tgt = np.linspace(0, cum[-1] * (1 - 1e-9), self.length)
        self.src = a + np.interp(tgt, cum, np.arange(len(cum)))
        self.win_out = None
        if win is not None and a <= win < b:
            idx = np.nonzero(self.src >= win)[0]
            self.win_out = int(idx[0]) if len(idx) else None
        self.move_out = []
        for e in self.clip.moves():
            if a <= e["f"] < b:
                idx = np.nonzero(self.src >= e["f"])[0]
                if len(idx): self.move_out.append((int(idx[0]), e))

    def sfx(self):
        out = []
        for k, e in getattr(self, "move_out", []): out.append((k, e["k"]))
        if getattr(self, "win_out", None) is not None: out.append((self.win_out, "win"))
        return out

# ---------- düzen ----------
class Layout:
    def __init__(self, fmt):
        self.fmt = fmt
        self.W, self.H = {"v": (1080, 1920), "s": (1080, 1080), "h": (1920, 1080)}[fmt]
        if fmt == "h":
            self.dev_h = 1000; self.dev_w = int(self.dev_h * 1080 / 1920)
            self.mask = Image.new("L", (self.dev_w, self.dev_h), 0)
            ImageDraw.Draw(self.mask).rounded_rectangle([0, 0, self.dev_w - 1, self.dev_h - 1], 46, fill=255)
            sh = Image.new("L", (self.W, self.H), 0)
            self.shadow = sh
    def text_y(self):
        return {"v": 330, "s": 175, "h": 540}[self.fmt]
    def text_maxw(self):
        return {"v": 980, "s": 980, "h": 860}[self.fmt]

    def camera(self, img, z, fx, fy, out_w, out_h, shake=(0, 0)):
        sw, sh = img.size
        cw = sw / z; ch = cw * out_h / out_w
        if ch > sh: ch = sh / z; cw = ch * out_w / out_h
        x0 = min(max(fx - cw / 2, 0), sw - cw) + shake[0]; y0 = min(max(fy - ch / 2, 0), sh - ch) + shake[1]
        x0 = min(max(x0, 0), sw - cw); y0 = min(max(y0, 0), sh - ch)
        return img.resize((out_w, out_h), Image.BILINEAR, box=(x0, y0, x0 + cw, y0 + ch))

def render_shot(args):
    fmt, rec, si, spec, out_path = args
    L = Layout(fmt); W, H = L.W, L.H
    shot = build_shot(rec, spec)
    ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
                           "-i", "-", "-c:v", "libx264", "-preset", "medium", "-crf", "12", "-pix_fmt", "yuv444p", out_path],
                          stdin=subprocess.PIPE)
    rng = np.random.default_rng(si)
    for k in range(shot.length):
        frame = compose(L, shot, k, rng, si)
        ff.stdin.write(frame.tobytes())
    ff.stdin.close(); ff.wait()
    return out_path

def compose(L, shot, k, rng, si):
    W, H = L.W, L.H
    p = k / max(1, shot.length - 1)
    # vurgu zarfı (kazanma anı)
    hit = 0.0
    if shot.win_fx and getattr(shot, "win_out", None) is not None and k >= shot.win_out:
        hit = math.exp(-(k - shot.win_out) / 9.0)
    shake = (0, 0)
    if hit > 0.05: shake = (rng.normal(0, 9 * hit), rng.normal(0, 9 * hit))
    if shot.kind == "game":
        src = shot.clip.at(shot.src[k])
        z = shot.zoom[0] + (shot.zoom[1] - shot.zoom[0]) * (0.5 - 0.5 * math.cos(math.pi * p)) + 0.07 * hit
        fx, fy = shot.focus or (540, 980)
        if L.fmt in ("v", "s"):
            if L.fmt == "s":
                z = max(1.0, z * 0.9)
                if shot.focus is None: fy = 890
            img = L.camera(src, z, fx, fy, W, H, shake)
            a = bloom(img, 0.5 + 0.3 * hit)
            band = 1.0 if (shot.band and any(t.start <= k < t.end for t in shot.texts)) else 0.0
            a = grade(a, W, H, band, int(H * (0.42 if L.fmt == "v" else 0.45)))
        else:
            # yatay: bulanık arka plan + cihaz
            bgsrc = src.resize((108, 192), Image.BILINEAR)
            bg = L.camera(bgsrc, 1.0, 54, 98, 192, 108).filter(ImageFilter.GaussianBlur(5)).resize((W, H), Image.BILINEAR)
            bga = np.asarray(bg, np.float32) * 0.38
            canvas = Image.fromarray(np.clip(bga, 0, 255).astype(np.uint8)).convert("RGBA")
            dev = L.camera(src, z, fx, fy, L.dev_w, L.dev_h, shake)
            right = (si % 2 == 0) if shot.texts else None
            dx = (W - L.dev_w - 170) if right else (170 if right is False else (W - L.dev_w) // 2)
            dy = (H - L.dev_h) // 2
            glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ImageDraw.Draw(glow).rounded_rectangle([dx - 14, dy - 14, dx + L.dev_w + 14, dy + L.dev_h + 14], 56, fill=CYAN + (int(90 + 120 * hit),))
            canvas = Image.alpha_composite(canvas, glow.filter(ImageFilter.GaussianBlur(28)))
            canvas.paste(dev, (dx, dy), L.mask)
            a = bloom(canvas.convert("RGB"), 0.45 + 0.3 * hit)
            a = grade(a, W, H)
            shot._tx_center = (dx + L.dev_w + (W - dx - L.dev_w) / 2) if right is False else (dx / 2 if right else W / 2)
    else:
        a = shot.kind_render(L, k)
    # geçiş: giriş parlaması ve süpürme
    big = shot.sweep_in or shot.kind == "end"
    fl_n, fl_a = (10, 0.7) if big else (5, 0.28)
    if shot.flash_in and k < fl_n:
        f = (1 - k / float(fl_n)) ** 2
        a = a * (1 - 0.2 * f) + np.array([200, 245, 255], np.float32) * fl_a * f
    if shot.sweep_in and k < 26:
        a = a + sweep(W, H, k / 26.0)
    if hit > 0.02:
        a = a + np.array([255, 240, 200], np.float32) * 0.22 * hit ** 2
    a = chroma(a, 8 * hit + (5 * (1 - k / 6.0) if (shot.flash_in and k < 6) else 0))
    a = grain(a, k)
    img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGBA")
    if shot.texts:
        if L.fmt == "h" and shot.kind == "game":
            cx = shot._tx_center
            lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            for t in shot.texts: t.render(lay, k, int(cx * 2), L.text_y(), L.text_maxw())
            img = Image.alpha_composite(img, lay)
        else:
            for t in shot.texts: t.render(img, k, W, L.text_y() if shot.kind == "game" else 0, L.text_maxw())
    return np.asarray(img.convert("RGB"))

# ---------- kapanış kartı ----------
class _Card(Shot):
    """Oyun görüntüsü olmayan, tamamen çizilen sahnelerin ortak tabanı."""
    flash_in, sweep_in, win_fx, whoosh = True, False, False, False

    def __init__(self, length):
        self.length, self.texts, self.kind = length, [], "card"
        self.win_out = None; self.move_out = []
        self._cache = None

    def sfx(self): return []


def _navy_bg(W, H, cy_frac):
    bgc = np.zeros((H, W, 3), np.float32)
    yy, xx = np.ogrid[0:H, 0:W]
    r = np.sqrt((xx - W / 2) ** 2 + (yy - H * cy_frac) ** 2) / max(W, H)
    bgc[:] = np.array(NAVY, np.float32)
    bgc += (np.array([60, 70, 170], np.float32) * np.clip(1 - r * 1.8, 0, 1)[..., None] ** 2)
    return bgc


def _rays(W, H, cx, cy, k, amt):
    yy, xx = np.ogrid[0:H, 0:W]
    ang = np.arctan2(yy - cy, xx - cx)
    rays = (0.5 + 0.5 * np.cos(ang * 6 + k * 0.035)) ** 6
    rr = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / max(W, H)
    return np.array([90, 140, 255], np.float32) * (rays * np.clip(1 - rr * 1.6, 0, 1) * 0.35 * amt)[..., None]


def _alpha(im, a):
    if a >= 0.999: return im
    im = im.copy(); im.putalpha(im.split()[3].point(lambda v: int(v * max(0.0, a)))); return im


def _brand():
    return ("IŞIK YOLU", "PRISMWAY") if LANG == "tr" else ("PRISMWAY", "IŞIK YOLU")


class StudioIntro(_Card):
    """Magic Lumos Software açılışı: devre deseni içinden ışıkla açılan logo, parıltı süpürmesi, beyaz çakmayla çıkış."""
    flash_in = False
    def kind_render(self, L, k):
        W, H = L.W, L.H
        if self._cache is None:
            src = Image.open(os.path.join(ASSETS, "studio_logo.png")).convert("RGB")
            sw, sh = src.size
            # arka plan: logonun kendisi, ekranı kaplayacak şekilde, bulanık ve koyu
            sc = max(W / sw, H / sh)
            bg = src.resize((int(sw * sc) + 2, int(sh * sc) + 2), Image.BILINEAR)
            bg = bg.crop(((bg.width - W) // 2, (bg.height - H) // 2, (bg.width - W) // 2 + W, (bg.height - H) // 2 + H))
            bg = bg.filter(ImageFilter.GaussianBlur(18 if L.fmt != "h" else 0))
            bga = np.asarray(bg, np.float32) * (0.55 if L.fmt != "h" else 1.0)
            # keskin logo katmanı: yazı genişliği ekranın ~%90'ı (yatayda tam kaplama)
            if L.fmt == "h":
                fw = W
            else:
                fw = int(W * 1.38)
            fh = int(sh * fw / sw)
            fg = src.resize((fw, fh), Image.LANCZOS)
            m = np.ones((fh, fw), np.float32)
            if L.fmt != "h":
                e = int(fh * 0.22)
                ramp = np.linspace(0, 1, e) ** 1.5
                m[:e] *= ramp[:, None]; m[-e:] *= ramp[::-1][:, None]
                e2 = int(fw * 0.10)
                r2 = np.linspace(0, 1, e2)
                m[:, :e2] *= r2[None, :]; m[:, -e2:] *= r2[::-1][None, :]
            self._cache = dict(bg=bga, fg=np.asarray(fg, np.float32), fm=m, fw=fw, fh=fh)
        c = self._cache
        n = self.length
        # kamera: yavaş geri çekilme, çıkışta hızlı yaklaşma
        z = 1.10 - 0.10 * ease_out(k / (n * 0.8))
        if k > n - 16: z += 0.25 * ((k - (n - 16)) / 16.0) ** 2
        a = c["bg"].copy()
        a = np.asarray(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).resize((W, H), Image.BILINEAR,
                       box=(W * (1 - 1 / z) / 2, H * (1 - 1 / z) / 2, W * (1 + 1 / z) / 2, H * (1 + 1 / z) / 2)), np.float32)
        fw, fh = int(c["fw"] * z), int(c["fh"] * z)
        fg = np.asarray(Image.fromarray(c["fg"].astype(np.uint8)).resize((fw, fh), Image.BILINEAR), np.float32)
        fm = np.asarray(Image.fromarray((c["fm"] * 255).astype(np.uint8)).resize((fw, fh), Image.BILINEAR), np.float32) / 255
        # ışıkla açılma: merkezden genişleyen yatay şerit
        p = ease_out((k - 4) / 30.0)
        yy, xx = np.ogrid[0:fh, 0:fw]
        reveal = np.clip((p * fw * 0.62 - np.abs(xx - fw / 2)) / (fw * 0.06), 0, 1) * np.ones((fh, 1))
        line = np.exp(-((np.abs(xx - fw / 2) - p * fw * 0.62) / (fw * 0.012)) ** 2) * (1 - p) * np.exp(-((yy - fh * 0.52) / (fh * 0.18)) ** 2)
        x0, y0 = (W - fw) // 2, (H - fh) // 2 + (int(H * 0.0) if L.fmt != "h" else 0)
        # yapıştırma (ekrandan taşan kısım kırpılır)
        sx0, sy0 = max(0, -x0), max(0, -y0)
        dx0, dy0 = max(0, x0), max(0, y0)
        ww, hh = min(fw - sx0, W - dx0), min(fh - sy0, H - dy0)
        mm = (fm * reveal)[sy0:sy0 + hh, sx0:sx0 + ww, None]
        a[dy0:dy0 + hh, dx0:dx0 + ww] = a[dy0:dy0 + hh, dx0:dx0 + ww] * (1 - mm) + fg[sy0:sy0 + hh, sx0:sx0 + ww] * mm
        a[dy0:dy0 + hh, dx0:dx0 + ww] += (np.array([200, 235, 255], np.float32) * 1.6 * line[sy0:sy0 + hh, sx0:sx0 + ww, None])
        # parıltı süpürmesi
        if 44 <= k < 84:
            a = a + sweep(W, H, (k - 44) / 40.0, (255, 235, 190), 0.12, 0.45)
        # girişte siyahtan açılma
        if k < 10: a *= (k / 10.0) ** 1.5
        # çıkış: beyaz çakma
        if k > n - 10:
            f = ((k - (n - 10)) / 10.0) ** 2
            a = a * (1 - f) + np.array([235, 248, 255], np.float32) * f
        return a


class GameLogoIntro(_Card):
    """Oyun logosu: amblem yaylanarak gelir, şok halkası, ad ışıkla 'yazılır', alt ad açılır, parıltı, çıkış."""
    flash_in = False

    def kind_render(self, L, k):
        W, H = L.W, L.H
        v, s = L.fmt == "v", L.fmt == "s"
        main, second = _brand()
        if self._cache is None:
            cy = 0.40 if v else 0.36
            ems = 600 if v else (380 if s else 400)
            self._cache = dict(bg=_navy_bg(W, H, cy), cy=H * cy, ems=ems, em=LG.emblem(ems),
                               title=text_img(main, 200 if v else (160 if s else 180), WHITE, CYAN, 0.08, glow_r=24, maxw=W - 110),
                               sub=text_img(second, 56 if v else 46, (200, 215, 255), None, 0.5, "Roboto-Bold.ttf"))
        c = self._cache; n = self.length
        cx, cy = W / 2, c["cy"] - (0 if L.fmt != "h" else 60)
        a = c["bg"] + _rays(W, H, cx, cy, k, min(1, k / 16))
        # şok halkası
        if 6 <= k < 40:
            q = (k - 6) / 34.0
            yy, xx = np.ogrid[0:H, 0:W]
            rr = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
            R = 60 + q * max(W, H) * 0.55
            ring = np.exp(-((rr - R) / (14 + 30 * q)) ** 2) * (1 - q) ** 1.5
            a = a + np.array([150, 230, 255], np.float32) * ring[..., None] * 1.2
        if k < 8: a = a + np.array([235, 248, 255], np.float32) * (1 - k / 8.0) ** 2 * 0.9
        img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGBA")
        # amblem
        e = ease_back(k / 22.0)
        sz = max(2, int(c["ems"] * (0.2 + 0.8 * e)))
        if k > n - 14: sz = int(sz * (1 + 0.6 * ((k - (n - 14)) / 14.0) ** 2))
        em = _alpha(c["em"].resize((sz, sz), Image.LANCZOS), min(1, k / 6.0))
        img.alpha_composite(em, (int(cx - sz / 2), int(cy - sz / 2)))
        # ad: soldan sağa ışıkla yazılır
        t = c["title"]
        ty = cy + c["ems"] * 0.55 + (40 if v else 10)
        if k >= 16:
            p = ease_out((k - 16) / 26.0)
            tw = t.width
            edge = int(p * (tw + 60))
            m = np.clip((edge - np.arange(tw)) / 40.0, 0, 1).astype(np.float32)
            ta = np.asarray(t, np.float32).copy()
            ta[..., 3] *= m[None, :]
            ti = Image.fromarray(ta.astype(np.uint8), "RGBA")
            x0 = int(cx - tw / 2); y0 = int(ty - t.height / 2)
            img.alpha_composite(ti, (x0, y0))
            if p < 1:  # yazma ucunda parlama
                fl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                fx = x0 + edge - 20
                ImageDraw.Draw(fl).ellipse([fx - 70, ty - 110, fx + 70, ty + 110], fill=(190, 240, 255, int(200 * (1 - p))))
                img = Image.alpha_composite(img, fl.filter(ImageFilter.GaussianBlur(30)))
        # alt ad: harf aralığı açılarak belirir
        if k >= 36:
            q = ease_out((k - 36) / 18.0)
            sb = c["sub"]
            sc = 0.85 + 0.15 * q
            sbi = _alpha(sb.resize((int(sb.width * sc), int(sb.height * sc)), Image.BILINEAR), q)
            img.alpha_composite(sbi, (int(cx - sbi.width / 2), int(ty + t.height * 0.42 - sbi.height / 2 + (1 - q) * 20)))
        a = np.asarray(img.convert("RGB"), np.float32)
        if 58 <= k < 92:
            a = a + sweep(W, H, (k - 58) / 34.0, (200, 240, 255), 0.14, 0.4)
        if k > n - 8:
            f = ((k - (n - 8)) / 8.0) ** 2
            a = a * (1 - f) + np.array([235, 248, 255], np.float32) * f * 0.85
        return a


class EndCard(_Card):
    def __init__(self, length):
        super().__init__(length)
        self.kind = "end"
        self.cta = tr(("DOWNLOAD FREE", "ÜCRETSİZ İNDİR"))
        self.tagline = tr(("Guide the light, find the way.", "Işığı yönlendir, yolu bul."))

    def kind_render(self, L, k):
        W, H = L.W, L.H
        v, s = L.fmt == "v", L.fmt == "s"
        main, second = _brand()
        if self._cache is None:
            em_size = 560 if v else (300 if s else 290)
            badge = Image.open(os.path.join(ASSETS, "badge_%s.png" % ("tr" if LANG == "tr" else "en"))).convert("RGBA")
            bh = 150 if v else (104 if s else 104)
            badge = badge.resize((int(badge.width * bh / badge.height), bh), Image.LANCZOS)
            self._cache = dict(bg=_navy_bg(W, H, 0.40 if v else 0.36), em=LG.emblem(em_size), ems=em_size,
                               title=text_img(main, 190 if v else (140 if s else 160), WHITE, CYAN, 0.08, glow_r=22, maxw=W - 120),
                               tr=text_img(second, 52 if v else 40, (200, 215, 255), None, 0.45, "Roboto-Bold.ttf"),
                               tag=text_img(self.tagline, 50 if v else 40, CYAN, None, 0.0, "Roboto-Bold.ttf", maxw=W - 140),
                               cta=text_img(self.cta, 64 if v else 50, NAVY, None, 0.06, "Roboto-Black.ttf"),
                               badge=badge,
                               studio=text_img("MAGIC LUMOS SOFTWARE", 28 if v else 24, (170, 185, 225), None, 0.3, "Roboto-Medium.ttf"),
                               legal=text_img("Google Play and the Google Play logo are trademarks of Google LLC.", 18 if v else 15,
                                              (130, 145, 190), None, 0.0, "Roboto-Medium.ttf"))
        c = self._cache
        cx, cy = W / 2, H * (0.30 if v else (0.25 if s else 0.24))
        a = c["bg"] + _rays(W, H, cx, cy, k, min(1, k / 20))
        img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGBA")
        t = k
        e = ease_back(t / 22.0)
        sz = max(2, int(c["ems"] * (0.5 + 0.5 * e)))
        img.alpha_composite(_alpha(c["em"].resize((sz, sz), Image.LANCZOS), min(1, t / 10)), (int(cx - sz / 2), int(cy - sz / 2)))

        def put(im, y, start, dur=14, rise=True):
            if t < start: return
            q = ease_out((t - start) / dur)
            dy = int(40 * (1 - q)) if rise else 0
            img.alpha_composite(_alpha(im, q), (int(W / 2 - im.width / 2), int(y - im.height / 2 + dy)))
        if L.fmt == "h":
            ys = dict(title=455, tr=552, tag=622, cta=730, badge=865, studio=985, legal=1050)
        elif s:
            ys = dict(title=470, tr=560, tag=628, cta=735, badge=868, studio=985, legal=1050)
        else:
            ys = dict(title=960, tr=1070, tag=1170, cta=1360, badge=1560, studio=1760, legal=1860)
        put(c["title"], ys["title"], 10, 16)
        put(c["tr"], ys["tr"], 18)
        put(c["tag"], ys["tag"], 26)
        if t >= 34:
            q = ease_back((t - 34) / 14.0); pulse = 1 + 0.03 * math.sin((t - 50) * 0.25) if t > 50 else 1
            cw_, ch_ = c["cta"].width + 120, c["cta"].height + 40
            pill = Image.new("RGBA", (cw_, ch_), (0, 0, 0, 0))
            ImageDraw.Draw(pill).rounded_rectangle([0, 0, cw_ - 1, ch_ - 1], ch_ // 2, fill=GOLD + (255,))
            pill.alpha_composite(c["cta"], (60, 20))
            g = Image.new("RGBA", (cw_ + 120, ch_ + 120), (0, 0, 0, 0))
            ImageDraw.Draw(g).rounded_rectangle([60, 60, cw_ + 60, ch_ + 60], ch_ // 2, fill=GOLD + (140,))
            g = g.filter(ImageFilter.GaussianBlur(26)); g.alpha_composite(pill, (60, 60))
            sc = max(0.05, q * pulse)
            g = g.resize((int(g.width * sc), int(g.height * sc)), Image.BILINEAR)
            img.alpha_composite(g, (int(W / 2 - g.width / 2), int(ys["cta"] - g.height / 2)))
        put(c["badge"], ys["badge"], 42, 14)
        put(c["studio"], ys["studio"], 50)
        put(c["legal"], ys["legal"], 50)
        return np.asarray(img.convert("RGB"), np.float32)

# ---------- senaryolar ----------
def win_shot(clip, length, before=None, after=40, slow=(0.35, 10, 24), **kw):
    w = clip.win()
    if before is None: before = 160
    return dict(clip=clip, a=max(0, w - before), b=min(clip.n, w + after), length=length, slow=slow, **kw)
def move_shot(clip, idx, length, pre=8, post=52, **kw):
    e = clip.moves()[idx]
    return dict(clip=clip, a=max(0, e["f"] - pre), b=min(clip.n, e["f"] + post), length=length, focus=(e["x"], e["y"]), slow=None, **kw)

def build_shot(rec, spec):
    spec = dict(spec)
    if spec.get("end"):
        return EndCard(spec["length"])
    if spec.get("studio"):
        return StudioIntro(spec["length"])
    if spec.get("gamelogo"):
        return GameLogoIntro(spec["length"])
    clip = Clip(rec, spec.pop("clip"))
    texts = [Text(**t) for t in spec.pop("texts", [])]
    kind = spec.pop("kind", "game")
    if kind == "scroll":
        return Shot(clip, 0, clip.n, spec["length"], texts, zoom=spec.get("zoom", (1.0, 1.05)), slow=None, focus=(540, 960),
                    flash_in=spec.get("flash_in", True), win_fx=False, sweep_in=spec.get("sweep_in", False))
    if spec.pop("mode") == "win":
        n = spec.pop("n"); length = spec.pop("length")
        w = clip.win(); before = spec.pop("before", 160); after = spec.pop("after", 40)
        slow = spec.pop("slow", (0.35, 10, 24))
        if not spec.pop("keep_dialog", False):
            # kayıtta 'Tamamlandı' penceresi kazanmadan ~12 kare sonra açılır: çekim parçacık patlamasında biter
            after = min(after, 11)
            if slow: slow = (slow[0], slow[1], min(slow[2], after))
            extra = (1.0 / slow[0] - 1) * (slow[1] + slow[2]) if slow else 0
            before = int(max(10, min(w, length - after - extra)))
        return Shot(clip, max(0, w - before), min(clip.n, w + after), length, texts, slow=slow, **spec)
    else:
        idx = spec.pop("idx"); length = spec.pop("length"); pre = spec.pop("pre", 8); post = spec.pop("post", 52)
        e = clip.moves()[idx]
        spec.setdefault("focus", (e["x"], e["y"]))
        return Shot(clip, max(0, e["f"] - pre), min(clip.n, e["f"] + post), length, texts, **spec)

B = 30  # bir vuruş (120 BPM) = 30 kare
def T(txt, s, e, style="slam", size=150, y=0, **kw): return dict(txt=txt, start=s, end=e, style=style, size=size, y=y, **kw)
G = dict(color=GOLD, glow=(255, 150, 40))

def _intro():
    return [dict(studio=True, length=4 * B), dict(gamelogo=True, length=4 * B)]

def _hook():
    return dict(clip="ad_500", mode="win", n=0, length=4 * B, before=150, after=30, slow=(0.3, 8, 22), zoom=(1.18, 1.0),
                texts=[T(("CAN YOU SOLVE", "500. BÖLÜMÜ"), 2, 4 * B, "slam", 112, -70),
                       T(("LEVEL 500?", "ÇÖZEBİLİR MİSİN?"), 22, 4 * B, "slam", 170, 70, **G)])

def _mechanics():
    return [
        dict(clip="ad_300", mode="move", idx=2, length=2 * B, zoom=(1.25, 1.35), texts=[T(("ROTATE", "DÖNDÜR"), 3, 2 * B, "slam", 170)]),
        dict(clip="ad_292", mode="move", idx=4, length=2 * B, zoom=(1.2, 1.3), texts=[T(("REFLECT", "YANSIT"), 3, 2 * B, "slam", 170)]),
        dict(clip="ad_52", mode="win", n=0, length=2 * B, before=40, after=24, slow=None, zoom=(1.25, 1.35), focus=(540, 900), texts=[T(("SPLIT", "AYIR"), 3, 2 * B, "slam", 180)]),
        dict(clip="ad_40", mode="win", n=0, length=2 * B, before=40, after=22, slow=None, zoom=(1.2, 1.3), texts=[T(("MIX", "KARIŞTIR"), 3, 2 * B, "slam", 190)]),
    ]

def _bend():
    return [
        dict(clip="ad_40", mode="move", idx=4, length=B, zoom=(1.3, 1.45), texts=[T(("BEND", "IŞIĞI"), 1, B, "slam", 210)]),
        dict(clip="ad_352", mode="move", idx=5, length=B, zoom=(1.35, 1.5), texts=[T(("THE", "BÜK"), 1, B, "slam", 210)]),
        dict(clip="ad_300", mode="move", idx=6, length=B, zoom=(1.4, 1.55), texts=[T(("LIGHT", "YOLU"), 1, B, "slam", 230)]),
        dict(clip="ad_500", mode="move", idx=1, length=B, zoom=(1.5, 1.8), texts=[T(("LIGHT", "BUL"), 0, B - 6, "slam", 230, **G)]),
    ]

def _keys(): return dict(clip="ad_86", mode="win", n=0, length=4 * B, before=110, after=36, slow=(0.4, 8, 20), zoom=(1.05, 1.15), texts=[T(("KEYS & DOORS", "ANAHTARLAR VE KAPILAR"), 4, 4 * B, "slam", 140)])
def _push(): return dict(clip="ad_74", mode="win", n=0, length=4 * B, before=110, after=36, slow=(0.4, 8, 20), zoom=(1.05, 1.15), texts=[T(("PUSH THE BLOCKS", "TAŞLARI KAYDIR"), 4, 4 * B, "slam", 124)])
def _skins(): return dict(clip="ad_skin1", mode="win", n=0, length=4 * B, before=140, after=30, slow=None, zoom=(1.0, 1.12), sweep_in=True, texts=[T(("UNLOCK SKINS", "GÖRÜNÜMLERİ AÇ"), 4, 4 * B, "rise", 132)])
def _stars(): return dict(clip="ad_40", mode="win", n=0, length=4 * B, before=30, after=110, slow=None, keep_dialog=True, zoom=(1.0, 1.06), texts=[T(("EARN 3 STARS", "3 YILDIZI TOPLA"), 4, 4 * B, "pop", 140, **G)])

def plan30():
    return _intro() + [_hook()] + _mechanics() + _bend() + [
        # 12–18 sn drop
        dict(clip="ad_169", mode="win", n=0, length=4 * B, before=90, after=40, slow=(0.3, 8, 26), zoom=(1.0, 1.1), sweep_in=True,
             texts=[T("500", 4, 4 * B, "slam", 230, -40, **G), T(("LEVELS · 5 WORLDS", "BÖLÜM · 5 DÜNYA"), 14, 4 * B, "rise", 70, 100)]),
        _keys(), _push(),
        # 18–22 sn ara
        _skins(), _stars(),
        # 22–26 sn drop 2
        dict(clip="ad_400", mode="win", n=0, length=4 * B, before=110, after=30, slow=(0.35, 8, 20), zoom=(1.15, 1.05),
             texts=[T(("THINK FIRST.", "ÖNCE DÜŞÜN."), 4, 4 * B, "slam", 150)]),
        dict(clip="ad_457", mode="win", n=0, length=4 * B, before=110, after=30, slow=(0.35, 8, 20), zoom=(1.15, 1.05),
             texts=[T(("THEN MOVE.", "SONRA OYNA."), 4, 4 * B, "slam", 150, **G)]),
        # 26–30 sn kapanış
        dict(end=True, length=8 * B),
    ]

def plan60():
    return _intro() + [_hook()] + _mechanics() + [
        # 10–14 sn yükseliş
        dict(clip="ad_267", mode="win", n=0, length=4 * B, before=150, after=10, slow=None, zoom=(1.0, 1.3),
             texts=[T(("EVERY LEVEL", "HER BÖLÜM"), 4, 4 * B, "rise", 118), T(("A NEW PUZZLE", "YENİ BİR BULMACA"), 30, 4 * B, "rise", 118, 130, color=CYAN)]),
    ] + _bend() + [
        # 14–26 sn drop
        dict(clip="ad_169", mode="win", n=0, length=4 * B, before=90, after=40, slow=(0.3, 8, 26), zoom=(1.0, 1.1), sweep_in=True,
             texts=[T("500", 4, 4 * B, "slam", 230, -40, **G), T(("MIND-BENDING LEVELS", "AKIL ZORLAYAN BÖLÜM"), 14, 4 * B, "rise", 64, 100)]),
        dict(clip="ad_worlds", kind="scroll", length=4 * B, texts=[T(("5 WORLDS", "5 DÜNYA"), 4, 4 * B, "slam", 170)]),
        dict(clip="ad_52", mode="win", n=0, length=4 * B, before=110, after=30, slow=(0.4, 8, 20), zoom=(1.05, 1.2), texts=[T(("PRISMS", "PRİZMALAR"), 4, 4 * B, "slam", 170)]),
        dict(clip="ad_267", mode="win", n=0, length=4 * B, before=100, after=30, slow=(0.4, 8, 20), zoom=(1.05, 1.2), texts=[T(("COLOR FILTERS", "RENK SÜZGEÇLERİ"), 4, 4 * B, "slam", 132)]),
        _keys(), _push(),
        # 26–34 sn ara
        _skins(),
        dict(clip="ad_skin2", mode="win", n=0, length=4 * B, before=120, after=30, slow=None, zoom=(1.0, 1.12), texts=[T(("MAKE IT YOURS", "TARZINI YARAT"), 4, 4 * B, "rise", 132, **G)]),
        _stars(),
        dict(clip="ad_daily", kind="scroll", length=4 * B, zoom=(1.0, 1.08), texts=[T(("A NEW PUZZLE", "HER GÜN"), 4, 4 * B, "rise", 124), T(("EVERY DAY", "YENİ BİR BULMACA"), 16, 4 * B, "rise", 124, 130, color=CYAN)]),
        # 34–38 sn yükseliş
        dict(clip="ad_457", mode="win", n=0, length=8 * B, before=220, after=20, slow=None, zoom=(1.0, 1.3),
             texts=[T(("NO WIFI?", "İNTERNET YOK MU?"), 6, 8 * B, "slam", 150), T(("NO PROBLEM.", "SORUN DEĞİL."), 4 * B, 8 * B, "slam", 150, 140, color=CYAN)]),
        # 38–52 sn drop 2
        dict(clip="ad_300", mode="win", n=0, length=4 * B, before=120, after=30, slow=(0.3, 8, 24), zoom=(1.0, 1.12), sweep_in=True, texts=[T(("THINK FIRST.", "ÖNCE DÜŞÜN."), 4, 4 * B, "slam", 150)]),
        dict(clip="ad_400", mode="win", n=0, length=4 * B, before=120, after=30, slow=(0.3, 8, 24), zoom=(1.0, 1.12), texts=[T(("THEN MOVE.", "SONRA OYNA."), 4, 4 * B, "slam", 150, **G)]),
        dict(clip="ad_95", mode="win", n=0, length=4 * B, before=120, after=30, slow=(0.35, 8, 20), zoom=(1.05, 1.15), texts=[T(("EVERY MOVE COUNTS", "HER HAMLE ÖNEMLİ"), 4, 4 * B, "slam", 118, **G)]),
        dict(clip="ad_352", mode="win", n=0, length=2 * B, before=60, after=20, slow=None, zoom=(1.1, 1.25), texts=[T(("FEWER MOVES", "DAHA AZ HAMLE"), 3, 2 * B, "slam", 136)]),
        dict(clip="ad_292", mode="win", n=0, length=2 * B, before=60, after=20, slow=None, zoom=(1.1, 1.25), texts=[T(("MORE STARS", "DAHA ÇOK YILDIZ"), 3, 2 * B, "slam", 136, **G)]),
        dict(clip="ad_74", mode="win", n=0, length=4 * B, before=60, after=60, slow=(0.35, 8, 20), zoom=(1.05, 1.15),
             texts=[T(("OUTSMART", "TÜM BULMACALARI"), 4, 4 * B, "slam", 150), T(("EVERY PUZZLE", "ALT ET"), 16, 4 * B, "rise", 110, 130, color=CYAN)]),
        dict(clip="ad_457", mode="win", n=0, length=4 * B, before=100, after=30, slow=(0.3, 8, 24), zoom=(1.0, 1.12),
             texts=[T(("BECOME A", "IŞIĞIN"), 4, 4 * B, "rise", 120), T(("LIGHT MASTER", "USTASI OL"), 16, 4 * B, "slam", 150, 130, **G)]),
        dict(clip="ad_500", mode="win", n=0, length=4 * B, before=60, after=30, slow=(0.3, 8, 24), zoom=(1.2, 1.05),
             texts=[T(("LEVEL 500", "500. BÖLÜM"), 4, 4 * B, "slam", 170, **G), T(("IS WAITING.", "SENİ BEKLİYOR."), 24, 4 * B, "rise", 100, 120)]),
        # 52–54 sn son yükseliş
        dict(clip="ad_86", mode="move", idx=1, length=B, zoom=(1.3, 1.5), texts=[T(("JUST", "SADECE"), 1, B, "slam", 210)]),
        dict(clip="ad_95", mode="move", idx=2, length=B, zoom=(1.35, 1.55), texts=[T(("ONE", "BİR"), 1, B, "slam", 220)]),
        dict(clip="ad_267", mode="move", idx=1, length=B, zoom=(1.4, 1.6), texts=[T(("MORE", "BÖLÜM"), 1, B, "slam", 220)]),
        dict(clip="ad_169", mode="move", idx=2, length=B, zoom=(1.5, 1.8), texts=[T(("LEVEL", "DAHA"), 0, B - 6, "slam", 230, **G)]),
        # 54–60 sn kapanış
        dict(end=True, length=12 * B),
    ]

def sfx_mix(path, total_s, events):
    SR = 48000
    def load(name):
        w = wave.open(os.path.join(SOUNDS, name + ".wav")); sr = w.getframerate(); ch = w.getnchannels()
        a = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32) / 32768
        if ch == 2: a = a.reshape(-1, 2).mean(1)
        if sr != SR: a = np.interp(np.arange(0, len(a), sr / SR), np.arange(len(a)), a)
        return a
    S = {k: load(k) for k in ("rotate", "push", "win", "target")}
    buf = np.zeros(int(total_s * SR) + SR)
    for t, k in events:
        s = S["win"] if k == "win" else S["push" if k == "push" else "rotate"]
        g = 0.55 if k == "win" else 0.35
        i = int(t * SR); buf[i:i + len(s)] += s[:len(buf) - i] * g
    buf = buf[:int(total_s * SR)]
    pcm = (np.clip(np.stack([buf, buf], 1), -1, 1) * 32767).astype(np.int16)
    with wave.open(path, "wb") as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())

def main():
    rec, dur, fmt, out = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
    out = os.path.abspath(out); work = out + ".work"; os.makedirs(work, exist_ok=True)
    plan = plan30() if dur == "30" else plan60()
    total = sum(s["length"] for s in plan)
    assert total == int(dur) * FPS, (total, int(dur) * FPS)
    jobs = [(fmt, rec, i, s, os.path.join(work, "s%02d.mp4" % i)) for i, s in enumerate(plan)]
    todo = [j for j in jobs if not os.path.exists(j[4]) or os.environ.get("FORCE")]
    with Pool(int(os.environ.get("JOBS", "4"))) as p:
        for r in p.imap_unordered(render_shot, todo): print("  ok", os.path.basename(r), flush=True)
    # ses efektleri (oyunun kendi sesleri)
    ev, off = [], 0
    for i, s in enumerate(plan):
        sh = build_shot(rec, s)
        for k, name in sh.sfx(): ev.append(((off + k) / FPS, name))
        off += s["length"]
    sfx_mix(os.path.join(work, "sfx.wav"), total / FPS, ev)
    with open(os.path.join(work, "list.txt"), "w") as f:
        for _, _, _, _, pth in jobs: f.write("file '%s'\n" % pth)
    music = os.path.join(os.environ.get("AD_MUSIC_DIR", os.path.dirname(os.path.abspath(__file__))), "music%s.wav" % dur)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", os.path.join(work, "list.txt"),
                    "-i", music, "-i", os.path.join(work, "sfx.wav"),
                    "-filter_complex", "[1:a][2:a]amix=inputs=2:normalize=0:weights=1 0.8,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000[a]",
                    "-map", "0:v", "-map", "[a]", "-c:v", "libx264", "-preset", "slow", "-crf", "19", "-maxrate", "12M", "-bufsize", "24M", "-pix_fmt", "yuv420p",
                    "-profile:v", "high", "-level", "4.2", "-r", str(FPS), "-c:a", "aac", "-b:a", "256k", "-ar", "48000",
                    "-movflags", "+faststart", "-t", dur, out], check=True)
    print("tamam", out)

if __name__ == "__main__":
    main()
