#!/usr/bin/env python3
"""30 sn tanıtım vitrini: 18 gerçek oyun sahnesi, akan yazılar, logo kapanışı.
Kullanım: build_showcase.py --lang tr|en --clips <klasör> --out <mp4> [--horizontal]
"""
import argparse, json, os, subprocess, sys, tempfile, urllib.parse
HERE = os.path.dirname(os.path.abspath(__file__))
F = 0.1
# (sahne, süre)
PLAN = [("s01", 2.6), ("s02", 3.6), ("s03", 1.05), ("s04", 1.05), ("s05", 1.05), ("s06", 1.05), ("s07", 1.05), ("s08", 1.05),
        ("s09", 1.1), ("s10", 1.1), ("s11", 1.1), ("s12", 1.7), ("s13", 2.6), ("s14", 1.5), ("s15", 1.5), ("s16", 1.5),
        ("s17", 3.9), ("s18", 3.4)]
# yazı: (ilk sahne indeksi, son sahne indeksi, anahtar)
CAPS = [(0, 0, "A"), (1, 1, "B"), (2, 4, "C"), (5, 7, "D"), (8, 10, "E"), (11, 11, "E2"), (12, 12, "F"),
        (13, 13, "G"), (14, 14, "H"), (15, 15, "I"), (16, 16, "J")]
TEXT = {
 "tr": {"A": "Gölgen peşinde!", "B": "Gölgen her hamleni tekrarlar", "C": "Rüzgâr · Buz · Lazer kapılar",
        "D": "Dar geçit · Siber ağ · Kum", "E": "Gece · Fırtına · Kâbus · Efsane", "E2": "İki gölge birden!",
        "F": "Sonsuz Mod: rekorunu kır", "G": "12 neon karakter", "H": "100 harita · 500 bölüm", "I": "Günlük ödüller ve görevler",
        "J": "Taçları ve ödülleri topla", "end": "Gölgen seni yakalamasın!"},
 "en": {"A": "Your shadow is right behind you!", "B": "Your shadow copies every move", "C": "Wind · Ice · Laser gates",
        "D": "Narrow paths · Cyber net · Sand", "E": "Night · Storm · Nightmare · Legend", "E2": "Two shadows at once!",
        "F": "Endless Mode: beat your record", "G": "12 neon characters", "H": "100 maps · 500 levels", "I": "Daily rewards & missions",
        "J": "Earn crowns and rewards", "end": "Don't let your shadow catch you!"},
}

