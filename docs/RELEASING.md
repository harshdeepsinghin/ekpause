# Releasing EkPause

This guide is for maintainers cutting a new version.

## 1. Prepare the version

1. Update the version in:
   - `Support/Info.plist`: `CFBundleShortVersionString` (for example `1.2.0`) and
     `CFBundleVersion` (increment the integer build number).
   - `Sources/EkPause/AppInfo.swift`: the fallback `version` and `build` strings.
2. Move the relevant `CHANGELOG.md` entries from `Unreleased` into a new version section with the
   release date.
3. Commit the changes to `main` and make sure CI is green.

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

- Open the GitHub Release and confirm the zip and `.sha256` are attached.
- Download the zip on a clean Mac and check:
  - The app launches (or Gatekeeper instructions are accurate if ad-hoc signed).
  - `EkPause --version` matches the release.
  - Settings → Sounds previews both a macOS tone and an EkPause original tone.
  - `PrivacyInfo.xcprivacy` is present in `EkPause.app/Contents/Resources/`.
- Update the `[Unreleased]` compare link in `CHANGELOG.md` if needed.
