<p align="center">
  <img src="docs/icon.png" width="128" alt="">
</p>
<h1 align="center">PinPods</h1>
<p align="center">One click puts your Mac's sound back on your AirPods.</p>

You put your AirPods in, press play, and the music comes out of your laptop. They've dropped the connection, or macOS has picked the monitor again. So you go digging through Bluetooth settings while everyone on the call waits.

PinPods is a menu bar icon that fixes this. Pick your headphones and mic once. When the sound ends up in the wrong place, click the icon and your Mac switches back to them. If the headphones have disconnected, PinPods reconnects them first.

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

You need macOS 15 or later. There's no download yet, so you build it yourself with these four lines:

```sh
git clone https://github.com/doque/PinPods.git
cd PinPods
scripts/build-app.sh --install
open /Applications/PinPods.app
```

If the build complains about missing tools, run `xcode-select --install` and try again.

If you don't see the icon, your menu bar is probably full and macOS has tucked it behind the notch or the `«`. Hold Command and drag it to the right.

## Set it up

Right-click the icon to open settings.

You can leave both menus on Automatic. PinPods then uses whichever AirPods are connected, plus your USB mic if you have one plugged in. Otherwise it uses the Mac's own mic.

**If your AirPods keep disconnecting, pick them by name under Output.** That's how PinPods knows which pair to reconnect. If they're not in the list, click **Show disconnected AirPods…** and allow Bluetooth. If you skip that, PinPods asks the first time it needs to reconnect something. Other Bluetooth headphones and speakers work too.

After that, just click. You'll see a checkmark once the sound has moved. If it couldn't, PinPods tells you why. A dimmed icon means the sound is going somewhere else.

## Questions

**Why is it using my Mac's mic when I have AirPods in?**
Because AirPods sound like a phone call as soon as your Mac uses their mic. If you're fine with that, pick them under Input.

**Why does it want Bluetooth access?**
To find your paired headphones and reconnect them. Switching between things that are already connected works without it. PinPods never goes online.

**It asks for Bluetooth access every time I rebuild. Can I stop that?**
Yes, set `CODESIGN_IDENTITY` to your own signing certificate before you build.

## Contributing

Found a bug, or a headset that won't reconnect? [Open an issue](https://github.com/doque/PinPods/issues). If you want to fix it yourself, it's a small Swift package, and `scripts/test.sh` runs the tests.

## License

[MIT](LICENSE). PinPods isn't made by Apple or connected to them. AirPods is their trademark.
