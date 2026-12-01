<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo/hodler-lockup-stacked.svg">
    <img src="assets/logo/hodler-lockup-stacked-on-light.svg" alt="Hodler" width="160">
  </picture>
</h1>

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

## Wallet connections

Hodler reads public Bitcoin wallet data; it never asks a wallet to sign
anything. The connect flow imports a watch-only descriptor or xpub from a
hardware wallet, or takes a single receive address, and works identically on
web and mobile. No USB, WebHID or device transport is involved: the brand only
decides which export steps Hodler shows.

- **BitBox (BitBox02)** — in the BitBoxApp, open the Bitcoin account, choose
  **Account info → View account details**, and copy the **Descriptor (wpkh)**
  or **Extended public key**. The app shows the full descriptor on screen, so
  no coordinator is needed.
- **Coldcard** — on the device, open **Advanced/Tools → Export Wallet →
  Descriptor**, pick the account, choose **Segwit P2WPKH**, and export to SD
  card, virtual disk, NFC or QR. Paste the full `wpkh(...)` string with its
  checksum.
- **Ledger** — Ledger exposes the account xpub only. Export it at
  `m/84'/0'/0'` through a BIP-388 coordinator (Sparrow, Specter, Entropy Lab)
  and approve it on the device, then paste the descriptor it builds or the
  xpub itself.
- **Trezor** — the same coordinator route (Sparrow, Specter), or
  `trezorctl btc get-descriptor -t wpkh -n 0`, then paste the descriptor or
  xpub.
- **Keystone** — **Receive BTC → […] → Export xPub** shows the xpub as a QR
  code; export to microSD or paste the xpub that a coordinator (Sparrow,
  Specter, Nunchuk) wraps into a `wpkh(...)` descriptor.
- **Liana** — **Settings → Wallet → Export descriptor** saves a descriptor
  file. Wallets with a recovery path export Miniscript; import the `wpkh()`
  descriptor of a single-key wallet.
- **Manual entry** — works with any Bitcoin wallet: copy the receive address
  from the wallet app and paste it in.

`WalletType` keeps Cake and Trust reserved for future integrations. Every
connect sends a single-element `addresses` list to the backend, which persists
it and syncs its history.

The selected server must be reachable before connecting; the address import is
performed by the backend outbox.

## Support

Hodler is free and open source, with no ads, no account and no paywall. If it
saves you time, a one-off tip is welcome. It stays voluntary and unlocks
nothing in the app.

- [Buy me a coffee](https://buymeacoffee.com/upliftedrockband)
- [Ko-fi](https://ko-fi.com/upliftedrockband)
