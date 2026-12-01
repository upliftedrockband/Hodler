# AGENTS.md

Hodler is a Flutter app (Android + web) for Bitcoin portfolio tracking. It lives in the `Hodler.Mobile/` directory of the Hodler monorepo; the .NET backend is at the repository root. The app talks to a user-supplied API URL (stored in secure storage) over REST, plus a SignalR `priceCatalogHub`. Backend rules are in the root `AGENTS.md`.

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

- CI (root `.github/workflows/flutter.yml`) runs from `Hodler.Mobile`, using Flutter **3.44.7**. The same version is used in the root `Dockerfile` Flutter stage and root `.github/workflows/release-apk.yml`; keep all three in sync with your local SDK, since API signatures differ between versions (e.g. `ExpansionTile.expandedAlignment` is `Alignment?` on 3.35.x but `AlignmentGeometry?` on 3.44.x). `flutter analyze` currently reports ~31 warnings/infos in existing code, so a non-empty analyzer is not proof you broke something; fix issues in files you touch.
- There is no backend fixture server in this directory. After launch, the server-selection screen asks for the API URL; most screens need a live API (run the backend with `dotnet run --project Hodler.AppHost` from the repository root, which also starts the Flutter web dev server). The client skips server selection when it already knows the API: the AppHost passes `--dart-define=HODLER_API_URL=<api endpoint>` to its `flutter run -d web-server` resource, and a web build served by the Hodler API image has `<meta name="hodler-embedded" content="true">` injected into `index.html`. Standalone builds have neither and ask.
- Tests use plain `flutter_test` with hand-written fake services (no mockito/mocktail; no integration tests).

## Architecture

- Feature-first layout: `lib/features/<feature>/{application,data,domain,presentation}`. State management is `flutter_bloc` only.
- The public landing page is a Flutter surface in `lib/features/landing/`, not a separate web app. `AppWrapper` shows it only on a standalone web build with no configured server; `?app=1` (also the PWA `start_url`) skips it. It forces the dark theme, its portfolio/ledger/tax previews are illustrative and labelled, and its tax-card privacy toggle is the one live interaction.
- Services and blocs are registered with GetIt in `lib/core/utils/dependency_injection.dart`; register new ones there (`main()` calls `registerServices()` before `runApp`).
- `Dio` is a singleton whose `baseUrl` is read once from secure storage at startup; `ServerBloc` rewrites `dio.options.baseUrl` when the user changes servers. Build SignalR URLs with `ServerBloc.buildHubUrl(...)`. `ServerBloc.isEmbedded` is true when `core/utils/embedded_server.dart` finds the `hodler-embedded` meta tag or the `HODLER_API_URL` dart-define; in that mode loading, saving and clearing always resolve to the known API, and the login screen hides "Change Server".
- Navigation is imperative (`Navigator.push`) from `MaterialApp(home: AppWrapper)`; there are no named routes and no `go_router`. `AppWrapper` gates server selection → auth → dashboard.
- Service methods return dartz `Either<T, String>` with **`Left` = success and `Right` = error**, inverted from the usual dartz convention. Error strings are often l10n keys (e.g. `failedToLoadAccountSettings`). Match this in new services/blocs.
- DTOs/models have hand-written `fromJson`/`toJson`; there is no `build_runner`, `json_serializable`, `freezed`, or other codegen besides l10n.
- Platform-specific code uses conditional imports (`if (dart.library.html) ...`): see `core/utils/file_downloader.dart`, `features/auth/presentation/widgets/credential_fields.dart`, and `core/utils/path_provider_stub.dart`. Don't import web-only libraries in shared code.
- Styling uses `AppThemes` and `ThemeExtension` tokens (`context.spacing`, `context.radii`, `context.sizes`, `context.insets`) plus `GlassCard`; light and dark themes both exist. `design-system/hodler/MASTER.md` is a generated generic reference — trust `lib/core/utils/theme.dart` and `lib/core/theme/app_theme_extensions.dart` for actual colors/tokens (Bitcoin orange + glassmorphism). `DESIGN.md` records that system in prose; update it when tokens change.
- Inter and JetBrains Mono are bundled in `assets/fonts` and declared under `fonts:` in `pubspec.yaml`. Do not reintroduce `google_fonts`: it fetches from `fonts.gstatic.com` at runtime, which breaks offline and self-hosted use.
- Privacy mode is app-wide: `PrivacyCubit` (`lib/core/application/privacy_cubit.dart`) is a GetIt singleton read through `PrivacyBuilder`/`privacyCubit`, not threaded page to page. It is session-scoped and never persisted. Every screen showing portfolio figures carries a `PrivacyToggleButton` in its app bar, masks with `PrivacyText`/`privacyMask` (fixed six dots), and blanks charts with `PrivacyPlaceholder`. Out of scope: the public BTC market price stays readable, and the add/edit transaction form is never masked. Trees built without DI (widget tests, previews) fall back to a detached instance that stays unmasked.

## Backend owns business logic

