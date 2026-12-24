#!/usr/bin/env python3
"""Reklam videoları için özgün, kodla sentezlenen müzik ve ses efektleri (dış örnek ya da lisans yok).

128 BPM, La minör (Am–F–C–G), elektronik/pop. Bölümler video kurgusuyla aynı vuruş ızgarasına oturur:
1 ölçü = 1.875 sn; 30 sn = 16 ölçü, 60 sn = 32 ölçü.
Kullanım (modül): make(sections, total_sec, sfx) -> stereo float dizisi (SR=48000)
  sections: [(başlangıç_ölçü, bitiş_ölçü, tür)]  tür: intro|build|drop|break|stop|outro
  sfx: [(saniye, ad)]  ad: impact|whoosh|glitch|tick|riser_short|swoosh_up|ding|pop
"""
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

SR = 48000
BPM = 128
BEAT = 60 / BPM
BAR = BEAT * 4
rng = np.random.default_rng(7)

def midi(n): return 440.0 * 2 ** ((n - 69) / 12)
def T(sec): return np.arange(int(sec * SR)) / SR
def lp(x, f, o=2): return sosfilt(butter(o, min(f, SR / 2 - 100), "low", fs=SR, output="sos"), x)
def hp(x, f, o=2): return sosfilt(butter(o, f, "high", fs=SR, output="sos"), x)
def bp(x, lo, hi, o=2): return sosfilt(butter(o, [lo, min(hi, SR / 2 - 100)], "band", fs=SR, output="sos"), x)
def saw(f, t, ph=0.0): return 2 * ((f * t + ph) % 1) - 1
def adsr(n, a=0.005, d=0.1, s=0.7, r=0.05):
    e = np.full(n, s, float); ia, idd, ir = int(a * SR), int(d * SR), int(r * SR)
    ia = min(ia, n); e[:ia] = np.linspace(0, 1, ia)
    k = min(idd, n - ia)
    if k > 0: e[ia:ia + k] = np.linspace(1, s, k)
    if 0 < ir < n: e[-ir:] *= np.linspace(1, 0, ir)
    return e

class Mix:
    def __init__(self, total):
        self.n = int((total + 4) * SR); self.total = total
        self.bus = {k: np.zeros((self.n, 2)) for k in ("drums", "music", "fx", "verb")}
    def add(self, bus, t, sig, g=1.0, pan=0.0, verb=0.0):
        i = int(t * SR)
        if i >= self.n or i < 0: return
        if sig.ndim == 1:
            l, r = np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)
            sig = np.stack([sig * l, sig * r], 1) * 1.414
        m = min(len(sig), self.n - i)
        self.bus[bus][i:i + m] += sig[:m] * g
        if verb: self.bus["verb"][i:i + m] += sig[:m] * g * verb

# ---------- sesler ----------
def kick():
    t = T(0.45); f = 48 + 110 * np.exp(-t * 28); ph = 2 * np.pi * np.cumsum(f) / SR
    body = np.sin(ph) * np.exp(-t * 6.5); click = hp(rng.uniform(-1, 1, len(t)), 2000) * np.exp(-t * 300) * 0.5
    return np.tanh((body + click) * 2.2) * 0.9
def clap():
    t = T(0.35); n = rng.uniform(-1, 1, len(t))
    env = np.zeros(len(t))
    for d in (0, 0.008, 0.017, 0.026): env += (t >= d) * np.exp(-(t - d).clip(0) * (60 if d < 0.02 else 18))
    return bp(n, 900, 6000) * env * 0.8 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 40) * 0.3
def hat(open_=False):
    t = T(0.3 if open_ else 0.06); n = hp(rng.uniform(-1, 1, len(t)), 7000, 4)
    return n * np.exp(-t * (9 if open_ else 70)) * (0.5 if open_ else 0.4)
def crash():
    t = T(2.5); n = hp(rng.uniform(-1, 1, len(t)), 4000, 2)
    return n * np.exp(-t * 1.6) * 0.45
def tick(hi=True):
    t = T(0.05); f = 3200 if hi else 2400
    return (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 2.7 * t)) * np.exp(-t * 160) * 0.5
