"""Icons and store pictures. One dusk, painted at any shape: the village dark on top, lit underneath, and a rope going down.
One thing in it should not be there. Nothing else is given away.
Usage: store_art.py path/to/handjet.ttf"""
import math, random, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT = Path(__file__).resolve().parents[2]
ART, ICONS = ROOT / "store/art", ROOT / "store/icons"
SKY = ["#151a33", "#2e2547", "#6a3348", "#c25a45", "#f0a466"]
FONT = sys.argv[1]


def rgb(c): return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))
def mix(a, b, t): return tuple(round(x + (y - x) * max(0, min(1, t))) for x, y in zip(a, b))


def dusk(w, h, horizon, seed=4, village=1.0, left=.42, stars=True):
    im = Image.new("RGB", (w, h)); d = ImageDraw.Draw(im); r = random.Random(seed)
    for y in range(horizon):
        t = (y / horizon) ** 1.35 * 4; i = min(int(t), 3); d.line((0, y, w, y), mix(rgb(SKY[i]), rgb(SKY[i + 1]), t - i))
    if stars:
        for _ in range(w * horizon // 900):
            x, y = r.randrange(w), r.randrange(max(1, horizon // 2)); im.putpixel((x, y), mix(im.getpixel((x, y)), (255, 246, 226), r.uniform(.25, .8)))
    deep = h - horizon
    for y in range(horizon, h):
        t = (y - horizon) / deep; d.line((0, y, w, y), mix(mix(rgb("#8c4a48"), rgb("#241f38"), t * 2.4), rgb("#0b1524"), t * 1.5 - .4))
    bars = []
    k = village; x = int(w * left)
    r = random.Random(seed + 1); tower = int(w * (left + (1 - left) * .42)); end = w + 10
    while x < end:
        wide = int(r.randint(16, 30) * k); high = int(r.randint(11, 18) * k)
        bars.append((x, wide, 0, high, 0))
        bars += [(x + int(2 * k), max(1, int(2 * k)), high, max(1, int(2 * k)), 0), (x + wide - int(4 * k), max(1, int(2 * k)), high, max(1, int(2 * k)), 0)]
        for j in range(2): bars.append((x + int(5 * k) + j * (wide - int(13 * k)), max(1, int(3 * k)), int(5 * k), max(1, int(4 * k)), 1 if (len(bars) == 3) else 2))
        x += wide + r.randint(0, int(5 * k))
    tw = int(13 * k); bars += [(tower, tw, 0, int(42 * k), 0)] + [(tower + i * int(5 * k), int(3 * k), int(42 * k), int(3 * k), 0) for i in range(3)] + [(tower + int(5 * k), int(3 * k), int(29 * k), int(4 * k), 2)]
    for px in range(int(w * left) - int(6 * k), end, int(43 * k)):
        ph = int(r.randint(25, 32) * k); bars.append((px, max(1, round(k)), 0, ph, 0))
        for i in range(int(7 * k)):
            top = ph - int(i * i / (3.4 * k)); bars += [(px - i - 1, 2, top - 1, 2, 0), (px + i, 2, top - 1, 2, 0)]
        for i in range(int(4 * k)): bars += [(px - i - 1, 2, ph - int(i * 1.4), 2, 0), (px + i, 2, ph - int(i * 1.4), 2, 0)]
    glow = []
    for x, wide, base, high, lit in bars:
        if lit != 2: d.rectangle((x, horizon - base - high, x + wide - 1, horizon - base - 1), (255, 206, 120) if lit else rgb("#3b1c26"))
        for row in range(high):
            depth = base + row; y = horizon + 1 + depth
            if y >= h: break
            sx = x + round(math.sin(depth * .42) * (.6 + depth * .04))
            for px in range(max(0, sx), min(w, sx + wide)):
                im.putpixel((px, y), (255, 204, 118) if lit else mix(im.getpixel((px, y)), rgb("#4d242f"), .74))
            if lit: glow.append((sx + wide // 2, y))
    for _ in range(w * deep // 700):
        x, y = r.randrange(w), horizon + 2 + int(r.random() ** 1.7 * (deep - 3)); n = r.randint(4, 14)
        for px in range(x, min(w, x + n)): im.putpixel((px, y), mix(im.getpixel((px, y)), (255, 194, 153), .16 * (1 - (y - horizon) / deep) + .03))
    return im


def rope(im, x, top, k=1):
    """The post, three turns of rope, and the rest of it going down."""
    d = ImageDraw.Draw(im); w, h = im.size; deck = top + 34 * k
    d.rectangle((x - 60 * k, deck, x + 7 * k, deck + 4 * k), "#1a1120"); d.line((x - 60 * k, deck, x + 7 * k, deck), "#6a3a3e")
    for i in range(-60 * k, 7 * k, 14 * k): d.line((x + i, deck, x + i, deck + 4 * k), "#0f0a16")
    for px in (x - 52 * k, x - 22 * k): d.rectangle((px, deck + 4 * k, px + 3 * k, h), "#140d1a")
    d.rectangle((x, top, x + 7 * k, deck), "#1a1120"); d.line((x, top, x + 7 * k, top), "#8a4a46"); d.line((x, top, x, deck), "#5a3038")
    for i in range(3): d.rectangle((x - k, top + (8 + i * 3) * k, x + 8 * k, top + (8 + i * 3) * k + k - 1), "#c79a68")
    y = top + 14 * k; cx = x + 8 * k
    while y < h:
        out = min(1, (y - top - 14 * k) / (26 * k)); px = round(cx + math.sin(out * math.pi / 2) * 8 * k + math.sin(y * .05 / k) * k * .8)
        d.rectangle((px, y, px + k, y + k - 1), "#e3c591" if (y // k) % 3 else "#a87d4e"); y += k


def tall(im, x, horizon, k):
    """Somebody very tall is standing in the village. Only the eyes are lit, and the water does not show them."""
    g = Image.open(ROOT / "assets/dream/goat.png").convert("RGBA").crop((0, 0, 72, 190)); g = g.resize((round(72 * k), round(190 * k)), Image.NEAREST)
    shape = Image.new("RGBA", g.size, "#2b1420"); shape.putalpha(g.getchannel("A").point(lambda a: 255 if a > 90 else 0)); im.paste(shape, (x, horizon - g.height), shape)
    d = ImageDraw.Draw(im); e = max(1, round(k * 2))
    for ex in (27, 39): d.rectangle((x + round(ex * k), horizon - g.height + round(22 * k), x + round((ex + 5) * k), horizon - g.height + round(22 * k) + e - 1), "#ffd268")


def child(im, x, y, k):
    """And somebody small, on the dock, looking at it."""
    c = Image.open(ROOT / "assets/sprites/child.png").convert("RGBA").crop((0, 72, 16, 96)); c = c.resize((16 * k, 24 * k), Image.NEAREST); im.paste(c, (x, y - 24 * k), c)


def words(w, h, lines, k):
    """The title in its own face, one module to one pixel, then doubled."""
    layer = Image.new("RGBA", (w, h)); y = 0
    font = ImageFont.truetype(FONT, 17 * k, layout_engine=ImageFont.Layout.BASIC)
    small = ImageFont.truetype(FONT, 17 * max(1, k // 2), layout_engine=ImageFont.Layout.BASIC)
    d = ImageDraw.Draw(layer); d.fontmode = "1"
    for text, big in lines:
        f = font if big else small; box = d.textbbox((0, 0), text, font=f); x = (w - box[2] + box[0]) // 2 - box[0]
        if big: d.text((x + k // 2 + 1, y + k // 2 + 1 - box[1]), text, font=f, fill=(26, 16, 38, 255))
        d.text((x, y - box[1]), text, font=f, fill=(255, 233, 203, 255) if big else (240, 195, 154, 255)); y += box[3] - box[1] + 4 * max(1, k // 2)
    return layer.crop(layer.getbbox())


def picture(name, size, scale, horizon, k, left, post=None, title=None, at=None, giant=None):
    w, h = math.ceil(size[0] / scale), math.ceil(size[1] / scale); im = dusk(w, h, int(h * horizon), village=k, left=left)
    if giant: tall(im, int(w * giant[0]), int(h * horizon), giant[1])
    if post:
        rope(im, int(w * post[0]), int(h * post[1]), post[2])
        if giant: child(im, int(w * post[0]) - 34 * post[2], int(h * post[1]) + 34 * post[2], post[2])
    if title:
        t = words(w, h, title[0], title[1]); im.paste(t, (int(w * at[0] - t.width / 2), int(h * at[1])), t)
    out = im.resize((w * scale, h * scale), Image.NEAREST).crop((0, 0, *size)); out.save(ART / f"{name}.png", optimize=True); return out


def icon(size, n=32):
    """A lit house under the water, a dark one over it, and one rope between them."""
    o = (n - 32) // 2; im = dusk(n, n, o + 15, village=1, left=2, stars=False); full = im; im = full.crop((o, o, o + 32, o + 32)); d = ImageDraw.Draw(im)
    for x, wide, high in ((3, 9, 5), (12, 6, 10), (18, 10, 6)):
        d.rectangle((x, 15 - high, x + wide - 1, 14), "#2b141d"); d.rectangle((x, 16, x + wide - 1, 15 + high), "#5b2a33")
    for x in (12, 14, 16): d.point((x, 4), "#2b141d"); d.point((x, 26), "#5b2a33")
    for x, y in ((5, 18), (8, 18), (14, 22), (21, 19), (24, 19)): d.rectangle((x, y, x + 1, y + 1), "#ffce76")
    d.line((0, 15, n, 15), "#1a0f18")
    for y in range(8, 32): d.point((28 + (1 if y % 8 > 5 else 0), y), "#f1d7a4" if y % 3 else "#b98a58")
    d.rectangle((27, 6, 29, 8), "#1a1120")
    full.paste(im, (o, o)); d = ImageDraw.Draw(full)
    if o: d.line((0, o + 15, n, o + 15), "#1a0f18")
    for y in range(o + 32, n): d.point((o + 28 + (1 if y % 8 > 5 else 0), y), "#f1d7a4" if y % 3 else "#b98a58")
    return full.resize((size, size), Image.NEAREST)


if __name__ == "__main__":
    full = [("THE", 0), ("RED ISLAND", 1)]; stack = [("THE", 0), ("RED", 1), ("ISLAND", 1)]
    picture("steam_header_920x430", (920, 430), 2, .56, 1.2, .55, (.80, .60, 1), (full, 3), (.33, .13), giant=(.70, .50))
    picture("steam_small_462x174", (462, 174), 2, .74, .75, .03, None, (full, 3), (.5, .05))
    picture("steam_main_1232x706", (1232, 706), 2, .55, 1.6, .45, (.72, .66, 2), (full, 4), (.36, .13), giant=(.70, .82))
    picture("steam_vertical_748x896", (748, 896), 2, .56, 1.6, .20, (.62, .70, 2), (stack, 4), (.5, .08), giant=(.58, .44))
    picture("steam_library_600x900", (600, 900), 2, .56, 1.5, .16, (.62, .72, 2), (stack, 4), (.5, .08), giant=(.58, .44))
    picture("steam_library_header_920x430", (920, 430), 2, .56, 1.2, .55, (.80, .60, 1), (full, 3), (.33, .13), giant=(.70, .50))
    picture("steam_hero_3840x1240", (3840, 1240), 4, .56, 2, .46, (.40, .64, 2), giant=(.68, .70))
    picture("steam_page_background_1438x810", (1438, 810), 2, .56, 1.6, .45, giant=(.74, .80))
    logo = words(320, 180, full, 5); logo.resize((logo.width * 4, logo.height * 4), Image.NEAREST).save(ART / "steam_logo.png")
    picture("play_feature_1024x500", (1024, 500), 2, .56, 1.3, .54, (.80, .60, 1), (full, 3), (.33, .16), giant=(.72, .56))
    icon(1024).save(ICONS / "icon_1024.png"); icon(512).save(ICONS / "icon_512.png"); icon(256).save(ROOT / "assets/icon.png")
    icon(192).save(ICONS / "android_192.png"); icon(256).save(ICONS / "windows.ico", sizes=[(n, n) for n in (16, 32, 48, 64, 128, 256)])
    # Android's adaptive icon: the picture stays inside the middle two thirds.
    icon(432, 54).save(ICONS / "android_background_432.png"); Image.new("RGBA", (432, 432)).save(ICONS / "android_foreground_432.png")
