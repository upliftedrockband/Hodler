# Ready-to-send emails

The agent has no email account or mail tool, so these have to be sent from your mailbox
(or from a webmail tab you sign in to). Replace the `<...>` placeholders first.

---

## StartOS (Start9 Community Registry)

**To:** submissions@start9.com
**Subject:** New StartOS 0.4 service: Hodler (self-hosted Bitcoin portfolio tracker)

> Hello Start9 team,
>
> I'd like to submit Hodler to the StartOS Community Registry.
>
> Repository: https://github.com/upliftedrockband/hodler-startos
> Upstream: https://github.com/upliftedrockband/Hodler (AGPL-3.0)
>
> Hodler is a self-hosted, watch-only Bitcoin portfolio tracker: one ledger for xpub/descriptor
> wallets, exchange history and manual trades, with profit and loss, yearly performance and the
> tax-free amount. The package targets StartOS 0.4 with start-sdk 5.0.1 and runs the official
> multi-arch image plus PostgreSQL 16 as subcontainers; backups use pg_dump, the web UI is
> exposed over Tor and LAN, and the first account becomes administrator with sign-up closing
> afterwards.
>
> LICENSE (AGPL-3.0) and SECURITY.md (contact: upliftedrockband via GitHub security advisories)
> are in the repository. I tested the compose stack locally; I don't have a StartOS device to
> run `make install` end to end, so I'd need a maintainer to run the final smoke test or tell me
> what to check.
>
> Thanks,
> <name>

---

## PikaPods

**First:** the suggestion is live at
https://feedback.pikapods.com/posts/1326/hodler-self-hosted-bitcoin-portfolio-tracker (posted 2026-12-22).
Share it for votes, then send this email.

**To:** hello@pikapods.com
**Subject:** App submission: Hodler (self-hosted Bitcoin portfolio tracker)

> Hi PikaPods team,
>
> I maintain Hodler (https://github.com/upliftedrockband/Hodler), an AGPL-3.0, Bitcoin-only
> portfolio tracker, and I'd like it considered for the PikaPods catalogue. It is suggested on
> your feedback site here: https://feedback.pikapods.com/posts/1326/hodler-self-hosted-bitcoin-portfolio-tracker.
>
> It matches your developer requirements: one official multi-arch image
> (ghcr.io/upliftedrockband/hodler, semver tags), one HTTP port (8080, health check /health),
> PostgreSQL only (no Redis needed), login on by default with sign-up limited to the first
> account (REGISTRATION_MODE=FirstUserOnly), and no official hosted service competing with you.
> The persistent folder is /data, where Hodler keeps its generated keys
> (HODLER_SECRETS_DIR=/data/secrets); everything else lives in the database.
>
> The full pod configuration is here:
> https://github.com/upliftedrockband/Hodler/blob/main/deploy/pikapods/README.md
>
> I'd be glad to join the revenue-share programme and to adjust anything that makes the app
> easier to host for you.
>
> Thanks,
> <name>
