"""Version 1.0 art: the tall one with a goat's face, sitting without seams, a sleeper, a falcon on a spit."""
import math
from pathlib import Path
from PIL import Image, ImageDraw
from playtest_art import small, ROOT, OUT
rgba = lambda c: tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def seat(src, dark, cols):
    """One rounded shape of cloth: light from the left, a soft edge on the right, and nothing drawn down the middle."""
    w, l, s = ("#2b2830", "#3d3943", "#1b191f") if dark else ("#e9e5da", "#fbf5e6", "#c9c2b4"); o = Image.new("RGBA", (cols * 16, 24))
    for row in range(4):
        c = src.crop((0, row * 24, 16, row * 24 + 24)); top = c.getbbox()[1]; i = Image.new("RGBA", (16, 24)); d = ImageDraw.Draw(i)
        spans = ((14, 4, 11), (15, 4, 11), (16, 3, 12), (17, 3, 12), (18, 2, 13), (19, 2, 13), (20, 1, 14), (21, 1, 14), (22, 1, 14), (23, 2, 13))
        for y, a, b in spans: d.line([(a, y), (b, y)], w); d.line([(a, y), (a + 1, y)], l); d.line([(b - 1, y), (b, y)], s)
        d.line([(2, 23), (13, 23)], s)
        i.alpha_composite(c.crop((0, top, 16, top + (9 if row == 3 else 11))), (0, 6))
        if row != 3 and not dark:  # hands resting in the lap
            d.line([(6, 19), (9, 19)], "#b87c5c")
        o.paste(i, (row * 16, 0))
    return o


