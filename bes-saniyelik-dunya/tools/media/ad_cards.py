"""Reklam videoları için kartlar ve parçacık efektleri (açık renk paleti)."""
import math, numpy as np, cv2
from PIL import Image, ImageDraw
from ad_engine import *

class Confetti:
    def __init__(self, W, H, n=70, seed=3):
        r = np.random.default_rng(seed); self.W, self.H = W, H
        self.p = [dict(x=r.uniform(0, W), y=r.uniform(-H, 0), vy=r.uniform(260, 520), vx=r.uniform(-60, 60), rot=r.uniform(0, 360),
                       vr=r.uniform(-300, 300), c=[TEAL, PINK, GOLD, WHITE, (120, 220, 120)][int(r.integers(0, 5))], s=r.uniform(14, 30)) for _ in range(n)]
    def draw(self, img, t):
        for q in self.p:
            y = q["y"] + q["vy"] * t; x = q["x"] + q["vx"] * t + 30 * math.sin(t * 3 + q["rot"])
            if y > self.H + 50 or y < -50: continue
            a = math.radians(q["rot"] + q["vr"] * t); s = q["s"]
            pts = np.array([[math.cos(a) * s - math.sin(a) * s * 0.5, math.sin(a) * s + math.cos(a) * s * 0.5],
                            [-math.cos(a) * s - math.sin(a) * s * 0.5, -math.sin(a) * s + math.cos(a) * s * 0.5],
                            [-math.cos(a) * s + math.sin(a) * s * 0.5, -math.sin(a) * s - math.cos(a) * s * 0.5],
                            [math.cos(a) * s + math.sin(a) * s * 0.5, math.sin(a) * s - math.cos(a) * s * 0.5]]) + [x, y]
            cv2.fillConvexPoly(img, pts.astype(np.int32), q["c"], lineType=cv2.LINE_AA)

def shock_ring(img, cx, cy, u, rmax, color=WHITE, width=24):
    """Genişleyen şok dalgası halkası (u: 0..1)."""
    if u <= 0 or u >= 1: return
    r = int(rmax * ease_out(u)); w = max(2, int(width * (1 - u)))
    ov = img.copy(); cv2.circle(ov, (int(cx), int(cy)), r, color, w, lineType=cv2.LINE_AA)
    a = (1 - u) * 0.9; img[:] = img * (1 - a) + ov * a

