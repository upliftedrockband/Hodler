# Deployment guide

Hodler is one container (`ghcr.io/upliftedrockband/hodler`) plus PostgreSQL and
Redis. The API normalizes the connection strings that each platform injects, so
the same image runs everywhere:

| Platform | Repository file | One-click support |
| - | - | - |
| Render | `render.yaml` | Blueprint sync from the default branch |
| DigitalOcean | `.do/app.yaml` | App Platform spec (dashboard or `doctl`) |
| Railway | `.railway/railway.ts` | Railway IaC (`railway config apply`) |
| Zenith | `zenith-compose.yml` | Published Zenith app |
| TryDirect | `stacker.yml` | Published marketplace stack |
| PikaPods | no repo file | Published PikaPods app (image + addons) |

Every platform needs a PostgreSQL database and a Redis instance. The API reads
any of these shapes, in this order:

| Setting | Accepted variables |
| - | - |
| Database | `ConnectionStrings__hodler-db`, `DATABASE_URL`, `POSTGRES_*`, `PG*` |
| Redis | `ConnectionStrings__cache`, `REDIS_URL`, `CACHE_*`, `REDIS_*` |
| HTTP port | `PORT` (platform) or `ASPNETCORE_HTTP_PORTS`; an explicit `ASPNETCORE_URLS` wins |
| JWT secret | `JWT_SECRET_KEY`, `Jwt__SecretKey`, or derived from the database credential |
| CoinDesk key | `COIN_DESK_API_KEY` or `ExternalApis__CoinDesk__ApiKey` |
| Exchange key | `JWT_SECRET_KEY` (primary) or `API_KEY_ENCRYPTION_KEY` (fallback) |

`PORT` takes precedence over the image's default `ASPNETCORE_HTTP_PORTS=8080`, so
platforms that inject a routing port work without extra configuration. Compose
sets `ASPNETCORE_HTTP_PORTS=5469` directly and does not set `PORT`.

`postgres://` / `postgresql://` and `redis://` / `rediss://` URLs are converted
to Npgsql and StackExchange.Redis formats automatically. A `rediss://` URL
enables TLS for Redis.

## Secrets

- `COIN_DESK_API_KEY` is **optional**. Without it, recent daily closes come from
  CoinGecko's public API and older history comes from the price seed embedded in
  the image.
- `JWT_SECRET_KEY` is optional on managed platforms. When it is missing the API
  derives a stable signing key from the database connection string with HKDF and
  logs a warning. Rotating the database password invalidates existing sessions.
  An explicit `JWT_SECRET_KEY`/`Jwt__SecretKey` (including an appsettings value)
  is never overwritten by that derivation. The same secret is the primary
  exchange-credential key, so setting `JWT_SECRET_KEY` (or
  `API_KEY_ENCRYPTION_KEY`) before rotating the database credential keeps
  connected exchange keys decryptable. Existing credentials are decrypted with
  the configured secrets plus the database-derived key, and values that only a
  fallback key can read are re-encrypted with the primary key at startup, so
  changing which one is primary does not lose data.
- `API_KEY_ENCRYPTION_KEY` is optional. When set it is tried as a fallback while
  reading stored credentials; new credentials use the JWT key. If the JWT key is
  derived from the database connection (no explicit `JWT_SECRET_KEY`), an
  explicit `API_KEY_ENCRYPTION_KEY` becomes the primary key instead, so rotating
  the database password does not orphan stored credentials. Set it only when you
  want to separate credential encryption from the JWT key.

## Health

Readiness: `GET /health`  
Liveness: `GET /alive`

Both endpoints are mapped in every environment. Use `/health` for platform
health checks.

## Publishing the catalog entries

The repository configs are enough for Render and DigitalOcean. Railway,
Zenith, TryDirect and PikaPods publish from an account-specific catalog, so the
maintainer must run the publication steps in the platform guides below after the
change lands on the default branch. The README buttons point at the repository
until those public URLs exist.
