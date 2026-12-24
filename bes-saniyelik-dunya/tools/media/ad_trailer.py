#!/usr/bin/env python3
"""Stopwatch Shuffle reklam videoları (İngilizce): 30 sn ve 60 sn, yatay 16:9 ve dikey 9:16.

Kullanım: python3 ad_trailer.py <kayıt_klasörü> <30|60> <h|v> <çıktı.mp4> [--fps 60] [--preview N]
Kayıtlar: MediaTour RECORD, 2560x1440, 60 kare/sn (bkz. 05_Trailers/Source_Files/README.md).
Müzik ve efekt sesleri ad_music.py ile aynı vuruş ızgarasında üretilir (128 BPM; 1 vuruş = 0.46875 sn).
"""
import sys, os, json, argparse
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ad_engine as E
E.SRC_W, E.SRC_H = 2560, 1440
from ad_engine import *
from ad_cards import *
import ad_music as M

B = M.BEAT; BAR = M.BAR
def b(n): return n * B  # vuruş -> saniye

# ---- çekimler: (kayıt, kaynak saniye, odak (x, y), dikey kesit merkezi) — kayıtlardan seçildi ----
SHOTS = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "ad_shots.json"), encoding="utf-8"))

def S(name, dur, speed=1.0, zoom=(1.0, 1.0), tin="punch", **kw):
    sh = SHOTS[name]
    return Seg(sh["clip"], sh["t"], dur, speed=speed, zoom=zoom, focus=tuple(sh.get("focus", (0.33, 0.62))), tin=tin,
               vfocus=sh.get("vfocus"), **kw)

class Timeline:
    def __init__(self, c): self.c = c; self.t = 0.0
    def put(self, seg, label=None, sfx=None):
        """Bölümü sıradaki zamana ekler; giriş geçişine uygun efekt sesi ve isteğe bağlı kural etiketi."""
        c = self.c; t0 = self.t; c.seg(t0, seg)
        snd = {"glitch": "glitch", "whip": "whoosh", "zoom": "swoosh_up"}.get(seg.tin)
        if sfx: snd = sfx
        if snd and t0 > 0: c.sfx(t0, snd)
        if seg.tin == "glitch": c.flash(t0, 0.25, 0.08)
        if label:
            txt, col = RULES[label]
            y = c.H - (190 if not c.vertical else 520); x = 50 if not c.vertical else 40
            c.overlay(t0 + 0.02, t0 + seg.dur, label_pill(txt, col, x, y, seg.dur - 0.02, size=58 if not c.vertical else 60))
        self.t += seg.dur
        return t0
    def mark(self, beat):
        """Kurgu vuruş ızgarasından kaymasın: bu noktada beklenen vuruş."""
        assert abs(self.t - b(beat)) < 1e-6, f"zaman kayması: {self.t:.4f} != vuruş {beat} ({b(beat):.4f})"

def slam(c, t0, t1, text, size, y=None, fill=WHITE, glow=None, sfx="pop", angle=0.0, x=None):
    H, W = c.H, c.W
    yy = y if y is not None else H * 0.42
    tw = text_rgba(text, size, fill, NAVY, slant=-0.12, glow=glow).shape[1]
    if tw > W * 0.92: size = int(size * W * 0.92 / tw)  # dikeyde taşmasın
    c.overlay(t0, t1, slam_text(text, size, x if x is not None else W / 2, yy, fill=fill, glow=glow, total=t1 - t0, angle=angle))
    if sfx: c.sfx(t0, sfx)

def size_for(c, h_size):
    return int(h_size * (0.92 if c.vertical else 1.0))

