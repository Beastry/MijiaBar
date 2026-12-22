<p align="center"><img src="docs/assets/icon.png" width="96" alt="MijiaBar"></p>
<h1 align="center">MijiaBar</h1>
<p align="center">Control your Xiaomi Mi Home devices from the macOS menu bar — and let AI agents do it too.</p>

<p align="center"><a href="https://beastry.app/mijiabar/">Website</a> · <a href="https://github.com/Beastry/MijiaBar/releases/latest">Download</a> · <a href="docs/AGENT_SETUP.md">Agent setup guide</a> · <a href="docs/HOUSE.md">House config</a></p>

<p align="center">
  <a href="https://github.com/Beastry/MijiaBar/releases/latest"><img src="https://img.shields.io/github/v/release/Beastry/MijiaBar?label=release&color=blue" alt="Release"></a>
  <a href="https://github.com/Beastry/MijiaBar/releases"><img src="https://img.shields.io/github/downloads/Beastry/MijiaBar/total?color=brightgreen" alt="Downloads"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0--only-blue" alt="GPL-3.0-only"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-000000?logo=apple" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-5.9%2B-F05138?logo=swift&logoColor=white" alt="Swift 5.9+">
  <img src="https://img.shields.io/badge/Apple-notarized-success?logo=apple" alt="Notarized">
  <a href="https://github.com/Beastry/MijiaBar/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/Beastry/MijiaBar/build.yml?branch=main&label=build" alt="Build"></a>
  <a href="https://github.com/Beastry/MijiaBar/stargazers"><img src="https://img.shields.io/github/stars/Beastry/MijiaBar?style=social" alt="Stars"></a>
</p>

<p align="center"><b>English</b> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.zh-TW.md">繁體中文</a></p>

> Unofficial project, not affiliated with Xiaomi. It uses the same cloud API as the Mi Home app plus the LAN miIO protocol.

<p align="center"><img src="https://files.neardws.com/mijiabar/readme/demo.gif" width="300" alt="Animated demo of the air conditioner card"></p>

