#!/bin/bash
# Builds "Headroom.app" into ./build and (optionally) copies it to /Applications.
set -euo pipefail
cd "$(dirname "$0")/.."

# UNIVERSAL=1 builds for Apple Silicon and Intel (needs full Xcode, used by the release workflow).
if [[ "${UNIVERSAL:-}" == "1" ]]; then
  swift build -c release --arch arm64 --arch x86_64
  BIN=.build/apple/Products/Release/Headroom
else
  swift build -c release
  BIN=.build/release/Headroom
fi

APP="build/Headroom.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Headroom"
lipo -info "$APP/Contents/MacOS/Headroom" || true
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
