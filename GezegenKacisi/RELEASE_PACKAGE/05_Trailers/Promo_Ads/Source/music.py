"""Planet Gap reklam fragmanı için özgün elektronik müzik (128 BPM, La minör). Tamamen kodla sentezlenir.
Kullanım: python3 music.py <süre: 30|60> <çıkış.wav> <markers.json>"""
import json, sys
import numpy as np
from scipy import signal

SR = 48000
BPM = 128.0
BEAT = 60.0 / BPM
BAR = BEAT * 4
rng = np.random.default_rng(7)

def midi(n): return 440.0 * 2 ** ((n - 69) / 12)

def env_ad(n, a, d, curve=4.0):
    t = np.arange(n) / SR
    e = np.where(t < a, t / max(a, 1e-6), np.exp(-(t - a) / max(d, 1e-6) * 1.0))
    return e.astype(np.float32)

def saw(freq, n, phase=0.0):
    t = np.arange(n) / SR
    ph = (freq * t + phase) % 1.0
    # polyBLEP'siz basit testere; sonradan alçak geçiren süzgeç kullanıldığı için yeterli
    return (2 * ph - 1).astype(np.float32)

def sos_lp(fc, order=2): return signal.butter(order, min(fc, SR * 0.45), 'low', fs=SR, output='sos')
def sos_hp(fc, order=2): return signal.butter(order, fc, 'high', fs=SR, output='sos')
def sos_bp(lo, hi, order=2): return signal.butter(order, [lo, min(hi, SR * 0.45)], 'band', fs=SR, output='sos')

def sweep_lp(x, f0, f1, block=512):
    """Zamanla değişen alçak geçiren süzgeç (üstel tarama)."""
    y = np.zeros_like(x); n = len(x); zi = None
    for i in range(0, n, block):
        k = i / max(n - 1, 1)
        fc = f0 * (f1 / f0) ** k
        sos = sos_lp(fc, 2)
        if zi is None: zi = signal.sosfilt_zi(sos) * 0
        y[i:i + block], zi = signal.sosfilt(sos, x[i:i + block], zi=zi)
    return y

class Mix:
    def __init__(self, dur):
        self.n = int(dur * SR) + SR * 3
        self.dry = np.zeros((self.n, 2), np.float32)
        self.verb = np.zeros((self.n, 2), np.float32)   # yankı gönderimi
        self.side = np.ones(self.n, np.float32)          # davul tetiklemeli sıkıştırma (pompa)
        self.duck_bus = np.zeros((self.n, 2), np.float32)  # pompalanan kanal (bas, akor)

    def add(self, t, x, gain=1.0, pan=0.0, verb=0.0, duck=False):
        i = int(t * SR)
        if i >= self.n: return
        if x.ndim == 1:
            l = x * gain * np.sqrt(0.5 * (1 - pan)); r = x * gain * np.sqrt(0.5 * (1 + pan))
            x = np.stack([l, r], 1) * 1.414
        else: x = x * gain
        j = min(self.n, i + len(x)); x = x[:j - i]
        (self.duck_bus if duck else self.dry)[i:j] += x
        if verb: self.verb[i:j] += x * verb

    def pump(self, t, depth=0.75, rel=0.22):
        i = int(t * SR); m = int(rel * 1.6 * SR)
        e = 1 - depth * np.exp(-np.arange(m) / SR / rel * 2.2) * np.clip(np.arange(m) / (0.004 * SR), 0, 1).clip(0, 1)
        j = min(self.n, i + m)
        self.side[i:j] = np.minimum(self.side[i:j], e[:j - i])

    def render(self):
        ir_len = int(2.6 * SR)
        t = np.arange(ir_len) / SR
        ir = np.stack([rng.standard_normal(ir_len), rng.standard_normal(ir_len)], 1).astype(np.float32)
        ir *= np.exp(-t / 0.75)[:, None]
        ir[:int(0.012 * SR)] = 0
        ir = signal.sosfilt(sos_lp(6500), ir, axis=0) * 0.05
        wet = np.stack([signal.fftconvolve(self.verb[:, c], ir[:, c])[:self.n] for c in range(2)], 1)
        wet = signal.sosfilt(sos_hp(220), wet, axis=0)
        y = self.dry + self.duck_bus * self.side[:, None] + wet
        y = signal.sosfilt(sos_hp(28), y, axis=0)
        return y

