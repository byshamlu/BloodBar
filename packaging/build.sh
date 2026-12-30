#!/bin/sh
# Builds build/BloodBar.app, signed for this Mac only.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"

blood build --release -o build/bloodbar
app=build/BloodBar.app
rm -rf "$app" build/AppIcon.iconset
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp build/bloodbar "$app/Contents/MacOS/bloodbar"
minos=$(vtool -show-build build/bloodbar | awk '/minos/ { print $2 }')
sed "s/MINOS/$minos/" packaging/Info.plist > "$app/Contents/Info.plist"
swift packaging/icon.swift build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$app/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$app"
echo "built $app"
