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

# The night-shift engine (sleepytoken, MIT, in engine/sleepytoken) ships as a helper binary.
ENGINE=engine/sleepytoken
if [[ -f "$ENGINE/Cargo.toml" ]] && command -v cargo >/dev/null; then
  mkdir -p "$APP/Contents/Helpers"
  if [[ "${UNIVERSAL:-}" == "1" ]]; then
    for t in aarch64-apple-darwin x86_64-apple-darwin; do
      cargo build --release --locked --manifest-path "$ENGINE/Cargo.toml" --target "$t"
    done
    lipo -create -output "$APP/Contents/Helpers/sleepytoken" \
      "$ENGINE/target/aarch64-apple-darwin/release/sleepytoken" \
      "$ENGINE/target/x86_64-apple-darwin/release/sleepytoken"
  else
    cargo build --release --locked --manifest-path "$ENGINE/Cargo.toml"
    cp "$ENGINE/target/release/sleepytoken" "$APP/Contents/Helpers/sleepytoken"
  fi
  lipo -info "$APP/Contents/Helpers/sleepytoken" || true
else
  echo "warning: engine not built (run 'git submodule update --init' and install Rust); the Night tab will look for sleepytoken on PATH" >&2
fi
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
