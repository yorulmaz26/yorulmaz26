"""Planet Gap reklam fragmanı kurgusu (İngilizce). 30 ve 60 sn; 9:16 (1080x1920) ve 16:9 (1920x1080).
Kullanım: python3 edit.py <30|60> <9x16|16x9> <klip_klasörü> <çıkış.mp4> [önizleme_kare_aralığı]"""
import json, math, os, subprocess, sys, wave
import numpy as np
import cv2
from fx import *

DUR = int(sys.argv[1]); FMT = sys.argv[2]; CLIPS = sys.argv[3]; OUT = sys.argv[4]
PREVIEW = sys.argv[5] if len(sys.argv) > 5 else None
TOOLS = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(CLIPS, 'assets')
LOGO = '/home/user/yorulmaz26/GezegenKacisi/RELEASE_PACKAGE/03_Logos/English/logo_en_transparent_for_dark.png'
BADGE = os.path.join(os.path.dirname(CLIPS), 'dl', 'gp_badge_en.png')
FPS = 30
W, H = (1080, 1920) if FMT == '9x16' else (1920, 1080)
V = FMT == '9x16'
B = 60 / 128.0; BAR = 4 * B

# ------------------------------------------------------------------ kurgu tanımı
shots = []   # dict: t0,t1,kind,...
texts = []   # dict: t0,t1,type,...
punch_zones = []  # (t0,t1) vuruşta yakınlaştırma
impacts = []  # sarsıntı anları

def G(t0, t1, clip, key=2, at=0.5, speed='n', z=(1.0, 1.1), follow=0.6, fx=None, rot=0.0, tri=None, taps=False):
    shots.append(dict(t0=t0, t1=t1, kind='game', clip=clip, key=key, at=at, speed=speed, z=z, follow=follow, fx=fx, rot=rot, tri=tri, taps=taps))

def C(t0, t1, card, fx=None, **kw):
    shots.append(dict(t0=t0, t1=t1, kind=card, fx=fx, **kw))

def slam(t0, t1, text, y=0.3, size=150, accent=None, sub=None):
    texts.append(dict(t0=t0, t1=t1, type='slam', text=text, y=y, size=size, accent=accent, sub=sub))

def words(t1, items, y=0.28, size=130):
    texts.append(dict(t0=items[0][1], t1=t1, type='words', items=items, y=y, size=size))

def label(t0, t1, text):
    texts.append(dict(t0=t0, t1=t1, type='label', text=text))

def count(t0, t1, n, word, y=0.3):
    texts.append(dict(t0=t0, t1=t1, type='count', n=n, word=word, y=y))

def b(n): return n * B

if DUR == 30:
    # GİRİŞ (0 – 3,75): Magic Lumos açılışı + oyun logosu
    C(0, BAR, 'studio')
    C(BAR, 2 * BAR, 'logo', fx='flash', intro=True)
    # PATLAMA (3,75 – 15): her 2 vuruşta bir dünya
    t = 2 * BAR
    seq = [('lava', 3, 'LAVA SEA'), ('storm', 6, 'ELECTRIC STORM'), ('meteor', 4, 'METEOR SHOWER'), ('blackhole', 4, 'BLACK HOLE'),
           ('ice', 3, 'ICE BELT'), ('gas', 3, 'GAS GIANTS'), ('asteroid', 3, 'ASTEROID BELT'), ('toxic', 3, 'TOXIC NEBULA'),
           ('core', 4, 'GALACTIC CORE'), ('ringed', 4, None), ('hard', 7, None), ('earth', 5, None)]
    fxs = ['flash', 'whip', 'zoom', 'glitch']
    for i, (c, k, lab) in enumerate(seq):
        G(t, t + b(2), c, key=k, at=0.5, z=(1.05, 1.16), follow=0.55, fx=fxs[i % 4] if i else 'flash',
          tri=[seq[(i + 4) % len(seq)][0], c, seq[(i + 7) % len(seq)][0]] if (not V and i in (0, 1, 8, 9)) else None)
        if lab and i >= 4: label(t + 0.05, t + b(2) - 0.05, lab)
        t += b(2)
    slam(2 * BAR + 0.02, 2 * BAR + b(2) - 0.04, 'ONE TAP.', y=0.27)
    slam(2 * BAR + b(2) + 0.02, 3 * BAR - 0.04, 'ONE GAP.', y=0.27, accent=WARM)
    slam(3 * BAR + 0.02, 4 * BAR - 0.05, '10 WILD WORLDS', y=0.24, size=132, accent=WARM)
    words(5 * BAR - 0.05, [('FIREBALLS.', 4 * BAR), ('LIGHTNING.', 4 * BAR + B), ('BLACK HOLES.', 4 * BAR + 2 * B)], y=0.22, size=112)
    count(6 * BAR, 7 * BAR - 0.05, 500, 'LEVELS', y=0.25)
    # kalan 2 bar içinde son çekim: bölüm geçildi (7. bar sonu)
    shots[-1]['t1'] = 7 * BAR
    G(7 * BAR, 8 * BAR, 'win', key=0, at=0.15, speed='n', z=(1.0, 1.08), follow=0.2, fx='flash')
    punch_zones.append((2 * BAR, 7 * BAR))
    impacts += [2 * BAR]
    # ARAÇLAR (15 – 18,75)
    C(8 * BAR, 9 * BAR, 'shop', fx='whip')
    slam(8 * BAR + 0.05, 9 * BAR - 0.05, 'UNLOCK 10 CRAFTS', y=0.12 if V else 0.3, size=118, accent=WARM)
    for i, (c, k) in enumerate([('blackhole', 6), ('ice', 5), ('meteor', 7), ('core', 6)]):
        G(9 * BAR + b(i), 9 * BAR + b(i + 1), c, key=k, z=(1.2, 1.32), follow=0.9, fx='glitch' if i else 'flash')
    slam(9 * BAR + 0.02, 10 * BAR - 0.05, 'RIDE IN STYLE', y=0.24, size=130)
    punch_zones.append((8 * BAR, 10 * BAR))
    # ÇOK OYUNCULU (18,75 – 20,6)
    C(10 * BAR, 11 * BAR, 'mp', fx='flash')
    slam(10 * BAR + 0.1, 11 * BAR - 0.05, 'PLAY WITH FRIENDS', y=0.32 if V else 0.42, size=112, accent=WARM, sub='2–4 PLAYERS · NO INTERNET NEEDED')
    # YÜKSELİŞ (20,6 – 22,5)
    G(11 * BAR, 12 * BAR, 'hard', key=9, at=0.6, speed='ramp', z=(1.0, 1.36), follow=0.8, fx='zoom')
    words(12 * BAR - 0.02, [('HOW FAR', 11 * BAR + 0.15), ('CAN YOU', 11 * BAR + 2 * B), ('FLY?', 11 * BAR + 3 * B)], y=0.3, size=150)
    # SON PATLAMA (22,5 – 26,25): her vuruşta kesme
    fin = [('lava', 6), ('storm', 8), ('meteor', 8), ('blackhole', 7), ('gas', 6), ('toxic', 6), ('core', 8), ('hard', 12)]
    for i, (c, k) in enumerate(fin):
        G(12 * BAR + b(i), 12 * BAR + b(i + 1), c, key=k, at=0.5, z=(1.1, 1.22), follow=0.7, fx=['flash', 'glitch', 'whip', 'zoom'][i % 4],
          speed='slow' if i == 7 else 'n', tri=[fin[(i + 3) % 8][0], c, fin[(i + 5) % 8][0]] if (not V and i % 2 == 0) else None)
    punch_zones.append((12 * BAR, 14 * BAR))
    impacts += [12 * BAR]
    # LOGO + ÇAĞRI
    C(14 * BAR, 15 * BAR, 'logo', fx='flash')
    C(15 * BAR, 30.0, 'cta')
    impacts += [14 * BAR]
