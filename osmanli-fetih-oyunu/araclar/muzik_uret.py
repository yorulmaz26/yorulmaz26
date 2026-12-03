"""Kuruluştan Fethe – özgün müzik sentezi (telifsiz, bu proje için üretildi).
Çıktılar: menu (ney taksimi + dem), sefer (mehter tarzı yürüyüş), zafer (kısa mehter nidası).
Kullanım: python muzik_uret.py <çıktı klasörü>   (gerekli: numpy; .wav üretir, mp3 için ffmpeg)
"""
import sys, os, wave
import numpy as np

SR = 44100
rng = np.random.default_rng(1299)
OUT = sys.argv[1]


def t_arr(dur):
    return np.arange(int(dur * SR)) / SR


def add(buf, sig, at):
    i = int(at * SR)
    if i >= len(buf):
        return
    n = min(len(sig), len(buf) - i)
    buf[i:i + n] += sig[:n]


def lowpass(x, cutoff):
    # tek kutuplu basit alçak geçiren
    a = np.exp(-2 * np.pi * cutoff / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc = (1 - a) * x[i] + a * acc
        y[i] = acc
    return y


def bandpass_fft(x, lo, hi):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X[(f < lo) | (f > hi)] = 0
    return np.fft.irfft(X, len(x))


def noise(dur):
    return rng.standard_normal(int(dur * SR))


# ---------------- vurmalılar ----------------
def davul_dum(amp=1.0):
    t = t_arr(0.6)
    f = 55 + 45 * np.exp(-t * 18)
    ph = 2 * np.pi * np.cumsum(f) / SR
    body = np.sin(ph) * np.exp(-t * 6.5)
    click = bandpass_fft(noise(0.6), 80, 900) * np.exp(-t * 60) * 0.25
    return amp * (body + click)


def davul_tek(amp=0.5):
    t = t_arr(0.18)
    stick = bandpass_fft(noise(0.18), 900, 4000) * np.exp(-t * 55)
    ring = np.sin(2 * np.pi * 210 * t) * np.exp(-t * 30) * 0.5
    return amp * (stick * 0.7 + ring)


def nakkare(amp=0.25):
    t = t_arr(0.2)
    f = 260 + 60 * np.exp(-t * 40)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 22)
    tap = bandpass_fft(noise(0.2), 1500, 6000) * np.exp(-t * 90) * 0.4
    return amp * (body + tap)


def kos(amp=0.9):
    t = t_arr(1.6)
    f = 38 + 20 * np.exp(-t * 6)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 2.4)
    rumble = lowpass(noise(1.6), 120) * np.exp(-t * 3) * 1.5
    return amp * (body + rumble)


def zil(amp=0.22, dur=1.8):
    t = t_arr(dur)
    hiss = bandpass_fft(noise(dur), 3000, 12000) * np.exp(-t * 2.6)
    metal = sum(np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28)) for f in (3150, 4410, 5270, 6830, 8120)) * 0.08
    metal *= np.exp(-t * 3.2)
    att = np.minimum(1, t / 0.004)
    return amp * att * (hiss + metal)


def def_frame(amp=0.25):
    t = t_arr(0.5)
    body = np.sin(2 * np.pi * 95 * t) * np.exp(-t * 9)
    skin = bandpass_fft(noise(0.5), 300, 2500) * np.exp(-t * 35) * 0.3
    return amp * (body + skin)


# ---------------- nefesliler ----------------
def zurna(freq, dur, amp=0.18):
    """Genizden gelen, parlak çift kamışlı ses: zengin harmonik + formant + vibrato + başta küçük kayış."""
    t = t_arr(dur)
    glide = 1 - 0.018 * np.exp(-t * 28)              # nota başında aşağıdan gelir
    vib = 1 + 0.006 * np.sin(2 * np.pi * 5.6 * t) * np.minimum(1, t / 0.25)
    f = freq * glide * vib
    ph = 2 * np.pi * np.cumsum(f) / SR
    sig = np.zeros_like(t)
    for k in range(1, 16):
        hk = k * freq
        # formant tepe noktaları ~1.2k ve ~2.6k Hz
        w = 1 / k ** 0.6 * (1 + 1.6 * np.exp(-((hk - 1250) / 420) ** 2) + 1.1 * np.exp(-((hk - 2650) / 600) ** 2))
        if hk > 9000:
            break
        sig += w * np.sin(k * ph)
    sig = np.tanh(sig * 0.9)
    breath = bandpass_fft(noise(dur), 1500, 6000) * 0.03
    env = np.minimum(1, t / 0.03) * np.minimum(1, (dur - t) / 0.05)
    return amp * env * (sig + breath)


