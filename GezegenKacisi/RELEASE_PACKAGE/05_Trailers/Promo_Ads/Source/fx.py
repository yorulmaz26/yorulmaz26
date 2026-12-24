"""Kurgu motoru yardımcıları: kaynak klip okuma, kamera, efektler, kinetik yazı."""
import json, math, os, functools
import numpy as np
import cv2
from PIL import Image, ImageDraw, ImageFont, ImageFilter

FONT_DIR = '/usr/share/fonts/opentype/inter'
F_SLAM = os.path.join(FONT_DIR, 'InterDisplay-BlackItalic.otf')
F_BLACK = os.path.join(FONT_DIR, 'InterDisplay-Black.otf')
F_BOLD = os.path.join(FONT_DIR, 'InterDisplay-Bold.otf') if os.path.exists(os.path.join(FONT_DIR, 'InterDisplay-Bold.otf')) else os.path.join(FONT_DIR, 'Inter-Bold.otf')
F_SEMI = os.path.join(FONT_DIR, 'Inter-SemiBold.otf')

WARM = (255, 179, 107)
GOLD = (255, 214, 107)
WHITE = (240, 243, 255)
NAVY = (6, 9, 32)

def ease_out(x): x = min(max(x, 0.0), 1.0); return 1 - (1 - x) ** 3
def ease_in_out(x): x = min(max(x, 0.0), 1.0); return x * x * (3 - 2 * x)
def ease_back(x, s=1.6):
    x = min(max(x, 0.0), 1.0); x -= 1; return x * x * ((s + 1) * x + s) + 1

# ---------------------------------------------------------------- klipler
class Clip:
    def __init__(self, folder, name):
        self.name = name
        self.path = os.path.join(folder, name + '.mp4')
        self.rows = json.load(open(os.path.join(folder, name + '.json')))
        self.n = len(self.rows)
        self.fps = 60
        self.cap = None; self.pos = -1; self.cur = None
        xs = np.array([r[0] for r in self.rows], np.float32); ys = np.array([r[1] for r in self.rows], np.float32)
        k = np.ones(9, np.float32) / 9
        self.sx = np.convolve(np.pad(xs, 4, mode='edge'), k, 'valid'); self.sy = np.convolve(np.pad(ys, 4, mode='edge'), k, 'valid')
        sc = [r[2] for r in self.rows]
        self.score_frames = [i for i in range(1, self.n) if sc[i] > sc[i - 1]]
        self.tap_frames = [i for i in range(self.n) if self.rows[i][4]]

    def frame(self, i):
        i = int(min(max(i, 0), self.n - 1))
        if self.cap is None or i < self.pos or i > self.pos + 90:
            if self.cap is not None: self.cap.release()
            self.cap = cv2.VideoCapture(self.path)
            self.pos = -1
            if i > 0:
                self.cap.set(cv2.CAP_PROP_POS_FRAMES, max(0, i - 1)); self.pos = i - 2
                ok, self.cur = self.cap.read(); self.pos += 1
        while self.pos < i:
            ok, f = self.cap.read()
            if not ok: break
            self.cur = f; self.pos += 1
        return self.cur

    def rocket(self, i):
        i = int(min(max(i, 0), self.n - 1)); return float(self.sx[i]), float(self.sy[i])

    def sec_of_score(self, k):
        k = min(k, len(self.score_frames) - 1); return self.score_frames[k] / self.fps

_clips = {}
def clip(folder, name):
    if name not in _clips: _clips[name] = Clip(folder, name)
    return _clips[name]

