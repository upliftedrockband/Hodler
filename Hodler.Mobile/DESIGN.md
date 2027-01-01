---
name: Hodler
description: Bitcoin-only portfolio tracker — glass surfaces over a near-black base, one orange accent.
colors:
  primary: "#FC9E30"
  primary-dark: "#E07C0C"
  primary-on-light: "#C2410C"
  secondary: "#FB9D30"
  on-accent: "#000000"
  bg-dark: "#0A0A0C"
  surface-dark: "#131315"
  text-dark: "#F1F5F9"
  text-muted-dark: "#A1A1AA"
  bg-light: "#F8FAFC"
  surface-light: "#FFFFFF"
  text-light: "#020000"
  text-muted-light: "#71717C"
  success: "#22C55E"
  success-on-light: "#15803D"
  error: "#EF4444"
  error-on-light: "#B91C1C"
typography:
  display:
    fontFamily: "Inter"
    fontSize: "32px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "-1px"
  headline:
    fontFamily: "Inter"
    fontSize: "24px"
    fontWeight: 700
    lineHeight: 1.25
  title:
    fontFamily: "Inter"
    fontSize: "18px"
    fontWeight: 600
    lineHeight: 1.3
  body:
    fontFamily: "Inter"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.45
  label:
    fontFamily: "Inter"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.3
  mono:
    fontFamily: "JetBrainsMono"
    fontSize: "13px"
    fontWeight: 400
    lineHeight: 1.4
rounded:
  sm: "8px"
  md: "12px"
  lg: "20px"
  pill: "100px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-accent}"
    rounded: "{rounded.md}"
    padding: "16px"
  button-secondary:
    textColor: "{colors.text-dark}"
    rounded: "{rounded.md}"
    padding: "16px"
  card-glass:
    backgroundColor: "{colors.surface-dark}"
    rounded: "{rounded.lg}"
    padding: "16px"
  input:
    backgroundColor: "{colors.surface-dark}"
    rounded: "{rounded.md}"
    height: "50px"
  fab:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-accent}"
    rounded: "16px"
    size: "56px"
---

# Design System: Hodler

## Overview

Hodler is a Bitcoin-only portfolio tracker for Android and the web. The visual world is a near-black base with a single saturated orange accent, and content floating on translucent glass cards. It is not a marketing surface: every screen is an operating surface for reading numbers, so the hierarchy is built around legibility of amounts and dates, and the decoration is held to one idea (the glass layer).

Both themes are first-class. Dark is the default because the app is used at night, in bed, checking a price; light exists for daylight use and must never be a quick inversion.

The palette, type and shape all live in `lib/core/utils/theme.dart` and `lib/core/theme/app_theme_extensions.dart`. Those files are the source of truth; this document records them so new screens do not invent a parallel system.

## Colors

### Primary

- **Bitcoin orange `#FC9E30`** — the only accent. Primary buttons, FAB, the selected state, the brand mark, chart accents.
- **On accent is black `#000000`.** White on `#FC9E30` measures 2.08:1 and is banned; black measures 10.07:1.
- **Primary dark `#E07C0C`** — used for the small action buttons that expand off the FAB. Also carries black foreground.
- **Accent text on light `#C2410C`** — `AppThemes.primaryTextColor(context)`. The accent fill drops to 2.08:1 on white, so any *orange text or numeral* on a light surface (the wallet balance, an accent value) uses this instead. Dark surfaces keep `#FC9E30`.

### Neutral

- **Dark base `#0A0A0C`**, surface `#131315`. Text `#F1F5F9`, muted text `#A1A1AA` (7.7:1 on the base).
- **Light base `#F8FAFC`**, surface `#FFFFFF`. Text `#020000`, muted text `#71717C` (4.6:1 — the floor, do not lighten it).

### Named Rules

