# Reddit launch drafts

Drafts only — nothing here has been posted. Post them yourself, from your own account, after the
store listings they link to are live. Fill every `<…>` placeholder first. Before each post, read
the subreddit's current rules (sidebar + wiki): self-promotion limits, required flair, posting
days and AI-disclosure rules change often, and Reddit blocks automated reading, so they were not
verified while drafting.

General rules for all posts:

- Say plainly that you are the developer. Answer every comment for the first few hours.
- State how AI was used to build it if the subreddit asks (r/selfhosted and several Lemmy
  communities do). Be specific: which parts, and that you review and test the code.
- One post per subreddit, spaced over days, never the same text twice in one day.
- Lead with what the reader gets, not with the tech stack. Screenshots: `deploy/assets/gallery/`.
- Link the PikaPods suggestion only where hosted options are on topic (r/selfhosted comments,
  not the Bitcoin subreddits).

---

## r/selfhosted

**Title:** Hodler – a self-hosted, watch-only Bitcoin portfolio tracker (now on Umbrel, Start9, CasaOS, Runtipi, Cosmos, Coolify, Dokploy and CapRover)

**Flair:** the subreddit's "release"/"new project" flair, if required.

> I'm the developer. Hodler is a Bitcoin-only portfolio tracker that runs on your own server. It
> builds one ledger from watch-only wallets (xpub, descriptor or address), exchange history and
> manual trades, and shows value, profit and loss, net invested, yearly performance and the
> amount you could sell tax-free after your country's holding period.
>
> Why I built it: every tracker I tried wanted my xpub or my exchange API keys on someone else's
> server. Hodler keeps both on yours. It never asks for a seed phrase or a signature.
>
> **Self-hosting details**
> - One image (`ghcr.io/upliftedrockband/hodler`, amd64 + arm64) with the API and the web UI.
>   PostgreSQL is the only dependency; Redis is optional.
> - Sign-up closes after the first account by default in every packaged install.
> - Point it at your own Esplora server so wallet lookups never leave your network, and switch
>   off the optional news/fear-and-greed feeds if you want zero third-party calls besides prices.
>   (It needs a real Esplora REST API; mempool's Electrum-backed API is not compatible yet.)
> - Android app (F-Droid/GitHub/Obtainium) and a PWA that connect to the same server.
> - AGPL-3.0, no telemetry, no account with me.
>
> **Install:** <one line per store with link>, or `docker compose up -d` from the repo.
>
> **AI disclosure:** <describe honestly, e.g. "I use AI assistants for parts of the
> implementation and tests; every change is reviewed and covered by the test suite.">
>
> Repo: https://github.com/upliftedrockband/Hodler — feedback and issues very welcome.

---

## r/Umbrel (also post in the Umbrel community forum's app section)

**Title:** Hodler on Umbrel – watch-only Bitcoin portfolio tracker that runs on your node

> Hi all, developer here. Hodler is a Bitcoin-only portfolio tracker that runs on your Umbrel, so
> your portfolio, exchange keys and wallet list stay on your node. Wallet history currently comes
> from an Esplora API (blockstream.info by default, or your own Esplora); using Umbrel's mempool
> app directly is on the roadmap.
>
> - Watch-only wallets (xpub/zpub/descriptor/address), exchange imports and manual trades in one
>   ledger
> - Profit and loss, net invested, average cost, yearly performance, tax-free amount
> - Privacy mode, 2FA, biometric unlock in the Android app
> - The first account you create is the owner; sign-up closes after that
>
> Install: add the community app store <store URL> (Umbrel → App Store → ⋯ → Community App Stores). Feedback welcome, especially from Raspberry Pi users.

---

## r/start9

**Title:** Hodler for StartOS – self-hosted Bitcoin portfolio tracker (Tor + LAN)

> Developer here. I've packaged Hodler, a watch-only Bitcoin portfolio tracker, for StartOS 0.4.
> It's reachable over Tor and your LAN and keeps everything in its own Postgres inside the
> service, included in StartOS backups. Wallet history comes from an Esplora API you choose.
>
> <Community Registry link / sideload instructions>
>
> Happy to hear what's missing for a Start9 setup.

---

## r/CasaOS (and r/ZimaOS if active)

**Title:** Hodler – Bitcoin portfolio tracker now in the CasaOS app store

> Developer here. Hodler tracks a Bitcoin portfolio from watch-only wallets, exchange history and
> manual trades, on your own box. One click from <store name>; the first account you create
> becomes the owner and sign-up closes. Keys are generated on first start and kept in the app's
> volume, so back that up together with the database.
>
> <store link> · Source: https://github.com/upliftedrockband/Hodler

---

## r/Bitcoin

**Title:** I built an open-source portfolio tracker that never needs your xpub on someone else's server

> Most portfolio apps want your xpub or exchange API keys on their servers. Hodler runs on your
> own node or home server instead (Umbrel, Start9, CasaOS and others), reads wallets watch-only,
> and can use your own Esplora server for chain data.
>
> It shows what you actually want to know: sats stacked, net invested, average cost, profit and
> loss per year, and how much you could sell tax-free after your holding period. Never a seed
> phrase, never a signature. AGPL-3.0, no account, no telemetry.
>
> https://github.com/upliftedrockband/Hodler — I'm the developer, ask me anything.

---

## r/BitcoinBeginners

**Title:** A free, private way to see what your DCA stack is actually worth (and what you paid)

> If you buy a little every week, it's hard to know your real average price and whether you're up
> or down. I built Hodler for that: add your buys (or import them from your exchange) and your
> wallet's public key, and it shows your average cost, profit/loss and a yearly breakdown.
>
> It runs on your own computer or home server, so your data isn't shared with anyone. It never
> asks for your seed phrase — if any app does, don't give it.
>
> Easiest way to try it: <simplest store link or docker compose>. I'm the developer; questions
> welcome.

---

## r/BitcoinDE (German)

**Titel:** Hodler – selbst gehosteter Bitcoin-Portfolio-Tracker mit steuerfreiem Betrag nach Haltefrist

> Ich bin der Entwickler. Hodler zeigt dir für dein Bitcoin-Portfolio den Betrag, den du nach der
> einjährigen Haltefrist steuerfrei verkaufen könntest (FIFO, nur Käufe älter als die Haltefrist).
> Dazu Gewinn/Verlust, investiertes Kapital, Durchschnittskosten und die Entwicklung pro Jahr.
>
> Alles läuft auf deinem eigenen Server (Umbrel, Start9, CasaOS, Docker): Wallets nur lesend per
> xpub/Deskriptor, Börsenimporte (z. B. Kraken, Bitpanda) und manuelle Käufe in einem Ledger.
> Keine Seed-Phrase, kein Konto bei mir, keine Telemetrie. Keine Steuerberatung.
>
> https://github.com/upliftedrockband/Hodler

---

## r/Finanzen (German) — check the rules first; promotional posts are often removed

**Titel:** Steuerfreien Bitcoin-Anteil nach der Haltefrist selbst berechnen – Open-Source-Tool

> Für alle, die Bitcoin länger als ein Jahr halten: Hodler berechnet, welcher Teil deines
> Bestands nach § 23 EStG-Haltefrist steuerfrei verkauft werden könnte (FIFO), und läuft komplett
> auf eigener Hardware. Open Source (AGPL-3.0), ich bin der Entwickler. Keine Steuerberatung.
>
> https://github.com/upliftedrockband/Hodler
