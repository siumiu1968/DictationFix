#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app=build/DictationFix.app
res="$app/Contents/Resources"
icons=build/AppIcon.iconset
mkdir -p "$app/Contents/MacOS" "$res" "$icons"
cp Info.plist "$app/Contents/"
for size in 16 32 128 256 512; do
    sips -z "$size" "$size" art/Icon.png --out "$icons/icon_${size}x${size}.png" >/dev/null
    sips -z "$((size * 2))" "$((size * 2))" art/Icon.png --out "$icons/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$res/AppIcon.icns"
for lang in zh-Hant yue zh-Hans en; do
    mkdir -p "$res/$lang.lproj"
    case "$lang" in
        en) name=DictationFix ;;
        zh-Hans) name=听写急救 ;;
        *) name=聽寫急救 ;;
    esac
    printf '"CFBundleDisplayName" = "%s";\n"CFBundleName" = "%s";\n' "$name" "$name" > "$res/$lang.lproj/InfoPlist.strings"
done
swiftc -O -target arm64-apple-macos13.0 Sources/main.swift -o "$app/Contents/MacOS/DictationFix"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --verbose=2 "$app"
echo "Built $app"
