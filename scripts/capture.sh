#!/bin/bash
# 필요하면 빌드하고(.app 번들이어야 Continuity Camera가 동작) 실행한다. 인자는 그대로 넘긴다.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
APP="$DIR/../.build/cc-camera.app"
BIN="$APP/Contents/MacOS/cc-camera"
if [ ! -x "$BIN" ] || [ "$DIR/capture.swift" -nt "$BIN" ]; then
  xcode-select -p >/dev/null 2>&1 || { echo "Xcode Command Line Tools가 없습니다. xcode-select --install 을 먼저 실행하세요." >&2; exit 1; }
  mkdir -p "$APP/Contents/MacOS"
  swiftc -O "$DIR/capture.swift" -o "$BIN" >&2
  cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.cc-camera-for-mac</string>
<key>CFBundleExecutable</key><string>cc-camera</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
fi
exec "$BIN" "$@"
