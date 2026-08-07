#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Rasterise the SVG masters in this folder to the PNGs the Flutter tooling and
# the stores consume. Uses headless Google Chrome, which is the only SVG
# rasteriser this machine is guaranteed to have.
#
#   python3 make_branding.py   # constants -> SVG
#   ./render.sh                # SVG -> PNG
#
# Then, from the project root:
#   dart run flutter_launcher_icons
# ---------------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")"

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -x "$CHROME" ] || { echo "Google Chrome not found at $CHROME"; exit 1; }

shot() {  # shot <svg> <png> <width> <height> <bg>
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --force-device-scale-factor=1 --window-size="$3,$4" \
    --default-background-color="$5" \
    --screenshot="$2" "file://$PWD/$1" >/dev/null 2>&1
  echo "rendered $2 (${3}x${4})"
}

TRANSPARENT=00000000

shot icon_master.svg     icon_master.png     1024 1024 "$TRANSPARENT"
shot icon_foreground.svg icon_foreground.png 1024 1024 "$TRANSPARENT"
shot splash_logo.svg     splash_logo.png      768  768 "$TRANSPARENT"
shot feature_graphic.svg feature_graphic.png 1024  500 "$TRANSPARENT"

# Downscales come from the 1024 master via sips: headless Chrome honours an
# SVG's intrinsic size and would crop to the window rather than scale it.
for size in 512 256 48; do
  cp icon_master.png "icon_preview_${size}.png"
  sips -z "$size" "$size" "icon_preview_${size}.png" >/dev/null
  echo "rendered icon_preview_${size}.png (${size}x${size})"
done

# Play wants a 512 square listing icon; it is the same master.
mv icon_preview_512.png play_icon_512.png
echo "rendered play_icon_512.png (512x512)"

# The launch-screen logo is an iOS 3x asset at 96 pt, plus its 2x and 1x.
for pair in "288 3x" "192 2x" "96 1x"; do
  set -- $pair
  suffix=""
  [ "$2" != "1x" ] && suffix="@$2"
  cp splash_logo.png "launch_image${suffix}.png"
  sips -z "$1" "$1" "launch_image${suffix}.png" >/dev/null
  echo "rendered launch_image${suffix}.png (${1}x${1})"
done

echo "Done."
