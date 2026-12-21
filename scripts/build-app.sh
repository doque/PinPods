#!/bin/bash
# Builds and signs "build/Toolbar AirPods.app". With --install, also copies it to /Applications.
# Signs ad hoc unless CODESIGN_IDENTITY names a certificate.
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/sdk.sh

swift build -c release --product ToolbarAirPods
BIN=$(swift build -c release --show-bin-path)

APP="build/Toolbar AirPods.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/ToolbarAirPods" "$APP/Contents/MacOS/"
cp App/Resources/Info.plist "$APP/Contents/"
cp App/Resources/AppIcon.icns "$APP/Contents/Resources/"
codesign --force --options runtime --sign "${CODESIGN_IDENTITY:--}" "$APP"
echo "Built $APP"

if [ "${1:-}" = "--install" ]; then
  INSTALLED="/Applications/Toolbar AirPods.app"
  # A running copy can't be replaced underneath itself.
  pkill -x ToolbarAirPods && sleep 0.5 || true
  rm -rf "$INSTALLED"
  cp -R "$APP" "$INSTALLED"
  echo "Installed $INSTALLED"
fi
