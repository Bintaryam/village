"""Original 48 x 52 dialogue portraits, drawn at native scale with Pillow.

One head construction, varied by age, dress, beard and light. No photographs or traced sources.
"""
from PIL import Image, ImageDraw
from pixels import ROOT

W, H = 48, 52
SKIN = {
    "tan": ("#d79a6c", "#b9764f", "#8d5440", "#eab588"),
    "brown": ("#b87a52", "#985d40", "#704232", "#cf9468"),
    "deep": ("#8f5a40", "#744533", "#533026", "#ab7152"),
    "drowned": ("#6f9797", "#4f7880", "#34565f", "#9cc0ba"),
}


def poly(d, pts, c):
    d.polygon(pts, fill=c)


def dots(d, pts, c):
    d.point(pts, fill=c)


def head(d, s, young=False, wide=0):
    base, shade, dark, light = s
    d.rectangle((20, 33, 28, 41), fill=shade)
    poly(d, [(20, 38), (28, 38), (28, 41), (24, 43), (20, 41)], dark)
    left, right = 14 - wide, 33 + wide
    poly(d, [(left, 15), (right, 15), (right, 28), (right - 3, 34), (27, 38), (21, 38), (left + 3, 34), (left, 28)], base)
    # Light comes from the upper left, as in the village.
    poly(d, [(30, 15), (right, 15), (right, 28), (right - 3, 34), (27, 38), (25, 38), (29, 32), (31, 25)], shade)
    d.line((left + 1, 18, left + 1, 27), fill=light)
    d.line((left + 5, 28, left + 7, 29), fill=light)


def face(d, s, brow="#3b2a26", eye="#2c2123", mood="calm", old=False, young=False, closed=False):
    base, shade, dark, light = s
    y = 24 if not young else 25
    for x, sign in ((17, 1), (27, -1)):
        if closed:
            d.line((x, y + 1, x + 4, y + 1), fill=dark)
        else:
            d.rectangle((x, y, x + 4, y + 1), fill="#f0e2cb")
            d.rectangle((x + 1 + (1 if sign > 0 else 0), y, x + 2 + (1 if sign > 0 else 0), y + 1), fill=eye)
            d.line((x, y - 1, x + 4, y - 1), fill=dark)
        inner, outer = (x + 4, x) if sign > 0 else (x, x + 4)
        lift = {"calm": (0, 0), "sad": (-1, 1), "stern": (1, -1)}[mood]
        d.line((outer, y - 4 + lift[1], inner, y - 4 + lift[0]), fill=brow)
        if not young:
            d.line((outer, y - 3 + lift[1], inner, y - 3 + lift[0]), fill=brow)
        if old:
            d.line((x, y + 3, x + 4, y + 3), fill=shade)
    d.line((24, y + 1, 24, y + 5), fill=shade)
    d.line((22, y + 6, 26, y + 6), fill=dark)
    dots(d, [(23, y + 4), (23, y + 5)], light)
    if young:
        d.line((21, 34, 26, 34), fill=dark)
    else:
        d.line((20, 33, 27, 33), fill=dark)
        d.line((21, 35, 26, 35), fill=shade)


def beard(d, colour, light, full=True, stubble=False):
    if stubble:
        for y in range(29, 38):
            for x in range(15, 33):
                if (x * 3 + y * 5) % 4 == 0 and (y > 34 or x < 19 or x > 29):
                    d.point((x, y), fill=colour)
        d.line((20, 31, 27, 31), fill=colour)
        return
    poly(d, [(14, 25), (16, 28), (18, 31), (29, 31), (31, 28), (33, 25), (33, 32), (30, 38), (26, 42 if full else 40), (21, 42 if full else 40), (17, 38), (14, 32)], colour)
    d.rectangle((20, 33, 27, 34), fill="#7d4a3d")
    d.line((20, 32, 27, 32), fill=colour)
    for x, y in ((17, 33), (19, 37), (23, 39), (27, 37), (22, 36)):
        d.line((x, y, x, y + 2), fill=light)


