#!/bin/sh
# Packs build/Chit.app into build/Chit-<version>.dmg with the drag-to-Applications window. Run build.sh first.
set -e
cd "$(dirname "$0")"
version=$(defaults read "$PWD/build/Chit.app/Contents/Info" CFBundleShortVersionString)
swift dmgbg.swift
stage=build/dmg
rm -rf "$stage" build/rw.dmg "build/Chit-$version.dmg"
mkdir -p "$stage/.background"
tiffutil -cathidpicheck build/dmg-1x.png build/dmg-2x.png -out "$stage/.background/bg.tiff" >/dev/null
cp -R build/Chit.app "$stage/"
ln -s /Applications "$stage/Applications"
hdiutil create -quiet -volname Chit -srcfolder "$stage" -fs HFS+ -format UDRW build/rw.dmg
hdiutil attach -quiet -noautoopen build/rw.dmg
# Finder stores the window layout inside the image. macOS asks once to let the terminal control Finder.
osascript <<'APPLESCRIPT'
tell application "Finder"
  tell disk "Chit"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set bounds of container window to {300, 200, 900, 628}
    set opts to icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 112
    set text size of opts to 13
    set background picture of opts to file ".background:bg.tiff"
    set position of item "Chit.app" of container window to {160, 195}
    set position of item "Applications" of container window to {440, 195}
    update without registering applications
    delay 2
    close
  end tell
end tell
APPLESCRIPT
sync
hdiutil detach -quiet /Volumes/Chit
hdiutil convert -quiet build/rw.dmg -format UDZO -o "build/Chit-$version.dmg"
rm -rf "$stage" build/rw.dmg
echo "built build/Chit-$version.dmg"