def impact():
    t = T(3.0); f = 32 + 70 * np.exp(-t * 8)
    boom = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 1.6)
    noise = lp(rng.uniform(-1, 1, len(t)), 1800) * np.exp(-t * 5)
    return np.tanh((boom * 1.4 + noise * 0.8) * 1.8) * 0.95
def whoosh(dur=0.6, up=True):
    t = T(dur); x = t / dur; env = np.sin(np.pi * x) ** 2
    n = rng.uniform(-1, 1, len(t)); out = np.zeros(len(t)); seg = 1024
    for i in range(0, len(t), seg):
        c = 300 + 6000 * (x[i] if up else 1 - x[i])
        out[i:i + seg] = bp(n[i:i + seg + 2000], c * 0.6, c * 1.6)[:len(out[i:i + seg])]
    return out * env * 0.9
def riser(dur):
    t = T(dur); x = t / dur
    n = rng.uniform(-1, 1, len(t)); out = np.zeros(len(t)); seg = 2048
    for i in range(0, len(t), seg):
        c = 400 + 9000 * x[i] ** 2
        out[i:i + seg] = bp(n[i:i + seg + 4000], c * 0.7, c * 1.4)[:len(out[i:i + seg])]
    f = 110 * 2 ** (x * 3)  # 3 oktav yükselen testere
    s = sum(saw(f * (1 + d), t, k * 0.3) for k, d in enumerate((-0.01, 0, 0.012)))
    tone = lp(s, 3000) / 3
    return (out * 0.7 + tone * 0.35) * x ** 1.6
def reverse_cym(dur=1.4): return crash()[: int(dur * SR)][::-1] * 1.4
def glitch():
    t = T(0.22); out = np.zeros(len(t))
    for i in range(0, len(t), 900):
        f = rng.choice([180, 360, 720, 1440, 2880]); out[i:i + 900] = np.sign(np.sin(2 * np.pi * f * t[i:i + 900])) * rng.uniform(0.2, 0.6)
    return lp(out, 7000) * 0.5
def ding():
    t = T(3.0); out = np.zeros(len(t))
    for h, a, d in ((1, 1, 1.2), (2.76, 0.5, 2.5), (5.4, 0.25, 4), (8.9, 0.12, 6)):
        out += a * np.sin(2 * np.pi * 1318.5 * h * t) * np.exp(-t * d)
    return out * 0.35
def pop():
    t = T(0.12); f = 300 + 900 * np.exp(-t * 40)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 30) * 0.6

def supersaw(freqs, dur, voices=5, cutoff=4500, a=0.01, r=0.15):
    t = T(dur); L = np.zeros(len(t)); R = np.zeros(len(t))
    for f in freqs:
        for v in range(voices):
            det = (v - (voices - 1) / 2) * 0.006
            s = saw(f * (1 + det), t, rng.random())
            pan = (v / (voices - 1)) * 2 - 1
            L += s * (1 - pan) / 2; R += s * (1 + pan) / 2
    e = adsr(len(t), a, 0.2, 0.85, r)
    k = len(freqs) * voices / 2
    return np.stack([lp(L, cutoff) * e, lp(R, cutoff) * e], 1) / k
def pluck(f, dur=0.3, bright=6000):
    t = T(dur); s = saw(f, t) + 0.5 * saw(f * 1.005, t, 0.3) + 0.3 * np.sign(np.sin(2 * np.pi * f * 2 * t))
    return (lp(s, bright) * np.exp(-t * 7) + lp(s, 1200) * np.exp(-t * 3) * 0.5) * 0.5
def bass(f, dur, cutoff=900):
    t = T(dur); s = saw(f, t) + saw(f * 1.004, t, 0.5) + 0.8 * np.sin(2 * np.pi * f / 2 * t)
    return np.tanh(lp(s, cutoff, 4) * 1.5) * adsr(len(t), 0.003, 0.08, 0.8, 0.03) * 0.5

CHORDS = [(57, [69, 72, 76]), (53, [65, 69, 72]), (48, [67, 72, 76]), (55, [67, 71, 74])]  # Am F C G
HOOK = [[69, None, 72, 76, None, 74, 72, None], [72, None, 69, 72, None, 77, 76, None],
        [76, None, 79, 76, None, 74, 72, None], [74, None, 71, 74, None, 79, 76, 74]]

