<p align="center">
  <img src="icon.svg" alt="Hodler Logo" width="21%">
</p>

# Hodler on StartOS

> Everything not listed in this document should behave the same as upstream
> Hodler. If a feature, setting, or behavior is not mentioned here,
> the upstream documentation is accurate and fully applicable — see the
> Documentation section of `instructions.md` for links.

[Hodler](https://github.com/upliftedrockband/Hodler) is a watch-only Bitcoin portfolio tracker: one ledger built from wallet descriptors, extended public keys, addresses, exchange history and manual transactions.

---

## Table of Contents

- [Image and Container Runtime](#image-and-container-runtime)
- [Volume and Data Layout](#volume-and-data-layout)
- [File Models](#file-models)
- [Dependencies](#dependencies)
- [Network Access and Interfaces](#network-access-and-interfaces)
- [Installation and First-Run Flow](#installation-and-first-run-flow)
- [Actions](#actions)
- [Tasks](#tasks)
- [Health Checks](#health-checks)
- [Backups and Restore](#backups-and-restore)
- [Limitations and Differences](#limitations-and-differences)
- [Quick Reference for AI Consumers](#quick-reference-for-ai-consumers)

---

## Image and Container Runtime

The service runs two containers: Hodler, which serves the API and the web client from one process, and PostgreSQL.

| Subcontainer   | Image                                                            | Purpose                       |
| -------------- | ---------------------------------------------------------------- | ----------------------------- |
| `hodler-sub`   | Official `ghcr.io/upliftedrockband/hodler` image                 | API and web client            |
| `postgres-sub` | Official PostgreSQL (Alpine), unmodified                         | Database, on `127.0.0.1` only |

Both use their image's entrypoint and run on x86_64 and aarch64. The web client bundles its own renderer and loads no third-party CDN. Redis, optional upstream, is not included, so Hodler caches in memory.

## Volume and Data Layout

Everything Hodler stores is in PostgreSQL; its own container has no volume.

| Volume    | Mounted at                              | Contents                           |
| --------- | --------------------------------------- | ---------------------------------- |
| `db`      | `/var/lib/postgresql` in `postgres-sub` | The database, in `data/`           |
| `startos` | Not mounted in any container            | `store.json`: secrets and settings |

Wallet descriptors, extended public keys and addresses are stored in the database unencrypted. Exchange API credentials are encrypted with a key held in `store.json`.

## File Models

The package keeps one file, `store.json` on the `startos` volume, and passes its values to the containers as environment variables on every start. Hodler has no configuration file of its own.

| Key                   | Origin                                                  | Used as                                                                                     |
| --------------------- | ------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| `postgresPassword`    | Generated when missing                                  | Database password. PostgreSQL adopts it only when it creates the database, so don't edit it |
| `jwtSecretKey`        | Generated when missing                                  | Signs sessions. Changing it signs everyone out                                              |
| `apiKeyEncryptionKey` | Generated when missing                                  | Encrypts exchange credentials. Losing it makes stored ones unreadable                       |
| `esploraUrl`          | mempool.space's public API, then the **Configure** action | Where wallet history is read                                                             |

A hand edit survives, and changing any key restarts the containers that use it.

`REGISTRATION_MODE` closes sign-up after the first account. `ForwardedHeaders__KnownProxies__0` limits `X-Forwarded-For` to the StartOS proxy. `Bitcoin__AutoDetectLocalEsplora=false` disables probing local hostnames at startup so only the configured `esploraUrl` is used.

The news and fear-and-greed switch is Hodler's own setting, stored in the database.

## Dependencies

None. An Esplora server is needed for wallet history, and it can be any URL the server can reach. The StartOS **Mempool** service is not compatible (it lacks the paged address-history endpoints Hodler uses).

## Network Access and Interfaces

Hodler exposes one interface, and makes its own outbound requests.

| Interface | Type | Port | Protocol | Purpose                                        |
| --------- | ---- | ---- | -------- | ---------------------------------------------- |
| `ui`      | `ui` | 8080 | HTTP     | Web client, REST API and live-update WebSocket |

Outbound, Hodler contacts the configured Esplora server with wallet addresses; CoinGecko, Bitpanda and blockchain.info for prices; `cointelegraph.com`, `bitcoinmagazine.com` and `alternative.me` for the optional feeds; and any exchange the user connects.

## Installation and First-Run Flow

Installation generates the secrets and asks the user for nothing. The first person to open the web UI creates the administrator account, and sign-up then closes. An instance holds no data before that, so a stranger who signs up first gains nothing, and the owner finds registration closed.

On first start Hodler creates its tables and imports daily prices back to 2010, which takes a few seconds. The log shows errors about missing `OutboxMessages` and `AspNetUsers` tables while that runs; they are harmless and appear only on first start.

Deleting the last account inside Hodler opens sign-up again.

## Actions

Two user-facing actions: one setting and one recovery tool.

### Configure (`configure`)

- **When to run it:** before adding wallets, to keep their addresses away from public providers; or to change the Esplora server.
- **What it changes:** `esploraUrl` in `store.json`. Wallets already added keep their imported history.
- **Cost:** both containers restart, a few seconds of downtime.
- **Repeat safety:** idempotent. The URL is not tested; a wrong one shows up as wallets whose sync fails.

### Reset Administrator Password (`reset-password`)

- **When to run it:** an administrator is locked out. Other accounts are reset by an administrator inside Hodler.
- **What it changes:** the chosen account's password hash in the database, and its refresh token. Sessions already open last until their access token expires, up to 15 minutes. Two-factor authentication is untouched.
- **Cost:** immediate, no restart.
- **Repeat safety:** each run issues a new password and invalidates the last.
- **Outputs:** the account's email and new password.

Five failed sign-ins lock an account for 15 minutes, during which Hodler answers even the right password with "Invalid email or password". A reset does not lift that. The count is in memory, so restarting the service does.

## Tasks

None. The service never waits on a prompt.

## Health Checks

Two checks, one per container.

- **Database:** runs `pg_isready`. A failure means PostgreSQL is not accepting connections; read the log for the reason.
- **Web Interface:** requests `/api/auth/registration`, which reads the accounts table, with a two-minute grace period. Success means Hodler is serving and its database is migrated and reachable. It says nothing about Esplora, the price sources or an exchange: look in the log when wallets or prices don't update. A failure while **Database** is healthy points to a migration or startup error in the log.

## Backups and Restore

The database is dumped with `pg_dump` and replayed on restore, and the `startos` volume is copied. The `db` volume's own files are not captured.

Restoring brings back accounts, portfolios, wallets, exchange connections and the keys that decrypt them. Nothing needs re-entering. Prices missed since the backup are fetched on the next start.

## Limitations and Differences

1. Sign-up cannot be opened to the public.
2. The StartOS **Mempool** service cannot replace Esplora: it lacks the paged address-history endpoints Hodler uses, so wallets with history fail to sync.
3. Hodler sends a one-year HSTS header for its hostname, and the package cannot turn it off. A browser that trusts the server's certificate will then refuse plain-HTTP access to other services on the same hostname, even on other ports.
4. The Android app does not trust a user-installed root CA, so it cannot use the server's own HTTPS certificate.

---

## Quick Reference for AI Consumers

```yaml
package_id: hodler
image: ghcr.io/upliftedrockband/hodler
architectures: [x86_64, aarch64]
subcontainers: [hodler-sub, postgres-sub]
volumes:
  db: /var/lib/postgresql
  startos: not mounted
file_models:
  - store.json
startos_managed_env_vars:
  - POSTGRES_HOST
  - POSTGRES_PORT
  - POSTGRES_USER
  - POSTGRES_PASSWORD
  - POSTGRES_DB
  - PGDATA
  - JWT_SECRET_KEY
  - API_KEY_ENCRYPTION_KEY
  - REGISTRATION_MODE
  - BITCOIN_ESPLORA_URL
  - Bitcoin__AutoDetectLocalEsplora
  - ASPNETCORE_HTTP_PORTS
  - ForwardedHeaders__KnownProxies__0
dependencies: none
interfaces:
  ui: { type: ui, port: 8080 }
actions:
  - configure
  - reset-password
tasks: none
health_checks:
  - postgres
  - hodler
```