def ney(freq, dur, amp=0.22):
    """Nefesli, yumuşak kamış flüt: temel + zayıf harmonikler + nefes gürültüsü, yavaş vibrato."""
    t = t_arr(dur)
    vib = 1 + 0.004 * np.sin(2 * np.pi * 4.6 * t) * np.clip((t - 0.25) / 0.6, 0, 1)
    ph = 2 * np.pi * np.cumsum(freq * vib) / SR
    tone = np.sin(ph) + 0.22 * np.sin(2 * ph) + 0.06 * np.sin(3 * ph)
    breath_n = noise(dur)
    breath = bandpass_fft(breath_n, freq * 0.8, freq * 3.2) * 0.25 + bandpass_fft(breath_n, 2500, 7000) * 0.05
    a = np.clip(t / 0.18, 0, 1) ** 1.5
    r = np.clip((dur - t) / 0.35, 0, 1)
    swell = 0.85 + 0.15 * np.sin(np.pi * np.clip(t / max(dur, 0.01), 0, 1))
    return amp * a * r * swell * (tone + breath)


# ---------------- Hicaz dizisi ----------------
def hicaz(root):
    # Hicaz yaklaşık eşit tamperamanla: 1, b2, 3, 4, 5, b6, b7, 8
    steps = [0, 1, 4, 5, 7, 8, 10, 12]
    def deg(d):
        o, i = divmod(d, 7)
        return root * 2 ** ((steps[i] + 12 * o) / 12)
    return deg


def write(name, x, peak=0.89):
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    pcm = (x * 32767).astype(np.int16)
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    print(path, round(len(x) / SR, 1), "sn")


# ================= 1) SEFER: mehter tarzı yürüyüş =================
def sefer():
    bpm = 100
    e = 60 / bpm / 2                       # sekizlik
    bar = 8 * e
    deg = hicaz(587.33)                    # Re (D5) Hicaz
    A = [[(4, 2), (4, 1), (3, 1), (2, 2), (3, 2)],
         [(4, 2), (5, 1), (4, 1), (3, 2), (2, 2)],
         [(3, 1), (2, 1), (1, 2), (2, 2), (3, 2)],
         [(2, 4), (1, 2), (0, 2)],
         [(0, 2), (1, 1), (2, 1), (3, 2), (4, 2)],
         [(5, 2), (4, 1), (3, 1), (4, 4)],
         [(3, 1), (2, 1), (1, 1), (2, 1), (3, 2), (2, 1), (1, 1)],
         [(0, 8)]]
    B = [[(4, 2), (6, 2), (7, 2), (6, 1), (5, 1)],
         [(4, 4), (5, 2), (4, 2)],
         [(3, 2), (4, 1), (5, 1), (6, 2), (5, 1), (4, 1)],
         [(4, 6), (None, 2)],
         [(7, 2), (7, 1), (6, 1), (5, 2), (6, 2)],
         [(5, 1), (4, 1), (3, 1), (4, 1), (5, 4)],
         [(4, 2), (3, 1), (2, 1), (1, 2), (2, 2)],
         [(0, 6), (None, 2)]]
    form = [None, None] + A + A + B + A     # 2 ölçü giriş (yalnız vurmalı)
    total = len(form) * bar
    buf = np.zeros(int(total * SR) + SR)
    # usul (düyek benzeri): D . T T D . T .
    pat = ["D", None, "T", "T", "D", None, "T", None]
    for m in range(len(form)):
        t0 = m * bar
        for k, p in enumerate(pat):
            if p == "D": add(buf, davul_dum(0.9), t0 + k * e)
            elif p == "T": add(buf, davul_tek(0.45), t0 + k * e)
            add(buf, nakkare(0.16 if k % 2 else 0.22), t0 + k * e + (0.012 if k % 2 else 0))
        if m % 2 == 0: add(buf, kos(0.7), t0)
        if m % 4 == 0: add(buf, zil(0.26), t0)
        if m % 8 == 7: add(buf, zil(0.2, 1.2), t0 + 6 * e)
    # melodi: iki zurna (biri hafif akortsuz → koro etkisi), ikinci A'da bir oktav aşağı katlama
    for m, meas in enumerate(form):
        if meas is None: continue
        t = m * bar
        second_a = 2 + 8 <= m < 2 + 16
        for d, n in meas:
            dur = n * e
            if d is not None:
                f = deg(d)
                add(buf, zurna(f, dur * 0.96, 0.16), t)
                add(buf, zurna(f * 1.004, dur * 0.96, 0.10), t + 0.008)
                if second_a: add(buf, zurna(f / 2, dur * 0.96, 0.10), t)
            t += dur
    buf = buf[:int(total * SR)]
    # döngü dikişi: kuyruğu başa ekle (zil/kös sönümü kesilmesin)
    return buf


