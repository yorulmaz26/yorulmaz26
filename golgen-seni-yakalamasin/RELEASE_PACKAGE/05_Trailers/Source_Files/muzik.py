#!/usr/bin/env python3
"""Reklam filmi için özgün müzik + efekt (tamamen sentez; hazır örnek yok). 120 BPM: vuruş 0,5 sn = 30 kare.
Kullanım: muzik.py kurgu.json cikti.wav   (kurgu: {"sure":30,"bolum":{...},"sfx":[[t,ad,guc],...]})"""
import json, sys
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
SR = 48000; B = 0.5
rng = np.random.default_rng(7)
K = json.load(open(sys.argv[1])); DUR = K["sure"]; N = int(DUR * SR)
S = K["bolum"]  # sn: hook, drop, kir (ara), av, son
bus = {k: np.zeros((N + SR * 4, 2)) for k in ("davul", "bas", "pad", "arp", "fx", "darbe")}

def put(b, x, t, g=1.0, pan=0.0):
    i = int(round(t * SR))
    if i < 0: x = x[-i:]; i = 0
    if x.ndim == 1: x = np.stack([x * np.sqrt((1 - pan) / 2) * 1.414, x * np.sqrt((1 + pan) / 2) * 1.414], 1)
    n = min(len(x), len(bus[b]) - i)
    if n > 0: bus[b][i:i + n] += x[:n] * g
T = lambda d: np.arange(int(d * SR)) / SR
def bp(x, lo, hi, o=2):
    if lo and hi: s = butter(o, [lo, hi], "band", fs=SR, output="sos")
    elif lo: s = butter(o, lo, "high", fs=SR, output="sos")
    else: s = butter(o, hi, "low", fs=SR, output="sos")
    return sosfilt(s, x, axis=0)
noise = lambda d: rng.standard_normal(int(d * SR))
hz = lambda m: 440 * 2 ** ((m - 69) / 12)

def saw(f, d, cut, maxh=60, det=0.0, ph=None):
    """Zamanla değişen süzgeçli bant sınırlı testere (toplamsal)."""
    t = T(d); out = np.zeros(len(t)); f = f * 2 ** (det / 1200); cut = np.broadcast_to(cut, t.shape)
    ph = rng.random() if ph is None else ph
    for h in range(1, maxh + 1):
        fh = f * h
        if fh > 16000: break
        out += np.sin(2 * np.pi * (fh * t + ph * h)) / h / np.sqrt(1 + (fh / cut) ** 4)
    return out * 0.6

def kick(p=1.0):
    t = T(0.42); f = 46 + 150 * np.exp(-t * 38) + 500 * np.exp(-t * 220)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 7.5)
    x += bp(noise(0.42), 2500, 9000) * np.exp(-t * 260) * 0.35
    return np.tanh(x * 2.6) * 0.8 * p
def snare():
    t = T(0.4); body = np.sin(2 * np.pi * (185 * t + 6 * (1 - np.exp(-t * 40)))) * np.exp(-t * 22)
    n = bp(noise(0.4), 1300, 11000) * np.exp(-t * 13)
    clap = sum(np.where(t >= d, np.exp(-(t - d) * 90), 0) for d in (0, .011, .021)) * bp(noise(0.4), 900, 5000)
    return np.tanh((body * 0.9 + n * 0.75 + clap * 0.7) * 1.5) * 0.62
def hat(d=0.05):
    t = T(d * 4); return bp(noise(d * 4), 7500, None) * np.exp(-t / d * 1.5) * 0.3
def boom(d=2.6):
    t = T(d); f = 34 + 70 * np.exp(-t * 9)
    x = np.tanh(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 1.9) * 2.2)
    x = x[:, None] + np.stack([bp(noise(d), 90, 5200) for _ in range(2)], 1) * (np.exp(-t * 5.5) * 0.55)[:, None]
    c = np.stack([bp(noise(d), 4200, None) for _ in range(2)], 1) * (np.exp(-t * 2.6) * 0.22)[:, None]
    return x * 0.85 + c
def riser(d, hi=9000):
    t = T(d); u = t / d; out = np.zeros((len(t), 2)); L = 512
    for c in range(2):
        n = noise(d);
        for a, lo, h in ((0.0, 300, 900), (0.35, 900, 2600), (0.7, 2600, hi)):
            out[:, c] += bp(n, lo, h) * np.clip((u - a) / 0.35, 0, 1) * 0.5
    f = 110 * 2 ** (u ** 1.6 * 3); s = np.sin(2 * np.pi * np.cumsum(f) / SR); s2 = np.sin(2 * np.pi * np.cumsum(f * 1.007) / SR)
    trem = 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * np.cumsum(2 + 14 * u ** 2) / SR))
    trem = bp(trem, None, 200, 1)
    out[:, 0] += s * 0.35 * trem; out[:, 1] += s2 * 0.35 * trem
    return out * (u ** 1.7)[:, None]
