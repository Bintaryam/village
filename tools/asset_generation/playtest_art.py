"""Art changed after the 0.5.0 playtest: people who sit properly, a drawn (not shrunk) small child, washing at its real size, Bu Darya."""
import math
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[2]; OUT = ROOT / "assets/dream"


def lap(front, w, l, s):
    """Folded legs under cloth: narrow at the waist, round at the knees, resting on the ground."""
    i = Image.new("RGBA", (16, 24)); d = ImageDraw.Draw(i)
    for y, x0, x1 in ((16, 4, 11), (17, 4, 11), (18, 3, 12), (19, 2, 13), (20, 1, 14), (21, 1, 14), (22, 1, 14), (23, 3, 12)):
        d.line([(x0, y), (x1, y)], w); d.point((x1, y), s); d.point((x0, y), l)
    d.line([(3, 23), (12, 23)], s)
    if front:  # Knees to each side, shins crossed.
        d.line([(3, 20), (6, 22)], s); d.line([(12, 20), (9, 22)], s); d.line([(4, 19), (6, 19)], l); d.line([(9, 19), (11, 19)], l)
    return i


def drape(i, w, l, s):
    """From behind: one unbroken fall of cloth from the shoulders to the ground."""
    d = ImageDraw.Draw(i)
    for y in range(14, 23):
        h = 4 + (y - 14) * 3 // 8; d.line([(8 - h, y), (7 + h, y)], w); d.point((8 - h, y), l); d.line([(6 + h, y), (7 + h, y)], s)
    d.line([(3, 23), (12, 23)], s)
    d.point((5, 20), s); d.point((5, 21), s); d.point((10, 18), s); d.point((10, 19), s)


def seat(src, child):
    o = Image.new("RGBA", (96 if child else 64, 24))
    for row in range(4):
        c = src.crop((0, row * 24, 16, row * 24 + 24)); top = c.getbbox()[1]
        dark = src.info.get("dark"); w, l, s = ("#2b2830", "#3d3943", "#1b191f") if dark else ("#e6e2d6", "#fff8e8", "#b9b1a2")
        i = lap(row == 0, w, l, s)
        body = c.crop((0, top, 16, top + 12)); i.alpha_composite(body, (0, 6))
        if row == 3:
            j = Image.new("RGBA", (16, 24)); drape(j, w, l, s); j.alpha_composite(c.crop((0, top, 16, top + 9)), (0, 6)); i = j
        elif row == 0: ImageDraw.Draw(i).line([(7, 21), (8, 21)], "#8a5a44" if not dark else s)
        o.paste(i, (row * 16, 0))
    return o


