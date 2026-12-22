#!/usr/bin/env python3
"""Generate the Android listing artwork for Hodler (F-Droid / fastlane metadata).

The script is deterministic: it reads the real app captures from
``Hodler.Mobile/docs/Screenshots`` and the bundled Inter fonts, then writes
phone/tablet screenshots, a feature graphic and the 512 px icon.

Usage:
    python3 tools/app-store-assets/generate_store_assets.py

Outputs land in ``Hodler.Mobile/docs/store`` and the fastlane image folders.
Listing limits that matter here (F-Droid renders the fastlane images):
  * phone screenshot: 320-3840 px, aspect between 16:9 and 9:16
  * tablet screenshot: 320-3840 px, aspect between 16:9 and 9:16
  * feature graphic: 1024 x 500 px
  * icon: 512 x 512 px
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[2]
MOBILE = ROOT / "Hodler.Mobile"
SHOTS = MOBILE / "docs" / "Screenshots"
FONTS = MOBILE / "assets" / "fonts"
LOGO = MOBILE / "assets" / "logo"
OUT = MOBILE / "docs" / "store"
FASTLANE = MOBILE / "fastlane" / "metadata" / "android" / "en-US" / "images"

ORANGE = (252, 158, 48)
ORANGE_DEEP = (224, 124, 12)
# Warm-tinted neutrals sit better on the ember backdrop than the app's cool
# grays, without losing contrast against the near-black base.
TEXT = (248, 244, 238)
MUTED = (189, 179, 167)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size)


EXTRA_BOLD = "Inter-ExtraBold.ttf"
BOLD = "Inter-Bold.ttf"
SEMIBOLD = "Inter-SemiBold.ttf"
MEDIUM = "Inter-Medium.ttf"
REGULAR = "Inter-Regular.ttf"
MONO = "JetBrainsMono-Medium.ttf"


@dataclass(frozen=True)
class Slide:
    asset: str
    headline: str
    body: str
    output: str
    crop_top: int = 0


PHONE_SLIDES = [
    Slide(
        "Hodler_Dashboard_Mobile.png",
        "Your whole stack.\nOne clear number.",
        "Live value, profit and loss, net invested and average cost — calculated by your own server.",
        "01-portfolio.png",
    ),
    Slide(
        "Hodler_YearlyPerformancePage_Mobile.png",
        "Every year,\nin perspective.",
        "Signed gains, percentage change and year-end value for every year you have held Bitcoin.",
        "02-yearly-performance.png",
    ),
    Slide(
        "Hodler_Transactions_Mobile.png",
        "One ledger.\nEvery source.",
        "Manual trades, exchange history and on-chain wallet activity in one filterable record.",
        "03-ledger.png",
    ),
    Slide(
        "Hodler_InsightsPageNews_Mobile.png",
        "Context,\nnot noise.",
        "Fear & greed and merged Bitcoin headlines. Market context, never a trading signal.",
        "04-insights.png",
    ),
    Slide(
        "Hodler_PortfolioValueSection_Mobile.png",
        "Tax-free,\ncalculated.",
        "The fiat amount you could cash out tax-free today, using your jurisdiction's holding period. Not tax advice.",
        "05-tax-free.png",
    ),
    Slide(
        "Hodler_PrivacyMode_Mobile.png",
        "One tap.\nNothing visible.",
        "Privacy mode hides every portfolio figure, chart and gain/loss chip across the app.",
        "06-privacy.png",
        crop_top=120,
    ),
    Slide(
        "Hodler_SecuritySettings_Mobile.png",
        "2FA.\nBiometrics.",
        "A second factor, fingerprint or face unlock, and a password you control.",
        "07-security.png",
        crop_top=120,
    ),
]

# Language and display-currency screens belong together: both answer "read this
# in the terms I think in" and one combined slide keeps the set at eight.
DUAL_SLIDE = (
    ("Hodler_Language_Mobile.png", "Hodler_Currency_Mobile.png"),
    "Your language.\nYour currency.",
    "Five languages and twelve fiat currencies, including full right-to-left layouts.",
    "08-languages-currencies.png",
    120,
)


def radial_glow(
    size: tuple[int, int],
    center: tuple[float, float],
    radii: tuple[float, float],
    color: tuple[int, int, int],
    peak_alpha: float,
    *,
    power: float = 2.2,
) -> Image.Image:
    """An elliptical, screen-blendable wash with a soft shoulder."""
    w, h = size
    yy, xx = np.mgrid[0:h, 0:w]
    rx, ry = radii
    dist = np.sqrt(
        ((xx - center[0]) / max(rx, 1)) ** 2
        + ((yy - center[1]) / max(ry, 1)) ** 2
    )
    falloff = np.clip(1.0 - dist, 0.0, 1.0) ** power
    alpha = (falloff * peak_alpha * 255).astype(np.uint8)
    layer = np.zeros((h, w, 4), dtype=np.uint8)
    layer[..., 0] = color[0]
    layer[..., 1] = color[1]
    layer[..., 2] = color[2]
    layer[..., 3] = alpha
    return Image.fromarray(layer, "RGBA")


def dot_grid(
    size: tuple[int, int],
    spacing: int,
    color: tuple[int, int, int],
    alpha: int,
) -> Image.Image:
    """A faint engineering grid of 2 px dots, like a quiet ledger page."""
    w, h = size
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    for y in range(spacing // 2, h, spacing):
        for x in range(spacing // 2, w, spacing):
            draw.ellipse((x - 1, y - 1, x + 1, y + 1), fill=(*color, alpha))
    return layer


def vignette(size: tuple[int, int], strength: float = 0.55) -> Image.Image:
    """Corner falloff that keeps the eye on the device and the copy."""
    w, h = size
    yy, xx = np.mgrid[0:h, 0:w]
    nx = (xx - w / 2) / (w * 0.62)
    ny = (yy - h / 2) / (h * 0.66)
    dist = np.sqrt(nx ** 2 + ny ** 2)
    edge = np.clip((dist - 0.52) / 0.72, 0.0, 1.0) ** 1.55
    alpha = (edge * strength * 255).astype(np.uint8)
    layer = np.zeros((h, w, 4), dtype=np.uint8)
    layer[..., 0] = 4
    layer[..., 1] = 3
    layer[..., 2] = 5
    layer[..., 3] = alpha
    return Image.fromarray(layer, "RGBA")


def background(width: int, height: int, *, portrait: bool = True) -> Image.Image:
    """A warm ember night: layered amber light, a quiet dot grid and grain.

    The flat near-black field read as an empty letterbox. This keeps the app's
    dark world but gives it atmosphere: an espresso-to-ink base, a broad amber
    wash behind the device, a cool ember in the far corner for depth, then a
    faint dot grid, vignette and film grain so the gradient never bands.
    """
    top = np.array([42, 29, 20], dtype=np.float32)
    bottom = np.array([10, 8, 10], dtype=np.float32)
    ramp = np.linspace(0, 1, height, dtype=np.float32)[:, None, None]
    base = np.broadcast_to(top, (height, width, 3)) * (1 - ramp) + np.broadcast_to(
        bottom, (height, width, 3)
    ) * ramp
    image = Image.fromarray(base.astype(np.uint8), "RGB").convert("RGBA")

    # Broad amber atmosphere centred behind the handset.
    image = Image.alpha_composite(
        image,
        radial_glow(
            (width, height),
            (width * 0.5, height * 0.60),
            (width * 0.78, height * 0.42),
            (255, 142, 48),
            0.13 if portrait else 0.10,
            power=2.4,
        ),
    )
    # A shallow sky light warms the title block so the top is not a dead band.
    image = Image.alpha_composite(
        image,
        radial_glow(
            (width, height),
            (width * 0.5, -height * 0.10),
            (width * 0.72, height * 0.34),
            (255, 184, 116),
            0.05,
            power=1.8,
        ),
    )
    # Tight core so the device sits in a pool of light rather than a flat wash.
    image = Image.alpha_composite(
        image,
        radial_glow(
            (width, height),
            (width * 0.5, height * 0.64),
            (width * 0.40, height * 0.24),
            (255, 178, 92),
            0.085 if portrait else 0.07,
            power=2.6,
        ),
    )
    # A dim, cooler ember in the upper-right corner adds chromatic depth.
    image = Image.alpha_composite(
        image,
        radial_glow(
            (width, height),
            (width * 1.02, height * 0.04),
            (width * 0.55, height * 0.34),
            (124, 52, 44),
            0.20,
            power=2.0,
        ),
    )
    # Soft key light from the top-left, as if a window were just out of frame.
    image = Image.alpha_composite(
        image,
        radial_glow(
            (width, height),
            (-width * 0.08, -height * 0.04),
            (width * 0.62, height * 0.40),
            (255, 216, 170),
            0.030,
            power=1.8,
        ),
    )

    grid = dot_grid(
        (width, height), max(26, width // 22), (255, 226, 190), 11
    )
    image = Image.alpha_composite(image, grid)
    image = Image.alpha_composite(image, vignette((width, height)))

    # Deterministic grain. It also hides gradient banding on 8-bit displays.
    arr = np.asarray(image.convert("RGB"), dtype=np.float32)
    rng = np.random.default_rng(width * 7919 + height)
    grain = rng.normal(0.0, 2.4, (height, width, 1)).astype(np.float32)
    arr = np.clip(arr + grain, 0, 255).astype(np.uint8)
    return Image.fromarray(arr, "RGB").convert("RGBA")


def draw_header(
    draw: ImageDraw.ImageDraw,
    headline: str,
    body: str,
    *,
    width: int,
    top: int = 120,
    headline_size: int = 84,
    body_size: int = 29,
    body_width: int = 820,
) -> int:
    """Centered two-line headline with the second line in brand orange."""
    headline_font = font(EXTRA_BOLD, headline_size)
    y = top
    for index, line in enumerate(headline.split("\n")):
        draw.text(
            (width / 2, y),
            line,
            font=headline_font,
            fill=ORANGE if index == 1 else TEXT,
            anchor="ma",
        )
        y += headline_size + 14

    body_font = font(REGULAR, body_size)
    y += 20
    for line in wrap(draw, body, body_font, body_width):
        draw.text(
            (width / 2, y),
            line,
            font=body_font,
            fill=MUTED,
            anchor="ma",
        )
        y += body_size + 13
    return y


def wrap(draw: ImageDraw.ImageDraw, text: str, fnt: ImageFont.FreeTypeFont, width: int) -> list[str]:
    lines: list[str] = []
    for paragraph in text.split("\n"):
        words = paragraph.split(" ")
        current = ""
        for word in words:
            candidate = f"{current} {word}".strip()
            if draw.textlength(candidate, font=fnt) <= width:
                current = candidate
            else:
                if current:
                    lines.append(current)
                current = word
        lines.append(current)
    return lines


def draw_headline(
    draw: ImageDraw.ImageDraw,
    xy: tuple[int, int],
    text: str,
    fnt: ImageFont.FreeTypeFont,
    width: int,
    line_gap: int,
    color: tuple[int, int, int] = TEXT,
    accent: tuple[int, int, int] | None = None,
    accent_line: int | None = None,
) -> int:
    x, y = xy
    line_height = fnt.size + line_gap
    for index, line in enumerate(text.split("\n")):
        draw.text(
            (x, y),
            line,
            font=fnt,
            fill=accent if accent and index == accent_line else color,
        )
        y += line_height
    return y


def device_frame(
    canvas: Image.Image,
    capture: Image.Image,
    box: tuple[int, int, int, int],
    *,
    radius: int,
    screen_radius: int,
    bezel: int,
    top_align: bool = True,
) -> None:
    """Draw a glass phone/tablet frame and the capture inside it."""
    x, y, w, h = box

    # A warm bloom on the backdrop, as if the handset were catching the light.
    halo = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(halo).rounded_rectangle(
        (x - 12, y - 10, x + w + 12, y + h + 16),
        radius=radius + 18,
        fill=(255, 148, 56, 58),
    )
    halo = halo.filter(ImageFilter.GaussianBlur(42))
    canvas.alpha_composite(halo)

    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        (x + 14, y + 30, x + w + 20, y + h + 34),
        radius=radius + 18,
        fill=(0, 0, 0, 170),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(34))
    canvas.alpha_composite(shadow)

    frame = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    fd = ImageDraw.Draw(frame)
    fd.rounded_rectangle((0, 0, w - 1, h - 1), radius=radius, fill=(23, 21, 22, 255))
    fd.rounded_rectangle(
        (1, 1, w - 2, h - 2), radius=radius - 1, outline=(76, 68, 61, 255), width=2
    )
    fd.rounded_rectangle(
        (bezel - 2, bezel - 2, w - bezel + 1, h - bezel + 1),
        radius=screen_radius + 2,
        outline=(0, 0, 0, 230),
        width=2,
    )
    # Side buttons and a top highlight make the frame read as an object.
    fd.rounded_rectangle((-3, int(h * 0.20), 3, int(h * 0.28)), radius=3, fill=(48, 48, 54, 255))
    fd.rounded_rectangle((-3, int(h * 0.31), 3, int(h * 0.37)), radius=3, fill=(48, 48, 54, 255))
    fd.rounded_rectangle((w - 4, int(h * 0.24), w + 2, int(h * 0.34)), radius=3, fill=(48, 48, 54, 255))

    inner_w, inner_h = w - bezel * 2, h - bezel * 2
    # The captures have different aspect ratios. Always fit the full width so
    # no ledger column or amount is cropped horizontally; a slightly taller
    # capture loses its bottom edge, a shorter one is padded with the app's
    # own near-black base.
    capture_rgb = capture.convert("RGB")
    scaled_h = max(1, round(capture_rgb.height * inner_w / capture_rgb.width))
    fitted = capture_rgb.resize((inner_w, scaled_h), Image.Resampling.LANCZOS)
    if scaled_h >= inner_h:
        fitted = fitted.crop((0, 0, inner_w, inner_h))
    else:
        base = (10, 10, 12)
        pad = Image.new("RGB", (inner_w, inner_h), base)
        pad.paste(fitted, (0, 0))
        fitted = pad
    mask = Image.new("L", (inner_w, inner_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, inner_w - 1, inner_h - 1), radius=screen_radius, fill=255
    )
    screen = Image.new("RGBA", (inner_w, inner_h), (0, 0, 0, 0))
    screen.paste(fitted, (0, 0), mask)

    # A restrained glass sheen across the top-left corner.
    sheen = Image.new("RGBA", (inner_w, inner_h), (0, 0, 0, 0))
    shd = ImageDraw.Draw(sheen)
    shd.polygon(
        [(0, 0), (int(inner_w * 0.55), 0), (0, int(inner_h * 0.42))],
        fill=(255, 255, 255, 3),
    )
    screen = Image.alpha_composite(screen, sheen)

    frame.alpha_composite(screen, (bezel, bezel))

    # Warm rim light along the top-left edge; the rest of the bezel falls away
    # into the backdrop so the device reads as an object, not a pasted rectangle.
    rim = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(rim).rounded_rectangle(
        (1, 1, w - 2, h - 2), radius=radius - 1, outline=(255, 208, 160, 255), width=2
    )
    gy, gx = np.mgrid[0:h, 0:w]
    rim_falloff = np.clip(1.0 - (0.62 * gx / w + 0.92 * gy / h), 0.0, 1.0) ** 1.4
    rim_alpha = Image.fromarray((rim_falloff * 120).astype(np.uint8), "L")
    rim.putalpha(ImageChops.multiply(rim.getchannel("A"), rim_alpha))
    frame.alpha_composite(rim)

    canvas.alpha_composite(frame, (x, y))




def render_svg(path: Path, width: int) -> Image.Image:
    import cairosvg
    import io

    png = cairosvg.svg2png(url=str(path), output_width=width)
    return Image.open(io.BytesIO(png)).convert("RGBA")


def icon_art(width: int) -> Image.Image:
    """The app tile: the brand's orange rounded square with the dark H."""
    return render_svg(LOGO / "hodler-mark.svg", width)


