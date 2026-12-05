# PikaPods

PikaPods runs a container image and manages the database and cache as addons.
There is no repository file to commit; the app is published in the PikaPods
catalog or imported as a custom app.

## Custom app

1. Open the PikaPods dashboard and choose **Add app > Custom**.
2. Use image `ghcr.io/upliftedrockband/hodler:latest`.
3. Expose container port `8080` and set the health check to `/health`.
4. Add the PostgreSQL and Redis addons.
5. Map the addon credentials:
   - Database: `DATABASE_URL` (the addon's connection URL), or
     `POSTGRES_HOST`, `POSTGRES_PORT`, `POSTGRES_USER`, `POSTGRES_PASSWORD`,
     `POSTGRES_DB`.
   - Cache: `REDIS_URL`, or `CACHE_HOST`, `CACHE_PORT`, `CACHE_PASSWORD`.
6. Set `ASPNETCORE_ENVIRONMENT=Production`.
7. Leave `JWT_SECRET_KEY` empty to derive it from the database, or set a random
   secret of at least 32 characters.
8. Optionally set `COIN_DESK_API_KEY`; without it the app uses CoinGecko for
   recent prices and the embedded seed for older history.

## Publish a one-click app

PikaPods catalog entries are created from the PikaPods account, not from this
repository. After the image is published:

1. Deploy the custom app above once and verify `/health` and the web UI.
2. In PikaPods choose **Publish app** (or submit to the catalog) and provide the
   description, category, icon and the addon requirements above.
3. Copy the published app URL.
4. Update the README button (`https://www.pikapods.com/apps`) to the app page.

The repository only needs the image; the PikaPods listing owns the button URL.