def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stderr[-3000:]); sys.exit(1)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lang", required=True); ap.add_argument("--clips", required=True); ap.add_argument("--out", required=True)
    ap.add_argument("--horizontal", action="store_true")
    ap.add_argument("--music", default="/tmp/claude-0/media/audio/muzik.wav")
    ap.add_argument("--sfx", default="/tmp/claude-0/media/audio")
    a = ap.parse_args()
    T = TEXT[a.lang]
    tmp = tempfile.mkdtemp(prefix="vitrin_")
    # başlangıç zamanları
    starts, t = [], 0.0
    for i, (_, d) in enumerate(PLAN):
        starts.append(t); t += d - F
    total = t + F
    # yazı katmanları (dikey kadraja göre)
    jobs, ov = [], {}
    for k in set(c[2] for c in CAPS):
        p = f"{tmp}/c_{k}.png"; ov[k] = p
        jobs.append({"html": f"{HERE}/overlay.html?" + urllib.parse.urlencode({"t": T[k], "mode": "caption", "hz": 0}), "out": p, "w": 1080, "h": 1920, "transparent": True})
    ov["end"] = f"{tmp}/end.png"
    jobs.append({"html": f"{HERE}/overlay.html?" + urllib.parse.urlencode({"t": T["end"], "mode": "end", "lang": a.lang, "hz": 0}), "out": ov["end"], "w": 1080, "h": 1920, "transparent": True})
    json.dump(jobs, open(f"{tmp}/j.json", "w")); run(["node", f"{HERE}/render.js", f"{tmp}/j.json"])
    inputs, flt = [], []
    for i, (n, d) in enumerate(PLAN):
        inputs += ["-t", str(d), "-i", os.path.join(a.clips, f"v_{a.lang}_{n}.mp4")]
        extra = ",boxblur=18:2,eq=brightness=-0.18" if n == "s18" else ""
        flt.append(f"[{i}:v]fps=60,scale=1080:1920,setsar=1,setpts=PTS-STARTPTS{extra},trim=duration={d},setpts=PTS-STARTPTS,settb=1/60[v{i}]")
    cur = "v0"
    for i in range(1, len(PLAN)):
        flt.append(f"[{cur}][v{i}]xfade=transition=fade:duration={F}:offset={starts[i]:.3f}[x{i}]"); cur = f"x{i}"
    idx = len(PLAN)
    caps = [(starts[s], starts[e] + PLAN[e][1] - F, k) for s, e, k in CAPS] + [(starts[-1], 30.0, "end")]
    for j, (s, e, k) in enumerate(caps):
        dur = e - s
        inputs += ["-loop", "1", "-t", f"{dur:.3f}", "-i", ov[k]]
        flt.append(f"[{idx}:v]format=rgba,fade=t=in:st=0.05:d=0.2:alpha=1,fade=t=out:st={max(0.3, dur - 0.25):.3f}:d=0.2:alpha=1,setpts=PTS+{s:.3f}/TB[o{j}]")
        flt.append(f"[{cur}][o{j}]overlay=0:0:eof_action=pass:format=auto[y{j}]"); cur = f"y{j}"; idx += 1
    flt.append(f"[{cur}]trim=duration=30,setpts=PTS-STARTPTS,format=yuv420p[vv]")
    vout = "vv"
    if a.horizontal:
        flt.append("[vv]split[ha][hb]")
        flt.append("[ha]scale=1920:-2,crop=1920:1080:0:(ih-1080)/2,boxblur=20:2,eq=brightness=-0.05:saturation=1.35[hbg]")
        flt.append("[hb]scale=-2:1080[hfg]")
        deco = f"{tmp}/deco.png"
        json.dump([{"html": f"{HERE}/overlay.html?" + urllib.parse.urlencode({"mode": "deco", "lang": a.lang, "hz": 1}), "out": deco, "w": 1920, "h": 1080, "transparent": True}], open(f"{tmp}/j2.json", "w"))
        run(["node", f"{HERE}/render.js", f"{tmp}/j2.json"])
        inputs += ["-loop", "1", "-t", "30", "-i", deco]
        flt.append(f"[hbg][{idx}:v]overlay=0:0[hbd]"); idx += 1
        flt.append("[hbd][hfg]overlay=(W-w)/2:0,format=yuv420p[vh]"); vout = "vh"
    inputs += ["-stream_loop", "1", "-i", a.music, "-i", os.path.join(a.sfx, "sfx_success.wav")]
    mi, si = idx, idx + 1
    win = int((starts[16] + 2.2) * 1000)
    flt.append(f"[{mi}:a]atrim=0:30,afade=t=in:st=0:d=0.5,afade=t=out:st=28.3:d=1.7,volume=0.9[mus]")
    flt.append(f"[{si}:a]adelay={win}|{win},volume=0.8[win]")
    flt.append("[mus][win]amix=inputs=2:duration=first:normalize=0,aresample=48000[aout]")
    run(["ffmpeg", "-y", "-loglevel", "error"] + inputs + ["-filter_complex", ";".join(flt), "-map", f"[{vout}]", "-map", "[aout]",
         "-t", "30", "-r", "60", "-c:v", "libx264", "-profile:v", "high", "-preset", "slow", "-crf", "19", "-pix_fmt", "yuv420p",
         "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-movflags", "+faststart", a.out])
    # altyazı
    def ts(x): return "%02d:%02d:%02d,%03d" % (0, int(x) // 60, int(x) % 60, int(round((x - int(x)) * 1000)))
    srt = []
    for j, (s, e, k) in enumerate(caps, 1): srt += [str(j), f"{ts(s + 0.05)} --> {ts(min(e, 30.0) - 0.05)}", T[k], ""]
    open(os.path.splitext(a.out)[0] + ".srt", "w").write("\n".join(srt))
    print(f"ok {a.out} (kurgu {total:.2f} sn)")

if __name__ == "__main__":
    main()
