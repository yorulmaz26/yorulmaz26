#!/usr/bin/env python3
"""Reklam videosu müziği (projeye özgü, tamamen sentezlenmiş): 120 BPM, Am–F–C–G, elektronik pop.
Kullanım: python3 tools/audio/gen_trailer_music.py <30|60> <çıktı.wav>
Bölümler videonun kurgusuyla hizalıdır (1 vuruş = 0,5 sn, 1 ölçü = 2 sn)."""
import sys, wave
import numpy as np

SR = 48000
BPM = 120.0
BEAT = 60.0 / BPM
BAR = 4 * BEAT
rng = np.random.default_rng(7)


def mtof(m): return 440.0 * 2 ** ((m - 69) / 12.0)


def lp1(x, fc):
    """Basit tek kutuplu alçak geçiren (fc sabit veya dizi)."""
    a = np.exp(-2 * np.pi * np.asarray(fc) / SR)
    y = np.empty_like(x); s = 0.0
    if np.ndim(a) == 0:
        for i in range(len(x)): s = (1 - a) * x[i] + a * s; y[i] = s
    else:
        for i in range(len(x)): s = (1 - a[i]) * x[i] + a[i] * s; y[i] = s
    return y


def fft_lp(x, fc):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / np.sqrt(1 + (f / fc) ** 4); return np.fft.irfft(X, len(x))


def fft_hp(x, fc):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / np.sqrt(1 + (fc / np.maximum(f, 1)) ** 4); return np.fft.irfft(X, len(x))


def saw(f, n, phase=0.0):
    t = np.arange(n) / SR
    # bant sınırlı testere (toplamsal)
    y = np.zeros(n)
    k = 1
    while k * f < 12000 and k < 40:
        y += np.sin(2 * np.pi * k * f * t + phase * k) / k
        k += 1
    return y * (2 / np.pi)


def env_adsr(n, a, d, s, r, gate):
    t = np.arange(n) / SR
    e = np.where(t < a, t / max(a, 1e-4), 0)
    e = np.where((t >= a) & (t < a + d), 1 - (1 - s) * (t - a) / max(d, 1e-4), e)
    e = np.where((t >= a + d) & (t < gate), s, e)
    e = np.where(t >= gate, s * np.exp(-(t - gate) / max(r, 1e-4)), e)
    return e


class Mix:
    def __init__(self, dur):
        self.n = int(dur * SR) + SR * 3
        self.L = np.zeros(self.n); self.R = np.zeros(self.n)
        self.side = np.ones(self.n)  # sidechain zarfı

    def add(self, t, x, gain=1.0, pan=0.0, duck=False):
        i = int(t * SR)
        if i >= self.n: return
        x = x[: self.n - i] * gain
        if duck: x = x * self.side[i:i + len(x)]
        self.L[i:i + len(x)] += x * np.sqrt(0.5 * (1 - pan))
        self.R[i:i + len(x)] += x * np.sqrt(0.5 * (1 + pan))


def kick():
    n = int(0.45 * SR); t = np.arange(n) / SR
    f = 45 + 110 * np.exp(-t / 0.035)
    ph = 2 * np.pi * np.cumsum(f) / SR
    body = np.sin(ph) * np.exp(-t / 0.22)
    click = rng.standard_normal(n) * np.exp(-t / 0.004) * 0.3
    return np.tanh(1.6 * (body + click))


def snare():
    n = int(0.3 * SR); t = np.arange(n) / SR
    nz = fft_hp(rng.standard_normal(n), 1800) * np.exp(-t / 0.09)
    tone = np.sin(2 * np.pi * 190 * t) * np.exp(-t / 0.05)
    return 0.8 * nz + 0.5 * tone


def clap():
    n = int(0.35 * SR); t = np.arange(n) / SR
    e = np.zeros(n)
    for k, off in enumerate((0, 0.011, 0.022, 0.034)):
        i = int(off * SR); tt = t[: n - i]
        e[i:] += np.exp(-tt / (0.012 if k < 3 else 0.12))
    return fft_hp(rng.standard_normal(n), 1200) * e * 0.8


def hat(open_=False):
    n = int((0.25 if open_ else 0.06) * SR); t = np.arange(n) / SR
    return fft_hp(rng.standard_normal(n), 7000) * np.exp(-t / (0.08 if open_ else 0.015))


def supersaw(freqs, dur, cutoff=3000, voices=5, detune=0.012):
    n = int(dur * SR); y = np.zeros(n)
    for f in freqs:
        for v in range(voices):
            d = 1 + detune * (v - (voices - 1) / 2) / ((voices - 1) / 2)
            y += saw(f * d, n, phase=rng.uniform(0, 6.28))
    y /= max(1, len(freqs) * voices) ** 0.6
    return fft_lp(y, cutoff)


