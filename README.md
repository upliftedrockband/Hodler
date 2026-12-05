<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Hodler.Mobile/assets/logo/hodler-lockup-stacked.svg">
    <img src="Hodler.Mobile/assets/logo/hodler-lockup-stacked-on-light.svg" alt="Hodler" width="160">
  </picture>
</h1>

<p align="center">
  <strong>Your Bitcoin. In perspective.</strong><br>
  A self-hosted, Bitcoin-only portfolio tracker. One ledger for every wallet, exchange and
  manual trade — with live values, profit and loss, yearly performance and the tax-free amount,
  calculated on a server you control.
</p>

<p align="center">
  <a href="https://github.com/upliftedrockband/Hodler/releases/latest"><img src="https://img.shields.io/badge/release-v1.0.0-F7931A?style=flat-square&labelColor=111111&logo=github&logoColor=white" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0-A42E2B?style=flat-square&labelColor=111111" alt="AGPL-3.0"></a>
  <a href="https://dotnet.microsoft.com/"><img src="https://img.shields.io/badge/.NET-10-512BD4?style=flat-square&labelColor=111111&logo=dotnet&logoColor=white" alt=".NET 10"></a>
  <a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-3.44.7-02569B?style=flat-square&labelColor=111111&logo=flutter&logoColor=white" alt="Flutter 3.44.7"></a>
  <a href="docker-compose.yaml"><img src="https://img.shields.io/badge/Docker-ghcr.io%2Fupliftedrockband%2Fhodler-2496ED?style=flat-square&labelColor=111111&logo=docker&logoColor=white" alt="Docker image"></a>
  <a href="#client"><img src="https://img.shields.io/badge/platforms-Android%20%C2%B7%20Web%20%C2%B7%20PWA-F7931A?style=flat-square&labelColor=111111" alt="Android, Web and PWA"></a>
</p>

<!--
  The header badges are static on purpose: shields.io cannot read private repositories, so the
  dynamic github/v/release and github/actions/workflow/status endpoints answer "repo not found"
  while this repository is private. Once it is public, the release badge can become
  https://img.shields.io/github/v/release/upliftedrockband/Hodler and the CI badges:
  https://img.shields.io/github/actions/workflow/status/upliftedrockband/Hodler/dotnet.yml?branch=main
  https://img.shields.io/github/actions/workflow/status/upliftedrockband/Hodler/flutter.yml?branch=main
  https://img.shields.io/github/actions/workflow/status/upliftedrockband/Hodler/release-apk.yml
  https://img.shields.io/github/actions/workflow/status/upliftedrockband/Hodler/docker-publish.yml
-->

<p align="center">
  <img src="docs/images/hero-devices.png" alt="The same Hodler portfolio on a laptop, a tablet and a phone" width="100%">
</p>

<p align="center">
  <a href="https://github.com/upliftedrockband/Hodler/releases"><img src="https://github.com/machiav3lli/oandbackupx/raw/034b226cea5c1b30eb4f6a6f313e4dadcbb0ece4/badge_github.png" alt="Get it on GitHub" height="48"></a>&nbsp;&nbsp;
  <a href="https://f-droid.org/packages/app.assemnabill.hodler/"><img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png" alt="Get it on F-Droid" height="48"></a>&nbsp;&nbsp;
  <a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22app.assemnabill.hodler%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fupliftedrockband%2FHodler%22%2C%22author%22%3A%22upliftedrockband%22%2C%22name%22%3A%22Hodler%22%7D"><img src="https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png" alt="Get it on Obtainium" height="48"></a>
</p>

<p align="center"><sub>Android APK for phones and tablets · the same app as a web/PWA build · your server behind both</sub></p>

Hodler pairs an ASP.NET Core 10 backend, which does the accounting and stores everything in
PostgreSQL, with a Flutter client for Android and the web. Point the client at your server and
it reads a single ledger built from manual transactions, connected exchange accounts and
watch-only Bitcoin wallets, reconciled against the chain.

> **No account with a third party.** No ads, no telemetry, no paywall. Point the client at your
> own server and keep your holdings on infrastructure you control.
>
> **Watch-only, always.** Hodler reads public chain data and exchange history. It never asks for
> a seed phrase, a private key or a signature.
>
> **The server does the math.** Net invested, ROI, yearly performance and the tax-free amount are
> calculated once, in the backend, so the phone, the tablet and the browser never disagree.

## One-click deploy

