# BloodBar

[Türkçe](README.tr.md)

A small system monitor for the macOS menu bar, written in Blood. CPU use is blood in a glass vessel: the busier your Mac, the faster it drips into the memory tube below.

![The BloodBar panel in Rose and Black glass, showing CPU, memory, disk, network, battery and top apps](docs/panel.png)

*The app's panel in its two glasses, shown with sample readings.*

## What it shows

- **Menu bar:** CPU, memory and network speed. You choose which ones appear.
- **Panel:** two minutes of CPU history, memory, disk, network, battery charge and health, and the three apps using the most memory.
- **Two glasses:** Rose and Black, in Settings.
- **English and Turkish,** following your macOS language.

Everything is read on your Mac. BloodBar makes no network connections.

## Requirements

- A Mac with Apple Silicon
- macOS 15 or later

## Install from source

There is no download yet, so you build the app yourself. You need the Xcode Command Line Tools and Blood 0.0.27.

```sh
git clone https://github.com/byshamlu/BloodBar.git
cd BloodBar
./packaging/build.sh
ditto build/BloodBar.app /Applications/BloodBar.app
open /Applications/BloodBar.app
```

An app you build on your own Mac opens without a warning.

## Open a copy built on another Mac

BloodBar isn't signed with an Apple Developer ID, so macOS blocks a copy you received from someone else the first time you open it. To allow it:

1. Move BloodBar to your Applications folder.
2. Open it, then close the warning.
3. Go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to BloodBar.

You only do this once. Only allow a copy from someone you trust.

## Use

- **Click** the menu bar item to open or close the panel. `Esc` or a click elsewhere also closes it.
- **Right-click** it for Settings and Quit.
- **To start BloodBar at login,** add it in System Settings → General → Login Items.

Network speeds are shortened in the menu bar: `↓820K` is 820 KB per second and `↓4.2M` is 4.2 MB per second. If they don't fit, they appear only in the panel. To make room, turn off CPU or memory in Settings.

If Reduce Motion is on in macOS, the blood stays still.

## Develop

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood lint && blood test
blood build bloodbar.probe.main -o build/probe && ./build/probe 5
```

`probe` prints the readings in the terminal, so you can compare them with `iostat` and `vm_stat`.

The panel's design prototype is in [`design/prototype.html`](design/prototype.html). Open it in a browser and press `H` to hide its controls.
