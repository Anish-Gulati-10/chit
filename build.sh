#!/bin/sh
# Runs the checks, then builds build/Chit.app.
set -e
cd "$(dirname "$0")"
mkdir -p build
rm -f build/test
swiftc Store.swift Test.swift -o build/test
./build/test

app="build/Chit.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp AppIcon.icns "$app/Contents/Resources/"
swiftc -O Store.swift main.swift -o "$app/Contents/MacOS/Chit"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.stickytodo</string>
  <key>CFBundleName</key><string>Chit</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleExecutable</key><string>Chit</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force -s - "$app"
echo "built $app"
