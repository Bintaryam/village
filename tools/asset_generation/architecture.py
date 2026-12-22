"""Reusable plaster walls, timber doors, roof volumes, and coastal structures."""
from random import Random

from PIL import ImageDraw

from pixels import SEED, STONE, box, canvas, contact_shadow, line, polygon, worn_plaster


def doorway(draw, center, bottom, width=18, height=23, tone="ivory"):
    """South wall elevation of a threshold and open timber leaf."""
    top, _, mid, dark, edge = STONE[tone]
    x = center - width // 2
    y = bottom - height
    box(draw, (x-3, y-2, width+6, height+1), dark)
    box(draw, (x-3, y-2, width+5, 2), top)
    box(draw, (x-3, y, 2, height-1), mid)
    box(draw, (x+width, y, 2, height-1), edge)
    box(draw, (x, y, width, height), "#57453a")
    box(draw, (x+2, y+2, width-3, height-3), "#6c5140")
    polygon(draw, [(x, y), (x+7, y+3), (x+7, bottom-4), (x, bottom-1)], "#81553c")
    line(draw, [(x+2, y+2), (x+2, bottom-3)], "#ae794d")
    line(draw, [(x+5, y+3), (x+5, bottom-5)], "#6a4838")
    line(draw, [(x, y+6), (x+6, y+7)], "#b18357")
    line(draw, [(x, bottom-9), (x+6, bottom-8)], "#684536")
    draw.point((x+5, bottom-10), fill="#d3a76d")
    box(draw, (x+7, bottom-3, width-7, 2), "#987352")
    box(draw, (x+7, bottom-1, width-7, 1), "#d0a774")


