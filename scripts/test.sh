#!/bin/bash
# Runs the unit tests. Extra arguments go to `swift test`.
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/sdk.sh
# With the Command Line Tools' older SDK, the compiler doesn't find the Testing macros by itself.
PLUGINS="$CLT/usr/lib/swift/host/plugins/testing"
FLAGS=()
if [ "$(xcode-select -p)" = "$CLT" ] && [ -d "$PLUGINS" ]; then
  FLAGS=(-Xswiftc -plugin-path -Xswiftc "$PLUGINS")
fi
swift test ${FLAGS[@]+"${FLAGS[@]}"} "$@"
