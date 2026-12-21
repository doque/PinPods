<p align="center"><img src="docs/icon.png" width="128" alt=""></p>

# Toolbar AirPods

A macOS menu bar icon that moves your Mac's sound to your AirPods with one click.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/settings-dark.png">
  <img src="docs/settings-light.png" width="300" alt="Settings with an output menu, an input menu and a launch at login switch">
</picture>

## Use

- **Click** the icon to switch output and input. A checkmark confirms it.
- **Right-click** (or Control- or Option-click) for settings. Opening the app again also shows them.
- No icon? If the menu bar is full, macOS tucks it behind the notch or the `«` button. Hold Command and drag it to the right.
- The icon is **dimmed** while sound plays somewhere else, and pulses while connecting.

## Settings

| Setting | Automatic (default) | Or choose |
| --- | --- | --- |
| Output | The connected AirPods. With two pairs, the one already playing. Beats headphones count too. | Any output, or a paired Bluetooth device. If it's away, a click connects it first. |
| Input | A wired external microphone (USB, Thunderbolt), otherwise the built-in one. | Any input, or a paired Bluetooth headset. Falls back to Automatic if unavailable. |
| Launch at login | Off | On |

Automatic never picks the AirPods microphone: using it makes macOS reduce AirPods playback to call quality. Choose it under Input if you want it anyway.

To list and connect paired devices that are away, click **Show disconnected AirPods…** in settings and allow Bluetooth access. Everything else works without permissions. The app makes no network requests.

## Install

Requires macOS 15 or later, and Xcode or the Command Line Tools (Swift 6) to build.

```sh
git clone https://github.com/doque/toolbar-airpods.git
cd toolbar-airpods
scripts/build-app.sh --install
open "/Applications/Toolbar AirPods.app"
```

Builds are signed ad hoc, so macOS may ask for Bluetooth access again after a rebuild. Set `CODESIGN_IDENTITY` to a certificate of yours to avoid that.

## Develop

```sh
scripts/test.sh               # unit tests, no audio devices touched
scripts/build-app.sh          # build/Toolbar AirPods.app
scripts/screenshots.sh        # redraw the README screenshots offscreen
swift scripts/make-icon.swift # redraw the app icon
```

- `Sources/ToolbarAirPodsKit/AppModel.swift`: state, settings and the switch itself
- `Sources/ToolbarAirPodsKit/Audio`: Core Audio, and the rules behind Automatic
- `Sources/ToolbarAirPodsKit/Bluetooth`: paired devices and connecting
- `Sources/ToolbarAirPodsKit/UI`: menu bar icon and settings

The app listens for Core Audio changes instead of polling, and has no dependencies.

## License

[MIT](LICENSE). Not affiliated with Apple. AirPods and Beats are trademarks of Apple Inc.
