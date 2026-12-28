#!/usr/bin/env python3
"""OLD ICON, kept for reference. The current one (Fig on a plate) comes from
test/screenshots/brand_art_test.dart; running this overwrites it.

Render the Forkcast app icon from SVG source and build the review sheet.

    python3 -m venv .venv && .venv/bin/pip install cairosvg pillow
    DYLD_FALLBACK_LIBRARY_PATH=/opt/homebrew/lib .venv/bin/python tool/render_icons.py

Outputs
  assets/icon/png/icon.png, icon_dark.png, icon_tinted.png   (1024 × 1024)
  ios/Runner/Assets.xcassets/LaunchGlyph.imageset/*.png        (120 pt @1x/2x/3x)
  docs/icon/review.png                                          (sizes × wallpapers)
  docs/icon/explorations/*.png                                  (rejected concepts)
  ios/Runner/Assets.xcassets/AppIcon.appiconset/              (single-size 1024: any, dark, tinted)
"""
import io
import json
import pathlib
import sys

import cairosvg
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
ICON = ROOT / "assets" / "icon"
OUT = ICON / "png"
DOCS = ROOT / "docs" / "icon"


def render(svg: pathlib.Path, size: int) -> Image.Image:
    png = cairosvg.svg2png(url=str(svg), output_width=size, output_height=size)
    return Image.open(io.BytesIO(png)).convert("RGBA")


def squircle_mask(size: int) -> Image.Image:
    """Approximate iOS icon mask (continuous-corner superellipse, n≈5)."""
    scale = 4
    s = size * scale
    m = Image.new("L", (s, s), 0)
    px = m.load()
    n = 5.0
    r = s / 2
    for y in range(s):
        dy = abs((y + 0.5 - r) / r)
        if dy >= 1:
            continue
        dx = (1 - dy ** n) ** (1 / n)
        x0 = int(r - dx * r)
        x1 = int(r + dx * r)
        for x in range(max(0, x0), min(s, x1)):
            px[x, y] = 255
    return m.resize((size, size), Image.LANCZOS)


def masked(img: Image.Image, size: int) -> Image.Image:
    i = img.resize((size, size), Image.LANCZOS)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(i, (0, 0), squircle_mask(size))
    return out


def font(px: int):
    for p in ["/System/Library/Fonts/SFNS.ttf", "/System/Library/Fonts/Helvetica.ttc"]:
        try:
            return ImageFont.truetype(p, px)
        except OSError:
            pass
    return ImageFont.load_default()


def neighbours():
    # Generic coloured squares standing in for other apps.
    return [(52, 120, 246), (52, 199, 89), (255, 204, 0), (175, 82, 222), (90, 200, 250), (255, 59, 48), (142, 142, 147)]


