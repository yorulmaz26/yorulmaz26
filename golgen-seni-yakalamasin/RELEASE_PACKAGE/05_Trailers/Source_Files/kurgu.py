"""Kurgu listeleri: sahneler, yazılar, efektler. Tüm kesmeler 120 BPM ritme (0,5 sn) oturur."""
import os
M = "/tmp/claude-0/media"
YENI = M + "/raw58/klipler"
YEDEK = {"r01": "s13", "r02": "s13", "r03": "s03", "r04": "s04", "r05": "s05", "r06": "s06", "r07": "s01", "r08": "s12", "r09": "s02", "r10": "s11", "r11": "s10", "r12": "s09"}
def CLIPS(n, lang):
    for p in (f"{YENI}/v_{lang}_{n}.mp4", f"{M}/raw54/klipler/v_{lang}_{n}.mp4", f"{M}/raw53/klipler/v_{lang}_{n}.mp4"):
        if os.path.exists(p): return p
    return f"{M}/raw54/klipler/v_{lang}_{YEDEK[n]}.mp4"
SON = {"en": ("DON'T LET IT CATCH YOU", "PLAY FREE", "Contains ads and in-app purchases.", "Google Play and the Google Play logo are trademarks of Google LLC."),
       "tr": ("YAKALANMADAN KAÇ", "ÜCRETSİZ OYNA", "Reklam ve uygulama içi satın alma içerir.", "Google Play ve Google Play logosu, Google LLC'nin ticari markalarıdır.")}
Y = {"en": dict(a1="YOUR SHADOW", a2="IS HUNTING YOU", b1="IT COPIES", b2="EVERY MOVE", w=["DODGE", "WEAVE", "DASH", "SURVIVE", "FASTER", "DARKER", "WILDER", "DEADLIER"],
                n1="NEW WORLD", n2="EVERY 10 STAGES", k1="NOW...", k2="YOU HUNT THEM", h1="TURN THE TABLES", h2="EAT THEM ALL", two1="TWO SHADOWS", two2="ZERO MERCY", c1="ONE TOUCH", c2="AND IT'S OVER", ch1="12 NEON", ch2="HEROES", m1="100 MAPS", m2="500 LEVELS", x1="HOW LONG", x2="CAN YOU RUN?"),
     "tr": dict(a1="GÖLGEN", a2="PEŞİNDE", b1="HER HAMLENİ", b2="TEKRARLIYOR", w=["KAÇ", "SIYRIL", "ATIL", "DAYAN", "DAHA HIZLI", "DAHA KARANLIK", "DAHA ÇILGIN", "DAHA ZOR"],
                n1="YENİ DÜNYA", n2="HER 10 AŞAMADA", k1="ŞİMDİ...", k2="AVCI SENSİN", h1="ROLLER DEĞİŞTİ", h2="HEPSİNİ YE", two1="İKİ GÖLGE", two2="SIFIR MERHAMET", c1="TEK DOKUNUŞ", c2="VE OYUN BİTER", ch1="12 NEON", ch2="KARAKTER", m1="100 HARİTA", m2="500 BÖLÜM", x1="NE KADAR", x2="KAÇABİLİRSİN?")}
