"""Müzik + oyun sesleri + geçiş 'vuuş' sesleri → son ses; ffmpeg ile videoya ekler (-14 LUFS, -1 dBTP).
Kullanım: python3 mix.py <music.wav> <video_base> <out.mp4>"""
import json, sys, wave
import numpy as np
sys.path.insert(0, __import__('os').path.dirname(__file__))
from music import whoosh, SR
import subprocess
AUD = '/home/user/yorulmaz26/GezegenKacisi/RELEASE_PACKAGE/05_Trailers/Source_Files/audio'

def load(path):
    with wave.open(path) as w:
        d = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32) / 32768
        ch = w.getnchannels(); sr = w.getframerate()
    if ch == 2: d = d.reshape(-1, 2)
    else: d = np.stack([d, d], 1)
    if sr != SR:
        x = np.arange(0, len(d) * SR / sr) * sr / SR
        d = np.stack([np.interp(x, np.arange(len(d)), d[:, c]) for c in range(2)], 1).astype(np.float32)
    return d

music_p, base, out = sys.argv[1:4]
m = load(music_p)
ev = json.load(open(base + '.sfx.json'))
cache = {'whoosh': np.stack([whoosh(0.45)] * 2, 1)}
y = m.copy()
last = {}
for t, name, g in ev:
    if name in last and t - last[name] < 0.07: continue
    last[name] = t
    if name not in cache: cache[name] = load(f'{AUD}/{name}.wav')
    c = cache[name] * g
    i = int(max(0, t) * SR); j = min(len(y), i + len(c))
    if j > i: y[i:j] += c[:j - i]
y = np.tanh(y * 1.05) * 0.95
tmp = base + '.mix.wav'
with wave.open(tmp, 'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(y, -1, 1) * 32767).astype(np.int16).tobytes())
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', base + '.video.mp4', '-i', tmp, '-map', '0:v', '-map', '1:a',
                '-c:v', 'copy', '-af', 'treble=g=-1.5:f=9000,loudnorm=I=-14:TP=-1.0:LRA=9', '-ar', '48000', '-c:a', 'aac', '-b:a', '320k',
                '-shortest', '-movflags', '+faststart', out], check=True)
print('tamam', out)