def home_row(canvas, x, y, icon_img, size, wallpaper_dark, tinted=False):
    d = ImageDraw.Draw(canvas)
    cols = neighbours()
    for i in range(4):
        cx = x + i * (size + size // 3)
        if i == 1:
            canvas.alpha_composite(masked(icon_img, size), (cx, y))
            label = "Forkcast"
        else:
            sq = Image.new("RGBA", (size, size), cols[(i * 2) % len(cols)] + (255,))
            if tinted:
                g = sq.convert("L")
                sq = Image.merge("RGBA", (g, g, g, Image.new("L", (size, size), 255)))
            canvas.alpha_composite(masked(sq, size), (cx, y))
            label = "App"
        f = font(max(10, size // 5))
        tw = d.textlength(label, font=f)
        d.text((cx + (size - tw) / 2, y + size + 6), label, font=f, fill=(255, 255, 255) if wallpaper_dark else (20, 20, 20))


def dark_appearance(glyph: Image.Image) -> Image.Image:
    # iOS draws dark icons on a near-black gradient.
    bg = Image.new("RGBA", glyph.size, (28, 26, 25, 255))
    bg.alpha_composite(glyph)
    return bg


def tinted_appearance(glyph: Image.Image, tint=(255, 168, 120)) -> Image.Image:
    g = glyph.split()[3]
    lum = glyph.convert("L")
    bg = Image.new("RGBA", glyph.size, (18, 18, 18, 255))
    colored = Image.new("RGBA", glyph.size, tint + (255,))
    a = Image.composite(lum, Image.new("L", glyph.size, 0), g)
    bg.paste(colored, (0, 0), a)
    return bg


def review(light: Image.Image, dark: Image.Image, tinted: Image.Image, path: pathlib.Path, title: str):
    W, H = 1800, 1500
    sheet = Image.new("RGBA", (W, H), (245, 243, 240, 255))
    d = ImageDraw.Draw(sheet)
    d.text((40, 30), title, font=font(40), fill=(20, 20, 20))
    # Sizes row on light and dark strips.
    sizes = [1024, 180, 120, 87, 60, 40, 29]
    y = 110
    big = 360
    sheet.alpha_composite(masked(light, big), (40, y))
    d.text((40, y + big + 8), "1024 (shown at 360)", font=font(20), fill=(90, 90, 90))
    x = 440
    for s in sizes[1:]:
        sheet.alpha_composite(masked(light, s), (x, y + big - s))
        d.text((x, y + big + 8), f"{s}", font=font(20), fill=(90, 90, 90))
        x += s + 40
    # Dark strip of the same sizes.
    strip = Image.new("RGBA", (W - 80, 260), (12, 12, 14, 255))
    sx = 30
    for s in sizes[1:]:
        strip.alpha_composite(masked(light, s), (sx, 200 - s))
        sx += s + 40
    # Dark + tinted appearances.
    strip.alpha_composite(masked(dark_appearance(dark), 180), (sx + 40, 20))
    strip.alpha_composite(masked(tinted_appearance(tinted), 180), (sx + 260, 20))
    ImageDraw.Draw(strip).text((sx + 40, 205), "dark", font=font(20), fill=(200, 200, 200))
    ImageDraw.Draw(strip).text((sx + 260, 205), "tinted", font=font(20), fill=(200, 200, 200))
    sheet.alpha_composite(strip, (40, 540))
    # Home screens: light wallpaper, dark wallpaper, tinted.
    def wallpaper(colors):
        wp = Image.new("RGBA", (540, 560), colors[0] + (255,))
        g = ImageDraw.Draw(wp)
        for i in range(560):
            t = i / 560
            c = tuple(int(colors[0][k] * (1 - t) + colors[1][k] * t) for k in range(3))
            g.line([(0, i), (540, i)], fill=c + (255,))
        return wp
    wl = wallpaper([(214, 228, 240), (246, 214, 200)])
    home_row(wl, 30, 60, light, 120, False)
    home_row(wl, 30, 260, light, 60, False)
    wd = wallpaper([(20, 24, 40), (60, 30, 50)])
    home_row(wd, 30, 60, dark_appearance(dark), 120, True)
    home_row(wd, 30, 260, light, 60, True)
    wt = wallpaper([(30, 30, 30), (10, 10, 10)])
    home_row(wt, 30, 60, tinted_appearance(tinted), 120, True, tinted=True)
    home_row(wt, 30, 260, tinted_appearance(tinted), 60, True, tinted=True)
    for i, wp in enumerate([wl, wd, wt]):
        sheet.alpha_composite(wp, (40 + i * 580, 860))
    for i, label in enumerate(["Light wallpaper", "Dark appearance", "Tinted appearance"]):
        d.text((40 + i * 580, 1430), label, font=font(22), fill=(60, 60, 60))
    sheet.convert("RGB").save(path)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    light = render(ICON / "icon.svg", 1024)
    dark = render(ICON / "icon_dark.svg", 1024)
    tinted = render(ICON / "icon_tinted.svg", 1024)
    light.convert("RGB").save(OUT / "icon.png")  # App Store icon: no alpha.
    dark.save(OUT / "icon_dark.png")
    tinted.save(OUT / "icon_tinted.png")

    # iOS app icon: single 1024 image per appearance; Xcode derives every size.
    appicon = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    appicon.mkdir(parents=True, exist_ok=True)
    for old in appicon.glob("*.png"):
        old.unlink()
    light.convert("RGB").save(appicon / "AppIcon.png")
    dark.save(appicon / "AppIcon-Dark.png")
    tinted.save(appicon / "AppIcon-Tinted.png")
    entry = {"idiom": "universal", "platform": "ios", "size": "1024x1024"}
    (appicon / "Contents.json").write_text(json.dumps({"images": [
        {**entry, "filename": "AppIcon.png"},
        {**entry, "filename": "AppIcon-Dark.png", "appearances": [{"appearance": "luminosity", "value": "dark"}]},
        {**entry, "filename": "AppIcon-Tinted.png", "appearances": [{"appearance": "luminosity", "value": "tinted"}]},
    ], "info": {"version": 1, "author": "xcode"}}, indent=2))

    # Launch glyph image set (120 pt).
    lg = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchGlyph.imageset"
    lg.mkdir(parents=True, exist_ok=True)
    images = []
    for scale in (1, 2, 3):
        name = f"LaunchGlyph@{scale}x.png" if scale > 1 else "LaunchGlyph.png"
        render(ICON / "launch_glyph.svg", 120 * scale).save(lg / name)
        images.append({"idiom": "universal", "filename": name, "scale": f"{scale}x"})
    (lg / "Contents.json").write_text(json.dumps({"images": images, "info": {"version": 1, "author": "xcode"}}, indent=2))

    DOCS.mkdir(parents=True, exist_ok=True)
    review(light, dark, tinted, DOCS / "review.png", "Forkcast icon — fork / rising trend")
    for svg in sorted((DOCS / "explorations").glob("*.svg")):
        img = render(svg, 1024)
        img.convert("RGB").save(svg.with_suffix(".png"))
        review(img, dark, tinted, svg.with_name(svg.stem + "_review.png"), f"Exploration — {svg.stem}")
    print("ok")


if __name__ == "__main__":
    sys.exit(main())