def whoosh(d=0.5, up=False):
    t = T(d); u = t / d; e = np.sin(np.pi * u ** (1.6 if up else 0.8)) ** 2
    x = np.zeros((len(t), 2)); n = noise(d); a = bp(n, 350, 1400); b = bp(n, 1400, 6500)
    m = u if up else np.sin(np.pi * u)
    y = (a * (1 - m) + b * m) * e; p = np.linspace(-0.8, 0.8, len(t)) * rng.choice([-1, 1])
    x[:, 0] = y * np.sqrt((1 - p) / 2); x[:, 1] = y * np.sqrt((1 + p) / 2)
    return x * 1.7
def zap(i=0):   # gölge yeme: tırmanan parlak nota + kısırma
    d = 0.42; t = T(d); f = hz(77 + [0, 3, 7, 10, 12][min(i, 4)])
    x = sum(np.sin(2 * np.pi * f * k * t + 1.5 * np.sin(2 * np.pi * f * 2 * t) * np.exp(-t * 18)) / k for k in (1, 2, 3)) * np.exp(-t * 9)
    g = np.sin(2 * np.pi * np.cumsum(900 * np.exp(-t * 14) + 90) / SR) * np.exp(-t * 16)
    return x * 0.32 + g * 0.6
def glitch(d=0.25):
    n = int(d * SR); x = np.zeros(n); i = 0
    while i < n:
        L = int(rng.integers(300, 1800)); f = rng.choice([90, 220, 880, 1760, 3520]); s = np.sign(np.sin(2 * np.pi * f * np.arange(L) / SR)) * rng.random()
        if rng.random() < 0.4: s = rng.standard_normal(L) * 0.7
        x[i:i + L] = s[:n - i]; i += L
    return bp(x, 200, 9000) * 0.28
def shimmer(d=2.0):
    t = T(d); out = np.zeros((len(t), 2))
    for k in range(26):
        s = rng.random() * d * 0.7; f = hz(rng.choice([84, 87, 89, 91, 94, 96, 99, 101])); e = np.where(t >= s, np.exp(-(t - s) * 6), 0); p = rng.random()
        y = np.sin(2 * np.pi * f * t) * e * 0.07; out[:, 0] += y * p; out[:, 1] += y * (1 - p)
    return out
def tick():
    t = T(0.06); return np.sin(2 * np.pi * 2400 * t) * np.exp(-t * 90) * 0.4 + bp(noise(0.06), 3000, None) * np.exp(-t * 120) * 0.3
def slam():
    t = T(0.55); f = 58 + 190 * np.exp(-t * 26); x = np.tanh(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 7) * 3)
    return x * 0.7 + bp(noise(0.55), 500, 8000) * np.exp(-t * 24) * 0.55

# ---------------- düzenleme (Fa minör: Fm Db Ab Eb) ----------------
ROOT = [29, 25, 32, 27]
CH = [[53, 60, 63, 68, 72], [49, 56, 60, 65, 68], [56, 60, 63, 68, 75], [51, 58, 62, 67, 70]]
def bar(t): return int(round(t / 2.0))
def pads(a, b, g, cut0, cut1, stab=False):
    t = a
    while t < b - 1e-6:
        d = min(2.0, b - t); c = CH[bar(t) % 4]; tt = T(d + 0.25); u0 = (t - a) / (b - a); u1 = (t + d - a) / (b - a)
        cut = cut0 * (cut1 / cut0) ** np.linspace(u0, u1, len(tt))
        env = np.clip(tt / 0.02, 0, 1) * np.clip((d + 0.25 - tt) / 0.25, 0, 1)
        L = np.zeros(len(tt)); R = np.zeros(len(tt))
        for m in c:
            for det in (-13, -5, 6, 12):
                y = saw(hz(m), d + 0.25, cut, 22, det)[:len(tt)]
                if det < 0: L += y; R += y * 0.35
                else: R += y; L += y * 0.35
        x = np.stack([L, R], 1) * env[:, None] * 0.05
        if stab:
            pat = np.zeros(len(tt))
            for s in (0, .375, .75, 1.125, 1.5, 1.75): pat = np.maximum(pat, np.where(tt >= s, np.exp(-(tt - s) * 5.5), 0))
            x *= pat[:, None] * 1.5
        put("pad", x, t, g); t += 2.0
