#!/bin/bash
set -euo pipefail

# Generates genuine screenshots from the compiled SwiftUI app on a macOS
# runner or developer Mac. No mockups or fabricated performances.
ROOT="$(cd "$(dirname "\${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
OUTPUT="\${1:-$ROOT/build/screenshots}"
mkdir -p "$OUTPUT"

swift scripts/generate_app_icon.swift
xcodegen generate
DERIVED="\${RUNNER_TEMP:-\${TMPDIR:-/tmp}}/atlas-iphone-screenshots-derived"
xcodebuild -project AtlasIPhone.xcodeproj -scheme AtlasIPhone \
  -configuration Debug -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$DERIVED" CODE_SIGNING_ALLOWED=NO build

APP="$DERIVED/Build/Products/Debug-iphonesimulator/AtlasIPhone.app"
test -d "$APP"
SIMULATOR="\${ATLAS_SIMULATOR_NAME:-iPhone 16}"
UDID="$(xcrun simctl list devices available --json | python3 -c '
import json,sys
data=json.load(sys.stdin)
matching=[d for group in data["devices"].values() for d in group
          if d.get("name")==sys.argv[1] and d.get("isAvailable",False)]
if not matching:
    raise SystemExit("Required iOS simulator not installed")
print(matching[-1]["udid"])
' "$SIMULATOR")"
echo "Using $SIMULATOR ($UDID)"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b
xcrun simctl status_bar "$UDID" override --time "9:41" --dataNetwork wifi \
    --wifiMode active --wifiBars 3 --batteryState charged --batteryLevel 100 || true
xcrun simctl install "$UDID" "$APP"
xcrun simctl ui "$UDID" appearance light
xcrun simctl launch "$UDID" plus.opera.atlasiphone

# Catalogue and image requests are real HTTP requests; on a failed network
# connection the screenshot truthfully shows the app's offline/error state.
sleep "\${ATLAS_CAPTURE_SETTLE_SECONDS:-40}"
xcrun simctl io "$UDID" screenshot "$OUTPUT/in-scena-light.png"
xcrun simctl ui "$UDID" appearance dark
sleep 3
xcrun simctl io "$UDID" screenshot "$OUTPUT/in-scena-dark.png"
echo "Simulator screenshots saved under $OUTPUT"