def pluck(f, dur=0.22, cutoff=4200):
    n = int(dur * SR); t = np.arange(n) / SR
    y = saw(f, n) + 0.5 * saw(f * 2.003, n)
    y = fft_lp(y, cutoff) * np.exp(-t / 0.08)
    return y


def bass_note(f, dur):
    n = int(dur * SR)
    y = saw(f, n) * 0.6 + np.sin(2 * np.pi * f * np.arange(n) / SR) * 0.7
    y = fft_lp(y, 900) * env_adsr(n, 0.004, 0.08, 0.8, 0.05, dur * 0.85)
    return np.tanh(1.4 * y)


def lead_note(f, dur):
    n = int(dur * SR); t = np.arange(n) / SR
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5.5 * t) * np.clip((t - 0.12) * 4, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR
    y = np.sign(np.sin(ph)) * 0.35 + np.sin(2 * ph) * 0.3 + np.sin(ph) * 0.5
    y = fft_lp(y, 3200) * env_adsr(n, 0.01, 0.1, 0.75, 0.12, dur * 0.9)
    return y


def riser(dur):
    n = int(dur * SR); t = np.arange(n) / SR
    nz = rng.standard_normal(n)
    fc = 300 * (40 ** (t / dur))
    y = lp1(fft_hp(nz, 200), fc) * (t / dur) ** 2
    f = 200 * (8 ** (t / dur)); tone = np.sin(2 * np.pi * np.cumsum(f) / SR) * (t / dur) ** 3 * 0.25
    return y * 1.4 + tone


def impact(big=1.0):
    n = int(2.8 * SR); t = np.arange(n) / SR
    f = 30 + 70 * np.exp(-t / 0.08)
    boom = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.9)
    crash = fft_hp(rng.standard_normal(n), 3000) * np.exp(-t / 0.7) * 0.35
    return np.tanh(1.5 * big * (boom + crash))


def downlifter(dur=1.2):
    n = int(dur * SR); t = np.arange(n) / SR
    fc = 6000 * (0.03 ** (t / dur))
    return lp1(rng.standard_normal(n), fc) * (1 - t / dur) * 0.6


def snare_roll(start, dur, m):
    steps = [0.25, 0.25, 0.125, 0.0625]
    t = start; q = 0
    while t < start + dur - 1e-6:
        frac = (t - start) / dur
        step = BEAT * steps[min(3, int(frac * 4))]
        m.add(t, snare(), 0.18 + 0.4 * frac)
        t += step


def chord_tones(root):  # minör/major üçlü (A minör ölçeği)
    return {"Am": [57, 60, 64], "F": [53, 57, 60], "C": [48, 52, 55], "G": [55, 59, 62]}[root]


PROG = ["Am", "F", "C", "G"]
BASS = {"Am": 45, "F": 41, "C": 36, "G": 43}
MELODY = [  # (vuruş, midi, uzunluk vuruş) — 2 ölçülük motif
    (0, 76, 1), (1, 74, 0.5), (1.5, 72, 0.5), (2, 74, 1), (3, 72, 1),
    (4, 69, 1), (5, 72, 0.5), (5.5, 74, 0.5), (6, 76, 1.5), (7.5, 79, 0.5),
]