# ---------------------------------------------------------------- kamera
def camera(src, out_w, out_h, zoom=1.0, center=None, shake=(0, 0), rot=0.0):
    """src (1440x2560) üzerinden out boyutunda kırpma; zoom=1 → kaynağın tamamı (en-boy korunur)."""
    sh, sw = src.shape[:2]
    base = min(sw / out_w, sh / out_h)
    cw, ch = out_w * base / zoom, out_h * base / zoom
    cx, cy = center if center else (sw / 2, sh / 2)
    cx += shake[0] * base; cy += shake[1] * base
    cx = min(max(cx, cw / 2), sw - cw / 2); cy = min(max(cy, ch / 2), sh - ch / 2)
    s = out_w / cw
    M = np.array([[s, 0, out_w / 2 - s * cx], [0, s, out_h / 2 - s * cy]], np.float32)
    if rot:
        R = cv2.getRotationMatrix2D((out_w / 2, out_h / 2), rot, 1.0)
        M = (np.vstack([R, [0, 0, 1]]) @ np.vstack([M, [0, 0, 1]]))[:2].astype(np.float32)
    interp = cv2.INTER_AREA if s < 1 else cv2.INTER_CUBIC
    return cv2.warpAffine(src, M, (out_w, out_h), flags=interp, borderMode=cv2.BORDER_REFLECT)

# ---------------------------------------------------------------- efektler
def flash(img, a, color=(255, 255, 255)):
    if a <= 0: return img
    c = np.array(color[::-1], np.float32)
    return (img.astype(np.float32) * (1 - a) + c * a).clip(0, 255).astype(np.uint8)

def chroma(img, px):
    px = int(round(px))
    if px == 0: return img
    out = img.copy()
    out[:, :, 2] = np.roll(img[:, :, 2], px, axis=1)
    out[:, :, 0] = np.roll(img[:, :, 0], -px, axis=1)
    return out

def zoom_blur(img, strength, n=6):
    if strength <= 0.002: return img
    h, w = img.shape[:2]; acc = img.astype(np.float32)
    for k in range(1, n):
        s = 1 + strength * k / n
        M = cv2.getRotationMatrix2D((w / 2, h / 2), 0, s)
        acc += cv2.warpAffine(img, M, (w, h), borderMode=cv2.BORDER_REFLECT)
    return (acc / n).astype(np.uint8)

def motion_blur_x(img, px):
    px = int(abs(px))
    if px < 2: return img
    k = np.zeros((1, px), np.float32); k[0, :] = 1 / px
    return cv2.filter2D(img, -1, k)

def motion_blur_y(img, px):
    px = int(abs(px))
    if px < 2: return img
    k = np.zeros((px, 1), np.float32); k[:, 0] = 1 / px
    return cv2.filter2D(img, -1, k)

def glitch(img, amount, seed):
    if amount <= 0: return img
    rng = np.random.default_rng(seed)
    h, w = img.shape[:2]; out = img.copy()
    for _ in range(int(6 + 10 * amount)):
        y = rng.integers(0, h - 10); hh = rng.integers(6, max(8, int(h * 0.06)))
        dx = int(rng.normal(0, w * 0.05 * amount))
        out[y:y + hh] = np.roll(out[y:y + hh], dx, axis=1)
    return chroma(out, 10 * amount * (1 if seed % 2 else -1))

_lut_cache = {}
def grade(img, contrast=1.12, sat=1.15, lift=0, warm=0.0):
    key = (contrast, lift, warm)
    if key not in _lut_cache:
        x = np.arange(256, dtype=np.float32) / 255
        s = 0.5 + (x - 0.5) * contrast
        s = s + 0.06 * contrast * np.sin((x - 0.5) * np.pi) * 0  # yumuşak S
        s = np.clip(s * (1 - lift / 255) + lift / 255, 0, 1)
        lb = np.clip(s - warm * 0.02, 0, 1); lr = np.clip(s + warm * 0.02, 0, 1)
        _lut_cache[key] = [(lb * 255).astype(np.uint8), (s * 255).astype(np.uint8), (lr * 255).astype(np.uint8)]
    l = _lut_cache[key]
    out = cv2.merge([cv2.LUT(c, l[i]) for i, c in enumerate(cv2.split(img))])
    if abs(sat - 1) > 0.01:
        g = cv2.cvtColor(out, cv2.COLOR_BGR2GRAY)[:, :, None].astype(np.float32)
        out = (g + (out.astype(np.float32) - g) * sat).clip(0, 255).astype(np.uint8)
    return out

