"""Ground, cloth, furniture and the child's resting poses for the dream worlds. Original, seeded, one pixel to a pixel."""
import numpy as np
from PIL import Image, ImageDraw
from pixels import ROOT

OUT = ROOT / "assets/dream"
rng = np.random.default_rng(5150)


def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)])


def noise(n, scale, stretch=1.0):
    """Seamless smooth noise, 0 to 1."""
    f = np.fft.fft2(rng.normal(size=(n, n)))
    y = np.fft.fftfreq(n)[:, None] * n; x = np.fft.fftfreq(n)[None] * n
    f *= np.exp(-((x * stretch) ** 2 + (y / stretch) ** 2) / (2 * scale ** 2))
    v = np.real(np.fft.ifft2(f)); v -= v.min(); return v / v.max()


def tones(v, stops):
    """Flat bands of colour, the way a painter with few paints would do it."""
    out = np.zeros(v.shape + (3,), np.uint8)
    out[:] = rgb(stops[0][1])
    for at, c in stops[1:]: out[v >= at] = rgb(c)
    return out


def save(a, name): Image.fromarray(a.astype(np.uint8)).save(OUT / (name + ".png"))


def speck(a, count, colour, w=3, h=1):
    n = a.shape[0]
    for _ in range(count):
        y, x = rng.integers(0, n, 2)
        for i in range(rng.integers(1, w + 1)):
            for j in range(h): a[(y + j) % n, (x + i) % n] = rgb(colour)


def dune():
    n = 256; y, x = np.mgrid[0:n, 0:n]
    bend = noise(n, 2.5) * 46
    big = noise(n, 2.2)
    ripple = np.sin(2 * np.pi * (y + bend) / 8 + np.sin(2 * np.pi * x / 128) * 1.6)
    a = tones(big, [(0, "#b48c60"), (.36, "#bf986a"), (.55, "#c9a374"), (.74, "#d3ae7e")])
    strong = noise(n, 3) > .45
    a[(ripple > .86) & strong] = rgb("#dcbb8c")
    a[(ripple < -.9) & strong] = rgb("#a57e55")
    speck(a, 150, "#9a7650", 2); speck(a, 110, "#e6c999", 2)
    save(a, "dune")


def salt():
    n = 256; pts = rng.uniform(0, n, (46, 2)); y, x = np.mgrid[0:n, 0:n]
    d = np.full((2, n, n), 1e9)
    for py, px in pts:
        dy = np.abs(y - py); dx = np.abs(x - px)
        r = np.hypot(np.minimum(dy, n - dy), np.minimum(dx, n - dx))
        far = np.maximum(r, d[0]); d[0] = np.minimum(r, d[0]); d[1] = np.minimum(d[1], far)
    edge = d[1] - d[0]
    a = tones(noise(n, 3), [(0, "#f1e2bd"), (.4, "#f5e9ca"), (.66, "#f9f0d8")])
    a[edge < 1.1] = rgb("#dcc596"); a[(edge >= 1.1) & (edge < 2.4)] = rgb("#fdf7e6")
    speck(a, 90, "#e4d1a6", 3); save(a, "salt")