# gölge yeme anları (klip içi sn) — çekimden ölçülür
YE = {"r01": [1.70, 1.75, 2.10, 2.45, 2.55], "r02": [1.20, 1.45, 1.65, 2.30, 3.00]}
def slowmo(d): return d * .38
def plan(sec, lang):
    y = Y[lang]; S = []; Z = []; X = []
    def sh(t0, t1, klip, gir="whip", **k): S.append(dict(t0=t0, t1=t1, klip=[(k_, s_) for k_, s_ in klip], gir=gir, yan=(1 if len(S) % 2 == 0 else -1), **k)); X.append((t0, "gec", .8))
    def tx(t0, t1, *ln, **k):
        Z.append(dict(t0=t0, t1=t1, satir=[(a, b, c) for a, b, c in ln], **k))
        for a, *_ in ln: X.append((a, "vur", .62 if not k.get("buyuk") else .75))
    if sec == "30":
        D = dict(logo=2.5, hook=5.0, drop=11.0, kir=18.0, av=20.0, son=25.5); L = 30.0
        sh(5, 8, [("r07", .3)], "glitch"); tx(5.25, 7.9, (5.25, y["a1"], "b"), (6.5, y["a2"], "t"))
        sh(8, 11, [("r09", .4)]); tx(8.25, 10.9, (8.25, y["b1"], "b"), (9.5, y["b2"], "v"), yan=1)
        for i, (k, s) in enumerate([("r12", .3), ("r04", .4), ("r11", 1.0), ("r05", 2.6)]):
            sh(11 + i, 12 + i, [(k, s), ([("r08", 2.4), ("r05", .2), ("r12", 2), ("r04", 2.4)][i]), ([("r03", 2), ("r06", 2), ("r07", 3), ("r05", 1)][i])], ["zoom", "whip", "whipy", "whip"][i]); tx(11 + i, 11.92 + i, (11 + i, y["w"][i], "btvg"[i]), buyuk=1)
        sh(15, 16.5, [("r03", 1.35)], "zoom"); sh(16.5, 18, [("r06", .95)], "glitch"); tx(15.25, 17.9, (15.25, y["n1"], "b"), (16.5, y["n2"], "t"))
        sh(18, 20, [("r08", 3.0)], "glitch", hiz=slowmo, zoom=.25); tx(18.25, 19.95, (18.25, y["k1"], "b"), (19.0, y["k2"], "g"), orta=1)
        hunt = [(20, 22.75, "r02", .95), (22.75, 25.5, "r01", 1.32)]; sh(20, 22.75, [("r02", .95)], "zoom", hiz=.5); sh(22.75, 25.5, [("r01", 1.32)], "whip", hiz=.5); tx(20.5, 22.4, (20.5, y["h1"], "m")); tx(23.5, 25.2, (23.5, y["h2"], "g"), buyuk=1)
    else:
        D = dict(logo=3.0, hook=6.0, drop=18.0, kir=42.0, av=44.0, son=54.0); L = 60.0
        sh(6, 10, [("r07", .2)], "glitch"); tx(6.25, 9.5, (6.25, y["a1"], "b"), (7.5, y["a2"], "t"))
        sh(10, 14, [("r09", .3)]); tx(10.25, 13.5, (10.25, y["b1"], "b"), (11.5, y["b2"], "v"), yan=1)
        sh(14, 16, [("r12", .5)], "glitch"); sh(16, 18, [("r11", .4)]); tx(14.25, 17.5, (14.25, y["c1"], "b"), (15.5, y["c2"], "g"))
        seq = [("r12", 2.6), ("r04", .4), ("r10", .1), ("s08", .1), ("s05", .1), ("s07", .1), ("r11", 2.6), ("s03", .1)]; b = [("r08", 2.4), ("r05", 2), ("s06", .1), ("r03", 2), ("r10", 2), ("r06", 1), ("s04", .1), ("r05", 1)]; d = [("r03", 2), ("s06", .1), ("r07", 3), ("r12", 2), ("r06", 2), ("s04", .1), ("r09", 3), ("r04", 2.4)]
        for i in range(8): sh(18 + i, 19 + i, [seq[i], b[i], d[i]], ["zoom", "whip", "whipy", "whip", "glitch", "whip", "whipy", "whip"][i]); tx(18 + i, 18.92 + i, (18 + i, y["w"][i], "btvgbtvg"[i]), buyuk=1)
        sh(26, 30, [("r08", .8)], "zoom"); tx(26.25, 29.5, (26.25, y["two1"], "b"), (27.5, y["two2"], "v"))
        sh(30, 32, [("r03", 1.2)], "glitch"); sh(32, 34, [("r05", .7)], "zoom"); sh(34, 36, [("r06", .7)], "zoom"); tx(30.25, 35.5, (30.25, y["n1"], "b"), (32.0, y["n2"], "t"))
        sh(36, 37.8, [("s14", 0)]); tx(36.25, 37.7, (36.25, y["ch1"], "b"), (36.75, y["ch2"], "t"), yan=1)
        sh(37.8, 39.5, [("s15", .1)], "whipy"); tx(38.0, 40.9, (38.0, y["m1"], "b"), (39.5, y["m2"], "g")); sh(39.5, 42, [("r10", 1.4)], "zoom")
        sh(42, 44, [("r08", 2.9)], "glitch", hiz=slowmo, zoom=.25); tx(42.25, 43.95, (42.25, y["k1"], "b"), (43.0, y["k2"], "g"), orta=1)
        hunt = [(44, 47, "r02", .95), (47, 50, "r01", 1.3)]; sh(44, 47, [("r02", .95)], "zoom", hiz=.5); sh(47, 50, [("r01", 1.3)], "whip", hiz=.5); sh(50, 54, [("r04", 0)], "zoom"); tx(44.5, 46.5, (44.5, y["h1"], "m")); tx(47.75, 49.7, (47.75, y["h2"], "g"), buyuk=1); tx(50.5, 53.7, (50.5, y["x1"], "b"), (52.0, y["x2"], "t"))
    for a, b, k, s in hunt:
        for i, e in enumerate(YE[k]):
            if 0 <= (e - s) / .5 < b - a: X.append((a + (e - s) / .5, f"ye{min(i, 4)}", 1.0))
    lg = D["logo"]; pl = D["hook"] - lg
    X += [(lg * .40, "darbe", .8), (lg * .40 + .3, "isilti", .8), (lg, "yuk", 1.0), (lg + .02, "gec", 1.0), (lg + pl * .2, "gec", .8), (lg + pl * .56, "darbe", 1.0), (D["hook"], "yuk", 1.0), (D["hook"], "glitch", .9), (D["hook"], "darbe", .9),
          (D["drop"], "darbe", 1.1), (D["kir"], "darbe", .75), (D["kir"], "glitch", .8), (D["av"], "darbe", 1.2), (D["son"], "yuk", 1.0), (D["son"], "darbe", 1.1), (D["son"] + 1.0, "vur", .5), (D["son"] + 1.05, "isilti", 1.0)]
    return dict(sure=L, bolum=D, sahne=S, yazi=Z, sfx=sorted(X), wav=f"{M}/film/a/muzik_{sec}.wav")
if __name__ == "__main__":
    import json
    for s in ("30", "60"): p = plan(s, "en"); json.dump(dict(sure=p["sure"], bolum=p["bolum"], sfx=p["sfx"]), open(f"{M}/film/a/k{s}.json", "w"))
