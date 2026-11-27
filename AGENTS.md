# AGENTS.md

Hodler is a Flutter app (Android + web) for Bitcoin portfolio tracking. The .NET backend is **not** in this repo: the app talks to a user-supplied API URL (stored in secure storage) over REST, plus a SignalR `priceCatalogHub`.

## Commands

```bash
flutter pub get
flutter test                                    # all tests, ~1s
flutter test test/settings_bloc_test.dart       # one file
flutter test test/settings_bloc_test.dart --plain-name "LoadSettings emits SettingsLoaded on success"
flutter analyze                                 # not clean, see below
flutter gen-l10n                                # after editing lib/l10n/*.arb
flutter run -d chrome                           # web; or `flutter run` for a device/emulator
flutter build apk --release
flutter build web --release --base-href "/" --pwa-strategy offline-first
```

- CI (`.github/workflows/flutter.yml`) only runs `flutter test`, using Flutter **3.44.7**. The same version is used in `Dockerfile` (installed from the official release archive) and `.github/workflows/release-apk.yml`; keep all three in sync with your local SDK, since API signatures differ between versions (e.g. `ExpansionTile.expandedAlignment` is `Alignment?` on 3.35.x but `AlignmentGeometry?` on 3.44.x). `flutter analyze` currently reports ~31 warnings/infos in existing code, so a non-empty analyzer is not proof you broke something; fix issues in files you touch.
- There is no backend or fixture server in the repo. After launch, the server-selection screen asks for the API URL; most screens need a live API.
- Tests use plain `flutter_test` with hand-written fake services (no mockito/mocktail; no integration tests).

## Architecture

- Feature-first layout: `lib/features/<feature>/{application,data,domain,presentation}`. State management is `flutter_bloc` only.
- Services and blocs are registered with GetIt in `lib/core/utils/dependency_injection.dart`; register new ones there (`main()` calls `registerServices()` before `runApp`).
- `Dio` is a singleton whose `baseUrl` is read once from secure storage at startup; `ServerBloc` rewrites `dio.options.baseUrl` when the user changes servers. Build SignalR URLs with `ServerBloc.buildHubUrl(...)`.
- Navigation is imperative (`Navigator.push`) from `MaterialApp(home: AppWrapper)`; there are no named routes and no `go_router`. `AppWrapper` gates server selection → auth → dashboard.
- Service methods return dartz `Either<T, String>` with **`Left` = success and `Right` = error**, inverted from the usual dartz convention. Error strings are often l10n keys (e.g. `failedToLoadAccountSettings`). Match this in new services/blocs.
- DTOs/models have hand-written `fromJson`/`toJson`; there is no `build_runner`, `json_serializable`, `freezed`, or other codegen besides l10n.
- Platform-specific code uses conditional imports (`if (dart.library.html) ...`): see `core/utils/file_downloader.dart`, `features/auth/presentation/widgets/credential_fields.dart`, and `core/utils/path_provider_stub.dart`. Don't import web-only libraries in shared code.
- Styling uses `AppThemes` and `ThemeExtension` tokens (`context.spacing`, `context.radii`, `context.sizes`, `context.insets`) plus `GlassCard`; light and dark themes both exist. `design-system/hodler/MASTER.md` is a generated generic reference — trust `lib/core/utils/theme.dart` and `lib/core/theme/app_theme_extensions.dart` for actual colors/tokens (Bitcoin orange + glassmorphism). `DESIGN.md` records that system in prose; update it when tokens change.
- Inter and JetBrains Mono are bundled in `assets/fonts` and declared under `fonts:` in `pubspec.yaml`. Do not reintroduce `google_fonts`: it fetches from `fonts.gstatic.com` at runtime, which breaks offline and self-hosted use.

## Localization

- User-facing strings go through `AppLocalizations.of(context)!`.
- Locales: `en` (template), `de`, `es`, `fa`, `ar`. Add keys to `lib/l10n/app_en.arb` **and all four other ARBs**, then run `flutter gen-l10n`.
- Generated `lib/l10n/app_localizations*.dart` files are committed; commit regenerated output. `gen-l10n` currently warns about 21 untranslated keys each in `es` and `fa` — pre-existing, not caused by your change.

## Repo gotchas

