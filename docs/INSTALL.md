# Installing EkPause

EkPause is a free, open-source macOS menu-bar app (macOS 13 Ventura or later). There are two ways
to install it. Both give you the same app.

## Download the app (most people)

1. Open the [latest release](https://github.com/harshdeepsinghin/ekpause/releases/latest).
2. Download `EkPause-<version>.zip` and `EkPause-<version>.zip.sha256`.
3. In Terminal, from your Downloads folder, verify the archive:
   ```sh
   shasum -a 256 -c EkPause-<version>.zip.sha256
   ```
   You should see `EkPause-<version>.zip: OK`.
4. Unzip `EkPause-<version>.zip` (double-click it in Finder) and move `EkPause.app` to
   `/Applications`.
5. Open `EkPause.app`. Look for the **eye icon** in the menu bar — EkPause has no Dock icon.

## First launch (not notarized yet)

Release builds are **ad-hoc signed and not notarized**, because Apple notarization requires a paid
Apple Developer Program membership ($99/year) and EkPause is a volunteer MIT project. macOS
therefore asks you to approve the app once. This is expected for an un-notarized open-source app;
the SHA-256 checksum above lets you verify you downloaded the exact archive published in the
release.

- **macOS 13 or 14:** right-click (or Control-click) `EkPause.app` in Finder and choose **Open**,
  then confirm **Open** in the dialog.
- **macOS 15 or later:** try to open the app once, then go to **System Settings → Privacy &
  Security** and click **Open Anyway** next to the EkPause notice.

If you prefer Terminal and have already verified the checksum, this one command is equivalent to
**Open Anyway** (it removes the download quarantine flag):

```sh
xattr -d com.apple.quarantine /Applications/EkPause.app
```

Prefer to avoid Gatekeeper entirely? Build from source below — a locally built app is not
quarantined and opens without that prompt.

## Build from source (for developers)

You need Xcode Command Line Tools (`xcode-select --install`) with Swift 5.9 or later. Then run:

```sh
git clone --depth 1 --branch v1.3.0 https://github.com/harshdeepsinghin/ekpause.git && cd ekpause && ./scripts/install.sh
```

`install.sh` checks your macOS version and tools, builds a release app for your Mac, installs
`EkPause.app` (by default to `/Applications`, or `~/Applications` if needed), and launches it.
The cloned folder (and its `.build/` directory) can be deleted after installing.

To update later:

```sh
rm -rf ekpause
# then run the current install command from the README / release notes again
```

Or, if you kept the clone:

```sh
cd ekpause
git fetch --tags
git checkout vX.Y.Z
./scripts/install.sh
```

To build without installing (for development):

```sh
./scripts/build-app.sh             # dist/EkPause.app (host architecture)
UNIVERSAL=1 ./scripts/build-app.sh # universal app (Apple Silicon + Intel)
```

More developer details are in [CONTRIBUTING.md](../CONTRIBUTING.md) and the main
[README](../README.md).

## Links

- [Latest release](https://github.com/harshdeepsinghin/ekpause/releases/latest)
- [README](../README.md)
- [Privacy policy](../PRIVACY.md)
- [Security policy](../SECURITY.md)
