#!/usr/bin/env bash
# Rebuilds every picture on the website from the app itself: screenshots with
# demo data (light and dark), art, icon and share image. No simulator needed.
#
#   (cd website && npm ci) && tool/website_assets.sh
#
# The three recordings in website/src/assets/video/ are the only files made by
# hand: see website/README.md.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

SHOTS_DIR="$OUT" ART_DIR="$OUT" flutter test \
  test/screenshots/dark_shot_test.dart test/screenshots/light_shot_test.dart test/screenshots/brand_art_test.dart
node website/scripts/place-assets.mjs "$OUT"
