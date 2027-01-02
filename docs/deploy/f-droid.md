# Publishing Hodler on F-Droid

This document covers the Android release key, the version contract F-Droid reads,
the in-repo Fastlane metadata, and the `fdroiddata` submission.

App ID: `app.upliftedrockband.hodler` (changed from `app.assemnabill.hodler`; it
has never been published on F-Droid, so this is a new submission).

## Signing decision

Hodler uses **reproducible builds** with the project's single release key:

- GitHub Releases publish the universal APK and the three split-per-ABI APKs,
  all signed with the permanent release key.
- Each F-Droid `Builds` entry has a `binary:` URL pointing at the matching
  split APK in the GitHub Release, and `AllowedAPKSigningKeys` pins the public
  SHA-256 fingerprint of the release certificate.
- F-Droid rebuilds each ABI from source and compares its unsigned rebuild with
  the downloaded upstream APK. Only when they match apart from the signature
  does F-Droid publish the APK carrying the release signature. If a build is
  not reproducible, F-Droid skips that version; it does not fall back to
  signing with its own key.
- Users can therefore switch between the GitHub and F-Droid builds without
  uninstalling, and the release key remains the single trust anchor for both.

`AllowedAPKSigningKeys` is the public certificate fingerprint, not a secret:

```bash
apksigner verify --print-certs hodler-v1.2.6.apk
# lowercase hex of "certificate SHA-256 digest:"
# 0221148ac8c14d8c84353b2cad8a2fa2590831dfbcae902e5cf8168a3985caa5
```

**Keep the release keystore backed up offline.** GitHub Actions secrets are
not a backup. Losing the keystore, alias or password prevents signing updates
that existing GitHub and F-Droid installations can accept, forcing a new key
and reinstall; leaking it allows an attacker to sign malicious updates. Store
an encrypted copy of the keystore and credentials separately from the GitHub
repository; if the key ever rotates, update `AllowedAPKSigningKeys` (and
`EXPECTED_CERT_SHA256` in `.github/workflows/release-apk.yml`).

F-Droid still builds without `android/key.properties`; the Gradle debug
fallback only keeps the output path stable while F-Droid verifies its rebuild,
and fdroidserver strips those signatures before copying the upstream
signature.

## 1. Release keystore

Create the key once, back it up offline, and never commit it:

```bash
keytool -genkeypair -v \
  -keystore hodler-release.jks \
  -alias hodler \
  -keyalg RSA -keysize 4096 -validity 10000
```

> **PKCS12 keeps one password.** Modern `keytool` defaults to `-storetype
> PKCS12`, where the key password *must equal* the store password and a
> different `-keypass` is silently ignored. Set `ANDROID_KEY_PASSWORD` to the
> store password, or generate with `-storetype JKS -keypass <pw>`. A mismatch
> shows up in CI as `Failed to read key ... Get Key failed: Given final block
> not properly padded` on `:app:packageRelease`, after the keystore itself has
> already opened successfully.

Store it in the repository's GitHub Actions secrets:

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 hodler-release.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | keystore password |
| `ANDROID_KEY_ALIAS` | `hodler` |
| `ANDROID_KEY_PASSWORD` | key password |

The release workflow decodes the keystore into `android/app/release.jks`, writes
`android/key.properties`, and refuses to publish when `ANDROID_KEYSTORE_BASE64`
is missing. Both files are gitignored.

Local release builds can use the same file:

```properties
# Hodler.Mobile/android/key.properties
storePassword=...
keyPassword=...
keyAlias=hodler
storeFile=/absolute/path/to/hodler-release.jks
```

## 2. Version contract

`Hodler.Mobile/pubspec.yaml` is the single source of truth for the base version:

```yaml
version: 1.2.6+10
#        ^^^^^ ^
#        |     base Android versionCode N (must increase on every release)
#        versionName
```

F-Droid builds **split-per-ABI** APKs, which need a distinct versionCode per
architecture. `Hodler.Mobile/android/app/build.gradle` overrides Flutter's
default `*1000 + ABI` scheme with:

| APK | Gradle `--target-platform` | Version code |
| --- | --- | --- |
| `app-armeabi-v7a-release.apk` | `android-arm` | `N * 10 + 1` |
| `app-arm64-v8a-release.apk` | `android-arm64` | `N * 10 + 2` |
| `app-x86_64-release.apk` | `android-x64` | `N * 10 + 3` |
| universal `app-release.apk` | no ABI filter | `N` (unchanged) |

With `1.2.6+10` the split builds get version codes `101`, `102` and `103`; a
universal APK keeps `10`.

Release rules:

