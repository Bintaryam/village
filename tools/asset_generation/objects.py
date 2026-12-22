"""Original sprites. Shape lines use the same ground plane and lit diagonal."""
from PIL import Image, ImageDraw

from pixels import box, canvas, contact_shadow, export, line, polygon

CLOTH = "#ddd9c8"
LIGHT_CLOTH = "#fff2d9"
MID_CLOTH = "#c9c6ba"
SHADE_CLOTH = "#a59f93"
HEM = "#858279"
SKIN = "#bc825c"
SKIN_SHADOW = "#905e47"
AGAL = "#433c37"


def player_sheet():
    sheet = canvas(64, 96)
    for direction in range(4):
        for frame in range(4):
            sprite = canvas(16, 24)
            draw = ImageDraw.Draw(sprite)
            profile = direction in (1, 2)
            back = direction == 3
            bob = 1 if frame == 2 else 0
            stride = (0, -1, 0, 1)[frame]
            if profile:
                polygon(draw, [(6, 7+bob), (9, 7+bob), (11, 11+bob), (11, 19), (12, 21), (4, 21), (5, 17), (5, 10+bob)], CLOTH)
                polygon(draw, [(8, 9+bob), (10, 10+bob), (11, 19), (12, 21), (9, 21), (8, 16)], MID_CLOTH)
                line(draw, [(5, 11+bob), (5, 17), (4, 20)], LIGHT_CLOTH)
                box(draw, (5+stride, 21, 3, 2 if frame in (0, 3) else 3), "#664b3a")
                box(draw, (8-stride, 21, 3, 2 if frame in (0, 1) else 3), "#86614b")
                box(draw, (6-stride, 11+bob, 2, 5), LIGHT_CLOTH)
                box(draw, (6-stride, 16+bob, 2, 2), SKIN)
                polygon(draw, [(4, 5+bob), (5, 2+bob), (8, 1+bob), (11, 2+bob), (12, 4+bob), (12, 9+bob), (11, 12+bob), (9, 10+bob), (9, 6+bob), (6, 6+bob), (6, 8+bob), (4, 8+bob)], CLOTH)
                box(draw, (4, 6+bob, 4, 3), SKIN)
                box(draw, (5, 8+bob, 3, 1), SKIN_SHADOW)
                box(draw, (5, 6+bob, 1, 1), AGAL)
                line(draw, [(5, 3+bob), (6, 2+bob), (9, 2+bob), (11, 3+bob)], LIGHT_CLOTH)
                line(draw, [(4, 4+bob), (6, 3+bob), (9, 3+bob), (11, 4+bob)], AGAL)
                line(draw, [(10, 5+bob), (10, 8+bob), (11, 10+bob)], SHADE_CLOTH)
                if direction == 2:
                    sprite = sprite.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            else:
                box(draw, (4, 21, 3, 3 if frame in (0, 1) else 2), "#785744")
                box(draw, (9, 21, 3, 3 if frame in (0, 3) else 2), "#634c3c")
                polygon(draw, [(5, 7+bob), (10, 7+bob), (12, 10+bob), (12, 16), (13, 21), (3, 21), (4, 16), (4, 10+bob)], CLOTH)
                polygon(draw, [(9, 11+bob), (11, 12+bob), (11, 17), (12, 20), (9, 21), (8, 18)], MID_CLOTH)
                line(draw, [(5, 10+bob), (5, 16), (4, 20)], LIGHT_CLOTH)
                line(draw, [(4, 21), (11, 21)], HEM)
                box(draw, (3, 10+bob, 2, 5+stride), LIGHT_CLOTH)
                box(draw, (11, 10+bob, 2, 5-stride), MID_CLOTH)
                box(draw, (3, 15+bob+stride, 2, 2), SKIN)
                box(draw, (11, 15+bob-stride, 2, 2), SKIN_SHADOW)
                polygon(draw, [(4, 3+bob), (6, 1+bob), (9, 1+bob), (11, 2+bob), (12, 4+bob), (12, 8+bob), (11, 10+bob), (4, 10+bob), (3, 8+bob)], CLOTH)
                line(draw, [(4, 3+bob), (6, 2+bob), (9, 2+bob), (11, 3+bob)], LIGHT_CLOTH)
                line(draw, [(4, 4+bob), (6, 3+bob), (9, 3+bob), (11, 4+bob)], AGAL)
                if back:
                    polygon(draw, [(5, 5+bob), (10, 5+bob), (11, 10+bob), (9, 12+bob), (4, 11+bob)], LIGHT_CLOTH)
                    line(draw, [(9, 5+bob), (9, 9+bob), (8, 11+bob)], MID_CLOTH)
                    line(draw, [(11, 5+bob), (11, 9+bob), (10, 11+bob)], SHADE_CLOTH)
                else:
                    box(draw, (5, 5+bob, 6, 4), SKIN)
                    box(draw, (6, 8+bob, 4, 1), SKIN_SHADOW)
                    box(draw, (6, 6+bob, 1, 1), AGAL)
                    box(draw, (9, 6+bob, 1, 1), AGAL)
                    line(draw, [(8, 10+bob), (8, 15+bob)], LIGHT_CLOTH)
                    draw.point((8, 13+bob), fill=SHADE_CLOTH)
            sheet.alpha_composite(sprite, (frame * 16, direction * 24))
    return export(sheet, "sprites", "player")


