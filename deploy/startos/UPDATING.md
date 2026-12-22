# Updating the upstream version

The package pins two images: Hodler's official multi-arch image and PostgreSQL.

## Determining the upstream version

### Hodler

The pin is `images.main.source.dockerTag` in `startos/manifest/index.ts`.

```bash
gh release view -R upliftedrockband/Hodler --json tagName -q .tagName
```

### PostgreSQL

The pin is `images.postgres.source.dockerTag` in `startos/manifest/index.ts`. Stay on major
version 16: a data directory written by one major version does not open in another.

```bash
curl -s 'https://hub.docker.com/v2/repositories/library/postgres/tags?page_size=25&name=16.' | jq -r '.results[].name'
```

## Applying the bump

Both pins are `<image>:<version>@sha256:<digest>`, and the digest is the multi-arch index's:

```bash
docker buildx imagetools inspect <image>:<version> --format '{{.Manifest.Digest}}'
```

- **Hodler:** drop the leading `v` from the release tag and pin the multi-arch digest at
  `images.main.source.dockerTag`. Since 1.2.1 the image builds the web client with
  `--no-web-resources-cdn`, so no wrapper Dockerfile or gstatic patch is needed.
- **PostgreSQL:** use the exact `16.x-alpine` tag.
