# DigitalOcean App Platform

`.do/app.yaml` defines the web service (Dockerfile build), a dev PostgreSQL
database and a dev Valkey (Redis-compatible) database. DigitalOcean injects the
database URLs as `DATABASE_URL` and `REDIS_URL`.

## Deploy with doctl

```bash
doctl auth init
doctl apps create --spec .do/app.yaml
```

## Deploy from the dashboard

1. Merge the change to `main`.
2. Open **App Platform > Create App > GitHub** and select
   `upliftedrockband/Hodler`, branch `main`.
3. DigitalOcean detects `Dockerfile` and `.do/app.yaml`.
4. Set the HTTP port to `8080` and the health check to `/health` if the UI does
   not import them from the spec.
5. Create the app.

The README button uses the dashboard flow and the repository on `main`.

## Notes

- The JWT secret is intentionally absent. The API derives a stable signing key
  from `DATABASE_URL` with HKDF. Rotating the database password invalidates
  sessions.
- `http_port` is `8080`, the .NET container default. If you add
  `ASPNETCORE_HTTP_PORTS`, keep it consistent with `http_port`.
- App Platform database bindables are resolved when the app is created; the
  `postgresql://` and `rediss://` URLs are normalized by the API.
- App Platform only offers **dev** databases for PostgreSQL and Valkey. A
  production database requires `production: true` and an existing
  `cluster_name`. The shipped spec uses dev databases to keep the one-click path
  inexpensive; switch both to managed production clusters before storing real
  data.
- `COIN_DESK_API_KEY` is optional. Set it in the app's environment variables (or
  as `ExternalApis__CoinDesk__ApiKey`) after creation to use CoinDesk; otherwise
  recent prices come from CoinGecko and older history from the embedded seed.
