#!/usr/bin/env bash
# Reklam videoları (EN/TR, 30 ve 60 sn) — kullanım: make_ad.sh [çıktı_klasörü] [en|tr]: gerçek oynanış + vuruşa oturan yazılar + yakınlaşma/sarsıntı + özel müzik.
# Çıktılar: 9:16 (1080x1920), 1:1 (1080x1080), 16:9 (1920x1080) — her biri 30 ve 60 sn.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LANG_="${2:-en}"
OUT="${1:-$ROOT/RELEASE_PACKAGE/05_Trailers/Ad_${LANG_^^}}"
CAP="$ROOT/tools/trailer/captions_${LANG_}_ad.json"; [ -f "$CAP" ] || CAP="$ROOT/tools/trailer/captions_${LANG_}_highlight.json"
NAME=$([ "$LANG_" = tr ] && echo "yanlisrenk_reklam" || echo "miscolor_ad")
RAW="$OUT/raw"; mkdir -p "$RAW"
cd "$ROOT"
for len in 30 60; do
  f="$RAW/ad${len}_silent.mp4"
  [ -s "$f" ] || xvfb-run -a -s "-screen 0 1100x1960x24" ./gradlew :desktop:trailer -q -Plang=$LANG_ -Pvariant=store -Pcut=ad$len \
      -Pcaptions="$CAP" -Ptrailer_out="$f" >/dev/null 2>&1
  [ -s "$RAW/music$len.wav" ] || python3 "$ROOT/tools/audio/gen_trailer_music.py" $len "$RAW/music$len.wav" >/dev/null
  # vurgu karelerinden yakınlaşma + sarsıntı ifadesi
  EXPR=$(python3 - "$RAW/ad${len}_silent_hits.txt" <<'PY'
import sys
hits=sorted(set(int(x) for x in open(sys.argv[1]).read().split(',') if x.strip()))
z='1'; x='0'
for h in hits:
    z=f"if(gte(in,{h}),1+0.085*exp(-(in-{h})/4),{z})"
    x=f"if(gte(in,{h}),9*sin((in-{h})*2.6)*exp(-(in-{h})/3),{x})"
print(z+'|'+x)
PY
)
  Z="${EXPR%%|*}"; X="${EXPR##*|}"
  ffmpeg -v error -y -i "$f" -i "$RAW/music$len.wav" -filter_complex \
    "[0:v]scale=1188:2112,zoompan=z='$Z':x='iw/2-(iw/zoom/2)+($X)':y='ih/2-(ih/zoom/2)':d=1:s=1080x1920:fps=30,eq=contrast=1.06:saturation=1.12,vignette=PI/7,format=yuv420p[v]" \
    -map "[v]" -map 1:a -c:v libx264 -preset slow -crf 17 -profile:v high -c:a aac -b:a 256k -ar 48000 -movflags +faststart -t $len \
    "$OUT/${NAME}_${len}s_9x16.mp4"
  # 1:1 ve 16:9: ortada dikey video, yanlarda bulanık genişletilmiş arka plan
  for spec in "1080:1080:1x1" "1920:1080:16x9"; do
    W=${spec%%:*}; R=${spec#*:}; H=${R%%:*}; N=${spec##*:}
    ffmpeg -v error -y -i "$OUT/${NAME}_${len}s_9x16.mp4" -filter_complex \
      "[0:v]scale=${W}:-2,crop=${W}:${H},boxblur=30:2,eq=brightness=0.03:saturation=1.25[bg];[0:v]scale=-2:${H}[fg];[bg][fg]overlay=(W-w)/2:0,format=yuv420p" \
      -map 0:a -c:v libx264 -preset slow -crf 18 -c:a copy -movflags +faststart "$OUT/${NAME}_${len}s_${N}.mp4"
  done
done
echo "tamam: $OUT"
