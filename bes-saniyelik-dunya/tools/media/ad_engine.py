#!/usr/bin/env python3
"""Reklam videosu kurgu motoru: gerçek oyun kayıtlarından vuruşa oturan, efektli kurgu.

Kurgu (timeline) Python verisidir: bölümler (oyun görüntüsü, hız rampası, yakınlaştırma, geçiş) ve üst katmanlar
(kinetik yazılar, kural etiketleri, geri sayım, bitiş kartı). Çıktı 30 ya da 60 kare/sn, 1920x1080 ya da 1080x1920.
Açık renkli marka paleti kullanılır (koyu tema yok).
"""
import os, subprocess, math
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
FONT = os.path.join(ROOT, "tools", "brand", "fonts", "Nunito-Variable.ttf")
LOGOS = os.path.join(ROOT, "RELEASE_PACKAGE", "03_Logos", "Transparent")
NAVY = (28, 52, 86); TEAL = (38, 190, 202); PINK = (242, 120, 160); GOLD = (250, 190, 60); WHITE = (255, 255, 255)
SKY1 = (120, 205, 250); SKY2 = (225, 245, 255)
SRC_W, SRC_H, SRC_FPS = 1920, 1080, 60

# ---------------- yardımcılar ----------------
def ease_out(x): x = min(max(x, 0), 1); return 1 - (1 - x) ** 3
def ease_in(x): x = min(max(x, 0), 1); return x ** 3
def ease_out_back(x, s=1.9):
    x = min(max(x, 0), 1) - 1; return 1 + (s + 1) * x ** 3 + s * x ** 2
def clamp(x, a=0.0, b=1.0): return min(max(x, a), b)

_fonts = {}
def font(size, weight=1000):
    k = (size, weight)
    if k not in _fonts:
        f = ImageFont.truetype(FONT, size)
        try: f.set_variation_by_axes([weight])
        except Exception: pass
        _fonts[k] = f
    return _fonts[k]