def small(sheet, name, cols, rows, extra=None):
    """Three fifths of the size, choosing the rows to keep so that the black agal always survives."""
    o = Image.new("RGBA", sheet.size)
    for r in range(rows):
        for c in range(cols):
            f = sheet.crop((c * 16, r * 24, c * 16 + 16, r * 24 + 24)); b = f.getbbox()
            if not b: continue
            f = f.crop(b); W, H = max(1, round(f.width * .6)), max(1, round(f.height * .6))
            band = max(range(min(6, f.height)), key=lambda y: sum(1 for x in range(f.width) if f.getpixel((x, y))[3] > 200 and sum(f.getpixel((x, y))[:3]) < 200))
            keep = [min(f.height - 1, int((y + .5) * f.height / H)) for y in range(H)]
            near = min(range(H), key=lambda y: abs(keep[y] - band)); keep[near] = band
            if near + 1 < H and keep[near + 1] == band: keep[near + 1] = band + 1
            for y in range(H):
                for x in range(W):
                    p = f.getpixel((min(f.width - 1, int((x + .5) * f.width / W)), keep[y]))
                    if p[3] > 100: o.putpixel((c * 16 + 8 - W // 2 + x, r * 24 + 24 - H + y - (24 - b[3])), p)
    if extra: o.alpha_composite(extra.resize((19, 14), Image.NEAREST), (70, 8))
    o.save(OUT / f"{name}.png")


def washing(name, sway):
    """A child's height and a bit: what a real kandura is, next to him."""
    i = Image.new("RGBA", (26, 25)); d = ImageDraw.Draw(i)
    for y in range(3, 24):
        s = round(sway * y / 24); h = 4 + y // 8; d.line([(13 + s - h, y), (12 + s + h, y)], "#ece8dc"); d.point((13 + s - h, y), "#fffaf0"); d.line([(11 + s + h, y), (12 + s + h, y)], "#c3bdb0")
        if y > 9: d.point((11 + s, y), "#d6d0c2")
    for y in range(3, 14):
        for side, k in ((-1, "#ece8dc"), (1, "#c3bdb0")): x = 13 + side * (5 + (y - 3) // 2); d.line([(x - 1, y), (x + 1, y)], k)
    d.line([(8, 2), (17, 2)], "#ece8dc"); d.line([(11, 3), (14, 3)], "#a89f92"); d.line([(12, 4), (12, 9)], "#b9b1a2")
    for x in (7, 18): d.line([(x, 0), (x, 3)], "#6a4a34")
    i.save(OUT / f"{name}.png")


def bu_darya():
    """Out of the water to the waist: a heavy man, wet hair over the face, weed on the shoulders, two pale eyes."""
    W, H = 176, 132; i = Image.new("RGBA", (W, H)); p = i.load(); cx = 88
    ramp = ("#071820", "#0c2630", "#123540", "#1b4852", "#2a6068"); ramp = [tuple(int(k[j:j + 2], 16) for j in (1, 3, 5)) + (255,) for k in ramp]
    bayer = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
    def put(x, y, v):
        if 0 <= x < W and 0 <= y < H: p[x, y] = ramp[max(0, min(4, int(v * 4 + bayer[y % 4][x % 4] / 16)))]
    for y in range(H):
        for x in range(W):
            dx = (x - cx); v = None
            # Chest and round, sloping shoulders.
            if y > 58:
                k = y - 58; half = 20 + 62 * math.sqrt(max(0, 1 - (max(0, 34 - k) / 34) ** 2)) if k < 34 else 82 - (k - 34) * .1
                if abs(dx) < half: v = .62 - k / 130 - .35 * (dx / half) * (1 if dx > 0 else .3) - .25 * (abs(dx) / half) ** 4; v -= .18 * math.exp(-((dx) / 3) ** 2) * (k > 26); v += .12 * math.exp(-((k - 40 + abs(abs(dx) - 30) * .2) / 4) ** 2)
            if 46 < y < 74 and abs(dx) < 17 + (y - 46) * .25: v = .28 - .2 * dx / 20
            ex, ey = dx / 25, (y - 33) / 31
            if ex * ex + ey * ey < 1: v = .72 - .5 * ex - .32 * ey * ey - (.3 if y > 48 else 0)
            if v is not None: put(x, y, max(0, v))
    d = ImageDraw.Draw(i)
    # Brow, nose, mouth open a little, beard running into water.
    d.line([(70, 28), (84, 31)], ramp[0], 3); d.line([(105, 28), (92, 31)], ramp[0], 3)
    d.ellipse([70, 31, 83, 41], ramp[0]); d.ellipse([93, 31, 106, 41], ramp[0])
    d.line([(88, 32), (88, 43)], ramp[4]); d.line([(89, 34), (90, 44)], ramp[1], 2); d.ellipse([81, 49, 95, 57], "#03090d")
    for n in range(23):
        x = 66 + n * 2; h = 18 + (n * 7) % 13 - abs(n - 11) // 2
        for y in range(47, 47 + h):
            xx = x + round(math.sin(y * .3 + n)); 
            if abs(xx - cx) > 7 or y > 57 or y < 48: p[xx, y] = ramp[(n + y // 6) % 2]
    for n in range(27):  # hair, parted by water
        x = 62 + n * 2; top = 33 - round(30 * math.sqrt(max(0, 1 - ((x - cx) / 27) ** 2))); h = 13 + (n * 5) % 7 + round(abs(x - cx) * 1.15)
        for y in range(max(0, top), min(H, top + h)): p[max(0, min(W - 1, x + round(math.sin(y * .2 + n) * .8))), y] = ramp[0] if n % 3 else ramp[1]
        p[x, max(0, top)] = ramp[3]
    for x0, h in ((26, 30), (34, 44), (44, 25), (126, 36), (138, 48), (146, 27)):  # weed
        for y in range(h): xx = x0 + round(math.sin(y * .28 + x0) * 2); yy = 74 + y + abs(x0 - cx) // 9; [p.__setitem__((xx + k, min(H - 1, yy)), (31, 74, 58, 255) if k else (47, 101, 74, 255)) for k in (0, 1)]
    i.save(OUT / "bu_darya.png")


if __name__ == "__main__":
    for n in ("man_elder", "man_white", "woman_blue", "boy_cream", "man_sand", "woman_red"):
        s = Image.open(ROOT / f"assets/npc/{n}.png").convert("RGBA"); s.info["dark"] = "woman" in n; seat(s, False).save(OUT / f"seated_{n}.png")
    walk = Image.open(ROOT / "assets/sprites/child.png").convert("RGBA"); walk.info.clear(); rest = seat(walk, True)
    lying = Image.new("RGBA", (32, 24)); lying.alpha_composite(walk.crop((0, 0, 16, 24)).rotate(90, expand=True), (3, 8)); rest.paste(lying, (64, 0)); rest.save(OUT / "child_rest.png")
    small(walk, "child_small", 4, 4); small(rest, "child_rest_small", 4, 1, lying)
    for n, s in (("a", 0), ("b", 2), ("c", -2)): washing("washing_" + n, s)
    bu_darya()