def palm(frame, variant):
    image = canvas(56, 62)
    draw = ImageDraw.Draw(image)
    bend = (0, 3, -3)[variant]
    cx = 27 + bend
    polygon(draw, [(25, 61), (30, 61), (30, 54), (28, 39), (cx+3, 24), (cx+2, 17), (cx-3, 17), (cx-3, 27), (24, 40)], "#8a6d4e")
    line(draw, [(25, 59), (25, 43), (cx-3, 29), (cx-2, 19)], "#b18c5c", 2)
    line(draw, [(29, 59), (28, 43), (cx+2, 29), (cx+2, 19)], "#654f3a")
    for y in range(25, 60, 3):
        x = 25 + round(bend * (60-y) / 35)
        line(draw, [(x, y), (x+3, y+1)], "#73563f")
        draw.point((x, y-1), fill="#c69e69")
    fronds = [
        ((-24, 7), (-16, -5), 4, 0),
        ((-19, -10), (-10, -13), 5, 1),
        ((-5, -17), (-5, -10), 4, 1),
        ((14, -16), (9, -12), 4, 1),
        ((25, 0), (15, -9), 4, 0),
        ((22, 15), (16, 2), 5, 2),
        ((9, 18), (11, 5), 5, 2),
        ((-10, 18), (-11, 3), 5, 0),
        ((-20, 18), (-15, 4), 5, 1),
    ]
    cy = 18
    sway = (0, 1, 0, -1)[frame]
    palettes = (
        ("#536b51", "#6a8158", "#879765"),
        ("#637953", "#819263", "#a3a972"),
        ("#455e4c", "#5c7552", "#78875b"),
    )
    for index, (end, elbow, depth, tone) in enumerate(fronds):
        ex, ey = cx + end[0] + sway, cy + end[1] + (sway if index % 2 else 0)
        ax, ay = cx + elbow[0], cy + elbow[1]
        dark, base, highlight = palettes[tone]
        points = [(cx, cy), (ax, ay), (ex, ey), (ex + (1 if ex < cx else -1), ey+1), (ax, ay+depth), (cx, cy+2)]
        polygon(draw, points, dark)
        polygon(draw, [(cx, cy), (ax, ay), (ex, ey), (ax, ay+depth-2)], base)
        line(draw, [(cx, cy), (ax, ay), (ex, ey)], highlight)
        if abs(ex - cx) >= 10:
            for a in (0.29, 0.47, 0.64, 0.82):
                px = round(cx + (ax-cx)*a*1.52) if a < .65 else round(ax + (ex-ax)*(a-.65)*2.9)
                py = round(cy + (ay-cy)*a*1.52) if a < .65 else round(ay + (ey-ay)*(a-.65)*2.9)
                line(draw, [(px, py+1), (px+(1 if ex > cx else -1), py+depth-1)], dark)
    polygon(draw, [(cx-4, cy+2), (cx+3, cy+1), (cx+5, cy+4), (cx+1, cy+7), (cx-2, cy+5)], "#617350")
    for x, y in ((cx+1, cy+4), (cx+2, cy+5), (cx-2, cy+5), (cx-3, cy+6)):
        draw.point((x, y), fill="#a9834e")
    return image


