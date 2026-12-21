#!/bin/bash
# Renders the README screenshots into docs/, offscreen and with sample devices.
set -euo pipefail
cd "$(dirname "$0")/.."
SCREENSHOT_DIR="$PWD/docs" scripts/test.sh --filter SettingsScreenshot