def kandura(d, c=("#f4efe3", "#d2cabb", "#a59c8c")):
    poly(d, [(3, 52), (6, 45), (15, 41), (21, 39), (24, 44), (28, 39), (33, 41), (42, 45), (45, 52)], c[0])
    poly(d, [(28, 39), (33, 41), (42, 45), (45, 52), (31, 52)], c[1])
    d.line((24, 44, 24, 51), fill=c[2])
    dots(d, [(23, 47), (23, 50)], c[2])


def work_shirt(d, c, wet=False):
    poly(d, [(3, 52), (6, 45), (15, 41), (21, 40), (24, 45), (28, 40), (33, 41), (42, 45), (45, 52)], c[0])
    poly(d, [(28, 40), (33, 41), (42, 45), (45, 52), (31, 52)], c[1])
    d.line((9, 47, 12, 51), fill=c[1])
    d.line((21, 40, 24, 45), fill=c[2])
    d.line((28, 40, 24, 45), fill=c[2])


def ghutra(d, c=("#fbf6ea", "#dad2c3", "#aca292"), agal=True, right_over_left=True):
    poly(d, [(13, 16), (15, 9), (20, 6), (28, 6), (33, 9), (35, 16), (38, 30), (41, 43), (33, 45), (32, 30), (32, 17), (16, 17), (15, 30), (13, 45), (6, 43), (9, 30)], c[0])
    poly(d, [(32, 17), (35, 16), (38, 30), (41, 43), (33, 45), (32, 30)], c[1])
    d.line((12, 24, 9, 40), fill=c[1])
    d.line((36, 24, 38, 40), fill=c[2])
    d.line((16, 17, 32, 17), fill=c[2])
    if agal:
        d.rectangle((14, 10, 34, 11), fill="#17141a")
        d.rectangle((14, 13, 34, 14), fill="#17141a")
        d.line((16, 10, 24, 10), fill="#4a434c")


def isama(d, c=("#ece4d0", "#cbbfa8", "#a09379"), left=False):
    poly(d, [(11, 18), (12, 11), (17, 6), (25, 4), (32, 7), (36, 12), (36, 18), (30, 16), (17, 17)], c[0])
    poly(d, [(30, 6), (34, 9), (36, 12), (36, 18), (30, 16)], c[1])
    a, b = ((13, 14), (31, 8)) if not left else ((34, 14), (16, 8))
    d.line((*a, *b), fill=c[2])
    d.line((a[0], a[1] + 2, b[0], b[1] + 3), fill=c[1])
    d.line((16, 8, 28, 5), fill="#fbf4e2")
    # The hanging end shows which way the cloth was wound.
    if not left:
        poly(d, [(34, 15), (39, 17), (40, 29), (36, 31), (34, 24)], c[0])
        d.line((38, 19, 38, 28), fill=c[2])
    else:
        poly(d, [(13, 15), (8, 17), (7, 29), (11, 31), (13, 24)], c[0])
        d.line((9, 19, 9, 28), fill=c[2])


def shayla(d, c, trim=None):
    poly(d, [(3, 52), (5, 44), (10, 36), (10, 18), (14, 9), (21, 5), (28, 5), (34, 9), (38, 18), (38, 36), (43, 44), (45, 52)], c[0])
    poly(d, [(30, 5), (34, 9), (38, 18), (38, 36), (43, 44), (45, 52), (33, 52), (33, 40), (34, 24)], c[1])
    d.line((12, 18, 12, 34), fill=c[2])
    d.line((14, 10, 20, 7), fill=c[2])