def bass(a, b, g, hard=True):
    t = a; pat = [(0, .22), (.375, .1), (.5, .22), (.875, .1), (1.0, .22), (1.25, .1), (1.5, .22), (1.75, .1)]
    while t < b - 1e-6:
        r = ROOT[bar(t) % 4]
        for s, d in pat:
            if t + s >= b - 1e-6: break
            n = d + 0.08; tt = T(n); cut = 180 + (2600 if hard else 900) * np.exp(-tt * 11)
            x = saw(hz(r + 12), n, cut, 50, -8) + saw(hz(r + 12), n, cut, 50, 9) + 0.9 * np.sin(2 * np.pi * hz(r + 0) * tt) + 0.5 * np.sin(2 * np.pi * hz(r + 12) * tt)
            x *= np.clip(tt / 0.004, 0, 1) * np.clip((n - tt) / 0.05, 0, 1)
            put("bas", np.tanh(x * 1.5) * 0.42, t + s, g)
        t += 2.0
def arp(a, b, g, cut0=1200, cut1=5000, octv=0, step=0.125):
    t = a; i = 0; seq = [0, 2, 4, 1, 3, 4, 2, 3]
    while t < b - 1e-6:
        m = CH[bar(t - 1e-6 if (t % 2) else t) % 4][seq[i % 8]] + 12 + octv; tt = T(0.24); u = (t - a) / max(1e-6, b - a)
        cut = 300 + cut0 * (cut1 / cut0) ** u * np.exp(-tt * 13)
        x = saw(hz(m), 0.24, cut, 24) * np.exp(-tt * 9); p = 0.55 * (-1) ** i
        put("arp", x * 0.32, t, g * (1.0 if i % 4 == 0 else 0.72), p)
        for k in (1, 2, 3): put("arp", x * 0.32, t + k * 0.375, g * 0.38 ** k, -p * (-1) ** k)
        t += step; i += 1
def lead(a, b, g):
    mel = [(0, 80, .75), (.75, 79, .25), (1.0, 75, .75), (1.75, 72, .25), (2.0, 77, 1.0), (3.0, 75, .5), (3.5, 72, .5), (4.0, 75, .75), (4.75, 77, .25), (5, 80, 1.0), (6.0, 82, .75), (6.75, 80, .25), (7.0, 79, 1.0)]
    base = a
    while base < b - 1e-6:
        for s, m, d in mel:
            if base + s >= b - 0.05: break
            d = min(d, b - base - s); tt = T(d + .1); v = 1 + 0.004 * np.sin(2 * np.pi * 5.5 * tt) * np.clip(tt / .3, 0, 1)
            x = sum(saw(hz(m), d + .1, 5200, 20, q) for q in (-9, 0, 8)) * 0.11
            x *= np.clip(tt / 0.01, 0, 1) * np.clip((d + .1 - tt) / .1, 0, 1); put("arp", x, base + s, g, 0.1); put("arp", x, base + s + .375, g * .3, -0.6); put("arp", x, base + s + .75, g * .14, 0.6)
        base += 8.0
def drums(a, b, style):
    k = kick(); s = snare(); t = a; kicks = []
    while t < b - 1e-6:
        q = int(round((t - a) / 0.125)) % 16; fill = b - t <= 0.5 + 1e-6
        if style == "tam":
            if q % 4 == 0 or q in (11,): put("davul", k, t, 0.95); kicks.append(t)
            if q in (4, 12) or (fill and q >= 12): put("davul", s, t, 0.9 if q in (4, 12) else 0.55)
            put("davul", hat(0.05 if q % 4 != 2 else 0.13), t, 0.55 if q % 2 == 0 else 0.33, 0.25 * (-1) ** q)
        elif style == "yarim":
            if q in (0, 3, 10): put("davul", k, t, 0.95); kicks.append(t)
            if q == 8: put("davul", s, t, 1.0)
            if q % 2 == 0: put("davul", hat(0.04), t, 0.35, 0.3)
        elif style == "yukselis":
            u = (t - a) / (b - a);
            if u < 0.5 and q % 4 == 0 or 0.5 <= u < 0.75 and q % 2 == 0 or u >= 0.75: put("davul", s, t, 0.18 + 0.5 * u)
        t += 0.125
    return kicks

