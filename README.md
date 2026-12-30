<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Hodler.Mobile/assets/logo/hodler-lockup-stacked.svg">
    <img src="Hodler.Mobile/assets/logo/hodler-lockup-stacked-on-light.svg" alt="Hodler" width="160">
  </picture>
</h1>

<p align="center">
  <strong>Your Bitcoin. In perspective.</strong><br>
  A self-hosted, Bitcoin-only portfolio tracker for Android and the web. One ledger for every
  wallet, exchange account and manual trade, running on a server you control.
</p>

<p align="center">
  <a href="https://github.com/upliftedrockband/Hodler/releases/latest"><img src="https://img.shields.io/badge/release-v1.2.4-F7931A?style=flat-square&labelColor=111111&logo=github&logoColor=white" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0-A42E2B?style=flat-square&labelColor=111111" alt="AGPL-3.0"></a>
</p>

https://github.com/user-attachments/assets/739c430b-e3f3-4009-b77d-b7ff2e664599

<p align="center">
  <img src="docs/images/hero-devices.png" alt="The same Hodler portfolio on a laptop, a tablet and a phone" width="100%">
</p>
<p align="center"><sub>Android app and responsive web/PWA client, backed by your own Hodler server</sub></p>

Hodler puts your bitcoin in one place: holdings, live values, profit and loss, yearly performance
and the tax-free amount, calculated on your own server.

- **No account with a third party.** No ads, no telemetry and no paywall.
- **Watch-only, always.** Hodler reads public chain data and exchange history. It never asks for a
  seed phrase, a private key or a signature.
- **Your server owns the numbers.** Every client shows the same ledger and results, so the phone,
  tablet and browser never disagree.

## Features

- **One ledger** — manual buys, sells and transfers, exchange trade history and watch-only wallet
  transactions, with notes and explorer links.
- **Exchange sync** — import Bitcoin trade history from Kraken, Binance, Bybit, Coinbase, KuCoin,
  Bitpanda and other supported exchanges.
- **Watch-only wallets** — connect a hardware-wallet descriptor or extended public key, or any
  single Bitcoin address. Hodler imports the history and reconciles it against the chain.
- **Portfolio tracking** — live valuation, value chart, holdings, net invested, profit/loss, ROI,
  weighted average cost and yearly performance.
- **Tax awareness** — configurable exemption period and a tax-free amount calculated with FIFO.
- **Multi-currency** — USD, EUR, CHF, GBP, TRY, PLN, HUF, CZK, NOK, RON, SEK and DKK.
- **Encrypted backups** — export and restore a portfolio without a vendor account. Plain-text
  exports require an explicit confirmation.
- **Client** — Android and web/PWA, light and dark themes, privacy mode, JWT login, TOTP two-factor
  authentication, biometric unlock on Android, and English, German, Spanish, Farsi and Arabic.
- **Self-hosting** — one Docker image for amd64 and arm64, with PostgreSQL and optional Redis.

## Install

### Android

<p align="center">
  <a href="https://github.com/upliftedrockband/Hodler/releases"><img src="https://github.com/machiav3lli/oandbackupx/raw/034b226cea5c1b30eb4f6a6f313e4dadcbb0ece4/badge_github.png" alt="Get it on GitHub" height="100"></a>&nbsp;&nbsp;
  <a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22app.upliftedrockband.hodler%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fupliftedrockband%2FHodler%22%2C%22author%22%3A%22upliftedrockband%22%2C%22name%22%3A%22Hodler%22%7D"><img src="https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png" alt="Get it on Obtainium" height="100"></a>
</p>

