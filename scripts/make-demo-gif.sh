#!/bin/bash
# Builds docs/demo.gif from the website demo: one headless-Chrome screenshot per scene (?film=0…6),
# joined with ffmpeg cross-fades. Needs Google Chrome and ffmpeg. Run from the repository root.
set -euo pipefail
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
OUT="docs/demo.gif"
PORT=8766
HOLD=2.4   # seconds each scene stays on screen
FADE=0.45  # cross-fade between scenes
TMP="$(mktemp -d)"
trap 'kill "$SERVER" 2>/dev/null; rm -rf "$TMP"' EXIT

python3 -m http.server "$PORT" --bind 127.0.0.1 --directory site >/dev/null 2>&1 &
SERVER=$!
sleep 1

SCENES=7
for n in $(seq 0 $((SCENES - 1))); do
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --window-size=1000,625 --virtual-time-budget=4000 --lang=en-US \
    --screenshot="$TMP/f$n.png" "http://127.0.0.1:$PORT/?film=$n&lang=en" >/dev/null 2>&1
done

# Cross-fade chain: [0][1]xfade -> [v1]; [v1][2]xfade -> [v2]; …
inputs=() filter="" prev="0:v"
for n in $(seq 0 $((SCENES - 1))); do inputs+=(-loop 1 -t "$HOLD" -i "$TMP/f$n.png"); done
for n in $(seq 1 $((SCENES - 1))); do
  offset=$(python3 -c "print(round($n * ($HOLD - $FADE), 3))")
  filter+="[$prev][$n:v]xfade=transition=fade:duration=$FADE:offset=$offset[v$n];"
  prev="v$n"
done
filter+="[$prev]fps=12,scale=860:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=sierra2_4a"
ffmpeg -y -loglevel error "${inputs[@]}" -filter_complex "$filter" -loop 0 "$OUT"
echo "$OUT: $(du -h "$OUT" | cut -f1)"
