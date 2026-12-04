# Zenith

`zenith-compose.yml` is a Compose file with the `x-zenith` catalog block. It
runs the published image, PostgreSQL and Redis, generates the database and cache
passwords per deployment, and exposes port `8080` at `/health`.

## Preview and publish

```bash
zenith check
zenith up          # temporary preview
zenith publish --commit <full-40-character-commit-sha>
```

`zenith publish` requires a public GitHub repository, a linked Zenith account
and the Developer Agreement. This repository cannot publish on your behalf.

## Catalog entry

After the change is on `main`:

1. Run `zenith publish --commit <sha>` from the repository root.
2. Complete the review in the Zenith dashboard.
3. Copy the published app URL.
4. Update the README button (`https://zenith.hosting/apps`) to the app page.

The `x-zenith.env` declarations mint `POSTGRES_PASSWORD` and `CACHE_PASSWORD`
once and inject them into every service. The app converts `POSTGRES_*` and
`CACHE_*` into its connection strings. `JWT_SECRET_KEY` is not required; the app
derives it from the database connection.

## Notes

- The Redis command runs through `sh -c` so the generated password is expanded
  inside the container.
- The database volume is declared as Zenith storage so the owner can inspect it.
  Do not mark it public; it contains credentials and portfolio data.
- Keep `port: 8080` in sync with the image's default HTTP port.