Download the latest APK from [GitHub Releases](https://github.com/upliftedrockband/Hodler/releases),
or use [Obtainium](https://obtainium.imranr.dev/) to install from the same releases and get updates
automatically.

### Self-hosting and app stores

<p align="center">
  <strong>Available on</strong><br/><br/>
  <a href="https://github.com/upliftedrockband/umbrel-app-store"><img src="https://img.shields.io/badge/Umbrel-Community%20App%20Store-F7931A?style=for-the-badge&labelColor=111111&logo=umbrel&logoColor=white" alt="Umbrel Community App Store"></a>
  <a href="https://community-registry.start9.com/"><img src="https://img.shields.io/badge/Start9-Community%20Registry-F7931A?style=for-the-badge&labelColor=111111" alt="Start9 Community Registry"></a>
</p>

<p align="center">
  <strong>Deploy with One Click</strong><br/><br/>
  <a href="https://zenith.hosting/host/hodler"><img src="https://cdn.zenith.hosting/buttons/deploy-with-zenith.svg" alt="Deploy with Zenith"></a>
</p>

- **Start9** — live in the [Start9 Community Registry](https://community-registry.start9.com/).
- **Umbrel** — [Community App Store](https://github.com/upliftedrockband/umbrel-app-store).
- **PikaPods** — [vote for Hodler](https://feedback.pikapods.com/posts/1326/hodler-self-hosted-bitcoin-portfolio-tracker)
  to help bring it to PikaPods.

## Quick start

Requires Docker and Docker Compose.

```bash
git clone https://github.com/upliftedrockband/Hodler.git
cd Hodler
cp .env.example .env
# Edit .env: set strong passwords and a random JWT_SECRET_KEY (openssl rand -hex 32).
docker compose up -d
```

Open <http://localhost:8080>. The image runs the API and embedded web client; point the Android app
at the same server to use it on your phone. For any instance reachable from the internet, set
`REGISTRATION_MODE=FirstUserOnly` or `Closed`.

### Configuration

`.env.example` documents every setting. The main options in `.env` are:

| Variable | Purpose |
| --- | --- |
| `POSTGRES_PASSWORD` | Password for the bundled PostgreSQL database. |
| `CACHE_PASSWORD` | Password for the bundled Redis cache. Redis is optional; without it the API uses an in-memory cache, so run a single instance. |
| `JWT_SECRET_KEY` | **Required outside Development.** Signs sessions and, unless `API_KEY_ENCRYPTION_KEY` is set, encrypts stored exchange credentials. Generate one with `openssl rand -hex 32`. |
| `API_KEY_ENCRYPTION_KEY` | Optional dedicated key for exchange credentials. |
| `BITCOIN_ESPLORA_URL` | Esplora API used for wallet history (`https://mempool.space/api` by default). Use your own mempool/Esplora instance for privacy and to avoid the public rate limit. |
| `REGISTRATION_MODE` | `Open` (default), `FirstUserOnly` (the first account becomes administrator and sign-up closes) or `Closed`. |
| `MARKET_FEEDS_ENABLED` | Default for the optional news and fear-and-greed feeds. Administrators can also switch them off in **Settings → Administration**. |
| `HODLER_SECRETS_DIR` | Optional directory where generated keys are stored when explicit secrets are not provided. Back it up with the database. |

### Security

- Hodler is watch-only: it never asks for a seed phrase, private key or signature.
- Exchange API credentials are encrypted at rest and only returned masked.
- Put Hodler behind an HTTPS reverse proxy. Administrators can create and manage accounts in
  **Settings → Administration**.

### Wallets and exchanges

Connect a watch-only descriptor or extended public key from BitBox02, Coldcard, Ledger, Trezor,
Keystone or Liana, or paste any Bitcoin receive address. For exchanges, add read-only API keys and
Hodler imports the Bitcoin trade history; supported exchanges include Kraken, Binance, Bybit,
Coinbase, KuCoin and Bitpanda.

## Development

Hodler has a .NET 10 backend at the repository root and a Flutter 3.44.7 client in `Hodler.Mobile/`.

### Backend

```bash
dotnet restore
dotnet build --no-restore
dotnet test --no-build

# Local stack: PostgreSQL, Redis, the API and the Flutter web dev server.
dotnet workload install aspire
dotnet run --project Hodler.AppHost
```

The API runs at `http://localhost:5469` when started by the AppHost, with Swagger at `/swagger`.

### Client

```bash
cd Hodler.Mobile
flutter pub get

flutter run -d chrome          # web
flutter run                    # device or emulator
flutter test --concurrency=2
flutter analyze
flutter gen-l10n               # after editing lib/l10n/*.arb

flutter build apk --release
flutter build web --release --base-href "/" --pwa-strategy offline-first
```

## Contributing

Contributions are welcome. Fork the repository, create a feature branch, add or update tests, and
open a pull request describing the change.

## Support

Hodler is free and open source, with no ads, no account and no paywall. If it saves you time,
voluntary support keeps the work going and unlocks nothing in the app.

- [Buy Me a Coffee](https://buymeacoffee.com/upliftedrockband)
- [Ko-fi](https://ko-fi.com/upliftedrockband)
- [Patreon](https://patreon.com/uplifted_rockband)
- [Liberapay](https://liberapay.com/uplifted-rockband)
- Bitcoin on-chain: `bc1qs7khfzcj04z6664xdp7mkn9vn9vdkvkltd6sua`

## License

Hodler is licensed under **AGPL-3.0**. If you modify, redistribute or deploy it, including as a web
service, release your source code under the same license and credit the original authors. See
[LICENSE](LICENSE).

## Acknowledgments

Hodler builds on open-source software and public data. Price data comes from CoinGecko, Bitpanda,
Bitstamp and the European Central Bank; wallet history comes from an Esplora API (mempool.space by
default); exchange history comes from the exchanges you connect.

## Contact

- Bug reports and feature requests: [GitHub Issues](https://github.com/upliftedrockband/Hodler/issues)
- Releases and APKs: [GitHub Releases](https://github.com/upliftedrockband/Hodler/releases)
