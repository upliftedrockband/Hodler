# Hodler – CapRover one-click app

CapRover's official catalogue is reserved for apps with 1k+ GitHub stars or 10k+ downloads, so
Hodler is published as a third-party repository built from a fork of
[caprover/one-click-apps](https://github.com/caprover/one-click-apps):

1. Fork `caprover/one-click-apps` (or reuse the existing fork) and copy
   `public/v5/apps/hodler.yml` and `public/v5/logos/hodler.png` into it.
2. `npm ci && npm run validate_apps && npm run formatter-write && npm run build`
3. Publish the build through GitHub Pages; the repository URL is then
   `https://<owner>.github.io/one-click-apps`.
4. In CapRover: **Apps → One-Click Apps/Databases → 3rd party repositories** → add that URL.

To test a change without a repository, paste `hodler.yml` into **One-Click Apps → >> TEMPLATE <<**.
`captainVersion: 5` needs CapRover 1.17 or newer (use `4` for older servers).
