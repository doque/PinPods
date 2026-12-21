<p align="center">
  <img src="docs/icon.png" width="128" alt="">
</p>
<h1 align="center">Toolbar AirPods</h1>
<p align="center">Click the menu bar icon and your Mac plays through your AirPods.</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/settings-automatic-dark.png">
    <img src="docs/settings-automatic-light.png" width="348" alt="Settings with output and input both on Automatic">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/settings-custom-dark.png">
    <img src="docs/settings-custom-light.png" width="348" alt="Settings with AirPods Max as output and the MacBook microphone as input">
  </picture>
</p>

## Install

You need macOS 15 or later and Apple's Command Line Tools. If you don't have those, run `xcode-select --install` first.

```sh
git clone https://github.com/doque/toolbar-airpods.git
cd toolbar-airpods
scripts/build-app.sh --install
open "/Applications/Toolbar AirPods.app"
```

There's no ready-made download yet.

**Can't see the icon?** Your menu bar is probably full, and macOS has hidden it behind the notch or the `«` button. Hold Command and drag it to the right.

## Using it

Click the icon to switch. Right-click it for settings.

The icon is dimmed when sound is playing somewhere other than your AirPods (or whichever output you chose).

Out of the box, sound goes to the AirPods that are connected. The microphone is your USB mic if one is plugged in, and the Mac's own mic if not. You can pick different devices in settings.

To choose AirPods that aren't connected right now, click **Show disconnected AirPods…** in settings and allow Bluetooth. Clicking the icon will then connect them before switching.

### Why doesn't it use the AirPods microphone?

When a Mac records from AirPods, playback drops to phone-call quality. If you'd like to use that mic anyway, choose your AirPods under Input.

### Does it collect anything?

No. It never goes online. Bluetooth is the only permission it asks for, and only if you want it to connect AirPods for you.

## Working on the code

It's a plain Swift package with no dependencies. `scripts/test.sh` runs the tests and `scripts/build-app.sh` builds the app into `build/`. Bug reports and pull requests are welcome.

If you rebuild often, macOS may keep asking for Bluetooth access. Setting `CODESIGN_IDENTITY` to your own signing certificate stops that.

## License

[MIT](LICENSE). This project isn't affiliated with Apple. AirPods is a trademark of Apple Inc.