# ------------------------------------------------------------------ 30 saniye
def build30(c):
    tl = Timeline(c); v = c.vertical; ty = c.H * (0.40 if not v else 0.17); tyb = c.H * (0.40 if not v else 0.86)
    # 0–1.875: kanca — ters yer çekimi + "THE RULES CHANGE EVERY 5 SECONDS"
    tl.put(S("rev_ceiling", b(2), zoom=(1.45, 1.3), tin="cut"))
    tl.put(S("fast_jump", b(2), zoom=(1.35, 1.2), tin="glitch"))
    for i, (w, sz) in enumerate([("THE RULES", 190), ("CHANGE", 230)]):
        slam(c, b(i * 2), b(i * 2 + 2), w, size_for(c, sz), y=ty, sfx="impact" if i == 0 else "pop")
    # 1.875–7.5: kurallar (her 2 vuruşta bir), sonra 3-2-1
    tl.put(S("ice_slide", b(2), zoom=(1.3, 1.15), tin="glitch"), "ice")
    tl.put(S("ghost_plat", b(2), zoom=(1.3, 1.15), tin="glitch"), "ghost")
    slam(c, b(4), b(8), "EVERY 5 SECONDS!", size_for(c, 150 if not v else 120), y=ty, fill=WHITE, glow=None, sfx="impact")
    tl.put(S("bouncy", b(2), zoom=(1.3, 1.15), tin="glitch"), "bouncy")
    tl.put(S("small", b(2), zoom=(1.4, 1.2), tin="glitch"), "small")
    tl.mark(12)
    tl.put(S("saw_near", b(4), speed=[(0, 1.0), (0.4, 0.45), (1, 0.45)], zoom=(1.25, 1.5), tin="whip"))
    for k, d in enumerate((3, 2, 1)):
        c.overlay(b(13 + k), b(14 + k), countdown_disc(d, c.W / 2, c.H * (0.50 if not v else 0.42), B, r=210 if not v else 230)); c.sfx(b(13 + k), "tick")
    tl.mark(16)
    # 7.5 DROP
    c.flash(b(16), 0.8, 0.25); c.shake(b(16), 22, 0.35); c.sfx(b(16), "impact")
    tl.put(S("tap_jump", b(4), zoom=(1.0, 1.15), tin="zoom"))
    for k, w in enumerate(["TAP.", "JUMP.", "SURVIVE."]):
        slam(c, b(16 + k), b(19 + 0.95) if k == 2 else b(17 + k), w, size_for(c, 210), y=ty, sfx="pop", fill=GOLD if k == 2 else WHITE)
    tl.put(S("fast_run", b(2), zoom=(1.2, 1.35), tin="whip"), "fast")
    tl.put(S("rev_run2", b(2), zoom=(1.3, 1.2), tin="glitch"), "rev")
    slam(c, b(20), b(24), "500 LEVELS", size_for(c, 200), y=tyb, sfx="impact", glow=None)
    # 10 dünya: her vuruşta farklı harita
    for k, nm in enumerate(["world2", "world3", "world4", "world5"]):
        tl.put(S(nm, b(1), zoom=(1.08, 1.0), tin="cut" if k else "whip"))
    slam(c, b(24), b(28), "10 WILD WORLDS", size_for(c, 170), y=ty, sfx="impact")
    tl.mark(28)
    # kahramanlar kartı
    c.card(tl.t, tl.t + b(4), heroes_card(c.W, c.H, b(4))); c.sfx(tl.t, "whoosh"); c.flash(tl.t, 0.6, 0.12)
    for k in range(12): c.sfx(tl.t + k * B / 4, "pop") if k % 2 == 0 else None
    tl.t += b(4)
    tl.put(S("endless", b(4), speed=0.95, zoom=(1.0, 1.1), tin="zoom"))
    slam(c, b(32), b(36), "ENDLESS MODE", size_for(c, 190), y=ty, sfx="impact")
    tl.mark(36)
    tl.put(S("spikes_fast", b(2), zoom=(1.3, 1.15), tin="glitch"), "control")
    tl.put(S("shift", b(2), zoom=(1.3, 1.15), tin="glitch"), "shift")
    tl.put(S("slow_rule", b(2), zoom=(1.3, 1.15), tin="glitch"), "slow")
    tl.put(S("ice2", b(2), zoom=(1.25, 1.1), tin="glitch"), "ice")
    tl.mark(44)
    # 20.625–22.5 duruş: ağır çekim + soru
    tl.put(S("slowmo_jump", b(4), speed=[(0, 0.5), (0.25, 0.18), (1, 0.18)], zoom=(1.3, 1.65), tin="zoom"))
    slam(c, b(44), b(48), "CAN YOU KEEP UP?", size_for(c, 160), y=ty, sfx=None, fill=WHITE)
    # 22.5 DROP 2: vuruş başına kesme
    c.flash(b(48), 0.8, 0.22); c.shake(b(48), 20, 0.3); c.sfx(b(48), "impact")
    for k, nm in enumerate(["burst1", "burst2", "burst3", "burst4", "burst5", "burst6"]):
        tl.put(S(nm, b(1), zoom=(1.25, 1.1), tin="glitch" if k % 2 else "punch", rgb=4))
    tl.mark(54)
    tl.put(S("win", b(2), speed=1.0, zoom=(1.25, 1.4) if not v else (1.0, 1.06), tin="zoom"))
    tl.mark(56)
    slam(c, b(54), b(56), "3 STARS!", size_for(c, 170), y=c.H * (0.66 if not v else 0.80), x=c.W * (0.66 if not v else 0.5), fill=GOLD, sfx="ding", angle=-6)
    # 26.25–30 bitiş kartı
    c.card(b(56), c.total, end_card(c.W, c.H, c.total - b(56))); c.flash(b(56), 0.9, 0.2); c.shake(b(56), 16, 0.3)
    return [(0, 4, "build"), (4, 11, "drop"), (11, 12, "stop"), (12, 14, "drop"), (14, 16, "outro")]

