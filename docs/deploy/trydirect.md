# TryDirect (Stacker)

`stacker.yml` deploys the published image with PostgreSQL and Redis sidecars.
It is the same stack as the bundled `docker-compose.yaml`.

## Deploy locally or to a server

```bash
cp .env.example .env
# Set POSTGRES_PASSWORD and CACHE_PASSWORD in .env (at least 16 characters).
stacker config validate
stacker deploy                 # local Docker
stacker deploy --target server # a server configured with
                               # stacker config setup server ...
```

`stacker.yml` defaults to the local Docker target. For a cloud host, switch the
target (`stacker deploy --target cloud` or `stacker target cloud`), change
`deploy.cloud.provider` / `deploy.cloud.size` for Hetzner, DigitalOcean, AWS,
Linode or Vultr, and add a `proxy` block with a real domain:

```yaml
proxy:
  type: caddy
  auto_detect: true
  domains:
    - domain: hodler.example.com
      ssl: auto
      upstream: hodler:8080
```

Leave the local target in the committed file so a first `stacker deploy` only
touches the local Docker daemon.

## Publish to the TryDirect marketplace

The marketplace listing is account-specific. After the change is on `main`:

1. Install the CLI:
   `curl -fsSL raw.githubusercontent.com/trydirect/stacker/main/install.sh | bash`
2. From the repository root run `stacker config validate`.
3. Deploy once to a test server and confirm `/health` is green.
4. Add or update the `marketplace:` block in `stacker.yml` with the listing
   metadata (name, descriptions, category, tags, license, support URL).
5. Remove `env_file: .env` from the published copy or ensure the file contains
   no real secrets; the `config_contract` marks `POSTGRES_PASSWORD` and
   `CACHE_PASSWORD` as installer-provided and `JWT_SECRET_KEY` as generated.
6. Run `stacker publish`, then `stacker publish --status`.
7. Replace the README link `https://try.direct/deploy` with the published app
   page when it is available.

The generated JWT key is optional; the app derives one from the database
connection when it is absent. The API serves recent prices from CoinGecko when
`COIN_DESK_API_KEY` is empty.
