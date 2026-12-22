# Hodler

## Documentation

- [Hodler README](https://github.com/upliftedrockband/Hodler/blob/main/README.md) — features, exporting a descriptor or xpub from each supported wallet, and where prices come from.

## What you get on StartOS

- The **Web UI**, which is also the address the Hodler Android app connects to.
- Your portfolio, wallets and exchange connections in a database on your server, included in backups.

## Getting set up

1. Start Hodler, open the **Web UI** and choose **Open Hodler**.
2. Enter an email address and a password, choose **Create New Account**, then **Login**. Do this right away: the first account becomes the administrator, and sign-up then closes. If you never got to create an account and registration is already closed, someone else got there first: uninstall Hodler and install it again.
3. Decide who looks up your wallets, before you add one. See [Wallet lookups and privacy](#wallet-lookups-and-privacy).
4. Add a wallet by descriptor, xpub, ypub, zpub or single address, connect an exchange with a read-only API key, or enter transactions by hand. Add wallets one at a time, waiting for each to show its transactions. An extended public key can take a few minutes.

Hodler never needs a seed phrase or a private key. Don't paste one anywhere in it.

## Using Hodler

### Wallet lookups and privacy

To read a wallet's history, Hodler sends its addresses to an Esplora server. The public default is `https://mempool.space/api`, run by mempool.space, which can then see that one server is asking about all of those addresses together.

To avoid that, run the **Configure** action and enter the API URL of your own mempool or Esplora server before you add a wallet. Hodler also probes common local mempool/Esplora endpoints at startup and prefers one when it answers; a custom URL wins.

Hodler also contacts CoinGecko, Bitpanda and blockchain.info for prices, any exchange you connect, and two news sites and alternative.me for headlines and the fear and greed index. None of the price and news requests include your addresses. An administrator can turn the news and the index off in Hodler under **Settings → Administration**.

If you publish Hodler through a tunnel to keep your home IP address private, send its outbound traffic through that tunnel too. Otherwise all of these services see your home IP address.

### More accounts

Sign-up stays closed after the first account. An administrator adds people in Hodler under **Settings → Administration**, and can reset their passwords there.

### Forgotten administrator password

Run **Reset Administrator Password** while Hodler is running, pick the account, and sign in with the password it shows. Two-factor authentication stays on, so you still need your authenticator app or a recovery code.

Five wrong passwords in a row lock an account for 15 minutes, and Hodler then rejects the right one too. Restarting the service lifts the lock.

### Android app

Install the app from [Hodler's GitHub releases](https://github.com/upliftedrockband/Hodler/releases) and enter the address of the **Web UI**. Use HTTPS with a publicly trusted certificate for remote access. On a trusted local network, you can also use the HTTP address if it is enabled.