# ------------------------------------------------------------------ 60 saniye
def build60(c):
    tl = Timeline(c); v = c.vertical; ty = c.H * (0.40 if not v else 0.17); tyb = c.H * (0.40 if not v else 0.86)
    # 0–7.5 giriş: sakin başlangıç, tik-tak, ilk kural değişimi
    tl.put(S("calm_start", b(8), zoom=(1.0, 1.25), tin="cut"))
    slam(c, b(1), b(7.6), "EVERY 5 SECONDS...", size_for(c, 140 if not v else 110), y=ty, sfx="impact")
    tl.put(S("rev_ceiling", b(4), zoom=(1.5, 1.3), tin="glitch"), "rev")
    slam(c, b(8), b(12), "THE WORLD CHANGES!", size_for(c, 128 if not v else 100), y=ty, sfx="impact", fill=GOLD)
    for k, d in enumerate((3, 2, 1)):
        c.overlay(b(13 + k), b(14 + k), countdown_disc(d, c.W / 2, c.H * (0.50 if not v else 0.42), B, r=210 if not v else 230)); c.sfx(b(13 + k), "tick")
    tl.put(S("ice_slide", b(1), tin="glitch")); tl.put(S("ghost_plat", b(1), tin="glitch")); tl.put(S("bouncy", b(1), tin="glitch")); tl.put(S("small", b(1), tin="glitch"))
    tl.mark(16)
    # 7.5 DROP 1
    c.flash(b(16), 0.8, 0.25); c.shake(b(16), 22, 0.35); c.sfx(b(16), "impact")
    tl.put(S("tap_jump", b(4), zoom=(1.0, 1.15), tin="zoom"))
    slam(c, b(16), b(18), "TAP TO JUMP", size_for(c, 170), y=ty, sfx="pop")
    slam(c, b(18), b(20), "HOLD TO JUMP HIGHER", size_for(c, 130 if not v else 100), y=ty, sfx="pop", fill=GOLD)
    for nm, lab in [("rev_run2", "rev"), ("ice2", "ice"), ("fast_run", "fast"), ("ghost2", "ghost"), ("bouncy2", "bouncy"), ("small2", "small")]:
        tl.put(S(nm, b(2), zoom=(1.3, 1.15), tin="glitch"), lab)
    slam(c, b(20), b(24), "9 CRAZY RULES", size_for(c, 170), y=tyb, sfx="impact")
    tl.mark(32)
    tl.put(S("saw_near", b(4), speed=[(0, 1.0), (0.3, 0.3), (0.8, 0.3), (1, 1.0)], zoom=(1.2, 1.6), tin="whip"))
    slam(c, b(32), b(36), "DODGE SAWS & SPIKES", size_for(c, 140 if not v else 104), y=ty, sfx="impact")
    for k, nm in enumerate(["world2", "world3", "world4", "world5", "world6", "world7", "world8", "world9"]):
        tl.put(S(nm, b(1), zoom=(1.08, 1.0), tin="cut" if k else "whip"))
    slam(c, b(36), b(40), "500 LEVELS", size_for(c, 200), y=ty, sfx="impact")
    slam(c, b(40), b(44), "10 WILD WORLDS", size_for(c, 170), y=ty, sfx="impact")
    tl.put(S("checkpoint", b(4), zoom=(1.1, 1.2), tin="zoom"))
    slam(c, b(44), b(48), "COLLECT EVERY STAR", size_for(c, 140 if not v else 106), y=ty, sfx="pop", fill=GOLD)
    tl.mark(48)
    # 22.5–28.1 ara: ağır çekim güzellik planları + kahramanlar
    tl.put(S("beauty1", b(4), speed=0.35, zoom=(1.0, 1.12), tin="zoom"))
    slam(c, b(48), b(52), "BEAUTIFUL WORLDS", size_for(c, 150 if not v else 110), y=ty, sfx=None)
    c.card(tl.t, tl.t + b(4), heroes_card(c.W, c.H, b(4))); c.sfx(tl.t, "whoosh"); c.flash(tl.t, 0.5, 0.12)
    tl.t += b(4)
    tl.put(S("beauty2", b(4), speed=0.35, zoom=(1.12, 1.0), tin="zoom"))
    slam(c, b(56), b(60), "MISSIONS • REWARDS • TROPHIES", size_for(c, 86 if not v else 64), y=ty, sfx=None)
    tl.mark(60)
    # 28.1–30 duruş: hazır mısın
    tl.put(S("slowmo_jump", b(4), speed=[(0, 0.4), (0.3, 0.15), (1, 0.15)], zoom=(1.3, 1.7), tin="zoom"))
    slam(c, b(60), b(64), "READY?", size_for(c, 230), y=ty, sfx=None)
    tl.mark(64)
    # 30 DROP 2: yoğun kurgu
    c.flash(b(64), 0.8, 0.25); c.shake(b(64), 24, 0.35); c.sfx(b(64), "impact")
    for nm, lab in [("rev_flip", "rev"), ("spikes_fast", "control"), ("shift", "shift"), ("slow_rule", "slow"), ("fast2", "fast"), ("ice3", "ice"),
                    ("ghost3", "ghost"), ("bouncy3", "bouncy")]:
        tl.put(S(nm, b(2), zoom=(1.3, 1.12), tin="glitch"), lab)
    tl.put(S("endless", b(4), speed=0.95, zoom=(1.0, 1.15), tin="zoom"))
    tl.put(S("endless2", b(4), zoom=(1.1, 1.2), tin="whip"))
    slam(c, b(80), b(84), "ENDLESS MODE", size_for(c, 190), y=ty, sfx="impact")
    slam(c, b(84), b(88), "HOW FAR CAN YOU GO?", size_for(c, 140 if not v else 104), y=ty, sfx="pop", fill=GOLD)
    for k, nm in enumerate(["burst1", "burst2", "burst3", "burst4", "burst5", "burst6", "burst7", "burst8"]):
        tl.put(S(nm, b(1), zoom=(1.25, 1.1), tin="glitch" if k % 2 else "punch", rgb=4))
    slam(c, b(88), b(92), "PLAY OFFLINE", size_for(c, 180), y=ty, sfx="impact")
    slam(c, b(92), b(96), "ANYTIME, ANYWHERE", size_for(c, 150 if not v else 112), y=ty, sfx="pop", fill=GOLD)
    tl.mark(96)
    for nm, lab in [("x1", None), ("x2", "fast"), ("x3", "shift"), ("x4", None)]:
        tl.put(S(nm, b(2), zoom=(1.3, 1.12), tin="glitch"), lab)
    slam(c, b(96), b(100), "NO TWO RUNS ALIKE", size_for(c, 150 if not v else 110), y=ty, sfx="impact")
    tl.put(S("win60", b(8), zoom=(1.05, 1.25) if not v else (1.0, 1.08), tin="zoom", freeze=(0.72,)))
    slam(c, b(106), b(112), "3 STARS!", size_for(c, 180), y=c.H * (0.70 if not v else 0.80), x=c.W * (0.68 if not v else 0.5), fill=GOLD, sfx="ding", angle=-6)
    tl.mark(112)
    # 52.5–54.4 duruş
    tl.put(S("slowmo2", b(4), speed=[(0, 0.5), (0.25, 0.15), (1, 0.15)], zoom=(1.3, 1.7), tin="zoom"))
    slam(c, b(112), b(116), "CAN YOU KEEP UP?", size_for(c, 160), y=ty, sfx=None)
    # 54.4 son patlama
    c.flash(b(116), 0.8, 0.2); c.shake(b(116), 20, 0.3); c.sfx(b(116), "impact")
    for k, nm in enumerate(["burst2", "burst5", "burst7", "burst1"]):
        tl.put(S(nm, b(1), zoom=(1.3, 1.1), tin="glitch", rgb=5))
    tl.mark(120)
    c.card(b(120), c.total, end_card(c.W, c.H, c.total - b(120))); c.flash(b(120), 0.9, 0.2); c.shake(b(120), 16, 0.3)
    return [(0, 4, "intro"), (4, 12, "drop"), (12, 15, "break"), (15, 16, "stop"), (16, 28, "drop"), (28, 29, "stop"), (29, 30, "drop"), (30, 32, "outro")]