# ---------- sesler ----------
def kick(big=False):
    n = int(0.5 * SR); t = np.arange(n) / SR
    f = 45 + 120 * np.exp(-t / 0.035)
    ph = 2 * np.pi * np.cumsum(f) / SR
    body = np.sin(ph) * np.exp(-t / (0.42 if big else 0.26))
    click = signal.sosfilt(sos_hp(2500), rng.standard_normal(n)) * np.exp(-t / 0.004) * 0.5
    return np.tanh((body + click) * 1.6).astype(np.float32) * 0.9

def clap():
    n = int(0.45 * SR); t = np.arange(n) / SR
    nz = signal.sosfilt(sos_bp(900, 5200), rng.standard_normal(n))
    e = np.zeros(n)
    for d in (0, 0.011, 0.022): e += np.exp(-np.clip(t - d, 0, None) / 0.008) * (t >= d)
    e += np.exp(-t / 0.16) * 0.7
    tone = np.sin(2 * np.pi * 195 * t) * np.exp(-t / 0.05) * 0.4
    return ((nz * e * 0.5) + tone).astype(np.float32) * 0.8

def hat(open_=False):
    n = int((0.25 if open_ else 0.05) * SR); t = np.arange(n) / SR
    nz = signal.sosfilt(sos_hp(7500), rng.standard_normal(n))
    return (nz * np.exp(-t / (0.09 if open_ else 0.014))).astype(np.float32) * 0.35

def supersaw(notes, dur, voices=7, detune=0.18):
    n = int(dur * SR); x = np.zeros(n, np.float32)
    for m in notes:
        for v in range(voices):
            d = (v - (voices - 1) / 2) / ((voices - 1) / 2) * detune
            x += saw(midi(m + d), n, rng.random())
    return x / (len(notes) * voices) * 2.2

def pad_chord(notes, dur, f0, f1):
    x = supersaw(notes, dur)
    x = sweep_lp(x, f0, f1)
    a = int(0.03 * SR); r = int(0.25 * SR)
    e = np.ones(len(x), np.float32); e[:a] = np.linspace(0, 1, a); e[-r:] = np.linspace(1, 0, r)
    # stereo: iki farklı akort
    x2 = sweep_lp(supersaw(notes, dur), f0, f1)
    return np.stack([x * e, x2 * e], 1)

def bass_note(m, dur, cutoff=700):
    n = int(dur * SR); t = np.arange(n) / SR
    x = saw(midi(m), n) * 0.6 + saw(midi(m) * 1.005, n) * 0.4
    sub = np.sin(2 * np.pi * midi(m - 12) * t) * 0.9
    x = signal.sosfilt(sos_lp(cutoff, 4), x)
    e = env_ad(n, 0.004, dur * 0.9)
    return np.tanh((x * 0.8 + sub) * e * 1.4).astype(np.float32) * 0.55

def pluck(m, dur=0.25, bright=4200):
    n = int(dur * SR); t = np.arange(n) / SR
    x = (saw(midi(m), n) + saw(midi(m + 0.08), n)) * 0.5
    x = signal.sosfilt(sos_lp(bright, 2), x) * np.exp(-t / 0.09)
    return x.astype(np.float32) * 0.5

def riser(dur, f0=300, f1=9000):
    n = int(dur * SR); t = np.arange(n) / SR
    nz = rng.standard_normal(n).astype(np.float32)
    y = np.zeros(n, np.float32); zi = None; block = 512
    for i in range(0, n, block):
        k = i / n; fc = f0 * (f1 / f0) ** k
        sos = sos_bp(fc * 0.7, fc * 1.4, 2)
        if zi is None: zi = signal.sosfilt_zi(sos) * 0
        y[i:i + block], zi = signal.sosfilt(sos, nz[i:i + block], zi=zi)
    f = 110 * 2 ** (3 * t / dur)
    tone = np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.25
    e = (t / dur) ** 2.2
    return ((y * 1.6 + tone) * e).astype(np.float32) * 0.6

def impact(dur=3.5):
    n = int(dur * SR); t = np.arange(n) / SR
    f = 32 + 60 * np.exp(-t / 0.12)
    boom = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 1.1)
    nz = signal.sosfilt(sos_lp(3500), rng.standard_normal(n)) * np.exp(-t / 0.35) * 0.6
    return np.tanh((boom * 1.4 + nz) * 1.3).astype(np.float32) * 0.9

def rev_cymbal(dur=1.4):
    n = int(dur * SR); t = np.arange(n) / SR
    nz = signal.sosfilt(sos_hp(3000), rng.standard_normal(n)) * np.exp(-t / 0.5)
    return nz[::-1].astype(np.float32) * 0.4