- The API is the single source of truth for portfolio logic and calculations. The app renders what the API returns; it must not merge, re-aggregate, project, or re-derive financial data (net amounts, yearly performance, ROI, holdings, tax figures).
- `GET /api/Portfolio/transactions` already returns the complete ledger: manual/exchange transactions **and** the on-chain transactions of every connected wallet (identified by `source.type == TransactionSourceType.wallet`). Display those rows directly. Do not merge wallet transactions client-side and do not call `/api/Portfolio/Wallets` just to build the ledger.
- `netBtc` and `netFiatAmount` from that response are authoritative ledger metrics. They follow the same Buy/Sell-only rule as the portfolio summary: manual `Received`/`Sent` transfer rows are display-only, and wallet on-chain rows count only when the wallet has `treatTransactionsAsInvestments` enabled. Otherwise wallet rows are display-only, so someone who bought BTC on an exchange and also imported the receiving wallet is not double counted. Never recompute these values on the client.
- Yearly performance and portfolio metrics come from `/api/Portfolio/valueChart` and `/api/Portfolio/summary`. `valueChart` carries a backend-calculated `yearlyPerformance` list (year, fiat delta, percentage change, year-end value, net invested); render that list directly. Never calculate year deltas, percentages, net invested, or value changes from chart points or transaction lists.
- On-chain wallet transactions are not editable ledger entries. Never route them through `AddTransactionForm` (that would create a manual transaction). Their only editable field is the note: `TransactionService.updateTransactionNote` → `POST /api/Portfolio/transactions/{id}/note`. Swipe-to-delete/edit is disabled only while the source wallet is connected; the details page shows note editing instead. A wallet row whose wallet is unknown (no `source.identifier`) or no longer in the dashboard's connected-wallet set is an orphaned import and stays deletable (swipe-to-delete, or Delete on the details page), so it cannot be stuck in the ledger. Pass the connected wallet ids from the dashboard to `TransactionsPage` for that check; a null set keeps every identified wallet row read-only.

## Localization

- User-facing strings go through `AppLocalizations.of(context)!`.
- Locales: `en` (template), `de`, `es`, `fa`, `ar`. Add keys to `lib/l10n/app_en.arb` **and all four other ARBs**, then run `flutter gen-l10n`.
- Generated `lib/l10n/app_localizations*.dart` files are committed; commit regenerated output. `gen-l10n` currently warns about 21 untranslated keys each in `es` and `fa` — pre-existing, not caused by your change.

## Repo gotchas

- `pubspec.lock` is tracked (Hodler is an application, not a package); keep it updated and commit changes.
- `.opencode/` and `.agentbridge/` are gitignored local tooling; don't commit them. Flutter workflow skills are installed under `.opencode/skills/`.
- Root `.github/workflows/release-apk.yml` runs from `Hodler.Mobile` on pushes to `main`/`dev` that touch the client and on `v*.*.*` tags. Branch pushes are auto-versioned from the higher of the `pubspec.yaml` version and the latest stable tag: `main` publishes a stable release at the next patch version, `dev` publishes a prerelease `v<version>-dev.<run_number>`. Tags/releases are created with `GITHUB_TOKEN` after a successful build (so failed builds leave no tag, and the run does not re-trigger itself); APKs are built with that version via `--build-name`/`--build-number`, and `pubspec.yaml` is left untouched. Root `docker-publish.yml` triggers on `main`→`latest`, `dev`→`dev`, and manually pushed tags→semver; tags created automatically by `release-apk.yml` do not re-trigger it.
- There is no iOS platform directory in this repo. The old placeholder `deploy-mobile.yml` (which targeted `com.your.app`) and the backend-era `deploy-ios.yml` were removed during the monorepo merge. The real application ID is `app.assemnabill.hodler`; distribution is the Android APK plus the web/PWA image.
- Wallet connections use `WalletType` (`lib/features/wallets/domain/wallet_type.dart`) and `ConnectWalletForm` (`lib/features/wallets/presentation/wallet_connection_form.dart`). The connect sheet is a two-step flow: choose a wallet, then review the avatar, name and investment toggle. `WalletType.selectable` offers BitBox02, Coldcard, Ledger, Trezor, Keystone, Liana and manual entry, on both web and mobile; Cake and Trust remain in the enum but are not selectable. Every hardware wallet is a guided watch-only import: the form is prefilled with the device name (BitBox stays "BitBox Wallet") and asks for the account's `Descriptor (wpkh)` or extended public key, with a per-brand "Where to find it" card covering export steps (`WalletType.importsDescriptor`). There is no USB/WebHID device integration and no platform-specific wallet code. Manual entry takes a receive address and auto-fills the wallet name from it. Both flows send a single-element `addresses` list; `PortfolioService.connectWallet`, the `ConnectWallet` event and `BitcoinWalletDto` carry `addresses` only (no singular `address`).
- `signalr_netcore` is used instead of `signalr_core`; its builder uses `withUrl(url, options: ...)` and `HttpTransportType.WebSockets`.
- Android builds need a real JDK 21 via `flutter config --jdk-dir`. Flutter otherwise prefers Android Studio's bundled JBR (Java 25 here), and Gradle 8.11.1/AGP 8.9.1 reject it with `Error resolving plugin [id: 'dev.flutter.flutter-plugin-loader'] > 25.0.3`. `android/settings.gradle` pins AGP 8.9.1 and `gradle-wrapper.properties` Gradle 8.11.1 because the resolved AndroidX artifacts (`core:1.18.0`, `activity:1.12.4`, `browser:1.9.0`) require AGP >= 8.9.1.
- The web API URL is configured at runtime inside the app, not by rewriting the built JS. The only build-time override is `--dart-define=HODLER_API_URL=...`, used by the Aspire AppHost dev server and optional for custom standalone builds.
