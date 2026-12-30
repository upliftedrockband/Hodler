# Publishing Hodler on F-Droid

This document covers the Android release key, the version contract F-Droid reads,
the in-repo Fastlane metadata, and the `fdroiddata` submission.

App ID: `app.upliftedrockband.hodler` (changed from `app.assemnabill.hodler`; it
has never been published on F-Droid, so this is a new submission).

## Signing decision

Hodler uses **F-Droid signing** (strategy A in the original plan):

- F-Droid builds the APK from source and signs it with F-Droid's key.
- GitHub Releases are signed with the project's permanent release key.
- The two APKs therefore cannot update each other. Users switching channels must
  uninstall the old one first. Nothing is baked into the server: the portfolio
  lives in PostgreSQL, so a reinstall only means signing in again.
- F-Droid builds without `android/key.properties`; the Gradle fallback keeps the
  output path stable and fdroidserver re-signs the result.

If seamless GitHub ↔ F-Droid updates become a requirement, reproducible builds
(`Binaries` + `AllowedAPKSigningKeys`) are the only way to change this later,
and users would have to reinstall once at that point.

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

`Hodler.Mobile/pubspec.yaml` is the single source of truth:

```yaml
version: 1.1.0+2
#        ^     ^
#        |     Android versionCode (must increase on every release)
#        versionName
```

Release rules:

1. Bump `version: X.Y.Z+N` and add
   `fastlane/metadata/android/en-US/changelogs/N.txt`.
2. Merge to `dev`, test, then merge to `main`.
3. Push the `vX.Y.Z` tag on the release commit. The `Release` workflow builds
   the APK with the pubspec version and version code together with the desktop
   and Docker assets and publishes one complete GitHub Release.
4. Every release needs a new tag and version; never reuse a version that has
   already shipped.

`dev` builds keep their existing `vX.Y.Z-dev.<run number>` tag and use the run
number as version code, so development builds stay newer than the current stable
build on the same device. F-Droid ignores those tags.

F-Droid's update check reads `Hodler.Mobile/pubspec.yaml`:

```yaml
UpdateCheckMode: Tags ^v[0-9]+\.[0-9]+\.[0-9]+$
UpdateCheckData: Hodler.Mobile/pubspec.yaml|version:\s.+\+(\d+)|.|version:\s(.+)\+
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
└── changelogs/2.txt                 # named after the versionCode
```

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
`docs/fdroid/app.upliftedrockband.hodler.yml`. Replace `commit:` with the full
SHA of the tagged release (the commit must contain the Fastlane metadata), then:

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
   unquoted `CurrentVersion`); commit its output rather than reverting it.
   `lint` and `checkupdates` were clean for `1.1.0` / `2` with fdroidserver
   2.4.6, and `checkupdates` kept `CurrentVersion` at `1.1.0`.

4. Commit as `New App: app.upliftedrockband.hodler` and open a merge request.
   The first submission is
   <https://gitlab.com/fdroid/fdroiddata/-/merge_requests/60942>; a fork
   without project membership cannot attach the `New App` label through the
   API, so a maintainer applies it.
5. Answer reviewer questions about the self-hosted server, asset licenses and
   the Flutter build.
6. After merge, watch <https://monitor.f-droid.org/> for the build. The listing
   normally appears 24–48 hours after a successful build.

The recipe pins Flutter `3.44.7` through `srclibs` and relies on the
buildserver's default JDK 21 (Debian trixie). Gradle 8.11.1 / AGP 8.9.1 reject
JDK 25, so never point it at the JDK shipped with Android Studio. `ndk: r28c`
matches Flutter's default `ndkVersion` 28.2.13676358. The recipe removes the
.NET backend before the scanner runs; only `Hodler.Mobile` is built.

## 5. Verify the first release

- `flutter build apk --release` with `key.properties` present.
- `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`.
- `aapt2 dump badging ...` reports `app.upliftedrockband.hodler`,
  `versionCode='2'`, `versionName='1.1.0'`.
- Install on an Android 15/16 device, sign in to a self-hosted instance, open
  the dashboard, transactions, yearly performance and insights screens.
- After the F-Droid build, install from the F-Droid client and repeat the smoke
  test.

## 6. Assets and licensing

- `Hodler.Mobile/assets/ATTRIBUTION.md` records the hero photograph's author,
  source, license and modifications.
- `Hodler.Mobile/THIRD_PARTY_NOTICES.md` covers fonts, Flutter/Dart packages,
  artwork and brand marks.
- The hero photo is under the **Unsplash License**, not CC0/PD. The license
  permits free commercial and non-commercial use in applications, but it is not
  an FSF-approved license. If F-Droid asks for a stricter asset license, replace
  it with a CC0/public-domain image or an original render and update the
  attribution file.

## 7. After publication

- Point the README badge at the live F-Droid page (it currently targets the app
  ID before publication).
- Document that F-Droid and GitHub Releases are separate signing channels.
- Keep `changelogs/N.txt` and the pubspec version in step for every release;
  `AutoUpdateMode: Version` will open the next build automatically.