_text_cache = {}
def text_rgba(text, size, fill=WHITE, stroke=NAVY, sw=None, shadow=True, slant=0.0, glow=None):
    """Kalın, kenarlı, gölgeli yazı katmanı (RGBA numpy, önceden çarpılmış değil)."""
    key = (text, size, fill, stroke, sw, shadow, slant, glow)
    if key in _text_cache: return _text_cache[key]
    f = font(size); sw = sw if sw is not None else max(4, size // 9)
    pad = int(size * 0.45) if glow else 20
    w = int(f.getlength(text)) + sw * 2 + pad * 2 + int(abs(slant) * size); h = int(size * 1.35) + sw * 2 + 10 + pad * 2
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    x, y = sw + pad + (int(abs(slant) * size) if slant > 0 else 0) // 2, sw + pad - 12
    if shadow:
        sh = Image.new("RGBA", im.size, (0, 0, 0, 0)); ds = ImageDraw.Draw(sh)
        ds.text((x + size * 0.04, y + size * 0.08), text, font=f, fill=(*NAVY, 150), stroke_width=sw, stroke_fill=(*NAVY, 150))
        sh = sh.filter(ImageFilter.GaussianBlur(size * 0.04)); im.alpha_composite(sh)
    if glow:
        gl = Image.new("RGBA", im.size, (0, 0, 0, 0)); dg = ImageDraw.Draw(gl)
        dg.text((x, y), text, font=f, fill=(*glow, 255), stroke_width=sw * 3, stroke_fill=(*glow, 255))
        gl = gl.filter(ImageFilter.GaussianBlur(size * 0.12)); im.alpha_composite(gl)
    d = ImageDraw.Draw(im)
    d.text((x, y), text, font=f, fill=fill, stroke_width=sw, stroke_fill=stroke)
    if slant:
        im = im.transform(im.size, Image.AFFINE, (1, slant, -slant * h / 2, 0, 1, 0), Image.BICUBIC)
    bb = im.getbbox()
    if bb: im = im.crop((max(0, bb[0] - 2), max(0, bb[1] - 2), min(im.width, bb[2] + 2), min(im.height, bb[3] + 2)))
    arr = np.array(im); _text_cache[key] = arr
    return arr

def alpha_over(dst, src, x, y, alpha=1.0):
    """dst (H,W,3 float32 0..255) üzerine src (h,w,4 uint8) yerleştirir; x,y sol üst."""
    h, w = src.shape[:2]; H, W = dst.shape[:2]
    x0, y0 = int(round(x)), int(round(y)); x1, y1 = x0 + w, y0 + h
    sx0, sy0 = max(0, -x0), max(0, -y0); dx0, dy0 = max(0, x0), max(0, y0)
    dx1, dy1 = min(W, x1), min(H, y1)
    if dx1 <= dx0 or dy1 <= dy0: return
    s = src[sy0:sy0 + (dy1 - dy0), sx0:sx0 + (dx1 - dx0)].astype(np.float32)
    a = s[..., 3:4] / 255.0 * alpha
    dst[dy0:dy1, dx0:dx1] = dst[dy0:dy1, dx0:dx1] * (1 - a) + s[..., :3] * a

def transform_rgba(src, scale=1.0, angle=0.0):
    if abs(scale - 1) < 1e-3 and abs(angle) < 1e-3: return src
    h, w = src.shape[:2]; nw, nh = max(1, int(w * scale)), max(1, int(h * scale))
    out = cv2.resize(src, (nw, nh), interpolation=cv2.INTER_LINEAR if scale < 1.5 else cv2.INTER_CUBIC)
    if angle:
        d = int(math.hypot(nw, nh)); pad = np.zeros((d, d, 4), np.uint8)
        pad[(d - nh) // 2:(d - nh) // 2 + nh, (d - nw) // 2:(d - nw) // 2 + nw] = out
        M = cv2.getRotationMatrix2D((d / 2, d / 2), angle, 1.0); out = cv2.warpAffine(pad, M, (d, d))
    return out

def place_center(dst, src, cx, cy, scale=1.0, angle=0.0, alpha=1.0):
    t = transform_rgba(src, scale, angle); alpha_over(dst, t, cx - t.shape[1] / 2, cy - t.shape[0] / 2, alpha)

def load_logo(name, width):
    im = Image.open(os.path.join(LOGOS, name)).convert("RGBA")
    im = im.resize((width, int(im.height * width / im.width)), Image.LANCZOS); return np.array(im)

# ---------------- oyun görüntüsü okuyucu ----------------
class ClipReader:
    """Bir kaydı sırayla okur; istenen kaynak kare dizinine ileri atlar (geri gitmez)."""
    def __init__(self, path, start_sec):
        self.p = subprocess.Popen(["ffmpeg", "-v", "error", "-ss", f"{start_sec:.3f}", "-i", path, "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
                                  stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, bufsize=SRC_W * SRC_H * 3 * 2)
        self.idx = -1; self.frame = None
    def get(self, i):
        while self.idx < i:
            raw = self.p.stdout.read(SRC_W * SRC_H * 3)
            if len(raw) < SRC_W * SRC_H * 3: break
            self.frame = np.frombuffer(raw, np.uint8).reshape(SRC_H, SRC_W, 3); self.idx += 1
        return self.frame
    def close(self):
        try: self.p.stdout.close(); self.p.kill(); self.p.wait()
        except Exception: pass

# ---------------- bölüm ----------------
class Seg:
    """Bir oyun görüntüsü bölümü.
    clip: kayıt adı, src: kaynak başlangıç (sn), dur: çıktı süresi (sn)
    speed: sabit hız ya da [(u, hız)] noktaları (u: bölüm içi 0..1, doğrusal ara değer) — ağır çekim/hız rampası
    zoom: (başlangıç, bitiş) ölçek; focus: (fx, fy) yakınlaştırma merkezi (0..1)
    tin: giriş geçişi: cut|punch|flash|glitch|whip|zoom
    grade: renk (sat, kontrast)"""
    def __init__(self, clip, src, dur, speed=1.0, zoom=(1.0, 1.0), focus=(0.38, 0.62), tin="punch", shake=0.0, rgb=0.0, freeze=None, vfocus=None):
        self.clip, self.src, self.dur, self.speed, self.zoom, self.focus = clip, src, dur, speed, zoom, focus
        self.tin, self.shake, self.rgb, self.freeze, self.vfocus = tin, shake, rgb, freeze, vfocus
    def src_time(self, u):
        """Bölüm içi oran u için kaynakta geçen süre (hız eğrisinin integrali)."""
        if not isinstance(self.speed, list): return u * self.dur * self.speed
        pts = self.speed; n = 64; acc = 0.0; prev = 0.0
        for k in range(1, n + 1):
            x = u * k / n; acc += self._sp(x) * (x - prev) * self.dur; prev = x
        return acc
    def _sp(self, u):
        pts = self.speed
        for (a, sa), (b, sb) in zip(pts, pts[1:]):
            if a <= u <= b: return sa + (sb - sa) * ((u - a) / (b - a) if b > a else 0)
        return pts[-1][1]

# ---------------- kompozitör ----------------
class Composer:
    def __init__(self, W, H, fps, clips_dir, total):
        self.W, self.H, self.fps, self.dir, self.total = W, H, fps, clips_dir, total
        self.vertical = H > W
        self.segs = []      # (t0, Seg)
        self.overlays = []  # (t0, t1, fn(dst, u, t))
        self.events = []    # (t, kind) ses efektleri için
        self.flashes = []   # (t, güç, süre)
        self.shakes = []    # (t, güç, süre)
        self.bg_fn = None   # oyun görüntüsü yerine tam ekran kart (t0,t1,fn)
        self.cards = []

    def seg(self, t0, s): self.segs.append((t0, s))
    def overlay(self, t0, t1, fn): self.overlays.append((t0, t1, fn))
    def card(self, t0, t1, fn): self.cards.append((t0, t1, fn))
    def flash(self, t, p=1.0, d=0.18): self.flashes.append((t, p, d))
    def shake(self, t, p=14, d=0.25): self.shakes.append((t, p, d))
    def sfx(self, t, k): self.events.append((t, k))

    # ---- oyun görüntüsünü çerçeveye yerleştirme ----
    def frame_from_src(self, src, scale, focus, vfocus):
        """Kaynak kareyi ölçek ve odakla hedef boyuta getirir."""
        W, H = self.W, self.H
        if not self.vertical:
            s = scale * W / SRC_W; fx, fy = focus[0] * SRC_W, focus[1] * SRC_H
            M = np.float32([[s, 0, focus[0] * W - fx * s], [0, s, focus[1] * H - fy * s]])
            return cv2.warpAffine(src, M, (W, H), flags=cv2.INTER_AREA if s < 1 else cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
        # dikey: oyun alanı 1080 genişlik x 1240 yükseklik ortada; arka plan aynı karenin bulanık büyütmesi
        gh = 1240; base = gh / SRC_H; s = base * scale
        # kesit merkezi: oyuncu (odak - 0.05) dar şeridin ~%32'sinde dursun, önündeki yol görünsün
        halfw = 0.5 * W / (s * SRC_W)
        vf = vfocus if vfocus else (focus[0] - 0.05) + 0.35 * halfw
        vf = min(max(vf, halfw), 1 - halfw)
        cx = vf * SRC_W; cy = focus[1] * SRC_H if scale > 1.001 else SRC_H / 2
        M = np.float32([[s, 0, W / 2 - cx * s], [0, s, gh / 2 - (SRC_H / 2 + (cy - SRC_H / 2) * (1 - 1 / scale)) * s]])
        game = cv2.warpAffine(src, M, (W, gh), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
        small = cv2.resize(src, (SRC_W // 8, SRC_H // 8), interpolation=cv2.INTER_AREA)
        bh = H; bw = int(SRC_W / SRC_H * bh)
        bg = cv2.resize(small, (bw, bh), interpolation=cv2.INTER_LINEAR)[:, (bw - W) // 2:(bw - W) // 2 + W]
        bg = cv2.GaussianBlur(bg, (0, 0), 18).astype(np.float32)
        bg = bg * 0.55 + np.array(SKY2, np.float32) * 0.45
        out = bg; y0 = (H - gh) // 2 + 40
        # beyaz çerçeve ve hafif gölge
        cv2.rectangle(out, (0, y0 - 10), (W, y0 + gh + 10), (255, 255, 255), -1)
        out[y0:y0 + gh] = game
        return out.astype(np.uint8)

    def render(self, out_path, audio_path=None, preview_every=None, preview_dir=None, only=None):
        W, H, fps = self.W, self.H, self.fps
        n = int(round(self.total * fps))
        enc = subprocess.Popen(["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(fps), "-i", "-"]
                               + (["-i", audio_path, "-map", "0:v", "-map", "1:a", "-c:a", "aac", "-b:a", "256k", "-ar", "48000"] if audio_path else [])
                               + ["-c:v", "libx264", "-preset", "slow", "-crf", "16", "-pix_fmt", "yuv420p", "-profile:v", "high", "-level", "4.2",
                                  "-g", str(fps), "-bf", "2", "-movflags", "+faststart", "-shortest", out_path], stdin=subprocess.PIPE)
        segs = sorted(self.segs, key=lambda x: x[0]); readers = {}; prev_img = None
        frames = range(n) if only is None else only
        for fi in frames:
            t = fi / fps
            # aktif bölüm
            cur = None
            for k, (t0, s) in enumerate(segs):
                if t0 <= t < t0 + s.dur: cur = (k, t0, s)
            img = None
            card = next(((a, b, f) for (a, b, f) in self.cards if a <= t < b), None)
            if card:
                img = np.zeros((H, W, 3), np.float32); card[2](img, (t - card[0]) / (card[1] - card[0]), t)
            elif cur:
                k, t0, s = cur; u = (t - t0) / s.dur
                if k not in readers:
                    for kk in list(readers): readers.pop(kk).close()
                    readers[k] = ClipReader(os.path.join(self.dir, s.clip + ".mp4"), s.src)
                st = s.freeze if s.freeze is not None and u >= s.freeze[0] else None
                srct = s.src_time(s.freeze[0] if st else u)
                src = readers[k].get(int(srct * SRC_FPS))
                z = s.zoom[0] + (s.zoom[1] - s.zoom[0]) * ease_out(u)
                # giriş vuruşu: punch (1.12 -> 1), zoom (1.5 -> 1)
                tl = t - t0
                if s.tin == "punch": z *= 1 + 0.10 * (1 - ease_out(tl / 0.18))
                if s.tin == "zoom": z *= 1 + 0.6 * (1 - ease_out(tl / 0.25))
                img = self.frame_from_src(src, z, s.focus, s.vfocus).astype(np.float32)
                # renk: canlılık ve kontrast (açık tonlar korunur)
                g = img.mean(axis=2, keepdims=True); img = g + (img - g) * 1.12
                img = (img - 128) * 1.04 + 132
                # giriş geçişleri
                if s.tin == "glitch" and tl < 0.16: img = self.glitch(img, 1 - tl / 0.16, fi)
                if s.tin == "whip" and tl < 0.14: img = self.whip(img, 1 - ease_out(tl / 0.14), +1)
                if s.rgb: img = self.rgb_split(img, s.rgb)
                # çıkış: whip sonraki bölümün girişindeyse çıkışta da kaydır
                nxt = segs[k + 1][1] if k + 1 < len(segs) else None
                if nxt is not None and nxt.tin == "whip" and t0 + s.dur - t < 0.14:
                    img = self.whip(img, ease_in(1 - (t0 + s.dur - t) / 0.14), -1)
                if nxt is not None and nxt.tin == "zoom" and t0 + s.dur - t < 0.12:
                    q = 1 - (t0 + s.dur - t) / 0.12; img = self.zoom_blur(img, q)
            else:
                img = np.full((H, W, 3), 255, np.float32)
            # sarsıntı
            sh = sum(p * max(0, 1 - (t - a) / d) for (a, p, d) in self.shakes if a <= t < a + d)
            if sh > 0.5:
                rng = np.random.default_rng(fi); dx, dy = rng.uniform(-sh, sh, 2)
                img = cv2.warpAffine(img, np.float32([[1, 0, dx], [0, 1, dy]]), (W, H), borderMode=cv2.BORDER_REFLECT)
            # üst katmanlar
            for (a, b, fn) in self.overlays:
                if a <= t < b: fn(img, (t - a) / (b - a), t)
            # beyaz flaş
            fl = max([p * (1 - (t - a) / d) ** 2 for (a, p, d) in self.flashes if a <= t < a + d] + [0])
            if fl > 0: img = img * (1 - fl) + 255 * fl
            out = np.clip(img, 0, 255).astype(np.uint8)
            enc.stdin.write(out.tobytes())
            if preview_every and fi % preview_every == 0:
                Image.fromarray(out).resize((W // 3, H // 3)).save(os.path.join(preview_dir, f"p{fi:05d}.jpg"), quality=80)
        for r in readers.values(): r.close()
        enc.stdin.close(); enc.wait()

    # ---- efektler ----
    def rgb_split(self, img, d):
        d = int(d); out = img.copy()
        if d <= 0: return img
        out[:, d:, 0] = img[:, :-d, 0]; out[:, :-d, 2] = img[:, d:, 2]
        return out
    def glitch(self, img, p, seed):
        rng = np.random.default_rng(seed); out = self.rgb_split(img, 18 * p)
        H = img.shape[0]
        for _ in range(int(8 * p) + 1):
            y = rng.integers(0, H - 40); h = rng.integers(8, 60); dx = int(rng.integers(-80, 80) * p)
            out[y:y + h] = np.roll(out[y:y + h], dx, axis=1)
        return out
    def whip(self, img, p, direction):
        if p <= 0.01: return img
        k = int(10 + 120 * p) | 1; ker = np.zeros((1, k), np.float32); ker[0, :] = 1 / k
        bl = cv2.filter2D(img, -1, ker)
        dx = direction * p * self.W * 0.35
        return cv2.warpAffine(bl, np.float32([[1, 0, dx], [0, 1, 0]]), (self.W, self.H), borderMode=cv2.BORDER_REFLECT)
    def zoom_blur(self, img, q):
        out = img.copy(); acc = img.copy(); n = 6
        for i in range(1, n):
            s = 1 + 0.08 * q * i; M = cv2.getRotationMatrix2D((self.W / 2, self.H / 2), 0, s)
            acc += cv2.warpAffine(img, M, (self.W, self.H), borderMode=cv2.BORDER_REFLECT)
        return acc / n

# ---------------- hazır üst katman çizimleri ----------------
def slam_text(text, size, cx, cy, fill=WHITE, stroke=NAVY, slant=-0.12, glow=None, inp=0.14, out=0.12, total=1.0, angle=0.0):
    """Ekrana çarparak gelen yazı. total: katmanın süresi (sn) — giriş/çıkış oranlarını hesaplamak için."""
    arr = text_rgba(text, size, fill, stroke, slant=slant, glow=glow)
    def fn(img, u, t):
        tl = u * total
        if tl < inp: s = 2.4 - 1.4 * ease_out_back(tl / inp, 1.2); a = clamp(tl / (inp * 0.6))
        else: s = 1.0 + 0.04 * (tl - inp) / max(total - inp, 1e-3); a = 1.0
        rem = total - tl
        if rem < out: s *= 1 + 0.25 * (1 - rem / out); a *= rem / out
        place_center(img, arr, cx(img) if callable(cx) else cx, cy(img) if callable(cy) else cy, s, angle, a)
    return fn

def label_pill(text, color, x, y, total, size=54, icon=None):
    """Kural etiketi: yana eğik renkli şerit soldan kayarak gelir."""
    t_arr = text_rgba(text, size, WHITE, tuple(int(c * 0.55) for c in color), sw=max(3, size // 12), shadow=False)
    w, h = t_arr.shape[1] + 70, int(size * 1.6)
    pill = Image.new("RGBA", (w + 40, h + 16), (0, 0, 0, 0)); d = ImageDraw.Draw(pill)
    d.polygon([(24, 8), (w + 40, 8), (w + 16, h + 8), (0, h + 8)], fill=(*color, 255))
    d.polygon([(24, 8), (w + 40, 8), (w + 36, 8 + h * 0.18), (20, 8 + h * 0.18)], fill=(255, 255, 255, 70))
    pill = np.array(pill)
    def fn(img, u, t):
        tl = u * total; p = ease_out(tl / 0.22); rem = total - tl
        a = 1.0 if rem > 0.15 else rem / 0.15
        xx = x - (1 - p) * (w + 200)
        alpha_over(img, pill, xx, y, a)
        alpha_over(img, t_arr, xx + 45, y + 8 + (h - t_arr.shape[0]) / 2 + 4, a)
    return fn

def countdown_disc(digit, cx, cy, total, r=170):
    """Kronometre kadranı biçiminde büyük geri sayım rakamı."""
    S = r * 2 + 80
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im); c = S / 2
    d.ellipse((c - r - 26, c - r - 26, c + r + 26, c + r + 26), fill=(*GOLD, 255))
    d.ellipse((c - r - 10, c - r - 10, c + r + 10, c + r + 10), fill=(255, 246, 214, 255))
    d.ellipse((c - r, c - r, c + r, c + r), fill=(*TEAL, 255))
    for k in range(12):
        an = k * math.pi / 6; r1, r2 = r * 0.82, r * 0.94
        d.line((c + r1 * math.sin(an), c - r1 * math.cos(an), c + r2 * math.sin(an), c - r2 * math.cos(an)), fill=(255, 255, 255, 230), width=6)
    disc = np.array(im); dig = text_rgba(str(digit), int(r * 1.45), WHITE, NAVY, shadow=False)
    def fn(img, u, t):
        tl = u * total; s = 1.6 - 0.6 * ease_out_back(tl / 0.16, 1.4); rem = total - tl
        a = clamp(tl / 0.05) * (1 if rem > 0.08 else rem / 0.08)
        X = cx(img) if callable(cx) else cx; Y = cy(img) if callable(cy) else cy
        place_center(img, disc, X, Y, s, -8 * (1 - ease_out(tl / 0.2)), a)
        place_center(img, dig, X, Y + r * 0.02, s * (1 + 0.05 * math.sin(tl * 20) * (1 - clamp(tl / 0.3))), 0, a)
    return fn

def burst_bg(img, t, colors=(TEAL, (70, 214, 222)), cx=None, cy=None, rays=18, spin=0.25):
    """Açık renkli ışın patlaması arka planı (bitiş kartı ve ara kartlar)."""
    H, W = img.shape[:2]; cx = W / 2 if cx is None else cx; cy = H / 2 if cy is None else cy
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    ang = np.arctan2(yy - cy, xx - cx) + t * spin
    m = (np.floor(ang / (2 * np.pi) * rays * 2) % 2)[..., None]
    c1 = np.array(colors[0], np.float32); c2 = np.array(colors[1], np.float32)
    rr = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)[..., None] / max(W, H)
    base = c1 * (1 - m) + c2 * m
    k = np.clip(0.75 - rr * 1.5, 0, 0.75)  # merkezde beyaz parıltı; kenarlar koyulaşmaz
    img[:] = base * (1 - k) + np.array(WHITE, np.float32) * k
