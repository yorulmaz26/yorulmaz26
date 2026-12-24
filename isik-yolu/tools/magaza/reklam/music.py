"""Prismway reklam fragmanı müziği: 120 BPM, La minör, elektronik (tamamen sentez, telifsiz)."""
import numpy as np, sys, wave
SR = 48000; BPM = 120; BEAT = 60 / BPM; BAR = 4 * BEAT
rng = np.random.default_rng(7)

def n2f(n): return 440.0 * 2 ** ((n - 69) / 12)
def env_adsr(n, a, d, s, r, sus_len):
    a, d, r = int(a*SR), int(d*SR), int(r*SR); sl = max(0, int(sus_len*SR) - a - d)
    e = np.concatenate([np.linspace(0,1,max(a,1)), np.linspace(1,s,max(d,1)), np.full(sl, s), np.linspace(s,0,max(r,1))])
    return e[:n] if len(e) >= n else np.pad(e, (0, n-len(e)))
def lp(x, cutoff):  # tek kutuplu alçak geçiren (cutoff dizi ya da sayı)
    c = np.broadcast_to(np.asarray(cutoff, float), x.shape)
    a = 1 - np.exp(-2*np.pi*c/SR); y = np.empty_like(x); s = 0.0
    for i in range(len(x)): s += a[i]*(x[i]-s); y[i] = s
    return y
def lp_fast(x, cutoff, passes=2):
    a = 1 - np.exp(-2*np.pi*cutoff/SR)
    from scipy.signal import lfilter
    for _ in range(passes): x = lfilter([a], [1, a-1], x)
    return x
def hp_fast(x, cutoff): return x - lp_fast(x, cutoff, 1)
def saw(f, t): return 2*((f*t) % 1.0) - 1
def place(buf, sig, t0, gain=1.0):
    i = int(t0*SR)
    if i >= len(buf): return
    j = min(len(buf), i+len(sig)); buf[i:j] += sig[:j-i]*gain

def kick():
    n = int(0.42*SR); t = np.arange(n)/SR
    f = 45 + 110*np.exp(-t*32); ph = 2*np.pi*np.cumsum(f)/SR
    s = np.sin(ph)*np.exp(-t*7.5); s += 0.35*np.sin(ph*2)*np.exp(-t*30)
    s[:240] += rng.normal(0, .4, 240)*np.linspace(1,0,240)
    return np.tanh(s*1.6)*0.9
def clap():
    n = int(0.35*SR); t = np.arange(n)/SR; nz = rng.normal(0,1,n)
    e = np.zeros(n)
    for k, o in enumerate([0, .011, .022]): e += (t >= o)*np.exp(-np.clip(t-o,0,None)*(140 if k < 2 else 16))
    s = hp_fast(lp_fast(nz, 3500), 900)*e
    return s*0.55
def hat(open_=False):
    n = int((0.25 if open_ else 0.06)*SR); t = np.arange(n)/SR
    s = hp_fast(rng.normal(0,1,n), 7000)*np.exp(-t*(14 if open_ else 70))
    return s*(0.22 if open_ else 0.16)
def impact():
    n = int(2.6*SR); t = np.arange(n)/SR
    f = 32 + 70*np.exp(-t*6); s = np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*1.6)
    nz = lp_fast(rng.normal(0,1,n), 2500)*np.exp(-t*3.5)*0.5
    return np.tanh((s*1.2 + nz))*0.9
def riser(dur):
    n = int(dur*SR); t = np.arange(n)/SR; p = t/dur
    nz = rng.normal(0,1,n); c = 300 + 9000*p**2.2
    s = hp_fast(lp_fast(nz, 6000), 200)
    # bant: kesimi zamanla aç (bloklar halinde)
    out = np.zeros(n); B = 2400
    for i in range(0, n, B):
        seg = s[i:i+B]; out[i:i+B] = lp_fast(seg, float(c[i]), 2)
    tone = sum(np.sin(2*np.pi*np.cumsum(220*(1+3*p**2)*m)/SR) for m in (1, 1.5))*0.12
    return (out*1.4 + tone)*(p**1.6)*0.6
