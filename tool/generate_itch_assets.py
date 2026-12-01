"""Generates itch.io page images for Bloxie.

Run: python tool/generate_itch_assets.py

Outputs (store/itch/):
  banner_960x240.png       page banner (itch shows it at max 960 wide)
  background_1920x1080.png page background (dark, faint scattered blocks)
  embed_bg_640x360.png     shown behind the "Run game" button
  youtube_thumbnail_1280x720.png  trailer thumbnail (needs 02_gameplay.png)
  cover_1280x720.png       devlog/post cover image (16:9)
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

from generate_branding import BG_BOTTOM, BG_TOP, BLOCK_COLORS, draw_blocks

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "store" / "itch"
FONT = ROOT / "assets" / "fonts" / "Fredoka.ttf"
PURPLE = (178, 102, 255)
WORD_COLORS = BLOCK_COLORS + [PURPLE]
SEED = 7


def gradient(w, h, top=BG_TOP, bottom=BG_BOTTOM):
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(h - 1, 1)
        d.line((0, y, w, y), fill=tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return img.convert("RGBA")


def scatter_blocks(img, count, size_range, alpha, rng, keep_out=None):
    """Faint rotated rounded tiles, blurred slightly, avoiding keep_out box."""
    w, h = img.size
    layer = Image.new("RGBA", img.size)
    for _ in range(count):
        s = rng.randint(*size_range)
        x, y = rng.randint(-s, w), rng.randint(-s, h)
        if keep_out and keep_out[0] - s < x < keep_out[2] and keep_out[1] - s < y < keep_out[3]:
            continue
        tile = Image.new("RGBA", (s * 2, s * 2))
        color = rng.choice(WORD_COLORS) + (alpha,)
        ImageDraw.Draw(tile).rounded_rectangle(
            (s // 2, s // 2, s // 2 + s, s // 2 + s), radius=s // 5, fill=color)
        tile = tile.rotate(rng.uniform(-30, 30), resample=Image.BICUBIC)
        layer.alpha_composite(tile, (x - s // 2, y - s // 2))
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(1.2)))


def font(size):
    f = ImageFont.truetype(str(FONT), size)
    try:
        f.set_variation_by_axes([700])
    except (OSError, AttributeError):
        pass
    return f


def wordmark(height):
    """'BLOXIE' with a horizontal pink->purple gradient fill and soft glow."""
    f = font(height)
    bbox = f.getbbox("BLOXIE")
    w, h = bbox[2] - bbox[0], bbox[3] - bbox[1]
    pad = height // 4
    mask = Image.new("L", (w + pad * 2, h + pad * 2))
    ImageDraw.Draw(mask).text((pad - bbox[0], pad - bbox[1]), "BLOXIE", font=f, fill=255)
    fill = Image.new("RGBA", mask.size)
    fd = ImageDraw.Draw(fill)
    stops = WORD_COLORS
    for x in range(mask.width):
        t = x / (mask.width - 1) * (len(stops) - 1)
        i = min(int(t), len(stops) - 2)
        c = tuple(round(a + (b - a) * (t - i)) for a, b in zip(stops[i], stops[i + 1]))
        fd.line((x, 0, x, mask.height), fill=c + (255,))
    out = Image.new("RGBA", mask.size)
    glow = Image.new("RGBA", mask.size, (124, 92, 255, 0))
    glow.putalpha(mask.filter(ImageFilter.GaussianBlur(height // 8)).point(lambda v: v * 0.6))
    out.alpha_composite(glow)
    out.paste(fill, (0, 0), mask)
    return out


def make_banner():
    w, h = 960, 240
    img = gradient(w, h)
    scatter_blocks(img, 40, (18, 46), 70, random.Random(SEED), keep_out=(150, 20, 810, 220))
    mark = wordmark(120)
    logo_unit, gap = 44, 8
    group_w = logo_unit * 2 + gap + 28 + mark.width
    x0 = (w - group_w) // 2
    draw_blocks(ImageDraw.Draw(img), x0 + logo_unit + gap / 2, h / 2,
                logo_unit, gap, BLOCK_COLORS, 10)
    img.alpha_composite(mark, (x0 + logo_unit * 2 + gap + 28 - mark.height // 8,
                               (h - mark.height) // 2))
    img.convert("RGB").save(OUT / "banner_960x240.png", optimize=True)


def make_background():
    w, h = 1920, 1080
    img = gradient(w, h)
    # Centre column (~960px) holds the page body; keep blocks to the sides.
    scatter_blocks(img, 120, (30, 90), 45, random.Random(SEED + 1), keep_out=(470, -100, 1450, 1200))
    img.convert("RGB").save(OUT / "background_1920x1080.png", optimize=True)


def make_embed_bg():
    w, h = 640, 360
    img = gradient(w, h)
    scatter_blocks(img, 45, (20, 56), 80, random.Random(SEED + 2), keep_out=(150, 60, 490, 300))
    mark = wordmark(72)
    img.alpha_composite(mark, ((w - mark.width) // 2, 36))
    img.convert("RGB").save(OUT / "embed_bg_640x360.png", optimize=True)


def phone_frame(shot_path, height):
    """Gameplay screenshot in a rounded phone bezel with a soft drop shadow."""
    shot = Image.open(shot_path).convert("RGBA")
    shot = shot.resize((round(shot.width * height / shot.height), height), Image.LANCZOS)
    bezel, radius = 14, 36
    w, h = shot.width + bezel * 2, shot.height + bezel * 2
    frame = Image.new("RGBA", (w, h))
    ImageDraw.Draw(frame).rounded_rectangle((0, 0, w - 1, h - 1), radius=radius,
                                            fill=(20, 16, 44, 255), outline=(124, 92, 255), width=3)
    mask = Image.new("L", shot.size)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, shot.width - 1, shot.height - 1),
                                           radius=radius - bezel, fill=255)
    frame.paste(shot, (bezel, bezel), mask)
    pad = 40
    out = Image.new("RGBA", (w + pad * 2, h + pad * 2))
    shadow = Image.new("L", out.size)
    ImageDraw.Draw(shadow).rounded_rectangle((pad, pad + 12, pad + w, pad + h + 12), radius=radius, fill=160)
    out.putalpha(shadow.filter(ImageFilter.GaussianBlur(18)))
    out.alpha_composite(frame, (pad, pad))
    return out


def make_youtube_thumbnail():
    w, h = 1280, 720
    img = gradient(w, h)
    scatter_blocks(img, 40, (30, 80), 60, random.Random(SEED + 3), keep_out=(40, 120, 700, 620))
    phone = phone_frame(OUT / "02_gameplay.png", 640)
    img.alpha_composite(phone, (w - phone.width - 30, (h - phone.height) // 2))

    draw = ImageDraw.Draw(img)
    draw_blocks(draw, 120, 175, 56, 10, BLOCK_COLORS, 12)
    mark = wordmark(150)
    img.alpha_composite(mark, (40, 215))
    lines = [("8×8 BLOCK PUZZLE", font(58), (238, 234, 255)),
             ("Play free in your browser", font(40), (255, 184, 77))]
    y = 215 + mark.height + 6
    for text, f, color in lines:
        draw.text((72, y), text, font=f, fill=color)
        y += f.size + 22
    img.convert("RGB").save(OUT / "youtube_thumbnail_1280x720.png", optimize=True)


def make_cover_image():
    """itch.io post cover: 16:9, title + phone readable even at small sizes."""
    w, h = 1280, 720
    img = gradient(w, h)
    scatter_blocks(img, 45, (30, 90), 60, random.Random(SEED + 4), keep_out=(50, 100, 720, 620))
    phone = phone_frame(OUT / "02_gameplay.png", 580)
    img.alpha_composite(phone, (w - phone.width + 10, (h - phone.height) // 2))
    draw = ImageDraw.Draw(img)
    draw_blocks(draw, 130, 150, 62, 11, BLOCK_COLORS, 13)
    mark = wordmark(140)
    img.alpha_composite(mark, (50, 185))
    tag = "FREE 8x8 BLOCK PUZZLE — PLAY IN YOUR BROWSER"
    f = font(48)
    draw.text((54, 195 + mark.height + 4), tag, font=f, fill=(255, 184, 77))
    img.convert("RGB").save(OUT / "cover_1280x720.png", optimize=True)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    make_youtube_thumbnail()
    make_cover_image()
    make_banner()
    make_background()
    make_embed_bg()
    print(f"Wrote itch assets to {OUT}")


if __name__ == "__main__":
    main()
