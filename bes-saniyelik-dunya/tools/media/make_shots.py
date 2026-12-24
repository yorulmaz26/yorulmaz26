"""ad_shots.json üretir: her çekim için kayıt, başlangıç ve oyuncunun yerinden hesaplanan yakınlaştırma odağı."""
import json, sys
from locate import locate
D = sys.argv[1]
SH = {
 "rev_ceiling": ("lv145", 27.3), "fast_jump": ("lv046", 22.0), "ice_slide": ("lv175", 11.6), "ghost_plat": ("lv046", 7.0),
 "bouncy": ("lv085", 32.0), "small": ("lv175", 18.0), "saw_near": ("lv216", 21.5), "rev_flip": ("lv046", 11.0),
 "tap_jump": ("lv002", 2.0), "fast_run": ("lv175", 26.6), "rev_run2": ("lv342", 8.3),
 "world1": ("lv046", 3.0), "world2": ("lv085", 3.0), "world3": ("lv145", 2.5), "world4": ("lv175", 2.5), "world5": ("lv216", 3.5),
 "world6": ("lv252", 2.5), "world7": ("lv342", 3.5), "world8": ("lv379", 9.0), "world9": ("lv447", 2.0), "world10": ("lv465", 3.0),
 "endless": ("endless", 1.0), "spikes_fast": ("lv252", 6.5), "shift": ("lv252", 11.5), "slow_rule": ("lv085", 7.0), "ice2": ("lv145", 21.5),
 "slowmo_jump": ("lv252", 27.0), "burst1": ("lv447", 32.0), "burst2": ("lv379", 42.0), "burst3": ("lv216", 27.0), "burst4": ("lv342", 13.0),
 "burst5": ("lv447", 27.0), "burst6": ("lv252", 32.5), "burst7": ("lv379", 17.0), "burst8": ("lv465", 32.0),
 "win": ("lv175", 53.6), "x1": ("lv465", 28.0), "x2": ("lv085", 21.5), "x3": ("lv145", 16.5), "x4": ("lv465", 36.5), "calm_start": ("lv046", 0.0), "ghost2": ("lv216", 7.0), "bouncy2": ("lv342", 28.0), "small2": ("lv342", 18.0),
 "checkpoint": ("lv175", 12.0), "beauty1": ("lv145", 3.0), "beauty2": ("lv175", 2.5), "fast2": ("lv379", 17.5), "ice3": ("lv216", 31.5),
 "ghost3": ("lv447", 7.0), "bouncy3": ("lv447", 42.0), "slowmo2": ("lv447", 33.0),
}
old = {}
try: old = json.load(open("ad_shots.json"))
except Exception: pass
out = {}
for k, (clip, t) in SH.items():
    o = old.get(k, {})
    if o.get("manual"): out[k] = o; continue
    try:
        (px, py), sc = locate(f"{D}/{clip}.mp4", t + 0.5)
        fx, fy = min(0.6, px + 0.05), min(0.85, max(0.15, py))
        if sc < 0.45: fx, fy = 0.35, 0.6
    except Exception as e:
        fx, fy, sc = 0.35, 0.6, 0
    out[k] = {"clip": clip, "t": t, "focus": [round(fx, 3), round(fy, 3)], "score": round(float(sc), 2)}
    print(k, out[k])
json.dump(out, open("ad_shots.json", "w"), indent=1)