_vig = {}
def vignette(img, strength=0.35):
    h, w = img.shape[:2]
    if (w, h, strength) not in _vig:
        y, x = np.mgrid[0:h, 0:w].astype(np.float32)
        d = np.sqrt(((x - w / 2) / (w / 2)) ** 2 + ((y - h / 2) / (h / 2)) ** 2) / 1.41
        _vig[(w, h, strength)] = (1 - strength * np.clip(d, 0, 1) ** 2.2)[:, :, None].astype(np.float32)
    return (img.astype(np.float32) * _vig[(w, h, strength)]).astype(np.uint8)

_grain = {}
def grain(img, idx, amt=5):
    h, w = img.shape[:2]
    if (w, h) not in _grain:
        rng = np.random.default_rng(3)
        _grain[(w, h)] = [rng.normal(0, 1, (h // 2, w // 2)).astype(np.float32) for _ in range(6)]
    g = cv2.resize(_grain[(w, h)][idx % 6], (w, h), interpolation=cv2.INTER_LINEAR)[:, :, None] * amt
    return (img.astype(np.float32) + g).clip(0, 255).astype(np.uint8)

def darken(img, a):
    return (img.astype(np.float32) * (1 - a)).astype(np.uint8) if a > 0 else img

def blur_bg(img, k=61):
    small = cv2.resize(img, (img.shape[1] // 6, img.shape[0] // 6), interpolation=cv2.INTER_AREA)
    small = cv2.GaussianBlur(small, (0, 0), k / 12)
    return cv2.resize(small, (img.shape[1], img.shape[0]), interpolation=cv2.INTER_LINEAR)

# ---------------------------------------------------------------- yazı katmanları (RGBA, önbellekli)
@functools.lru_cache(maxsize=256)
def font(path, size): return ImageFont.truetype(path, size)

@functools.lru_cache(maxsize=256)
def text_layer(text, size, path=F_SLAM, fill=WHITE, accent=None, glow=WARM, glow_a=0.55, stroke=0, spacing=0.0, shadow=True, grad=True):
    """Tek satır yazı: dolgu (üstten alta hafif degrade), koyu gölge, renkli parıltı. RGBA numpy döner."""
    f = font(path, size)
    # harf aralığı için karakter karakter yerleştir
    widths = [f.getlength(c) for c in text]
    total = sum(widths) + spacing * size * max(len(text) - 1, 0)
    asc, desc = f.getmetrics()
    pad = int(size * 0.6)
    W = int(total + pad * 2); H = int(asc + desc + pad * 2)
    mask = Image.new('L', (W, H), 0); d = ImageDraw.Draw(mask)
    x = pad
    for c, wd in zip(text, widths):
        d.text((x, pad), c, font=f, fill=255, stroke_width=stroke, stroke_fill=255); x += wd + spacing * size
    m = np.array(mask, np.float32) / 255
    col = np.zeros((H, W, 3), np.float32)
    top = np.array(fill, np.float32); bot = np.array(accent if accent else fill, np.float32)
    if grad and accent:
        yy = np.linspace(0, 1, H)[:, None, None]
        col[:] = top * (1 - yy) + bot * yy
    else:
        col[:] = top
    out = np.zeros((H, W, 4), np.float32)
    if glow is not None and glow_a > 0:
        gm = cv2.GaussianBlur(m, (0, 0), size * 0.18) * glow_a
        out[:, :, :3] = np.array(glow, np.float32); out[:, :, 3] = gm
    if shadow:
        sm = np.roll(cv2.GaussianBlur(m, (0, 0), size * 0.05), (int(size * 0.05), int(size * 0.03)), (0, 1)) * 0.75
        a = sm + out[:, :, 3] * (1 - sm)
        rgb = (np.array(NAVY, np.float32) * sm[:, :, None] + out[:, :, :3] * (out[:, :, 3] * (1 - sm))[:, :, None]) / np.maximum(a, 1e-6)[:, :, None]
        out[:, :, :3] = rgb; out[:, :, 3] = a
    a2 = m + out[:, :, 3] * (1 - m)
    out[:, :, :3] = (col * m[:, :, None] + out[:, :, :3] * (out[:, :, 3] * (1 - m))[:, :, None]) / np.maximum(a2, 1e-6)[:, :, None]
    out[:, :, 3] = a2
    # sıkı kırp
    ys, xs = np.where(out[:, :, 3] > 0.01)
    out = out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    rgba = np.dstack([out[:, :, 2::-1] * 1.0, out[:, :, 3:4] * 255]).clip(0, 255).astype(np.uint8)  # BGRA
    return rgba

def pill_layer(w, h, color=WARM, alpha=1.0, outline=None):
    img = Image.new('RGBA', (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, w - 1, h - 1], radius=h // 2, fill=(*color, int(255 * alpha)), outline=outline, width=4 if outline else 0)
    a = np.array(img); return np.dstack([a[:, :, 2::-1], a[:, :, 3:4]])

def load_rgba(path, max_w=None):
    im = Image.open(path).convert('RGBA')
    bb = im.getbbox(); im = im.crop(bb)
    if max_w and im.width > max_w: im = im.resize((max_w, int(im.height * max_w / im.width)), Image.LANCZOS)
    a = np.array(im); return np.dstack([a[:, :, 2::-1], a[:, :, 3:4]])

def blit(dst, rgba, cx, cy, scale=1.0, alpha=1.0, rot=0.0, blur=0):
    """RGBA katmanı merkez (cx,cy), ölçek ve açıyla hedefe karıştırır."""
    if alpha <= 0.003 or scale <= 0.01: return dst
    h, w = rgba.shape[:2]
    H, W = dst.shape[:2]
    M = cv2.getRotationMatrix2D((w / 2, h / 2), rot, scale)
    M[0, 2] += cx - w / 2; M[1, 2] += cy - h / 2
    # yalnızca etkilenen bölge
    corners = np.array([[0, 0, 1], [w, 0, 1], [0, h, 1], [w, h, 1]], np.float32) @ M.T
    x0 = int(max(0, corners[:, 0].min() - 2)); x1 = int(min(W, corners[:, 0].max() + 2))
    y0 = int(max(0, corners[:, 1].min() - 2)); y1 = int(min(H, corners[:, 1].max() + 2))
    if x1 <= x0 or y1 <= y0: return dst
    M2 = M.copy(); M2[0, 2] -= x0; M2[1, 2] -= y0
    interp = cv2.INTER_AREA if scale < 0.9 else cv2.INTER_LINEAR
    lay = cv2.warpAffine(rgba, M2, (x1 - x0, y1 - y0), flags=interp, borderMode=cv2.BORDER_CONSTANT, borderValue=(0, 0, 0, 0))
    if blur: lay = cv2.GaussianBlur(lay, (0, 0), blur)
    a = lay[:, :, 3:4].astype(np.float32) / 255 * alpha
    roi = dst[y0:y1, x0:x1].astype(np.float32)
    dst[y0:y1, x0:x1] = (roi * (1 - a) + lay[:, :, :3].astype(np.float32) * a).astype(np.uint8)
    return dst

def round_mask(w, h, r):
    m = Image.new('L', (w, h), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], radius=r, fill=255)
    return np.array(m, np.float32)[:, :, None] / 255

_scrim = {}
def scrim(img, cx, cy, w, h, a=0.6):
    """Yazı arkası yumuşak karartma (bulanık elips)."""
    if a <= 0.01: return img
    w = int(w); h = int(h)
    key = (w // 8, h // 8)
    if key not in _scrim:
        m = np.zeros((h + 2 * (h // 2), w + 2 * (h // 2)), np.float32)
        cv2.ellipse(m, (m.shape[1] // 2, m.shape[0] // 2), (w // 2, h // 2), 0, 0, 360, 1.0, -1)
        _scrim[key] = cv2.GaussianBlur(m, (0, 0), h * 0.28)
    m = _scrim[key]
    H, W = img.shape[:2]
    x0 = int(cx - m.shape[1] / 2); y0 = int(cy - m.shape[0] / 2)
    xa, ya = max(0, x0), max(0, y0); xb, yb = min(W, x0 + m.shape[1]), min(H, y0 + m.shape[0])
    if xb <= xa or yb <= ya: return img
    mm = m[ya - y0:yb - y0, xa - x0:xb - x0][:, :, None] * a
    img[ya:yb, xa:xb] = (img[ya:yb, xa:xb].astype(np.float32) * (1 - mm)).astype(np.uint8)
    return img
