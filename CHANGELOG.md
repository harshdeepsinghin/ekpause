# Changelog

All notable changes to EkPause are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.3.0] - 2026-12-27

### Added

- Value-first README and [`docs/INSTALL.md`](docs/INSTALL.md) install guide covering both the
  download + first-launch path and the source build; free static landing page in `site/` deployed
  with GitHub Pages.
- **View Releases on GitHub…** menu item and Settings About link: opens the Releases page in your
  default browser only when you choose it (no network code in the app; privacy audit updated to
  allowlist exactly that URL).
- Reworked first-run welcome card: explains the 20-20-20 loop, offers a try-break action using
  the configured rest length, and states "No permissions. No account. No network."
- Animated demo loop (heads-up pill → 20-second countdown → "Eyes rested") in the README and
  landing page, generated reproducibly by `scripts/make-demo-gif.sh` (dev-only, ffmpeg).
- Releasing runbook sections for a one-time release-notes refresh, GitHub Pages setup, and a
  notarization-if-funded checklist; README Support section.
- Keyboard-first sound picker in Settings → Sounds: ↑/↓ moves the highlight and auto-previews after
  a brief settle, Space replays the highlighted sound, and Return/Enter or a click selects and
  saves it (also turning sounds on). The previously selected sound keeps a small **Previous** tag,
  each row has a play button, and the redundant bottom Test button was removed.
- Break card sizes in Settings → Breaks: Compact, Standard (default, unchanged 440×320), Large,
  **Full screen — dim** (click-through dim backdrop with a larger centered card on the active
  display), and **Full screen — takeover** (full-bleed active-display break that holds clicks and
  keyboard until it ends; Skip/Snooze/Esc still work unless strict mode is on, and Cmd+Tab still
  switches apps). Both full-screen modes cover long breaks and observe display changes.
- New settings keys: `previousAlertSound` and `breakCardSize` (unknown values fall back to
  Standard); the menu and Settings now share the same alert-sound selection commit path.

### Changed

The Settings → Sounds picker is 240 pt tall so the whole tab (including keyboard hint and sound
status) fits the default 600×700 Settings window; the sound picker and Settings selection paths
now run on the tested `SoundPickerState`/`SoundPreferences` core logic, and `OverlayLayout` moved
to `EkPauseCore` with metric tests. Preview renders now emit `overlay-full-dim.png` and
`overlay-full-takeover.png` at a deterministic 1280×800; documentation screenshot commands with
launch overrides are in the README, and the sounds/breaks screenshots plus site assets were
regenerated at 600×700.

- `scripts/install.sh` hardened: checks macOS 13+ and Xcode Command Line Tools, supports
  `INSTALL_DIR` / `--no-launch`, replaces an existing install without leaving duplicate copies,
  quits a running app before replacing it, and prints the installed path/version. CI smoke-tests
  the installer.
- README front page restructured around the download and source paths, with a release-tag-pinned
  install command checked against the app version in CI.
- Generated release notes now include the value promise, download/install links, and the pinned
  source command.

## [1.2.2] - 2026-12-27

### Changed

- Refined the tagline’s English translation to
  **“are EkPause lele bhai”** *(come on, take EkPause bro)*.

## [1.2.1] - 2026-12-27

### Changed

- Tagline now includes its English translation in brackets:
  **“are EkPause lele bhai”** *(come on, take an EkPause, bro)*, in the README and welcome card.
- Removed the “formerly EyePause” note from the README.

## [1.2.0] - 2026-12-27

### Changed

- **Rebranded from EyePause to EkPause.** App bundle, executable, SwiftPM products, scripts,
  release archives (`EkPause-<version>.zip`), documentation, and GitHub links now use EkPause.
  The bundle identifier intentionally remains `com.eyepause.app` so existing preferences, daily
  stats, and login-item registration carry over.
- Adopted the tagline **“are EkPause lele bhai”** in the README and welcome card.
- Refreshed screenshots for the EkPause name and tagline.
- Updated supported version, issue templates, and release examples for 1.2.x.

## [1.1.1] - 2026-12-22

### Changed

- **Purpose-limited system probes:** camera, microphone, and fullscreen checks now run only when
  a break is imminent (about 10.5 seconds before), showing its heads-up, or held/queued. Audio
  output is checked for natural-break resets only after idle reaches the away-reset threshold,
  and for a fullscreen browser only while that browser is frontmost and playing audio. Probe
  results stay in memory and are never persisted. Added unit-tested `SystemProbe` policy in
  `EkPauseCore`.
