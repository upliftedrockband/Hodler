# Hodler

## First start

1. Open Hodler from **Interfaces → Web UI**.
2. Create your account. **The first account becomes the owner of this Hodler; sign-up closes
   afterwards.**
3. Add your wallets (xpub, zpub, output descriptor or single address), connect exchanges, or add
   transactions by hand.

## Android app

Install Hodler from F-Droid or GitHub and enter the Web UI address of this service on its server
screen (the `.onion` address works with Orbot, the LAN address on your home network).

## Wallet history and privacy

Watch-only wallet history is read from an Esplora REST API, `https://blockstream.info/api` by
default. To keep wallet lookups on your own infrastructure, run **Actions → Configure** and enter
the URL of your own Esplora server. The mempool package is not compatible yet.

The same action can switch off the optional news headlines and fear and greed index, so Hodler
only contacts your Esplora API and the bitcoin price sources.

## Backups

StartOS backups include Hodler's database and its generated keys. The keys decrypt stored
exchange credentials, so always restore both together.