def whoosh(dur=0.5, rev=False):
    n = int(dur*SR); t = np.arange(n)/SR; p = t/dur
    e = np.sin(np.pi*p)**2
    s = lp_fast(hp_fast(rng.normal(0,1,n), 600), 5000)*e*0.35
    return s[::-1] if rev else s
def supersaw(f, dur, voices=7, detune=0.18):
    n = int(dur*SR); t = np.arange(n)/SR; s = np.zeros(n)
    for v in range(voices):
        d = (v - (voices-1)/2)/((voices-1)/2)*detune
        s += saw(f*2**(d/12), t + rng.random())
    return s/voices
def pad_chord(notes, dur, cutoff):
    s = sum(supersaw(n2f(n), dur) for n in notes)/len(notes)
    s = lp_fast(s, cutoff, 2)
    return s*env_adsr(len(s), 0.25, 0.3, 0.85, 0.4, dur)
def pluck(note, dur=0.22):
    n = int(dur*SR); t = np.arange(n)/SR
    s = supersaw(n2f(note), dur, 3, 0.08)
    s = lp_fast(s, 900 + 5000*np.exp(-t[0]*0) , 1)*np.exp(-t*14)
    return s
def bass(note, dur):
    n = int(dur*SR); t = np.arange(n)/SR; f = n2f(note)
    s = 0.7*np.sin(2*np.pi*f*t) + 0.5*lp_fast(saw(f, t), 700, 2)
    return np.tanh(s*1.4)*env_adsr(n, 0.005, 0.1, 0.9, 0.03, dur)

PROG = [(57, [69, 72, 76]), (53, [69, 72, 77]), (48, [67, 72, 76]), (55, [67, 71, 74])]  # Am F C G (bas, akor)