def main():
    ap = argparse.ArgumentParser(); ap.add_argument("clips"); ap.add_argument("length", type=int); ap.add_argument("fmt"); ap.add_argument("out")
    ap.add_argument("--fps", type=int, default=30); ap.add_argument("--preview", type=int, default=0); ap.add_argument("--only", default=None)
    a = ap.parse_args()
    W, H = (1920, 1080) if a.fmt == "h" else (1080, 1920)
    c = Composer(W, H, a.fps, a.clips, float(a.length))
    sections = (build30 if a.length == 30 else build60)(c)
    wav = os.path.splitext(a.out)[0] + "_audio.wav"
    mix = M.make(sections, float(a.length), sorted(c.events)); M.write_wav(wav, mix)
    # yayın standardı ses seviyesi: -14 LUFS, en fazla -1 dBTP
    norm = os.path.splitext(a.out)[0] + "_audio_norm.wav"
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", wav, "-af", "loudnorm=I=-14:TP=-1.0:LRA=9", "-ar", "48000", norm], check=True)
    pdir = None
    if a.preview:
        pdir = os.path.splitext(a.out)[0] + "_preview"; os.makedirs(pdir, exist_ok=True)
    only = None
    if a.only:
        x, y = map(float, a.only.split(":")); only = range(int(x * a.fps), int(y * a.fps))
    c.render(a.out, norm, preview_every=a.preview or None, preview_dir=pdir, only=only)
    os.remove(wav); os.remove(norm)
    print("tamam", a.out)

if __name__ == "__main__":
    main()
