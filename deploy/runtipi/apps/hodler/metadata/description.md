# Hodler

**Your Bitcoin portfolio, in perspective.** Hodler is a self-hosted, Bitcoin-only portfolio
tracker. It builds one ledger from watch-only wallets (xpub, zpub, output descriptors or single
addresses), exchange history and manual trades, and calculates on your server:

- live value, profit and loss, net invested and a weighted average cost
- yearly performance, so every year of stacking is in perspective
- the amount you could sell tax-free after your country's holding period

Hodler is watch-only: it never asks for a seed phrase, a private key or a signature. An Android
app (F-Droid, GitHub) and an installable web app connect to the same server.

## First start

Open Hodler and create your account. **The first account becomes the owner; sign-up closes
afterwards.** Wallet history is read from an Esplora API (blockstream.info by default); set your
own Esplora server in the app settings to keep lookups private.

Source: <https://github.com/upliftedrockband/Hodler> · License: AGPL-3.0
