<h1 align="center">
  <img src="docs/images/chatgpt-touchbar-logo.svg" alt="ChatGPT Touch Bar" width="760">
</h1>

**English** | [日本語](README.ja.md)

[![CI](https://img.shields.io/github/actions/workflow/status/sou1213/chatgpt-touchbar/ci.yml?branch=main&label=CI)](https://github.com/sou1213/chatgpt-touchbar/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/sou1213/chatgpt-touchbar?display_name=tag&label=release)](https://github.com/sou1213/chatgpt-touchbar/releases/latest)
[![License](https://img.shields.io/github/license/sou1213/chatgpt-touchbar?label=license)](LICENSE)
[![macOS 12+](https://img.shields.io/badge/macOS-12%2B-black?logo=apple)](#requirements)
[![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-F05138?logo=swift&logoColor=white)](#requirements)

![ChatGPT Touch Bar hero](docs/images/figma-readme-hero.png)

An unofficial macOS helper that shows your Codex five-hour and weekly usage limits on a MacBook Pro Touch Bar while ChatGPT/Codex—or a ChatGPT tab in Safari—is frontmost.

[Install](#installation) · [How it works](#how-it-works) · [Privacy](#privacy) · [Figma design](https://www.figma.com/design/GShJz9Hb4yaNBMlk3zwZNu/ChatGPT-Touch-Bar-OSS-Design?node-id=3-8)

> [!NOTE]
> This displays the Codex/Work rate-limit windows exposed by Codex App Server. It does not report every ChatGPT model or feature limit.

## Table of Contents

- [Screenshot](#screenshot)
- [Features](#features)
- [Survival Mode](#survival-mode)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [How it works](#how-it-works)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Development](#development)
- [Privacy](#privacy)
- [License](#license)

## Screenshot

Safari with `chatgpt.com` frontmost (v0.2.0; the current version has a larger icon and clearer labels):

![ChatGPT usage shown on a MacBook Pro Touch Bar](docs/images/safari-touch-bar.png)

## Features

- Shows remaining capacity for the five-hour and weekly Codex windows.
- Shows the next reset time.
- Refreshes every 30 seconds and immediately after switching to ChatGPT.
- Works with the ChatGPT/Codex desktop app and the active Safari tab on `chatgpt.com` or `chat.openai.com`.
- Replaces Safari's contextual controls only while a supported ChatGPT page is frontmost.
- Restores the standard Touch Bar when another app or website becomes active.
- Uses your existing Codex authentication—no API key or paid developer API usage is required.
- Includes an optional Survival Mode with pixel hearts, drumsticks, and a pixel OpenAI logo.

## Requirements

- A MacBook Pro with a Touch Bar.
- macOS 12 Monterey or later.
- ChatGPT, Codex, or the Codex CLI installed and signed in.
- Safari for web-page detection. Other browsers are not supported yet.

Building from source additionally requires Swift 5.9 or later and Xcode Command Line Tools. They are not required when installing the release app.

The release app is a Universal Binary for both Intel and Apple Silicon Touch Bar models.

## Installation

### Download the app (recommended)

1. Open the [latest GitHub Release](https://github.com/sou1213/chatgpt-touchbar/releases/latest).
2. Download the `ChatGPTTouchBar-…-macOS.dmg` file and open it.
3. Drag **ChatGPTTouchBar.app** onto the **Applications** shortcut.
4. Open ChatGPT Touch Bar from the Applications folder.

Release downloads are signed with a Developer ID certificate, notarized by Apple, and stapled for offline Gatekeeper verification. The helper runs in the background, so it intentionally has no Dock icon or app window.

The ZIP in each Release contains the same app for users who prefer an archive. `SHA256SUMS.txt` and a GitHub build-provenance attestation are published alongside it.

### Build from source (CLI)

The source installation remains available:

```bash
git clone https://github.com/sou1213/chatgpt-touchbar.git
cd chatgpt-touchbar
swift test
./scripts/build_app.sh
open dist/ChatGPTTouchBar.app
```

The locally generated app is ad-hoc signed and stays out of the Dock. For regular use, copy `dist/ChatGPTTouchBar.app` into your Applications folder and open that copy.

If `swift` is unavailable, install Apple's Command Line Tools with `xcode-select --install`. Check `swift --version`: this project requires Swift 5.9 or later, which may require a newer Xcode/macOS combination than the app's macOS 12 runtime minimum.

### Open automatically at login

Open ChatGPT Touch Bar from your Applications folder once to register it as a login item for your account. After a Mac restart or macOS update, it starts in the background when you log in.

You can review or remove the entry under **System Settings → General → Login Items**. If macOS asks for approval, allow the app there. On macOS Monterey, use **System Preferences → Users & Groups → Login Items**.

### Update or uninstall

To update a Release installation, download the latest DMG, quit ChatGPT Touch Bar, and replace the copy in Applications. To update a source installation, run `git pull --ff-only`, then `./scripts/build_app.sh`. Quit the running helper before replacing your installed app with the new build and reopening it.

To uninstall, quit the helper, remove it from Login Items if added, and move `ChatGPTTouchBar.app` to the Trash. Your ChatGPT/Codex account and authentication remain intact.

To stop it:

```bash
pkill -x ChatGPTTouchBar
```

## First Safari launch

The first time Safari detection runs, macOS asks whether ChatGPT Touch Bar may control Safari. Allow it so the helper can read the active tab URL.

If the prompt was denied, enable it later in **System Settings → Privacy & Security → Automation**.

Upgrading from a build earlier than v0.3.0 may show the prompt again because the public release uses a stable bundle identifier.

The helper reads only the active Safari tab URL. It does not read page content, screenshots, cookies, messages, or form data.

## Usage

1. Open `ChatGPTTouchBar.app` once after installation.
2. Bring the ChatGPT/Codex desktop app to the front, or open `chatgpt.com` in the active Safari tab.
3. The Touch Bar changes to the usage view. Switching away restores the standard Touch Bar. When ChatGPT or Codex reopens after an update or restart, the usage view returns when the app comes to the front.

To verify the data source without showing the UI:

```bash
swift run ChatGPTTouchBar --once-json
```

### Survival Mode

Your Touch Bar has a survival HUD now.

Five-hour capacity becomes hearts. Weekly capacity becomes a hunger meter. Even the OpenAI logo goes pixelated. As you use your quota, the icons empty out—“23% remaining” suddenly feels a lot more personal.

The secret handshake: **tap the logo five times within three seconds.** Welcome to Survival Mode.

![Survival Mode Touch Bar design](design/survival-mode.svg)

It's a Minecraft-inspired way to keep an eye on your remaining quota. The percentage and reset time stay visible, so you can still decide whether to squeeze in one more request or take a break.

Tap the logo five more times within three seconds to return to the standard meters. Your choice is remembered across restarts.

<details>
<summary>How to read the meters</summary>

- Ten hearts represent five-hour remaining capacity; ten drumsticks represent weekly remaining capacity.
- One full icon represents 10%, and a half icon represents 5%. Icons round down; the number shows the percentage rounded to a whole number.
- Dim empty icons with `—` mean loading or unavailable data, not zero remaining capacity.
- The `ChatGPT` wordmark is hidden in this mode to make room for the icons. The logo remains tappable.

</details>

Editable artwork is in [`design/pixel/`](design/pixel/): 16×16 meters and a 20×20 OpenAI pixel logo traced from the bundled template to preserve its interwoven bands. No Minecraft game textures are bundled. The OpenAI logo remains OpenAI's trademark.

## How it works

The helper starts the local `codex app-server` process and calls the documented `account/rateLimits/read` method. It converts the returned usage percentages into remaining capacity, then renders two compact meters in an `NSTouchBar` view.

Foreground detection uses `NSWorkspace`. Safari support uses AppleScript to read only the current tab URL and matches it against an allowlist.

The App Server protocol is documented in the [official Codex App Server documentation](https://learn.chatgpt.com/docs/app-server#6-rate-limits-chatgpt).

## Configuration

Set these environment variables before launching the app:

| Variable | Purpose |
| --- | --- |
| `CHATGPT_TOUCHBAR_CODEX_BINARY` | Absolute path to the `codex` executable. |
| `CHATGPT_TOUCHBAR_TARGET_APPS` | Comma-separated app names or bundle identifiers. |
| `CHATGPT_TOUCHBAR_TARGET_WEB_HOSTS` | Comma-separated Safari hostnames. |

Example:

```bash
CHATGPT_TOUCHBAR_TARGET_WEB_HOSTS="chatgpt.com,chat.openai.com" \
  ./dist/ChatGPTTouchBar.app/Contents/MacOS/ChatGPTTouchBar
```

Quit an existing instance first. This example runs the executable directly so it inherits the shell environment; Finder launches do not use these shell settings. Changing target apps or hosts only changes when the bar appears; it does not add another AI provider or switch accounts.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| No Dock icon or app window | Expected: this is a background helper. Activate ChatGPT or a supported Safari tab. |
| Safari keeps showing its usual controls | Allow Safari under Automation permissions, and make sure the active tab is on a supported host. |
| `codex not found` | Install ChatGPT/Codex with its bundled CLI, or set `CHATGPT_TOUCHBAR_CODEX_BINARY` to your CLI path. |
| No display after logging in to the Mac | Open the installed copy from Applications once, then check that ChatGPT Touch Bar is listed in Login Items. |
| `usage unavailable` | Run `swift run ChatGPTTouchBar --once-json` and confirm that the local Codex account is signed in and can report usage. |
| Numbers differ from the browser account | The local Codex account supplies the numbers. Signing into another account in Safari does not change that data source. |

If you report an [issue](https://github.com/sou1213/chatgpt-touchbar/issues), include your Mac model, macOS version, and the error message. Remove account details and private information from logs before sharing them.

## Development

```bash
swift test
swift run ChatGPTTouchBar --once-json
./scripts/build_app.sh
./scripts/package_release.sh 0.3.0
```

The Figma-designed README artwork is also available as editable source at [`design/readme-hero.svg`](design/readme-hero.svg). Earlier layout explorations live in [`design/`](design/).

Release builds are produced only by the tag-triggered GitHub Actions workflow. Maintainers should follow [`docs/RELEASING.md`](docs/RELEASING.md); a local package is for testing and must not be published as an official Release.

Contributions are welcome—see [CONTRIBUTING.md](CONTRIBUTING.md).

## Privacy

- Usage data is requested from a local Codex process authenticated with your existing account.
- No analytics, telemetry, remote database, or third-party server is included.
- Safari integration reads only the active tab URL.
- No API key is requested or stored.

## Limitations

- The system-modal Touch Bar presentation relies on private macOS selectors. It is unsuitable for Mac App Store distribution and may stop working after a macOS update.
- Safari is the only supported web browser in this release.
- The project has been developed for Touch Bar hardware and cannot be meaningfully tested on Macs without one.
- Builds made locally are ad-hoc signed. Only assets attached to an official GitHub Release are Developer ID signed and notarized.
- This project is unofficial and is not affiliated with or endorsed by OpenAI. ChatGPT and Codex are trademarks of their respective owner.

## License

Released under the [MIT License](LICENSE).

The system-modal Touch Bar approach was informed by Daytimeflow's `codex-touchbar-usage`. Its MIT notice is preserved in [`LICENSES/Daytimeflow-codex-touchbar-usage.txt`](LICENSES/Daytimeflow-codex-touchbar-usage.txt).
