"""Build the original sprite library and the authored village and interiors."""
import json
from math import sin
from random import Random

from PIL import ImageDraw

from architecture import buri, exterior, mosque, stall, well
from interiors import build_interiors
from objects import exports
from pixels import BARE, ROOT, SEED, box, canvas, contact_shadow, export, line, polygon, texture

WORLD_SIZE = (896, 656)

# x, y, width, depth, gate position relative to x, render style, material.
HOUSES = {
    "merchant": (431, 202, 141, 104, 77, 0, "chalk"),
    "pearl": (591, 259, 118, 105, 52, 1, "ivory"),
    "weaver": (286, 245, 119, 104, 53, 2, "rose"),
    "fisher": (424, 390, 129, 99, 85, 3, "ivory"),
    "clay": (260, 415, 124, 108, 79, 4, "sand"),
    "dates": (263, 109, 123, 84, 72, 5, "ivory"),
    "guest": (406, 540, 130, 64, 56, 6, "rose"),
}

SHORE = (
    (0, 705), (81, 715), (138, 733), (208, 741), (266, 746),
    (300, 737), (350, 714), (401, 687), (437, 676), (480, 661),
    (526, 647), (572, 674), (617, 724), (655, 752),
)

ROADS = (
    ([(127, 360), (260, 375), (360, 380), (425, 370), (465, 360), (537, 375), (575, 390), (632, 448)], 34),
    ([(411, 104), (415, 177), (412, 244), (418, 315), (419, 384), (401, 442), (406, 521)], 23),
    ([(338, 196), (345, 219), (415, 230)], 20),
    ([(514, 171), (577, 190), (581, 264), (578, 339), (572, 388), (564, 478)], 25),
    ([(337, 524), (386, 543), (446, 538), (507, 523), (563, 524), (602, 552), (611, 610)], 26),
)

SAND_WEEDS = (
    (166, 120), (206, 86), (229, 107), (176, 219), (220, 239), (171, 293),
    (145, 418), (193, 431), (213, 454), (188, 511), (206, 527), (151, 537),
    (236, 552), (262, 600), (272, 613), (292, 590), (319, 603), (351, 610),
    (375, 585), (196, 595), (570, 593), (574, 620), (650, 582), (635, 601),
    (662, 398), (673, 389), (679, 416), (710, 210), (726, 232), (696, 153),
    (675, 133), (630, 115), (485, 75), (410, 83), (382, 71), (312, 77),
    (528, 121), (529, 180), (586, 216), (395, 268), (390, 471), (255, 504),
)


def shore_at(y):
    for (y1, x1), (y2, x2) in zip(SHORE, SHORE[1:]):
        if y <= y2:
            return x1 + (x2 - x1) * (y - y1) // (y2 - y1) + int(sin(y * .17) * 1.5)
    return SHORE[-1][1]


def save_zone(zone):
    path = ROOT / "data" / "zones" / (zone["id"] + ".json")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(zone, indent=2) + "\n", encoding="utf-8")


