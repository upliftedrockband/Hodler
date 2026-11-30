# Hodler 🪙

## Description

This project, developed in ASP.NET Core using C# 13.0, serves as
a Bitcoin investment tracker that simplifies portfolio management for investors, offering seamless integration with popular exchanges, tax-aware insights, and real-time profit/loss analysis. 

We aim to empower Bitcoin holders with a secure and simple tool that demystifies complex tax regulations and provides clear, actionable financial intelligence.

## Features

- Self-Hosting: Take control of your own data by self hosting hodler in your home lab
- User Authentication: create accounts and log in securely
- All your transactions in one place: Track your transactions by adding, editing and removing them
- Data Import and Synchronization: Automatic import of transaction history from connected exchanges
- Portfolio Tracking: Real-time updates of BTC prices and portfolio values, total BTC holdings, overall profit/loss and much more
- Reporting: Provide transaction history and performance reports
- Beutiful and Simple: intuitive, user-friendly interface with clear visualizations of data and insights

## Prerequisites

Ensure you have the following installed:

- [.NET SDK 10.0](https://dotnet.microsoft.com/download)

## Installation

1. Clone the repository:
    ```bash
    git clone https://github.com/assemnabill/Hodler.git
    cd Hodler
    ```
2. Restore .NET dependencies:
    ```bash
    dotnet restore
    ```
3. Configure the historical price provider:

Hodler reads historical daily Bitcoin prices from the
[CoinDesk Data API](https://data-api.coindesk.com/) (powered by CryptoCompare) and needs an
API key. The key is free to create, but the free plan is heavily rate limited (roughly 1
request per second, 10 per minute, 100 per hour, 100 per day and 100 per 30 days at the time
of writing), so check your plan limits before importing a long history.

```json
{
   "ExternalApis": {
      "CoinDesk": {
         "ApiKey": "your_api_key_here",
         "PageRequestIntervalMilliseconds": 1100,
         "FailureCooldownMinutes": 5,
         "RateLimitFallbackMinutes": 60
      }
   }
}
```

- `PageRequestIntervalMilliseconds` is the pause between the paginated history requests. The
  default respects the one-request-per-second limit of the free plans.
- `FailureCooldownMinutes` pauses the client after a generic failure so a page read cannot
  hammer the API.
- `RateLimitFallbackMinutes` is used only when a `429` response carries no reset information;
  otherwise the reset reported by CoinDesk is honoured.

When CoinDesk answers `429 Too Many Requests`, Hodler records the reset instant in the
distributed cache and stops requesting prices on every instance until it expires. Requests that
need a price keep working with the values already stored in the database. Today's candle is
never requested from the historical endpoint: it is still open, so the current spot price (see
the Bitpanda acknowledgement below) is stored as today's price instead. Closed ranges are
downloaded in pages of at most 2000 days, and only for dates that are missing from the database.

Exchange API credentials are encrypted at rest with AES-256-GCM. Set a random
secret of at least 32 characters to keep that encryption key independent from
the JWT signing key:
```bash
export ApiKeyEncryption__Key="<random 32+ character secret>"
```
If `ApiKeyEncryption__Key` is not set, a separate AES-256 key is derived from
`Jwt__SecretKey` with HKDF, so existing deployments keep working. Existing
plaintext rows are transparently re-encrypted the next time the user is saved.
API responses only ever expose a masked form such as `kr........51d`, never the
full credential.

## Usage

1. Run the application in the development mode:
    ```bash
    dotnet run
    ```

## Testing
Run unit tests using the following command:

```bash
  dotnet test
```

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository.
2. Create a new branch for your feature:
    ```bash
    git checkout -b feature-name
    ```
3. Commit your changes and push to your forked repository.
4. Open a Pull Request in this repository, describing your changes.

## License

This project is licensed under the [LICENSE NAME] license. See the `LICENSE` file for more details.

## Acknowledgments

Hodler would not work without the free and public services below, both at runtime and when the
embedded price seed is refreshed. Please respect their terms and rate limits; the defaults in
this repository are chosen to stay inside them.

### Free and public data sources

- [CoinDesk Data API](https://data-api.coindesk.com/) (powered by CryptoCompare) — historical
  daily Bitcoin candles for the days that are newer than the embedded seed. Requires an API key;
  free plans have small call quotas (see
  [Configure the historical price provider](#installation)).
- [Bitstamp public market data](https://www.bitstamp.net/api/) — daily BTC/USD and BTC/EUR candles
  used to build the embedded price seed.
- [blockchain.info charts](https://www.blockchain.com/explorer/charts/market-price) — daily market
  price for the first year of the seed (2010–2011), before exchange candles are available.
- [European Central Bank reference rates](https://data.ecb.europa.eu/) — daily EUR exchange rates
  used to derive the CHF, GBP, TRY, PLN, HUF, CZK, NOK, RON, SEK and DKK history, and to fill BTC/EUR before
  Bitstamp's EUR pair starts.
- [CoinGecko API](https://www.coingecko.com/en/api) — fallback for the most recent 365 days when
  the seed is refreshed (free plan window).
- [Bitpanda API](https://developers.bitpanda.com/) — current Bitcoin ticker used for real-time
  portfolio values, and the spot trade history imported when a Bitpanda account is connected.
- [Blockstream Esplora API](https://github.com/Blockstream/esplora/blob/master/API.md) — on-chain
  wallet transactions, address balances and fee data for watch-only wallets. You can point
  `Bitcoin__BlockstreamUrl` at a self-hosted Esplora instance to avoid the public rate limit.
- [Kraken API](https://docs.kraken.com/api/) — ledger and trade history imported when a Kraken
  account is connected.

### Libraries and frameworks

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

## Contact

For queries or collaborations, reach out at [your-email@example.com].

## Historical price seed

Hodler ships a gzip CSV of daily Bitcoin closes embedded in
`Hodler.Integration.Repositories` (`BitcoinPrices/Seed/bitcoin-prices.csv.gz`). On startup
`HodlerDbInitializer` imports the missing rows before the CoinDesk tail sync, so a fresh
installation has the full history of every display currency without spending API quota. Rows
that already exist are never overwritten.

- Range: 2010-08-18 to the day before the seed was generated. Bitcoin did not trade before
  2010-07-17, and none of the free sources have a price for its first month of trading, so the
  file starts at 2010-08-18 (nothing is invented for 2008–2010).
- USD: Bitstamp daily closes (2011-08 and later), blockchain.info daily averages before that.
- EUR: Bitstamp BTC/EUR closes (2016-04 and later), otherwise derived from BTC-USD and the ECB
  EUR/USD reference rate.
- CHF, GBP, TRY, PLN, HUF, CZK, NOK, RON, SEK, DKK: BTC-EUR × the ECB reference rate of the day. Rates are
  forward filled over weekends and TARGET holidays, so every BTC day has a value.
- `bitcoin-prices.seed.json` next to the CSV records the generated date, sources and row count
  per currency.

Set `Bitcoin__PricesSeed__Enabled=false` to skip the import (for example when the table is
already populated and you want a faster startup). After the seed, CoinDesk is only used for days
newer than the file, and today's price comes from the current ticker.

### Refreshing the seed

The one-off tool lives in `tools/Hodler.PriceHistoryImport` and is not part of the runtime:

```bash
# write a fresh seed from the free sources (no database needed)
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

`build` caches every raw response under `.price-cache/`, so re-runs do not hit the APIs again.
CoinGecko is the fallback for missing days within the last 365 days (the free plan window), and
`--eur-from-usd` derives BTC/EUR from BTC/USD and the ECB instead of using Bitstamp's pair.
Scheduled releases can run `build` before tagging, which keeps the newest gap at a few weeks at
most; the runtime CoinDesk sync fills the rest.

## Full transaction history

Wallet connections persist every address the client sends.
`POST /api/Portfolio/Wallets/connect` accepts an
`addresses` array (the first entry becomes the wallet's primary address); the
API and the Flutter models expose `addresses` only. The legacy `Address` column
is backfilled into `Addresses` and then dropped by the
`RemoveBitcoinWalletAddress` migration.

Watch-only wallets (for example BitBox) send the account's `Descriptor (wpkh)`
or a bare extended public key as the single `addresses` entry. The connect
endpoint detects it and parses it with NBitcoin: `wpkh`, `sh(wpkh)`, `pkh` and
key-path `tr` descriptors are supported, as are bare `xpub`, `zpub` and `ypub`
keys (the SLIP-132 prefix selects native or wrapped SegWit). Whitespace,
Markdown escaping and the descriptor checksum are ignored. The derived primary
address is stored together with the descriptor in the `Descriptor` column added
by the `AddBitcoinWalletDescriptor` migration. The background import scans the
receive and change chains up to the BIP44 gap limit (20 consecutive unused
addresses) and persists the discovered range, so addresses used after the
initial import are picked up on the next sync.

The connect endpoint only persists addresses and enqueues a
`BitcoinWalletConnected` domain event. The transactional outbox processor runs
the Blockstream import after the request commits, so connecting returns
immediately even for wallets with long histories. Display-currency revaluation
uses the same queued-event path, so it also runs off the request thread.
Synchronization walks
Blockstream's paginated `txs/chain` endpoint for every address until the
address' own reported transaction count is reached (a busy address can require
thousands of pages), includes the mempool page, merges transactions shared by
multiple addresses, and uses the current time for unconfirmed transactions
instead of the zero `block_time` value. After the import the sync verifies that
the net of all received/sent flows equals the wallet balance. A mismatch is
recorded as a domain failure instead of fabricating an opening position.

The public Blockstream API starts throttling after roughly 600 page requests, so
extremely busy addresses (the genesis address has 67,504 transactions, i.e.
~2,700 pages) cannot be imported transaction by transaction. The importer
therefore fetches the newest `MaxTransactionsPerAddress` transactions (2,000 by
default) and the portfolio aggregates the *older* net from the on-chain
statistics, so holdings still match the chain exactly. Only a complete history
is reconciled field by field: if a complete import does not add up to the
balance the sync fails with `BitcoinWalletHistoryMismatchFailure` instead of
storing inconsistent data.

Tune the import with `Bitcoin__BlockstreamUrl`, `Bitcoin__MaxTransactionsPerAddress`
and `Bitcoin__PageRequestIntervalMilliseconds` (`BITCOIN_*` in `.env`). Point
`BlockstreamUrl` at a self-hosted Esplora instance to remove the public rate
limit and raise the import depth. `GET /api/Portfolio/Wallets` always returns the
250 most recent transactions plus `totalTransactionCount`.

Wallet-connect imports are rate-limited per user, and the public configuration
endpoint is rate-limited per IP. Relay URLs are required to be `wss://` (or
loopback `ws://`), and project ids are validated before they are exposed.

Live proof-of-concept tests use public Bitcoin addresses and are opt-in:

```bash
HODLER_RUN_LIVE_TESTS=1 dotnet test --filter Category=Integration
```
