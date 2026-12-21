# Hodler for StartOS

[Hodler](https://github.com/upliftedrockband/Hodler) is a self-hosted, watch-only Bitcoin
portfolio tracker. This repository packages it as a StartOS service.

## How the package works

| Piece | What it does |
| --- | --- |
| `main` image | The upstream multi-arch image `ghcr.io/upliftedrockband/hodler` (API + web app, port 8080). |
| `postgres` image | PostgreSQL 16 in its own subcontainer, listening on 127.0.0.1 only, data in the `db` volume. |
| `store.json` | Generated once in the `startos` volume: the database password, the session signing key and the exchange-credential encryption key, plus the Esplora URL and the market-feed switch. Missing secrets are generated on every init; existing ones are never replaced. |
| Interface | One `ui` interface (HTTP 8080) reachable over Tor and the LAN. The Android app uses the same address. |
| Backups | `pg_dump` of the database plus the `startos` volume. |
| Action | **Configure**: Esplora API URL and the optional news/fear-and-greed feeds. |

Sign-up is limited to the first account (`REGISTRATION_MODE=FirstUserOnly`).

## Building

Requirements: Docker with buildx, Node.js 22+, `make`, `start-cli` and a StartOS workspace
(`start-cli s9pk init-workspace`).

```bash
npm ci
npm run check
make            # both architectures
make x86        # or: make arm
make install    # sideload to the StartOS host configured in the workspace
```
