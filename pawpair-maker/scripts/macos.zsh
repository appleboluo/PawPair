#!/bin/zsh
set -euo pipefail
if (( $# < 2 || $# > 3 )) || [[ $# == 3 && $3 != --pack ]]; then
  echo 'Usage: zsh macos.zsh <sheet> <new output directory> [--pack]' >&2
  exit 2
fi
src="${0:A:h}/../assets/macos"
sheet="${1:a}"
out="${2:a}"
[[ -f "$sheet" && ! -e "$out" ]] || { echo 'Choose an existing image and a new output folder.' >&2; exit 1; }
xcrun --find swiftc >/dev/null
target="$(uname -m)-apple-macosx13.0"
xcrun swiftc -target "$target" -typecheck "$src"/*.swift
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cat "$src/PetSheet.swift" "$src/Inspect.swift.txt" > "$work/check.swift"
mkdir -p "${out:h}"
mkdir "$out"
xcrun swift "$work/check.swift" "$sheet" "$out"
if [[ ${3:-} == --pack ]]; then
  app="$work/MyPet.app"
  mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
  xcrun swiftc -target "$target" -O "$src"/*.swift -o "$app/Contents/MacOS/MyPet"
  cp "$sheet" "$app/Contents/Resources/Pet.png"
  plist="$app/Contents/Info.plist"
  plutil -create xml1 "$plist"
  plutil -insert CFBundleExecutable -string MyPet "$plist"
  plutil -insert CFBundleIdentifier -string "local.pawpair.pet-$(uuidgen)" "$plist"
  plutil -insert CFBundleName -string MyPet "$plist"
  plutil -insert CFBundlePackageType -string APPL "$plist"
  plutil -insert CFBundleVersion -string 1 "$plist"
  plutil -insert CFBundleShortVersionString -string 1.0 "$plist"
  plutil -insert LSUIElement -bool true "$plist"
  codesign --force --sign - "$app"
  codesign --verify --strict "$app"
  mv -n "$app" "$out/"
fi
echo "$out"
