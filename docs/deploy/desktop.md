# Desktop releases

Hodler ships native Flutter desktop apps for Windows, Linux and macOS. Every
release has two editions built from the same client code:

| Edition | What it includes | Use when |
| --- | --- | --- |
| **All-in-One** (`aio`) | Flutter client + self-contained Hodler API + private PostgreSQL | You want Hodler on one laptop without Docker or a server. |
| **Desktop Client** (`client`) | Flutter client only | You already host a Hodler server and want a desktop client for it. |

The Desktop Client keeps the normal server-selection screen. All-in-One starts
its bundled PostgreSQL and API on loopback (`127.0.0.1`), runs the existing
startup migrations/price seed, binds the client to that API, and skips server
selection. From then on the first local account becomes the administrator and
sign-up closes (`FirstUserOnly`), matching the packaged self-hosted templates.

## Supported targets and artifacts

Release assets use deterministic names so the in-app updater can find them;
keep `desktopReleaseAssetName` in
`Hodler.Mobile/lib/core/desktop/desktop_release_info.dart` and the packaging
scripts in sync.

| Target | All-in-One asset | Desktop Client asset |
| --- | --- | --- |
| Windows x64 | `hodler-aio-windows-x64-setup.exe` | `hodler-client-windows-x64-setup.exe` |
| Windows ARM64 | `hodler-aio-windows-arm64-setup.exe` | `hodler-client-windows-arm64-setup.exe` |
| Linux x64 | `hodler-aio-linux-x64.deb` / `.AppImage` | `hodler-client-linux-x64.deb` / `.AppImage` |
| macOS arm64 | `hodler-aio-macos-arm64.dmg` | `hodler-client-macos-arm64.dmg` |
| macOS x64 | `hodler-aio-macos-x64.dmg` | `hodler-client-macos-x64.dmg` |

The release also publishes `SHA256SUMS.txt`; the updater verifies the selected
asset against that checksum before installing it.

## Local data and lifecycle

All-in-One keeps mutable state under the per-user data directory:

- Windows: `%LOCALAPPDATA%\Hodler`
- macOS: `~/Library/Application Support/Hodler`
- Linux: `${XDG_DATA_HOME:-~/.local/share}/hodler`

Inside it:

- `db/data/` — the private PostgreSQL cluster (initialized once with a random
  password in `secrets/db-password`).
- `secrets/` — generated database password, JWT signing key and exchange API
  encryption key (`HODLER_SECRETS_DIR`). Back this up with the database.
- `logs/` — `api.log`, `postgres.log`, `initdb.log`.
- `updates/` — downloaded update packages during an upgrade.
- `app.lock` — single-instance lock held while the local stack is running.

The API listens only on a free loopback port with `ASPNETCORE_ENVIRONMENT=Production`,
Redis disabled (the API uses its in-memory cache), and Swagger disabled. The
supervisor stops the API and PostgreSQL cleanly on window close or termination;
the data directory is separate from the install directory, so uninstalling the
app leaves the portfolio intact unless the user removes the data directory
manually.

Clean shutdown is handled by `LocalServerController`
(`Hodler.Mobile/lib/core/desktop/local_server_controller.dart`); a headless
smoke test lives at `Hodler.Mobile/tool/desktop/smoke_server.dart` and runs
against the staged backend/PostgreSQL before packaging.

## Building a release

Prerequisites: Flutter 3.44.7, .NET SDK 10.0.203 (or compatible 10.0 feature
band), Python 3, and the platform toolchain (Visual Studio C++ + Inno Setup on
Windows; clang/CMake/Ninja/GTK3/libsecret-1 on Linux; Xcode on macOS).

```bash
# Linux (from the repository root)
tools/desktop/package_linux.sh aio x64
tools/desktop/package_linux.sh client x64

# macOS (run on a matching runner/host)
tools/desktop/package_macos.sh aio arm64
tools/desktop/package_macos.sh client x64

# Windows (PowerShell, on a matching runner/host)
powershell -File tools/desktop/package_windows.ps1 -Variant aio -Arch x64
```

Packages write to `build/desktop-<os>/` by default; set `DESKTOP_OUT_DIR` to
override. Linux packages are built on Ubuntu 24.04 so the bundled PostgreSQL
libraries (glibc 2.36+) match modern distributions; older distributions need a
compatible build.

The All-in-One scripts stage:

1. the Flutter desktop bundle (`lib/main_desktop.dart`, with
   `--dart-define=HODLER_DESKTOP_VARIANT=all_in_one`),
2. `Hodler.ApiService` published self-contained for the target RID
   (`tools/desktop/stage_backend.py`),
3. portable PostgreSQL 17.12.0 binaries from
   [theseus-rs/postgresql-binaries](https://github.com/theseus-rs/postgresql-binaries)
   (`tools/desktop/stage_postgres.py`, checksum-verified, PostgreSQL License;
   notices are staged beside the binaries).

The desktop entrypoint is `Hodler.Mobile/lib/main_desktop.dart`; the normal
`main.dart` remains the Android/web entrypoint. Platform runners live under
`Hodler.Mobile/{windows,linux,macos}`. macOS uses a non-sandboxed entitlement
so the All-in-One helper processes can run; ad-hoc signing is used while no
Developer ID certificate exists.

## Updates and signing

Desktop builds check GitHub Releases (`releases/latest`) on startup and from
**Settings → Updates**. When a newer stable version exists, an in-app banner
shows an **Upgrade** button. Tapping it downloads the matching edition + OS +
architecture asset, verifies `SHA256SUMS.txt`, stops local services for
All-in-One, launches a detached helper that waits for the app to exit, installs
and relaunches:

- Windows: Inno Setup silent installer.
- macOS: mounts the `.dmg` and swaps the `.app` bundle.
- Linux AppImage: replaces the AppImage in place.
- Linux `.deb`: hands the package to `pkexec apt-get install`.

The first release is unsigned: Windows SmartScreen and macOS Gatekeeper will
warn on first install, and macOS users need the usual Open confirmation.
Code-signing/notarization secrets are not required to build; the workflow is
structured so they can be added later without changing the updater contract.
`SHA256SUMS.txt` is a transport/corruption check, not a substitute for a code
signature once certificates are configured.

## CI

A stable `v*.*.*` tag triggers `.github/workflows/release.yml`, which calls the
desktop, APK and Docker release workflows together. `release-desktop.yml`
builds the matrix of both editions on Windows x64/ARM64, Linux x64 and macOS
arm64/x64, runs the All-in-One smoke test against real bundled PostgreSQL + API
and packages each asset. The final publish job downloads every artifact,
verifies the complete platform/asset set, generates `SHA256SUMS.txt`, uploads
the assets to a draft GitHub Release and only then publishes it, so an
incomplete release can never go live.

A manual `Release Desktop` dispatch rebuilds desktop packages for an **existing**
release only (it refuses to create a new partial release).
