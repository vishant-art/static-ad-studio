#!/usr/bin/env bash
# Render a static ad from an HTML file to PNG with headless Chrome.
# Usage: render.sh <ad.html> <out.png> [width] [height] [scale]
#   width x height is the CSS size of the ad (default 1080 x 1350, a 4:5 feed ad).
#   scale 1 gives the upload file; scale 2 gives a master for zoomed checks.
# Set CHROME to the browser binary if it is not in the usual place.
set -euo pipefail
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" || $# -lt 2 ]]; then
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0
fi
HTML="$1"; OUT="$2"; W="${3:-1080}"; H="${4:-1350}"; SCALE="${5:-1}"
if [[ -z "${CHROME:-}" ]]; then
  for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
           "$(command -v google-chrome || true)" "$(command -v chromium || true)" "$(command -v chromium-browser || true)"; do
    [[ -n "$c" && -x "$c" ]] && CHROME="$c" && break
  done
fi
[[ -n "${CHROME:-}" ]] || { echo "Chrome not found; set CHROME=/path/to/chrome"; exit 1; }
[[ -f "$HTML" ]] || { echo "No such file: $HTML"; exit 1; }
ABS="$(cd "$(dirname "$HTML")" && pwd)/$(basename "$HTML")"
LOG="$(mktemp)"; rm -f "$OUT"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 \
  --force-device-scale-factor="$SCALE" --window-size="${W},${H}" \
  --virtual-time-budget=3000 --screenshot="$OUT" "file://$ABS" >"$LOG" 2>&1 || true
if [[ ! -s "$OUT" ]]; then
  echo "Chrome did not write $OUT. Its output:"; tail -20 "$LOG"; rm -f "$LOG"; exit 1
fi
rm -f "$LOG"
echo "saved $OUT (${W}x${H} at ${SCALE}x)"
