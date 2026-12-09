#!/bin/bash
# Builds "Headroom.app" into ./build and (optionally) copies it to /Applications.
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release

APP="build/Headroom.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/Headroom "$APP/Contents/MacOS/Headroom"
cp Resources/Info.plist "$APP/Contents/Info.plist"
iconutil -c icns Resources/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --deep --sign - "$APP"

echo "Built: $APP"
if [[ "${1:-}" == "--zip" ]]; then
  (cd build && ditto -c -k --keepParent Headroom.app Headroom.zip)
  echo "Zipped: build/Headroom.zip"
fi
if [[ "${1:-}" == "--install" ]]; then
  pkill -x Headroom 2>/dev/null || true
  rm -rf "/Applications/Headroom.app"
  cp -R "$APP" /Applications/
  open "/Applications/Headroom.app"
  echo "Installed to /Applications"
fi