- **Enforced privacy guarantees:** new `scripts/check-privacy.sh` (run in CI and before releases)
  verifies the privacy manifest, rejects permission usage descriptions, entitlements, and
  network/telemetry APIs, checks privacy-protective defaults, and asserts system probes are only
  called from the gated tick (the menu reuses the last gated result and never probes directly).
- Documented purpose limitation, least-privilege defaults, and the App Sandbox tradeoff in
  `PRIVACY.md` and `README.md`.

### Fixed

- Release `.sha256` files now contain only the archive file name, so checksums verify after
  download from any directory.

## [1.1.0] - 2026-12-22

### Added

- **Settings window** with General, Breaks, and Sounds tabs; changes apply live and persist.
- **30 selectable alert sounds**: 14 built-in macOS tones plus 16 original bundled tones (Aurora,
  Soft Bell, Harp, Kalimba, Marimba, Music Box, Daybreak, Sunrise, Singing Bowl, Wind Chimes,
  Triangle, Dewdrop, Bubble, Rise, Settle, Woodblock), grouped in Settings and the menu, with
  per-row preview, volume slider, and Test sound.
- **Rest-finished chime**: the chosen alert sound now plays when the break timer completes as well
  as at the heads-up and on manual break starts.
- **Long breaks** (default every 4th cycle, 5 minutes), configurable snooze, strict mode, optional
  menu-bar countdown, configurable away reset, and explicit **Restart this cycle**.
- **Open at Login** with macOS approval handling via `SMAppService`.
- **Diagnostics**: `--version`, `--help`, `--test-sound [Name]`, `--open-settings`, plus dev flags
  `--demo`, `--preview`, `--preview-completed`, `--preview-pill`, and `--render-preview <dir>`.
- **Release tooling**: universal (arm64 + x86_64) release builds, optional Developer ID hardened
  runtime signing and notarytool submission/stapling, zip + SHA-256 checksum.
- Open-source and compliance files: MIT license, privacy policy, Apple privacy manifest
  (`PrivacyInfo.xcprivacy`), third-party notices, security policy, contributing guide, code of
  conduct, changelog, issue/PR templates, GitHub Actions CI and release workflows.

### Changed

- Centralized product metadata in `AppInfo` and `LoginItem`.
- Expanded `Info.plist` metadata, copyright/license notice, single-instance guard, and encryption
  declaration.
- Alert sound catalog and bundled original tones are now part of the tested `EkPauseCore` module.
- Countdown counts real screen time; brief idle while reading or watching no longer freezes or
  resets it.

### Fixed

- **Sound playback reliability**: replaced fire-and-forget `NSSound(named: "Tink")` with a retained
  `AVAudioPlayer`, explicit system/bundled file resolution, fallback handling, and `os.Logger`
  diagnostics; manual breaks and completions now chime too.
- **Idle/audio behavior**: long idle resets only when no audio is playing; fullscreen browsers
  suppress breaks only while that browser outputs audio.
- **Lock/sleep behavior**: showing breaks are cancelled without being logged as completed; wake
  after an expired pause resets correctly.
- **Window behavior**: pill/welcome/card panel levels above fullscreen, no focus theft, safe
  handling when no display is attached, and modal/tick guards.

## [1.0.0] - 2026-12-20

### Added

- Initial release: native macOS menu-bar 20-20-20 eye-rest reminder with active screen-time
  countdown, 10-second heads-up pill, non-modal 440×320 rest card, snooze, pause, call/fullscreen
  suppression, lock/sleep/away handling, welcome card, daily stats, and unit-tested break engine.

[Unreleased]: https://github.com/harshdeepsinghin/ekpause/compare/v1.3.0...HEAD
[1.3.0]: https://github.com/harshdeepsinghin/ekpause/releases/tag/v1.3.0
[1.2.2]: https://github.com/harshdeepsinghin/ekpause/releases/tag/v1.2.2
[1.2.1]: https://github.com/harshdeepsinghin/ekpause/releases/tag/v1.2.1
[1.2.0]: https://github.com/harshdeepsinghin/ekpause/releases/tag/v1.2.0
[1.1.1]: https://github.com/harshdeepsinghin/ekpause/releases/tag/v1.1.1
[1.1.0]: https://github.com/harshdeepsinghin/ekpause/releases/tag/v1.1.0
[1.0.0]: https://github.com/harshdeepsinghin/ekpause/releases/tag/v1.0.0
