#!/bin/zsh
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="BudBar"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$SRC_DIR/Info.plist")"
DIST_DIR="$SRC_DIR/dist"
APP_DIR="$DIST_DIR/${APP_NAME}.app"
ZIP_NAME="${APP_NAME}-universal.zip"
ZIP_PATH="$DIST_DIR/$ZIP_NAME"

rm -rf "$DIST_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$SRC_DIR/Info.plist" "$APP_DIR/Contents/Info.plist"

# Copy localized InfoPlist.strings
if [ -d "$SRC_DIR/Resources" ]; then
    cp -R "$SRC_DIR/Resources/"* "$APP_DIR/Contents/Resources/"
fi

# Generate native macOS AppIcon.icns
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

TMP_ICONSET="$TMP_DIR/AppIcon.iconset"
swift "$SRC_DIR/generate_icon.swift" "$TMP_ICONSET"
iconutil -c icns "$TMP_ICONSET" -o "$APP_DIR/Contents/Resources/AppIcon.icns"

# Compile Universal Binary (Apple Silicon arm64 + Intel x86_64)
COMMON_FLAGS=(
    -O
    -framework Cocoa
    -framework CoreAudio
    -framework IOBluetooth
    -framework IOKit
    -framework ServiceManagement
)

echo "Compiling arm64..."
swiftc "${COMMON_FLAGS[@]}" \
    -target arm64-apple-macos13.0 \
    "$SRC_DIR/main.swift" \
    -o "$TMP_DIR/${APP_NAME}_arm64"

echo "Compiling x86_64..."
swiftc "${COMMON_FLAGS[@]}" \
    -target x86_64-apple-macos13.0 \
    "$SRC_DIR/main.swift" \
    -o "$TMP_DIR/${APP_NAME}_x86_64"

echo "Merging Universal Binary..."
lipo -create \
    "$TMP_DIR/${APP_NAME}_arm64" \
    "$TMP_DIR/${APP_NAME}_x86_64" \
    -output "$APP_DIR/Contents/MacOS/$APP_NAME"

# Ad-hoc sign bundle cleanly
codesign --force --deep --sign - "$APP_DIR"

# Create macOS-friendly release zip (fixed filename for releases/latest/download/ compatibility)
ditto -c -k --sequesterRsrc --keepParent "$APP_DIR" "$ZIP_PATH"

echo ""
echo "Release build complete (v${VERSION}):"
echo "  App:    $APP_DIR"
echo "  Zip:    $ZIP_PATH"
echo "  Arch:   $(lipo -archs "$APP_DIR/Contents/MacOS/$APP_NAME")"
echo "  SHA256: $(shasum -a 256 "$ZIP_PATH" | awk '{print $1}')"