def shayla_front(d, c, trim=None):
    poly(d, [(14, 13), (19, 10), (28, 10), (33, 13), (33, 17), (28, 14), (19, 14), (14, 18)], c[0])
    poly(d, [(12, 30), (15, 33), (20, 38), (27, 38), (32, 33), (35, 30), (36, 42), (24, 47), (11, 42)], c[0])
    poly(d, [(29, 37), (32, 33), (35, 30), (36, 42), (30, 45)], c[1])
    d.line((15, 40, 26, 46), fill=c[2])
    if trim:
        d.line((14, 17, 19, 13), fill=trim)
        d.line((19, 13, 28, 13), fill=trim)
        d.line((28, 13, 33, 16), fill=trim)


def burqa(d):
    """The stiff gilded mask worn by many older women on this coast."""
    gold, shade, lit = "#b98a3c", "#7e5a2d", "#e2bd68"
    poly(d, [(14, 19), (33, 19), (33, 22), (26, 23), (26, 33), (21, 33), (21, 23), (14, 22)], gold)
    d.line((14, 19, 33, 19), fill=lit)
    d.line((23, 20, 23, 33), fill=lit)
    d.line((25, 23, 25, 33), fill=shade)
    poly(d, [(15, 30), (21, 30), (26, 30), (32, 30), (30, 35), (17, 35)], gold)
    d.line((17, 35, 30, 35), fill=shade)
    d.line((15, 30, 21, 30), fill=lit)


def kohl(d, s):
    for x in (17, 27):
        d.line((x, 23, x + 4, 23), fill="#17141a")
    dots(d, [(16, 24), (32, 24)], "#17141a")


def tired(d, s):
    for x in (17, 27):
        d.line((x, 27, x + 4, 27), fill=s[1])


def hair_child(d, c):
    poly(d, [(13, 22), (13, 12), (17, 7), (25, 5), (32, 8), (35, 14), (34, 24), (32, 18), (27, 14), (18, 15), (15, 19)], c)


BG = {"land": ("#b98f62", "#a67c54"), "sea": ("#1d4550", "#163640"), "dusk": ("#8d5a58", "#6b4654"), "night": ("#2b3a55", "#222d45")}


def base(bg):
    im = Image.new("RGBA", (W, H), BG[bg][0])
    d = ImageDraw.Draw(im)
    for y in range(0, H, 2):
        if y > 26:
            d.line((0, y, W, y), fill=BG[bg][1])
    return im, d


def sea_line(im):
    d = ImageDraw.Draw(im)
    for y, c in ((46, "#7fb9b4"), (47, "#2a5c66"), (48, "#2a5c66"), (49, "#1d4550"), (50, "#1d4550"), (51, "#1d4550")):
        d.line((0, y, W, y), fill=c)
    for x in range(2, W, 9):
        d.line((x, 45, x + 4, 45), fill="#a9d3c8")
        d.line((x + 3, 49, x + 8, 49), fill="#3a7079")


