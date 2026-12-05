#!/usr/bin/env bash
# "Öne çıkanlar" tanıtım videosu (30 sn, 14 dünyadan gerçek oynanış + özellikler), TR/EN, mağaza/sosyal, dikey/yatay.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${1:-$ROOT/RELEASE_PACKAGE/05_Trailers/Highlight}"
RAW="$OUT/raw"; mkdir -p "$RAW"
MUSIC="$ROOT/android/assets/music/carnival.ogg"; SFX="$ROOT/android/assets/sfx"
cd "$ROOT"
for lang in tr en; do for variant in store social; do
  f="$RAW/${lang}_${variant}_silent.mp4"
  [ -s "$f" ] || xvfb-run -a -s "-screen 0 1100x1960x24" ./gradlew :desktop:trailer -q -Plang=$lang -Pvariant=$variant -Pcut=highlight \
      -Pcaptions="$ROOT/tools/trailer/captions_${lang}_highlight.json" -Ptrailer_out="$f" >/dev/null 2>&1
  ffmpeg -v error -y -i "$f" -stream_loop -1 -i "$MUSIC" -i "$SFX/level_complete.ogg" -i "$SFX/achievement.ogg" -i "$SFX/whoosh.ogg" \
    -filter_complex "[1:a]atrim=0:30,afade=t=in:d=0.3,afade=t=out:st=28.3:d=1.7,volume=0.85[m];[2:a]adelay=24100|24100,volume=0.9[a2];[3:a]adelay=27050|27050,volume=0.9[a3];[4:a]adelay=7000|7000,volume=0.5[a4];[m][a2][a3][a4]amix=inputs=4:normalize=0,atrim=0:30[a]" \
    -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k -ar 48000 -movflags +faststart -t 30 "$OUT/highlight_${lang}_${variant}_vertical.mp4"
done
  cp "$RAW/${lang}_store_silent.srt" "$OUT/highlight_${lang}.srt"
  ffmpeg -v error -y -i "$OUT/highlight_${lang}_store_vertical.mp4" -filter_complex \
    "[0:v]scale=1920:-2,crop=1920:1080,boxblur=28:2,eq=brightness=0.04:saturation=1.2[bg];[0:v]scale=-2:1080[fg];[bg][fg]overlay=(W-w)/2:0,format=yuv420p" \
    -map 0:a -c:v libx264 -preset medium -crf 19 -c:a copy -movflags +faststart "$OUT/highlight_${lang}_horizontal.mp4"
done
echo "tamam: $OUT"
