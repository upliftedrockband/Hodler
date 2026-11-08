# Hodler

[![GitHub Release](https://img.shields.io/github/v/release/assemnabill/Hodler?style=flat&logo=github)](https://github.com/assemnabill/Hodler/releases/latest)
[![Flutter](https://img.shields.io/github/actions/workflow/status/assemnabill/Hodler/flutter.yml?branch=master&label=build&logo=flutter)](https://github.com/assemnabill/Hodler/actions/workflows/flutter.yml)
[![Release APK](https://img.shields.io/github/actions/workflow/status/assemnabill/Hodler/release-apk.yml?label=release&logo=android)](https://github.com/assemnabill/Hodler/actions/workflows/release-apk.yml)
[![Docker Publish](https://img.shields.io/github/actions/workflow/status/assemnabill/Hodler/docker-publish.yml?label=docker&logo=docker)](https://github.com/assemnabill/Hodler/actions/workflows/docker-publish.yml)


[<img src="https://github.com/machiav3lli/oandbackupx/blob/034b226cea5c1b30eb4f6a6f313e4dadcbb0ece4/badge_github.png"
    alt="Get it on GitHub"
    height="80">](https://github.com/assemnabill/Hodler/releases)
[<img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png"
    alt="Get it on F-Droid"
    height="80">](https://f-droid.org/packages/app.assemnabill.hodler/)
[<img 
src="https://github.com/ImranR98/Obtainium/blob/main/assets/graphics/badge_obtainium.png"
    alt="Get it on Obtainium"
    height="80">](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22app.assemnabill.hodler%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fassemnabill%2FHodler%22%2C%22author%22%3A%22assemnabill%22%2C%22name%22%3A%22Hodler%22%7D)
     

A seamless, secure, no bullshit bitcoin portfolio tracker for everyone.

## WalletConnect

Hodler can pair a hot or cold Bitcoin wallet over WalletConnect to read its
public addresses. The integration uses
[Reown Sign](https://pub.dev/packages/reown_sign) and the Bitcoin `bip122`
namespace.

Pairing is enabled when a Reown project ID is available from the backend or
compiled into the client:

```bash
flutter run --dart-define=REOWN_PROJECT_ID=your_project_id
```

Create a project at [cloud.reown.com](https://cloud.reown.com). Without a
project ID the WalletConnect entry is hidden and manual address entry keeps
working. Hodler never asks the wallet to sign anything; it reads public
addresses and closes the session immediately.

For a self-hosted backend, set `REOWN_PROJECT_ID` and `REOWN_RELAY_URL` in the
backend `.env` instead of baking them into the client. The app reads them from
`GET /api/config/walletconnect` at runtime, so no Flutter rebuild is needed.
Compile-time defines remain a fallback for standalone/offline builds:

```bash
flutter run \
  --dart-define=REOWN_PROJECT_ID=your_project_id \
  --dart-define=REOWN_RELAY_URL=wss://relay.walletconnect.com
```

`REOWN_RELAY_URL` is a **WalletConnect relay WebSocket URL**, not the Hodler
URL. If Hodler is reachable at `hodler.mydomain.com`, keep
`wss://relay.walletconnect.com`. Only use `wss://relay.mydomain.com` if you run
a separate WalletConnect relay there; `hodler.mydomain.com` itself is not a
relay and will not work.

WalletConnect support depends on the wallet app exposing the Bitcoin
`bip122` namespace. Hardware wallets work when their companion app supports
WalletConnect; if yours does not, paste the address manually. Hodler asks the
wallet for `getAccountAddresses` so change addresses are included in the
history sent to the backend. The connect request sends the full `addresses`
list; the backend persists every address and syncs each one.
