#!/bin/sh
# Builds build/BloodBar.app, signed for this Mac only.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"

version=$(sed -n 's/^[[:space:]]*version:[[:space:]]*"\([^"]*\)".*/\1/p' package.blood | head -1)
toolchain=$(sed -n 's/^[[:space:]]*toolchain:[[:space:]]*"\([^"]*\)".*/\1/p' package.blood | head -1)
if [ -z "$version" ] || [ -z "$toolchain" ]; then
    echo "package.blood needs a version and a toolchain" >&2
    exit 1
fi
build=$(git rev-list --count HEAD 2>/dev/null || echo 1)

name=BloodBar
binary=build/bloodbar
entry=bloodbar.main
identifier=com.bloodbar.app
if [ "${1:-}" = "--wide" ]; then
    name=BloodBarWide
    binary=build/bloodbar-wide
    entry=bloodbar.wide.main
    identifier=com.bloodbar.wide
elif [ "${1:-}" = "--glass" ]; then
    name=BloodBarGlass
    binary=build/bloodbar-glass
    entry=bloodbar.frost.main
    identifier=com.bloodbar.glass
elif [ "${1:-}" = "--pulse" ]; then
    name=BloodBarPulse
    binary=build/bloodbar-pulse
    entry=bloodbar.pulse.main
    identifier=com.bloodbar.pulse
fi
mkdir -p build
blood build --release "$entry" -o "$binary"
app="build/$name.app"
icons="build/$name.iconset"
rm -rf "$app" "$icons"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$binary" "$app/Contents/MacOS/bloodbar"
minos=$(vtool -show-build "$binary" | awk '/minos/ { print $2 }')
sed "s/MINOS/$minos/;s/com[.]bloodbar[.]app/$identifier/;s/>BloodBar</>$name</;s/>VERSION</>$version</;s/>BUILD</>$build</" packaging/Info.plist > "$app/Contents/Info.plist"
swift packaging/icon.swift "$icons"
iconutil -c icns "$icons" -o "$app/Contents/Resources/AppIcon.icns"
# Parts of Blood end up in the app, and its license asks for its notices to travel with them.
licenses="$app/Contents/Resources/Licenses"
blood_dir="$HOME/.blood/toolchains/v$toolchain"
mkdir "$licenses"
cp LICENSE "$licenses/BloodBar.txt"
cp "$blood_dir/LICENSE" "$licenses/Blood.txt"
cp "$blood_dir/THIRD-PARTY-NOTICES.md" "$blood_dir/UNICODE-LICENSE.txt" "$licenses/"
codesign --force --sign - "$app"
echo "built $app"
