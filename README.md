# EkPause

**A calm, native macOS menu-bar reminder for the 20-20-20 rule: every 20 minutes, look 20 feet
away for 20 seconds.**

**are EkPause lele bhai** *(come on, take EkPause bro)*

Every 20 minutes of screen time, look 20 feet away for 20 seconds — and it stays quiet during
calls, full-screen video, and presentations.

[![CI](https://github.com/harshdeepsinghin/ekpause/actions/workflows/ci.yml/badge.svg)](https://github.com/harshdeepsinghin/ekpause/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-lightgrey.svg)](#requirements)
[![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange.svg)](Package.swift)
[![Latest release](https://img.shields.io/github/v/release/harshdeepsinghin/ekpause)](https://github.com/harshdeepsinghin/ekpause/releases)

<p align="center">
  <img src="docs/screenshots/demo.gif" alt="EkPause demo: a heads-up pill counts down, then the rest card counts 20 seconds to zero and ends on Eyes rested" width="560">
</p>

## Install

### Download the app (most people)

Grab the latest universal release (Apple Silicon + Intel) from
[GitHub Releases](https://github.com/harshdeepsinghin/ekpause/releases/latest) and follow the
step-by-step [install guide](docs/INSTALL.md) — it covers checksum verification and the one-time
macOS first-launch approval.

### Build from source (for developers)

Requires Xcode Command Line Tools (`xcode-select --install`) with Swift 5.9+. A locally built app
opens with no Gatekeeper prompt.

```sh
git clone --depth 1 --branch v1.3.0 https://github.com/harshdeepsinghin/ekpause.git && cd ekpause && ./scripts/install.sh
```

## Why EkPause

- **Counts real screen time** — reading a long page or watching a windowed video still counts;
  genuine time away, a lock, or sleep resets the cycle.
- **Quiet when it should be** — holds breaks during calls, recordings, presentations, video
  players, and audio-playing full-screen browsers; a fresh heads-up appears as soon as you are
  free.
- **Private by design** — no account, analytics, ads, crash uploader, or network code. No TCC
  permissions, no entitlements, no background login item unless you opt in. See
  [PRIVACY.md](PRIVACY.md).

**Why isn't it notarized yet?** Apple notarization needs a paid Apple Developer Program membership
($99/year); EkPause is a volunteer MIT project. Release builds are ad-hoc signed — see
[INSTALL.md](docs/INSTALL.md) for first-launch steps, or build from source for a prompt-free
install.

EkPause is a free, open-source macOS menu-bar app built with Swift, AppKit, and SwiftUI. It has
**zero third-party dependencies**, makes **no network calls**, and keeps all settings and stats on
your Mac.

## Highlights

- **20-20-20 that counts real screen time** — reading a long page or watching a windowed video
  still counts. The countdown never silently freezes or wipes itself. Genuine time away, a locked
  screen, or sleep resets the cycle, with a brief “Reset” notice so it never looks like a glitch.
- **Heads-up pill, then a calm rest card** — a 10-second pill at the top-right of your active
  display with **Now** and **Snooze**. The break is a non-modal 440×320 card with a countdown ring,
  a far-focus tip, and a compliment when done. In the card modes it never activates the app or
  steals typing focus; only the opt-in **Full screen — takeover** mode does.
- **Break card sizes** — Compact, Standard (default, 440×320), Large, and two opt-in full-screen
  modes for the active display: **Full screen — dim** (click-through dim backdrop behind a larger
  centered card) and **Full screen — takeover** (full-bleed, holds clicks and keyboard until the
  break ends; Skip/Snooze/Esc still work unless strict mode is on, and Cmd+Tab still switches apps).
- **Quiet when it should be** — holds breaks while the microphone or camera is in use, or while a
  presentation, video, call app, or audio-playing fullscreen browser is active. A held break shows
  a fresh heads-up as soon as you are free, and **Take a break now** always works.
- **Long breaks** — every 4th completed cycle becomes a 5-minute “step away” break by default
  (configurable or off).
- **30 selectable alert sounds** — 14 built-in macOS tones plus 16 original bundled tones. The
  keyboard-first picker previews as you browse with ↑/↓, replays with Space, and selects with
  ↩/Enter or a click (the previous choice stays marked), plus volume 0–100% and a chime at the
  heads-up, manual break starts, **and when the rest timer finishes**.
- **Real Settings window** — General, Breaks, and Sounds tabs. Changes apply live and persist.
- **Strict mode, pause, stats, Open at Login** — opt-in strict mode (no Skip/Esc/Snooze), pause
  for 15 minutes / 1 hour / until 9:00 AM, today's completed/skipped/snoozed counts, and macOS
  login-item approval handling.
- **Local-only, purpose-limited and private** — no account, analytics, ads, crash uploader, or
  network code. No TCC permission prompts, no entitlements, no background login item unless you
  opt in, and system probes only run when their feature needs them. See [PRIVACY.md](PRIVACY.md).

## Screenshots

| Heads-up pill | Welcome card |
|---|---|
| <img src="docs/screenshots/pill.png" alt="Heads-up pill: Break in 10s, Now and Snooze buttons" width="420"> | <img src="docs/screenshots/welcome.png" alt="Welcome card explaining EkPause" width="420"> |
| **Rest finished** | **Long break** |
| <img src="docs/screenshots/overlay-completed.png" alt="Eyes rested card with a check mark" width="420"> | <img src="docs/screenshots/overlay-long.png" alt="Long break card with a step-away tip" width="420"> |
| **Full screen — takeover** | **Full screen — dim** |
| <img src="docs/screenshots/overlay-full-takeover.png" alt="Full screen takeover: full-bleed teal gradient with a large countdown ring and centered card content" width="420"> | <img src="docs/screenshots/overlay-full-dim.png" alt="Full screen dim: a dimmed desktop behind a larger centered countdown card" width="420"> |

<p align="center">
  <img src="docs/screenshots/settings-sounds.png" alt="EkPause Settings, Sounds tab, showing alert sound controls and grouped sound list" width="300">
  <img src="docs/screenshots/settings-breaks.png" alt="EkPause Settings, Breaks tab, showing interval, rest, long break, full screen takeover warning, and behavior controls" width="300">
  <img src="docs/screenshots/settings-general.png" alt="EkPause Settings, General tab, showing menu bar and startup controls" width="300">
</p>

## Requirements

- macOS 13 Ventura or later
- Downloading the release needs no build tools; building from source needs Xcode or Xcode Command
  Line Tools with Swift 5.9+ (Swift 6 works)
- No third-party packages, accounts, or network access

## How it works

### A cycle at a glance

1. **Countdown** — the menu bar shows the time until your next break (or just the eye icon).
2. **Heads-up** — 10 seconds before the break, a pill appears with **Now** and **Snooze**. The
   selected alert sound chimes.
3. **Rest** — a non-modal card counts down the rest (20 seconds by default) with a far-focus tip.
   You can drag it, **Skip**, **Snooze** once per cycle, or click it and press Esc (ignored for the
   first 1.5 seconds). With **Full screen — dim**, the active display is dimmed behind a larger
   centered card until the break ends, while clicks outside the card still reach your app. With
   **Full screen — takeover**, a full-bleed break covers the active display and holds clicks and
   keyboard until the break ends (Skip/Snooze and Esc work as usual unless strict mode is on;
   Cmd+Tab still switches apps). Both full-screen modes also cover long breaks.
4. **Rested** — the card shows “Eyes rested” for a moment and the selected alert sound chimes
   again to let you know the timer finished.

A skipped or snoozed break is logged as such; only completed rests count as done.

### Menu bar and Settings

- **Menu bar:** take a break now, pause/resume, restart this cycle, interval, rest duration,
  snooze, long-break cadence and length, away-reset threshold, strict mode, call/fullscreen
  suppression toggles, alert sounds on/off, grouped **Alert sound** submenu with previews and
  **Test sound**, **Show countdown**, **Open at Login**, today's stats, **Settings…** (⌘,), and
  **Quit EkPause** (⌘Q).
- **Settings → General:** menu-bar countdown, Open at Login, About/version.
- **Settings → Breaks:** interval, rest duration, snooze, long breaks, break card size (Compact,
  Standard, Large, Full screen — dim, Full screen — takeover, with a warning under the picker for
  the full-screen modes), away reset, strict mode, call and fullscreen suppression.
- **Settings → Sounds:** enable sounds, volume, and a keyboard-first 30-sound picker: ↑/↓ moves
  the highlight and previews after a brief settle, Space replays the highlighted sound, and a
  click or ↩/Enter selects and saves it. The previously selected sound keeps a small **Previous**
  tag, and each row has its own play button.

### Alert sounds

- **macOS built-in (14):** Tink, Glass (default), Ping, Pop, Purr, Hero, Submarine, Bottle, Blow,
  Funk, Basso, Sosumi, Frog, Morse. These are loaded from `/System/Library/Sounds` on your Mac and
  are not redistributed.
- **EkPause originals (16):** Aurora, Soft Bell, Harp, Kalimba, Marimba, Music Box, Daybreak,
  Sunrise, Singing Bowl, Wind Chimes, Triangle, Dewdrop, Bubble, Rise, Settle, Woodblock. These are
  generated deterministically by [`scripts/make-sounds.swift`](scripts/make-sounds.swift) and
  bundled as WAV files.

Use ↑/↓ to browse and hear a preview once the highlight settles, **Space** to replay the
highlighted sound, and **Return/Enter** or a click to choose it. Choosing saves the sound, turns
sounds on, and marks the prior choice with a small **Previous** tag in Settings. Scrubbing or
pressing a row's play button only previews — your saved sound stays unchanged until you choose.
Playback uses a retained `AVAudioPlayer` with explicit system/bundled file resolution, fallback
handling, and local logging.

### Defaults

| Setting | Default |
|---|---|
| Break interval (screen time) | 20 min |
| Rest duration | 20 s |
| Heads-up | 10 s |
| Snooze | 2 min, once per cycle (2/5/10) |
| Long break | every 4 cycles, 5 min |
| Natural-break reset | 5 min away / ~5 min locked |
| Strict mode | off |
| Pause while mic/camera in use | on |
| Pause in fullscreen media & presentations | on |
| Show countdown in menu bar | on |
| Play a sound | on |
| Alert sound | Glass |
| Sound volume | 100% |
| Break card size | Standard |
| Welcome card | shown once |

Settings and daily stats live in the `com.eyepause.app` defaults domain (the app bundle's standard
defaults; the raw SwiftPM binary uses the same ID as a named suite).

## Privacy, purpose limitation and permissions

EkPause collects **no data** and makes **no network requests**. Preferences and daily counts stay
in local `UserDefaults`; diagnostic messages go only to the local unified log. EkPause does not
request Screen Recording, Accessibility, microphone, or camera permissions and never records
audio, video, or screen contents. There is no updater code either: **View Releases on GitHub…**
simply opens the Releases page in your default browser when you choose it.

**Purpose limitation:** every system probe is gated by the feature that needs it. Camera,
microphone, and fullscreen checks only run when a break is imminent (about 10.5 seconds before),
showing its heads-up, or held/queued. Audio output is checked for the natural-break reset only
after idle reaches your away-reset threshold, and for a fullscreen browser only while that browser
is frontmost and playing audio. Results stay in memory and are never persisted.

**Least privilege by default:** no TCC permissions or usage descriptions, no entitlements or
temporary exceptions, no network/file-access capabilities, no helpers or launch agents, and
**Open at Login is off** until you enable it. Call and fullscreen suppression are **on** by
default. The app bundle ships an Apple privacy manifest (`PrivacyInfo.xcprivacy`) declaring no
tracking and no collected data, and CI runs [`scripts/check-privacy.sh`](scripts/check-privacy.sh)
to enforce these guarantees.

The app is not App Sandboxed because the sandbox blocks the CoreMediaIO device-running query used
for camera-in-use detection; the full rationale and signal-by-signal purpose table are in
[PRIVACY.md](PRIVACY.md).

## Known limitations

- **Screen sharing without mic/camera use** (for example sharing a window while muted with camera
  off) is not auto-detected — macOS exposes no public API for it. Use **Pause reminders** from the
  menu before presenting.
- **Fullscreen browser edge case:** with “Automatically hide and show the menu bar” enabled, a
  merely zoomed browser window can match the full screen bounds and look fullscreen to the public
  window-list API while that browser is playing audio. Other fullscreen browsers are only
  suppressed while that browser produces audio.
- **Capture exclusion is best-effort:** `NSWindow.sharingType = .none` is set on panels, but recent
  ScreenCaptureKit pipelines may ignore it. Call/video suppression is the primary safeguard.
- **Menu-bar item in fullscreen spaces:** macOS hides menu-bar extras while you are in another
  app's fullscreen space. Heads-up pills and break cards still appear above fullscreen apps.
- **Escape focus:** in the card modes (Compact, Standard, Large, Full screen — dim), Esc only
  applies after clicking the card. **Full screen — takeover** makes its panel key automatically,
  so Esc works after the 1.5-second grace without clicking (still disabled in strict mode).
  EkPause never installs a global keyboard grab.
- **Full-screen modes cover only the active display and include long breaks.** **Full screen —
  dim** is click-through and may visually cover notification banners; clicks and typing outside
  the card still go to the app behind. With Reduce Transparency enabled its backdrop is fully
  opaque, and Increase Contrast deepens the backdrop and raises text contrast in both full-screen
  modes. **Full screen — takeover** intentionally holds clicks and keyboard on the active display
  until the break ends (Skip/Snooze and Esc work as usual unless strict mode is on; Cmd+Tab still
  switches apps, and other displays remain usable). Standard remains the default and never covers
  the whole screen.
- **Overlay placement** follows the display containing the frontmost app's largest window, falling
  back to the pointer's display. If no display is attached, transient panels are skipped safely.
- **Audio detection** is per-process on macOS 14.4+ and falls back to default-output-device state on
  macOS 13.
- **Signing:** local builds are ad-hoc signed. Developer ID signing and notarization require the
  maintainer's Apple Developer credentials; see [docs/RELEASING.md](docs/RELEASING.md).

## Development

```sh
./scripts/test.sh                  # 122 tests (swift-testing; works with CommandLineTools only)
./scripts/check-privacy.sh         # privacy manifest, permissions, network/telemetry and defaults audit
./scripts/build-app.sh             # ad-hoc signed dist/EkPause.app
UNIVERSAL=1 ./scripts/build-app.sh # universal arm64 + x86_64 build
./scripts/install.sh               # build, install to /Applications, launch
./scripts/release.sh               # tests + universal build + zip + SHA-256 in dist/
swift scripts/make-sounds.swift Support/Sounds   # regenerate original alert tones
```

`scripts/test.sh` adds the swift-testing macro plugin path when running with Command Line Tools
only (plain `swift test` works on a full Xcode install).

### CLI flags

- `--version` — print version and build, then exit.
- `--help` — print usage, then exit.
- `--test-sound [Name]` — play any built-in or original sound (`Glass`, `Blow`, `Aurora`,
  `SoftBell`, `SingingBowl`, …) for 2 seconds, print whether playback started and stayed active,
  then exit.
- `--open-settings` — launch and open the Settings window.

Dev-only flags:

- `--preview` — show the rest card immediately and stay running.
- `--preview-completed` — show the “Eyes rested” state.
- `--preview-pill` — show the heads-up pill.
- `--render-preview <dir>` — render UI states (all card sizes/states, full-screen dim/takeover,
  pill, welcome, three Settings tabs) to PNGs offscreen; works without screen-recording permission.
- `--demo` — fast 8 s cycle, 3 s heads-up, 4 s rest for smoke-testing the live timer/window path.
  Prints one state line per second to stderr and logs alert-sound playback to the unified log.

Documentation screenshots can be regenerated deterministically without changing your own
preferences by passing launch overrides:

```sh
rm -rf /tmp/ekpause-preview
./dist/EkPause.app/Contents/MacOS/EkPause --render-preview /tmp/ekpause-preview \
  -alertSound Tink -previousAlertSound Glass -breakCardSize fullScreenTakeover
```

Settings tabs render at their real 600×700 size (`settings-*.png`), and the full-screen previews
are emitted at their exact 1280×800 docs size (`overlay-full-dim.png`,
`overlay-full-takeover.png`); copy the files you need into `docs/screenshots/` and keep
`site/assets/` in sync.

### Project layout

- `Sources/EkPauseCore/BreakEngine.swift` — pure time/state machine (unit-tested).
- `Sources/EkPauseCore/ProbePolicy.swift` — purpose-limited gating for optional system probes.
- `Sources/EkPauseCore/AlertSound.swift` — 30-sound catalog (system + bundled originals).
- `Sources/EkPause/` — AppKit status bar, SwiftUI cards/pill/welcome/Settings, SoundPlayer,
  SystemContext, AppSettings/AppInfo/LoginItem, stats.
- `Support/` — `Info.plist`, `PrivacyInfo.xcprivacy`, `AppIcon.icns`, and the 16 generated WAV
  tones in `Support/Sounds/`.
- `Tests/EkPauseCoreTests/` — engine, sound catalog, probe-policy, sound-picker, card-size, and
  overlay-layout test suites (122 cases).
- `scripts/` — test wrapper, privacy audit, app bundling, icon/sound generators, install, release.
- `docs/design.md` — design rationale and architecture notes.
- `docs/RELEASING.md` — maintainer release and notarization guide.
- `.github/` — CI/release workflows, Dependabot, issue templates, PR template.

## Contributing

Contributions are welcome! Read [CONTRIBUTING.md](CONTRIBUTING.md) for development setup, coding
guidelines, and the pull request checklist. By participating you agree to the
[Code of Conduct](CODE_OF_CONDUCT.md). Please report security issues privately as described in
[SECURITY.md](SECURITY.md).

## Support

EkPause is free and maintained in spare time. If it helps your eyes, the best ways to help are
starring or sharing the repository and reporting bugs with the issue templates. There is no paid
tier.

Release builds are ad-hoc signed because Apple notarization requires an annual $99 Apple
Developer Program membership; this is a volunteer MIT project. If GitHub Sponsors is enabled on
the repository later, any sponsorship will go toward that fee and will be linked here once active
(maintainer: enable Sponsors and add `.github/FUNDING.yml` with `github: harshdeepsinghin`).

## License and notices

EkPause is free and open-source software released under the [MIT License](LICENSE).
Copyright © 2026 Harshdeep Singh.

- [PRIVACY.md](PRIVACY.md) — privacy policy
- [SECURITY.md](SECURITY.md) — security policy and private reporting
- [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) — Apple system sounds, trademarks, and bundled
  original tones
- [CHANGELOG.md](CHANGELOG.md) — release history

**Medical disclaimer:** EkPause is a general wellness reminder, not a medical device, and is not
a substitute for professional eye care. If you experience eye pain, persistent strain, or vision
changes, consult a qualified eye-care professional.

EkPause is an independent project and is not affiliated with, sponsored by, or endorsed by Apple
Inc.
