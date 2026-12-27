# Releasing EkPause

This guide is for maintainers cutting a new version.

## 1. Prepare the version

1. Update the version in:
   - `Support/Info.plist`: `CFBundleShortVersionString` (for example `1.2.0`) and
     `CFBundleVersion` (increment the integer build number).
   - `Sources/EkPause/AppInfo.swift`: the fallback `version` and `build` strings.
2. Move the relevant `CHANGELOG.md` entries from `Unreleased` into a new version section with the
   release date.
3. Update the release-tag-pinned install command in `README.md` and `site/index.html` to the new
   version (for example `--branch v1.2.3`). `./scripts/check-docs-sync.sh` (run in CI) fails if
   either literal does not match `Support/Info.plist` `CFBundleShortVersionString`.
4. Commit the changes to `main` and make sure CI is green.

## 2. Build and test locally

```sh
./scripts/test.sh
./scripts/release.sh
```

`scripts/release.sh` runs the tests, builds a universal app (Apple Silicon + Intel), creates:

- `dist/EkPause.app`
- `dist/EkPause-<version>.zip`
- `dist/EkPause-<version>.zip.sha256`

By default the app is **ad-hoc signed**, which is fine for local use and source builds. For a
build that other people can open without Gatekeeper warnings, sign with a Developer ID Application
certificate, enable hardened runtime, and notarize:

```sh
# One-time: store a notarytool keychain profile
xcrun notarytool store-credentials ekpause-notary \
  --apple-id "you@example.com" \
  --team-id "TEAMID" \
  --password "app-specific-password"

# Build, sign, notarize, staple, and archive
CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="ekpause-notary" \
./scripts/release.sh
```

Verify the result:

```sh
codesign --verify --deep --strict --verbose=2 dist/EkPause.app
spctl --assess --type execute --verbose=2 dist/EkPause.app
( cd dist && shasum -a 256 -c "EkPause-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' ../Support/Info.plist).zip.sha256" )
```

## 3. Tag and publish

The tag must match the `Info.plist` version (`v1.2.0` for version `1.2.0`):

```sh
git tag -a v1.2.0 -m "EkPause 1.2.0"
git push origin main
git push origin v1.2.0
```

Pushing a `v*` tag triggers `.github/workflows/release.yml`, which:

1. Runs the test suite.
2. Builds the universal ad-hoc signed archive with `scripts/release.sh`.
3. Verifies the signature, both architectures, and the SHA-256 checksum.
4. Creates a GitHub Release with the zip and checksum attached.

If you have a Developer ID certificate, you can also upload a signed and notarized archive built
locally to the same release:

```sh
gh release upload v1.2.0 dist/EkPause-1.2.0.zip dist/EkPause-1.2.0.zip.sha256 --clobber
```

## 4. Post-release checks

- Open the GitHub Release and confirm the zip, `.sha256`, and the new release-note copy (promise,
  download/install links, pinned source command) are present.
- Download the zip on a clean Mac and check:
  - The app launches (or Gatekeeper instructions in `docs/INSTALL.md` are accurate if ad-hoc signed).
  - `EkPause --version` matches the release.
  - Settings → Sounds previews both a macOS tone and an EkPause original tone.
  - `PrivacyInfo.xcprivacy` is present in `EkPause.app/Contents/Resources/`.
- Update the `[Unreleased]` compare link in `CHANGELOG.md` if needed.

## 5. One-time update of the current latest release notes

The new release-note template applies automatically to future tags. To refresh the **current**
latest release right after merging this documentation change (without cutting a new tag), edit
that release's body once; leave older releases untouched:

```sh
# Build release-notes.md using the same copy as the release workflow, with the current tag/version
gh release edit <current-tag> --notes-file release-notes.md
```

## 6. Enable GitHub Pages (once)

The static site in `site/` deploys through `.github/workflows/pages.yml`. In the repository
settings, open **Pages → Build and deployment → Source** and choose **GitHub Actions**. The site
is then published at `https://github.com/harshdeepsinghin/ekpause` Pages URL
(`https://harshdeepsinghin.github.io/ekpause/`). Only `site/` is uploaded as the artifact;
internal notes are not part of the site.

## 7. If notarization is funded

Nothing here is required today; release builds stay ad-hoc signed. If the project ever receives
sponsorship or a Developer ID, this is the short checklist:

- Enroll in the Apple Developer Program (annual fee, currently $99/year) and create a
  **Developer ID Application** certificate.
- Add CI secrets for the certificate (base64 `.p12` + password) and notarization credentials
  (App Store Connect API key or notarytool profile). Map them to the existing
  `CODESIGN_IDENTITY` and `NOTARY_PROFILE` variables consumed by `scripts/release.sh`; update
  `.github/workflows/release.yml` to pass them and import the certificate in the runner keychain.
- Verify `codesign --verify --deep --strict`, `spctl --assess` and `xcrun stapler validate`; update
  the release-notes signing sentence and `README.md`/`docs/INSTALL.md` (no more Open Anyway step).
- Once the app is signed and notarized, submit the official Homebrew cask (`brew install --cask
  ekpause`). Homebrew disables casks that fail Gatekeeper and removed `--no-quarantine` for all
  taps (including custom taps), so notarization is a prerequisite — see
  <https://github.com/Homebrew/brew/issues/20755>. Then remove the "Why isn't it notarized?"
  caveats from `README.md`, `docs/INSTALL.md` and `site/index.html`.