def roof(image, x, y, width, depth, face, tone, seed, reed=False):
    """Flat room roof and south wall. Bottom edge is the plan footprint."""
    top, base, mid, dark, edge = STONE[tone]
    draw = ImageDraw.Draw(image)
    box(draw, (x, y, width, depth), mid)
    box(draw, (x+2, y+2, width-4, depth-4), "#af875d" if reed else "#c6a479")
    box(draw, (x+4, y+4, width-8, depth-8), "#c6a878")
    rng = Random(seed)
    if reed:
        for yy in range(y+4, y+depth-2, 2):
            line(draw, [(x+4, yy), (x+width-4, yy)], rng.choice(("#b39062", "#cbb084", "#ae8d60")))
        for xx in range(x+8, x+width-6, 9):
            line(draw, [(xx, y+4), (xx, y+depth-3)], "#ae8d60")
    else:
        for _ in range(width * depth // 33):
            xx = rng.randrange(x+4, x+width-4)
            yy = rng.randrange(y+4, y+depth-3)
            box(draw, (xx, yy, min(3, x+width-4-xx), 1), rng.choice(("#bc9a71", "#cdae82", "#d1ad7d")))
    box(draw, (x, y+depth-2, width, 3), top)
    box(draw, (x, y, width, 2), top)
    box(draw, (x, y+1, 3, depth-1), base)
    box(draw, (x+width-3, y+1, 3, depth-1), dark)
    worn_plaster(image, (x, y+depth+1, width, face-1), tone, seed+5)
    box(draw, (x, y+depth+1, 2, face-2), top)
    box(draw, (x+width-2, y+depth+1, 2, face-1), dark)
    for xx in range(x+8, x+width-5, 13):
        box(draw, (xx, y+depth+4, 3, 2), "#9b7759")
        box(draw, (xx-1, y+depth+4, 1, 1), "#c99f74")


def slitted_window(draw, x, y, size=5):
    box(draw, (x-2, y-1, size+4, 9), "#bd986f")
    box(draw, (x-2, y-2, size+4, 1), "#ecd0a1")
    box(draw, (x, y, size, 6), "#755644")
    box(draw, (x+1, y, size-2, 5), "#54443a")
    box(draw, (x+size//2, y+1, 1, 5), "#997556")
    box(draw, (x-2, y+7, size+4, 1), "#dcb787")


def exterior(width, depth, tone, gate, style, seed):
    """A furnished compound shell. The gate is offset from the courtyard's centre."""
    height = depth + 24
    image = canvas(width, height)
    draw = ImageDraw.Draw(image)
    top, base, mid, dark, edge = STONE[tone]
    box(draw, (3, 26, width-6, depth-26), "#c6a375")
    courtyard = ("#d5b582", "#d9b88b", "#cba97c")[style % 3]
    box(draw, (9, 39, width-18, depth-33), courtyard)
    polygon(draw, [(7, 42), (width-6, 42), (width-7, 62), (width-28, 62),
                   (width-31, 51), (25, 52), (19, depth+4), (7, depth+4)], "#bda17a")
    polygon(draw, [(width-15, 42), (width-6, 40), (width-4, depth+4),
                   (width-17, depth+4), (width-18, 70)], "#b99067")
    rng = Random(seed+3)
    for _ in range(width * (depth-46)//52):
        xx, yy = rng.randrange(10, width-13), rng.randrange(48, depth+2)
        box(draw, (xx, yy, rng.choice((1, 2, 2, 3)), 1), rng.choice((courtyard, "#c8aa7d", "#dbbe92")))
    box(draw, (0, 23, 8, depth-25), mid)
    box(draw, (0, 23, 3, depth-25), top)
    box(draw, (width-8, 23, 8, depth-25), dark)
    box(draw, (width-8, 23, 3, depth-25), base)
    split = width * (5 if style in (0, 3, 5) else 4) // 8
    main_x = 2 if style in (0, 2, 4, 6) else width - split
    roof(image, main_x, 7 if style % 2 else 10, split-2, 22+style%3*4, 17, tone, seed)
    side_x = split-1 if main_x == 2 else 3
    roof(image, side_x, 17, width-split-2, 17+style%3*2, 13, tone, seed+13, style in (0, 3, 4))
    if style in (0, 2, 4, 5):
        wing_x = 5 if gate > width//2 else width-32
        roof(image, wing_x, 47, 27, depth-55, 17, tone, seed+17, style == 2)
    else:
        wing_x = width-34 if gate < width//2 else 6
        roof(image, wing_x, 42, 28, depth-53, 14, tone, seed+21, True)
    if style in (0, 1, 5):
        slitted_window(draw, main_x+8, 34+style%3*3)
        slitted_window(draw, main_x+22, 34+style%3*3)
    if style in (1, 3, 6):
        xx = width-42
        polygon(draw, [(xx, 55), (xx+18, 55), (xx+24, 63), (xx+24, 65), (xx+5, 65)], "#b59b6d")
        for yy in range(56, 66, 2):
            line(draw, [(xx+3, yy), (xx+20, yy)], "#d0b586")
    else:
        xx = 37 if gate > width//2 else width-39
        contact_shadow(draw, xx, 65, 13, 5, "#ad8b64")
        box(draw, (xx-3, 60, 6, 6), "#9a654b")
        box(draw, (xx-3, 60, 5, 1), "#cc9368")
    # Interior silhouettes remain legible from the street camera.
    jar_x = width-18 if wing_x < width//2 else 20
    jar_y = depth-11
    for index, colour in enumerate(("#a66e52", "#ad8660", "#748170")):
        xx = jar_x-5+4*index
        yy = jar_y+index%2*3
        box(draw, (xx, yy, 5, 5), colour)
        box(draw, (xx-1, yy+1, 7, 3), colour)
        box(draw, (xx, yy, 3, 1), "#cb9e71")
        box(draw, (xx+4, yy+2, 1, 3), "#87654d")
    if style in (1, 3, 5):
        xx = width//2-10
        yy = depth-16
        box(draw, (xx+2, yy+2, 24, 10), "#bb986c")
        box(draw, (xx, yy, 24, 10), "#c6a477")
        for i in (0, 2, 7, 9):
            box(draw, (xx, yy+i, 24, 1), "#ad8a63" if i % 2 == 0 else "#d3b185")
    lower = height-1
    worn_plaster(image, (0, lower-18, width, 19), tone, seed+7)
    box(draw, (0, lower-20, width, 4), top)
    box(draw, (0, lower-17, 2, 14), base)
    box(draw, (width-2, lower-17, 2, 16), dark)
    if style in (0, 3, 6):
        for xx in (13, width-18):
            slitted_window(draw, xx, lower-14, 4)
    doorway(draw, gate, lower+1, 17, 22, tone)
    return image


def wall_strip(width, tone, height=11, gate=None, seed=SEED):
    image = canvas(width, height)
    draw = ImageDraw.Draw(image)
    worn_plaster(image, (0, 2, width, height-2), tone, seed)
    box(draw, (0, 0, width, 2), STONE[tone][0])
    if gate is not None:
        box(draw, (gate-9, 0, 18, height), (0, 0, 0, 0))
        box(draw, (gate-9, 0, 2, height-2), STONE[tone][3])
        box(draw, (gate+7, 0, 2, height-2), STONE[tone][0])
    return image


def well():
    image = canvas(42, 34)
    draw = ImageDraw.Draw(image)
    contact_shadow(draw, 23, 29, 35, 9, "#b18e68")
    draw.ellipse((5, 13, 36, 29), fill="#997352")
    box(draw, (5, 16, 32, 6), "#ad875f")
    draw.ellipse((5, 8, 36, 24), fill="#d4b287")
    draw.ellipse((9, 11, 32, 21), fill="#6b5542")
    draw.ellipse((11, 13, 30, 20), fill="#5e6050")
    line(draw, [(13, 17), (22, 16), (27, 17)], "#8e9473")
    for x in range(7, 35, 5):
        yy = 23 + (2 if 13 < x < 28 else 0)
        line(draw, [(x, yy), (x, yy+3)], "#8c6b51")
        draw.point((x+1, yy-2), fill="#efd0a4")
    box(draw, (7, 3, 3, 19), "#7e5b43")
    box(draw, (32, 3, 3, 19), "#75543e")
    box(draw, (7, 3, 1, 18), "#b7895e")
    box(draw, (32, 3, 1, 18), "#b7895e")
    box(draw, (6, 2, 30, 3), "#805a42")
    box(draw, (6, 2, 29, 1), "#b9895e")
    line(draw, [(21, 5), (21, 16)], "#c4a473")
    box(draw, (18, 15, 6, 4), "#b1905e")
    box(draw, (19, 15, 4, 1), "#6d5740")
    return image


def buri():
    image = canvas(68, 105)
    draw = ImageDraw.Draw(image)
    tone = "sand"
    top, base, mid, dark, edge = STONE[tone]
    polygon(draw, [(5, 100), (26, 104), (65, 100), (65, 94), (45, 90)], "#a98562")
    roof(image, 8, 56, 49, 17, 25, tone, SEED+70)
    roof(image, 16, 10, 31, 17, 55, tone, SEED+71)
    for x in (15, 26, 37, 45):
        box(draw, (x, 5, 5, 13), base)
        box(draw, (x, 5, 5, 2), top)
        box(draw, (x+3, 8, 2, 10), dark)
    for y in (34, 56):
        slitted_window(draw, 22, y, 3)
        slitted_window(draw, 37, y+1, 3)
    box(draw, (17, 67, 30, 2), top)
    doorway(draw, 33, 97, 13, 18, tone)
    return image


def mosque():
    image = canvas(126, 90)
    draw = ImageDraw.Draw(image)
    tone = "chalk"
    roof(image, 6, 36, 93, 18, 26, tone, SEED+55)
    box(draw, (6, 32, 94, 5), "#e5c9a0")
    box(draw, (6, 32, 94, 1), "#f5e2bb")
    for x in (17, 77, 88):
        slitted_window(draw, x, 63, 4)
    doorway(draw, 49, 80, 17, 26, tone)
    box(draw, (7, 80, 91, 3), "#ae8d73")
    box(draw, (30, 83, 40, 2), "#ecd1a7")
    box(draw, (32, 85, 36, 2), "#c9a789")
    worn_plaster(image, (98, 20, 17, 65), tone, SEED+51)
    box(draw, (98, 20, 2, 63), "#f3dcb5")
    box(draw, (113, 20, 3, 63), "#b6957b")
    box(draw, (94, 16, 26, 5), "#d2b291")
    box(draw, (94, 15, 26, 2), "#f3dcb5")
    box(draw, (97, 4, 20, 6), "#e0c39b")
    box(draw, (97, 4, 20, 2), "#f7e0b8")
    for x in (98, 105, 114):
        box(draw, (x, 8, 3, 8), "#e8cc9f")
    box(draw, (101, 10, 4, 5), "#82664f")
    box(draw, (109, 10, 4, 5), "#82664f")
    slitted_window(draw, 104, 56, 3)
    return image


def stall(width, fabric):
    image = canvas(width, 49)
    draw = ImageDraw.Draw(image)
    canvas_top, canvas_shadow, stripe = fabric
    box(draw, (3, 14, 3, 32), "#806044")
    box(draw, (width-7, 14, 3, 32), "#785742")
    box(draw, (6, 33, width-14, 7), "#916a49")
    box(draw, (6, 33, width-14, 2), "#be9364")
    box(draw, (7, 41, 2, 5), "#71533f")
    box(draw, (width-11, 41, 2, 5), "#71533f")
    polygon(draw, [(6, 4), (width-10, 2), (width-3, 18), (0, 20)], canvas_top)
    polygon(draw, [(0, 17), (width-3, 16), (width-2, 23), (width-7, 24), (width-15, 23), (20, 25), (4, 24), (0, 23)], canvas_shadow)
    for x in range(9, width-10, 10):
        line(draw, [(x, 5-x//28), (x-2, 15), (x-2, 22)], stripe)
    line(draw, [(2, 17), (width-4, 16)], stripe)
    return image
