"""Original side-view sprites for the dives, drawn at native scale with Pillow."""
import math
from PIL import Image, ImageDraw
from pixels import ROOT

SKIN, DARK, LIGHT = "#b87a52", "#84533f", "#d29a70"
WRAP, WRAP_D = "#3f5560", "#2b3c47"


def sheet(frames):
    w, h = frames[0].size
    out = Image.new("RGBA", (w * len(frames), h))
    for i, f in enumerate(frames):
        out.paste(f, (i * w, 0))
    return out


def swimmer(phase, skin=SKIN, dark=DARK, light=LIGHT, wrap=WRAP, wrap_d=WRAP_D, cloth=None):
    im = Image.new("RGBA", (28, 16)); d = ImageDraw.Draw(im)
    k = round(math.sin(phase) * 3); a = math.cos(phase)
    d.line((11, 9, 5, 9 + k), fill=skin, width=2); d.line((5, 9 + k, 1, 9 + k // 2), fill=dark, width=1)
    d.line((11, 8, 5, 8 - k), fill=dark, width=2); d.line((5, 8 - k, 1, 8 - k // 2), fill=dark, width=1)
    d.rectangle((9, 6, 14, 10), fill=wrap); d.line((9, 10, 14, 10), fill=wrap_d)
    d.rectangle((14, 6, 19, 10), fill=skin); d.line((14, 6, 19, 6), fill=light); d.line((14, 10, 19, 10), fill=dark)
    hx, hy = 24 - round(abs(a) * 5), 8 + round(math.sin(phase + 1) * 4)
    d.line((18, 8, hx, hy), fill=light, width=2)
    d.rectangle((20, 4, 24, 8), fill=skin); d.rectangle((20, 3, 24, 4), fill=cloth or "#2a2020"); d.rectangle((20, 4, 20, 7), fill=cloth or "#2a2020")
    d.point((24, 6), fill=light); d.point((23, 6), fill="#1d1a1c")
    return im


def upright(phase, face="#7fa6a2", body="#234a55", lit="#3f7079", low="#16323c", cloth="#8fb3b0", wrap=None):
    im = Image.new("RGBA", (18, 30)); d = ImageDraw.Draw(im)
    s = round(math.sin(phase) * 1.4)
    d.line((8, 19, 7 - s, 28), fill=low, width=2); d.line((10, 19, 11 + s, 28), fill=low, width=2)
    d.polygon([(6, 9), (12, 9), (12, 20), (10, 22), (7, 22), (6, 20)], fill=body); d.line((6, 10, 6, 19), fill=lit)
    d.line((6, 11, 2 - (s > 0), 14 + s), fill=lit, width=1); d.line((12, 11, 16 + (s > 0), 14 - s), fill=body, width=1)
    if wrap: d.rectangle((6, 16, 12, 22), fill=wrap); d.line((6, 16, 12, 16), fill="#8d8a6a")
    d.rectangle((7, 4, 11, 8), fill=face); d.point((8, 6), fill="#14303a"); d.point((10, 6), fill="#14303a")
    d.rectangle((6, 2, 12, 4), fill=cloth); d.line((7, 1, 11, 1), fill=cloth)
    return im


def wife(phase):
    im = Image.new("RGBA", (30, 44)); d = ImageDraw.Draw(im)
    for i in range(9):
        x = 15 + (i - 4) * 1.2
        pts = [(x + math.sin(phase + t * .5 + i) * t * .35, 6 + t * 3) for t in range(10)]
        d.line(pts, fill=("#143642", "#1b4652", "#0f2b36")[i % 3], width=1)
    d.polygon([(11, 12), (19, 12), (18, 25), (21, 34), (16, 42), (14, 42), (9, 34), (12, 25)], fill="#2e6d72")
    d.line((12, 13, 12, 25), fill="#7cc4b6"); d.line((10, 33, 14, 41), fill="#5aa79f")
    d.rectangle((12, 5, 18, 11), fill="#a9d6c4"); d.point((14, 8), fill="#143642"); d.point((17, 8), fill="#143642")
    d.line((11, 4, 19, 4), fill="#143642", width=2); d.line((11, 5, 11, 12), fill="#1b4652"); d.line((19, 5, 19, 12), fill="#1b4652")
    d.line((18, 14, 24, 9), fill="#a9d6c4", width=1); d.line((12, 14, 7, 19), fill="#7cc4b6", width=1)
    return im


def props():
    out = {}
    im = Image.new("RGBA", (12, 8)); d = ImageDraw.Draw(im); d.ellipse((0, 1, 11, 7), fill="#4b4a4d"); d.arc((1, 1, 10, 6), 180, 350, fill="#8d8a80"); d.line((2, 4, 9, 4), fill="#2c2d33"); d.point((4, 2), fill="#b9b2a0"); out["oyster"] = im
    im = Image.new("RGBA", (18, 12)); d = ImageDraw.Draw(im); d.ellipse((0, 1, 17, 11), fill="#41444d"); d.arc((1, 1, 16, 9), 180, 350, fill="#a39c8c"); d.line((3, 6, 14, 6), fill="#23252c"); d.arc((4, 3, 13, 9), 190, 340, fill="#75736d"); out["oyster_big"] = im
    for n, (c, l, k) in enumerate((("#b4525a", "#dd8078", "#6d3448"), ("#a86a3c", "#d69a5a", "#694032"), ("#6a5b86", "#9a87b0", "#40385c"))):
        im = Image.new("RGBA", (36, 34)); d = ImageDraw.Draw(im)
        def branch(x, y, a, r, w):
            if r < 3: return
            x2, y2 = x + math.cos(a) * r, y + math.sin(a) * r
            d.line((x, y, x2, y2), fill=k if w > 3 else c, width=w); d.line((x - 1, y, x2 - 1, y2), fill=l if w < 3 else c, width=1)
            d.point((round(x2), round(y2)), fill=l)
            branch(x2, y2, a - .5 - n * .1, r * .72, max(1, w - 1)); branch(x2, y2, a + .45, r * .74, max(1, w - 1))
        branch(18, 33, -math.pi / 2, 11, 4); out[f"coral_{n}"] = im
    for n in range(3):
        im = Image.new("RGBA", (12, 7)); d = ImageDraw.Draw(im); c, l = (("#d9a24a", "#f3d58a"), ("#6fa7b5", "#b8dbd8"), ("#c4694e", "#eaa27d"))[n]
        d.ellipse((2, 1, 10, 5), fill=c); d.line((4, 2, 8, 2), fill=l); d.polygon([(0, 0), (3, 3), (0, 6)], fill=c); d.point((9, 2), fill="#1d2b2e"); out[f"fish_{n}"] = im
    im = Image.new("RGBA", (150, 34)); d = ImageDraw.Draw(im); d.polygon([(0, 0), (149, 0), (138, 14), (112, 25), (40, 27), (14, 16)], fill="#4b2f28"); d.polygon([(6, 6), (143, 6), (136, 14), (112, 25), (40, 27), (14, 16)], fill="#33211f")
    for y in (10, 15, 20): d.line((14 + (y - 10) * 2, y, 136 - (y - 10) * 2, y), fill="#261819")
    d.line((40, 27, 112, 25), fill="#6b4a38"); out["hull"] = im
    im = Image.new("RGBA", (14, 14)); d = ImageDraw.Draw(im); d.ellipse((2, 2, 11, 11), fill="#c9c4b4"); d.ellipse((3, 2, 10, 9), fill="#efe6d2"); d.rectangle((5, 4, 6, 5), fill="#ffffff"); d.arc((2, 2, 11, 11), 20, 110, fill="#9a8fa8"); out["pearl"] = im
    im = Image.new("RGBA", (14, 18)); d = ImageDraw.Draw(im); d.rectangle((3, 2, 10, 15), fill="#b98455"); d.rectangle((3, 2, 5, 15), fill="#d3a474"); d.rectangle((9, 4, 10, 15), fill="#8d5f3e"); d.line((3, 8, 10, 8), fill="#7a3a30"); d.line((3, 9, 10, 9), fill="#7a3a30"); d.line((6, 0, 6, 2), fill="#5c4236"); d.line((7, 15, 7, 17), fill="#5c4236"); d.point((8, 12), fill="#5c4236"); out["float"] = im
    return out


def main():
    folder = ROOT / "assets/deep"; folder.mkdir(exist_ok=True)
    T = math.tau
    out = {
        "thani_swim": sheet([swimmer(i * T / 6) for i in range(6)]),
        "khalfan_swim": sheet([swimmer(i * T / 6, "#8f5a40", "#5e3a2e", "#ab7152", "#6d6a4d", "#4b4936", "#ddd3bd") for i in range(6)]),
        "thani_up": sheet([upright(i * T / 4, "#c98a60", "#b87a52", "#d29a70", "#b87a52", "#2a2020", "#3f5560") for i in range(4)]),
        "man_0": sheet([upright(i * T / 4) for i in range(4)]),
        "man_1": sheet([upright(i * T / 4 + 1, "#6f9797", "#1f4650", "#37656f", "#142e38", "#5f8a8a") for i in range(4)]),
        "man_2": sheet([upright(i * T / 4 + 2, "#8bb0a6", "#2b5560", "#4c7f84", "#1a3a45", "#b0cbbf") for i in range(4)]),
        "juma_up": sheet([upright(i * T / 4, "#9cc0ba", "#6b4350", "#9a5d5e", "#1a3a45", "#d7dfcf") for i in range(4)]),
        "wife": sheet([wife(i * T / 4) for i in range(4)]),
    }
    out.update(props())
    for k, v in out.items(): v.save(folder / f"{k}.png", optimize=True)
    return out


if __name__ == "__main__":
    o = main()