- **Gain and loss are semantic, not decorative.** Use `AppThemes.positiveColor(context)` / `negativeColor(context)`; the raw `success` and `error` constants are for *fills* only, because `#22C55E` on white is 2.28:1.
- **Never grey out secondary text on a colored fill.** Tint it from that hue or use the on-accent foreground.
- **Small labels skip the tinted fill.** A 10% hue fill lifts the surface toward the label colour and pushes a 10px chip label below 4.5:1 on light. Status chips (synced, watch-only, OK) are hairline outlines in the label colour instead.
- **White plates keep dark artwork.** Anything that sits on a white plate (wallet marks, exchange marks, the QR plate on wallet details) uses `surfaceLight` with a `textLight` glyph and a hairline `outline` border so the plate separates from a light card. The hairline is painted **over** the mark (`foregroundDecoration`), never as the plate decoration's own border: a decoration border insets its child, which leaves a hairline of the white plate showing around every mark that carries a dark background of its own.

## Typography

Inter for everything, JetBrains Mono for quantities that must align (BTC amounts, fees, hashes). Both are bundled under `assets/fonts` and declared in `pubspec.yaml`; nothing is fetched at runtime. Noto Sans Arabic (400–700) is bundled as the fallback for Arabic and Persian, which Inter does not cover.

### Hierarchy

- **Display** — 32px / 700, used for the app wordmark and the largest balance.
- **Headline** — 24px / 700, page and section heads.
- **Title** — 18px / 600, card titles and list-row primary text.
- **Body** — 14px / 400, default copy.
- **Label** — 12px / 500, field labels, captions, table headers (often uppercased with tracking).
- **Mono** — 13px / 400 via `AppThemes.mono(...)`; 10px captions via `monoCaption`.

Map text to `Theme.of(context).textTheme` roles. Fixed `fontSize` values are a known drift in older screens, not a pattern to copy.

## Layout

- Content is constrained: 1440px maximum on the dashboard, 440px for auth and server-selection cards, `ResponsivePageBody` (1400px max by default, 16/24/32px gutters) for settings pages. The settings index caps at 1080px. From a 900px content width it pairs cards into rows that share one height instead of two independent stacks — Security beside Preferences, then Data Management beside Support & Legal (one column below 900px) — so the page has no hole under a shorter column; the administrator-only Administration card spans the full row beneath them with its two controls side by side from 640px of card width. The community card places its two actions side by side from 600px of card width, with the support legal note under the GitHub action so the two halves end at the same height. The community card and the landing's support panel carry the same provider-branded tip pair, and that pair fills the container it sits in: equal halves while both labels fit on one line, stacked full width below that, never at their own measure with dead space beside them.
- Breakpoints come from `MediaQueryService`: compact `< 600`, medium `600–1023`, expanded `>= 1024`.
- Spacing scale: 4 / 8 / 12 / 16 / 24 via `context.spacing`.
- Touch targets are at least 48dp on Android, 44pt on iOS. A small visual control gets its padding, not a smaller hit area.

## Elevation & Depth

Two devices only:

1. **Glass** — `GlassCard` / `context.glassCard`: a translucent surface over the page, a 1px hairline border, and a wide soft shadow (`blur 24`, `offset (0, 8)`). It falls back to an opaque surface when the system asks for reduced motion.
2. **Outline** — tables, metric grids and detail panels use a 1px `colorScheme.outline` border with no shadow.

Bottom sheets (`context.glassBottomSheet`) follow the same logic: dark theme keeps the translucent white tint, light theme uses a near-opaque white surface (`surfaceLight` at 0.95) so the sheet is readable over the page instead of a washed-out grey.

Do not stack a border on a wide soft shadow, and do not add a second shadow vocabulary.

### Metric tiles

`MetricsGrid` tiles (`lib/core/widgets/metrics_grid.dart`) show a label, one primary figure, and optionally a percentage annotation (`MetricEntry.valueSuffix`). The percentage sits **beside the fiat amount on the same row** — `€87,199.45 (4,124.92%)` — in parentheses, in the same colour as the amount and one step down in size. It is never stacked under the amount by default and never shrinks the figure with a `FittedBox`; when a tile is too narrow for both, the percentage wraps onto the next line whole so neither number is truncated. Labels end with a tooltip (`MetricEntry.description`), the icon sits to their right.

