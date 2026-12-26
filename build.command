#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
bundle="$stage/猫狗同事.app"
app="$bundle/Contents"
mkdir -p "$app/MacOS" "$app/Resources" Build/AppIcon.iconset
swiftc Source/*.swift Checks/main.swift -o Build/verify
Build/verify
for n in 16 32 128 256 512; do
    sips -z $n $n Build/Icon.png --out "Build/AppIcon.iconset/icon_${n}x${n}.png" >/dev/null
    sips -z $((2*n)) $((2*n)) Build/Icon.png --out "Build/AppIcon.iconset/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil --convert icns -o "$app/Resources/AppIcon.icns" Build/AppIcon.iconset
swiftc -O -target arm64-apple-macosx13.0 Source/*.swift main.swift -o "$app/MacOS/PawPair"
cp Info.plist "$app/"
cp Assets/*.png "$app/Resources/"
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"
ditto -c -k --keepParent "$bundle" "Build/猫狗同事.zip"
echo "已生成 $PWD/Build/猫狗同事.zip"