def build():
    out = {}
    S = SKIN
    # Thani: young, slight moustache, white ghutra thrown back with a black agal.
    im, d = base("land"); kandura(d); head(d, S["tan"]); face(d, S["tan"], mood="calm")
    d.line((20, 31, 27, 31), fill="#6b4436"); ghutra(d); out["thani"] = im
    im, d = base("sea"); work_shirt(d, ("#c48a63", "#a06a4c", "#7d4e3b")); head(d, S["tan"]); face(d, S["tan"], mood="sad")
    d.line((20, 31, 27, 31), fill="#6b4436"); hair_child(d, "#241c20"); out["thani_sea"] = im
    # Saeed
    im, d = base("land"); kandura(d); head(d, S["brown"], True); hair_child(d, "#2d2322")
    face(d, S["brown"], young=True, mood="sad"); out["saeed"] = im
    im, d = base("land"); kandura(d); head(d, S["tan"], True); hair_child(d, "#3a2a24")
    face(d, S["tan"], young=True); out["mohammed"] = im
    im, d = base("land"); work_shirt(d, ("#c97a48", "#a65c38", "#7e4530")); poly(d, [(11, 40), (11, 12), (18, 5), (30, 5), (37, 13), (37, 40), (31, 42), (31, 20), (16, 20), (16, 42)], "#33231f")
    head(d, S["brown"], True); hair_child(d, "#33231f"); face(d, S["brown"], young=True); out["fatima"] = im
    # Khalfan: lean, sun-darkened, short beard. The wound cloth hangs on the wrong side.
    for name, bg, mood, closed in (("khalfan", "land", "calm", False), ("khalfan_soft", "land", "sad", True), ("khalfan_dusk", "dusk", "calm", False)):
        im, d = base(bg); kandura(d); head(d, S["deep"]); face(d, S["deep"], mood=mood, closed=closed, eye="#1f4a50")
        beard(d, "#2a2020", "#4a3831", full=False)
        d.rectangle((20, 33, 27, 33), fill="#6d3f35"); isama(d, left=True); out[name] = im
    # Salem: grey at the temples, hollow, kind.
    im, d = base("land"); kandura(d); head(d, S["brown"]); face(d, S["brown"], brow="#5b4a43", mood="sad", old=True)
    beard(d, "#5d4f49", "#8b7b70"); ghutra(d); out["salem"] = im
    # Juma: broad, laughing, open collar.
    def juma(bg, skin, work=False):
        im, d = base(bg)
        if skin != "drowned" and not work: kandura(d)
        else: work_shirt(d, ("#e4dac3", "#bdb199", "#8d816c") if bg != "sea" else ("#2f626b", "#234d56", "#183a43"))
        head(d, S[skin], wide=1); face(d, S[skin], mood="calm", brow="#2b2120")
        beard(d, "#2b2120" if skin != "drowned" else "#1f3d46", "#544039" if skin != "drowned" else "#3d6871")
        d.rectangle((19, 33, 28, 34), fill="#f0e2cb" if skin != "drowned" else "#8fb6b0")
        d.line((19, 35, 28, 35), fill="#5e3630" if skin != "drowned" else "#24464f")
        if skin != "drowned" and not work: ghutra(d)
        else: isama(d, ("#ece4d0", "#cbbfa8", "#a09379") if skin != "drowned" else ("#8fb3b0", "#64898b", "#42656b"))
        return im
    out["juma"] = juma("dusk", "brown")
    out["juma_work"] = juma("night", "brown", True)
    out["juma_sea"] = juma("sea", "drowned")
    # Obaid (file name bilal), Majid, the captain and a stranger, seen only in the water.
    for name, style in (("bilal", "stubble"), ("majid", "none"), ("captain", "full"), ("stranger", "full")):
        im, d = base("sea"); work_shirt(d, ("#3c6f76", "#2b565f", "#1c3f49")); head(d, S["drowned"]); face(d, S["drowned"], brow="#1f3d46", eye="#14303a", mood="sad", old=name in ("captain", "stranger"), young=name == "majid")
        if style == "full": beard(d, "#57787b" if name == "captain" else "#a7c2ba", "#7fa09f")
        if style == "stubble": beard(d, "#24464f", "#24464f", stubble=True)
        if name == "majid": hair_child(d, "#17313a")
        elif name == "stranger": poly(d, [(11, 17), (14, 7), (24, 4), (34, 7), (37, 17), (30, 13), (18, 13)], "#6d8f86"); d.line((11, 17, 37, 17), fill="#33565a")
        else: isama(d, ("#8fb3b0", "#64898b", "#42656b"))
        out[name] = im
    # The same two men with the colour still in them.
    im, d = base("land"); work_shirt(d, ("#e4dac3", "#bdb199", "#8d816c")); head(d, S["tan"], True); hair_child(d, "#2b2020"); face(d, S["tan"], young=True); out["majid_land"] = im
    im, d = base("land"); work_shirt(d, ("#e4dac3", "#bdb199", "#8d816c")); head(d, S["brown"]); face(d, S["brown"]); beard(d, "#33261f", "#33261f", stubble=True); isama(d); out["bilal_land"] = im
    # Alya: indigo cloth, level gaze.
    for name, bg in (("alya", "land"), ("alya_night", "night")):
        im, d = base(bg); c = ("#232128", "#17151b", "#4b4955") if bg == "land" else ("#16151f", "#0e0d15", "#474a63")
        shayla(d, c); head(d, S["tan"]); face(d, S["tan"], mood="calm", eye="#2b2030" if bg == "land" else "#8a5a1e")
        d.line((21, 33, 26, 33), fill="#8b4a45"); kohl(d, S["tan"]); shayla_front(d, c); out[name] = im
    im, d = base("land"); c = ("#26221f", "#191614", "#514a45"); shayla(d, c); head(d, S["brown"], wide=1); face(d, S["brown"], mood="sad")
    d.line((21, 33, 26, 33), fill="#7d3f3a"); tired(d, S["brown"]); shayla_front(d, c); out["maryam"] = im
    im, d = base("land"); c = ("#2e2a30", "#211e24", "#514a55"); shayla(d, c); head(d, S["tan"]); face(d, S["tan"], brow="#8b8078", mood="sad", old=True); burqa(d); shayla_front(d, c); out["umm_majid"] = im
    # Hamad, Matar (file name obaid), Yousef.
    im, d = base("land"); kandura(d); head(d, S["tan"]); face(d, S["tan"], brow="#d9cfc0", mood="stern", old=True); beard(d, "#e4dccd", "#bdb2a2"); ghutra(d); out["hamad"] = im
    im, d = base("land"); kandura(d); head(d, S["deep"], wide=1); face(d, S["deep"], mood="calm", old=True); beard(d, "#7a6a5f", "#a4958a", full=False); ghutra(d); out["obaid"] = im
    im, d = base("land"); kandura(d); head(d, S["brown"]); face(d, S["brown"], mood="sad", brow="#2b2120")
    d.rectangle((19, 30, 28, 31), fill="#2b2120"); d.line((18, 32, 18, 33), fill="#2b2120"); d.line((29, 32, 29, 33), fill="#2b2120"); ghutra(d); out["yousef"] = im
    # Sultan went out at twenty-six, and is twenty-six.
    im, d = base("sea"); work_shirt(d, ("#3c6f76", "#2b565f", "#1c3f49")); head(d, S["drowned"]); face(d, S["drowned"], brow="#1f3d46", eye="#14303a", mood="sad")
    d.line((20, 31, 27, 31), fill="#24464f"); isama(d, ("#8fb3b0", "#64898b", "#42656b")); out["sultan"] = im
    im, d = base("land"); work_shirt(d, ("#e4dac3", "#bdb199", "#8d816c")); head(d, S["tan"]); face(d, S["tan"])
    d.line((20, 31, 27, 31), fill="#6b4436"); isama(d); out["sultan_land"] = im
    # The boy on the last post.
    im, d = base("sea"); work_shirt(d, ("#3c6f76", "#2b565f", "#1c3f49")); head(d, S["drowned"], True); hair_child(d, "#17313a"); face(d, S["drowned"], young=True, eye="#14303a"); out["rashid"] = im
    return out


def main():
    folder = ROOT / "assets/portraits"
    folder.mkdir(exist_ok=True)
    images = build()
    for name, im in images.items():
        d = ImageDraw.Draw(im)
        d.rectangle((0, 0, W - 1, H - 1), outline="#5c4236")
        if name in ("captain", "stranger"):
            d.rectangle((20, 33, 27, 33), fill="#34565f"); d.rectangle((20, 34, 27, 34), fill="#7fa09f")
        im.save(folder / f"{name}.png", optimize=True)
    return images


if __name__ == "__main__":
    main()
