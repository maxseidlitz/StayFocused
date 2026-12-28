#!/bin/bash
# Baut und installiert "StayFocused.app" nach /Applications
set -e
cd "$(dirname "$0")"
APP="/Applications/StayFocused.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
ICONS="$(mktemp -d)/AppIcon.iconset"
swift Icon.swift "$ICONS"
iconutil -c icns "$ICONS" -o "$APP/Contents/Resources/AppIcon.icns"
swiftc -O -parse-as-library Core.swift Overlay.swift Views.swift App.swift -o "$APP/Contents/MacOS/StayFocused"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.stayfocused</string>
  <key>CFBundleName</key><string>StayFocused</string>
  <key>CFBundleExecutable</key><string>StayFocused</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>2.0</string>
  <key>LSMinimumSystemVersion</key><string>26.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$APP"
echo "Installiert: $APP"