1. Bump `version: X.Y.Z+N` and add one changelog per split version code:
   `fastlane/metadata/android/en-US/changelogs/<N*10+1>.txt`,
   `<N*10+2>.txt` and `<N*10+3>.txt` (for base `10`: `101.txt`, `102.txt`,
   `103.txt`; reuse the same text for all three).
2. Merge to `dev`, test, then merge to `main`.
3. Push the `vX.Y.Z` tag on the release commit. The `Release` workflow builds
   the universal APK plus the three signed split-per-ABI APKs with the pubspec
   version and version codes together with the desktop and Docker assets, and
   publishes one complete GitHub Release. The split assets are named
   `hodler-vX.Y.Z-armeabi-v7a.apk`, `hodler-vX.Y.Z-arm64-v8a.apk` and
   `hodler-vX.Y.Z-x86_64.apk`.
4. Every release needs a new tag and version; never reuse a version that has
   already shipped. Do not update the F-Droid `binary:` metadata until the
   matching split assets are present on the GitHub Release.

`dev` builds keep their existing `vX.Y.Z-dev.<run number>` tag and use the run
number as version code for universal APKs, so development builds stay newer
than the current stable build on the same device. F-Droid ignores those tags.

F-Droid's update check reads the base `N` from `Hodler.Mobile/pubspec.yaml` and
applies the same mapping through `VercodeOperation`:

```yaml
UpdateCheckMode: Tags ^v[0-9]+\.[0-9]+\.[0-9]+$
UpdateCheckData: Hodler.Mobile/pubspec.yaml|version:\s.+\+(\d+)|.|version:\s(.+)\+
VercodeOperation:
  - '%c * 10 + 1'
  - '%c * 10 + 2'
  - '%c * 10 + 3'
```

Old tags `v1.0.0` and `v1.0.1` point at the pre-rename code. Starting at
`1.1.0+2` keeps the version code above them, and the tag regex excludes the
`-dev.*` tags.

## 3. Store metadata in this repository

F-Droid reads the Fastlane layout from the release tag's tree:

```
Hodler.Mobile/fastlane/metadata/android/en-US/
├── title.txt
├── short_description.txt
├── full_description.txt
├── images/
│   ├── icon.png                     # 512×512
│   ├── featureGraphic.png           # 1024×500
│   └── phoneScreenshots/1..4.png
├── changelogs/101.txt                # armeabi-v7a split versionCode
├── changelogs/102.txt                # arm64-v8a split versionCode
└── changelogs/103.txt                # x86_64 split versionCode
```

- Changelog files are named after the versionCode F-Droid actually builds. With
  the split scheme that is three files per release, `N*10+1`, `N*10+2` and
  `N*10+3` (currently `101`, `102`, `103` for `1.2.6+10`). Duplicate the same text
  into all three; F-Droid reads the file matching each split build's code.
- Text limits: title 50, short description 80 (no trailing period), full
  description 4000, changelog 500 characters.
- The icon and feature graphic are generated from `assets/logo/`; the phone
  screenshots are copies of `docs/Screenshots/Hodler_*_Mobile.png`.
- The full description must state that the app is a client for a user-supplied,
  self-hostable Hodler server. This is what keeps the submission out of the
  `TetheredNet` anti-feature.
- Add locales (`de`, `es`, `ar`, `fa`) later by copying the `en-US` text files;
  F-Droid falls back to `en-US`.

## 4. Submit to fdroiddata

The ready-to-edit metadata lives at
`docs/fdroid/app.upliftedrockband.hodler.yml`. It follows F-Droid's
`templates/build-flutter.yml` and has three `Builds` entries, one per ABI
(`armeabi-v7a`, `arm64-v8a`, `x86_64`) at version codes `N*10+1`, `N*10+2` and
`N*10+3`. Each entry carries a `binary:` URL to the matching GitHub Release
split APK, and `AllowedAPKSigningKeys` pins the release certificate. Replace the
`commit:` in every build entry with the full SHA of the tagged release (the
commit must contain the Fastlane metadata, the matching pubspec version, the
Gradle split versionCode override and, for releases before this workflow, the
split binaries), then:

1. Fork <https://gitlab.com/fdroid/fdroiddata> and clone it.
2. Copy `docs/fdroid/app.upliftedrockband.hodler.yml` to
   `metadata/app.upliftedrockband.hodler.yml`.
3. Run the F-Droid tools and fix anything they report:

   ```bash
   fdroid readmeta
   fdroid rewritemeta app.upliftedrockband.hodler
   fdroid lint app.upliftedrockband.hodler
   fdroid checkupdates app.upliftedrockband.hodler
   fdroid build --server app.upliftedrockband.hodler
   ```

   `checkupdates` normalizes the file (blank lines, key order, `AutoName`,
   unquoted `CurrentVersion`) and expands `VercodeOperation` to the three split
   version codes `101`, `102`, `103`; commit its output rather than reverting it.
   The recipe must stay ordered lowest code first (`101` arm, `102` arm64, `103`
   x64) because `checkupdates` clones the last builds in code order. The
   reference recipe was checked for `1.2.6` / `103`.

