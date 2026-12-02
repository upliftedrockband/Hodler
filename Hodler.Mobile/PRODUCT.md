# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

Android and web are equal targets today, and each is expected to feel native to its platform. No iOS target exists in the repository yet; if one is added it inherits the same adaptive expectation.

## Users

Three audiences, confirmed as equally primary:

- People who self-host their own Hodler backend and want their holdings to stay on infrastructure they control.
- Privacy-focused Bitcoiners who reject custodial trackers that require an account with a third party.
- General Bitcoin holders who simply want a clean portfolio tracker.

The shared job: know what their Bitcoin is worth, what it cost, and what it means for tax, without handing their holdings to someone else's service.

## Product Purpose

Hodler tracks a Bitcoin portfolio across on-chain wallets and exchange accounts: balances and fiat value, a transaction ledger, yearly portfolio history, and tax-exemption tracking. Success is a user who can open the app, trust the numbers, and get out.

## Positioning

Fast, ad-free, no upsells, no account or integration paywalls, Bitcoin only. Open source, private and secure, with the option to self-host. A neighbouring tracker that monetises integrations, accepts arbitrary tokens, or requires custody of portfolio data could not truthfully make that claim.

## Operating Context

- Launch flow is server selection → authentication → dashboard. The API URL is chosen at runtime and stored in secure storage; nothing about the backend is baked into the build.
- The .NET backend lives at the repository root in the Hodler monorepo. Development and most screens require a live API instance (`dotnet run --project Hodler.AppHost`).
- Communication is REST plus a SignalR `priceCatalogHub` for live prices.
- Distribution: Android APK through GitHub releases and F-Droid, plus a web build published as a Docker image with PWA support.
- Interface languages: English (template), German, Spanish, Farsi, Arabic.

## Capabilities and Constraints

Confirmed capabilities:

- On-chain wallet connections through a watch-only hardware wallet import (paste the account's Descriptor (wpkh) or extended public key: BitBox02, Coldcard, Ledger, Trezor, Keystone, Liana, each with its own export steps) or manual Bitcoin address input, optional avatar, wallet details. Cake and Trust are reserved for future integrations.
- Exchange account connections through a multi-step wizard, exchange details.
- Transaction ledger with filtering and sorting, manual add, transaction details with explorer links, per-year and per-exchange transaction views.
- Portfolio overview with fiat value, metrics, a yearly chart, and a year-detail page.
- Insights page: price context from the instance's stored daily closes, the Crypto Fear & Greed Index published by alternative.me and cached until its next daily update, headlines from Cointelegraph's Bitcoin feed and Bitcoin Magazine with links to the publishers, a hypothetical holdings calculator, a BTC ↔ sats converter, the halving schedule with real prices around each halving, and plain-language explainers. It ships no forecast feed.
- Connected sources on the dashboard are capped at three wallets and three exchanges, with a "See all" view for the complete lists.
- Tax-exemption minimum holding period setting, with "no minimum" and "always taxable" sentinel values.
- Backup and restore of a portfolio, profile details, password change, two-factor authentication.
- Settings for appearance (light/dark), language, currency, help centre, privacy policy.

Constraints and known gaps:

- No backend, fixture server, or seed data ships with the app; screens degrade without a reachable API.
- Hand-written models and `fromJson`/`toJson`; no code generation other than localisation.
- Service and bloc results use dartz `Either` with `Left` = success and `Right` = error.

Undecided: a hosted public server is planned but not live. Do not describe Hodler as offering a hosted service, hosting terms, or uptime guarantees until that changes.

## Brand Commitments

- Name: Hodler. Tagline: "A seamless, secure, no bullshit bitcoin portfolio tracker for everyone."
- Voice: blunt, plain-spoken, technically credible; community/free-software audience, not enterprise buyers.
- Bitcoin only is a binding product stance, not a temporary scope decision. No altcoins, no token lists, no "crypto" framing.
- Open source and self-hostability are identity commitments; a feature that only works against a vendor-operated service contradicts them.

## Evidence on Hand

- `docs/Screenshots/` — real captures of login, dashboard (overview, chart, connected wallets), transactions (list, details, filter/sort variants), account page.
- `docs/MockUp/` — HTML/PNG mockups including a dashboard redesign and portfolio overview variants; these are design explorations, not shipped proof.
- `design-system/hodler/MASTER.md` — generated generic reference; trust the code tokens over it.

Absent, and must not be fabricated: user counts, testimonials, press mentions, benchmarks, uptime or security certifications, pricing, and team credentials.

## Product Principles

1. Bitcoin only. Every surface speaks about BTC and nothing else.
2. The user owns the data. Self-hosting is a supported first-class path, and the app must work against an API the user points it at.
3. Trust through legible numbers. Portfolio, cost basis, and tax figures must be readable and explainable, never decorative.
4. Speed and calm over engagement. No ads, upsells, streaks, or nags; a session that ends quickly is a success.
5. Industrial strength, small footprint. Features are judged by whether a real holder needs them this year.

## Accessibility & Inclusion

Right-to-left correctness for Arabic and Farsi is the only explicit accessibility requirement. Layout, icons, and directional affordances must mirror properly in RTL.
