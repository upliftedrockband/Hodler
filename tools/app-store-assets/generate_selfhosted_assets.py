#!/usr/bin/env python3
"""Generate the icons and gallery images used by the self-hosting app stores.

Umbrel, Start9, CasaOS, Runtipi, Cosmos, Coolify, Dokploy, CapRover, Zenith,
TryDirect and PikaPods all ask for some mix of a square icon (SVG, PNG or JPEG)
and a few wide screenshots. Everything here is derived from files already in the
repository, so the output is deterministic:

* the mark: ``Hodler.Mobile/assets/logo/hodler-mark.svg``
* the desktop capture: ``docs/images/hero-devices.png``
* the raw phone captures: ``Hodler.Mobile/docs/Screenshots/*_Mobile.png``

Usage:
    python3 -m pip install pillow cairosvg
    python3 tools/app-store-assets/generate_selfhosted_assets.py

Outputs land in ``deploy/assets``:

=========================  ===========  =====================================
File                       Size         Used by
=========================  ===========  =====================================
icon.svg                   vector       Umbrel, Coolify, Dokploy, Cosmos
icon-256.png               256 x 256    CasaOS, CapRover, Start9
icon-512.png               512 x 512    Zenith, PikaPods, TryDirect
logo-512.jpg               512 x 512    Runtipi (JPEG, no transparency)
gallery/1.jpg .. 3.jpg     1440 x 900   Umbrel gallery, screenshots elsewhere
=========================  ===========  =====================================
"""

from __future__ import annotations

import shutil
from pathlib import Path

import cairosvg
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
MOBILE = ROOT / "Hodler.Mobile"
MARK_SVG = MOBILE / "assets" / "logo" / "hodler-mark.svg"
FONTS = MOBILE / "assets" / "fonts"
SHOTS = MOBILE / "docs" / "Screenshots"
HERO = ROOT / "docs" / "images" / "hero-devices.png"
OUT = ROOT / "deploy" / "assets"

GALLERY_SIZE = (1440, 900)
BASE = (13, 13, 13)
EMBER = (64, 34, 8)
TEXT = (248, 244, 238)
MUTED = (189, 179, 167)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size)


def render_mark(size: int) -> Image.Image:
    png = cairosvg.svg2png(url=str(MARK_SVG), output_width=size, output_height=size)
    from io import BytesIO

    return Image.open(BytesIO(png)).convert("RGBA")


def backdrop() -> Image.Image:
    """Near-black base with a soft warm glow, matching the app's dark theme."""
    width, height = GALLERY_SIZE
    image = Image.new("RGB", GALLERY_SIZE, BASE)
    glow = Image.new("L", GALLERY_SIZE, 0)
    ImageDraw.Draw(glow).ellipse(
        (width * 0.15, -height * 0.4, width * 0.85, height * 0.55), fill=255
    )
    glow = glow.filter(ImageFilter.GaussianBlur(160))
    image.paste(Image.new("RGB", GALLERY_SIZE, EMBER), mask=glow)
    return image


def caption(image: Image.Image, headline: str, body: str) -> int:
    """Draws a centred headline and body; returns the y where content may start."""
    draw = ImageDraw.Draw(image)
    width = image.width
    title_font = font("Inter-ExtraBold.ttf", 46)
    body_font = font("Inter-Medium.ttf", 24)
    y = 48
    for text, face, colour, gap in ((headline, title_font, TEXT, 14), (body, body_font, MUTED, 0)):
        box = draw.textbbox((0, 0), text, font=face)
        draw.text(((width - (box[2] - box[0])) / 2, y), text, font=face, fill=colour)
        y += (box[3] - box[1]) + gap
    return y + 36


def fit(image: Image.Image, max_width: int, max_height: int) -> Image.Image:
    scale = min(max_width / image.width, max_height / image.height)
    return image.resize((round(image.width * scale), round(image.height * scale)), Image.LANCZOS)


def rounded(image: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *image.size), radius=radius, fill=255)
    result = image.convert("RGBA")
    result.putalpha(mask)
    return result


def desktop_slide() -> Image.Image:
    image = backdrop()
    top = caption(
        image,
        "Your whole stack. One clear number.",
        "Wallets, exchanges and manual trades in one ledger, calculated on your own server.",
    )
    hero = rounded(fit(Image.open(HERO).convert("RGB"), 1360, GALLERY_SIZE[1] - top - 24), 18)
    image.paste(hero, ((GALLERY_SIZE[0] - hero.width) // 2, top), hero)
    return image


def phones_slide(files: list[str], headline: str, body: str) -> Image.Image:
    image = backdrop()
    top = caption(image, headline, body)
    available = GALLERY_SIZE[1] - top - 24
    phones = [rounded(fit(Image.open(SHOTS / name).convert("RGB"), 420, available), 22) for name in files]
    gap = 36
    total = sum(phone.width for phone in phones) + gap * (len(phones) - 1)
    x = (GALLERY_SIZE[0] - total) // 2
    for phone in phones:
        image.paste(phone, (x, top), phone)
        x += phone.width + gap
    return image


def main() -> None:
    (OUT / "gallery").mkdir(parents=True, exist_ok=True)

    shutil.copyfile(MARK_SVG, OUT / "icon.svg")
    for size in (256, 512):
        render_mark(size).save(OUT / f"icon-{size}.png", optimize=True)

    logo = Image.new("RGB", (512, 512), BASE)
    mark = render_mark(512)
    logo.paste(mark, (0, 0), mark)
    logo.save(OUT / "logo-512.jpg", quality=92)

    slides = [
        desktop_slide(),
        phones_slide(
            [
                "Hodler_Dashboard_Mobile.png",
                "Hodler_Transactions_Mobile.png",
                "Hodler_YearlyPerformancePage_Mobile.png",
            ],
            "Profit, loss and every year in perspective.",
            "Watch-only: Hodler never asks for a seed phrase or a signature.",
        ),
        phones_slide(
            [
                "Hodler_PrivacyMode_Mobile.png",
                "Hodler_SecuritySettings_Mobile.png",
                "Hodler_Currency_Mobile.png",
            ],
            "Private by default.",
            "Your node, your server, your data. No third-party account, no telemetry.",
        ),
    ]
    for index, slide in enumerate(slides, start=1):
        slide.save(OUT / "gallery" / f"{index}.jpg", quality=90, optimize=True)

    print(f"Wrote {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