4. Commit as `New App: app.upliftedrockband.hodler` and open a merge request.
   The first submission is
   <https://gitlab.com/fdroid/fdroiddata/-/merge_requests/60942>; a fork
   without project membership cannot attach the `New App` label through the
   API, so a maintainer applies it.
5. Answer reviewer questions about the self-hosted server, asset licenses and
   the Flutter build.
6. After merge, watch <https://monitor.f-droid.org/> for the build. The listing
   normally appears 24–48 hours after a successful build.

The recipe follows the Flutter template's srclibs workflow: `srclibs:
flutter@stable` with `prebuild` extracting `flutter-version` from
`.github/workflows/release-apk.yml` (currently `3.44.7`) and checking out that
revision before `pub get`. It relies on the buildserver's default JDK 21
(Debian trixie). Gradle 8.11.1 / AGP 8.9.1 reject JDK 25, so never point it at
the JDK shipped with Android Studio. `ndk: r28c` matches Flutter's default
`ndkVersion` 28.2.13676358. The recipe removes the .NET backend and unused
desktop/web platform directories before the scanner runs, then builds only
`Hodler.Mobile` for the selected ABI with `--split-per-abi
--target-platform=...` and publishes the matching `app-<abi>-release.apk`.

The pub cache lives at `Hodler.Mobile/.pub-cache` (and `scandelete` points at
that path), not at the monorepo root. The scanner only accepts a dependency's
`pubspec.yaml` when an ancestor directory contains `pubspec.lock`; with the
cache outside `Hodler.Mobile` it deleted the plugins' pubspec files, and
Flutter then built an APK with no plugin registrations. Keep the cache inside
the app directory so the scanner finds `Hodler.Mobile/pubspec.lock`.

Reproducible verification requires the GitHub split builds and the F-Droid
recipe to use the same Flutter version, NDK, JDK 21, workspace path
(`/home/runner/work/Hodler/Hodler`), `PUB_CACHE` path and `flutter build apk
--release --split-per-abi --target-platform=...` command. Both sides already
use that workspace path and pub cache location; when a toolchain path changes,
compare a downloaded split APK with the F-Droid rebuild using `diffoscope` and
`apksigcopier` (or the F-Droid pipeline log) and align the two before
publishing.

## 5. Verify a release

- Universal build: `flutter build apk --release` with `key.properties` present
  produces `app-release.apk` with the base versionCode `N` (`10` for `1.2.6+10`).
- Split builds: `flutter build apk --release --split-per-abi` produces
  `app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk` and
  `app-x86_64-release.apk`; the release workflow publishes the signed copies as
  `hodler-vX.Y.Z-armeabi-v7a.apk`, `hodler-vX.Y.Z-arm64-v8a.apk` and
  `hodler-vX.Y.Z-x86_64.apk`.
- `apksigner verify --print-certs` on each APK matches
  `AllowedAPKSigningKeys` (`0221148a...85caa5`).
- `aapt2 dump badging ...` reports `app.upliftedrockband.hodler`,
  `versionName='1.2.6'`, and `versionCode='10'` for the universal APK or
  `versionCode='101'`/`'102'`/`'103'` for the three split APKs respectively.
- The F-Droid pipeline reports that the rebuilt APK matches the supplied
  binary and that the supplied reference binary has an allowed signer.
- Install on an Android 15/16 device, sign in to a self-hosted instance, open
  the dashboard, transactions, yearly performance and insights screens.
- After the F-Droid build, install from the F-Droid client and repeat the smoke
  test.

## 6. Assets and licensing

- `Hodler.Mobile/assets/ATTRIBUTION.md` records the origin, license and changes
  of the landing hero artwork and the bundled brand marks.
- `Hodler.Mobile/THIRD_PARTY_NOTICES.md` covers fonts, Flutter/Dart packages,
  artwork and brand marks.
- The landing hero is `assets/images/landing/hero-3d.png`, an original
  generated glass-coin render made for Hodler and distributed under
  AGPL-3.0-only; no third-party stock photograph is bundled.

## 7. After publication

- Point the README badge at the live F-Droid page (it currently targets the app
  ID before publication).
- Keep the release keystore backup current and offline; it signs both the
  GitHub and F-Droid builds.
- Keep the split changelog files (`changelogs/N*10+1.txt`, `N*10+2.txt`,
  `N*10+3.txt`) and the pubspec version in step for every release;
  `AutoUpdateMode: Version` will open the next builds automatically, and each
  copied build keeps its `binary:` URL with `%v` expanded to the release
  version.