def render(sections, total):
    m = Mix(total)
    # sidechain zarfı: dört vuruşta kick bölümlerinde
    for (a, b, kind) in sections:
        if kind in ("groove", "full", "drop"):
            t = a
            while t < b - 1e-6:
                i = int(t * SR); n = int(0.35 * SR)
                env = 1 - 0.7 * np.exp(-np.arange(n) / SR / 0.09)
                m.side[i:i + n] = np.minimum(m.side[i:i + n], env[: max(0, min(n, m.n - i))])
                t += BEAT
    for (a, b, kind) in sections:
        bar0 = int(round(a / BAR)); nbars = int(round((b - a) / BAR))
        for k in range(nbars):
            t0 = a + k * BAR; ch = PROG[(bar0 + k) % 4]; tones = chord_tones(ch)
            if kind == "intro":
                for s in range(8):
                    nt = tones[s % 3] + 12 * (1 + (s // 3) % 2)
                    m.add(t0 + s * BEAT / 2, pluck(mtof(nt), cutoff=1500 + 2500 * (k + s / 8) / max(1, nbars)), 0.28, pan=(-0.4 if s % 2 else 0.4))
                m.add(t0, supersaw([mtof(x) for x in tones], BAR, cutoff=900), 0.12)
            if kind in ("groove", "full", "drop", "break"):
                m.add(t0, supersaw([mtof(x + 12) for x in tones], BAR, cutoff=(1800 if kind == "break" else 4200)), 0.16 if kind != "break" else 0.2, duck=kind != "break")
            if kind in ("groove", "full", "drop"):
                for bt in range(4):
                    m.add(t0 + bt * BEAT, kick(), 0.9)
                    m.add(t0 + bt * BEAT + BEAT / 2, hat(), 0.16, pan=0.3)
                    m.add(t0 + bt * BEAT + BEAT / 4, hat(), 0.07, pan=-0.3)
                    m.add(t0 + bt * BEAT + 3 * BEAT / 4, hat(), 0.07, pan=-0.3)
                    if bt % 2 == 1: m.add(t0 + bt * BEAT, clap(), 0.45); m.add(t0 + bt * BEAT, snare(), 0.25)
                    for e in range(2):  # sekizlik bas
                        m.add(t0 + bt * BEAT + e * BEAT / 2, bass_note(mtof(BASS[ch]), BEAT / 2), 0.42, duck=True)
                for s in range(8):  # arp
                    nt = tones[[0, 1, 2, 1][s % 4]] + 24
                    m.add(t0 + s * BEAT / 2, pluck(mtof(nt)), 0.12, pan=(-0.5 if s % 2 else 0.5), duck=True)
            if kind in ("full", "drop"):
                off = (bar0 + k) % 2
                for (bt, mid, ln) in MELODY:
                    if off * 4 <= bt < off * 4 + 4:
                        m.add(t0 + (bt - off * 4) * BEAT, lead_note(mtof(mid), ln * BEAT), 0.2 if kind == "full" else 0.26)
            if kind == "break":
                for bt in range(0, 4, 2):  # vuruş vurguları (kelime çarpmaları)
                    m.add(t0 + bt * BEAT, impact(0.55)[: int(1.0 * SR)], 0.35)
                    m.add(t0 + bt * BEAT, bass_note(mtof(BASS[ch] - 12), BEAT * 1.5), 0.5)
            if kind == "build":
                m.add(t0, supersaw([mtof(x + 12) for x in tones], BAR, cutoff=1200 + 2500 * k / max(1, nbars)), 0.16)
                for bt in range(4): m.add(t0 + bt * BEAT, kick(), 0.55 + 0.1 * k)
            if kind == "outro":
                m.add(t0, supersaw([mtof(x + 12) for x in chord_tones("Am")] + [mtof(45)], 3.5, cutoff=2600), 0.3 if k == 0 else 0.0)
        if kind == "build":
            snare_roll(a, b - a, m); m.add(a, riser(b - a), 0.55)
        if kind in ("drop", "outro", "hit"):
            m.add(a, impact(1.0), 0.75)
        if kind == "groove" and a > 0:
            m.add(a, impact(0.6)[: int(1.2 * SR)], 0.4)
    m.add(0, impact(0.8), 0.6)  # açılış vuruşu (stüdyo logosu)
    m.add(2.0, impact(0.75), 0.5)  # oyun logosu vuruşu
    # oda yankısı (kısa)
    ir_n = int(0.9 * SR); ir = rng.standard_normal(ir_n) * np.exp(-np.arange(ir_n) / SR / 0.25); ir[0] = 0
    ir = fft_lp(ir, 5000) * 0.08
    for ch_ in ("L", "R"):
        x = getattr(m, ch_)
        wet = np.fft.irfft(np.fft.rfft(x, len(x) + ir_n) * np.fft.rfft(ir, len(x) + ir_n))[: len(x)]
        setattr(m, ch_, x + wet)
    out = np.stack([m.L, m.R], 1)[: int(total * SR)]
    # son 1,2 sn sönüm + ana limiter
    nf = int(1.2 * SR); out[-nf:] *= np.linspace(1, 0, nf)[:, None] ** 1.5
    out = np.tanh(out / (np.max(np.abs(out)) * 0.55)) * 0.89
    return out


def main():
    mode = sys.argv[1]; path = sys.argv[2]
    if mode == "30":
        S = [(0, 4, "intro"), (4, 8, "groove"), (8, 16, "full"), (16, 20, "break"), (20, 24, "build"), (24, 26, "drop"), (26, 30, "outro")]
        total = 30
    else:
        S = [(0, 4, "intro"), (4, 12, "groove"), (12, 28, "full"), (28, 32, "groove"), (32, 40, "break"),
             (40, 44, "build"), (44, 54, "drop"), (54, 60, "outro")]
        total = 60
    out = render(S, total)
    pcm = (out * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    print("müzik:", path, total, "sn")


if __name__ == "__main__":
    main()