Every option below runs the same self-hosted instance with its own database — nothing is shared
with anyone else. Pick the host you already use. To run the bundled `docker-compose.yaml`
yourself, use [TryDirect](https://try.direct/deploy).

<p align="center">
  <a href="https://railway.com/new/template?template=https://github.com/upliftedrockband/Hodler"><img src="https://railway.com/button.svg" alt="Deploy on Railway" height="48"></a>&nbsp;&nbsp;
  <a href="https://render.com/deploy?repo=https://github.com/upliftedrockband/Hodler"><img src="https://render.com/images/deploy-to-render-button.svg" alt="Deploy to Render" height="48"></a>&nbsp;&nbsp;
  <a href="https://www.pikapods.com/apps"><img src="https://www.pikapods.com/static/run-button.svg" alt="Run on PikaPods" height="48"></a>
</p>

<p align="center">
  <a href="https://zenith.hosting/apps"><img src="https://cdn.zenith.hosting/buttons/deploy-with-zenith.svg" alt="Deploy with Zenith" height="48"></a>&nbsp;&nbsp;
  <a href="https://cloud.digitalocean.com/apps/new?repo=https://github.com/upliftedrockband/Hodler/tree/main"><img src="https://www.deploytodo.com/do-btn-blue.svg" alt="Deploy to DigitalOcean" height="48"></a>
</p>

Whichever host you choose, Hodler needs three things: the `ghcr.io/upliftedrockband/hodler` image
(or the checkout's `Dockerfile`), a PostgreSQL database and a Redis instance. The repository
already contains `render.yaml`, `.do/app.yaml`, `.railway/railway.ts`, `zenith-compose.yml` and
`stacker.yml`; the per-platform steps are in [`docs/deploy`](docs/deploy/README.md).

Connection strings, Redis URLs, `PORT` and the signing secret are normalized at startup, so a
platform can inject `DATABASE_URL` / `REDIS_URL`, `POSTGRES_*` / `CACHE_*`, or full
`ConnectionStrings__*` values. `COIN_DESK_API_KEY` is optional: without it, recent daily closes
come from CoinGecko's public API and older history from the embedded price seed. When
`JWT_SECRET_KEY` is missing, the API derives a stable key from the database credential with HKDF,
so a managed deployment starts with no extra secret. The catalog-based hosts run the published
image and need the app added to their catalog first.

## Features

### Portfolio and accounting

- **Manual ledger** — add, edit and remove buys, sells and transfers, with per-transaction
  notes and explorer links.
- **Exchange sync** — connect Bitpanda or Kraken accounts and import their trade and ledger
  history.
- **Watch-only wallets** — connect a hardware-wallet descriptor, an extended public key or a
  single Bitcoin address. Hodler imports the on-chain history and reconciles it against the
  address balance.
- **One ledger** — manual transactions and every connected wallet's on-chain transactions are
  returned together by the backend.
- **Live valuation** — BTC prices over REST and SignalR (`priceCatalogHub`), a value chart,
  holdings, net invested, profit/loss and ROI.
- **Yearly performance** — backend-calculated year-end value, signed fiat delta, percentage
  change and net invested for every year.
- **Tax awareness** — configurable exemption period and a tax-free amount calculated with FIFO.
- **Multi-currency** — USD, EUR, CHF, GBP, TRY, PLN, HUF, CZK, NOK, RON, SEK and DKK.
- **Backup and restore** — export and restore a portfolio without a vendor account.

### Client

- Android app and responsive web/PWA build from the same Flutter codebase.
- Light and dark themes, Bitcoin-orange glassmorphism, privacy mode that masks every portfolio
  figure.
- JWT authentication, TOTP two-factor authentication and biometric unlock on Android.
- English, German, Spanish, Farsi and Arabic, including right-to-left layouts.
- Server selection at runtime: the app stores the API URL in secure storage, so one build can
  talk to any Hodler server. A web build served by the Hodler API image binds to its own origin
  automatically.

### Self-hosting

- One Docker image contains the API and the compiled web client.
- PostgreSQL and Redis run alongside it in the provided Compose file.
- Background work (wallet imports, display-currency revaluation) goes through a transactional
  outbox, so requests return immediately.
- Exchange API credentials are encrypted at rest with AES-256-GCM and only ever returned masked.

## Quick start (self-hosting)

```bash
git clone https://github.com/upliftedrockband/Hodler.git
cd Hodler
cp .env.example .env
# edit .env: set the two passwords. JWT_SECRET_KEY and COIN_DESK_API_KEY are optional.
docker compose up -d
```

Open <http://localhost:5469>. The `:dev` image runs with `ASPNETCORE_ENVIRONMENT=Development`
and exposes Swagger at `/swagger`; the `:latest` and semver images run in Production.

The CI pipeline publishes one image:

| Image | Purpose |
| --- | --- |
| `ghcr.io/upliftedrockband/hodler` | API + embedded Flutter web client. This is the complete self-hosted instance. |

It is published as `:dev` from the `dev` branch, `:latest` from `main`, and one semver tag for
every `v*.*.*` release tag.

### Configuration

`docker-compose.yaml` reads the following values from `.env`:

| Variable | Purpose |
| --- | --- |
| `POSTGRES_PASSWORD` | Password for the bundled PostgreSQL instance. |
| `CACHE_PASSWORD` | Password for the bundled Redis instance. |
| `JWT_SECRET_KEY` | Optional JWT signing key and primary exchange-credential key. When empty, a stable key is derived from the database connection. |
| `COIN_DESK_API_KEY` | Optional CoinDesk Data API key. Empty uses the keyless CoinGecko fallback for recent prices. |
| `API_KEY_ENCRYPTION_KEY` | Optional separate AES-256-GCM key for exchange credentials. Tried as a fallback when reading; new values use the JWT key. |
| `BITCOIN_BLOCKSTREAM_URL` | Esplora endpoint for wallet history. Point it at your own instance to remove the public rate limit. |
| `BITCOIN_MAX_TRANSACTIONS_PER_ADDRESS` | Newest on-chain transactions imported per address (default `2000`). |
| `BITCOIN_PAGE_REQUEST_INTERVAL_MS` | Delay between Blockstream page requests (default `1000`). |
| `BITCOIN_PRICES_SEED_ENABLED` | Set to `false` to skip the embedded price seed on startup. |

Historical prices have a keyless default. With an `ExternalApis:CoinDesk:ApiKey` the
[CoinDesk Data API](https://data-api.coindesk.com/) (powered by CryptoCompare) is the primary
source; without one, the recent window comes from [CoinGecko](https://www.coingecko.com/en/api)
and the embedded seed supplies the older history. CoinDesk falls back to CoinGecko when it is
rate limited or returns no candles, so `COIN_DESK_API_KEY` is optional in every deployment.

```json
{
   "ExternalApis": {
      "HistoricalBitcoinPrices": {
         "Provider": "Auto"
      },
      "CoinDesk": {
         "ApiKey": "",
         "PageRequestIntervalMilliseconds": 1100,
         "FailureCooldownMinutes": 5,
         "RateLimitFallbackMinutes": 60
      },
      "CoinGecko": {
         "BaseUrl": "https://api.coingecko.com/api/v3",
         "MaxDays": 365
      }
   }
}
```

- `Provider` is `Auto` (CoinDesk when a key exists, otherwise CoinGecko), `CoinDesk` or
  `CoinGecko`.
- `PageRequestIntervalMilliseconds` is the pause between paginated CoinDesk requests. The default
  respects the free plan's one-request-per-second limit.
- `FailureCooldownMinutes` pauses the CoinDesk client after a generic failure.
- `RateLimitFallbackMinutes` is used only when a `429` response carries no reset information;
  otherwise the reset reported by CoinDesk is honoured.
- `CoinGecko:MaxDays` is the free-plan window (365 days). The API clamps requests to it; older
  days are expected to come from the seed.

When CoinDesk answers `429 Too Many Requests`, Hodler records the reset instant in Redis and
stops requesting prices on every instance until it expires. Requests that need a price keep
working with the values already stored in the database. Today's candle is never requested from
the historical endpoint because it is still open; the current spot price is stored instead.
Closed ranges are downloaded in pages of at most 2000 days, and only for dates that are missing
from the database.

Exchange API credentials are encrypted at rest with AES-256-GCM. The key is the `Jwt__SecretKey`
(hashed with HKDF first), so credentials written by earlier versions keep decrypting; a dedicated
`ApiKeyEncryption__Key` is still accepted and is tried as a fallback. Set a random secret of at
least 32 characters for the JWT key to keep it independent from the database password:

```bash
export JWT_SECRET_KEY="<random 32+ character secret>"
```

`ApiKeyEncryption__Key` is only needed when you want to separate credential encryption from the
JWT signing key. Both configured secrets and the database-derived key are tried when decrypting,
so changing which one is primary does not lose existing credentials, and values that only a
fallback key can read are re-encrypted with the primary key at startup. If the JWT key is itself
derived from the database connection, an explicit `ApiKeyEncryption__Key` takes precedence so a
database password rotation cannot orphan credentials. Existing plaintext rows are transparently
re-encrypted the next time the user is saved. API responses only ever expose a masked form such as
`kr........51d`, never the full credential.

An explicit `JWT_SECRET_KEY` (or `Jwt:SecretKey` in appsettings) is never overwritten by the
database-derived key. If neither secret is set explicitly, the JWT key itself is derived from the
database connection, so rotating the database password still invalidates sessions and makes
credentials written under the previous derived key unreadable. Set `JWT_SECRET_KEY` or
`API_KEY_ENCRYPTION_KEY` before rotating it.

## Wallets and exchanges

Hodler reads public Bitcoin wallet data; it never asks a wallet to sign anything. The connect
flow imports a watch-only descriptor or xpub from a hardware wallet, or takes a single receive
address, and works identically on web and mobile. No USB, WebHID or device transport is
involved: the brand only decides which export steps Hodler shows.

| Wallet | Where the descriptor or xpub comes from |
| --- | --- |
| **BitBox02** | In the BitBoxApp, open the Bitcoin account, choose **Account info → View account details**, and copy the **Descriptor (wpkh)** or **Extended public key**. |
| **Coldcard** | On the device, open **Advanced/Tools → Export Wallet → Descriptor**, pick the account, choose **Segwit P2WPKH**, and export to SD card, virtual disk, NFC or QR. Paste the full `wpkh(...)` string with its checksum. |
| **Ledger** | Ledger exposes the account xpub only. Export it at `m/84'/0'/0'` through a BIP-388 coordinator (Sparrow, Specter, Entropy Lab) and approve it on the device, then paste the descriptor it builds or the xpub itself. |
| **Trezor** | The same coordinator route (Sparrow, Specter), or `trezorctl btc get-descriptor -t wpkh -n 0`, then paste the descriptor or xpub. |
| **Keystone** | **Receive BTC → […] → Export xPub** shows the xpub as a QR code; export to microSD or paste the xpub that a coordinator (Sparrow, Specter, Nunchuk) wraps into a `wpkh(...)` descriptor. |
| **Liana** | **Settings → Wallet → Export descriptor** saves a descriptor file. Wallets with a recovery path export Miniscript; import the `wpkh()` descriptor of a single-key wallet. |
| **Any address** | Manual entry works with any Bitcoin wallet: copy the receive address from the wallet app and paste it in. |

`WalletType` keeps Cake and Trust reserved for future integrations. Every connect sends a
single-element `addresses` list to the backend, which persists it and syncs its history. The
selected server must be reachable before connecting; the address import is performed by the
backend outbox.

### How the import works

Wallet connections persist every address the client sends. `POST /api/Portfolio/Wallets/connect`
accepts an `addresses` array (the first entry becomes the wallet's primary address); the API and
the Flutter models expose `addresses` only. The legacy `Address` column is backfilled into
`Addresses` and then dropped by the `RemoveBitcoinWalletAddress` migration.

A single watch-only descriptor or extended public key in `addresses` is auto-detected with
NBitcoin: `wpkh`, `sh(wpkh)`, `pkh` and key-path `tr` descriptors are supported, as are bare
`xpub`, `zpub` and `ypub` keys (the SLIP-132 prefix selects native or wrapped SegWit).
Whitespace, Markdown escaping and the descriptor checksum are ignored. The derived primary
address is stored together with the descriptor in the `Descriptor` column added by the
`AddBitcoinWalletDescriptor` migration. The background import scans the receive and change
chains up to the BIP44 gap limit (20 consecutive unused addresses, capped at 100) and persists
the discovered range, so addresses used after the initial import are picked up on the next sync.

The connect endpoint only persists addresses and enqueues a `BitcoinWalletConnected` domain
event. The transactional outbox processor runs the Blockstream import after the request commits,
so connecting returns immediately even for wallets with long histories. Display-currency
revaluation uses the same queued-event path and also runs off the request thread.

Synchronization walks Blockstream's paginated `txs/chain` endpoint for every address until the
address' own reported transaction count is reached, includes the mempool page, merges
transactions shared by multiple addresses, and uses the current time for unconfirmed
transactions instead of the zero `block_time` value. `BitcoinWallet.SyncAsync` re-imports the
complete history on every sync and verifies that the net of all received/sent flows equals the
wallet balance. A mismatch is recorded as a domain failure instead of fabricating an opening
position; this also repairs wallets truncated by the legacy 25-transaction import.

The public Blockstream API starts throttling after roughly 600 page requests, so extremely busy
addresses (the genesis address has 67,504 transactions, i.e. ~2,700 pages) cannot be imported
transaction by transaction. The importer therefore fetches the newest
`Bitcoin__MaxTransactionsPerAddress` transactions (2,000 by default) and the portfolio aggregates
the *older* net from the on-chain statistics, so holdings still match the chain exactly. Only a
complete history is reconciled field by field: if a complete import does not add up to the
balance the sync fails with `BitcoinWalletHistoryMismatchFailure` instead of storing inconsistent
data. Point `Bitcoin__BlockstreamUrl` at a self-hosted Esplora instance to remove the public rate
limit and raise the import depth.

`GET /api/Portfolio/Wallets` always returns the 250 most recent transactions plus
`totalTransactionCount`, so importing a huge address cannot produce multi-megabyte responses.
Wallet-connect imports are rate-limited per user, and the public configuration endpoint is
rate-limited per IP.

On-chain transactions are not editable ledger entries. Their only editable field is the note:
`POST /api/Portfolio/transactions/{transactionId}/note` updates a manual **or** blockchain
transaction.

## How the numbers are calculated

The backend is the single source of truth for portfolio logic. The client renders what the API
returns and must not merge, re-aggregate or re-derive financial data.

- `GET /api/Portfolio/transactions` returns the complete ledger: manual/exchange transactions
  **and** the on-chain transactions of every connected wallet. `netBtc` and `netFiatAmount` from
  that response are authoritative.
- Manual `Received`/`Sent` transfer rows are display-only. Wallet on-chain rows affect metrics
  only when the wallet has `treatTransactionsAsInvestments` enabled; otherwise they are
  display-only. This prevents double counting when an exchange purchase is also held in a
  connected wallet.
- Yearly performance comes from `GET /api/Portfolio/valueChart`. Its `yearlyPerformance` list
  contains the signed fiat delta, percentage change, year-end value and net invested for each
  calendar year. The formula is `delta = last spot − first spot of the year`,
  `percentage = delta / first spot` and `net invested = first spot`; it is deliberately not
  adjusted for contributions or cost basis.
- The tax-free amount counts only buys older than the configured exemption period, subtracts
  every sell with FIFO, and caps the result at current holdings. `TaxFreeFiatAmount` is the fiat
  value the user could cash out tax-free today, not a gain.

## Development

### Prerequisites

- [.NET SDK 10.0](https://dotnet.microsoft.com/download) (the repository pins `10.0.203` in
  `global.json`).
- The .NET Aspire workload: `dotnet workload install aspire`.
- [Flutter](https://docs.flutter.dev/get-started/install) **3.44.7** for client work.
- JDK 21 for Android builds. Flutter otherwise picks up Android Studio's bundled JBR, which the
  pinned Gradle/AGP versions reject.
- Docker for the self-hosted stack (optional for backend development).

### Backend

```bash
dotnet restore
dotnet build --no-restore
dotnet test --no-build

# Local stack: PostgreSQL, Redis, pgweb, the API at http://localhost:5469
# and the Flutter web dev server (with hot reload)
dotnet run --project Hodler.AppHost
```

The AppHost runs `flutter run -d web-server` from `Hodler.Mobile` and wires it to the API through
`--dart-define=HODLER_API_URL=...`, so the dev build skips the server-selection screen. Open the
`web` endpoint in the Aspire dashboard to use the app. Flutter must be on `PATH`; set
`Hodler__WebDevServer=false` (or `Hodler:WebDevServer=false`) to start the backend stack without
the UI.

`dotnet run` from the repository root does not work because there is no project file there.
Running `Hodler.ApiService` on its own requires PostgreSQL and Redis plus
`ConnectionStrings__hodler-db` and `ConnectionStrings__cache`; prefer `Hodler.AppHost`.

Outside Development, startup needs a JWT signing key. `JWT_SECRET_KEY` is used when set;
otherwise a stable key is derived from the database connection with HKDF. The CoinDesk key is
optional and read from `ExternalApis__CoinDesk__ApiKey` (or `COIN_DESK_API_KEY`); without it,
recent prices come from CoinGecko.

Publish Compose artifacts with `aspire publish -o docker-compose-artifacts` (see
`Hodler.AppHost/docker-compose-cmd`).

### Client

```bash
cd Hodler.Mobile
flutter pub get

flutter run -d chrome          # web
flutter run                    # device or emulator
flutter test --concurrency=2   # bounded on purpose; bare `flutter test` can stall
flutter analyze                # currently reports pre-existing warnings; fix what you touch
flutter gen-l10n               # after editing lib/l10n/*.arb

flutter build apk --release
flutter build web --release --base-href "/" --pwa-strategy offline-first
```

Flutter **3.44.7** is used by CI, the root `Dockerfile` and the release workflow. Keep all three
in sync with your local SDK; API signatures differ between Flutter versions. The app has no
backend fixtures: standalone builds ask for the API URL, and most screens need a live server. A
web build served by the combined Hodler image contains
`<meta name="hodler-embedded" content="true">` in `index.html`, while the AppHost dev server
passes `--dart-define=HODLER_API_URL=...`; in both cases the client binds to the known API and
skips server selection.

### Tests

```bash
# Backend
dotnet test
dotnet test Hodler.Domain.Tests --filter FullyQualifiedName~PortfolioSyncTransactionsTests

# Client
cd Hodler.Mobile && flutter test --concurrency=2
```

Backend tests are pure xUnit and need no database or containers. Client tests use `flutter_test`
with hand-written fakes and no mockito/mocktail; keep the suite pinned to `--concurrency=2`,
because bare `flutter test` starts one engine per core and can freeze mid-run on a
memory-tight machine (see `Hodler.Mobile/AGENTS.md`). Live proof-of-concept wallet tests are
opt-in:

```bash
HODLER_RUN_LIVE_TESTS=1 dotnet test --filter Category=Integration
```

## Repository layout

This is a monorepo: the backend and the Flutter client live together and are versioned, tested
and released as one project.

| Path | Contents |
| --- | --- |
| `Hodler.Domain/` | Models, aggregates, ports and domain failures. No infrastructure. |
| `Hodler.Application/` | MediatR commands/queries, services and mappings. |
| `Hodler.Contracts/` | API request/response DTOs. |
| `Hodler.Integration.ExternalApis/` | CoinDesk, Bitpanda, Kraken and Blockstream clients. |
| `Hodler.Integration.Repositories/` | EF Core/PostgreSQL, migrations and the embedded price seed. |
| `Hodler.ApiService/` | ASP.NET Core API, controllers, SignalR, authentication and DI. |
| `Hodler.AppHost/` | Aspire orchestration: PostgreSQL, Redis, pgweb, the API and the Flutter web dev server. |
| `Hodler.ServiceDefaults/` | Shared Aspire service defaults. |
| `Hodler.Domain.Tests/`, `Hodler.ApiService.Tests/` | xUnit test projects. |
| `Hodler.Mobile/` | Flutter Android + web client. See `Hodler.Mobile/AGENTS.md`. |
| `tools/Hodler.PriceHistoryImport/` | One-off tool that builds and imports the historical price seed. |
| `Dockerfile` | Combined API + Flutter web image. |
| `docker-compose.yaml` | Self-hosting stack: Hodler, PostgreSQL and Redis. |

## Database and migrations

`HodlerDbInitializer` migrates every DbContext on startup, imports the embedded historical price
seed and then syncs recent prices. Migration commands live in
`Hodler.Integration.Repositories/AddMigration`; use per-context output directories and the API as
the startup project:

```bash
dotnet ef migrations add <Name> \
  --project Hodler.Integration.Repositories \
  --startup-project Hodler.ApiService \
  --context <DbContext> \
  --output-dir Migrations/<Context>
```

The contexts are Portfolio, User, BitcoinPrices and Outbox (`Migrations/Portfolio`,
`Migrations/User`, `Migrations/BitcoinPrices`, `Migrations/Outbox`). Design-time factories read
`HODLER_DB_CONNECTION`. `dotnet-ef` is not pinned in a local tool manifest.

All API contexts share one scoped `NpgsqlConnection`, so a command can transact across them.
Register new contexts through `WebApplicationBuilderExtensions.AddSharedDbContext`.

## Historical price seed

Hodler ships a gzip CSV of daily Bitcoin closes embedded in `Hodler.Integration.Repositories`
(`BitcoinPrices/Seed/bitcoin-prices.csv.gz`). On startup `HodlerDbInitializer` imports the missing
rows before the price-provider tail sync, so a fresh installation has the full history of every
display currency without spending API quota. Rows that already exist are never overwritten.

- Range: 2010-08-18 to the day before the seed was generated. Bitcoin did not trade before
  2010-07-17, and none of the free sources have a price for its first month of trading, so the
  file starts at 2010-08-18 (nothing is invented for 2008–2010).
- USD: Bitstamp daily closes (2011-08 and later), blockchain.info daily averages before that.
- EUR: Bitstamp BTC/EUR closes (2016-04 and later), otherwise derived from BTC/USD and the ECB
  EUR/USD reference rate.
- CHF, GBP, TRY, PLN, HUF, CZK, NOK, RON, SEK and DKK: BTC-EUR × the ECB reference rate of the
  day. Rates are forward filled over weekends and TARGET holidays, so every BTC day has a value.
- `bitcoin-prices.seed.json` next to the CSV records the generated date, sources and row count per
  currency.

Set `Bitcoin__PricesSeed__Enabled=false` to skip the import (for example when the table is
already populated and you want a faster startup). After the seed, the configured provider is only
asked for days newer than the file, and today's price comes from the current ticker.

Every release refreshes the seed before the image is built. The `docker-publish.yml` workflow
runs `refresh` for `main` and semver tags, so `:latest` and tagged images always contain history
through the day before the release. The generated file is not committed; it is produced inside
the build job.

<details>
<summary><strong>Refreshing the seed</strong></summary>

The one-off tool lives in `tools/Hodler.PriceHistoryImport` and is not part of the runtime:

```bash
# extend the existing seed through yesterday (what releases run)
dotnet run --project tools/Hodler.PriceHistoryImport -- refresh \
  --output Hodler.Integration.Repositories/BitcoinPrices/Seed/bitcoin-prices.csv.gz

# rebuild the whole seed from the free sources (no database needed)
dotnet run --project tools/Hodler.PriceHistoryImport -- build \
  --output Hodler.Integration.Repositories/BitcoinPrices/Seed/bitcoin-prices.csv.gz

# inspect what would be imported into a database
dotnet run --project tools/Hodler.PriceHistoryImport -- import \
  --connection "Host=localhost;Port=5432;Username=postgres;Password=...;Database=hodler-db" --dry-run

# report coverage, gaps and invalid values
dotnet run --project tools/Hodler.PriceHistoryImport -- verify \
  --connection "Host=localhost;Port=5432;Username=postgres;Password=...;Database=hodler-db"

# apply the embedded seed without restarting the API
dotnet run --project tools/Hodler.PriceHistoryImport -- seed \
  --connection "Host=localhost;Port=5432;Username=postgres;Password=...;Database=hodler-db"
```

`refresh` reads the current seed, rebuilds only the days after its newest row and writes the merged
file plus metadata. It uses the same Bitstamp/ECB sources as `build`, with CoinGecko only filling
days those sources miss, so it does not depend on CoinGecko's one-year window. `build` caches every
raw response under `.price-cache/`, so re-runs do not hit the APIs again. `--eur-from-usd` derives
BTC/EUR from BTC/USD and the ECB instead of using Bitstamp's pair. If a release is skipped for more
than a year, run `build` to regenerate that span from the primary sources.

</details>

## CI/CD and releases

| Workflow | What it does |
| --- | --- |
| `dotnet.yml` | Restores, builds and tests the backend on pushes and pull requests to `main`/`dev`. |
| `flutter.yml` | Installs Flutter 3.44.7, runs `flutter pub get`, checks the release Android manifest and runs `flutter test` when `Hodler.Mobile/**` changes. |
| `release-apk.yml` | Builds and publishes the Android APK for client changes on `main`/`dev` and for `v*.*.*` tags. |
| `docker-publish.yml` | Builds and pushes the combined `hodler` image (API + embedded web client) on `main`/`dev` and `v*.*.*` tags. |

Release tags are finalised only after a successful APK build. `main` publishes the next stable
version, `dev` publishes a `v<version>-dev.<run_number>` prerelease, and existing tags are reused
on workflow re-runs. The tag and release are created with `GITHUB_TOKEN`, so the run does not
re-trigger itself.

Docker publishing pushes exactly one tag per event — `:dev` from `dev`, `:latest` from `main`,
and a single semver tag on release tags. The release server image is signed keyless with cosign.
Because GHCR has no OCI 1.1 Referrers API, the `.sig`/`.pem` bundle is attached to the GitHub
Release instead of being pushed into the image package, so GHCR only receives the image itself.

There is no iOS platform directory in `Hodler.Mobile`; distribution is Android APK plus the
web/PWA build. The previous placeholder iOS and Google Play workflows were removed because they
could not run against this codebase.

## Contributing

Contributions are welcome.

1. Fork the repository.
2. Create a feature branch:
   ```bash
   git checkout -b feature-name
   ```
3. Make the change, add or update tests, and run the relevant suite.
4. Commit, push to your fork and open a Pull Request describing the change.

Keep portfolio and accounting logic in the backend, render API results in the client, and follow
the architecture rules in `AGENTS.md` (backend) and `Hodler.Mobile/AGENTS.md` (client).

## Support

Hodler is free and open source, with no ads, no account and no paywall. If it saves you time, a
one-off tip is welcome. It stays voluntary and unlocks nothing in the app.

<!--
  GitHub strips <script> from READMEs, so the interactive Buy Me a Coffee and Ko-fi widgets
  cannot run here. The buttons below are the providers' official static artwork, linked to the
  same destinations as the supplied widgets:

    Buy Me a Coffee: data-slug="upliftedrockband", data-color="#FFDD00"
    Ko-fi: page "O5O71E0KGT" (ko-fi.com/upliftedrockband), colour #72A4F2

  The repo's .github/FUNDING.yml already exposes the same links through GitHub's Sponsor button.

  Original widgets, kept here for a page that allows scripts:

  <script type="text/javascript" src="https://cdnjs.buymeacoffee.com/1.0.0/button.prod.min.js" data-name="bmc-button" data-slug="upliftedrockband" data-color="#FFDD00" data-emoji="" data-font="Cookie" data-text="Buy me a coffee" data-outline-color="#000000" data-font-color="#000000" data-coffee-color="#ffffff"></script>

  <script type='text/javascript' src='https://storage.ko-fi.com/cdn/widget/Widget_2.js'></script>
  <script type='text/javascript'>kofiwidget2.init('Support me on Ko-fi', '#72a4f2', 'O5O71E0KGT');kofiwidget2.draw();</script>
-->

<p align="center">
  <a href="https://github.com/sponsors/assemnabill"><img src="https://img.shields.io/badge/GitHub_Sponsors-Sponsor-EA4AAA?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" height="48"></a>
  <a href="https://www.buymeacoffee.com/upliftedrockband"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy me a coffee" height="48"></a>
  <a href="https://ko-fi.com/upliftedrockband"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support me on Ko-fi" height="48"></a>
</p>

## License

Hodler is and will remain free and open for everyone. It's licensed under **AGPL-3.0**: if you
modify, redistribute or deploy it (including as a web service), you must release your source code
under the same license and credit the original authors.

The full terms are in [LICENSE](LICENSE).

## Acknowledgments

Hodler would not work without the free and public services below, both at runtime and when the
embedded price seed is refreshed. Please respect their terms and rate limits; the defaults in
this repository are chosen to stay inside them.

### Free and public data sources

- [CoinDesk Data API](https://data-api.coindesk.com/) (powered by CryptoCompare) — historical
  daily Bitcoin candles for days newer than the embedded seed when an API key is configured.
  Free plans have small call quotas; keyless deployments skip it.
- [Bitstamp public market data](https://www.bitstamp.net/api/) — daily BTC/USD and BTC/EUR
  candles used to build the embedded price seed.
- [blockchain.info charts](https://www.blockchain.com/explorer/charts/market-price) — daily
  market price for the first year of the seed (2010–2011), before exchange candles are
  available.
- [European Central Bank reference rates](https://data.ecb.europa.eu/) — daily EUR exchange
  rates used to derive the CHF, GBP, TRY, PLN, HUF, CZK, NOK, RON, SEK and DKK history, and to
  fill BTC/EUR before Bitstamp's EUR pair starts.
- [CoinGecko API](https://www.coingecko.com/en/api) — keyless historical source for the most
  recent 365 days, used by the runtime fallback and when the seed is refreshed.
- [Bitpanda API](https://developers.bitpanda.com/) — current Bitcoin ticker used for real-time
  portfolio values, and the spot trade history imported when a Bitpanda account is connected.
- [Blockstream Esplora API](https://github.com/Blockstream/esplora/blob/master/API.md) —
  on-chain wallet transactions, address balances and fee data for watch-only wallets. Point
  `Bitcoin__BlockstreamUrl` at a self-hosted Esplora instance to avoid the public rate limit.
- [Kraken API](https://docs.kraken.com/api/) — ledger and trade history imported when a Kraken
  account is connected.

### Backend libraries

- [.NET](https://dotnet.microsoft.com/) and [.NET Aspire](https://learn.microsoft.com/dotnet/aspire/)
- [Entity Framework Core](https://learn.microsoft.com/ef/core/) and PostgreSQL
- [MediatR](https://github.com/jbogard/MediatR), [Mapster](https://github.com/MapsterMapper/Mapster)
  and [ZLinq](https://github.com/Cysharp/ZLinq)
- [SignalR](https://learn.microsoft.com/aspnet/core/signalr/), [Redis](https://redis.io/)
  and [NBitcoin](https://github.com/MetacoSA/NBitcoin)
- [CryptoClients.Net](https://github.com/JKorf/CryptoClients.Net) and
  [Bitpanda.RestClient](https://github.com/holardean/Bitpanda.RestClient)
- [xUnit](https://xunit.net/), [Moq](https://github.com/devlooped/moq) and
  [OpenTelemetry](https://opentelemetry.io/)

### Client libraries

- [Flutter](https://flutter.dev/), [flutter_bloc](https://bloclibrary.dev/) and
  [GetIt](https://pub.dev/packages/get_it)
- [Dio](https://pub.dev/packages/dio), [fl_chart](https://pub.dev/packages/fl_chart) and
  [signalr_netcore](https://pub.dev/packages/signalr_netcore)
- [dartz](https://pub.dev/packages/dartz), [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
  and [local_auth](https://pub.dev/packages/local_auth)

## Contact

- Bug reports and feature requests: [GitHub Issues](https://github.com/upliftedrockband/Hodler/issues)
- Releases and APKs: [GitHub Releases](https://github.com/upliftedrockband/Hodler/releases)
- Everything else: open an issue or start a discussion in the repository.