# ================= 2) MENÜ: ney taksimi + dem =================
def menu():
    deg = hicaz(440.0)                     # La (A4) Hicaz
    phrases = [
        [(4, 2.0), (5, 0.6), (4, 0.6), (3, 0.8), (2, 1.6), (None, 0.9)],
        [(2, 0.5), (3, 0.5), (4, 1.2), (3, 0.5), (2, 0.5), (1, 1.0), (0, 2.4), (None, 1.3)],
        [(0, 0.6), (1, 0.6), (2, 0.6), (3, 0.9), (4, 0.6), (5, 0.6), (6, 0.9), (7, 2.2), (None, 0.9)],
        [(7, 0.6), (6, 0.6), (5, 1.0), (4, 0.8), (5, 0.5), (4, 0.5), (3, 0.9), (2, 1.4), (None, 0.9)],
        [(3, 0.6), (2, 0.6), (1, 1.2), (2, 0.6), (1, 0.6), (0, 3.2), (None, 2.5)],
    ]
    lead = 2.5
    total = lead + sum(d for p in phrases for _, d in p) + 1.0
    N = int(total * SR)
    # dem (drone): döngüde tık olmasın diye frekans, toplam sürede tam sayıda dalga olacak şekilde ayarlanır
    def loopfreq(f):
        cycles = round(f * N / SR)
        return cycles * SR / N
    t = np.arange(N) / SR
    f1, f2 = loopfreq(110.0), loopfreq(165.0)
    lfo_f = round(0.07 * N / SR) * SR / N
    drone = (np.sin(2 * np.pi * f1 * t) + 0.35 * np.sin(2 * np.pi * 2 * f1 * t) + 0.25 * np.sin(2 * np.pi * f2 * t))
    drone *= 0.09 * (0.8 + 0.2 * np.sin(2 * np.pi * lfo_f * t))
    buf = drone.copy()
    at = lead
    for p in phrases:
        for d, dur in p:
            if d is not None:
                add(buf, ney(deg(d), dur + 0.15, 0.24), at)
            at += dur
    # yumuşak def vuruşu: her 4 saniyede düm, arada tek
    k = 0.0
    while k < total - 0.6:
        add(buf, def_frame(0.10), k)
        add(buf, def_frame(0.05), k + 2.0)
        k += 4.0
    return buf[:N]


# ================= 3) ZAFER: kısa mehter nidası =================
def zafer():
    deg = hicaz(587.33)
    e = 0.27
    notes = [(0, 1), (2, 1), (4, 2), (4, 1), (5, 1), (4, 1), (3, 1), (4, 2), (7, 4), (7, 6)]
    total = sum(n for _, n in notes) * e + 2.2
    buf = np.zeros(int(total * SR))
    t = 0.0
    for i, (d, n) in enumerate(notes):
        dur = n * e
        add(buf, zurna(deg(d), dur * 0.97, 0.17), t)
        add(buf, zurna(deg(d) * 1.004, dur * 0.97, 0.11), t + 0.01)
        add(buf, zurna(deg(d) / 2, dur * 0.97, 0.08), t)
        add(buf, davul_dum(0.8), t)
        if n >= 2: add(buf, davul_tek(0.4), t + e)
        t += dur
    add(buf, kos(1.0), 0); add(buf, zil(0.3), 0)
    end = t - 10 * e
    add(buf, kos(1.0), end); add(buf, zil(0.35, 2.2), end)
    for k in range(6):
        add(buf, davul_dum(0.7 + 0.05 * k), end + k * e * 0.5)
    fade = np.ones_like(buf); n = int(0.6 * SR); fade[-n:] = np.linspace(1, 0, n)
    return buf * fade


os.makedirs(OUT, exist_ok=True)
write("muzik_menu", menu(), 0.8)
write("muzik_sefer", sefer(), 0.85)
write("muzik_zafer", zafer(), 0.89)
