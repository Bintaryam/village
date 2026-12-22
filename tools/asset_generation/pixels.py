"""Pixel drawing primitives and deterministic material marks."""
from pathlib import Path
from random import Random

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SEED = 410271

BARE = ("#cdad7e", "#cfad7d", "#d2b384", "#d7b88a", "#c2a272")
YARD = ("#d9b98a", "#ddbe90", "#dcb988", "#e3c79b", "#ccaa7b")
FLOOR = ("#c1a17e", "#c7a883", "#c2a27e", "#cfb08a", "#b39272")
STONE = {
    "ivory": ("#e9cd9d", "#e0be8d", "#d1ad80", "#bd966f", "#87644f"),
    "sand": ("#ddb989", "#d0a977", "#c69f72", "#b68a64", "#89634c"),
    "chalk": ("#f1d8ae", "#e5c9a0", "#d6b98e", "#c3a082", "#93705b"),
    "rose": ("#dfba94", "#d4ab82", "#c99e79", "#b5876b", "#8f6550"),
}
SHADOW = "#b48f68"


def canvas(width, height, fill=None):
    return Image.new("RGBA", (width, height), fill or (0, 0, 0, 0))


def box(draw, rect, fill):
    x, y, w, h = rect
    if w > 0 and h > 0:
        draw.rectangle((x, y, x + w - 1, y + h - 1), fill=fill)


def line(draw, points, fill, width=1):
    draw.line(points, fill=fill, width=width)


def polygon(draw, points, fill):
    draw.polygon(points, fill=fill)


def texture(image, rect, palette, seed, density=19):
    """Lay down small, low-contrast clusters on an opaque material plane."""
    x, y, w, h = rect
    draw = ImageDraw.Draw(image)
    rng = Random(seed)
    box(draw, rect, palette[0])
    for _ in range(w * h // density):
        px = x + rng.randrange(w)
        py = y + rng.randrange(h)
        size = min(w + x - px, rng.choice((1, 1, 2, 2, 3, 5)))
        draw.line((px, py, px + size - 1, py), fill=rng.choice(palette[1:]))
        if size > 3 and py < y + h - 1:
            draw.point((px + 1, py + 1), fill=palette[1])


def worn_plaster(image, rect, tone, seed):
    """Paint the face and the irregular stone revealed near its footing."""
    top, base, mid, dark, edge = STONE[tone]
    x, y, w, h = rect
    draw = ImageDraw.Draw(image)
    box(draw, rect, base)
    rng = Random(seed)
    for py in range(y + h - 4, y + h, 2):
        box(draw, (x, max(y, py), w, 2), mid if py < y + h - 2 else dark)
    for _ in range(max(2, w * h // 34)):
        px = rng.randrange(x, x + w)
        py = rng.randrange(y, y + h)
        n = min(rng.choice((1, 2, 2, 3, 4)), x + w - px)
        colour = rng.choice((base, mid, top, dark)) if py > y + h - 6 else rng.choice((base, mid, top))
        box(draw, (px, py, n, 1), colour)
        if py > y + h - 5 and n > 2 and px + 1 < x + w and py > y:
            draw.point((px + 1, py - 1), fill=colour)


def export(image, folder, name):
    relative = Path("assets") / folder / (name + ".png")
    (ROOT / relative).parent.mkdir(parents=True, exist_ok=True)
    image.save(ROOT / relative, optimize=True)
    return "res://" + relative.as_posix()


def contact_shadow(draw, x, y, width, height, shade=SHADOW):
    left = x - width // 2
    draw.ellipse((left, y - height // 2, left + width - 1, y + (height - 1) // 2), fill=shade)