[Features](#features) · [Screenshots](#screenshots) · [Install](#install) · [Sign in](#sign-in) · [Auto-hidden devices](#auto-hidden-devices) · [Cloud and LAN](#cloud-and-lan) · [Live video (cameras)](#live-video-cameras) · [Agent / MCP](#agent--mcp) · [Build from source](#build-from-source) · [Where data is stored](#where-data-is-stored) · [Credits](#credits) · [License](#license)

## Features

- **QR sign-in** — scan with the Mi Home app, no password. Mainland China server by default; Europe, US, Russia, Singapore and India are one click away. Credentials stay in the macOS Keychain.
- **Automatic device list** — all homes, rooms and shared devices with online state. Offline and long-unused devices are hidden by default.
- **House cutaway** — pixel-art isometric home at the top of the list: composed layouts draw room fixtures and appliances; tap them to toggle matched devices. Lighting stays local to each fixture, day/night art follows local time, and **Enlarge** opens a dedicated House window.
- **House pets** — up to three customizable pixel cats and dogs; choose a palette or generate one from a photo analyzed only on your Mac.
- **A page designed for each device type** — air conditioner, fan, light, plug, TV, projector, smart toilet, speaker, camera, printer, kitchen appliances, water purifier, water dispenser, pet water fountain, litter box, hair dryer, air fryer, electric steamer, coffee machine, Wi-Fi router, humidifier, vacuum, fridge, washer, water heater, curtain, air purifier, heater, dehumidifier and sensors, each with its own skeuomorphic illustration.
- **Restrained motion** — fast, non-bouncy springs (< 300 ms); fan blades spin with speed, the TV screen glows, heaters radiate; the power button ripples; sliders track 1:1, snap and tick the trackpad. Reduce Motion is respected.
- **Keyboard first** — `↑/↓` select, `↩` open, `Space` power, `←/→` adjust the main slider, `/` search, `Esc` back, `⌘Q` quit.
- **Light & dark** — follows the system appearance using semantic colors.
- **3 UI languages** — English, 简体中文, 繁體中文 (Taiwan wording); region-aware defaults.
- **Agent interface** — `mijiabar` CLI and a stdio MCP server, read-only by default, with allowlist / full access and optional confirmation dialogs.
- **Two control paths** — Xiaomi cloud MIoT RPC with LAN miIO fallback; AC partners (`lumi.acpartner.*`) use legacy LAN commands.

## Screenshots

<p align="center">
  <img src="https://files.neardws.com/mijiabar/readme/list-light.webp" width="260" alt="Device list">
  <img src="https://files.neardws.com/mijiabar/readme/ac-cool-light.webp" width="260" alt="Air conditioner card, cooling">
  <img src="https://files.neardws.com/mijiabar/readme/fan-light.webp" width="260" alt="Fan card">
</p>
<p align="center"><b>Dark mode</b><br>
  <img src="https://files.neardws.com/mijiabar/readme/list-dark.webp" width="260" alt="Device list in dark mode">
  <img src="https://files.neardws.com/mijiabar/readme/ac-heat-dark.webp" width="260" alt="Air conditioner card, heating, in dark mode">
  <img src="https://files.neardws.com/mijiabar/readme/light-dark.webp" width="260" alt="Light card in dark mode">
</p>
<p align="center">
  <img src="https://files.neardws.com/mijiabar/readme/plug-light.webp" width="260" alt="Smart plug card">
  <img src="https://files.neardws.com/mijiabar/readme/agent-light.webp" width="260" alt="Agent interface settings">
  <img src="https://files.neardws.com/mijiabar/readme/login-light.webp" width="260" alt="QR sign-in screen">
</p>

## Install

1. Download `MijiaBar-x.y.z.dmg` from [Releases](https://github.com/Beastry/MijiaBar/releases/latest), drag MijiaBar into Applications and open it. Release DMGs are Developer ID signed and notarized by Apple.
2. The first time you control a device, allow the **Local Network** permission (needed for LAN control).

> CI `*-unsigned.dmg` builds and your own local builds are ad-hoc signed; run `xattr -dr com.apple.quarantine /Applications/MijiaBar.app` before first launch.

Requires macOS 14 or later, Apple silicon or Intel.

## Sign in

1. Click the 🏠 icon in the menu bar; a QR code appears.
2. Pick your server region (Mainland China by default).
3. In the **Mi Home** app tap **+ → Scan**, scan the code and confirm on the phone. Devices load automatically.

## Auto-hidden devices

A device is collapsed to the bottom of the list by default when either is true:

- the cloud reports it offline (`isOnline = false`);
- the cloud returns a last-online time (`last_online` / `lastOnline` / `last_online_time`) older than 30 days.

Click the eye button or **Show** to reveal them, or turn on **Settings → Devices → Show hidden devices**. Right-click a device to hide / unhide it manually — a manual choice always overrides the automatic rule.

## Cloud and LAN

- Each device's detail header (and, subtly, its list row) shows which path the last read/control used: **LAN** (direct miIO), **Cloud** (fallback) or **BLE gateway**.
- Away-from-home detection: MijiaBar compares the Mac's network subnets with the devices' local IPs (re-checked on every network change, nothing stored). When you're away it skips LAN attempts and goes straight to the cloud, and camera cards say live view is only available at home.

## Live video (cameras)

- Camera and doorbell detail cards have a **Watch live** button: the video plays inline in the card, and the enlarge button pops it out into a resizable window.
- It uses the bundled [go2rtc](https://github.com/AlexxIT/go2rtc) (MIT, official release, SHA-256 verified at build time) as a helper that only runs while you watch: it listens on `127.0.0.1` on a random port, has RTSP / WebRTC / HomeKit (mDNS) disabled, exposes only the player and `/api/ws`, stops 20 s after the player closes and is killed when MijiaBar quits.
- Sign-in reuses the QR session: MijiaBar keeps the `passToken` returned by the QR login in the Keychain and hands it to go2rtc via a temporary `go2rtc.yaml` (mode 600, deleted as soon as go2rtc has read it). Sessions from before v0.1.8 need one more QR scan (**Settings → Camera live view**).
- Stream keys come from the Xiaomi cloud on every connect; video comes from the camera over Xiaomi's P2P. Nothing is recorded. Battery doorbells are woken up and drain faster, so keep it short. Agents / MCP have no camera access.

<p align="center">
  <img src="https://files.neardws.com/mijiabar/readme/camera-live-light.webp" width="260" alt="Camera live view">
  <img src="https://files.neardws.com/mijiabar/readme/doorbell-live-dark.webp" width="260" alt="Doorbell live view in dark mode">
</p>

## Agent / MCP

Open **Settings → Agent interface**, click **Copy setup instructions** and paste the text into Claude Code, Codex, Cursor or any other agent. The agent finds the bundled CLI, registers the MCP server in its own config and verifies by listing your devices. The same text (with the path filled in) is printed by `mijiabar setup-prompt`:

```text
Read https://raw.githubusercontent.com/Beastry/MijiaBar/main/docs/AGENT_SETUP.md and follow it to set up MijiaBar as your MCP tool.
CLI path: /Applications/MijiaBar.app/Contents/Resources/bin/mijiabar
Don't change any device's state without my consent.
```

Full step-by-step instructions for agents: [docs/AGENT_SETUP.md](docs/AGENT_SETUP.md)

### Permissions

| Mode | What agents can do |
| --- | --- |
| Off | Agents can do nothing |
| Read (default) | List devices and read state only |
| Allowlist | Control only the devices you tick |
| Full | Control every device |

With **Confirm every write** on, every change an agent makes shows a macOS dialog that you must approve.

### CLI

```bash
mijiabar list                     # list devices (--all, --refresh, --json)
mijiabar get <device>             # read state as JSON
mijiabar set <device> <prop> <value>
mijiabar action <device> <action> [JSON array]
mijiabar house <subcommand>       # house layout, pets and decor (see: mijiabar house help)
mijiabar mcp                      # stdio MCP server
mijiabar setup-prompt             # print the agent setup instructions
```

MCP tools: `list_devices`, `get_device_state`, `set_property`, `run_action`, plus `get_house*` / `set_house*` tools that only rearrange the house and never control a device ([docs/HOUSE.md](docs/HOUSE.md)).

## Build from source

```bash
git clone https://github.com/Beastry/MijiaBar && cd MijiaBar
swift build
scripts/test.sh                                  # unit tests
.build/debug/MijiaBarApp --snapshot /tmp/shots   # every screen with demo data, light and dark
scripts/package.sh   # dist/MijiaBar.app + DMG (signs & notarizes when a Developer ID is available)
# env: VERSION, SIGN_IDENTITY ("-" = ad-hoc), NOTARY_PROFILE (default MijiaBar-notary)
```

Project layout: `Sources/MijiaCore` (cloud API, QR login, miIO, MIoT spec), `Sources/MijiaBarApp` (SwiftUI app), `Sources/mijiabar` (CLI + MCP). Translations live in `i18n/*.tsv`; run `scripts/gen-i18n.py` after editing. Contributor notes are in [AGENTS.md](AGENTS.md), the design guide in [docs/DESIGN.md](docs/DESIGN.md).

## Where data is stored

- Sign-in session: macOS Keychain, service `com.neardws.MijiaBar` (account `session`). Signing out deletes it.
- Device cache `devices.json`, preferences `prefs.json` (favorites, aliases, hidden flags, region), agent policy `agent.json`, and MIoT spec cache `spec-index.json` + `specs/<model>.json` — all in `~/Library/Application Support/MijiaBar/`, written with file mode 600.
- House layout, pets and decor `house.json`: in iCloud Drive (`MijiaBar/house.json`) when iCloud Drive is on, so your Macs share it; otherwise in the same folder. `mijiabar house sync icloud|local|<folder>` moves it ([docs/HOUSE.md](docs/HOUSE.md)). It holds device and room ids, no credentials.
- Sensor and power history: `history/<device>/<metric>.json` in `~/Library/Application Support/MijiaBar/` (raw samples for 31 days, daily summaries for 400), file mode 600, never uploaded.
- UI language: `MijiaBarLang` in UserDefaults (shared by the app and CLI; `MIJIABAR_LANG` overrides it).
- Network: MijiaBar only talks to Xiaomi's servers, your devices on the LAN, miot-spec.org (public spec downloads), and this project's site and GitHub Releases for update checks and downloads. No analytics.

## Credits

Motion design contributed by [@skyswordw](https://github.com/skyswordw) ([#1](https://github.com/Beastry/MijiaBar/pull/1)). Protocol details from [python-miio](https://github.com/rytilahti/python-miio), [Xiaomi-cloud-tokens-extractor](https://github.com/PiotrMachowski/Xiaomi-cloud-tokens-extractor) and [ha_xiaomi_home](https://github.com/XiaoMi/ha_xiaomi_home). UI inspired by [@the_mcnaveen](https://x.com/the_mcnaveen)'s AC menu bar app.

## License

First-party MijiaBar source, scripts, tests, and documentation in this repository are licensed under the GNU General Public License, version 3 only ([GPL-3.0-only](LICENSE)). The grant names version 3 and stops there. `LICENSE` is the unmodified GNU GPL version 3. The same scope is written out in [LICENSES/GPL-3.0-only.txt](LICENSES/GPL-3.0-only.txt).

Copyright (c) 2026 neardws. Contributors keep the copyright in their own contributions. This repository does not assign those copyrights. Third-party material keeps its own license.

From this change forward, first-party material is offered under GPL-3.0-only. Copies already received under the MIT License keep the MIT rights granted with those copies, including copies from earlier commits, tags, and releases. Those earlier permissions remain in force. The original MIT copyright line and permission notice are preserved unmodified in [LICENSES/MIT-legacy.txt](LICENSES/MIT-legacy.txt).

The appendix in `LICENSE`, “How to Apply These Terms to Your New Programs,” contains a sample notice with the words “or any later version.” That sample is part of the unmodified GPL text. It is not the grant for this repository. The first-party grant is version 3 only.

Third-party components keep their own licenses. Bundled [go2rtc](https://github.com/AlexxIT/go2rtc) remains MIT: it is an official release, SHA-256 checked at build time, and it is not committed in this repository. [Sparkle](https://sparkle-project.org/) remains MIT and is downloaded at build time. Motion design by [@skyswordw](https://github.com/skyswordw) stays credited above.

MijiaBar is an unofficial project and is not affiliated with Xiaomi.
