#!/usr/bin/env bash
# Captures the website screenshots (light + dark) and one screenshot per tour
# step on a fixed iOS simulator, with a pinned status bar.
#
#   tool/capture_screenshots.sh                 # default device
#   DEVICE="iPhone 17 Pro" tool/capture_screenshots.sh
#
# Writes website/src/assets/screenshots/{light,dark}/*.png and
# docs/screenshots/tour/<tour>/*.png. Commit the results.
set -euo pipefail
cd "$(dirname "$0")/.."

DEVICE="${DEVICE:-iPhone 17 Pro}"
UDID="$(xcrun simctl list devices available -j | node -e '
  const name = process.argv[1];
  const all = Object.values(JSON.parse(require("fs").readFileSync(0, "utf8")).devices).flat();
  const d = all.find((x) => x.name === name);
  if (!d) { console.error(`No simulator named "${name}"`); process.exit(1); }
  console.log(d.udid);
' "$DEVICE")"

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override \
  --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 \
  --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
trap 'xcrun simctl status_bar "$UDID" clear' EXIT

flutter drive \
  --driver test_driver/integration_test.dart \
  --target integration_test/screenshots_test.dart \
  -d "$UDID"

echo "Screenshots written to website/src/assets/screenshots/ and docs/screenshots/tour/"