def open_capture(asset: str, crop_top: int = 0) -> Image.Image:
    image = Image.open(SHOTS / asset)
    if crop_top:
        image = image.crop((0, crop_top, image.width, image.height))
    return image


def render_phone(slide: Slide) -> Image.Image:
    w, h = 1080, 1920
    canvas = background(w, h)
    draw = ImageDraw.Draw(canvas)
    draw_header(draw, slide.headline, slide.body, width=w)

    capture = open_capture(slide.asset, slide.crop_top)
    aspect = capture.width / capture.height
    frame_w = 600
    frame_h = min(1340, round(frame_w / aspect))
    frame_x = (w - frame_w) // 2
    frame_y = 500 + (1340 - frame_h) // 2
    device_frame(
        canvas,
        capture,
        (frame_x, frame_y, frame_w, frame_h),
        radius=58,
        screen_radius=46,
        bezel=14,
    )
    return canvas.convert("RGB")


def render_dual() -> Image.Image:
    assets, headline, body, _, crop_top = DUAL_SLIDE
    w, h = 1080, 1920
    canvas = background(w, h)
    draw = ImageDraw.Draw(canvas)
    draw_header(draw, headline, body, width=w)

    frame_w = 500
    gap = 30
    start_x = (w - (frame_w * 2 + gap)) // 2
    for index, asset in enumerate(assets):
        capture = open_capture(asset, crop_top)
        aspect = capture.width / capture.height
        frame_h = min(1260, round(frame_w / aspect))
        device_frame(
            canvas,
            capture,
            (start_x + index * (frame_w + gap), 560, frame_w, frame_h),
            radius=50,
            screen_radius=38,
            bezel=12,
        )
    return canvas.convert("RGB")


