# Changelog

## Unreleased

- GitHub Actions run the checks and build the app on every push; a `v*` tag publishes `BloodBar.zip` and its SHA-256 checksum.

## 0.2.1 — 2027-01-02

- Built with Blood 0.0.30.
- The network column no longer disappears from the menu bar after a single hidden reading.
- The app version, build number and toolchain path come from `package.blood` and the commit count while building.
- Clean lint run: private helpers and smaller copies instead of lint exemptions.
- README files and the project plan brought up to date.

## 0.2.0 — 2026-12-30

- New compact panel in Optima, with Rose, Black and Graphite glass.
- CPU scale, time window and memory labels on the blood chart.
- Notifications for a busy CPU, full memory and a full disk.
- Wide, Pulse and Glass layouts, built with flags to `build.sh`.
- English-only interface.

## 0.1.0 — 2026-12-30

- First release: CPU, memory, disk, network and battery readings in the menu bar and panel.
