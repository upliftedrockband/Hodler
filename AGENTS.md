# AGENTS.md

Hodler is an ASP.NET Core 10 Bitcoin portfolio tracker. This repo is backend-only; the Flutter web/mobile client lives in a separate repo/image (`ghcr.io/assemnabill/hodler-app`) and is copied into `wwwroot` during Docker builds. Don't look for UI code here.

## Build / test
- SDK is pinned to `10.0.203` in `global.json` (`rollForward: latestFeature`).
- `dotnet restore` -> `dotnet build --no-restore` -> `dotnet test --no-build`. This is exactly what CI runs; there is no lint, format, or typecheck step.
- Single test: `dotnet test Hodler.Domain.Tests --filter FullyQualifiedName~PortfolioSyncTransactionsTests`
- CI installs the Aspire workload (`dotnet workload install aspire`) before building; do the same if AppHost restore complains on a fresh machine.

## Run
- Intended dev entrypoint: `dotnet run --project Hodler.AppHost`. Aspire starts Postgres, Redis, pgweb, and the API at `http://localhost:5469` (Swagger at `/swagger`).
- `dotnet run` from the repo root does not work despite the README; there is no project file at the root.
- Running `Hodler.ApiService` alone requires Postgres and Redis plus `ConnectionStrings__hodler-db` and `ConnectionStrings__cache`; prefer AppHost.
- Outside Development, startup throws unless `Jwt__SecretKey` is set and at least 32 bytes. CoinDesk key: `ExternalApis__CoinDesk__ApiKey`.
- Publish compose artifacts with `aspire publish -o docker-compose-artifacts` (see `Hodler.AppHost/docker-compose-cmd`).

## Architecture
- Layers: Domain (models, ports, failures) <- Application (MediatR handlers, services, mappings) <- Integration.* (external APIs, EF/Postgres) <- ApiService (controllers, SignalR, DI). Contracts contains API DTOs and references Domain. Keep infrastructure out of Domain/Application.
- New endpoint: Contracts request/DTO -> controller inheriting `ApiController` (provides `UserId` from the JWT `sub` and exception-to-status mapping) -> MediatR command/query -> Application service/aggregate. Use Mapster `.Adapt<T>()`; mapping configs are auto-scanned from each assembly, so there is no central registration.
- Commands derive from `CommandHandler<TRequest,TResponse>` (one shared DB transaction, transient retries, outbox publish). Queries derive from `QueryHandler<TRequest,TResponse>`. Domain mutations belong on aggregates and enqueue `IDomainEvent`; don't publish events from controllers.
- Domain failures are classes under `<Feature>/Failures`; messages resolve from the `<Namespace>.Failures` `.resx` resource by class name. A new `Failure` without a matching resx entry throws `MissingFailureMessageException` at runtime.
- **Failures, results and retries:** model expected failures as `Failure` classes with a resx entry. Prefer returning `IResult`/`FailureResult`/`SuccessResult` over throwing. Throw `DomainException.CreateFrom(failure)` (or `failureCollection.ThrowIfAnyFailure()`) only at boundaries that cannot return a result, such as outbox event handlers. `CommandHandler`/`QueryHandler.ShouldRetry` retries every exception except `DomainException`/`AggregateDomainException`; authentication failures and caller cancellation are rejected before the filter. Do not add custom exception types for domain failures.
- **Domain vs queued events:** aggregates enqueue every event on `DomainEventQueue`. `AggregateRootRepository.StoreAsync` routes `IQueuedDomainEvent` instances to `IQueuedDomainEventStore`, which writes them to the outbox inside the command transaction. All other `IDomainEvent` instances go directly to `IDomainEventDispatcher` and run in-process. `OutboxMessageProcessor` later deserializes queued events and dispatches them through the same `IDomainEventDispatcher`. Both `PortfolioDisplayCurrencyChanged` and `BitcoinWalletConnected` are queued events. The processor records `DomainException`/`AggregateDomainException` without retrying; transient failures use the normal retry count.
- EF: Portfolio, User, BitcoinPrices and Outbox contexts share one scoped `NpgsqlConnection` so a command can transact across all of them. Register new contexts via `WebApplicationBuilderExtensions.AddSharedDbContext`; do not register them standalone. Resolving `DbContext` directly returns the last registered context — resolve by concrete type or `IEnumerable<DbContext>`.
- `HodlerDbInitializer` migrates every DbContext on startup and syncs historical BTC prices. Migration commands live in `Hodler.Integration.Repositories/AddMigration`; use per-context output dirs (`Migrations/Portfolio`, `Migrations/User`, `Migrations/BitcoinPrices`, `Migrations/Outbox`) and `--startup-project Hodler.ApiService`. Design-time factories read `HODLER_DB_CONNECTION`. `dotnet-ef` is not pinned in a local tool manifest.

## Tests
- xUnit. `Hodler.Domain.Tests` is pure domain; `Hodler.ApiService.Tests` uses Moq and has `InternalsVisibleTo` access to ApiService internals. No test needs a database or containers, and CI has no service setup — keep it that way.

## Deploy
- `docker-compose.yaml` reads `.env` (`POSTGRES_PASSWORD`, `CACHE_PASSWORD`, `COIN_DESK_API_KEY`) and runs `ghcr.io/assemnabill/hodler:dev`.
- WalletConnect config is runtime, not baked into the Flutter image: `WalletConnect__ProjectId` / `WalletConnect__RelayUrl` are bound to `WalletConnectOptions` and exposed anonymously at `GET /api/config/walletconnect`. `REOWN_RELAY_URL` is a WalletConnect relay WebSocket URL (`wss://relay.walletconnect.com` by default), not the Hodler API domain.
- Bitcoin wallets persist an `Addresses` `text[]` column only. The legacy `Address` column is backfilled into `Addresses` and dropped by `RemoveBitcoinWalletAddress`; `IBitcoinWallet.Addresses.Primary` is used for display. `ConnectBitcoinWalletRequest`, `BitcoinWalletDto`, and the Flutter models accept/expose `addresses` only.
- `BitcoinWallet.SyncAsync` re-imports the complete history on every sync and refuses to persist a wallet whose received/sent flows do not add up to the on-chain balance; there is no synthetic opening position. This also repairs wallets truncated by the legacy 25-transaction import.
- Wallet-connect commands load the portfolio by the JWT `sub` (`UserId`), never by `BitcoinWalletId`, and imports are rate-limited per user. `POST /api/Portfolio/Wallets/connect` only persists addresses and enqueues the queued `BitcoinWalletConnected` event; the outbox handler imports history asynchronously. Display-currency changes use the same queued-event path. `GET /api/config/walletconnect` is anonymous but rate-limited per IP and only returns a validated `wss://` relay and a validated project id.
- `BitcoinBlockchainService` paginates Blockstream `/address/{address}/txs/chain/{last_seen_txid}` (25 per page), includes `/txs/mempool`, deduplicates by txid across addresses, and uses `DateTimeOffset.UtcNow` for unconfirmed transactions. Live tests are opt-in with `HODLER_RUN_LIVE_TESTS=1` and `Category=Integration`.
- Pushes to `main`/`dev` run build + test. Docker publishing tags `:dev` from `dev`, `:latest`/semver from tags, and pins the separately built Flutter UI image by digest. The iOS workflow references Flutter files that are not in this repo.