def browser_frame(
    canvas: Image.Image,
    capture: Image.Image,
    box: tuple[int, int, int, int],
) -> None:
    x, y, w, h = box
    outer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    od = ImageDraw.Draw(outer)
    od.rounded_rectangle((0, 0, w - 1, h - 1), radius=26, fill=(20, 20, 24, 255))
    od.rounded_rectangle(
        (1, 1, w - 2, h - 2), radius=25, outline=(64, 64, 70, 255), width=2
    )
    chrome_h = 56
    od.rounded_rectangle((2, 2, w - 3, chrome_h), radius=24, fill=(30, 30, 35, 255))
    od.rectangle((2, chrome_h - 20, w - 3, chrome_h), fill=(30, 30, 35, 255))
    for i, color in enumerate([(255, 95, 86), (255, 189, 46), (39, 201, 63)]):
        od.ellipse((20 + i * 26, 20, 34 + i * 26, 34), fill=(*color, 255))
    od.rounded_rectangle(
        (118, 14, w - 24, chrome_h - 12), radius=9, fill=(16, 16, 20, 255)
    )
    od.text(
        (136, 20),
        "localhost:5469",
        font=font(MONO, 18),
        fill=(130, 130, 140),
    )

    inner_w, inner_h = w - 8, h - chrome_h - 8
    fitted = ImageOps.fit(
        capture.convert("RGB"),
        (inner_w, inner_h),
        method=Image.Resampling.LANCZOS,
        centering=(0.5, 0.0),
    )
    mask = Image.new("L", (inner_w, inner_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, inner_w - 1, inner_h - 1), radius=18, fill=255
    )
    screen = Image.new("RGBA", (inner_w, inner_h), (0, 0, 0, 0))
    screen.paste(fitted, (0, 0), mask)
    outer.alpha_composite(screen, (4, chrome_h + 2))

    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (x + 12, y + 26, x + w + 16, y + h + 30), radius=38, fill=(0, 0, 0, 170)
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(36))
    canvas.alpha_composite(shadow)
    canvas.alpha_composite(outer, (x, y))


