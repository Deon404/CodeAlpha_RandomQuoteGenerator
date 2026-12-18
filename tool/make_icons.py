"""Makes every Android launcher icon from assets/icon/icon.png.

Run from the project folder (needs numpy and pillow): python tool/make_icons.py
"""

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

RES = Path("android/app/src/main/res")
INK = (0x0D, 0x0D, 0x12)
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def cut_out():
    """The symbol without its dark background, with soft edges kept."""
    a = np.asarray(Image.open("assets/icon/icon.png").convert("RGB")).astype(float)
    back = np.median(a[:60].reshape(-1, 3), axis=0)
    # Cream and pink are both full in red, so red alone shows the coverage.
    alpha = np.clip((a[..., 0] - back[0] - 8) / (250 - back[0] - 8), 0, 1)
    safe = np.maximum(alpha, 1e-3)[..., None]
    colour = np.clip((a - back * (1 - safe)) / safe, 0, 255)
    image = Image.fromarray(np.dstack([colour, alpha * 255]).astype("uint8"), "RGBA")
    ys, xs = np.nonzero(alpha > 0.5)
    # Centre on the middle of the box; the radius reaches the farthest point.
    cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    return image, cx, cy, np.hypot(xs - cx, ys - cy).max()


def place(symbol, size, diameter):
    """The symbol on a clear square, fitted in a centred circle."""
    image, cx, cy, radius = symbol
    half = radius * size / diameter
    box = tuple(round(v) for v in (cx - half, cy - half, cx + half, cy + half))
    return image.crop(box).resize((size, size), Image.Resampling.LANCZOS)


def one_colour(image):
    """White shape with the inner flame cut out, for themed icons."""
    a = np.asarray(image).astype(float)
    cream = np.clip((a[..., 1] - 31) / (242 - 31), 0, 1)
    out = np.full_like(a, 255)
    out[..., 3] = a[..., 3] * cream
    return Image.fromarray(out.astype("uint8"), "RGBA")


def legacy(symbol, size):
    """Rounded square for Android 7 and older."""
    big = 4 * size
    tile = Image.new("RGBA", (big, big))
    ImageDraw.Draw(tile).rounded_rectangle(
        (big * 0.04, big * 0.04, big * 0.96, big * 0.96), big * 0.2, INK + (255,)
    )
    tile.alpha_composite(place(symbol, big, big * 0.8))
    return tile.resize((size, size), Image.Resampling.LANCZOS)


symbol = cut_out()
for name, scale in DENSITIES.items():
    folder = RES / f"mipmap-{name}"
    # Launchers may cut everything outside the middle 66 of 108 dp.
    front = place(symbol, round(108 * scale), 66 * scale)
    front.save(folder / "ic_launcher_foreground.png", optimize=True)
    one_colour(front).save(folder / "ic_launcher_monochrome.png", optimize=True)
    legacy(symbol, round(48 * scale)).save(folder / "ic_launcher.png", optimize=True)