def build(total, sections, out_path):
    """sections: [(bar_start, bar_end, kind)] kind: intro/build/drop/break/outro"""
    N = int(total*SR) + SR*3
    drums, music, fx, sc = (np.zeros(N) for _ in range(4))
    K, C, H, HO = kick(), clap(), hat(), hat(True)
    for b0, b1, kind in sections:
        for bar in range(b0, b1):
            t0 = bar*BAR; root, chord = PROG[bar % 4]
            pos = (bar - b0)/max(1, b1-b0)
            if kind in ("drop", "drop2"):
                for b in range(4):
                    place(drums, K, t0+b*BEAT); sc_t = t0+b*BEAT; place(sc, np.exp(-np.arange(int(.3*SR))/SR*9), sc_t)
                    place(drums, HO, t0+b*BEAT+BEAT/2, 0.9)
                    for s16 in range(4): place(drums, H, t0+b*BEAT+s16*BEAT/4, 0.6 if s16 % 2 else 0.35)
                place(drums, C, t0+BEAT); place(drums, C, t0+3*BEAT)
                for b in range(8): place(music, bass(root-12 if b % 2 == 0 else root, BEAT/2*0.92), t0+b*BEAT/2, 0.55)
                place(music, pad_chord(chord, BAR, 4200 if kind == "drop2" else 3200), t0, 0.32)
                arp = chord + [chord[0]+12, chord[1]+12]
                for s16 in range(16): place(music, pluck(arp[(s16*3) % len(arp)]+12), t0+s16*BEAT/4, 0.22)
            elif kind == "build":
                cut = 500 + 2600*pos
                place(music, pad_chord(chord, BAR, cut), t0, 0.32)
                for b in range(4): place(drums, K, t0+b*BEAT, 0.75)
                div = 2 if pos < 0.5 else 4
                if bar == b1-1: div = 8
                for k in range(4*div//1 if div <= 4 else 16):
                    step = BEAT/ (div if div <= 4 else 4)
                    if k*step < BAR: place(drums, C, t0+k*step, 0.25+0.45*pos)
                for s16 in range(16): place(music, pluck(chord[s16 % 3]+12), t0+s16*BEAT/4, 0.12+0.1*pos)
            elif kind == "intro":
                place(music, pad_chord(chord, BAR, 900), t0, 0.35)
                place(music, bass(root-12, BAR*0.98), t0, 0.35)
                for s8 in range(8): place(music, pluck(chord[s8 % 3]+12), t0+s8*BEAT/2, 0.14)
                for b in range(4): place(drums, H, t0+b*BEAT+BEAT/2, 0.5)
                place(drums, K, t0, 0.7); place(drums, K, t0+2*BEAT, 0.55)
            elif kind == "break":
                place(music, pad_chord(chord, BAR, 2400), t0, 0.5)
                place(music, bass(root-12, BAR*0.98), t0, 0.4)
                for s8 in range(8): place(music, pluck(chord[(s8*2) % 3]+24), t0+s8*BEAT/2, 0.24)
                for b in range(4): place(drums, K, t0+b*BEAT, 0.55); place(drums, HO, t0+b*BEAT+BEAT/2, 0.6)
                place(drums, C, t0+BEAT, 0.5); place(drums, C, t0+3*BEAT, 0.5)
            elif kind == "logo":
                place(music, pad_chord(chord, BAR, 1200 + 1800 * pos), t0, 0.42)
                place(music, bass(root - 24, BAR * 0.98), t0, 0.3)
                for s8 in range(8): place(music, pluck(chord[(s8 * 2) % 3] + 24), t0 + s8 * BEAT / 2, 0.10 + 0.08 * pos)
                if bar == b1 - 1:
                    for b in range(4): place(drums, K, t0 + b * BEAT, 0.5 + 0.1 * b)
            elif kind == "outro":
                if bar == b0:
                    place(music, pad_chord(PROG[0][1], BAR*(b1-b0), 2200), t0, 0.35)
                    place(music, bass(45, BAR*(b1-b0)*0.75), t0, 0.5)
    # sidechain: müzik kick'te eğilir
    duck = 1 - 0.55*np.clip(sc, 0, 1)
    mix = drums + music*duck + fx
    return mix, fx

def finish(mix, total, hits, risers, whooshes, out_path):
    fx = np.zeros_like(mix)
    for t in hits: place(fx, impact(), t, 0.75)
    for t, d in risers: place(fx, riser(d), t - d, 0.55)
    for t in whooshes: place(fx, whoosh(0.45), t - 0.3, 0.6)
    m = mix + fx
    # stereo genişlik: kısa gecikme
    d = int(0.011*SR); L = m.copy(); R = np.concatenate([np.zeros(d), m[:-d]])*0.92 + m*0.08
    # basit hall (geri besleme gecikmeleri)
    for dl, g in ((0.031, .18), (0.047, .14), (0.071, .1), (0.113, .08)):
        k = int(dl*SR); L[k:] += m[:-k]*g*0.5; R[k+97:] += m[:-k-97]*g*0.5
    st = np.stack([L, R], 1)[:int(total*SR)]
    # ses seviyesi: RMS hedefi ve yumuşak sınırlayıcı
    rms = np.sqrt(np.mean(st**2)); st *= 0.2/rms
    st = np.tanh(st*1.15)/np.tanh(1.15)*0.93
    fade = int(0.35*SR); st[-fade:] *= np.linspace(1, 0, fade)[:, None]
    pcm = (np.clip(st, -1, 1)*32767).astype(np.int16)
    with wave.open(out_path, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())

if __name__ == "__main__":
    which = sys.argv[1]; out = sys.argv[2]
    if which == "30":
        sec = [(0,2,"logo"),(2,3,"drop"),(3,5,"intro"),(5,6,"build"),(6,9,"drop"),(9,11,"break"),(11,13,"drop2"),(13,15,"outro")]
        mix, _ = build(30, sec, out)
        finish(mix, 30, hits=[0.15, 2.0, 4.0, 12.0, 22.0, 26.0], risers=[(2.0, 1.2), (4.0, 1.0), (12.0, 2.0), (22.0, 2.0), (26.0, 1.0)],
               whooshes=[1.6, 3.2, 18.0], out_path=out)
    else:
        sec = [(0,2,"logo"),(2,3,"drop"),(3,5,"intro"),(5,7,"build"),(7,13,"drop"),(13,17,"break"),(17,19,"build"),(19,26,"drop2"),(26,27,"build"),(27,30,"outro")]
        mix, _ = build(60, sec, out)
        finish(mix, 60, hits=[0.15, 2.0, 4.0, 14.0, 38.0, 54.0], risers=[(2.0, 1.2), (4.0, 1.0), (14.0, 4.0), (38.0, 4.0), (54.0, 2.0)],
               whooshes=[1.6, 3.2, 26.0, 52.0], out_path=out)
