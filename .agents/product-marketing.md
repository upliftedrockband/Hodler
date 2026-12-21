# Product Marketing Context

**Document version:** v1
**Last updated:** 2026-12-11

## Product Overview
**One-liner:** Your Bitcoin. In perspective.
**What it does:** Hodler is a self-hosted, Bitcoin-only portfolio tracker. One server-owned ledger combines manual transactions, exchange history and watch-only wallet imports, then calculates live value, profit and loss, average cost, yearly performance and the tax-free amount. The Android app and the web/PWA client are the same Flutter product pointed at the user's own Hodler API.
**Product category:** Self-hosted Bitcoin portfolio tracker. The shelf is "privacy-first crypto portfolio software" rather than "exchange app" or "tax filing suite".
**Product type:** Open-source software (AGPL-3.0) with a hosted-by-you backend and two clients (Android APK, web/PWA). Free; the only cost is the machine the server runs on.
**Business model:** No subscription, no ads, no telemetry, no paywall. The project is sustained by voluntary support (Buy Me a Coffee, Ko-fi, bitcoin) and self-hosting.

## Target Audience
**Target companies:** Not a B2B product. The buyer is an individual Bitcoin holder. A secondary audience is a small group, family office or privacy-minded club that can operate one shared instance.
**Decision-makers:** The holder themselves. In a shared instance, the technically responsible person who runs Docker/PostgreSQL becomes the operator and internal champion.
**Primary use case:** Bring every Bitcoin position — exchange buys, manual trades, hardware-wallet balances and on-chain movements — into one ledger and see what it is worth, what it cost and what could be sold tax-free without handing the numbers to a vendor.
**Jobs to be done:**
- "Tell me what my whole Bitcoin position is worth right now, across every place I hold it."
- "Keep one accurate record of what I bought, sold and moved, without re-keying exchange history."
- "At tax time, show me the fiat amount I could sell without a taxable gain in my jurisdiction."
- "Let me check my holdings from my phone and my browser without giving a third party an account."
**Use cases:**
- A long-term holder with a hardware wallet plus one or two exchange accounts.
- A self-hoster who already runs Home Assistant, Nextcloud or a VPS and wants the same ownership model for financial data.
- A privacy-conscious holder who will not connect a wallet that can spend, and will not use a custodial portfolio app.
- A holder in a jurisdiction with a holding-period exemption (for example Germany's one-year rule) who wants the exempt amount kept current.

## Personas
Hodler is a consumer product, so these are audience segments rather than B2B buying roles.

| Segment | Cares about | Challenge | Value we promise |
|---|---|---|---|
| The self-hoster | Owning the data and the runtime | Doesn't want another vendor account or another subscription | One Docker image, one server, no vendor in the loop |
| The privacy-first holder | Not leaking holdings or identity | Portfolio apps ask for too much, or want spending access | Watch-only imports and a server you control |
| The tax-aware long-term holder | A defensible cost basis and exemption figure | Spreadsheets drift; exchange reports are siloed | Backend-calculated FIFO and holding-period amount, with a clear "not tax advice" boundary |
| The multi-source holder | One number that reconciles | Buys on an exchange, holds in a wallet, moves coins between them | One ledger that shows the movement without double counting |

## Problems & Pain Points
**Core problem:** A Bitcoin holder's history is spread across exchange dashboards, a hardware wallet, old spreadsheets and memory. Each source shows a partial position, and none of them agrees on cost basis, net invested or the tax-free amount.
**Why alternatives fall short:**
- Exchange apps show only what is on that exchange; they cannot see a self-custody wallet or a manual trade.
- Spreadsheets are accurate only when the holder keeps updating them, and the formulas are easy to break.
- Custodial portfolio apps ask for an account and often for read access that is broader than necessary; the holder has to trust another vendor with the complete position.
- Tax tools are built around filing, not around a live, reconciled portfolio view; they are a once-a-year destination.
- Multi-asset trackers add coins, ads and upsells that a Bitcoin-only holder does not want.
**What it costs them:** Hours of reconciliation, a stale or wrong cost basis, a tax-time scramble, and a low-grade discomfort that a third party can see the whole position.
**Emotional tension:** "If I connect this, what am I actually handing over?" and "If my spreadsheet is wrong, I won't find out until it matters."

## Competitive Landscape
**Direct:** Rotki — self-hosted accounting with a broader multi-asset scope and a different setup and centre of gravity. Hodler is Bitcoin-only, watch-only and deliberately smaller.
**Direct:** CoinTracker, Koinly, CoinStats, Delta — hosted portfolio and tax products. They reduce setup effort, but the holder gives a vendor the complete position and depends on that vendor's account, pricing and roadmap.
**Secondary:** Exchange portfolio pages and hardware-wallet apps — accurate for one silo, not for the whole position; they do not produce a unified cost basis or a tax-free figure.
**Indirect:** A spreadsheet plus a block explorer — fully private and fully manual. It works until the holder stops maintaining it or makes a formula mistake.
**Indirect:** "Do nothing and check the exchange balance" — the lowest-effort option, and the one most holders actually use. It gives a number, not a position.

## Differentiation
**Key differentiators:**
- Self-hosted by design: the API, the ledger and the database run on infrastructure the holder controls.
- Bitcoin-only: no altcoin noise, no token list, no multi-asset upsell.
- Watch-only: descriptors, xpubs and single addresses; never a seed phrase, private key or signature.
- Server-owned math: value, P/L, average cost, yearly performance and tax-free amount are calculated once in the backend, so phone, tablet and browser cannot disagree.
- One ledger across manual entries, Bitpanda and Kraken history, and on-chain wallet activity, with double-counting rules in the aggregate.
- Open source under AGPL-3.0, with the deployment artifacts in the repository.
- A real Android app and a web/PWA build from the same Flutter code, not a mobile-only or web-only compromise.
**How we do it differently:** The server is the source of truth. The clients render; they do not re-aggregate. Wallet connections are public-data imports. The tax-free amount is a live portfolio figure with a configurable holding period, not a filing workflow.
**Why that's better:** The holder can verify the answer, keep the data, and change servers without changing apps. The number is consistent because one place calculates it.
**Why customers choose us:** They want ownership and a single reconciled number more than they want a zero-setup SaaS. They are willing to run a container or use a trusted instance to get both.

## Objections
| Objection | Response |
|---|---|
| "I don't want to run a server." | Run the Docker image on a VPS, a home server or a NAS, or point the app at an instance you trust. There is no vendor account either way. The landing page links the deployment guides. |
| "Is it safe to connect my wallet?" | Connections are watch-only: a descriptor, an extended public key or a single address. Hodler never asks for a seed phrase, a private key or a signature. |
| "Why not just use my exchange or a spreadsheet?" | An exchange sees one silo; a spreadsheet is only as current as its last edit. Hodler reconciles every source into one ledger and recalculates the figures from the server. |
| "Can I trust the tax-free number?" | It is a calculated portfolio figure using the holding period you configure and FIFO, with a clear "not tax advice" boundary. Verify the result with a professional before acting. |
| "It's free — what's the catch?" | There is no catch in the product: AGPL-3.0 source, no ads, no telemetry, no paywall. Self-hosting costs whatever the machine costs; voluntary support is optional. |
| "I already use a multi-asset tracker." | Hodler is intentionally Bitcoin-only. If you need altcoins, filing workflows or a hosted account, it is not the right tool. |

**Anti-persona:** Active traders who need order execution or exchange terminals; multi-asset holders who want one app for every token; users who want a fully hosted, zero-setup service and will not run or trust a server; custodial users who do not care where the keys live.
**Not a fit for:** Tax filing, trade execution, price alerts, custodial storage, seed management, or any product that needs spending access.

## Switching Dynamics
**Push:** Exchange dashboards are siloed; the spreadsheet is stale; tax season turns into a reconstruction project; the holder is uncomfortable giving a vendor the full position.
**Pull:** One ledger, one number, a server the holder controls, watch-only imports, a live tax-free figure and an open-source codebase that can be audited.
**Habit:** The exchange app is already on the phone; the spreadsheet is "good enough"; setting up a container feels like a weekend project.
**Anxiety:** "Will the import be correct?", "Will it ask for my keys?", "What happens if the server dies?", "Will I have to maintain this forever?" The answers are reconciliation against the chain, watch-only inputs, PostgreSQL backups and a one-command Docker deployment.

## Customer Language
**How they describe the problem:**
- No verbatim customer interviews are captured yet. The lines below are product copy and likely search language; replace them with real quotes as interviews happen.
- "I have Bitcoin on an exchange and in a hardware wallet and I don't have one number for either."
- "I don't want to give a portfolio app read access to everything."
- "I need to know what I can sell without a taxable gain."
- "My spreadsheet is probably wrong somewhere."
**How they describe us:**
- "Your Bitcoin. In perspective." (landing hero)
- "One ledger for every wallet, exchange and manual trade." (README)
- "Watch-only, always." (README)
- "The server does the math." (README)
**Words to use:** ledger, position, cost basis, net invested, watch-only, self-hosted, your server, tax-free amount, reconciled, holding period, open source.
**Words to avoid:** "bank", "custody", "wallet" when we mean the app, "guaranteed", "best price", "tax advice", "AI-powered", "revolutionary", "seamless" without evidence, and any claim that implies Hodler can move funds.
**Glossary:**
| Term | Meaning |
|---|---|
| Ledger | The unified list of manual transactions, exchange trades and on-chain wallet rows. |
| Watch-only | An import that can read public chain data but cannot sign or spend. |
| Descriptor / xpub | Public wallet export used to derive addresses; not a private key. |
| Net invested | Buys minus sells in fiat, used as the cost basis for ROI. |
| Tax-free amount | The current fiat value of holdings older than the configured exemption period, capped at current holdings. Not tax advice. |
| Display currency | The fiat currency the holder reads every figure in. |

## Brand Values
Each value is a promise with a real cost. The cost is the reason to believe it.

**1. Your server, not ours.**
You decide where the ledger lives, and you can leave with it.
*Costs us:* no vendor account, no central user table, no lifecycle emails, no usage analytics and no easy "sign up and see" onboarding. Every install is a deployment the holder has to complete or trust someone to run.

**2. Watch-only, always.**
Hodler can see your position but can never move a coin.
*Costs us:* no send/receive, no signing, no custody, no swaps and no "connect your wallet" flow that would raise conversion. The product is deliberately unable to do the things a trading app is expected to do.

**3. The server does the math.**
One calculation, one answer, on every screen.
*Costs us:* no offline-only mode and no client that works without an API. The phone cannot be the source of truth, and a broken server is a broken portfolio view.

**4. No dark patterns.**
No ads, no telemetry, no paywall and no engagement loop.
*Costs us:* no ad revenue, no paywall conversion, no behavioural analytics to optimise the funnel, and no notification loop to pull people back. Growth has to come from the product and the repository.

**5. Show the work.**
The source, the deployment and the limits are public.
*Costs us:* competitors can read and copy the implementation, and every shortcut or missing feature is visible. There is no proprietary moat behind the UI.

**Where each one is enforced:**
1. `README.md` ("No account with a third party"), `AGENTS.md` (self-hosted deployment rules), the Docker image and the deployment configs at the repository root.
2. Wallet connections accept descriptors, xpubs and addresses only; `BitcoinWallet` imports public chain data and the repository states there is no seed/private-key/signature path.
3. `Portfolio.GetPortfolioInfo()` and the summary/yearly-performance projections in the domain; the clients render and never re-derive (root and client `AGENTS.md`).
4. The absence of analytics SDKs, ad SDKs and a subscription gate in `pubspec.yaml` / the API; the support routes are voluntary.
5. `LICENSE` (AGPL-3.0), `README.md`, the deployment guides in `docs/deploy/` and the public issue tracker.

## Brand Voice
| Attribute | Means | Doesn't mean | Example line |
|---|---|---|---|
| Precise | Name the number, the source and the rule | Jargon or a wall of caveats | "Net invested, ROI and the tax-free amount are calculated once, in the backend." |
| Calm | Confidence without urgency | Passive or vague | "Your Bitcoin. In perspective." |
| Sovereign | The holder is in charge | Libertarian shouting or anti-bank sloganeering | "Your server. Your keys. Your numbers." |
| Transparent | Say what it does and what it does not do | Over-sharing implementation detail in the hero | "Watch-only, always. Hodler never asks for a seed phrase, a private key or a signature." |
| Dryly human | A little warmth and wit | Memes, broetry or "gm" | "No account with a third party. No ads, no telemetry, no paywall." |

**Tone by context:**
- Support: patient, specific, reproducible. Ask for the server version and the failing route before guessing.
- Launch: understated. Lead with the capability and the limit; no countdowns.
- Errors: say what failed, what was preserved and what to try next. Never blame the holder.
- Sales: there is no sales team. The landing page makes the offer and the repository closes the argument.
- Social: build-in-public notes, deployment tips and screenshots. No price predictions.

**Terms we own:** "Your Bitcoin. In perspective.", "Watch-only, always.", "The server does the math.", "One ledger.", "Tax-free amount."
**Never use (and why):** "bank" (we are not one), "custody" (we never hold keys), "guaranteed" (markets and tax rules are not), "tax advice" (the product says the opposite), "seamless" (setup is a deliberate step), "AI-powered" (it is not the point), "revolutionary" (unverifiable).

## Proof Points
**Metrics:** No public user, revenue or retention metrics are captured yet. Do not invent them.
**Customers:** No named customers or logos are captured yet.
**Testimonials:** None captured yet. Do not fabricate quotes.
**Value themes:**
| Theme | Proof |
|---|---|
| Self-hosted | AGPL-3.0 source, root Dockerfile, Docker Compose, Zenith/TryDirect templates and app-store packages (Umbrel, Start9, CasaOS, Runtipi, Cosmos, Coolify, Dokploy, CapRover; PikaPods requested), PostgreSQL + Redis |
| Bitcoin-only | One asset in the domain; no altcoin or token model |
| Watch-only | Descriptor/xpub/address imports; no signing path; explicit "never asks for a seed phrase" copy |
| One ledger | Manual + Bitpanda/Kraken + on-chain wallet rows projected by `Portfolio.GetPortfolioInfo()` |
| Server-owned math | Backend summary, value chart, yearly performance and tax-free amount; clients render only |
| Tax-aware | Configurable holding period, FIFO, capped at current holdings, "not tax advice" |
| Multi-platform | Android APK + web/PWA from one Flutter codebase |
| Open | Public repository, issue tracker and deployment docs |

## Goals
**Business goal:** Grow the number of self-hosted Hodler instances and the number of holders who trust an instance enough to make it their primary portfolio view. The repository, not a funnel, is the acquisition surface.
**Conversion action:** "Open Hodler" on the landing page, followed by pointing the client at a server; for the repository, a star, a clone or a deployment.
**Current metrics:** Not measured in this document. Add installs, GitHub stars, release downloads and landing-to-open rate when they are available.

## Paid Ads (optional)
Not currently running paid ads. If that changes, capture the target CPA/ROAS, the conversions that count and the tracking weaknesses here before launching.

## Learnings
*Decisions and tested lessons. Newest first. Keep it to about 20 active entries.*
| Date | Learning | Evidence | Applies to | Status |
|------|----------|----------|------------|--------|
| — | No shipped-test learnings captured yet. | — | — | — |

## Changelog
- v1 (2026-12-11) — Initial context drafted from the README, root/client AGENTS.md, the landing copy and the Play listing copy. No customer interviews or metrics were available, so those sections are explicitly marked as uncaptured.
