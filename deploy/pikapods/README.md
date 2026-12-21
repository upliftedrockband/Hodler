# PikaPods

PikaPods hosts one container per app and provides PostgreSQL alongside it. Authors of apps in
their catalogue receive 20% of the pod revenue, paid quarterly once the balance reaches $50
([For App Developers](https://docs.pikapods.com/faq/app-developers.html)). Apps are added by
demand: suggest the app on <https://feedback.pikapods.com/>, gather votes, then email
`hello@pikapods.com`.

## How Hodler fits their requirements

| PikaPods requirement | Hodler |
| --- | --- |
| Open source, license allows commercial hosting | AGPL-3.0 |
| Official, unmodified Docker image published by the author | `ghcr.io/upliftedrockband/hodler` (amd64 + arm64), semver tags from release tags |
| Single container, one HTTP port, PostgreSQL provided by PikaPods | One container on port 8080; Redis is optional and not needed on PikaPods |
| Login enabled by default | Accounts are required; `REGISTRATION_MODE=FirstUserOnly` makes the first sign-up the owner and closes sign-up afterwards |
| Reasonable resources | One .NET process; background work is limited to wallet imports and the daily price sync |
| Actively developed, security fixes addressed | Regular releases; signed release images |
| Does not compete with the author's paid hosting | There is no official hosted instance |

## Pod configuration to propose

| Setting | Value |
| --- | --- |
| Image | `ghcr.io/upliftedrockband/hodler:<version>` |
| HTTP port | `8080` |
| Health check | `GET /health` |
| Persistent folder | `/data` (keys only, a few bytes; the portfolio lives in PostgreSQL) |
| Database | PostgreSQL, passed as `DATABASE_URL=postgres://user:pass@host:5432/db` or `POSTGRES_HOST`, `POSTGRES_PORT`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` |

Environment variables:

| Variable | Value | Notes |
| --- | --- | --- |
| `REGISTRATION_MODE` | `FirstUserOnly` | Required for a public pod. `Closed` is also valid once the owner exists. |
| `HODLER_SECRETS_DIR` | `/data/secrets` | Hodler generates its JWT and credential-encryption keys there on first start. Alternatively set `JWT_SECRET_KEY` and `API_KEY_ENCRYPTION_KEY` (32+ random characters each). |
| `BITCOIN_BLOCKSTREAM_URL` | `https://blockstream.info/api` | Optional: any Esplora-compatible API, e.g. the user's own Esplora server. |
| `MARKET_FEEDS_ENABLED` | `true` | Optional: `false` disables the news and fear-and-greed feeds. |

The container runs as a non-root user (uid 999); `/data` must be writable by it.

## Feedback-site suggestion (title + text)

**Title:** Hodler – self-hosted Bitcoin portfolio tracker

> Hodler is an open-source (AGPL-3.0), Bitcoin-only portfolio tracker. It builds one ledger from
> watch-only wallets (xpub/descriptor/address), exchange history (Kraken, Bitpanda and more) and
> manual trades, and calculates value, profit and loss, yearly performance and the tax-free
> amount on the server. It never asks for a seed phrase or a private key.
>
> It ships as one official multi-arch Docker image (web UI + API on port 8080) that only needs
> PostgreSQL, has login enabled by default (sign-up closes after the first account) and runs on
> a small pod. There is an Android app (F-Droid/GitHub) that connects to the same server.
>
> Source: https://github.com/upliftedrockband/Hodler

## Email to hello@pikapods.com (send after the suggestion has some votes)

**Subject:** App submission: Hodler (self-hosted Bitcoin portfolio tracker)

> Hi PikaPods team,
>
> I maintain Hodler (https://github.com/upliftedrockband/Hodler), an AGPL-3.0, Bitcoin-only
> portfolio tracker, and I'd like it to be considered for the PikaPods catalogue. It's suggested
> on your feedback site here: <feedback link>.
>
> It matches your developer requirements: one official multi-arch image
> (ghcr.io/upliftedrockband/hodler, semver tags), one HTTP port (8080, health check /health),
> PostgreSQL only (no Redis needed), login on by default with sign-up limited to the first
> account (REGISTRATION_MODE=FirstUserOnly), and no official hosted service competing with you.
> The persistent folder is /data, where Hodler keeps its generated keys
> (HODLER_SECRETS_DIR=/data/secrets); everything else lives in the database.
>
> The full pod configuration is here:
> https://github.com/upliftedrockband/Hodler/blob/main/deploy/pikapods/README.md
>
> I'd be glad to join the revenue-share programme and to adjust anything that makes the app
> easier to host for you.
>
> Thanks,
> <name>
