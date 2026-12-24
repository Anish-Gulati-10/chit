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
# Universal binary; without -target the app would only open on this Mac's macOS version or newer.
for arch in arm64 x86_64; do
  swiftc -O -target $arch-apple-macos15.0 Store.swift main.swift -o build/Chit-$arch
done
lipo -create build/Chit-arm64 build/Chit-x86_64 -output "$app/Contents/MacOS/Chit"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.stickytodo</string>
  <key>CFBundleName</key><string>Chit</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleExecutable</key><string>Chit</string>
  <key>CFBundleShortVersionString</key><string>1.0.1</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force -s - "$app"
echo "built $app"