def make(sections, total, sfx=()):
    m = Mix(total)
    K, C, H, HO = kick(), clap(), hat(), hat(True)
    side = np.ones(m.n)  # sidechain eğrisi (müzik bussı)
    def duck(t, depth=0.65):
        i = int(t * SR); k = int(0.28 * SR)
        if i < m.n:
            c = 1 - depth * np.exp(-np.arange(min(k, m.n - i)) / SR / 0.07)
            side[i:i + len(c)] = np.minimum(side[i:i + len(c)], c)
    for (b0, b1, kind) in sections:
        for b in range(b0, b1):
            t0 = b * BAR; root, ch = CHORDS[b % 4]; last = (b == b1 - 1)
            if kind == "intro":
                m.add("music", t0, supersaw([midi(n) for n in ch], BAR, cutoff=900, a=0.4, r=0.4), 0.35, verb=0.4)
                for s in range(16): m.add("fx", t0 + s * BEAT / 4, tick(s % 4 == 0), 0.55 if s % 4 == 0 else 0.3, pan=0.3 if s % 2 else -0.3)
                m.add("drums", t0, K, 0.8); duck(t0, 0.4)
                m.add("music", t0, bass(midi(root - 12), BAR * 0.9, 300), 0.5)
                if last: m.add("fx", t0 + BAR - 1.2, reverse_cym(1.2), 0.5)
            elif kind == "build":
                for q in range(4): m.add("drums", t0 + q * BEAT, K, 0.55 + 0.1 * (b - b0)); duck(t0 + q * BEAT, 0.45)
                for e in range(8): m.add("drums", t0 + e * BEAT / 2 + (BEAT / 2 if e % 2 == 0 else 0) * 0, H, 0.5 if e % 2 else 0.25, pan=0.2)
                for e in range(8): m.add("music", t0 + e * BEAT / 2 + BEAT / 4, bass(midi(root - 12), BEAT / 4, 500 + 200 * e), 0.55)
                m.add("music", t0, supersaw([midi(n) for n in ch], BAR, cutoff=1500 + 600 * (b - b0), a=0.05), 0.33, verb=0.3)
                for s in range(16): m.add("fx", t0 + s * BEAT / 4, tick(s % 4 == 0), 0.25, pan=0.4 if s % 2 else -0.4)
                if last:  # trampet dolgusu hızlanarak
                    for i, d in enumerate([0, 0.5, 1, 1.5, 2, 2.5, 3, 3.25, 3.5, 3.625, 3.75, 3.875]):
                        m.add("drums", t0 + d * BEAT, C, 0.3 + i * 0.04, verb=0.2)
            elif kind == "drop":
                for q in range(4): m.add("drums", t0 + q * BEAT, K, 1.0); duck(t0 + q * BEAT)
                for q in (1, 3): m.add("drums", t0 + q * BEAT, C, 0.75, verb=0.25)
                for s in range(16):
                    if s % 4 == 2: m.add("drums", t0 + s * BEAT / 4, HO, 0.45, pan=-0.2)
                    else: m.add("drums", t0 + s * BEAT / 4, H, 0.32 if s % 2 else 0.18, pan=0.25)
                for e in range(8): m.add("music", t0 + e * BEAT / 2, bass(midi(root - 12 + (12 if e % 2 else 0)), BEAT / 2 * 0.9, 1400), 0.6)
                # akor vuruşları (stab) ve uzun ped
                for st in (0, 0.75, 1.5, 2.5, 3.0):
                    m.add("music", t0 + st * BEAT, supersaw([midi(n) for n in ch] + [midi(ch[0] + 12)], BEAT * 0.45, cutoff=6000, r=0.08), 0.32, verb=0.3)
                m.add("music", t0, supersaw([midi(n - 12) for n in ch], BAR, cutoff=2500, a=0.02), 0.18)
                for e, n in enumerate(HOOK[b % 4]):
                    if n: m.add("music", t0 + e * BEAT / 2, pluck(midi(n + 12), BEAT * 0.9), 0.34, pan=0.15, verb=0.35)
                if b == b0: m.add("drums", t0, crash(), 0.6, verb=0.3)
                if last: m.add("fx", t0 + BAR - 1.4, reverse_cym(1.4), 0.4)
            elif kind == "break":
                m.add("music", t0, supersaw([midi(n) for n in ch], BAR, cutoff=1200, a=0.3, r=0.5), 0.4, verb=0.6)
                for e, n in enumerate(HOOK[b % 4]):
                    if n: m.add("music", t0 + e * BEAT / 2, pluck(midi(n), BEAT * 1.2, 2500), 0.3, pan=-0.2, verb=0.6)
                m.add("drums", t0, K, 0.7); m.add("drums", t0 + 2 * BEAT, C, 0.45, verb=0.5); duck(t0, 0.4)
                m.add("music", t0, bass(midi(root - 12), BAR * 0.95, 250), 0.5)
                for s in range(8): m.add("fx", t0 + s * BEAT / 2, tick(s % 2 == 0), 0.3, pan=0.5 if s % 2 else -0.5)
            elif kind == "stop":
                m.add("fx", t0, riser(BAR), 0.9)
                m.add("music", t0, supersaw([midi(n) for n in ch], BAR, cutoff=700, a=0.6, r=0.3), 0.35, verb=0.5)
                for s in range(8): m.add("fx", t0 + s * BEAT / 2, tick(s % 2 == 0), 0.45 + s * 0.04)
            elif kind == "outro":
                if b == b0:
                    m.add("fx", t0, impact(), 0.9); m.add("drums", t0, K, 1.0); m.add("drums", t0, crash(), 0.6, verb=0.4)
                    m.add("music", t0, supersaw([midi(n) for n in CHORDS[0][1]] + [midi(57 - 12)], BAR * (b1 - b0), cutoff=3000, a=0.01, r=1.2), 0.4, verb=0.6)
                    m.add("fx", t0 + BEAT * 2, ding(), 0.6, verb=0.5)
                for s in range(4): m.add("fx", t0 + s * BEAT, tick(s % 2 == 0), 0.25 * (1 - (b - b0) * 0.4))
    for (t, name) in sfx:
        if name == "impact": m.add("fx", t, impact(), 0.7)
        elif name == "whoosh": m.add("fx", max(0, t - 0.3), whoosh(0.6), 0.45, pan=rng.uniform(-0.4, 0.4))
        elif name == "swoosh_up": m.add("fx", max(0, t - 0.25), whoosh(0.5, True), 0.4)
        elif name == "glitch": m.add("fx", t, glitch(), 0.45)
        elif name == "tick": m.add("fx", t, tick(True), 0.6)
        elif name == "riser_short": m.add("fx", max(0, t - 1.0), riser(1.0), 0.45)
        elif name == "ding": m.add("fx", t, ding(), 0.5, verb=0.4)
        elif name == "pop": m.add("fx", t, pop(), 0.5)
    # yankı (oda + salon): üstel sönümlü gürültü IR, iki kanal farklı
    ir_t = T(2.2); irs = [hp(rng.uniform(-1, 1, len(ir_t)), 300) * np.exp(-ir_t * 3.2) for _ in range(2)]
    verb = np.stack([fftconvolve(m.bus["verb"][:, c], irs[c])[: m.n] for c in range(2)], 1) * 0.06
    music = m.bus["music"] * side[:, None]
    mix = m.bus["drums"] * 0.62 + music * 1.25 + m.bus["fx"] * 0.85 + verb * side[:, None] * 1.2
    mix = hp(mix.T, 28).T
    mix = np.tanh(mix * 1.3) / np.tanh(1.3)  # yumuşak sınırlayıcı
    n = int(total * SR); mix = mix[:n]
    f = int(0.6 * SR); mix[-f:] *= np.linspace(1, 0, f)[:, None] ** 2
    return mix / (np.max(np.abs(mix)) + 1e-9) * 0.89

def write_wav(path, x):
    import wave
    with wave.open(path, "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())

if __name__ == "__main__":
    import sys
    secs = int(sys.argv[2]) if len(sys.argv) > 2 else 30
    if secs == 30: sec = [(0, 4, "build"), (4, 11, "drop"), (11, 12, "stop"), (12, 14, "drop"), (14, 16, "outro")]
    else: sec = [(0, 4, "intro"), (4, 12, "drop"), (12, 15, "break"), (15, 16, "stop"), (16, 28, "drop"), (28, 29, "stop"), (29, 30, "drop"), (30, 32, "outro")]
    write_wav(sys.argv[1], make(sec, secs * BAR / 1.875 * 1.875 if False else secs))
    print("tamam")