def goat():
    """As tall as a palm: a trunk for a body, fronds for a cloak, and at the top a goat's long patient face. 4 frames: two steps, chewing, looking down."""
    W, H = 72, 190; o = Image.new("RGBA", (W * 4, H))
    bark = [rgba(c) for c in ("#2c211d", "#46352a", "#654c38", "#8a6a4a", "#a98760")]; hide = [rgba(c) for c in ("#3a3233", "#6b5e58", "#9a8a7c", "#c9b9a4", "#e9dcc6")]
    for f in range(4):
        i = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(i); cx = 36
        for side, step in ((-1, 0), (1, 0)):  # legs like two thin trunks
            lift = 5 if (f == 0 and side < 0) or (f == 1 and side > 0) else 0
            for y in range(104, H - 3 - lift):
                x = cx + side * (6 + (y - 104) // 22) + round(math.sin(y * .07 + side) * 1.2); w = 3 if y % 9 else 4
                for k in range(-w, w + 1): i.putpixel((x + k, y), bark[max(0, min(4, 3 - (k + w) // 3 - (1 if y % 9 < 2 else 0)))])
            x = cx + side * 9; d.rectangle([x - 4, H - 4 - lift, x + 4, H - 1 - lift], bark[0]); d.line([(x, H - 4 - lift), (x, H - 1 - lift)], "#120c0b")
        for y in range(48, 112):  # body, ringed like a palm
            h = 9 + round(5 * math.sin((y - 48) / 64 * math.pi)); 
            for x in range(cx - h, cx + h + 1): i.putpixel((x, y), bark[max(0, min(4, 3 - (x - cx + h) * 3 // (2 * h) - (1 if (y + abs(x - cx) // 3) % 8 < 2 else 0)))])
        for side in (-1, 1):  # arms, too long
            for y in range(56, 142):
                x = cx + side * (14 + round(5 * math.sin((y - 56) / 60)) + (y - 56) // 22); [i.putpixel((x + k, y), bark[(2 if side < 0 else 1) - (1 if y % 8 < 2 else 0)]) for k in (-1, 0, 1, 2)]
            for k in range(4): d.line([(x - 3 + k * 2, 140), (x - 4 + k * 3, 150)], bark[1])
        for n in range(17):  # fronds on the shoulders
            a = math.pi * (n / 16); x0, y0 = cx + math.cos(a) * 12, 53; L = 17 + n % 4 * 3
            for t in range(L): x = x0 + math.cos(a) * t * .9; y = y0 + t * t * .05 - math.sin(a) * 1.5 + t * .35; d.line([(x, y), (x, y + 3)], rgba(("#28442f", "#3d6540", "#5b8a52")[(n + t // 6) % 3]))
        dy = 7 if f == 3 else 0; jaw = 2 if f == 2 else 0
        d.rectangle([cx - 6, 40 + dy // 2, cx + 6, 54], hide[1])
        for side in (-1, 1):  # horns back, ears out
            for t in range(17): x = cx + side * (5 + t * .55); y = 14 + dy - t + t * t * .028; d.rectangle([x - 1, y, x + 1, y + 2], hide[1] if t % 4 == 0 else rgba("#7c6a55"))
            for t in range(13): x = cx + side * (9 + t); y = 20 + dy + t * .45; d.line([(x, y - 2 + t // 5), (x, y + 3 - t // 5)], hide[2 if side < 0 else 1])
        for y in range(10, 46):  # skull narrowing into a muzzle
            k = (y - 10) / 36; h = round(10 * math.sqrt(max(0, 1 - (max(0, .22 - k) / .22) ** 2)) * (1 - .42 * max(0, k - .3) / .7))
            for x in range(cx - h, cx + h + 1): i.putpixel((x, y + dy), hide[max(0, min(4, (4 if abs(x - cx) < 3 else 3) - (1 if x > cx + h // 2 else 0) - (1 if k > .8 else 0)))])
        for side in (-1, 1):  # wide eyes with the slot lying down
            x = cx + side * 6; d.rectangle([x - 3, 21 + dy, x + 2, 25 + dy], "#e5b64c"); d.rectangle([x - 3, 21 + dy, x + 2, 21 + dy], hide[0]); d.rectangle([x - 2, 23 + dy, x + 1, 23 + dy], "#1a1210")
        d.line([(cx - 3, 40 + dy), (cx - 2, 41 + dy)], hide[0]); d.line([(cx + 3, 40 + dy), (cx + 2, 41 + dy)], hide[0]); d.line([(cx - 4, 44 + dy + jaw), (cx + 4, 44 + dy + jaw)], hide[0])
        if jaw: d.rectangle([cx - 4, 45 + dy, cx + 4, 48 + dy], hide[2]); d.line([(cx + 4, 45 + dy), (cx + 12, 43 + dy)], "#5b8a52", 2)
        for n in range(-3, 4): d.line([(cx + n, 47 + dy + jaw), (cx + n // 2, 58 + dy - abs(n) * 2)], hide[3 if n < 1 else 2])
        o.paste(i, (f * W, 0))
    o.save(OUT / "goat.png")


def spit():
    i = Image.new("RGBA", (40, 26)); d = ImageDraw.Draw(i)
    for x in (4, 35): d.line([(x, 6), (x, 25)], "#4a352a", 2); d.line([(x - 2, 4), (x, 7)], "#4a352a"); d.line([(x + 3, 4), (x + 1, 7)], "#4a352a")
    d.line([(1, 8), (39, 8)], "#8d9297"); d.ellipse([12, 4, 27, 14], "#7a4526"); d.ellipse([13, 4, 23, 10], "#a5642f"); d.polygon([(26, 7), (33, 3), (33, 6), (29, 10)], "#6a3a20")
    d.ellipse([7, 4, 13, 10], "#8b5229"); d.polygon([(8, 7), (4, 10), (8, 10)], "#d8b04a"); d.point((10, 6), "#1a1210")
    for x in (17, 21): d.line([(x, 13), (x + 2, 18)], "#c08a3a"); d.line([(x + 1, 18), (x + 4, 18)], "#c08a3a")
    d.line([(12, 11), (16, 14)], "#4d2a17"); d.line([(20, 11), (25, 13)], "#4d2a17"); i.save(OUT / "spit.png")


def sleeper():
    """The old man in bed: back turned, then turned over."""
    src = Image.open(ROOT / "assets/npc/man_elder.png").convert("RGBA"); o = Image.new("RGBA", (64, 24))
    for k, row in enumerate((3, 0)): o.alpha_composite(src.crop((0, row * 24, 16, row * 24 + 24)).rotate(90, expand=True), (k * 32 + 3, 4))
    o.save(OUT / "elder_lying.png")


if __name__ == "__main__":
    for n in ("man_elder", "man_white", "woman_blue", "boy_cream", "man_sand", "woman_red", "man_olive", "woman_green", "woman_olive", "woman_indigo", "girl_orange", "girl_purple", "boy_green"):
        seat(Image.open(ROOT / f"assets/npc/{n}.png").convert("RGBA"), "woman" in n, 4).save(OUT / f"seated_{n}.png")
    walk = Image.open(ROOT / "assets/sprites/child.png").convert("RGBA"); rest = seat(walk, False, 6)
    lying = Image.new("RGBA", (32, 24)); lying.alpha_composite(walk.crop((0, 0, 16, 24)).rotate(90, expand=True), (3, 8)); rest.paste(lying, (64, 0)); rest.save(OUT / "child_rest.png")
    small(rest, "child_rest_small", 4, 1, lying); goat(); spit(); sleeper()
    ind = Image.open(ROOT / "assets/npc/woman_indigo.png").convert("RGBA"); px = ind.load()
    for y in range(ind.height):
        for x in range(ind.width):
            r, g, b, a = px[x, y]
            if a and b >= r - 8: k = int((r + g + b) / 3 * .62); px[x, y] = (k + 2, k, k + 4, a)
    ind.save(ROOT / "assets/npc/woman_black.png"); seat(ind, True, 4).save(OUT / "seated_woman_black.png")