def button(text, size, color=(88, 200, 80), dark=(40, 130, 50)):
    t = text_rgba(text, size, WHITE, dark, sw=max(4, size // 10), shadow=False)
    w, h = t.shape[1] + 90, int(size * 1.9)
    im = Image.new("RGBA", (w + 20, h + 30), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((10, 18, w + 10, h + 18), h // 2, fill=(*dark, 255))
    d.rounded_rectangle((10, 6, w + 10, h + 6), h // 2, fill=(*color, 255))
    d.rounded_rectangle((30, 14, w - 10, 14 + h * 0.36), h // 4, fill=(255, 255, 255, 60))
    b = np.array(im); alpha_over_rgba(b, t, (b.shape[1] - t.shape[1]) / 2, 6 + (h - t.shape[0]) / 2 + 2)
    return b

def alpha_over_rgba(dst, src, x, y):
    x, y = max(0, int(x)), max(0, int(y)); h, w = src.shape[:2]
    d = dst[y:y + h, x:x + w].astype(np.float32); s = src[:d.shape[0], :d.shape[1]].astype(np.float32)
    a = s[..., 3:4] / 255
    d[..., :3] = d[..., :3] * (1 - a) + s[..., :3] * a; d[..., 3:4] = np.maximum(d[..., 3:4], s[..., 3:4])
    dst[y:y + h, x:x + w] = d.astype(np.uint8)

def end_card(W, H, dur, tagline="A NEW WORLD EVERY 5 SECONDS", cta="PLAY FREE NOW", sub="Free on Google Play"):
    vertical = H > W
    logo = load_logo("logo_en.png", int(W * (0.88 if vertical else 0.56)))
    tag = text_rgba(tagline, 58 if not vertical else 54, WHITE, NAVY, slant=-0.08)
    if tag.shape[1] > W * 0.92: tag = cv2.resize(tag, (int(W * 0.92), int(tag.shape[0] * W * 0.92 / tag.shape[1])), interpolation=cv2.INTER_AREA)
    btn = button(cta, 66 if not vertical else 72)
    subt = text_rgba(sub, 40, NAVY, WHITE, sw=6, shadow=False)
    brand = text_rgba("Magic Lumos Software", 34, NAVY, WHITE, sw=5, shadow=False)
    conf = Confetti(W, H, 90 if vertical else 80)
    ly = H * (0.30 if vertical else 0.36)
    def fn(img, u, t):
        tl = u * dur
        burst_bg(img, tl, colors=((64, 196, 230), (108, 214, 244)))
        shock_ring(img, W / 2, ly, tl / 0.7, max(W, H) * 0.7)
        shock_ring(img, W / 2, ly, (tl - 0.12) / 0.8, max(W, H) * 0.55, GOLD, 18)
        conf.draw(img, tl + 0.3)
        s = 1.8 - 0.8 * ease_out_back(tl / 0.32, 1.6); a = clamp(tl / 0.1)
        bob = math.sin(tl * 2.4) * 6 if tl > 0.4 else 0
        place_center(img, logo, W / 2, ly + bob, s * (1 + 0.012 * math.sin(tl * 5)), 0, a)
        ty = ly + logo.shape[0] / 2 + (60 if not vertical else 70)
        tt = tl - 0.35
        if tt > 0: place_center(img, tag, W / 2 + (1 - ease_out(tt / 0.25)) * -W * 0.6, ty, 1.0, 0, clamp(tt / 0.15))
        bt = tl - 0.6
        if bt > 0:
            pulse = 1 + 0.045 * max(0, math.sin((bt - 0.3) * 6.5)) if bt > 0.3 else ease_out_back(bt / 0.3, 2.2)
            by = ty + (140 if not vertical else 170)
            place_center(img, btn, W / 2, by, pulse, 0, clamp(bt / 0.1))
            place_center(img, subt, W / 2, by + btn.shape[0] / 2 + 46, 1, 0, clamp((bt - 0.2) / 0.2))
        hs = [("pati", 0), ("robot", 1), ("cilek", 2)] if vertical else [("pati", 0), ("penguen", 1)]
        for name, i in hs:
            ht = tl - 0.45 - i * 0.12
            if ht <= 0: continue
            if vertical: hx, hy, hh = W * (0.2 + 0.3 * i), H * 0.83, int(H * 0.15)
            else: hx, hy, hh = (W * 0.135 if i == 0 else W * 0.865), H * 0.66, int(H * 0.34)
            im = hero_img(name, hh)
            if not vertical and i == 1: im = im[:, ::-1].copy()
            place_center(img, im, hx, hy + math.sin(tl * 5 + i) * 8 - (1 - ease_out_back(ht / 0.3, 1.8)) * 0, ease_out_back(ht / 0.3, 1.8), math.sin(tl * 3 + i) * 3, 1)
        place_center(img, brand, W / 2, H - (60 if not vertical else 60), 1, 0, clamp((tl - 0.8) / 0.3))
    return fn

HEROES = ["pati", "astronot", "cilek", "damla", "robot", "gokkusagi", "bulut", "penguen", "kaos", "tavsan", "ari", "saatci", "papatya", "murdum", "yildiz", "kedi", "gunes"]
_hero_cache = {}
def hero_img(name, h):
    k = (name, h)
    if k not in _hero_cache:
        from atlas_util import regions
        im = regions(os.path.join(ROOT, "assets", "atlas", f"hero_{name}.atlas"))["f13"]
        a = np.array(im)[..., 3] > 30
        n, lab, st, _ = cv2.connectedComponentsWithStats(a.astype(np.uint8))
        big = st[1:, cv2.CC_STAT_AREA].max(); keep = np.zeros_like(a)
        for i in range(1, n):
            x, y, w, h_, ar = st[i]
            if ar > big * 0.12 and x + w < im.width - 4: keep |= lab == i  # sağ kenara yapışık parıltı parçaları atılır
        arr = np.array(im); arr[..., 3] = np.where(keep, arr[..., 3], 0); im = Image.fromarray(arr)
        bb = im.getbbox(); im = im.crop(bb)
        _hero_cache[k] = np.array(im.resize((int(im.width * h / im.height), h), Image.LANCZOS))
    return _hero_cache[k]

def heroes_card(W, H, dur, title="20 HEROES", sub="UNLOCK THEM ALL", beat=60 / 128):
    vertical = H > W
    names = HEROES[:12] if not vertical else HEROES[:12]
    cols = 6 if not vertical else 3; rows = 2 if not vertical else 4
    hh = int((H * 0.27) if not vertical else H * 0.14)
    imgs = [hero_img(n, hh) for n in names]
    tt = text_rgba(title, 150 if not vertical else 140, WHITE, NAVY, slant=-0.1)
    st = text_rgba(sub, 56, NAVY, WHITE, sw=7, shadow=False)
    conf = Confetti(W, H, 40, seed=9)
    def fn(img, u, t):
        tl = u * dur
        burst_bg(img, tl, colors=((255, 200, 70), (255, 222, 120)), cy=H * 0.45, spin=0.35)
        conf.draw(img, tl)
        gy0 = H * (0.50 if not vertical else 0.40); gw = W * 0.92
        for i, im in enumerate(imgs):
            c, r = i % cols, i // cols
            x = W * 0.04 + gw / cols * (c + 0.5); y = gy0 + r * hh * 1.02
            ti = tl - i * beat / 4
            if ti < 0: continue
            s = ease_out_back(ti / 0.22, 2.4); bob = math.sin(tl * 6 + i) * 6
            place_center(img, im, x, y + bob, s, math.sin(tl * 4 + i * 1.7) * 4, 1)
        ty = H * (0.15 if not vertical else 0.12)
        s = 2.0 - ease_out_back(tl / 0.2, 1.5); place_center(img, tt, W / 2, ty, s, -3, clamp(tl / 0.06))
        if tl > 0.3: place_center(img, st, W / 2, ty + tt.shape[0] * 0.5 + 50, 1, 0, clamp((tl - 0.3) / 0.15))
    return fn

RULES = {  # kural adı ve etiket rengi (oyundaki simge renkleriyle uyumlu)
    "rev": ("REVERSE GRAVITY", (86, 132, 232)), "ice": ("ICE WORLD", (40, 180, 220)), "fast": ("SPEED RUSH", (246, 140, 40)),
    "ghost": ("GHOST PLATFORMS", (150, 110, 220)), "bouncy": ("BOUNCY WORLD", (240, 96, 150)), "small": ("TINY WORLD", (60, 190, 110)),
    "slow": ("SLOW MOTION", (90, 160, 200)), "control": ("REVERSED CONTROLS", (230, 80, 80)), "shift": ("SHIFTING PLATFORMS", (200, 150, 40)),
}
