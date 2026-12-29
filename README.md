<p align="center">
  <img src="docs/banner.png" alt="StayFocused" width="100%">
</p>

<p align="center"><b>English</b> · <a href="README.de.md">Deutsch</a> · <a href="README.tr.md">Türkçe</a></p>

<p align="center"><a href="https://maxseidlitz.github.io/StayFocused/?lang=en"><b>🌐 Website</b></a></p>

<p align="center">
  <a href="https://github.com/maxseidlitz/StayFocused/releases/latest/download/StayFocused.dmg"><img alt="Download for Mac" src="https://img.shields.io/badge/%E2%AC%87%EF%B8%8F_Download_for_Mac-StayFocused.dmg-2EA44F?style=for-the-badge" height="48"></a>
</p>

<p align="center">
  <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-blue"></a>
</p>

A small macOS menu bar app against jumping from A to B to C. You set a task, a duration and the allowed apps. If you switch to anything else, your whole screen tells you: **Go back!**

It doesn’t lock anything. You can still look something up quickly, you just notice that you did.

## Install

You need a Mac with **macOS 26 (Tahoe) or newer** ( menu → About This Mac). No Windows or older macOS.

1. **[Download StayFocused.dmg](https://github.com/maxseidlitz/StayFocused/releases/latest/download/StayFocused.dmg)** and open it.
2. Drag **StayFocused** onto **Applications**.
3. Open StayFocused from Applications. macOS says it can’t verify the app: click **Done** (not “Move to Trash”).
4. Open **System Settings → Privacy & Security**, scroll down and click **Open Anyway**, then confirm.

Done. Look for the target icon ◎ at the top right of your menu bar.

> **Why steps 3 and 4?** The app isn’t notarized by Apple (that requires a paid developer account), so macOS asks once. Only do this for a DMG you downloaded from this page.

## Features

- ☕ **Quick look:** a 5-second breather, your next step, then 2 minutes off on purpose
- 👋 **Your way back:** your next step stays in the panel; after a lock of 5+ minutes a small card shows where you were
- ➕ **+10 minutes** when time is up, same task, same history entry
- 🅿️ **Park a thought:** `⌃⌥P` saves an idea; you get the list when the task ends
- 🐇 **Hop radar:** a gentle hint if you switch apps a lot without a task (can be turned off)
- 🎯 Task and remaining time in the menu bar, no Dock icon
- 🪟 All apps you didn’t allow are hidden when you start, and again when you click “Back to my task”
- 🚨 Full-screen reminder on every display; clicks next to the card pass through
- ➕ More apps only if you explicitly allow them
- 📊 History: time per app, split into focus and distraction, plus how often you got back on track
- 😴 Pauses during sleep and on the lock screen
- 🌍 English, German, Turkish: follows your Mac’s language, changeable in Settings (⚙)
- 🚀 Launches at login (switch it off in Settings)

## Screenshots

| New task | Running |
| :---: | :---: |
| <img src="docs/screenshots/en/auswahl.png" width="340" alt="New task"> | <img src="docs/screenshots/en/laufend.png" width="340" alt="Running"> |

| Quick look | Hop radar |
| :---: | :---: |
| <img src="docs/screenshots/en/pause.png" width="420" alt="Quick look"> | <img src="docs/screenshots/en/radar.png" width="300" alt="Hop radar"> |

<img src="docs/screenshots/en/warnung.png" alt="Full-screen reminder" width="100%">
<p align="center"><img src="docs/screenshots/en/historie.png" width="520" alt="History"></p>

<sub>Real screenshots from the app, with sample data.</sub>

## Privacy and security

- No network access, no accounts, no tracking
- No Accessibility or Screen Recording permission
- History stays on your Mac: `~/Library/Application Support/StayFocused/history.json`
- The DMG is built from this source code by [GitHub Actions](.github/workflows/build.yml), not on someone’s laptop

Optional check: compare the first command with `StayFocused.dmg.sha256` on the [release page](https://github.com/maxseidlitz/StayFocused/releases/latest), or verify where the file was built with the second (needs the GitHub CLI).

```bash
shasum -a 256 ~/Downloads/StayFocused.dmg
```

```bash
gh attestation verify ~/Downloads/StayFocused.dmg -R maxseidlitz/StayFocused
```

## Update and uninstall

**Update:** quit the app (⏻ in the panel), download the new DMG and replace the app in Applications. macOS asks for “Open Anyway” again.

**Uninstall:** turn off “Launch at login” in Settings, quit, move the app to the Trash. To delete your history too, remove `~/Library/Application Support/StayFocused`.

## Build it yourself

Needs the Xcode Command Line Tools (`xcode-select --install`). `./build.sh` installs into Applications, `./build.sh dmg` creates the DMG. To publish a new version, raise `VERSION` in `build.sh` and merge into `main`. Allowed apps are whole apps, not single windows or websites.

```bash
git clone https://github.com/maxseidlitz/StayFocused.git
```

```bash
cd StayFocused && ./build.sh
```