TABLET_SLIDES = [
    (
        "Hodler_Dashboard_iPad.png",
        "Your whole stack.\nOn the big screen.",
        "The same server-calculated portfolio on a tablet, with every figure in one view.",
        "01-portfolio.png",
        "tablet",
    ),
    (
        "Hodler_Dashboard_Desktop.png",
        "One portfolio.\nEvery screen.",
        "The same ledger in the browser, with the same numbers from the same server.",
        "02-every-screen.png",
        "browser",
    ),
]


def render_tablet(slide: tuple) -> Image.Image:
    asset, headline, body, _, mode = slide
    w, h = 1600, 2560
    canvas = background(w, h)
    draw = ImageDraw.Draw(canvas)
    draw_header(
        draw,
        headline,
        body,
        width=w,
        top=170,
        headline_size=112,
        body_size=38,
        body_width=1200,
    )

    capture = Image.open(SHOTS / asset)
    if mode == "tablet":
        aspect = capture.width / capture.height
        frame_w = 1120
        frame_h = round(frame_w / aspect)
        device_frame(
            canvas,
            capture,
            ((w - frame_w) // 2, 700, frame_w, frame_h),
            radius=70,
            screen_radius=54,
            bezel=24,
        )
    else:
        browser_frame(canvas, capture, (100, 780, 1400, 800))
        # The phone keeps the browser composition from ending in dead space and
        # makes the "same server, every screen" claim literal.
        phone = Image.open(SHOTS / "Hodler_Dashboard_Mobile.png")
        device_frame(
            canvas,
            phone,
            (1080, 1130, 420, 910),
            radius=46,
            screen_radius=34,
            bezel=11,
        )

    return canvas.convert("RGB")




def render_feature_graphic() -> Image.Image:
    w, h = 1024, 500
    hero = Image.open(OUT / "generated" / "hero-16x9.png").convert("RGB")
    hero = ImageOps.fit(hero, (w, h), method=Image.Resampling.LANCZOS, centering=(0.68, 0.5))

    canvas = hero.convert("RGBA")
    # Left scrim for the wordmark and headline.
    scrim = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scrim)
    for x in range(w):
        t = max(0.0, 1.0 - x / (w * 0.72))
        sd.line([(x, 0), (x, h)], fill=(5, 5, 7, int(232 * (t**1.15))))
    canvas = Image.alpha_composite(canvas, scrim)

    # Bottom vignette keeps the chips legible over the coin's reflection.
    bottom = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bottom)
    for y in range(h - 150, h):
        a = int(110 * ((y - (h - 150)) / 150) ** 1.3)
        bd.line([(0, y), (w, y)], fill=(5, 5, 7, a))
    canvas = Image.alpha_composite(canvas, bottom)

    draw = ImageDraw.Draw(canvas)
    lockup = render_svg(LOGO / "hodler-lockup.svg", 196)
    canvas.alpha_composite(lockup, (56, 44))

    draw.text((58, 140), "Your Bitcoin.", font=font(EXTRA_BOLD, 58), fill=TEXT)
    draw.text((58, 200), "In perspective.", font=font(EXTRA_BOLD, 58), fill=ORANGE)
    draw.text(
        (60, 282),
        "Self-hosted Bitcoin tracker",
        font=font(MEDIUM, 24),
        fill=(205, 205, 212),
    )

    chips = ["Watch-only", "No telemetry", "Open source"]
    x = 58
    chip_font = font(SEMIBOLD, 16)
    chips_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cd = ImageDraw.Draw(chips_layer)
    for chip in chips:
        tw = int(cd.textlength(chip, font=chip_font))
        cd.rounded_rectangle(
            (x, 342, x + tw + 24, 380),
            radius=19,
            fill=(8, 8, 10, 190),
            outline=(255, 255, 255, 46),
            width=1,
        )
        cd.text((x + 12, 349), chip, font=chip_font, fill=(226, 226, 232))
        x += tw + 32
    canvas = Image.alpha_composite(canvas, chips_layer)
    return canvas.convert("RGB")