def white():
    n = 256; a = tones(noise(n, 2), [(0, "#e8e6e0"), (.5, "#ecebe6"), (.75, "#f0efea")])
    for i in range(0, n, 32):
        a[i, :] = rgb("#dfdcd4"); off = 16 if (i // 32) % 2 else 0
        for j in range(off, n, 64): a[i:i + 32, j] = rgb("#e1ded7")
    speck(a, 50, "#d8d4ca", 4); save(a, "white")


def grass():
    n = 256; v = noise(n, 5)
    a = tones(v, [(0, "#3f5a41"), (.35, "#4a6848"), (.6, "#577650"), (.8, "#66865a")])
    for _ in range(900):
        y, x = rng.integers(0, n, 2); c = rgb("#7d9a64" if rng.random() < .5 else "#37503c")
        for j in range(rng.integers(2, 5)): a[(y - j) % n, x] = c
    for _ in range(70):
        y, x = rng.integers(0, n, 2); a[y, x] = rgb("#e9dfb4"); a[(y + 1) % n, x] = rgb("#7d9a64")
    save(a, "grass")


def water():
    n = 256; a = tones(noise(n, 3, 2.0), [(0, "#17394a"), (.4, "#1c4454"), (.65, "#22505f")])
    for _ in range(230):
        y, x = rng.integers(0, n, 2); w = rng.integers(4, 17)
        a[y, np.arange(x, x + w) % n] = rgb("#3b7480" if rng.random() < .7 else "#5c97a0")
    save(a, "water")


def lane():
    n = 256; a = tones(noise(n, 4), [(0, "#a98660"), (.4, "#b4906a"), (.68, "#bd9a72")])
    speck(a, 340, "#94734f", 3); speck(a, 200, "#cfae83", 2)
    save(a, "lane")


def px(w, h): i = Image.new("RGBA", (w, h)); return i, ImageDraw.Draw(i)


def kandura(name, w, long, base, dark, light, seam, sway=0):
    """Shoulders on the line, sleeves apart, skirt opening, placket and collar."""
    i, d = px(w + 34, long + 4); c = i.width // 2
    for r in range(long):
        s = round(sway * r / long); half = w // 2 - 3 + r * 5 // long
        fold = [(-half, half, base)]
        for x0, x1, k in fold: d.line([(c + s + x0, r + 2), (c + s + x1, r + 2)], k)
        d.line([(c + s + half - 3, r + 2), (c + s + half, r + 2)], dark)
        d.point((c + s - half, r + 2), light)
        for f in (-half // 2, half // 3):
            if r > long // 3: d.point((c + s + f + (r // 11) % 2, r + 2), dark)
        if 1 < r < long * 6 // 10:
            arm = half + 1 + r // 5
            d.line([(c + s - arm - 4, r + 2), (c + s - arm, r + 2)], base); d.point((c + s - arm - 4, r + 2), light)
            d.line([(c + s + arm, r + 2), (c + s + arm + 4, r + 2)], dark)
            if r > long * 6 // 10 - 3: d.line([(c + s - arm - 4, r + 2), (c + s - arm, r + 2)], seam)
        if r < 5: d.line([(c - half - 4, r + 2), (c + half + 4, r + 2)], base)
    d.rectangle([c - 3, 2, c + 3, 4], dark); d.rectangle([c - 2, 2, c + 2, 3], seam)
    d.line([(c, 5), (c + sway // 3, long // 3)], seam)
    d.line([(c + sway - w // 2 - 1, long), (c + sway + w // 2 + 1, long)], light)
    for p in (-w // 2, w // 2 - 1): d.rectangle([c + p, 0, c + p + 1, 4], "#6a4a34")
    i.save(OUT / (name + ".png"))


def tv():
    i, d = px(50, 50)
    d.line([(17, 12), (9, 0)], "#c4c8cc"); d.line([(29, 12), (38, 1)], "#8d9297")
    d.rectangle([2, 12, 47, 43], "#5b3d2b"); d.rectangle([2, 12, 47, 13], "#8a6244"); d.rectangle([2, 12, 3, 43], "#7a553b")
    d.rectangle([2, 41, 47, 43], "#3c281d"); d.rectangle([5, 16, 38, 39], "#2a1c16"); d.rectangle([40, 16, 45, 39], "#a88760")
    d.ellipse([40, 17, 45, 22], "#3a2a20"); d.ellipse([40, 24, 45, 29], "#3a2a20"); d.point((42, 18), "#e2c79c"); d.point((43, 26), "#e2c79c")
    for y in range(32, 39, 2): d.line([(41, y), (44, y)], "#6b4d36")
    for x in (6, 39): d.rectangle([x, 44, x + 3, 48], "#3c281d")
    i.save(OUT / "tv.png")


def door():
    """A doorway with no house round it. The opening is clear: light is drawn through it."""
    i, d = px(34, 42)
    d.rectangle([1, 3, 32, 39], "#a37d60"); d.rectangle([1, 3, 32, 5], "#f1d9ad"); d.rectangle([1, 3, 3, 39], "#e0c296")
    for y in (12, 21, 30): d.line([(4, y), (6, y)], "#8a6750"); d.line([(28, y + 3), (31, y + 3)], "#8a6750")
    d.rectangle([7, 8, 26, 39], "#4d3e36"); d.rectangle([6, 7, 27, 8], "#805b47")
    for x in (3, 9, 15, 21, 27): d.rectangle([x, 0, x + 2, 3], "#6e4c39")
    d.rectangle([9, 10, 24, 39], (0, 0, 0, 0)); d.rectangle([5, 39, 28, 41], "#805b47")
    i.save(OUT / "door.png")
    i, d = px(16, 20)
    d.rectangle([0, 2, 15, 19], "#a37d60"); d.rectangle([0, 2, 15, 3], "#f1d9ad"); d.rectangle([3, 6, 12, 18], "#4d3e36")
    d.rectangle([4, 7, 11, 19], (0, 0, 0, 0)); i.save(OUT / "door_small.png")


def bits():
    i, d = px(14, 20)  # a child's chair
    for r in ([1, 0, 2, 19], [10, 0, 11, 19], [1, 1, 11, 2], [1, 6, 11, 7]): d.rectangle(r, "#7d5a42")
    d.rectangle([1, 11, 13, 14], "#a57c58"); d.rectangle([1, 14, 13, 14], "#5f4433"); d.rectangle([12, 14, 13, 19], "#5f4433")
    i.save(OUT / "chair.png")
    i, d = px(28, 18)  # a cushion with woven bands
    d.rounded_rectangle([0, 3, 27, 16], 3, "#7d342e"); d.rounded_rectangle([0, 2, 27, 13], 3, "#a4453a")
    d.line([(2, 5), (25, 5)], "#1f1a1c"); d.line([(2, 10), (25, 10)], "#1f1a1c")
    for x in range(4, 24, 5): d.polygon([(x, 8), (x + 2, 6), (x + 3, 8), (x + 2, 9)], "#d98a45")
    d.line([(3, 3), (24, 3)], "#c4695a"); i.save(OUT / "cushion.png")
    i, d = px(9, 9)  # a cup, still warm
    d.rectangle([1, 3, 7, 7], "#f3ead6"); d.rectangle([2, 3, 6, 4], "#5a3424"); d.rectangle([6, 5, 7, 7], "#cdbfa6"); d.rectangle([2, 8, 6, 8], "#a89478")
    i.save(OUT / "cup.png")
    i, d = px(26, 18)  # flowers
    for _ in range(16):
        x, y = int(rng.integers(2, 24)), int(rng.integers(3, 12)); d.line([(x, y + 1), (x, y + 5)], "#4d7a4d")
        c = ["#e98aa0", "#f3b6c1", "#fbe6e4", "#d9647f"][int(rng.integers(0, 4))]; d.rectangle([x - 1, y - 1, x + 1, y], c); d.point((x, y - 2), c)
    i.save(OUT / "flowers.png")
    i, d = px(22, 14)  # a dry bush
    for k in range(9): d.line([(11, 13), (int(1 + k * 2.4), int(2 + abs(k - 4) * 1.4))], "#8a6a48" if k % 2 else "#b08c62")
    i.save(OUT / "bush.png")
    i, d = px(34, 24)  # a grave of the sea: three stones and a post
    d.ellipse([2, 14, 14, 22], "#8d8272"); d.ellipse([11, 12, 24, 22], "#a59a88"); d.ellipse([22, 15, 32, 22], "#7a7062"); d.line([(12, 14), (20, 14)], "#c4b9a5")
    i.save(OUT / "stones.png")


def majlis():
    i, d = px(384, 216)
    a = np.asarray(Image.fromarray(tones(noise(256, 4), [(0, "#cdb28c"), (.45, "#d5bb95"), (.72, "#dcc4a0")])).resize((512, 512), 0))[:88, :384]
    i.paste(Image.fromarray(a), (0, 0))
    for x in range(4, 384, 16): d.ellipse([x, 0, x + 7, 7], "#805b47"); d.ellipse([x + 2, 1, x + 5, 4], "#ae8057")
    d.rectangle([0, 8, 383, 9], "#a37d60")
    for k in range(5):  # carved gypsum panels
        x = 26 + k * 82; d.rectangle([x - 2, 16, x + 25, 47], "#b8986f"); d.rectangle([x, 18, x + 23, 45], "#efe0c0")
        for yy in range(19, 45, 5):
            for xx in range(x + 1, x + 23, 5): d.polygon([(xx + 2, yy), (xx + 4, yy + 2), (xx + 2, yy + 4), (xx, yy + 2)], "#8f7453")
        d.line([(x, 18), (x + 23, 18)], "#fff3d8")
    d.rectangle([0, 62, 383, 63], "#b8986f"); d.rectangle([0, 80, 383, 87], "#a37d60"); d.rectangle([0, 80, 383, 80], "#8a6750")
    f = np.asarray(Image.fromarray(tones(noise(256, 5), [(0, "#8d6c53"), (.5, "#96745a"), (.75, "#9d7b60")])).resize((512, 512), 0))[:128, :384]
    i.paste(Image.fromarray(f), (0, 88))
    # The carpet: bands of sadu.
    d.rectangle([50, 112, 334, 184], "#5f2220"); d.rectangle([48, 110, 332, 182], "#8d3b35")
    for y, c in ((113, "#1f1a1c"), (115, "#e8dfc9"), (143, "#1f1a1c"), (149, "#1f1a1c"), (177, "#e8dfc9"), (179, "#1f1a1c")): d.rectangle([48, y, 332, y], c)
    for x in range(50, 330, 8):
        d.polygon([(x, 126), (x + 4, 120), (x + 8, 126), (x + 4, 132)], "#d98a45"); d.polygon([(x + 2, 126), (x + 4, 123), (x + 6, 126), (x + 4, 129)], "#1f1a1c")
        d.polygon([(x, 166), (x + 4, 160), (x + 8, 166), (x + 4, 172)], "#d98a45"); d.polygon([(x + 2, 166), (x + 4, 163), (x + 6, 166), (x + 4, 169)], "#1f1a1c")
        d.polygon([(x, 148), (x + 4, 144), (x + 7, 148)], "#e8dfc9")
    for y in range(111, 182, 3): d.line([(43, y), (47, y)], "#e8dfc9"); d.line([(333, y), (337, y)], "#e8dfc9")
    d.rectangle([0, 200, 383, 215], "#6e5140"); d.rectangle([0, 200, 383, 201], "#cdb28c")
    i.convert("RGB").save(OUT / "majlis.png")


def seated():
    """People sitting on the ground, four ways, made from their own walking sheets."""
    for name in ("man_elder", "man_white", "woman_blue", "boy_cream", "man_sand", "woman_red"):
        src = Image.open(ROOT / f"assets/npc/{name}.png").convert("RGBA"); o = Image.new("RGBA", (64, 24))
        for row in range(4):
            c = src.crop((0, row * 24, 16, row * 24 + 24)); top = c.getbbox()[1]
            lap = Image.new("RGBA", (16, 24)); d = ImageDraw.Draw(lap); w, l, s = ("#2b2830", "#3d3943", "#1b191f") if "woman" in name else ("#dedbca", "#fff3d8", "#a89f92")
            d.rectangle([2, 19, 13, 22], w); d.rectangle([3, 18, 12, 18], l); d.rectangle([2, 23, 13, 23], s)
            lap.alpha_composite(c.crop((0, top, 16, top + 14)), (0, 5)); o.paste(lap, (row * 16, 0))
        o.save(OUT / f"seated_{name}.png")


def child():
    """The child at rest: sitting four ways, then lying on one side."""
    src = Image.open(ROOT / "assets/sprites/child.png").convert("RGBA"); o = Image.new("RGBA", (16 * 6, 24))
    for row in range(4):
        c = src.crop((0, row * 24, 16, row * 24 + 24)); b = c.getbbox(); top = b[1]
        head = c.crop((0, top, 16, top + 11)); lap = Image.new("RGBA", (16, 24)); d = ImageDraw.Draw(lap)
        w = "#dedbca"; l = "#fff3d8"; s = "#a89f92"
        d.rectangle([2, 19, 13, 22], w); d.rectangle([3, 18, 12, 18], l); d.rectangle([2, 23, 13, 23], s); d.line([(8, 19), (8, 22)], s)
        if row != 3: d.rectangle([4, 22, 5, 23], "#a86f52"); d.rectangle([10, 22, 11, 23], "#a86f52")
        lap.alpha_composite(head, (0, 8)); o.paste(lap, (row * 16, 0))
    lie = Image.new("RGBA", (32, 24)); up = src.crop((0, 0, 16, 24)).rotate(90, expand=True); lie.alpha_composite(up, (3, 8)); o.paste(lie, (64, 0))
    o.save(OUT / "child_rest.png")


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for f in (dune, salt, white, grass, water, lane, tv, door, bits, majlis, seated, child): f()
    for n, s in (("a", 0), ("b", 3), ("c", -3)): kandura("kandura_" + n, 20, 40, "#ece8dc", "#c3bdb0", "#fffaf0", "#a89f92", s)
    kandura("kandura_red", 20, 40, "#8f2f2c", "#641e20", "#b8453c", "#3f1214", 1)
    kandura("kandura_giant", 130, 190, "#e6e2d6", "#bdb7aa", "#fffaf0", "#9b9386", 6)