else:
    # GİRİŞ (0 – 3,75): Magic Lumos açılışı + oyun logosu
    C(0, BAR, 'studio')
    C(BAR, 2 * BAR, 'logo', fx='flash', intro=True)
    # NASIL OYNANIR (3,75 – 7,5)
    G(2 * BAR, 3 * BAR, 'earth', key=1, at=0.3, z=(1.0, 1.06), follow=0.3, fx='whip', taps=True)
    slam(2 * BAR + 0.1, 3 * BAR - 0.05, 'TAP TO THRUST', y=0.2, size=128)
    G(3 * BAR, 4 * BAR, 'earth', key=5, at=0.6, speed='slow', z=(1.1, 1.3), follow=0.85, fx='zoom', taps=True)
    slam(3 * BAR + 0.1, 4 * BAR - 0.05, 'THREAD THE GAP', y=0.2, size=128, accent=WARM)
    # PATLAMA (7,5 – 22,5): her dünya 3 vuruş
    t = 4 * BAR
    seq = [('lava', 3, 'LAVA SEA'), ('ice', 3, 'ICE BELT'), ('gas', 3, 'GAS GIANTS'), ('asteroid', 3, 'ASTEROID BELT'),
           ('blackhole', 4, 'BLACK HOLE'), ('storm', 5, 'ELECTRIC STORM'), ('meteor', 4, 'METEOR SHOWER'), ('toxic', 3, 'TOXIC NEBULA'),
           ('core', 4, 'GALACTIC CORE')]
    fxs = ['flash', 'whip', 'zoom', 'glitch']
    for i, (c, k, lab) in enumerate(seq):
        G(t, t + b(3), c, key=k, at=0.5, z=(1.04, 1.18), follow=0.55, fx=fxs[i % 4],
          tri=[seq[(i + 3) % 9][0], c, seq[(i + 6) % 9][0]] if (not V and i in (0, 4, 8)) else None)
        if i >= 1: label(t + 0.05, t + b(3) - 0.05, lab)
        t += b(3)
    slam(4 * BAR + 0.02, 4 * BAR + b(3) - 0.05, '10 WILD WORLDS', y=0.24, size=132, accent=WARM)
    words(4 * BAR + b(18) - 0.05, [('FIREBALLS.', 4 * BAR + b(15)), ('LIGHTNING.', 4 * BAR + b(16)), ('BLACK HOLES.', 4 * BAR + b(17))], y=0.22, size=112)
    G(t, 12 * BAR, 'win', key=0, at=0.12, z=(1.0, 1.08), follow=0.2, fx='flash')
    punch_zones.append((4 * BAR, 12 * BAR)); impacts += [4 * BAR]
    # ARA BÖLÜM (22,5 – 30)
    C(12 * BAR, 13 * BAR, 'shop', fx='whip')
    slam(12 * BAR + 0.05, 13 * BAR - 0.05, 'UNLOCK 10 CRAFTS', y=0.12 if V else 0.3, size=118, accent=WARM)
    C(13 * BAR, 14 * BAR, 'crafts', fx='flash')
    C(14 * BAR, 15 * BAR, 'maps', fx='whip')
    slam(14 * BAR + 0.05, 15 * BAR - 0.05, 'ENDLESS MODE', y=0.06 if V else 0.3, size=118, sub=None if V else 'EASY · NORMAL · HARD')
    G(15 * BAR, 16 * BAR, 'ringed', key=5, at=0.5, z=(1.05, 1.25), follow=0.7, fx='zoom')
    slam(15 * BAR + 0.05, 16 * BAR - 0.05, 'CHASE YOUR HIGH SCORE', y=0.22, size=104, accent=WARM)
    # ÇOK OYUNCULU YÜKSELİŞ (30 – 33,75)
    C(16 * BAR, 18 * BAR, 'mp', fx='flash')
    slam(16 * BAR + 0.1, 17 * BAR + b(3), 'PLAY WITH FRIENDS', y=0.32 if V else 0.42, size=112, accent=WARM, sub='2–4 PLAYERS · NO INTERNET NEEDED')
    # SON PATLAMA (33,75 – 48,75)
    t = 18 * BAR
    big = [('hard', 8), ('lava', 6), ('storm', 7), ('blackhole', 6), ('meteor', 6), ('gas', 5), ('core', 6), ('toxic', 5),
           ('ice', 6), ('asteroid', 6), ('ringed', 7), ('earth', 8)]
    for i, (c, k) in enumerate(big):
        G(t, t + b(2), c, key=k, at=0.5, z=(1.08, 1.22), follow=0.7, fx=['flash', 'glitch', 'whip', 'zoom'][i % 4],
          tri=[big[(i + 4) % 12][0], c, big[(i + 7) % 12][0]] if (not V and i % 3 == 0) else None)
        t += b(2)
    slam(18 * BAR + 0.02, 19 * BAR - 0.05, 'NEW TWISTS EVERY LEVEL', y=0.24, size=100, accent=WARM)
    count(20 * BAR, 21 * BAR - 0.05, 500, 'LEVELS', y=0.25)
    slam(22 * BAR + 0.02, 23 * BAR - 0.05, 'BIG FINALE EVERY 5 LEVELS', y=0.24, size=96)
    G(t, t + BAR, 'win', key=0, at=0.15, z=(1.0, 1.1), follow=0.2, fx='flash'); t += BAR
    fin = [('lava', 9), ('storm', 10), ('meteor', 10), ('blackhole', 9)]
    for i, (c, k) in enumerate(fin):
        G(t + b(i), t + b(i + 1), c, key=k, z=(1.12, 1.25), follow=0.75, fx=['glitch', 'whip', 'zoom', 'flash'][i])
    punch_zones.append((18 * BAR, 26 * BAR)); impacts += [18 * BAR]
    # SON YÜKSELİŞ (48,75 – 52,5)
    G(26 * BAR, 28 * BAR, 'hard', key=11, at=0.55, speed='ramp', z=(1.0, 1.36), follow=0.85, fx='zoom')
    words(28 * BAR - 0.02, [('HOW FAR', 26 * BAR + 0.2), ('CAN YOU', 27 * BAR), ('FLY?', 27 * BAR + 2 * B)], y=0.3, size=150)
    # LOGO + ÇAĞRI
    C(28 * BAR, 29 * BAR, 'logo', fx='flash')
    C(29 * BAR, 60.0, 'cta', features=True)
    impacts += [28 * BAR]

