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
- Release workflows trigger on `v*.*.*` tags: `release-apk.yml` builds the APK, `docker-publish.yml` publishes `master`→`latest`, `dev`→`dev`, tags→tag name.
- `deploy-mobile.yml` is stale: it targets placeholder package `com.your.app`, while the real application ID is `app.assemnabill.hodler`. No iOS platform directory exists in this repo.
- WalletConnect wallet pairing lives in `lib/features/wallets/data/wallet_connect_service.dart` and uses Reown Sign with the `bip122` (Bitcoin) namespace. `ensureConfiguration()` fetches `/api/config/walletconnect` from the selected server; `--dart-define=REOWN_PROJECT_ID=<id>` and `--dart-define=REOWN_RELAY_URL=<url>` are fallbacks for standalone builds and older backends. Without a project ID the WalletConnect button is hidden and the manual address flow still works. Sessions are read-only: Hodler reads public addresses (including `getAccountAddresses` change addresses) and disconnects immediately. `PortfolioService.connectWallet`, the `ConnectWallet` event, `WalletConnectResult`, and `BitcoinWalletDto` carry `addresses` only; manual entry sends a single-element list. The backend no longer accepts or returns a singular `address`. The connect request returns after persisting addresses; the backend imports history through the outbox and pushes a summary when done, at which point `PortfolioBloc` refreshes the wallet list. Server-provided project ids and relay URLs are validated before use (`wss://`, or loopback `ws://`).
- `signalr_netcore` replaced `signalr_core` because the Reown SDK requires `web_socket_channel` 3.x. Its builder uses `withUrl(url, options: ...)` and `HttpTransportType.WebSockets`.
- The Docker entrypoint replaces `__API_URL__` with `$DomainName` in built JS, but no such placeholder exists in the source today, so it is a no-op; the API URL is configured at runtime inside the app, not at build time.