## Shapes

- Radii: 8 (small controls, chips), 12 (cards, inputs, buttons), 20 (large surfaces), 100 (pills and period selectors).
- Cards stay at 12–20. Pills are for the segmented period control and status chips only.
- The FAB is a 56dp rounded square (16px radius), not a circle.

## Components

### Buttons

- **Primary** — orange fill, black text, 16px vertical padding, 12px radius. Disabled state drops to the surface, never to a faded orange.
- **Secondary** — outlined, `onSurface` text.
- **Destructive** — `negativeColor(context)` text or a red fill for swipe backgrounds; the label always says what is deleted.
- **Provider tip buttons** — `SupportServiceButton` (`lib/core/widgets/support_service_button.dart`), created as `.coffee`, `.kofi`, `.patreon`, `.liberapay` or `.bitcoin`, not by picking a color at the call site. Brand fill, black label and mark (white on Bitcoin's dark green), 12px radius, 48dp height, trailing `open_in_new` except on Bitcoin. They are the only controls allowed to use those fills. They are never listed inline on the landing page or settings card: a single "Ways to support" trigger opens the shared `SupportOptionsDialog` chooser (`lib/core/widgets/support_options_dialog.dart`), which stacks the five buttons at full width and carries the legal note.

### Support sheets

The support chooser (`showSupportOptionsDialog`, `lib/core/widgets/support_options_dialog.dart`) opens as a modal bottom sheet below 600px of width and as a centred 520px-max dialog otherwise. It lists Buy Me a Coffee, Ko-fi, Patreon, Liberapay and Bitcoin; the first four open the provider's site, while Bitcoin closes the chooser and opens `showDonateBitcoinDialog`.

The bitcoin support route (`showDonateBitcoinDialog`, `lib/core/widgets/donate_bitcoin_dialog.dart`) is the only place the support ask collects an on-chain tip, and it never leaves the app. Below 600px of width it opens as a modal bottom sheet: the shared `BottomSheetHeader` drag handle and close, `context.glassBottomSheet`, 16px gutters, safe area and keyboard inset, with the form scrolling under a 90%-height cap. The sheet is the phone's shape for a long form; a screen-height card floating in dead margin is a desktop pattern. The code grows into the sheet's width (up to 232px) because scanning is the reason the surface exists, while the hand-off, address, presets and amount follow it. From 600px the same form opens as a centred 680px-max dialog with the code and the hand-off in two columns; its narrow fallback keeps the 180px code so the details beside it stay in view.

### Cards / Containers

- `GlassCard` for content that floats over the page background; `institutionalZincCard` for flat panels that need to read as data, not decoration.
- One card per idea. No cards inside cards.
- The dashboard's two entries — the ledger and the Learn & Insights page — are one `PromoCard` (`lib/core/widgets/promo_card.dart`) in two anatomies. At every width the dashboard uses the compact **plated tile** for both: accent icon plate, 17px heading, one supporting line, and the action pinned to the card's bottom edge. Beside the yearly chart they share one column and stack — the ledger on top, Learn & Insights directly under it — and the chart sets the row height while the tiles split it, so the pair closes on the chart's base instead of leaving a hole. There the ledger keeps the tinted surface and the insights tile keeps glass, so the column does not read as two identical orange cards. Below 1024px, where the chart, ledger and insights tile stack in that order, both tiles keep the same compact dimensions and the insights tile takes the tinted accent surface because it is then a full-width entry. The **band** anatomy — bare graduation-cap icon, 24px heading, the full sentence, the action set in uppercase across the base with the chevron opposite — remains available for a row-wide entry, but the dashboard no longer switches to it. Both anatomies share one hover response — a 2px lift, a warmer fill and a brighter border over 180ms, with the lift dropped under reduce motion and the chevron nudging in the reading direction.

### Inputs / Fields

- Filled with a translucent glass tint, 12px radius, 50dp height (`context.sizes.inputHeight`), orange 1.5px border only on focus.
- Light theme fills with a 3% ink tint and a 14% ink border, because white-on-white would erase the field.
- Every field has a visible label; errors appear inline under the field.

### Connect sheets

Both the wallet and exchange sheets share one header (`BottomSheetHeader`) and one step rail (`ConnectWizardSteps`): accent-filled numerals, neutral labels, a completed orange connector. Options are a grid of tiles — two or three wallet columns by width, and four exchange columns so the catalogue lands in a handful of short rows — each showing the exchange's official square brand mark filling a white plate edge to edge, so dark-on-dark artwork stays legible in the dark theme and every exchange is recognised by its real icon. The mark is one widget, `ExchangeLogo` (`features/exchange/presentation/exchange_logo.dart`), shared by the picker, the configuration step, the connected-exchange row and the exchange details page, with a rounded clip at 24% of its size and an initials plate as the only fallback. On a wide window the wizard keeps one 640px column (header, steps, grid and action together) instead of stretching across the sheet. Manual entry is the only glyph, since it is not a brand.

The configuration step opens with the selected wallet's avatar, not a generic wallet icon: hardware wallets default to their brand mark on the same white plate, manual entry to the Bitcoin glyph on the avatar colour. Tapping the avatar (or its edit badge) opens `AvatarPicker`, which offers the brand mark back, seven avatar colours, and the icon set; a custom choice is stored in the wallet's `icon`/`color` and rendered by the shared `WalletAvatar` in the connect sheet, picker and wallet list alike. Brand marks are stored as `brand:<type>` rather than an icon index.

### Navigation

- Material app bars with leading back, left-aligned title (`HodlerAppBar` for detail screens).
- The dashboard is the hub: settings from the app bar, add-wallet/add-exchange from the expanding FAB, the ledger and Learn & Insights tiles stacked in the column beside the yearly chart (the chart, ledger and insights tile stack in that order below 1024px). On web the brand lockup in the app bar is also a link to the public landing page (it is the only app bar control that leaves the app), and the settings footer reports the version of the instance serving the page, so the client and the API never disagree about which build is running.
- The connected-sources area shows at most three wallets and three exchanges. When a section hides rows, its header carries a "See all" action (`SectionLink`) that opens the full list, which reuses the same cards without a second section header. The action is plain accent text with a chevron mirrored in RTL — no fill, border or minimum height — so a header with the action stays exactly as tall as one without it, even when two sections share a row. Hover underlines the label rather than painting a background.

### Insights page

`lib/features/insights/` is a **Read** surface: the visitor is there to understand the number on the dashboard, not to act. It keeps the operate-world contract — glass, one accent, mono figures — and spends the page on legible explanations.

- It contains no forecast. Every figure is either published by a named source or measured from the instance's own data: stored daily closes (`/api/Portfolio/bitcoinPrice`), the Crypto Fear & Greed Index published by alternative.me and cached by the instance (`/api/Market/sentiment`), headlines from the Bitcoin feeds the instance follows (`/api/Market/news`), the portfolio summary, and the deterministic halving schedule. Every third-party figure names its source, and none of them is dressed up as an in-house measurement.
- Composition is a headline, then a wide row that pairs the market band (live price, the 7-day / 30-day / 1-year moves, and a chart of the stored closes) with the fear and greed card, the news card, then two paired rows — holdings-at-any-price with the sats converter, the halving schedule with a plain-language glossary — then the white paper and Lightning Network reading sections, both folded to their headers so the long guides do not bury the page, and a closing disclaimer. The live price carries the selected window's move directly under it — the same first-close-to-live-price comparison the line takes its colour from, labelled with the window (`+12.4%  1Y`) — so changing a pill changes the number under the price as well as the line; the three fixed moves stay as the at-a-glance comparison, and the selected window's figure matches its fixed counterpart when the two describe the same stretch. A window still being read keeps a skeleton in the move's place, and a missing history reads as an en dash, never a zero. The price chart reuses the portfolio chart's line-and-area style, touch tooltip and period pills — one `PeriodPills` control shared with the dashboard — and runs from a week to Max. The instance serves at most 400 days per request, so the client reads a wider window (2Y, 3Y, Max) as adjacent chunks and draws one merged series; a failed chunk is reported as missing history rather than drawn as a gap. It opens on the year so the line and the one-year move describe the same stretch, and ends on the live price so the line and the headline figure agree. The eight labels outgrow a phone card, so the row scrolls sideways and the active pill is always kept in view; widening a window shows the chart skeleton in place instead of collapsing the card. A missing history is said in the chart's space instead of drawn as a flat line. The card carries no provenance footnote. Below 880 px of content width every pair stacks. A pair shares one row height: the taller card is measured and the shorter one stretches to it, so the row closes on one line instead of leaving a hole under the shorter card. A stretched card fills the height it inherits — its reading centres in the free space and its hairline footnote stays on the bottom edge — so both cards' footers sit on the card base rather than one floating mid-air.
- The holdings card is a calculator, not a projection: a slider picks a hypothetical BTC price and the card multiplies the reported holdings by it, compares the result with net invested, and names the break-even price. Its footnote always says it is hypothetical.
- The sats converter (`sats_converter_card.dart`) is one glass card holding two kinds of well: a labelled bitcoin input and, beneath it, two result plates — the satoshi count and the fiat value, captioned with the selected currency (`EUR VALUE`, `SATOSHIS`). The wells are flat `outline`-bordered recesses, not nested cards, so the card keeps one surface. Four quick amounts follow, and the two result plates sit side by side until the card is too narrow to hold a long fiat figure, then stack. Everything it shows is public price maths, so privacy mode leaves it readable.
- The fear and greed card (`fear_greed_card.dart`) opens with a half-donut scale — five bands from extreme fear to extreme greed in the gain/loss colours, two intensities per side and a muted neutral in the middle — with the score set large inside the hole and the band named in a hairline chip beside the title. A rounded tick rides on the ring rather than a needle sweeping across the figure, so it never crosses the number; it settles from neutral to the reading in one 900 ms sweep, skipped under reduce motion. The card explains the score as a fact about the crowd rather than a formula: one plain sentence beside the gauge says what a reading in this band means (scared and selling, or confident and buying) and drops under the dial when the card is paired in a row, the dial takes most of the card's measure so a stretched card never carries a pool of empty glass, and a hairline footer carries when it was updated and that alternative.me published it, opposite the "not a signal to trade on" line. No caching, index construction or instance plumbing is shown to the reader. The bands dim and the gauge falls back to an en dash when the cached index is unavailable, and the sentence says there is no reading right now instead of drawing a zero. The scale stays left-to-right inside RTL layouts, because a value axis does not mirror.
- The news card (`bitcoin_news_card.dart`) lists up to six headlines, each a full-row tap target that opens the article in the browser: the publication name in uppercase mono, the published day in the reader's locale, the headline, then a two-line plain-text summary. Rows are separated by hairlines rather than nested boxes, and a card wide enough to exceed a readable measure splits the headlines into two columns instead of stretching each line across the page. An unreachable feed shows a cloud-off icon and one sentence, never an empty card, and the feed markup is stripped by the API so the client never renders third-party HTML.
- The halving rows pair each epoch's date and subsidy with the price on the day and a year later, labelled with words rather than a cramped four-column table. Missing closes render as an en dash, never as zero. The next-halving chip stacks its date under its label when the card is too narrow to hold both on one line.
- The white paper and Lightning sections (`bitcoin_whitepaper_section.dart`, `lightning_network_section.dart`) are reading breaks, not cards: hairline-ruled bands on the page background. Each is an accordion that starts folded: the header — brand eyebrow, display heading and provenance line — is the whole disclosure target, and a chevron turns from down to up as the body opens. The non-technical / technical track belongs to the open state and is not shown while the section is folded. The body reveals with one 220ms size transition, skipped under reduce motion, and is not built while closed. The white paper sets a summary, a four-step payment path, six illustrated concepts and a key takeaway with the original PDF; the Lightning section pairs a two-hop routing figure with the channel lifecycle, then speed/fees/fit facts and the trade-offs. The figures are custom-painted in fixed coordinate spaces so their labels keep the mockup's proportions, and the diagrams stay left-to-right in RTL because they describe flow, not reading order.
- Everything the user owns (holdings, average cost, scenario value, net invested) is masked by privacy mode; the public BTC price, the sentiment score, the headlines, the sats converter output and the halving schedule stay readable, because none of them describe the user.

### Privacy mode

- `PrivacyCubit` (`lib/core/application/privacy_cubit.dart`) holds one session-scoped flag for the whole app. Every figure-bearing screen carries the eye toggle (`PrivacyToggleButton`, `visibility_outlined` / `visibility_off_outlined`) in its app bar, so flipping it on the dashboard also masks the ledger, transaction details, wallet details, exchange details and the year-detail page. The mode is never persisted: restarting the app shows values again rather than leaving a user staring at a page that looks broken.
- The mask is always the same six dots (`privacyMask` in `lib/core/widgets/privacy.dart`), so it never leaks how many digits a value has. The trend glyph and gain/loss chip are dropped while hidden because direction is as sensitive as the figure.
- Masked figures take `onSurfaceVariant` and are announced as "Values hidden". Labels, dates, wallet names, addresses, API keys and the period selector stay readable.
- Charts are replaced by `PrivacyPlaceholder` (lock glyph plus "Values hidden"), not merely blanked. The period selector stays mounted so the card does not reflow when toggling.
- Out of scope on purpose: the public BTC market price stays readable (the user's own average cost does not), and the form that adds or edits a transaction is never masked, since the user is typing those numbers.

### Brand mark

`assets/logo/` holds the source artwork plus 1x/2x/3x PNGs; never redraw, recolor or stretch them. Two lockups are derived from the source SVG: the horizontal `hodler_logo.png` (mark beside wordmark) and the stacked `hodler_logo_stacked.png` (mark above wordmark). Spacious surfaces — login, server selection, the README hero — use `HodlerLogoStacked`; compact surfaces use `HodlerLogoMark` (the orange tile with the dark "H") at 28dp beside the product name in an app bar. The wordmark is cut light from the dark app-icon canvas, so both lockups belong only on dark surfaces (the README serves `hodler-lockup-stacked-on-light.svg`, a dark-wordmark variant, for light mode). Do not put the mark back inside a tinted rounded container — the tile already is one. `web/favicon.png` and `web/icons/Icon-*.png` (PWA, maskable, Apple touch) are rasterized from `hodler-mark.svg` at 64px and 192/512px, and the Android launcher art is derived from it too: `mipmap-*/ic_launcher.png` (the tile, API < 26), `mipmap-anydpi-v26/ic_launcher.xml` (orange background + `drawable/ic_launcher_foreground.xml`, the dark "H", with a monochrome layer), and `drawable-*/splash_logo.png` (the stacked lockup on `#0A0A0C`). Keep them in sync if the artwork changes. On Android 12+ the system splash (`values-v31/styles.xml`) uses `@mipmap/ic_launcher` on `@color/splash_background`; older versions show `drawable/launch_background.xml`.

### Landing page (standalone web)

The public landing lives in `lib/features/landing/`. It is the web front door: `/home` opens it as a shareable address (Flutter path URL strategy, so the server's `index.html` fallback resolves the deep link), and an unauthenticated launch at `/` shows it as the start screen. An authenticated session opens the dashboard directly; `?app=1` is the PWA and explicit-app entry and skips the landing too. The dashboard's brand lockup opens `/home`, its "Open Hodler" action returns to the app, and the server-selection screen keeps a back arrow to the landing. The landing updates the address bar so a reload stays where the visitor was.

- "Get Hodler" (`landing_distribution.dart`) sits between the privacy band and the currency/language band: a heading and lead, then four hairline-ruled rows — desktop downloads, mobile app, one-click deploy, self-hosted app stores — each with its copy on the left (the FAQ's 4/7 split) and downloads or badges on the right. The desktop row (`landing_desktop_downloads.dart`) detects the visitor's OS, defaults macOS to ARM64 and offers All-in-One and Desktop Client installers for each platform/architecture, with the latest release tag injected at build time and SHA256SUMS/all-releases links; Linux exposes both `.deb` and `AppImage` per edition. Below it a badge is the channel's bundled mark as a 40px app icon, a small uppercase action line ("Get it on", "Deploy on", "Available on") over the bold name, and a trailing `arrow_outward`; hover and focus raise the fill, brighten the border and turn the arrow accent. Planned channels keep their place but drop to a hairline border with no fill, a desaturated mark and "Coming soon", and are not controls. Badges share one width across rows; a row picks the column count that leaves no lone orphan (four sit two by two).
- Without an app behind it (the static site), the page's primary action is "Get Hodler" with a downward arrow in the nav, the hero and the close, the privacy band keeps only its source link, and the close reads "Install the app, start your own server…".
- The landing is a **Persuade** surface. It keeps the app's dark, near-black glass world and forces `AppThemes.darkTheme`; it does not follow the app's light setting, because the brand lockups and the hero artwork are cut for dark surfaces.
- Composition is editorial rather than a card grid: a hero artwork that carries the promise on its own, a horizontal integration rail, three alternating product chapters, a cross-platform stage, a privacy band, a currency/language band, an FAQ, a source band and a centred close. The product captures belong to the chapters that explain them, never to the hero. Do not add eyebrow labels or a row of equal icon cards.
- The page closes on one hairline-ruled row: the brand lockup at the start, then Privacy, Impressum and Source at the end (stacked below 480px). The footer repeats nothing from the page above it — no tagline, no project/support link groups, no legal stamp — because those destinations already live in the chapters and the source band, so the row reads as a signature rather than a second sitemap.
- In the nav the wordmark and the open-app button keep the line: the locale menu hides below 420px, because the language band further down still offers every locale.
- The product previews are **captured from the app**, not redrawn: `docs/Screenshots/` keeps the full-size originals and `assets/images/screenshots/` ships them. They are labelled "Illustrative data" and never claim live prices. The tax preview stays a built preview because its privacy toggle is real: it masks figures with the app's fixed six-dot `privacyMask` and blanks the chart, so the marketing page demonstrates the app's privacy mode. Captures are also replaced by a lock stand-in when that toggle is on. Captures render through `LandingCapture`, which loads a **resolution-aware asset family**: a base file sized to the largest slot each capture fills, a `2.0x/` variant, and a `3.0x/` variant where the capture really holds three times the slot's pixels (phone, tablet and ledger; the stage's phone slot is 188pt, so its 872px original is a true 3×). Flutter resolves the variant against `devicePixelRatio`, so a 2× screen paints its slot with its own pixels instead of stretching the 1× file; sampling stays mipmapped linear, because cubic softening is what made downscaled text smear. **Nothing is upscaled to fabricate a variant.** The desktop dashboard (1600px for a ~850pt laptop screen) and the portfolio card in the first chapter (807px for a 430pt slot) do not reach 2× and stop at the `2.0x/` file; a 3× export needs a re-capture at `deviceScaleFactor: 3`, not a resample. The portfolio card's bitmap is already trimmed to its own rounded edge, so the page must not wrap it in a second border, a grey plate, or a drop shadow on the near-black page; it sits on the shared accent glow like the ledger capture.
- The cross-platform stage (`landing_devices.dart`) is the mock's device lineup: a laptop carrying the dashboard capture, with the tablet and the phone overlapping its lower right corner at a slight rotation. It assembles once when scrolled into view (laptop, then tablet, then phone, each unwinding its rotation) and the tablet and phone lift off the laptop on hover; reduce motion skips both. Below 900px of content width the tablet drops and the phone overlaps the laptop directly. The stage is one image in the semantics tree, announced by `landingEverywhereAlt`.
- Timeseries charts stay left-to-right inside RTL layouts so the bars and year labels do not disagree. The terminal command likewise stays LTR. The hero's coin image is never flipped (the Bitcoin glyph would mirror); the copy mirrors over the unflipped image, and figures keep an explicit LTR direction inside RTL cards.
- Integrations use the bundled brand marks on white plates, filled edge to edge so each exchange reads as its real app icon; an exchange without a bundled mark shows its initials on the same plate, so the rail still lists every exchange in `ExchangeData` instead of dropping the ones that have no artwork yet. Nothing is fetched at runtime. The source band closes with a "Support the project" panel opposite the GitHub actions: the panel's paragraph takes its full measure, followed by a single "Ways to support" trigger rather than a row of brand buttons. The trigger opens the shared `showSupportOptionsDialog` chooser, where the five support routes are shared `SupportServiceButton`s in their own fills — Buy Me a Coffee `#FFDD00`, Ko-fi `#72A4F2`, Patreon `#FF424D`, Liberapay `#F6C915` with black labels and Bitcoin `#17402F` with a white label — never embedded scripts, and those fills appear nowhere else on the page. Each button leads with its provider's bundled mark (`assets/images/support/`) so the destination is legible before the tap. The settings community card renders the same single trigger and opens the same chooser, so the support destinations look identical inside the app and on the page that advertises them.
- The integration rail is the landing's one continuous motion: it drifts at 30 px/s around a seamlessly repeated track, with a soft mask at both edges. It runs without a control and pauses on hover, on drag, while it is scrolled out of view and when the app is backgrounded, so the moving content stays readable without a button to manage. With reduce motion on, the drift stops, the track renders once, and the paged chevrons take over.
- Hero imagery: `assets/images/landing/hero-3d.png`, an original generated glass-coin render made for Hodler. Origin and changes are recorded in `assets/ATTRIBUTION.md`; the app does not fetch it remotely.

### Signature Component: the portfolio chart

`ChartService.buildLineChart` — a 2.5px line in `positiveColor`/`negativeColor` with a faded area under it, a 160px-tall glass card wrapper, and a `PeriodPills` row below it (1W / 1M / 3M / 6M / 1Y / 2Y / Max). The selector is the control; the chart is never interactive without it. `PeriodPills` is shared: the insights price chart uses the same control above its line from 1W to Max, so both charts change window with one recognisable instrument. It renders to its labels, never stretched; `ScrollablePeriodPills` centres it while it fits, scrolls it when it does not, fades only the clipped edge, and brings the active pill into view so the selected window is never the one hidden past the edge. The price chart samples a multi-year series down to the points a compact line can show, while its gain or loss still comes from the first and last close of the whole window.

## Do's and Don'ts

### Do:

- Use tokens: `context.spacing`, `context.radii`, `context.sizes`, `context.insets`, `Theme.of(context).colorScheme`.
- Keep amounts in mono so digits line up across rows.
- Check both themes and both text directions (Arabic and Farsi ship).
- Keep every tappable control at 48dp, with a `tooltip` or `Semantics` label.

### Don't:

- Put white text on the orange accent, or green/red text on light surfaces without the `*OnLight` variants.
- Introduce a second accent color. Bitcoin orange is the only one.
- Use blur as decoration on scrollable content, or stack glass inside glass.
- Hard-code a hex value in a screen — extend the theme instead.
- Add an altcoin, a token list, or "crypto" framing. The product is Bitcoin only.
