#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Stage the rendered store art into the fastlane upload trees.
#
#   ./store_assets/sync_fastlane.sh        # from the repo root
#
# Nothing here generates art. `screenshots/render.sh` and `branding/render.sh`
# do that; this only copies, renames for upload order, and refuses to stage a
# file whose pixel dimensions are not what the store expects.
#
# Two decisions are encoded in the copying, and both are easy to undo by
# accident:
#
#   1. **Only the 6.9" iOS set is staged.** App Store Connect derives every
#      smaller iPhone size from it. Staging `ios67` alongside makes deliver
#      collapse the two display types and silently upload a truncated set while
#      reporting success. `out/ios67/` is kept because it is cheap to render
#      and useful for eyeballing, but it is not an upload input.
#
#   2. **en-US leads with `05_us`.** One rendered set serves both locales and
#      four of the six frames are UK-framed, so the US listing was leading with
#      a UK statutory calculation (store-compliance M-4). Both stores order
#      screenshots by filename, so en-US is renumbered rather than re-rendered.
#      en-GB keeps the marketing order stage 2 chose.
# ---------------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")/.."

SHOTS_IOS=store_assets/screenshots/out/ios69
SHOTS_AND=store_assets/screenshots/out/android
BRANDING=store_assets/branding

# assert_size <file> <width> <height>
assert_size() {
  local f=$1 want_w=$2 want_h=$3
  [ -f "$f" ] || { echo "MISSING: $f" >&2; exit 1; }
  local got_w got_h
  got_w=$(sips -g pixelWidth "$f" | tail -1 | awk '{print $2}')
  got_h=$(sips -g pixelHeight "$f" | tail -1 | awk '{print $2}')
  if [ "$got_w" != "$want_w" ] || [ "$got_h" != "$want_h" ]; then
    echo "WRONG SIZE: $f is ${got_w}x${got_h}, expected ${want_w}x${want_h}" >&2
    exit 1
  fi
}

# The order each locale uploads in. First name wins the listing's lead slot.
GB_ORDER=(01_result 02_breakdown 03_comparison 04_checklist 05_us 06_pro)
US_ORDER=(05_us 01_result 02_breakdown 03_comparison 04_checklist 06_pro)

stage_shots() {           # stage_shots <src dir> <dest dir> <w> <h> <order...>
  local src=$1 dest=$2 w=$3 h=$4; shift 4
  rm -rf "$dest"; mkdir -p "$dest"
  local i=1
  for slug in "$@"; do
    assert_size "$src/$slug.png" "$w" "$h"
    # Renumber for this locale's order; the slug's own leading NN_ is stage 2's
    # marketing order and would otherwise double up (01_01_result.png).
    cp "$src/$slug.png" "$(printf '%s/%02d_%s.png' "$dest" "$i" "${slug#*_}")"
    i=$((i + 1))
  done
  echo "  staged $(( i - 1 )) shots -> $dest"
}

echo "iOS (6.9\" only, 1320x2868):"
stage_shots "$SHOTS_IOS" ios/fastlane/screenshots/en-GB 1320 2868 "${GB_ORDER[@]}"
stage_shots "$SHOTS_IOS" ios/fastlane/screenshots/en-US 1320 2868 "${US_ORDER[@]}"

echo "Play (phone, 1080x1920):"
for loc in en-GB en-US; do
  imgs="android/fastlane/metadata/android/$loc/images"
  mkdir -p "$imgs"
  assert_size "$BRANDING/play_icon_512.png" 512 512
  assert_size "$BRANDING/feature_graphic.png" 1024 500
  cp "$BRANDING/play_icon_512.png" "$imgs/icon.png"
  cp "$BRANDING/feature_graphic.png" "$imgs/featureGraphic.png"
done
stage_shots "$SHOTS_AND" \
  android/fastlane/metadata/android/en-GB/images/phoneScreenshots 1080 1920 "${GB_ORDER[@]}"
stage_shots "$SHOTS_AND" \
  android/fastlane/metadata/android/en-US/images/phoneScreenshots 1080 1920 "${US_ORDER[@]}"

echo "  staged icon.png (512x512) and featureGraphic.png (1024x500) for both locales"
echo "Done."
