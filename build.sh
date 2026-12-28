#!/bin/bash
# ./build.sh       baut und installiert "StayFocused.app" nach /Applications
# ./build.sh dmg   baut build/StayFocused.dmg zum Weitergeben
set -euo pipefail
cd "$(dirname "$0")"
VERSION="2.4"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/StayFocused.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swift Icon.swift "$WORK/AppIcon.iconset"
iconutil -c icns "$WORK/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"

# Universal: Apple Silicon und Intel
for arch in arm64 x86_64; do
    swiftc -O -parse-as-library -target "$arch-apple-macos26.0" \
        Core.swift Overlay.swift Views.swift App.swift -o "$WORK/$arch"
done
lipo -create "$WORK/arm64" "$WORK/x86_64" -output "$APP/Contents/MacOS/StayFocused"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.stayfocused</string>
  <key>CFBundleName</key><string>StayFocused</string>
  <key>CFBundleExecutable</key><string>StayFocused</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleLocalizations</key><array><string>en</string><string>de</string><string>tr</string></array>
  <key>LSMinimumSystemVersion</key><string>26.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
# Ad-hoc-Signatur mit Hardened Runtime (keine Apple-Notarisierung)
codesign --force --options runtime --sign - "$APP"

if [ "${1:-}" = "dmg" ]; then
    mkdir -p build
    # dmgbuild schreibt Hintergrund und Symbolpositionen ins DMG (ohne Finder-Fernsteuerung)
    python3 -m venv "$WORK/venv"
    "$WORK/venv/bin/pip" install --quiet dmgbuild==2.0.0 ds_store==1.3.4 mac_alias==2.2.4
    rm -f build/StayFocused.dmg
    "$WORK/venv/bin/dmgbuild" -s dmg/settings.py -D app="$APP" StayFocused build/StayFocused.dmg
    echo "build/StayFocused.dmg ($VERSION)"
else
    rm -rf /Applications/StayFocused.app
    cp -R "$APP" /Applications/
    echo "Installed: /Applications/StayFocused.app"
fi