shots.sort(key=lambda s: s['t0'])
BEATS = [i * B for i in range(int(DUR / B) + 2)]

# ------------------------------------------------------------------ zaman eşleme
def speed_fn(kind):
    if kind == 'slow': return lambda u: 1.0 - 0.72 * math.exp(-((u - 0.55) / 0.2) ** 2)
    if kind == 'ramp': return lambda u: 0.55 + 1.3 * u ** 2
    if kind == 'fast': return lambda u: 1.6
    return lambda u: 1.0

def build_map(sh):
    c = clip(CLIPS, sh['clip'])
    n = max(1, int(round((sh['t1'] - sh['t0']) * FPS)))
    sp = speed_fn(sh['speed'])
    cum = [0.0]
    for i in range(n): cum.append(cum[-1] + sp((i + 0.5) / n) / FPS)
    cum = np.array(cum[:-1])
    key_t = c.sec_of_score(sh['key'])
    at_i = min(int(sh['at'] * n), n - 1)
    src0 = key_t - cum[at_i]
    total = cum[-1] + 1 / FPS
    # klip sınırına sığdır
    maxs = (c.n - 2) / 60.0
    src0 = min(max(src0, 0.0), max(0.0, maxs - total))
    sh['_src'] = src0 + cum
    sh['_clip'] = c

for sh in shots:
    if sh['kind'] == 'game': build_map(sh)

def shot_at(t):
    for sh in shots:
        if sh['t0'] <= t < sh['t1']: return sh
    return shots[-1]

# ------------------------------------------------------------------ özel çekimler
logo_rgba = load_rgba(LOGO, 1400)
badge = load_rgba(BADGE)
skins = ['classic', 'night', 'emerald', 'shuttle', 'comet', 'ufo', 'gold', 'ring_planet', 'lava_planet', 'crystal']
skin_rgba = {s: load_rgba(os.path.join(ASSETS, f'skin_{s}.png'), 420) for s in skins}

def ui_clip_frame(name, t_local, rate=1.0):
    c = clip(CLIPS, name)
    return c, c.frame(int(t_local * 60 * rate))