def whoosh(dur=0.45):
    n = int(dur * SR); t = np.arange(n) / SR
    nz = rng.standard_normal(n).astype(np.float32)
    y = np.zeros(n, np.float32); zi = None
    for i in range(0, n, 256):
        k = i / n; fc = 400 * (6000 / 400) ** np.sin(np.pi * k)
        sos = sos_bp(fc * 0.6, fc * 1.6, 2)
        if zi is None: zi = signal.sosfilt_zi(sos) * 0
        y[i:i + 256], zi = signal.sosfilt(sos, nz[i:i + 256], zi=zi)
    return (y * np.sin(np.pi * t / dur) ** 2).astype(np.float32) * 0.5

# La minör: Am – F – C – G
PROG = [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62]]
ROOT = [45, 41, 36, 43]
ARP = [[69, 72, 76, 81], [65, 69, 72, 77], [64, 67, 72, 76], [62, 67, 71, 74]]

def build(dur):
    # Bölümler: (bar sayısı, tür)
    if dur <= 30:
        sections = [(2, 'intro'), (6, 'drop'), (2, 'drop2'), (1, 'break'), (1, 'build'), (2, 'drop3'), (1, 'end'), (1, 'tail')]
    else:
        sections = [(2, 'intro'), (2, 'light'), (8, 'drop'), (4, 'break'), (2, 'build'), (8, 'drop3'), (2, 'build'), (1, 'end'), (3, 'tail')]
    mx = Mix(dur)
    t = 0.0; bar_i = 0; markers = []
    for nb, kind in sections:
        markers.append({'t': round(t, 4), 'bars': nb, 'kind': kind})
        for b in range(nb):
            tb = t + b * BAR; ch = bar_i % 4; bar_i += 1
            last = b == nb - 1
            full = kind in ('drop', 'drop2', 'drop3')
            if kind == 'intro':
                mx.add(tb, pad_chord(PROG[ch], BAR + 0.2, 300 + 500 * b, 700 + 900 * b), 0.32, verb=0.5)
                mx.add(tb, bass_note(ROOT[ch] - 12, BAR, 200), 0.5)
                for s in range(16):
                    if s % 2 == 1: mx.add(tb + s * BEAT / 4, hat(), 0.25 + 0.04 * s / 16, pan=0.3 if s % 4 == 1 else -0.3)
                if b == 0: mx.add(tb, impact(3.0), 0.5, verb=0.3)
                if b == 1: mx.add(tb, impact(2.5), 0.5, verb=0.4); mx.add(tb, kick(True), 0.6)
                if last:
                    mx.add(tb, riser(BAR), 0.8, verb=0.3)
                    mx.add(tb + BAR - 1.4, rev_cymbal(1.4), 0.8)
                    for s in range(8): mx.add(tb + BAR / 2 + s * BEAT / 4, kick() * 0.5, 0.25 + s * 0.06)
            if kind == 'light':
                mx.add(tb, pad_chord(PROG[ch], BAR + 0.2, 900, 1400), 0.3, verb=0.4, duck=True)
                for k in range(4):
                    mx.add(tb + k * BEAT, kick(), 0.8); mx.pump(tb + k * BEAT, 0.6)
                    mx.add(tb + k * BEAT + BEAT / 2, bass_note(ROOT[ch], BEAT / 2, 500), 0.8, duck=True)
                for s in range(16):
                    mx.add(tb + s * BEAT / 4, pluck(ARP[ch][s % 4], 0.22, 2500), 0.35, pan=0.4 * np.sin(s), verb=0.35)
                if last:
                    mx.add(tb, riser(BAR), 0.9, verb=0.3); mx.add(tb + BAR - 1.4, rev_cymbal(1.4), 0.9)
            if full:
                if b == 0: mx.add(tb, impact(), 0.75, verb=0.35); mx.add(tb, kick(True), 0.9)
                mx.add(tb, pad_chord(PROG[ch], BAR + 0.15, 2600 if kind != 'drop3' else 3800, 3400 if kind != 'drop3' else 5200), 0.42, verb=0.3, duck=True)
                for k in range(4):
                    mx.add(tb + k * BEAT, kick(), 1.0); mx.pump(tb + k * BEAT, 0.8)
                    if k % 2 == 1: mx.add(tb + k * BEAT, clap(), 0.75, verb=0.25)
                    mx.add(tb + k * BEAT + BEAT / 2, hat(True), 0.45, pan=0.2)
                    for q in (BEAT / 4, BEAT * 3 / 4): mx.add(tb + k * BEAT + q, hat(), 0.4, pan=-0.25)
                    mx.add(tb + k * BEAT + BEAT / 2, bass_note(ROOT[ch], BEAT * 0.45, 900), 0.95, duck=True)
                    mx.add(tb + k * BEAT + BEAT * 0.75, bass_note(ROOT[ch] + 12, BEAT * 0.2, 1300), 0.45, duck=True)
                for s in range(16):
                    m = ARP[ch][(s * 3) % 4] + (12 if (kind == 'drop3' and s % 8 == 7) else 0)
                    mx.add(tb + s * BEAT / 4, pluck(m, 0.2, 5200 if kind == 'drop3' else 4200), 0.42, pan=0.5 * np.sin(s * 1.7), verb=0.4)
                if kind == 'drop3' or kind == 'drop2':
                    # yüksek melodi (ana tema)
                    mel = [76, 74, 72, 71] if ch % 2 == 0 else [72, 74, 76, 79]
                    for k, m in enumerate(mel):
                        mx.add(tb + k * BEAT, pluck(m + 12, BEAT * 0.9, 6500) * 1.3, 0.38, verb=0.5)
                if last and kind == 'drop' and dur > 30:
                    mx.add(tb + BAR - 0.6, whoosh(0.6), 0.6)
            if kind == 'break':
                mx.add(tb, pad_chord(PROG[ch], BAR + 0.2, 700, 1100 if dur <= 30 else 1600), 0.4, verb=0.6)
                mx.add(tb, bass_note(ROOT[ch] - 12, BAR * 0.95, 220), 0.6)
                for k in range(4):
                    if k % 2 == 0: mx.add(tb + k * BEAT, kick() * 0.7, 0.6)
                    mx.add(tb + k * BEAT, clap() * 0.5, 0.35 if k % 2 else 0, verb=0.6)
                for s in range(8):
                    mx.add(tb + s * BEAT / 2, pluck(ARP[ch][s % 4] + 12, 0.35, 2200), 0.3, pan=0.6 * (-1) ** s, verb=0.6)
            if kind == 'build':
                mx.add(tb, pad_chord(PROG[ch], BAR + 0.1, 600, 5000), 0.38, verb=0.4)
                mx.add(tb, riser(BAR, 400, 12000), 1.0, verb=0.3)
                # trampet ruloları hızlanır
                steps = [4, 8, 16] if nb == 1 else [4, 8, 16, 32]
                seg = BAR / len(steps) if nb == 1 else BAR / 2
                if nb == 1 or b == nb - 1:
                    pos = 0.0
                    for i, s in enumerate(steps[-2:] if nb > 1 else steps[1:]):
                        for q in range(s // (2 if nb == 1 else 1)):
                            tt = tb + pos + q * (BAR / 2) / (s // (2 if nb == 1 else 1))
                            mx.add(tt, clap() * 0.6, 0.25 + 0.5 * (tt - tb) / BAR, verb=0.3)
                        pos += BAR / 2
                else:
                    for q in range(8): mx.add(tb + q * BEAT / 2, clap() * 0.5, 0.25, verb=0.3)
                for k in range(4): mx.add(tb + k * BEAT, kick() * 0.8, 0.75)
                if last: mx.add(tb + BAR - 1.4, rev_cymbal(1.4), 1.0)
            if kind == 'end':
                mx.add(tb, impact(5.0), 1.0, verb=0.6)
                mx.add(tb, kick(True), 1.0)
                mx.add(tb, pad_chord([57, 64, 69, 72, 76], BAR * 3.2, 5000, 900), 0.5, verb=0.8)
                mx.add(tb, bass_note(33, BAR * 2.2, 300), 0.7)
            if kind == 'tail':
                pass
        t += nb * BAR
    y = mx.render()[:int(dur * SR)]
    # son 1,2 sn yumuşak bitiş
    fo = int(1.2 * SR); y[-fo:] *= np.linspace(1, 0, fo)[:, None] ** 1.5
    # tepe sınırlayıcı (yumuşak)
    y = y / (np.max(np.abs(y)) + 1e-9) * 1.25
    y = np.tanh(y) * 0.97
    return y.astype(np.float32), markers

if __name__ == '__main__':
    dur = float(sys.argv[1]); out = sys.argv[2]; mk = sys.argv[3]
    y, markers = build(dur)
    import wave
    with wave.open(out, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((np.clip(y, -1, 1) * 32767).astype(np.int16).tobytes())
    json.dump({'bpm': BPM, 'bar': BAR, 'sections': markers}, open(mk, 'w'), indent=1)
    print('ok', out, len(y) / SR, markers)
