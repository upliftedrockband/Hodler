# Google Play listing artwork

Generated from the real app captures in `Hodler.Mobile/docs/Screenshots` by:

```bash
# Pillow, NumPy and CairoSVG are the only dependencies.
python3 -m pip install pillow numpy cairosvg
python3 tools/app-store-assets/generate_store_assets.py
```

The script is deterministic apart from the AI-rendered backdrop in
`generated/`, and it also mirrors the result into
`Hodler.Mobile/fastlane/metadata/android/en-US/images/` so `fastlane supply`
picks the new set up without a second copy step.

## What ships

| Asset | Size | File |
|---|---|---|
| Phone screenshots | 1080 × 1920 | `phone/01-portfolio.png` … `08-languages-currencies.png` |
| 10-inch tablet screenshots | 1600 × 2560 | `tablet/01-portfolio.png`, `tablet/02-every-screen.png` |
| Feature graphic | 1024 × 500 | `feature-graphic.png` |
| App icon | 512 × 512 | `icon-512.png` |

Fastlane folders:

- `phoneScreenshots/1.png` … `8.png`
- `tenInchScreenshots/1.png` … `2.png`
- `featureGraphic.png`
- `icon.png`

Google Play accepts 2–8 phone screenshots between 320 and 3840 px, an aspect
ratio between 16:9 and 9:16, a 1024 × 500 feature graphic, and a 512 × 512
icon without transparency. The tablet set is optional, but having one avoids
the "designed for phones" presentation on large-screen listings.

## The story, in order

1. **Portfolio** — “Your whole stack. One clear number.”
2. **Yearly performance** — “Every year, in perspective.”
3. **Ledger** — “One ledger. Every source.”
4. **Insights** — “Context, not noise.”
5. **Tax-free amount** — “Tax-free, calculated.”
6. **Privacy mode** — “One tap. Nothing visible.”
7. **Security** — “2FA. Biometrics.”
8. **Languages + currencies** — “Your language. Your currency.”

The tablet set repeats the portfolio story and adds the web/PWA view:
“One portfolio. Every screen.”

## Design rules

The listing takes the calm, single-idea shape of the Shelf and GymMane
listings on F-Droid: one centered headline, one supporting line, one large
device. There is no eyebrow, divider, footer, brand lockup or per-screenshot
hint text — those read as listing chrome rather than product UI.

The backdrop is a warm ember night rather than a flat black field: an
espresso-to-ink gradient, a broad amber wash behind the handset, a dim ember
in the upper-right for chromatic depth, a faint ledger dot grid, a soft
vignette and deterministic film grain. The grain also prevents banding on
8-bit displays. The device gets a warm bloom, a rim light along its top-left
edge and a deeper shadow so it reads as an object floating in that light, not
a rectangle pasted on black.

- The captures contain illustrative demo data. The tax-free caption says
  “Not tax advice.” on purpose; keep that if the copy is translated.
- The settings/privacy captures are cropped by 120 px to remove the Android
  status bar; the app bar remains.
- The screenshots use the English listing copy. If localized listings are
  added, duplicate the fastlane `images` folder under the matching locale and
  translate only the headline/body pair in `PHONE_SLIDES`, `DUAL_SLIDE` and
  `TABLET_SLIDES`.
- `generated/hero-16x9.png` is the feature-graphic backdrop. It was produced
  with Higgsfield and is kept here so the build is reproducible without
  regenerating it.
- Re-run the script after replacing a capture in `docs/Screenshots`. Keep the
  same filenames or update the entries at the top of the script.