def dhow(frame, small=False):
    width = 72 if small else 106
    height = 43 if small else 79
    image = canvas(width, height)
    draw = ImageDraw.Draw(image)
    x0 = (width - 2)
    y = height - 20 + (0, 1, 0, -1)[frame]
    hull = [(3, y), (13, y+4), (24, y+4), (x0-15, y+5), (x0-5, y-2), (x0, y-11), (x0-2, y+1), (x0-10, y+12), (x0-20, y+16), (26, y+15), (13, y+11)]
    contact_shadow(draw, width//2, height-3, width-9, 6, "#4c8d84")
    polygon(draw, hull, "#483d33")
    polygon(draw, [(7, y+2), (25, y+7), (x0-18, y+7), (x0-5, y), (x0-9, y+8), (x0-21, y+13), (23, y+13), (13, y+9)], "#73513c")
    polygon(draw, [(12, y+1), (24, y-4), (x0-21, y-3), (x0-8, y), (x0-18, y+6), (22, y+6)], "#604735")
    polygon(draw, [(18, y+1), (26, y-2), (x0-21, y-1), (x0-14, y+1), (x0-23, y+4), (22, y+4)], "#a37650")
    line(draw, [(3, y), (14, y+4), (24, y+6), (x0-19, y+7), (x0-5, y), (x0, y-10)], "#c09464")
    line(draw, [(14, y+8), (25, y+11), (x0-20, y+11), (x0-10, y+7)], "#916747")
    line(draw, [(27, y+13), (x0-21, y+14), (x0-13, y+11)], "#573e33")
    for x in range(25, x0-15, 10):
        line(draw, [(x, y-2), (x-1, y+3)], "#614b3a", 2)
        draw.point((x+1, y-2), fill="#bd9568")
    mast = width//2 + 2
    top = y-28 if small else y-48
    line(draw, [(mast, y+2), (mast+4, top)], "#73513c", 2)
    line(draw, [(mast+1, y-1), (mast+4, top+3)], "#ae8057")
    line(draw, [(mast+4, top+2), (13, y+1)], "#ac9470")
    line(draw, [(mast+4, top+2), (x0-7, y-1)], "#a78d6c")
    yard = [(mast-29 if not small else mast-21, top+19), (mast+27 if not small else mast+16, top-3)]
    if not small:
        tail = (mast-26, top+32+frame % 2)
        polygon(draw, [yard[0], yard[1], (mast+20, top+16), (mast+8, top+26), tail], "#c8b495")
        polygon(draw, [yard[0], yard[1], (mast+13, top+14), (mast-1, top+24), tail], "#e4d0a4")
        line(draw, [(mast-9, top+11), (mast-13, top+21), (mast-17, top+30)], "#cdb68e")
        line(draw, [(mast+10, top+3), (mast+6, top+13), (mast, top+23)], "#cdb68e")
        line(draw, [tail, (mast-4, top+29), (mast+8, top+26)], "#eee0ba")
    else:
        line(draw, yard, "#e0c99d", 3)
        for step in range(1, 6):
            x = yard[0][0] + (yard[1][0] - yard[0][0]) * step // 6
            yy = yard[0][1] + (yard[1][1] - yard[0][1]) * step // 6
            draw.point((x, yy), fill="#87694f")
    line(draw, yard, "#805b47")
    return image


def pottery(tone="clay", tall=False):
    image = canvas(13, 19)
    draw = ImageDraw.Draw(image)
    base, lit, dark = {
        "clay": ("#a3644c", "#c99064", "#754e40"),
        "glaze": ("#648272", "#94a88b", "#496458"),
        "sand": ("#b68e62", "#d9b484", "#816048"),
    }[tone]
    neck = 3 if tall else 7
    contact_shadow(draw, 7, 17, 11, 3, "#896b53")
    polygon(draw, [(4, neck), (9, neck), (9, neck+3), (11, 12), (11, 15), (9, 17), (4, 17), (2, 15), (2, 12), (4, neck+3)], base)
    line(draw, [(3, 14), (3, 12), (5, neck+3), (5, neck)], lit)
    line(draw, [(9, neck+2), (10, 13), (10, 15), (8, 17)], dark)
    box(draw, (4, neck, 6, 2), dark)
    box(draw, (4, neck, 5, 1), lit)
    line(draw, [(3, 13), (9, 13)], lit)
    return image


def basket():
    image = canvas(18, 14)
    draw = ImageDraw.Draw(image)
    contact_shadow(draw, 10, 12, 15, 3, "#9c7b55")
    draw.ellipse((2, 2, 15, 11), fill="#997343")
    box(draw, (3, 7, 12, 4), "#ad8651")
    draw.ellipse((2, 1, 15, 8), fill="#ccaa69")
    draw.ellipse((4, 3, 13, 7), fill="#796345")
    for x in range(4, 15, 2):
        draw.point((x, 9), fill="#dac089")
        draw.point((x+1, 10), fill="#725a3d")
    return image


def chest():
    image = canvas(25, 17)
    draw = ImageDraw.Draw(image)
    contact_shadow(draw, 13, 15, 23, 4, "#967451")
    box(draw, (2, 3, 21, 11), "#79523f")
    box(draw, (2, 2, 21, 5), "#a97950")
    box(draw, (3, 2, 18, 1), "#c69662")
    box(draw, (2, 12, 21, 2), "#583e33")
    box(draw, (2, 7, 21, 1), "#583e33")
    for x in (5, 19):
        box(draw, (x, 3, 2, 9), "#674738")
        box(draw, (x, 4, 1, 7), "#c7995f")
    box(draw, (11, 7, 3, 4), "#bf965d")
    draw.point((12, 9), fill="#5d493b")
    box(draw, (4, 14, 3, 1), "#694c3b")
    box(draw, (18, 14, 3, 1), "#694c3b")
    return image


def sack():
    image = canvas(20, 16)
    draw = ImageDraw.Draw(image)
    contact_shadow(draw, 10, 14, 17, 3, "#9c7b58")
    polygon(draw, [(6, 4), (4, 2), (7, 1), (12, 1), (14, 2), (12, 4), (16, 8), (16, 12), (13, 14), (6, 14), (3, 11), (3, 8)], "#b3946c")
    polygon(draw, [(6, 5), (11, 4), (13, 9), (11, 12), (6, 13), (4, 10)], "#c9ae81")
    line(draw, [(6, 5), (12, 5)], "#7c644e")
    line(draw, [(6, 7), (5, 9), (5, 11)], "#dcc49a")
    line(draw, [(14, 8), (14, 10), (12, 13)], "#9f805d")
    return image


def rope():
    image = canvas(21, 13)
    draw = ImageDraw.Draw(image)
    draw.ellipse((2, 2, 17, 11), fill="#a08055")
    draw.ellipse((2, 1, 16, 9), outline="#dbbb82")
    draw.ellipse((4, 3, 14, 8), outline="#ccaa72")
    draw.ellipse((6, 4, 11, 7), fill="#886946")
    line(draw, [(12, 7), (13, 9), (17, 9), (19, 11)], "#e0c286")
    return image


def net():
    image = canvas(39, 25)
    draw = ImageDraw.Draw(image)
    polygon(draw, [(2, 17), (12, 5), (30, 2), (35, 8), (37, 18), (23, 21), (9, 21)], "#b49b67")
    for x in range(8, 35, 4):
        line(draw, [(x, 10-max(0, (x-9)//4)), (x-4, 17), (x-2, 20)], "#d1bc8a")
    for y in range(8, 21, 4):
        line(draw, [(max(3, 15-(y-8)), y+2), (34, y-2)], "#cbb483")
    line(draw, [(2, 17), (12, 5), (30, 2), (35, 8), (37, 18), (23, 21), (9, 21), (2, 17)], "#9b8159")
    return image


def brazier():
    image = canvas(25, 20)
    draw = ImageDraw.Draw(image)
    contact_shadow(draw, 13, 16, 24, 6, "#9b795a")
    draw.ellipse((2, 5, 22, 17), fill="#916f57")
    draw.ellipse((3, 4, 20, 14), fill="#c4a47a")
    draw.ellipse((6, 6, 18, 12), fill="#634d40")
    line(draw, [(8, 10), (13, 7), (16, 10)], "#9f6650")
    line(draw, [(11, 8), (13, 9), (15, 7)], "#cf8e5f")
    draw.point((14, 8), fill="#eee1ad")
    return image


def dallah():
    image = canvas(13, 16)
    draw = ImageDraw.Draw(image)
    contact_shadow(draw, 7, 14, 9, 3, "#a1835e")
    polygon(draw, [(5, 6), (8, 6), (8, 9), (10, 11), (9, 14), (4, 14), (3, 12), (4, 10)], "#aa8055")
    line(draw, [(4, 10), (4, 12), (6, 13)], "#e8c184")
    line(draw, [(8, 7), (10, 7), (11, 9), (10, 11)], "#8a6045")
    line(draw, [(4, 9), (2, 7), (1, 5)], "#b98d5a", 2)
    box(draw, (5, 5, 4, 2), "#d4ad70")
    box(draw, (6, 2, 1, 3), "#e8c185")
    return image


def donkey():
    image = canvas(37, 29)
    draw = ImageDraw.Draw(image)
    contact_shadow(draw, 20, 24, 30, 6, "#ae8a63")
    line(draw, [(29, 13), (33, 15), (33, 20)], "#6c5951")
    line(draw, [(33, 19), (32, 22)], "#51463f", 2)
    for x, y in ((12, 19), (25, 18), (16, 20), (28, 20)):
        box(draw, (x, y, 3, 6), "#69594d")
        box(draw, (x, y+5, 3, 1), "#493e38")
    polygon(draw, [(10, 12), (16, 10), (26, 11), (30, 14), (29, 19), (26, 21), (15, 21), (11, 18)], "#8e7b6a")
    polygon(draw, [(13, 13), (17, 11), (26, 12), (29, 14), (26, 16), (16, 17)], "#a0927f")
    polygon(draw, [(10, 6), (14, 8), (15, 14), (11, 19), (7, 18), (5, 15), (5, 11)], "#9d8b7a")
    polygon(draw, [(6, 3), (8, 1), (10, 6), (9, 10), (7, 9)], "#9d8b7a")
    polygon(draw, [(11, 7), (12, 1), (14, 1), (14, 7), (13, 9)], "#8d7c6b")
    box(draw, (7, 5, 1, 3), "#c2aba0")
    box(draw, (12, 3, 1, 4), "#b39a8c")
    box(draw, (6, 11, 1, 1), "#443930")
    box(draw, (5, 15, 5, 2), "#b8a593")
    line(draw, [(12, 8), (14, 9), (15, 11)], "#62534b", 2)
    return image


def exports():
    player_sheet()
    paths = {}
    for key, art in {
        "jar_clay": pottery(), "jar_glaze": pottery("glaze", True),
        "jar_sand": pottery("sand", True), "basket": basket(),
        "chest": chest(), "sack": sack(), "rope": rope(), "net": net(),
        "brazier": brazier(), "dallah": dallah(),
    }.items():
        paths[key] = export(art, "furniture", key)
    paths["donkey"] = export(donkey(), "environment", "donkey")
    for variant in range(3):
        paths[f"palm{variant}"] = [export(palm(frame, variant), "environment", f"palm_{variant}_{frame}") for frame in range(4)]
    for key in ("dhow", "launch"):
        paths[key] = [export(dhow(frame, key == "launch"), "environment", f"{key}_{frame}") for frame in range(4)]
    return paths
