# Railway

Railway uses Infrastructure as Code in `.railway/railway.ts` (not the
deprecated `railway.json`). The file declares the app service plus a PostgreSQL
and Redis resource and wires `DATABASE_URL` / `REDIS_URL` into the app.

## Apply the infrastructure

```bash
npm install railway
railway login
railway link          # select or create the Hodler project
railway config plan   # review the service graph
railway config apply
```

The service builds from `upliftedrockband/Hodler@main` with the root `Dockerfile`.
Railway injects `PORT`; the API binds to it. Health checks use `/health`.

## Publish a one-click template

Railway templates live in Railway's catalog, not only in the repository. After
the change is on `main`:

1. Open the linked Hodler project.
2. Choose **Settings > Template > Create template**.
3. Add the app, PostgreSQL and Redis resources.
4. Set `ASPNETCORE_ENVIRONMENT=Production` and reference the database variables
   as `DATABASE_URL` / `REDIS_URL`.
5. Add `COIN_DESK_API_KEY` as an optional variable (leave it blank to use
   CoinGecko).
6. Publish the template and copy its URL.
7. Replace the README button target
   `https://railway.com/new/template?template=...` with the published template
   URL.

Do not add `railway.json`; the IaC file is the maintained source.
