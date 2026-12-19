#!/bin/bash
# Builds "SL Template Editor.app".
#
# Environment variables (all optional):
#   OUT_DIR       Folder for the .app bundle (default: the parent folder of this repository).
#   VERSION       Version that the application shows (default: 1.0).
#   BUILD_NUMBER  Build number (default: 1).
#   UNIVERSAL     1 = build one binary for Apple Silicon and Intel (default: 0, this Mac only).
#   SKIP_TESTS    1 = do not run the tests (default: 0).
set -euo pipefail
cd "$(dirname "$0")"

OUT_DIR="${OUT_DIR:-..}"
VERSION="${VERSION:-1.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
UNIVERSAL="${UNIVERSAL:-0}"
SKIP_TESTS="${SKIP_TESTS:-0}"

BUILD_ARGS=(-c release)
if [ "$UNIVERSAL" = "1" ]; then
    BUILD_ARGS+=(--arch arm64 --arch x86_64)
fi

if [ "$SKIP_TESTS" != "1" ]; then
    echo "▸ Running tests…"
    swift test 2>&1 | tail -n 5
fi

echo "▸ Building release binary…"
swift build "${BUILD_ARGS[@]}"
BIN_DIR="$(swift build "${BUILD_ARGS[@]}" --show-bin-path)"

mkdir -p "$OUT_DIR"
APP="$OUT_DIR/SL Template Editor.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/SLTemplateEditor" "$APP/Contents/MacOS/SLTemplateEditor"
# App icon: drawn in the app's display font (system, black, condensed), then packed into an .icns.
echo "▸ Drawing app icon…"
swift Tools/make_icon.swift Assets/AppIcon.iconset
iconutil -c icns Assets/AppIcon.iconset -o Assets/AppIcon.icns
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>SL Template Editor</string>
    <key>CFBundleDisplayName</key><string>SL Template Editor</string>
    <key>CFBundleIdentifier</key><string>local.sl-template-editor</string>
    <key>CFBundleExecutable</key><string>SLTemplateEditor</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${VERSION}</string>
    <key>CFBundleVersion</key><string>${BUILD_NUMBER}</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.music</string>
</dict>
</plist>
PLIST

codesign --force --sign - "$APP" >/dev/null
# Make Finder and the Dock pick up a changed icon.
touch "$APP"
echo "✓ Built: $(cd "$OUT_DIR" && pwd)/SL Template Editor.app"
