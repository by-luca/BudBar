#!/bin/zsh
set -euo pipefail

REPO="by-luca/BudBar"
APP_NAME="BudBar"
ZIP_URL="https://github.com/${REPO}/releases/latest/download/${APP_NAME}-universal.zip"

if [ -w "/Applications" ]; then
    INSTALL_DIR="/Applications"
else
    INSTALL_DIR="$HOME/Applications"
    mkdir -p "$INSTALL_DIR"
fi

APP_PATH="${INSTALL_DIR}/${APP_NAME}.app"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading latest ${APP_NAME}..."
curl -fsSL "$ZIP_URL" -o "${TMP_DIR}/${APP_NAME}.zip"

echo "Extracting..."
ditto -xk "${TMP_DIR}/${APP_NAME}.zip" "$TMP_DIR"

echo "Installing to ${APP_PATH}..."
pkill -x "$APP_NAME" 2>/dev/null || true
rm -rf "$APP_PATH"
mv "${TMP_DIR}/${APP_NAME}.app" "$APP_PATH"
xattr -cr "$APP_PATH" 2>/dev/null || true

open "$APP_PATH"
echo "Done! ${APP_NAME} is now running from ${APP_PATH}."