def render_icon() -> Image.Image:
    # Store listings expect a square 512 px icon with no transparency. The mark
    # is drawn full-bleed orange; the store applies its own corner mask.
    icon = icon_art(1024).resize((512, 512), Image.Resampling.LANCZOS)
    flat = Image.new("RGB", (512, 512), (252, 158, 48))
    flat.paste(icon, (0, 0), icon)
    return flat


def main() -> None:
    (OUT / "phone").mkdir(parents=True, exist_ok=True)
    (OUT / "tablet").mkdir(parents=True, exist_ok=True)

    phone_outputs: list[Path] = []
    for slide in PHONE_SLIDES:
        image = render_phone(slide)
        path = OUT / "phone" / slide.output
        image.save(path, "PNG", optimize=True)
        phone_outputs.append(path)
        print(f"wrote {path.relative_to(ROOT)}")

    dual = render_dual()
    dual_path = OUT / "phone" / DUAL_SLIDE[3]
    dual.save(dual_path, "PNG", optimize=True)
    phone_outputs.append(dual_path)
    print(f"wrote {dual_path.relative_to(ROOT)}")

    tablet_outputs: list[Path] = []
    for slide in TABLET_SLIDES:
        image = render_tablet(slide)
        path = OUT / "tablet" / slide[3]
        image.save(path, "PNG", optimize=True)
        tablet_outputs.append(path)
        print(f"wrote {path.relative_to(ROOT)}")

    feature = render_feature_graphic()
    feature_path = OUT / "feature-graphic.png"
    feature.save(feature_path, "PNG", optimize=True)
    print(f"wrote {feature_path.relative_to(ROOT)}")

    icon = render_icon()
    icon_path = OUT / "icon-512.png"
    icon.save(icon_path, "PNG", optimize=True)
    print(f"wrote {icon_path.relative_to(ROOT)}")

    # Keep fastlane in sync so a `fastlane supply` run picks the new artwork up.
    phone_dir = FASTLANE / "phoneScreenshots"
    tablet_dir = FASTLANE / "tenInchScreenshots"
    phone_dir.mkdir(parents=True, exist_ok=True)
    tablet_dir.mkdir(parents=True, exist_ok=True)
    for old in phone_dir.glob("*.png"):
        old.unlink()
    for old in tablet_dir.glob("*.png"):
        old.unlink()
    for index, path in enumerate(phone_outputs, start=1):
        (phone_dir / f"{index}.png").write_bytes(path.read_bytes())
    for index, path in enumerate(tablet_outputs, start=1):
        (tablet_dir / f"{index}.png").write_bytes(path.read_bytes())
    (FASTLANE / "featureGraphic.png").write_bytes(feature_path.read_bytes())
    (FASTLANE / "icon.png").write_bytes(icon_path.read_bytes())
    print(f"synced {FASTLANE.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