def panel_layout(n):
    """16:9'da oyun panelleri: (cx, cy, w, h) listesi."""
    if n == 1: return [(int(W * 0.31), H // 2, 562, 1000)]
    return [(int(W * (0.5 + (i - 1) * 0.31)), H // 2, 540, 960) for i in range(3)]

def game_view(sh, fi, t, zoom_mul=1.0, shake=(0, 0)):
    """Çekimin kamerası: (kare indeksi fi, yerel zaman). Kaynak BGR kare + kamera parametreleri."""
    c = sh['_clip']
    src_t = sh['_src'][min(fi, len(sh['_src']) - 1)]
    idx = int(round(src_t * 60))
    frame = c.frame(idx)
    u = fi / max(1, len(sh['_src']) - 1)
    z = (sh['z'][0] + (sh['z'][1] - sh['z'][0]) * ease_in_out(u)) * zoom_mul
    rx, ry = c.rocket(idx)
    f = sh['follow'] * min(1.0, (z - 1.0) / 0.33 + 0.35)
    center = (720 + (rx + 300 - 720) * f, 1280 + (ry - 1280) * f)
    return frame, z, center, idx

def draw_taps(img, sh, idx, scale_x=1.0):
    c = sh['_clip']
    last = max([f for f in c.tap_frames if f <= idx], default=-999)
    age = (idx - last) / 60
    if age > 0.4: return img
    k = age / 0.4
    hh, ww = img.shape[:2]
    x, y = int(ww * 0.76), int(hh * 0.86)
    s = ww / 1080
    cv2.circle(img, (x, y), int((40 + 80 * k) * s), (255, 255, 255), max(1, int((10 - 6 * k) * s)), cv2.LINE_AA)
    ov = img.copy(); cv2.circle(ov, (x, y), int(30 * s), (255, 255, 255), -1, cv2.LINE_AA)
    return cv2.addWeighted(ov, 0.55 * (1 - k), img, 1 - 0.55 * (1 - k), 0)

def render_game_9(sh, fi, t, zm, shake):
    frame, z, center, idx = game_view(sh, fi, t, zm, shake)
    img = camera(frame, W, H, z, center, shake, sh['rot'])
    if sh.get('taps'): img = draw_taps(img, sh, idx)
    return img

PANEL_MASK = {}
def put_panel(dst, img, cx, cy, w, h, border=WARM):
    key = (w, h)
    if key not in PANEL_MASK: PANEL_MASK[key] = round_mask(w, h, 36)
    m = PANEL_MASK[key]
    x0, y0 = cx - w // 2, cy - h // 2
    # gölge + parıltı
    if ('sh',) + key not in PANEL_MASK:
        sh0 = np.zeros((h + 80, w + 80), np.float32); sh0[40:40 + h, 40:40 + w] = m[:, :, 0]
        PANEL_MASK[('sh',) + key] = cv2.GaussianBlur(sh0, (0, 0), 18)[:, :, None]
    sh = PANEL_MASK[('sh',) + key]
    ys, xs = slice(max(0, y0 - 40), min(H, y0 + h + 40)), slice(max(0, x0 - 40), min(W, x0 + w + 40))
    sub = sh[ys.start - (y0 - 40): ys.stop - (y0 - 40), xs.start - (x0 - 40): xs.stop - (x0 - 40)]
    roi = dst[ys, xs].astype(np.float32)
    glow = np.array(border[::-1], np.float32)
    dst[ys, xs] = (roi * (1 - sub * 0.85) + glow * sub * 0.35).astype(np.uint8)
    roi = dst[y0:y0 + h, x0:x0 + w].astype(np.float32)
    dst[y0:y0 + h, x0:x0 + w] = (roi * (1 - m) + img.astype(np.float32) * m).astype(np.uint8)
    cv2.rectangle(dst, (0, 0), (0, 0), (0, 0, 0))
    return dst

def bg_from(frame, dark=0.5):
    bg = camera(frame, W, H, 1.0)
    return darken(blur_bg(bg), dark)

WORLD_NAMES = ['EARTH ORBIT', 'ICE BELT', 'LAVA SEA', 'GAS GIANTS', 'ASTEROID BELT', 'BLACK HOLE', 'ELECTRIC STORM', 'METEOR SHOWER', 'TOXIC NEBULA', 'GALACTIC CORE']
TRI_POOL = ['lava', 'storm', 'meteor', 'blackhole', 'ice', 'gas', 'asteroid', 'toxic', 'core', 'ringed']
def text_active(t0, t1):
    return any(o['t0'] < t1 and o['t1'] > t0 for o in texts)

def render_game_16(sh, fi, t, zm, shake):
    if not sh.get('tri') and not sh.get('taps') and not text_active(sh['t0'], sh['t1']):
        i = TRI_POOL.index(sh['clip']) if sh['clip'] in TRI_POOL else int(sh['t0'] * 7) % 10
        sh['tri'] = [TRI_POOL[(i + 3) % 10], sh['clip'], TRI_POOL[(i + 6) % 10]]
    frame, z, center, idx = game_view(sh, fi, t, zm, shake)
    out = bg_from(frame, 0.55)
    if sh.get('tri'):
        for j, (cx, cy, w, h) in enumerate(panel_layout(3)):
            if j == 1:
                im = camera(frame, w, h, z, center, shake)
            else:
                c2 = clip(CLIPS, sh['tri'][j])
                k2 = c2.sec_of_score(min(3 + j, len(c2.score_frames) - 1))
                i2 = int((k2 - 0.5) * 60 + fi * 2)
                f2 = c2.frame(i2); rx, ry = c2.rocket(i2)
                im = camera(f2, w, h, 1.12 * zm, (720 + (rx + 300 - 720) * 0.5, 1280 + (ry - 1280) * 0.5))
            put_panel(out, im, cx, cy, w, h)
    else:
        cx, cy, w, h = panel_layout(1)[0]
        im = camera(frame, w, h, z, center, shake, sh['rot'])
        if sh.get('taps'): im = draw_taps(im, sh, idx)
        put_panel(out, im, cx + int(shake[0] * 0.5), cy + int(shake[1] * 0.5), w, h)
    return out

def render_ui(sh, name, t_loc, zm, rate=1.0, zoom=(1.0, 1.0), cy=1280):
    c, frame = ui_clip_frame(name, t_loc, rate)
    u = t_loc / max(1e-3, sh['t1'] - sh['t0'])
    z = (zoom[0] + (zoom[1] - zoom[0]) * ease_in_out(u)) * zm
    if V: return camera(frame, W, H, z, (720, cy))
    out = bg_from(frame, 0.55)
    cx, cy, w, h = panel_layout(1)[0]
    put_panel(out, camera(frame, w, h, z), cx, cy, w, h)
    return out

def render_crafts(sh, t_loc, zm):
    c = clip(CLIPS, 'core'); frame = c.frame(int(60 + t_loc * 60))
    out = darken(blur_bg(camera(frame, W, H, 1.0)), 0.45)
    cols, rows = (2, 5) if V else (5, 2)
    gw, gh = (W * 0.86, H * 0.62) if V else (W * 0.72, H * 0.62)
    x0, y0 = W / 2 - gw / 2, (H * 0.58 if V else H * 0.6) - gh / 2
    cell = min(gw / cols, gh / rows)
    for i, s in enumerate(skins):
        r, q = (i // cols, i % cols)
        cx = x0 + (q + 0.5) * gw / cols; cy = y0 + (r + 0.5) * gh / rows
        k = (t_loc - i * B / 4) / 0.25
        if k <= 0: continue
        sc = ease_back(k) * cell * 0.82 / 420 * (1 + 0.04 * math.sin(t_loc * 6 + i))
        bob = 6 * math.sin(t_loc * 4 + i * 1.3)
        cv2.circle(out, (int(cx), int(cy + bob)), int(cell * 0.42 * min(1, k)), (60, 40, 20), -1, cv2.LINE_AA)
        blit(out, skin_rgba[s], cx, cy + bob, sc, min(1, k * 1.5), rot=-12 + 8 * math.sin(t_loc * 3 + i))
    lay = text_layer('RIDE IN STYLE', 120 if V else 104, F_SLAM, WHITE, WARM)
    k = ease_out((t_loc - 0.05) / 0.18)
    blit(out, lay, W / 2, H * (0.17 if V else 0.16), 1.0 + 0.5 * (1 - k), k)
    return out

def render_logo(sh, t_loc, cta=False, features=False):
    c = clip(CLIPS, 'core'); frame = c.frame(int(30 + (t_loc + (BAR if cta else 0)) * 30))
    z = 1.08 + 0.04 * ((t_loc + (BAR if cta else 0)) / 6)
    bg = camera(frame, W, H, z)
    out = darken(blur_bg(bg, 41), 0.62)
    # sıcak ışık
    yy, xx = np.ogrid[0:H, 0:W]
    lcy = H * (0.38 if V else 0.42) if not cta else H * (0.3 if V else 0.36)
    d = np.sqrt((xx - W / 2) ** 2 + (yy - lcy) ** 2) / (W * 0.55)
    gl = np.clip(1 - d, 0, 1) ** 2 * (0.35 + 0.05 * math.sin(t_loc * 5))
    out = (out.astype(np.float32) + gl[:, :, None] * np.array([60, 110, 200], np.float32)).clip(0, 255).astype(np.uint8)
    base_w = (W * 0.86 if V else W * 0.42)
    s_full = base_w / logo_rgba.shape[1]
    if not cta:
        k = ease_out(t_loc / 0.35)
        sc = s_full * (1.35 - 0.35 * k)
        blit(out, logo_rgba, W / 2, lcy + 40, sc, k, blur=max(0, (1 - k) * 12))
        # parlama geçişi
        if 0.35 < t_loc < 1.0:
            p = (t_loc - 0.35) / 0.65
            band = np.zeros((H, W), np.float32)
            x = int(-W * 0.3 + p * W * 1.6)
            cv2.line(band, (x, 0), (x - int(H * 0.4), H), 1.0, int(W * 0.06))
            band = cv2.GaussianBlur(band, (0, 0), W * 0.02)[:, :, None]
            out = (out.astype(np.float32) + band * 70).clip(0, 255).astype(np.uint8)
        sub = text_layer('GEZEGEN KAÇIŞI', 54 if V else 40, F_BOLD, GOLD, None, glow=None, spacing=0.32, shadow=True)
        k2 = ease_out((t_loc - 0.5) / 0.4)
        blit(out, sub, W / 2, lcy + 40 + logo_rgba.shape[0] * s_full * 0.5 + (60 if V else 44), 1, k2)
    else:
        k = ease_in_out(t_loc / 0.45)
        sc = s_full * (1 - 0.32 * k)
        cy = (lcy + 40) * (1 - k) + (H * (0.27 if V else 0.3)) * k
        blit(out, logo_rgba, W / 2, cy, sc, 1)
        # özellik satırı
        if features:
            ft = text_layer('500 LEVELS  ·  10 WORLDS  ·  MULTIPLAYER', 46 if V else 40, F_BOLD, WHITE, None, glow=None, spacing=0.06)
            kf = ease_out((t_loc - 0.3) / 0.35)
            blit(out, ft, W / 2, H * (0.5 if V else 0.6), min(1.0, (W * 0.9) / ft.shape[1]), kf)
        # buton
        kb = ease_back((t_loc - 0.35) / 0.35)
        if kb > 0:
            pulse = 1 + 0.035 * math.sin(t_loc * 2 * math.pi * 128 / 60 / 2) ** 8
            bw, bh = (760, 150) if V else (640, 124)
            pill = pill_layer(bw, bh, WARM)
            by = H * (0.62 if V else 0.74)
            blit(out, pill, W / 2, by, kb * pulse, min(1, kb))
            tl = text_layer('PLAY FREE NOW', 76 if V else 62, F_SLAM, (26, 16, 6), None, glow=None, shadow=False)
            blit(out, tl, W / 2, by, kb * pulse, min(1, kb))
        kbad = ease_back((t_loc - 0.3) / 0.35)
        bw_t = 560 if V else 440
        blit(out, badge, W / 2, H * (0.76 if V else 0.88), bw_t / badge.shape[1] * max(0.0, kbad), min(1.0, max(0.0, kbad) * 1.4))
        if V:
            ms = text_layer('MAGIC LUMOS SOFTWARE', 34, F_BOLD, GOLD, None, glow=None, spacing=0.28, shadow=False)
            blit(out, ms, W / 2, H * 0.92, 1, kbad * 0.85)
    return out

STUDIO = cv2.imread(os.path.join(TOOLS, 'magic_lumos_logo.jpg'))[:725]   # alt şerit (filigran) kırpıldı
STUDIO_FG = STUDIO[262:518, 228:1132].copy()                              # yazı bölgesi
_m = np.zeros(STUDIO.shape[:2], np.uint8); _m[250:530, 215:1145] = 255
STUDIO_BG = cv2.inpaint(STUDIO, _m, 25, cv2.INPAINT_TELEA)                # arka plan: yazı silinmiş
def feather(w, h, f):
    m = np.ones((h, w), np.float32)
    for i in range(f):
        a = (i + 1) / f
        m[i, :] *= a; m[h - 1 - i, :] *= a; m[:, i] *= a; m[:, w - 1 - i] *= a
    return m[:, :, None]
_srng = np.random.default_rng(11)
STREAKS = [(_srng.uniform(0, 2 * np.pi), _srng.uniform(0.05, 1.0), _srng.uniform(0.6, 1.6), _srng.integers(0, 3)) for _ in range(140)]

def render_studio(t_loc):
    dur = BAR
    # arka plan: görselin kendisi, bulanık ve karartılmış, yavaş yakınlaşma
    z = 1.22 - 0.16 * ease_out(t_loc / 0.6) + 0.05 * (t_loc / dur)
    bg = camera(STUDIO_BG, W, H, z)
    bg = darken(blur_bg(bg, 25 if V else 14), 0.3)
    if t_loc < 0.5: bg = zoom_blur(bg, 0.22 * (1 - t_loc / 0.5))
    out = bg
    # hiper uzay çizgileri (merkezden dışa)
    lay = np.zeros_like(out)
    cx, cy = W / 2, H / 2
    for ang, r0, sp, colk in STREAKS:
        r = ((r0 + t_loc * sp * 0.9) % 1.2) * max(W, H) * 0.75
        l = 30 + r * 0.25 * (1.6 if t_loc < 0.4 else 1)
        x0, y0 = cx + math.cos(ang) * r, cy + math.sin(ang) * r
        x1, y1 = cx + math.cos(ang) * (r + l), cy + math.sin(ang) * (r + l)
        col = [(255, 200, 120), (130, 215, 255), (255, 255, 255)][colk]
        cv2.line(lay, (int(x0), int(y0)), (int(x1), int(y1)), col, 2, cv2.LINE_AA)
    lay = cv2.GaussianBlur(lay, (0, 0), 1.2)
    out = cv2.add(out, (lay * (0.55 * min(1, t_loc / 0.2))).astype(np.uint8))
    # logo yazısı: soldan sağa ışıklı açılış
    fw = int(W * (0.94 if V else 0.6)); fh = int(fw * STUDIO_FG.shape[0] / STUDIO_FG.shape[1])
    ex = 1.0
    if t_loc > dur - 0.32: ex = 1 + 1.4 * ((t_loc - (dur - 0.32)) / 0.32) ** 2
    sc = (1.06 - 0.06 * ease_out((t_loc - 0.15) / 0.8)) * ex
    fw2, fh2 = int(fw * sc), int(fh * sc)
    fg = cv2.resize(STUDIO_FG, (fw2, fh2), interpolation=cv2.INTER_CUBIC)
    m = feather(fw2, fh2, max(8, int(fh2 * 0.16)))
    rv = ease_in_out((t_loc - 0.12) / 0.55)
    xs = np.arange(fw2)[None, :, None] / fw2
    edge = rv * 1.15 - 0.075
    wipe = np.clip((edge - xs) / 0.06 + 0.5, 0, 1)
    glow_line = np.exp(-((xs - edge) / 0.012) ** 2) * (1 if 0 < rv < 1 else 0)
    x0, y0 = int(cx - fw2 / 2), int(cy - fh2 / 2 - (H * 0.02 if V else 0))
    xa, ya = max(0, x0), max(0, y0); xb, yb = min(W, x0 + fw2), min(H, y0 + fh2)
    sub = fg[ya - y0:yb - y0, xa - x0:xb - x0].astype(np.float32)
    mm = (m * wipe)[ya - y0:yb - y0, xa - x0:xb - x0]
    gl = (glow_line * m)[ya - y0:yb - y0, xa - x0:xb - x0]
    roi = out[ya:yb, xa:xb].astype(np.float32)
    roi = roi * (1 - mm) + sub * mm + gl * np.array([200, 230, 255], np.float32)
    # parlama geçişi
    if 0.85 < t_loc < 1.45:
        p_ = (t_loc - 0.85) / 0.6
        xx = np.arange(xb - xa)[None, :] / max(1, fw2); yy = np.arange(yb - ya)[:, None] / max(1, fh2)
        band = np.exp(-((xx - (p_ * 1.6 - 0.3) + yy * 0.35) / 0.05) ** 2)[:, :, None]
        roi += band * mm * 90
    out[ya:yb, xa:xb] = roi.clip(0, 255).astype(np.uint8)
    if t_loc < 0.12: out = flash(out, 0.6 * (1 - t_loc / 0.12))
    if t_loc > dur - 0.32:
        k = (t_loc - (dur - 0.32)) / 0.32
        out = zoom_blur(out, 0.18 * k); out = flash(out, 0.85 * k ** 2)
    return out

# ------------------------------------------------------------------ yazı çizimi
def fitscale(lay, maxw): return min(1.0, maxw / lay.shape[1])

def text_pos(y):
    if V: return W / 2, H * y, W * 0.84
    return W * 0.729, H * (0.22 + y * 0.9), W * 0.47

def draw_texts(img, t):
    for tx in texts:
        if not (tx['t0'] <= t < tx['t1'] + 0.12): continue
        lt = t - tx['t0']; out_k = max(0.0, (t - tx['t1']) / 0.12)
        cx, cy, maxw = text_pos(tx.get('y', 0.3))
        if tx['type'] == 'label' and not V:
            if any(o['type'] != 'label' and o['t0'] <= t < o['t1'] + 0.12 for o in texts):
                continue
            k = ease_out(lt / 0.18); a = k * (1 - out_k)
            idx = WORLD_NAMES.index(tx['text']) + 1 if tx['text'] in WORLD_NAMES else 0
            small = text_layer(f'WORLD {idx:02d} / 10', 40, F_BOLD, GOLD, None, glow=None, spacing=0.3, shadow=False)
            big = text_layer(tx['text'], 118, F_SLAM, WHITE, WARM)
            fs = fitscale(big, W * 0.47)
            x = W * 0.729 + (1 - k) * 120
            scrim(img, x, H * 0.5, big.shape[1] * fs * 1.2, 300, 0.5 * a)
            blit(img, small, x, H * 0.5 - big.shape[0] * fs * 0.62, 1, a)
            blit(img, big, x, H * 0.5 + 10, fs * (1 + 0.25 * (1 - k)), a)
            continue
        if tx['type'] == 'label':
            cx16 = (W * 0.729, H * 0.86) if not V else None
            lay = text_layer(tx['text'], 54 if V else 46, F_BOLD, WHITE, None, glow=None, spacing=0.22, shadow=True)
            k = ease_out(lt / 0.2)
            pw, ph = lay.shape[1] + 70, lay.shape[0] + 36
            pill = pill_layer(pw, ph, NAVY, 0.72, outline=(*WARM, 220))
            x = (W / 2 if V else cx16[0]) - (1 - k) * 160
            y = H * 0.86 if V else cx16[1]
            a = k * (1 - out_k)
            blit(img, pill, x, y, 1, a); blit(img, lay, x, y, 1, a)
            continue
        if tx['type'] == 'slam':
            lay = text_layer(tx['text'], tx['size'] if V else int(tx['size'] * 0.82), F_SLAM, WHITE, tx['accent'])
            fs = fitscale(lay, maxw)
            k = ease_out(lt / 0.14)
            sc = fs * (1.0 + 0.9 * (1 - k) + 0.05 * min(1, lt / (tx['t1'] - tx['t0'])) + 0.4 * out_k)
            a = min(1.0, lt / 0.06) * (1 - out_k)
            extra = 1.9 if tx.get('sub') else 1.0
            scrim(img, cx, cy + (lay.shape[0] * fs * 0.35 if tx.get('sub') else 0), lay.shape[1] * fs * 1.25, lay.shape[0] * fs * 1.6 * extra, 0.55 * a)
            if k < 1:  # hareket bulanıklığı izi
                blit(img, lay, cx, cy, sc * 1.15, a * 0.25, blur=6)
            blit(img, lay, cx, cy, sc, a)
            if tx.get('sub'):
                sl = text_layer(tx['sub'], 46 if V else 38, F_BOLD, GOLD, None, glow=None, spacing=0.1)
                k2 = ease_out((lt - 0.25) / 0.25)
                blit(img, sl, cx, cy + lay.shape[0] * fs * 0.62 + 40, fitscale(sl, maxw), k2 * (1 - out_k))
            continue
        if tx['type'] == 'words':
            n = len(tx['items'])
            size = tx['size'] if V else int(tx['size'] * 0.8)
            lh = size * 1.12
            vis = [w_ for w_ in tx['items'] if t >= w_[1]]
            if vis:
                mw = max(text_layer(w_[0], size, F_SLAM, WHITE, None).shape[1] for w_ in tx['items'])
                scrim(img, cx, cy, min(mw, maxw) * 1.25, lh * n * 1.4, 0.55 * (1 - out_k))
            for j, (wd, tw) in enumerate(tx['items']):
                if t < tw: continue
                lay = text_layer(wd, size, F_SLAM, WHITE, WARM if j == n - 1 else None)
                fs = fitscale(lay, maxw)
                k = ease_out((t - tw) / 0.12)
                sc = fs * (1 + 0.8 * (1 - k) + 0.3 * out_k)
                yy = cy + (j - (n - 1) / 2) * lh
                blit(img, lay, cx, yy, sc, min(1.0, (t - tw) / 0.05) * (1 - out_k))
            continue
        if tx['type'] == 'count':
            p = ease_out(lt / 0.55)
            scrim(img, cx, cy + 60, (700 if V else 600), (620 if V else 480), 0.55 * (1 - out_k) * min(1, lt / 0.08))
            num = int(round(tx['n'] * p))
            lay = text_layer(str(num), 300 if V else 230, F_SLAM, WHITE, WARM)
            k = ease_out(lt / 0.12)
            pop = 1 + 0.12 * math.exp(-max(0, lt - 0.55) / 0.08) if lt > 0.55 else 1
            blit(img, lay, cx, cy, (1 + 0.6 * (1 - k)) * pop * (1 + 0.3 * out_k), min(1, lt / 0.05) * (1 - out_k))
            wl = text_layer(tx['word'], 110 if V else 86, F_SLAM, WHITE, None, spacing=0.08)
            k2 = ease_out((lt - 0.1) / 0.15)
            blit(img, wl, cx, cy + lay.shape[0] * 0.58 + 50, (1 + 0.5 * (1 - k2)), k2 * (1 - out_k))
    return img

# ------------------------------------------------------------------ ana döngü
def punch(t):
    for a, bb in punch_zones:
        if a <= t < bb:
            last = max([x for x in BEATS if x <= t + 1e-6], default=0)
            return math.exp(-(t - last) / 0.11)
    return 0.0

def shake_at(t):
    a = 0.0
    for ti in impacts:
        if 0 <= t - ti < 0.5: a = max(a, (1 - (t - ti) / 0.5) ** 2)
    if a <= 0: return (0, 0)
    return (math.sin(t * 91) * 22 * a, math.cos(t * 77) * 22 * a)

sfx_events = []  # (zaman, ad, kazanç)

def render(fi):
    t = fi / FPS
    sh = shot_at(t)
    lfi = fi - int(round(sh['t0'] * FPS))
    t_loc = t - sh['t0']
    p = punch(t)
    zm = 1 + 0.045 * p
    shk = shake_at(t)
    kind = sh['kind']
    if kind == 'game':
        img = (render_game_9 if V else render_game_16)(sh, lfi, t, zm, shk)
    elif kind == 'shop': img = render_ui(sh, 'shop', t_loc + 0.4, zm, 1.0, (1.14, 1.22), 1500)
    elif kind == 'maps': img = render_ui(sh, 'maps', t_loc * 1.4, zm, 1.0, (1.28, 1.32), 1420)
    elif kind == 'mp': img = render_ui(sh, 'mp', t_loc + 0.3, zm, 1.0, (1.0, 1.1))
    elif kind == 'crafts': img = render_crafts(sh, t_loc, zm)
    elif kind == 'studio': img = render_studio(t_loc)
    elif kind == 'logo':
        img = render_logo(sh, t_loc)
        if sh.get('intro') and t_loc > BAR - 0.3:
            k = (t_loc - (BAR - 0.3)) / 0.3
            img = zoom_blur(camera(img, W, H, 1 + 0.9 * k ** 2), 0.16 * k)
    elif kind == 'cta': img = render_logo(sh, t_loc, cta=True, features=sh.get('features', False))
    else: img = np.zeros((H, W, 3), np.uint8)
    # geçiş efekti (çekim başında)
    fxk = sh.get('fx'); kk = lfi
    if fxk == 'flash' and kk < 5: img = flash(img, 0.9 * (1 - kk / 5) ** 1.5)
    if fxk == 'zoom' and kk < 5: img = zoom_blur(img, 0.16 * (1 - kk / 5))
    if fxk == 'whip' and kk < 4:
        img = motion_blur_x(img, 140 * (1 - kk / 4)); img = np.roll(img, int(-W * 0.06 * (1 - kk / 4)), axis=1)
    if fxk == 'glitch' and kk < 4: img = glitch(img, 1 - kk / 4, fi)
    # sonraki çekim 'zoom' ise çıkışta hızlanan bulanıklık
    nxt = shot_at(t + 2 / FPS)
    if nxt is not sh and nxt.get('fx') == 'zoom': img = zoom_blur(img, 0.08)
    # giriş: siyahtan açılış
    if t < 0.25: img = darken(img, 1 - t / 0.25)
    # vuruş renk sapması
    if p > 0.2: img = chroma(img, 5 * p)
    img = grade(img, 1.1, 1.14)
    img = draw_texts(img, t)
    img = vignette(img, 0.32)
    img = grain(img, fi, 3.5)
    if t > DUR - 0.4: img = darken(img, (t - (DUR - 0.4)) / 0.4 * 0.0)
    return img

def collect_sfx():
    """Oyun sesleri: dokunma (öğretici), puan, kesmelerde 'vuuş'."""
    ev = []
    for sh in shots:
        if sh.get('fx') in ('whip', 'zoom', 'glitch'): ev.append((sh['t0'] - 0.18, 'whoosh', 0.35))
        if sh['kind'] != 'game': continue
        c = sh['_clip']; src = sh['_src']
        for i in range(1, len(src)):
            a, b2 = int(round(src[i - 1] * 60)), int(round(src[i] * 60))
            t = sh['t0'] + i / FPS
            for f in range(a + 1, b2 + 1):
                if f in c.score_frames: ev.append((t, 'score', 0.22))
                if sh.get('taps') and f in c.tap_frames: ev.append((t, 'flap', 0.28))
    ev.append((BAR - 0.4, 'whoosh', 0.5)); ev.append((2 * BAR - 0.35, 'whoosh', 0.5))
    for s in shots:
        if s['kind'] == 'shop': ev.append((s['t0'] + 0.8, 'coin', 0.5))
    return ev

if __name__ == '__main__':
    N = int(DUR * FPS)
    if PREVIEW:
        os.makedirs(OUT, exist_ok=True)
        for fi in [int(x) for x in PREVIEW.split(',')]:
            cv2.imwrite(os.path.join(OUT, f'f{fi:04d}.jpg'), render(fi), [cv2.IMWRITE_JPEG_QUALITY, 88])
        sys.exit(0)
    proc = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', f'{W}x{H}', '-r', str(FPS),
                             '-i', '-', '-c:v', 'libx264', '-preset', 'slow', '-crf', '15', '-pix_fmt', 'yuv420p', '-profile:v', 'high',
                             '-movflags', '+faststart', OUT + '.video.mp4'], stdin=subprocess.PIPE)
    for fi in range(N):
        proc.stdin.write(render(fi).tobytes())
        if fi % 150 == 0: print(f'{FMT} {DUR}s kare {fi}/{N}', flush=True)
    proc.stdin.close(); proc.wait()
    json.dump(collect_sfx(), open(OUT + '.sfx.json', 'w'))
    print('video tamam', OUT)