kicks = []; L = S["logo"]; H = S["hook"]; D = S["drop"]; R = S["kir"]; A = S["av"]; E = S["son"]
# 1) Magic Lumos: derin zemin + ışıltı
tt = T(H); dr = np.sin(2 * np.pi * hz(29) * tt) * 0.35 * np.clip(tt / .8, 0, 1) * np.clip((H - tt) / .3, 0, 1); put("bas", dr, 0, 0.6)
pads(0, L, 0.7, 250, 1800); put("fx", shimmer(L), 0.2, 1.1); arp(L, H, 0.7, 700, 3500)
pads(L, H, 0.75, 500, 2500)
# 2) giriş gerilimi
kicks += drums(H, D - 2, "yarim"); bass(H, D - 2, 0.75, False); arp(H, D, 0.6, 900, 4500); pads(H, D, 0.6, 500, 3800)
drums(D - 2, D, "yukselis"); put("fx", riser(2.0), D - 2, 0.85)
# 3) patlama
kicks += drums(D, R, "tam"); bass(D, R, 1.0); pads(D, R, 1.0, 5200, 7500, True); arp(D, R, 0.6, 3500, 6500); lead(D, R, 0.85)
# 4) kırılma → av öncesi boşluk
put("fx", riser(A - R), R, 1.0); pads(R, A, 0.7, 400, 5200); drums(R, A - 0.25, "yukselis")
# 5) av: en yoğun bölüm
kicks += drums(A, E, "tam"); bass(A, E, 1.05); pads(A, E, 1.05, 7000, 9000, True); arp(A, E, 0.75, 5000, 8000, 12); lead(A, E, 1.0)
# 6) kapanış
x = T(DUR - E + .5); fade = np.exp(-x * 0.55); pads(E, DUR, 0.85, 6000, 700); arp(E, DUR - 1.5, 0.5, 4000, 900); put("fx", shimmer(2.6), E + .2, 1.2)
bass(E, E + 0.3, 0.9)

FX = {"darbe": lambda: ("darbe", boom()), "vur": lambda: ("darbe", slam()), "gec": lambda: ("fx", whoosh(0.5)), "yuk": lambda: ("fx", whoosh(0.7, True)),
      "glitch": lambda: ("fx", glitch()), "tik": lambda: ("fx", tick()), "isilti": lambda: ("fx", shimmer(1.4)), "ye0": lambda: ("fx", zap(0)), "ye1": lambda: ("fx", zap(1)),
      "ye2": lambda: ("fx", zap(2)), "ye3": lambda: ("fx", zap(3)), "ye4": lambda: ("fx", zap(4))}
for t, n, g in K["sfx"]:
    b, x = FX[n](); off = {"gec": 0.25, "yuk": 0.7}.get(n, 0); put(b, x, t - off, g)

# ---------------- karışım ----------------
n = len(bus["pad"]); tt = np.arange(n) / SR; duck = np.ones(n)
for k in kicks:
    i = int(k * SR); m = min(n - i, int(.36 * SR)); duck[i:i + m] = np.minimum(duck[i:i + m], 1 - 0.72 * np.exp(-np.arange(m) / SR * 9))
for t, nm, g in K["sfx"]:
    if nm in ("darbe",):
        i = int(t * SR); m = min(n - i, SR); duck[i:i + m] = np.minimum(duck[i:i + m], 1 - 0.6 * np.exp(-np.arange(m) / SR * 5))
def rev(x, d, lo, wet):
    tr = T(d); ir = np.stack([bp(rng.standard_normal(len(tr)), lo, 7000) for _ in range(2)], 1) * np.exp(-tr * 6.9 / d)[:, None]; ir /= np.sqrt((ir ** 2).sum(0))
    return np.stack([fftconvolve(x[:, c], ir[:, c])[:n] for c in range(2)], 1) * wet
bus["bas"] *= duck[:, None]; bus["pad"] *= duck[:, None]; bus["arp"] *= (0.45 + 0.55 * duck)[:, None]
bus["pad"] = bp(bus["pad"], 130, None)
mix = bus["davul"] * 1.0 + bus["bas"] * 0.85 + bus["pad"] * 1.2 + bus["arp"] * 0.85 + bus["fx"] * 0.62 + bus["darbe"] * 0.95
mix += rev(bus["pad"] + bus["arp"] * 0.8 + bus["fx"] * 0.5, 2.4, 300, 0.32) + rev(bus["davul"] * 0.35 + bus["darbe"] * 0.6, 1.5, 250, 0.22)
mix = bp(mix, 28, None)[:N]; mix /= np.percentile(np.abs(mix), 99.7); mix = np.tanh(mix * 1.05) / np.tanh(1.05)
f = int(1.1 * SR); mix[-f:] *= (np.cos(np.linspace(0, np.pi, f)) * 0.5 + 0.5)[:, None]; mix *= 0.88 / np.abs(mix).max()
import wave
w = wave.open(sys.argv[2], "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(mix, -1, 1) * 32767).astype("<i2").tobytes()); w.close()
seg = lambda a, b: 20 * np.log10(np.sqrt((mix[int(a * SR):int(b * SR)] ** 2).mean()) + 1e-9)
print("RMS dB:", {k: round(seg(a, b), 1) for k, a, b in (("logo", 0, H), ("giris", H, D), ("patlama", D, R), ("kirilma", R, A), ("av", A, E), ("son", E, DUR))}, "tepe", round(float(np.abs(mix).max()), 3))