- `pubspec.lock` is tracked even though `.gitignore` lists it; keep it updated and commit changes.
- `.opencode/` and `.agentbridge/` are gitignored local tooling; don't commit them. Flutter workflow skills are installed under `.opencode/skills/`.
- `release-apk.yml` runs on pushes to `master`/`dev` and on `v*.*.*` tags. Branch pushes are auto-versioned from the higher of the `pubspec.yaml` version and the latest stable tag: `master` publishes a stable release at the next patch version, `dev` publishes a prerelease `v<version>-dev.<run_number>`. Tags/releases are created with `GITHUB_TOKEN` after a successful build (so failed builds leave no tag, and the run does not re-trigger itself); APKs are built with that version via `--build-name`/`--build-number`, and `pubspec.yaml` is left untouched. `docker-publish.yml` still triggers on `master`→`latest`, `dev`→`dev`, and manually pushed tags→tag name; tags created automatically by `release-apk.yml` do not re-trigger it.
- `deploy-mobile.yml` is stale: it targets placeholder package `com.your.app`, while the real application ID is `app.assemnabill.hodler`. No iOS platform directory exists in this repo.
- Wallet connections use `WalletType` (`lib/features/wallets/domain/wallet_type.dart`) and `WalletConnector.getBitcoinAddress(WalletType)` (`lib/features/wallets/data/wallet_connector.dart`). The connect sheet is a two-step flow: choose a wallet, then review the avatar, name, investment toggle and imported addresses. Only BitBox and manual entry are offered today (`WalletType.selectable`), and web builds show manual entry only (`WalletType.selectableOn(isWeb: kIsWeb)`) and open the connect sheet directly on the manual form, with no selection step or step indicator; Ledger, Trezor, Cake and Trust remain in the enum/connector for future integrations but are not selectable. Manual entry sends a single-element `addresses` list; `PortfolioService.connectWallet`, the `ConnectWallet` event and `BitcoinWalletDto` carry `addresses` only (no singular `address`). If BitBox is unsupported on the current platform, or the browser blocks it, the form falls back to manual entry so the user is never blocked.
- BitBox02 support is split by platform through conditional imports in `lib/features/wallets/data/bitbox/`. Android uses the experimental `bitbox_flutter` Git dependency (Rust/cargokit; it expects a USB-connected device); web uses `web/bitbox02_bridge.js`, which lazily loads `bitbox02-api` over WebHID. Both read the first BIP84 receive address (`m/84'/0'/0'/0/0`) and return a single-element list, and both surface the pairing code through `WalletConnector.getBitcoinAddress(..., onPairingCode:)` so the connect sheet can display it. The web bridge calls `navigator.hid.requestDevice` synchronously from the click (WebHID needs user activation) and hands the picked device to `bitbox02-api`, which would otherwise request it again after an `await`. In practice Chromium hides the BitBox02 from the WebHID chooser: `HidChooserController::DisplayDevice` rejects devices whose top-level collection uses usage page `0xF1D0` (FIDO/security key) unless Chrome runs with `--disable-hid-blocklist` or the origin is a privileged FIDO extension, and the BitBox02's U2F descriptor uses that page. So a connected device flashes in the picker and then disappears ("No compatible devices found"); the bridge reports `blocked`, and the form falls back to manual entry with an explanation. `WalletConnectorFailure.blockedByBrowser` is the web-only failure for this. Self-hosted deployments can override the JS module URL with `window.HODLER_BITBOX_MODULE_URL`. Building the Android APK now needs Rust with the Android targets plus NDK 27.0.12077973 (the app's `ndkVersion` — cargokit builds with the app module's NDK, not the plugin's); `android/app/src/main/AndroidManifest.xml` overrides the plugin's `android.hardware.usb.host` feature to `required="false"` so the app still installs on devices without USB host.
- `signalr_netcore` is used instead of `signalr_core`; its builder uses `withUrl(url, options: ...)` and `HttpTransportType.WebSockets`.
- Android builds need a real JDK 21 via `flutter config --jdk-dir`. Flutter otherwise prefers Android Studio's bundled JBR (Java 25 here), and Gradle 8.11.1/AGP 8.9.1 reject it with `Error resolving plugin [id: 'dev.flutter.flutter-plugin-loader'] > 25.0.3`. `android/settings.gradle` pins AGP 8.9.1 and `gradle-wrapper.properties` Gradle 8.11.1 because the resolved AndroidX artifacts (`core:1.18.0`, `activity:1.12.4`, `browser:1.9.0`) require AGP >= 8.9.1.
- `bitbox_flutter`'s vendored cargokit predates Flutter's Kotlin Gradle plugin: it matched `plugin.class.name == "FlutterPlugin"` and called `plugin.getTargetPlatforms()`, both gone now that the plugin is `com.flutter.gradle.FlutterPlugin`. Unpatched it prints `Flutter plugin not found, CargoKit plugin will not be applied` and produces an APK without `libbitbox_flutter.so`, which only fails at runtime. The working patch (accept `com.flutter.gradle.FlutterPlugin`, read the `target-platform` Gradle property) currently lives in the pub cache, so a clean machine or CI needs the plugin vendored or a patched fork.
- The Docker entrypoint replaces `__API_URL__` with `$DomainName` in built JS, but no such placeholder exists in the source today, so it is a no-op; the API URL is configured at runtime inside the app, not at build time.
