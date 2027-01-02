# BloodBar

[Türkçe](README.tr.md)

A small system monitor for the macOS menu bar, written in Blood. CPU use is blood in a glass vessel: the busier your Mac, the faster it drips into the memory tube below.

![The BloodBar panel in Rose, Black and Graphite glass, showing CPU, memory, disk, network, battery and top apps](docs/panel.png)

*The app's panel in its three glasses, shown with sample readings.*

## What it shows

- **Menu bar:** CPU, memory and network speed. You choose which ones appear.
- **Panel:** two minutes of CPU history, memory, disk, network, battery charge and health, and the three apps using the most memory.
- **Alerts:** a notification when CPU use stays at 90% or more for five minutes, when memory reaches 90%, or when less than 10 GB of disk is left. Change each limit or turn the alert off in Settings.
- **Three glasses:** Rose, Black and Graphite, in Settings.

Everything is read on your Mac. BloodBar makes no network connections.

## Requirements

- A Mac with Apple Silicon
- macOS 15 or later

## Install

1. **[Download BloodBar.zip](https://github.com/byshamlu/BloodBar/releases/latest/download/BloodBar.zip)** and open it.
2. Move BloodBar to your Applications folder.
3. Open it. macOS blocks it the first time, because the app isn't signed with an Apple Developer ID. Close the warning.
4. Go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to BloodBar.

You only do this once. If you'd rather not allow an unsigned app, build it yourself: an app built on your own Mac opens without a warning.

## Use

- **Click** the menu bar item to open or close the panel. `Esc` or a click elsewhere also closes it.
- **Right-click** it for Settings and Quit.
- **To start BloodBar at login,** add it in System Settings → General → Login Items.

Network speeds are shortened in the menu bar: `↓820K` is 820 KB per second and `↓4.2M` is 4.2 MB per second. If they don't fit, they appear only in the panel. To make room, turn off CPU or memory in Settings.

macOS asks once whether BloodBar may send notifications. Without permission, alerts don't appear.

If Reduce Motion is on in macOS, the blood stays still.

## Build from source

You need the Xcode Command Line Tools and Blood 0.0.30.

```sh
git clone https://github.com/byshamlu/BloodBar.git
cd BloodBar
./packaging/build.sh
ditto build/BloodBar.app /Applications/BloodBar.app
open /Applications/BloodBar.app
```

## Other layouts

Three experimental layouts are built from the same source. They aren't in the download.

### Wide

BloodBarWide opens with a two-column panel. Choose 30 seconds or 2 minutes for the CPU graph, average and peak. Bars show the share of physical memory used by each of the five largest apps. Both builds share menu bar and glass preferences.

```sh
./packaging/build.sh --wide
open build/BloodBarWide.app
```

### Pulse

The cards compare CPU, memory and transfer rates with the last sample. Open Details for storage, battery and apps. [Preview](design/pulse.svg)

```sh
./packaging/build.sh --pulse
open build/BloodBarPulse.app
```

### Glass

CPU history, memory and storage on macOS glass. Select light or dark glass in Settings. [Preview with sample data](design/glass.svg).

```sh
./packaging/build.sh --glass
open build/BloodBarGlass.app
```

## Develop

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood lint && blood test
blood build bloodbar.probe.main -o build/probe && ./build/probe 5
```

`probe` prints the readings in the terminal, so you can compare them with `iostat` and `vm_stat`.

Every push runs the same checks and builds the app in GitHub Actions.

The panel's design prototype is in [`design/prototype.html`](design/prototype.html). Open it in a browser and press `H` to hide its controls.

## License

[MIT](LICENSE). The app also contains parts of Blood, whose license and notices are in `BloodBar.app/Contents/Resources/Licenses`.
