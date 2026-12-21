# Updating

1. Release Hodler upstream (a `v<version>` tag publishes `ghcr.io/upliftedrockband/hodler:<version>`).
2. Change `images.main.source.dockerTag` in `startos/manifest/index.ts` to the new version.
3. Add a new `VersionInfo` in `startos/versions/` (`<version>:0`), move the old one to `other`,
   and write release notes in every language.
4. `npm run check && make`, sideload, and test install, update, backup/restore and uninstall.