def place(zone, assets, key, x, y, footprint=None, offset=None, fps=None):
    entry = assets[key]
    prop = {"texture": entry[0] if isinstance(entry, list) else entry, "at": [x, y]}
    if offset:
        prop["offset"] = list(offset)
    if isinstance(entry, list):
        prop.update(frames=entry, fps=fps or 1.9)
    zone["props"].append(prop)
    if footprint:
        fw, fh = footprint
        zone["solids"].append([x-fw//2, y-fh//2, fw, fh])


def shrub(draw, x, y, size=1):
    contact_shadow(draw, x+2, y+1, 10 * size, 4 * size, "#bc996c")
    for dx, dy, colour in [(-4, -1, "#8f8962"), (-2, -2, "#aa9b69"), (1, -4, "#868864"), (3, -2, "#b0a36e"), (5, -3, "#8b8961")]:
        line(draw, [(x, y), (x+dx*size, y+dy*size)], colour)
        draw.point((x+dx*size, y+dy*size-1), fill="#c0aa75")


def stone_chips(draw, x, y, seed):
    rng = Random(seed)
    for _ in range(8):
        dx = rng.randrange(-10, 11)
        dy = rng.randrange(-6, 7)
        box(draw, (x+dx, y+dy, rng.choice((1, 2, 2, 3)), 1), rng.choice(("#af9069", "#dcbf92", "#bca077")))


def paint_sand(image):
    draw = ImageDraw.Draw(image)
    width, height = WORLD_SIZE
    texture(image, (0, 0, width, height), BARE, SEED, density=24)
    for points, road_width in ROADS:
        line(draw, points, "#c9a777", road_width+7)
        line(draw, points, "#d3b386", road_width)
        line(draw, points, "#d7b98b", road_width-11)
        for x, y in points[1:-1]:
            contact_shadow(draw, x, y, road_width-4, road_width-4, "#d4b587")
    rng = Random(SEED+9)
    for _ in range(7700):
        x = rng.randrange(WORLD_SIZE[0])
        y = rng.randrange(WORLD_SIZE[1])
        palette = ("#d9bb8e", "#c9a77b", "#ceae80", "#ddbf92")
        box(draw, (x, y, rng.choice((1, 1, 1, 2, 2, 3)), 1), rng.choice(palette))
    for i, (x, y) in enumerate(SAND_WEEDS):
        shrub(draw, x, y, 2 if i % 7 == 0 else 1)
        if i % 3 == 0:
            stone_chips(draw, x+7, y+4, SEED+i)
    for x, y in ((556, 508), (573, 510), (597, 480), (603, 474), (552, 471), (413, 255), (414, 262), (412, 268), (421, 276), (530, 342), (536, 338)):
        box(draw, (x, y, 2, 1), "#b99a72")
        draw.point((x-2, y+1), fill="#e1c69d")


def paint_sea(image):
    draw = ImageDraw.Draw(image)
    width, height = WORLD_SIZE
    for y in range(height):
        edge = shore_at(y)
        box(draw, (edge-19, y, 19, 1), "#d6ba8e")
        box(draw, (edge-9, y, 11, 1), "#b9ad80")
        box(draw, (edge-2, y, 7, 1), "#a8b18a")
        box(draw, (edge+3, y, width-edge-3, 1), "#558e88")
        shift = int(sin(y*.055)*4) + int(sin(y*.012)*5)
        for distance, length, colour in (
            (5, 8, "#91b39a"), (13, 10, "#81aea0"), (23, 15, "#72a69b"),
            (38, 18, "#68a099"), (56, 18, "#5c9a92"), (74, 22, "#57948e"),
        ):
            box(draw, (edge+distance+max(0, shift)*distance//42, y, length+max(0, -shift), 1), colour)
    rng = Random(SEED+32)
    for i in range(1180):
        y = rng.randrange(10, height-8)
        edge = shore_at(y)
        x = rng.randrange(edge+12, width-6)
        distance = x-edge
        if distance < 40:
            colour = rng.choice(("#83aea0", "#91b6a5", "#7baca0", "#67a399"))
        elif distance < 76:
            colour = rng.choice(("#6ca19a", "#79aaa1", "#699c91", "#5c968b"))
        else:
            colour = rng.choice(("#619a94", "#639c96", "#568989", "#519186"))
        length = rng.choice((2, 3, 5, 7, 9, 12, 15))
        box(draw, (x, y, length, 1), colour)
        if i % 11 == 0:
            box(draw, (x+2, y+1, length-3, 1), colour)
    for y in range(330, 583, 7):
        edge = shore_at(y)
        for distance, colour in ((-14, "#c9a67b"), (-10, "#af9474"), (-23, "#d8bd8c")):
            x = edge + distance + rng.randrange(-4, 4)
            box(draw, (x, y, rng.choice((1, 2, 3)), 1), colour)


def surf_frames():
    paths = []
    x_start = 626
    for frame in range(4):
        splash = canvas(WORLD_SIZE[0]-x_start, WORLD_SIZE[1])
        draw = ImageDraw.Draw(splash)
        for y in range(WORLD_SIZE[1]):
            if 452 <= y <= 481:
                continue
            shift = (0, 1, 2, 1)[frame] if y % 170 < 79 else (2, 1, 0, 1)[frame]
            x = shore_at(y) - x_start
            phase = y % 57
            if phase in range(4, 15) or phase in range(23, 39) or phase in range(48, 56):
                box(draw, (x+3+shift, y, 2 if phase % 7 else 1, 1), "#c4d0a9")
            if phase > 37 or phase in range(5, 17):
                box(draw, (x+12+shift, y, 2, 1), "#a5c3a6")
            if y % 11 == 0:
                line(draw, [(x+3+shift, y), (x+6+shift, y)], "#d2d5af")
        paths.append(export(splash, "environment", f"surf_{frame}"))
    return paths


def pier(draw):
    polygon(draw, [(631, 467), (731, 468), (747, 480), (744, 488), (641, 486)], "#6e8773")
    box(draw, (631, 452, 110, 27), "#886141")
    box(draw, (631, 453, 110, 22), "#a37b54")
    for i, x in enumerate(range(632, 741, 5)):
        box(draw, (x, 453, 4, 23), ("#c49c6c", "#ba9165", "#b28b5e", "#c19a69")[i%4])
        box(draw, (x, 452, 4, 1), "#d3ad7b")
        box(draw, (x+4, 454, 1, 21), "#906c4d")
        line(draw, [(x+1, 455 + i%7), (x+1, 459 + i%7)], "#a77e56")
        line(draw, [(x+2, 467 - i%5), (x+2, 471 - i%5)], "#d1a775")
    box(draw, (631, 477, 110, 2), "#916b49")
    for x in (639, 661, 687, 711, 737):
        for y in (452, 478):
            box(draw, (x-2, y-3, 4, 8), "#886347")
            box(draw, (x-2, y-3, 4, 2), "#d0aa78")
            box(draw, (x-2, y-1, 1, 5), "#ba8e60")
    line(draw, [(687, 478), (697, 486), (711, 493)], "#d3b68b")
    line(draw, [(736, 455), (754, 449), (762, 440)], "#b9aa87")


def fence(draw, x, y, width, height):
    for xx in (x, x+width):
        box(draw, (xx, y+1, 3, height-1), "#937051")
        box(draw, (xx-1, y, 2, height-1), "#bc9466")
    for yy in (y, y+height):
        for i in (0, -5):
            line(draw, [(x, yy+i), (x+width, yy+i)], "#936f4e", 2)
            line(draw, [(x, yy+i-1), (x+width, yy+i-1)], "#b48d62")
        for xx in range(x, x+width+1, 12):
            box(draw, (xx-1, yy-9, 3, 12), "#9c7652")
            box(draw, (xx-1, yy-9, 2, 1), "#c5a273")


def make_village(assets):
    image = canvas(*WORLD_SIZE)
    draw = ImageDraw.Draw(image)
    paint_sand(image)
    paint_sea(image)
    pier(draw)
    zone = {
        "id": "village", "kind": "village", "size": WORLD_SIZE,
        "markers": {"arrival": [584, 470], "sikka": [417, 284], "harbour": [684, 465], "well_square": [455, 370]},
        "solids": [[0, 0, 112, 656], [0, 0, 896, 59], [0, 629, 896, 27]],
        "doors": [], "props": [],
    }
    # Short rectangular coast steps preserve the walkable pier.
    for y in range(0, WORLD_SIZE[1], 4):
        step = min(shore_at(yy) for yy in range(y, y+4)) + 2
        if 452 <= y < 480:
            step = max(step, 741)
        zone["solids"].append([step, y, WORLD_SIZE[0]-step, 4])
    assets["surf"] = surf_frames()
    place(zone, assets, "surf", 626, 0, offset=(0, 0), fps=2.25)
    for i, (key, house) in enumerate(HOUSES.items()):
        x, y, w, h, g, style, tone = house
        polygon(draw, [(x+w-5, y+7), (x+w+11, y+14), (x+w+11, y+h+6), (x+7, y+h+9), (x, y+h)],
                "#b69670")
        assets[key] = export(exterior(w, h, tone, g, style, SEED+101+i*23), "architecture", key+"_exterior")
        place(zone, assets, key, x+w//2, y+h, offset=(-(w//2), -h-24))
        zone["solids"].append([x,y,w,h])
        zone["doors"].append({
            "id": key+"_gate", "rect": [x+g-10, y+h, 20, 11], "arrival": [x+g, y+h+20],
            "target": key, "target_door": "gate",
        })
        if key in ("fisher", "merchant", "clay"):
            place(zone, assets, "jar_clay", x+13, y+h+6, (6, 4))
            place(zone, assets, "basket", x+24, y+h+7, (8, 4))

    assets["well"] = export(well(), "environment", "well")
    place(zone, assets, "well", 424, 365, (27, 12))
    for key, painter, at, shape in (
        ("mosque", mosque, (633, 164), (105, 46)),
        ("buri", buri, (604, 613), (46, 22)),
    ):
        art = painter()
        polygon(draw, [(at[0]-shape[0]//2, at[1]-4), (at[0]+shape[0]//2, at[1]-14),
                       (at[0]+shape[0]//2+13, at[1]+7), (at[0]-shape[0]//2+10, at[1]+12)], "#b69773")
        assets[key] = export(art, "architecture", key)
        place(zone, assets, key, *at, shape)

    for ix, (x, y, w, fabric) in enumerate((
        (576, 415, 42, ("#bb9f6e", "#a7895b", "#cdb287")),
        (626, 422, 46, ("#ae7957", "#94674b", "#c18b65")),
        (667, 390, 43, ("#8e9780", "#737e68", "#a3aa8e")),
    )):
        contact_shadow(draw, x+5, y, w+5, 14, "#b39772")
        key = "stall"+str(ix)
        assets[key] = export(stall(w, fabric), "architecture", key)
        place(zone, assets, key, x, y, (w-10, 9))
        place(zone, assets, ("basket", "jar_glaze", "chest")[ix], x+13, y+8, (6, 5))
        place(zone, assets, ("jar_sand", "sack", "basket")[ix], x+22, y+4, (6, 5))

    # Boat silhouettes sit off the harbour walk and the larger vessel fishes the eye toward the Gulf.
    place(zone, assets, "dhow", 738, 514, fps=1.6)
    place(zone, assets, "launch", 767, 446, fps=1.9)
    place(zone, assets, "launch", 797, 553, fps=1.4)
    for key, x, y in (("net", 623, 497), ("rope", 642, 472), ("chest", 618, 465),
                      ("basket", 606, 459), ("rope", 630, 509), ("sack", 594, 439),
                      ("jar_glaze", 506, 368), ("jar_sand", 515, 371), ("basket", 515, 363),
                      ("sack", 388, 536), ("chest", 395, 528), ("basket", 379, 545)):
        place(zone, assets, key, x, y, (9, 5) if key in ("chest", "sack") else None)

    fence(draw, 175, 327, 83, 65)
    zone["solids"].append([176, 328, 82, 64])
    for x, y in ((184, 375), (229, 381), (204, 348), (238, 355)):
        box(draw, (x, y, 11, 3), "#b08a56")
        for xx in range(x, x+13, 2):
            line(draw, [(xx, y+3), (xx+1, y)], "#cbac70")
    place(zone, assets, "donkey", 207, 367)
    place(zone, assets, "basket", 242, 376)
    box(draw, (235, 337, 17, 7), "#815c43")
    box(draw, (237, 338, 13, 4), "#758578")

    palms = (
        (185, 169), (214, 154), (230, 182), (177, 201), (207, 219), (239, 207),
        (180, 241), (226, 240), (253, 270), (288, 220), (382, 151), (453, 157),
        (516, 199), (562, 166), (657, 208), (696, 237), (568, 328), (606, 381),
        (555, 435), (555, 547), (398, 509), (271, 395), (651, 431), (634, 531),
        (577, 566), (391, 600), (284, 555), (177, 445), (483, 632), (669, 569),
    )
    for i, (x, y) in enumerate(palms):
        line(draw, [(x, y-1), (x+14, y+6), (x+24, y+10)], "#b39970", 2)
        for dx, dy in ((35, 2), (36, 15), (24, 19), (20, 2), (31, 7)):
            line(draw, [(x+24, y+10), (x+dx, y+dy)], "#b39970", 2)
        place(zone, assets, "palm"+str(i%3), x, y, (7, 6), fps=1.7 + (i%3)*.25)

    zone["ground"] = export(image, "environment", "village_ground")
    save_zone(zone)
    return zone


def main():
    assets = exports()
    village = make_village(assets)
    for zone in build_interiors(HOUSES, assets):
        save_zone(zone)
    print(f"Authored {len(HOUSES)} compounds, {len(village['doors'])} village gates, and the coastal pixel art library.")


if __name__ == "__main__":
    main()
