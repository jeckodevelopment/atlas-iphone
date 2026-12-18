#!/bin/bash
set -euo pipefail

# Local, interactive TestFlight archive preparation. No Apple credentials
# are stored or transmitted through GitHub.
ROOT="$(cd "$(dirname "\${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
if [[ -z "\${APPLE_DEVELOPMENT_TEAM:-}" ]]; then
  echo "Missing APPLE_DEVELOPMENT_TEAM: set the team ID of the Apple Developer account." >&2
  echo "Configure the team and automatic signing in Xcode before archiving." >&2
  exit 2
fi
command -v xcodegen >/dev/null || { echo "Install XcodeGen first: brew install xcodegen" >&2; exit 2; }
command -v xcodebuild >/dev/null || { echo "Xcode is required on macOS." >&2; exit 2; }
swift scripts/generate_app_icon.swift
xcodegen generate
mkdir -p build/archives

xcodebuild -project AtlasIPhone.xcodeproj -scheme AtlasIPhone \
  -configuration Release -destination "generic/platform=iOS" \
  -archivePath "build/archives/AtlasIPhone.xcarchive" \
  DEVELOPMENT_TEAM="$APPLE_DEVELOPMENT_TEAM" \
  CODE_SIGN_STYLE=Automatic \
  -allowProvisioningUpdates archive

echo "Archive prepared: build/archives/AtlasIPhone.xcarchive"
echo "Open Xcode -> Window -> Organizer; validate the archive, then upload it to"
echo "App Store Connect only after privacy policy, artwork and account are approved."
