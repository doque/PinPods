# Sourced by the other scripts. From the macOS 27 SDK on, SwiftUI needs macro plugins that ship only
# with Xcode. With just the Command Line Tools, build against their macOS 26 SDK.
CLT=/Library/Developer/CommandLineTools
if [ -z "${SDKROOT:-}" ] && [ "$(xcode-select -p)" = "$CLT" ] && [ -d "$CLT/SDKs/MacOSX26.sdk" ]; then
  export SDKROOT="$CLT/SDKs/MacOSX26.sdk"
fi
