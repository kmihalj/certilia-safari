#!/bin/bash
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
if [[ $# -gt 0 ]]; then
    out="$1"
else
    out="$(mktemp -d /private/tmp/certilia-ctk.XXXXXX)"
    # CryptoTokenKit can resolve the bundle path through the build directory.
    chmod 0711 "$out"
fi
app="$out/Certilia for Safari.app"
plugin="$app/Contents/PlugIns/CertiliaCTK.appex"
pkgconfig="${PKG_CONFIG:-$(command -v pkg-config || true)}"
if [[ ! -x "$pkgconfig" ]] || ! "$pkgconfig" --exists p11-kit-1; then
    printf '%s\n' 'Install p11-kit and pkgconf: brew install p11-kit pkgconf' >&2
    exit 1
fi
include_dir="$("$pkgconfig" --variable=includedir p11-kit-1)/p11-kit-1"
sdk="$(xcrun --sdk macosx --show-sdk-path)"

mkdir -p "$plugin/Contents/MacOS" "$plugin/Contents/Resources" "$app/Contents/MacOS" "$app/Contents/Resources"
icon_build="$(mktemp -d /private/tmp/certilia-icon.XXXXXX)"
trap 'rm -rf -- "$icon_build"' EXIT
catalog="$icon_build/Assets.xcassets"
mkdir -p "$catalog"
iconutil -c iconset "$src/Resources/AppIcon.icns" -o "$icon_build/AppIcon.iconset"
mv "$icon_build/AppIcon.iconset" "$catalog/AppIcon.appiconset"
cp "$src/Resources/AppIcon.json" "$catalog/AppIcon.appiconset/Contents.json"
xcrun actool --platform macosx --minimum-deployment-target 26.0 --app-icon AppIcon \
    --output-partial-info-plist "$icon_build/icons.plist" \
    --compile "$app/Contents/Resources" "$catalog" >&2
for resources in "$app/Contents/Resources" "$plugin/Contents/Resources"; do
    cp -R "$src/Resources/en.lproj" "$src/Resources/hr.lproj" "$resources/"
done
cp "$src/Resources/AppIcon.icns" "$app/Contents/Resources/"
cp "$src/LICENSE" "$app/Contents/Resources/LICENSE.txt"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
    <key>CFBundleIdentifier</key><string>io.github.kmihalj.certilia-safari</string>
    <key>CFBundleExecutable</key><string>CertiliaCTKHost</string>
    <key>CFBundleName</key><string>Certilia for Safari</string>
    <key>CFBundleIconFile</key><string>AppIcon.icns</string>
    <key>CFBundleIconName</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.1.3</string>
    <key>CFBundleVersion</key><string>4</string>
    <key>LSMinimumSystemVersion</key><string>26.0</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST

cat > "$plugin/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
    <key>CFBundleIdentifier</key><string>io.github.kmihalj.certilia-safari.token</string>
    <key>CFBundleExecutable</key><string>CertiliaCTK</string>
    <key>CFBundleName</key><string>Certilia Gen2 CTK</string>
    <key>CFBundlePackageType</key><string>XPC!</string>
    <key>CFBundleShortVersionString</key><string>0.1.3</string>
    <key>CFBundleVersion</key><string>4</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>LSMinimumSystemVersion</key><string>26.0</string>
    <key>NSExtension</key><dict>
        <key>NSExtensionPointIdentifier</key><string>com.apple.ctk-tokens</string>
        <key>NSExtensionAttributes</key><dict>
            <key>com.apple.ctk.class-id</key><string>io.github.kmihalj.certilia-safari.token</string>
            <key>com.apple.ctk.driver-class</key><string>CertiliaTokenDriver</string>
        </dict>
    </dict>
</dict></plist>
PLIST

flags=(-arch arm64 -isysroot "$sdk" -mmacosx-version-min=26.0 -fobjc-arc
       -Wall -Wextra -Wno-unused-parameter -fvisibility=hidden -I "$include_dir"
       -framework Foundation -framework CryptoTokenKit -framework Security)
xcrun clang "${flags[@]}" -framework AppKit "$src/Host.m" "$src/AboutWindow.m" \
    "$src/CertiliaCard.m" -o "$app/Contents/MacOS/CertiliaCTKHost"
xcrun clang "${flags[@]}" -fapplication-extension -Wl,-e,_NSExtensionMain \
    "$src/Token.m" "$src/CertiliaCard.m" -o "$plugin/Contents/MacOS/CertiliaCTK"
codesign --force --sign - --entitlements "$src/Token.entitlements" "$plugin"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
printf '%s\n' "$app"
