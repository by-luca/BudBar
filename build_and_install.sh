#!/bin/zsh
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="BudBar"
APP_DIR="$HOME/Applications/${APP_NAME}.app"

# Stop existing instance if running
pkill -x "$APP_NAME" 2>/dev/null || true

# Build app bundle directories
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$SRC_DIR/Info.plist" "$APP_DIR/Contents/Info.plist"

# Copy localized InfoPlist.strings
if [ -d "$SRC_DIR/Resources" ]; then
    cp -R "$SRC_DIR/Resources/"* "$APP_DIR/Contents/Resources/"
fi

# Generate native macOS AppIcon.icns
TMP_ICONSET="$(mktemp -d)/AppIcon.iconset"
swift "$SRC_DIR/generate_icon.swift" "$TMP_ICONSET"
iconutil -c icns "$TMP_ICONSET" -o "$APP_DIR/Contents/Resources/AppIcon.icns"
rm -rf "$(dirname "$TMP_ICONSET")"

# Compile native binary for current architecture
swiftc -O \
    -framework Cocoa \
    -framework CoreAudio \
    -framework IOBluetooth \
    -framework IOKit \
    -framework ServiceManagement \
    "$SRC_DIR/main.swift" \
    -o "$APP_DIR/Contents/MacOS/$APP_NAME"

# Ad-hoc sign so macOS Gatekeeper / Login Items run cleanly
codesign --force --deep --sign - "$APP_DIR"

# Touch app bundle so Finder refreshes the icon immediately
touch "$APP_DIR"

# Launch app via LaunchServices (required for SMAppService Launch at Login)
open "$APP_DIR"

echo "Installed and launched: $APP_DIR"
