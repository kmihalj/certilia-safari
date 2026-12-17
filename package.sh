#!/bin/bash
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dist="${1:?Usage: ./package.sh OUTPUT_DIRECTORY}"
mkdir -p "$dist"
dist="$(cd "$dist" && pwd)"

temp="$(mktemp -d /private/tmp/certilia-package.XXXXXX)"
trap 'rm -rf -- "$temp"' EXIT
staging="$temp/image"
app="$("$src/build.sh" "$staging")"
version="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")"
name="Certilia-for-Safari-${version}-arm64.dmg"
ln -s /Applications "$staging/Applications"
hdiutil create -quiet -volname 'Certilia for Safari' -srcfolder "$staging" -format UDZO "$temp/$name"
hdiutil verify "$temp/$name" >&2
mv "$temp/$name" "$dist/$name"
(cd "$dist" && shasum -a 256 "$name" > "${name}.sha256")
printf '%s\n' "$dist/$name"
