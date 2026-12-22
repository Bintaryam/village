"""Authored courtyard plans composed with shared room and furnishing modules."""
from PIL import ImageDraw

from architecture import doorway, roof, slitted_window, wall_strip
from pixels import BARE, FLOOR, SEED, STONE, YARD, box, canvas, contact_shadow, export, line, polygon, texture, worn_plaster
from textiles import mat

SIZE = [384, 216]

# Each room has a real position, entrance wall, furnishing program, and silhouette.
# Front rectangles are relative to the top-left walkable region of the compound.
COURTS = {
    "merchant": ((49, 37, 286, 154), 146, (
        ("majlis", 0, 0, 105, 44, "south"), ("sleep", 113, 0, 89, 41, "south"),
        ("store", 227, 0, 59, 53, "south"), ("kitchen", 0, 79, 57, 65, "east"),
    )),
    "pearl": ((60, 37, 264, 154), 115, (
        ("majlis", 0, 0, 96, 46, "south"), ("family", 100, 0, 85, 41, "south"),
        ("store", 204, 0, 60, 56, "south"),
    )),
    "weaver": ((58, 41, 267, 148), 121, (
        ("family", 0, 0, 109, 45, "south"), ("sleep", 158, 0, 109, 40, "south"),
        ("store", 218, 63, 49, 79, "west"),
    )),
    "fisher": ((52, 45, 280, 141), 176, (
        ("sleep", 0, 0, 109, 45, "south"), ("store", 117, 0, 76, 44, "south"),
        ("kitchen", 219, 0, 61, 53, "south"),
    )),
    "clay": ((64, 41, 256, 150), 151, (
        ("kitchen", 0, 0, 98, 37, "south"), ("family", 108, 0, 101, 52, "south"),
        ("store", 0, 67, 53, 74, "east"),
    )),
    "dates": ((61, 38, 263, 150), 163, (
        ("sleep", 0, 0, 104, 49, "south"), ("store", 121, 0, 76, 39, "south"),
        ("family", 206, 61, 57, 80, "west"),
    )),
    "guest": ((63, 46, 258, 140), 108, (
        ("majlis", 0, 0, 114, 46, "south"), ("sleep", 130, 0, 89, 41, "south"),
        ("kitchen", 201, 58, 57, 72, "west"),
    )),
}

ROOMS = {
    "majlis": (217, 109, "chalk"),
    "sleep": (177, 100, "ivory"),
    "family": (194, 101, "rose"),
    "store": (152, 92, "sand"),
    "kitchen": (174, 96, "sand"),
}

OCCUPATION = {
    "merchant": "goods", "pearl": "goods", "weaver": "textile", "fisher": "net",
    "clay": "pottery", "dates": "dates", "guest": "textile",
}


def zone_data(zone_id, kind):
    return {
        "id": zone_id, "kind": kind, "size": SIZE, "markers": {},
        "solids": [], "doors": [], "props": [],
    }


def prop(zone, path, x, y, footprint=None, offset=None):
    entry = {"texture": path, "at": [x, y]}
    if offset is not None:
        entry["offset"] = list(offset)
    zone["props"].append(entry)
    if footprint:
        w, h = footprint
        zone["solids"].append([x-w//2, y-h//2, w, h])
    return entry


def palm(zone, image, assets, key, x, y):
    draw = ImageDraw.Draw(image)
    line(draw, [(x, y), (x+21, y+9)], "#b79a71", 2)
    for dx, dy in ((28, 1), (34, 6), (33, 14), (26, 16), (17, 11)):
        line(draw, [(x+21, y+9), (x+dx, y+dy)], "#b79a71", 2)
    frames = assets[key]
    entry = prop(zone, frames[0], x, y, (7, 6))
    entry.update(frames=frames, fps=1.7)


def room_door(rect, side, offset=None, inside=False):
    x, y, w, h = rect
    middle = (x + w//2 if side == "south" else y + h//2) if offset is None else offset
    if side == "south":
        trigger_y = y+h-7 if inside else y+h
        arrival_y = y+h-24 if inside else y+h+20
        return [middle-9, trigger_y, 18, 10], [middle, arrival_y]
    if side == "west":
        trigger_x = x-3 if inside else x-10
        arrival_x = x+24 if inside else x-20
        return [trigger_x, middle-9, 10, 18], [arrival_x, middle]
    trigger_x = x+w-7 if inside else x+w
    arrival_x = x+w-24 if inside else x+w+20
    return [trigger_x, middle-9, 10, 18], [arrival_x, middle]


def add_door(zone, rect, side, key, other_zone, other_door, offset=None, inside=False):
    trigger, arrival = room_door(rect, side, offset, inside)
    zone["doors"].append({
        "id": key, "rect": trigger, "arrival": arrival,
        "target": other_zone, "target_door": other_door,
    })
    return arrival


def shell_split(zone, rect, side, offset=None):
    x, y, w, h = rect
    middle = (x + w//2 if side == "south" else y + h//2) if offset is None else offset
    zone["solids"].append([x-7, y-7, w+14, 7])
    if side == "south":
        zone["solids"].extend((
            [x-7, y, 7, h+7], [x+w, y, 7, h+7],
            [x, y+h, middle-x-9, 7], [middle+9, y+h, x+w-middle-9, 7],
        ))
    else:
        side_x = x-7 if side == "west" else x+w
        other_x = x+w if side == "west" else x-7
        zone["solids"].extend((
            [other_x, y, 7, h+7], [x, y+h, w, 7],
            [side_x, y, 7, middle-y-9], [side_x, middle+9, 7, y+h-middle-9],
        ))


def back_wall(image, rect, tone):
    x, y, w, h = rect
    draw = ImageDraw.Draw(image)
    top, base, _, _, _ = STONE[tone]
    worn_plaster(image, (x-7, y-22, w+14, 22), tone, SEED+w+h)
    box(draw, (x-7, y-23, w+14, 3), top)
    box(draw, (x-7, y, 3, h+5), base)
    box(draw, (x-4, y, 4, h), top)
    box(draw, (x+w, y, 3, h+5), top)
    box(draw, (x+w+3, y, 4, h+5), base)


def cutaway(image, zone, rect, side, tone, key, offset=None):
    x, y, w, h = rect
    middle = (x + w//2 if side == "south" else y + h//2) if offset is None else offset
    draw = ImageDraw.Draw(image)
    if side == "south":
        face = wall_strip(w+14, tone, height=11, gate=middle-x+7, seed=SEED+w+h)
        box(draw, (middle-8, y+h-2, 16, 11), "#b78e66")
        box(draw, (middle-7, y+h, 14, 2), "#e0c090")
        box(draw, (middle-7, y+h+5, 14, 2), "#8c6b52")
        prop(zone, export(face, "architecture", key+"_cutaway"), x-7, y+h+6, offset=(0, -9))
    else:
        xx = x-7 if side == "west" else x+w
        channel = x-8 if side == "west" else x+w-2
        box(draw, (channel, middle-8, 11, 16), "#ba956d")
        box(draw, (channel+2, middle-8, 2, 16), "#e6c79c")
        box(draw, (channel+7, middle-8, 2, 16), "#9f795c")
        box(draw, (xx, middle-10, 8, 2), STONE[tone][0])
        box(draw, (xx, middle+8, 8, 2), STONE[tone][3])
        face = wall_strip(w+14, tone, height=11, seed=SEED+w+h)
        prop(zone, export(face, "architecture", key+"_cutaway"), x-7, y+h+6, offset=(0,-9))


def frontage(width, depth, tone, side, seed, reed):
    image = canvas(width, depth+22)
    draw = ImageDraw.Draw(image)
    roof(image, 0, 4, width, depth-3, 21, tone, seed, reed)
    if side == "south":
        doorway(draw, width//2, depth+22, 17, 23, tone)
        if width > 68:
            slitted_window(draw, 13, depth+9)
            slitted_window(draw, width-17, depth+9, 4)
    else:
        side_x = 0 if side == "west" else width-7
        box(draw, (side_x, depth//2+12, 7, 19), "#785644")
        box(draw, (side_x, depth//2+12, 2, 18), "#bc996e")
        box(draw, (side_x+3, depth//2+14, 2, 16), "#614c3f")
        box(draw, (side_x, depth//2+29, 7, 2), "#b88f63")
    return image


def courtyard(key, tone, assets, index):
    rect, gate_offset, fronts = COURTS[key]
    x, y, w, h = rect
    gate = x+gate_offset
    image = canvas(*SIZE)
    draw = ImageDraw.Draw(image)
    texture(image, (0, 0, *SIZE), BARE, SEED+index+10, density=19)
    polygon(draw, [(x-19,y-9), (x+w+4,y-9), (x+w+23,y+8),
                   (x+w+19,y+h+19), (x-2,y+h+26), (x-21,y+h+7)], "#c6a476")
    texture(image, rect, YARD, SEED+index+100, density=16)
    box(draw, (x,y,w,12), "#c5a274")
    polygon(draw, [(x,y), (x+13,y+10), (x+13,y+h-3), (x,y+h)], "#c8a676")
    back_wall(image, rect, tone)
    zone = zone_data(key, "courtyard")
    shell_split(zone, rect, "south", gate)
    cutaway(image, zone, rect, "south", tone, key, gate)
    add_door(zone, rect, "south", "gate", "village", key+"_gate", gate, True)
    # A reed canopy perimeter along the east wall leaves a wide central passage.
    shade_x = x+w-55
    if key in ("merchant", "fisher", "clay", "guest"):
        shade_y = y+h-51
        polygon(draw, [(shade_x, shade_y+5), (x+w, shade_y+1), (x+w, shade_y+28), (shade_x+13, shade_y+29)], "#bda274")
        for yy in range(shade_y+5, shade_y+22, 3):
            line(draw, [(shade_x+6, yy+2), (x+w, yy)], "#cfb183")
        for xx in (shade_x+7, x+w-9):
            box(draw, (xx, shade_y+1, 2, 25), "#8c694d")
    for i, (name, xx, yy, depth_x, depth_y, side) in enumerate(fronts):
        fx, fy = x+xx, y+yy
        shadow = [(fx, fy+3), (fx+depth_x, fy), (fx+depth_x+11, fy+13),
                  (fx+depth_x+11, fy+depth_y+8), (fx+8, fy+depth_y+11), (fx, fy+depth_y)]
        polygon(draw, shadow, "#bd9b70")
        front_rect = [fx, fy, depth_x, depth_y]
        roof_asset = frontage(depth_x, depth_y, tone, side, SEED+index*16+i*7, (i+index)%4 == 3)
        path = export(roof_asset, "architecture", key+"_"+name+"_frontage")
        prop(zone, path, fx, fy+depth_y, offset=(0, -depth_y-22))
        zone["solids"].append(front_rect)
        if side in ("west", "east"):
            sill_x = fx-8 if side == "west" else fx+depth_x
            sill_y = fy+depth_y//2-8
            box(draw, (sill_x, sill_y, 8, 16), "#c3a27a")
            box(draw, (sill_x+3, sill_y, 3, 16), "#e3c696")
            box(draw, (sill_x+6, sill_y, 1, 16), "#ae8a63")
        add_door(zone, front_rect, side, name, key+"_"+name, "court")
    # Furniture remains against edges so paths to rooms never cross a blocking item.
    yspots = {
        "merchant": (111, 123), "pearl": (117, 130), "weaver": (121, 144), "fisher": (120, 139),
        "clay": (112, 145), "dates": (105, 131), "guest": (112, 139),
    }
    ya, yb = yspots[key]
    if key in ("merchant", "pearl", "fisher", "guest"):
        palm(zone, image, assets, "palm"+str(index%3), x+w-72, ya+6)
    if key == "weaver":
        palm(zone, image, assets, "palm1", x+29, ya-7)
    if key == "dates":
        palm(zone, image, assets, "palm2", x+53, ya+11)
        palm(zone, image, assets, "palm0", x+22, ya+2)
    mat(draw, x+80, yb-7, 39+index%3*6, 23, "reed")
    if key in ("clay", "dates", "weaver"):
        mat(draw, x+98, yb+7, 32, 14, "sleep")
    if key == "merchant":
        for sx, sy in ((x+w-47, y+h-21), (x+w-25, y+h-15), (x+w-14,y+h-27)):
            prop(zone, assets["jar_sand"], sx, sy, (7,5))
    else:
        for i, item in enumerate(("jar_clay", "basket", "jar_glaze") if key == "clay" else ("basket", "sack", "jar_sand")):
            position = x+24+i*16
            if key in ("clay", "merchant"):
                position += 34
            prop(zone, assets[item], position, y+h-16+i%2*4, (7, 5))
    if key == "fisher":
        prop(zone, assets["net"], x+w-35, y+h-15)
        prop(zone, assets["rope"], x+w-56, y+h-12)
    if key == "pearl":
        prop(zone, assets["chest"], x+24, y+75, (15, 7))
        prop(zone, assets["rope"], x+45, y+81)
    zone["markers"]["view"] = [gate+2, y+h-34]
    zone["ground"] = export(image, "architecture", key+"_courtyard")
    return zone


def bench(draw, x, y, w, height, variant):
    colours = (
        ("#633f36", "#975d4c", "#bd8265", "#d6a97a"),
        ("#78634b", "#a38762", "#c09e70", "#d5b282"),
        ("#40594d", "#638060", "#95a36e", "#d2bd8f"),
    )
    dark, base, top, highlight = colours[variant]
    box(draw, (x+2, y+3, w, height), "#927155")
    box(draw, (x, y, w, height), dark)
    box(draw, (x+1, y-1, w-2, height-3), base)
    box(draw, (x+1, y-1, w-2, 2), top)
    for xx in range(x+3, x+w-2, 9):
        box(draw, (xx, y+1, 2, height-4), top)
        box(draw, (xx+1, y+1, 1, height-5), highlight)


def folded_bedding(draw, x, y):
    box(draw, (x+2, y+2, 38, 15), "#9b7a5d")
    box(draw, (x, y, 38, 15), "#b5a17c")
    box(draw, (x+1, y+1, 36, 10), "#d2bd94")
    box(draw, (x+1, y+1, 34, 1), "#e4ceac")
    box(draw, (x+3, y+4, 31, 2), "#9e7f64")
    for xx in range(x+4, x+32, 3):
        draw.point((xx, y+5), fill="#ddc29d")
    box(draw, (x+3, y+11, 32, 2), "#ae9671")
    box(draw, (x-2, y+13, 41, 2), "#aa8c67")


def furnished_room(house, kind, side, assets, index):
    width, depth, tone = ROOMS[kind]
    width += (index%3-1)*12
    depth += (index%3-1)*4
    x, y = (384-width)//2, (216-depth)//2+3
    rect = (x,y,width,depth)
    image = canvas(*SIZE)
    draw = ImageDraw.Draw(image)
    plaster_key = STONE[tone]
    texture(image, (0, 0, *SIZE), ("#aa8d70", "#b29679", "#a7886d", "#b5997a", "#a98a6d"), SEED+31+index, density=23)
    polygon(draw, [(x-17,y-30), (x+width+7,y-30), (x+width+22,y-12),
                   (x+width+22,y+depth+17), (x-12,y+depth+21)], "#97785e")
    texture(image, rect, FLOOR, SEED+22+index, density=16)
    polygon(draw, [(x,y), (x+width,y), (x+width,y+10), (x+11,y+8), (x+11,y+depth), (x,y+depth)], "#aa896d")
    polygon(draw, [(x+width-7,y), (x+width,y), (x+width,y+depth), (x+width-10,y+depth)], "#b18f6e")
    back_wall(image, rect, tone)
    box(draw, (x-6,y-25,width+12,2), plaster_key[0])
    for xx in range(x+7,x+width-3,14):
        box(draw, (xx,y-18,4,2), "#947255")
        box(draw, (xx,y-19,3,1), "#cdab80")
    for xx in (x+width//4, x+width-width//4):
        slitted_window(draw, xx-3, y-11, 6)
        polygon(draw, [(xx-3,y+1), (xx+4,y+1), (xx+14,y+21), (xx+5,y+21)], "#d4b58d")
        line(draw, [(xx-1,y+2), (xx+8,y+21)], "#debf94")
    zone_id = house+"_"+kind
    zone = zone_data(zone_id, "room")
    shell_split(zone, rect, side)
    cutaway(image, zone, rect, side, tone, zone_id)
    arrival = add_door(zone, rect, side, "court", house, kind, inside=True)
    camera_mark = [x+width//2, y+depth*3//4]
    zone["markers"]["view"] = camera_mark

    def item(asset, xx, yy, shape=None):
        prop(zone, assets[asset], x+xx, y+yy, shape)

    if kind == "majlis":
        bench(draw, x+10, y+7, width-20, 12, index%3)
        if side != "west":
            bench(draw, x+9, y+23, 14, depth-33, index%3)
        if side != "east":
            bench(draw, x+width-23, y+23, 14, depth-33, index%3)
        mat(draw, x+width//2-51, y+27, 102, 34, "majlis")
        mat(draw, x+width//2-34, y+66, 68, 21, "reed")
        item("dallah", width//2-12, 49)
        item("basket", width//2+29, 51)
        item("chest", 37, depth-15, (17,7))
        item("jar_glaze", width-31, depth-11, (7,5))
        for dx in (-7, 0, 8):
            box(draw, (x+width//2+dx, y+49, 3, 2), "#e0cbae")
            draw.point((x+width//2+dx+1, y+49), fill="#8d664b")
    elif kind == "sleep":
        mat(draw, x+26, y+21, 49, 37, "sleep")
        folded_bedding(draw, x+31, y+22)
        if index in (0, 2, 3, 5):
            mat(draw, x+width-75, y+24, 47, 33, "reed")
            folded_bedding(draw, x+width-71, y+26)
        item("chest", width-30, 18, (17,7))
        item("jar_sand", width-20, depth-11, (6,5))
        item("basket", 21, depth-13, (8,5))
    elif kind == "family":
        bench(draw, x+16, y+8, width-35, 10, 2)
        mat(draw, x+width//2-33, y+33, 66, 35, "majlis" if index == 1 else "reed")
        item("dallah", width//2+25, 53)
        item("basket", width//2+14, 56)
        item("chest", 23, 25, (17,7))
        item("jar_glaze", width-22, 26, (7,5))
        if house == "weaver":
            mat(draw, x+16, y+52, 28, 24, "sleep")
            for dx in range(17,44,3):
                line(draw, [(x+dx,y+54), (x+dx,y+73)], "#b39176")
            line(draw, [(x+17,y+62), (x+43,y+62)], "#765843", 2)
    elif kind == "store":
        cargo = {
            "goods": ("chest", "sack", "chest", "basket"),
            "textile": ("basket", "chest", "sack", "basket"),
            "net": ("net", "rope", "chest", "basket"),
            "pottery": ("jar_glaze", "jar_clay", "jar_sand", "jar_clay"),
            "dates": ("sack", "basket", "basket", "sack"),
        }[OCCUPATION[house]]
        for i, asset in enumerate(cargo):
            item(asset, 22+i*30, 19+i%2*5, (12,6) if asset not in ("net", "rope") else None)
        for i in range(2):
            item(cargo[i], width-23, (68 if side == "east" else 42)+i*12, (8,5))
            item(cargo[-(i+1)], 19, (65 if side == "west" else 51)+i*13, (8,5))
        mat(draw, x+width//2-24, y+34, 48, 34, "reed")
    else:
        item("brazier", 29, 28, (16,8))
        jar_clearance = 8 if side == "west" else 0
        item("jar_clay", 16, 39-jar_clearance, (7,5))
        item("jar_glaze", 40, 38-jar_clearance, (7,5))
        item("jar_sand", width-21, 19, (8,5))
        item("sack", width-36, 23, (10,6))
        item("basket", width-51, 22, (8,5))
        item("dallah", 50, 38)
        mat(draw, x+width//2-24, y+38, 48, 23, "reed")
        box(draw, (x+43, y+8, width-87, 8), "#82634a")
        box(draw, (x+44, y+8, width-89, 2), "#bb9164")
        for xx in range(x+48, x+width-45, 17):
            box(draw, (xx, y+4, 7, 6), "#8d604a")
            box(draw, (xx+1, y+4, 6, 2), "#bb8d68")
    # Purposeful domestic details follow the room perimeter, leaving thresholds clear.
    for sx in (-5, 2):
        ax, ay = arrival[0]+sx, arrival[1]-5
        box(draw, (ax, ay, 3, 6), "#805b47")
        line(draw, [(ax, ay+2), (ax+2, ay+3)], "#cc946a")
    if kind in ("sleep", "family", "store"):
        for layer, colour in enumerate(("#638060", "#a36653", "#ded0aa")):
            box(draw, (x+width-59+layer, y+10-layer*3, 20, 4), colour)
            line(draw, [(x+width-57, y+11-layer*3), (x+width-42, y+11-layer*3)], "#d6b68a")
    if kind in ("majlis", "family"):
        for cx in range(x+28, x+width-25, 24):
            box(draw, (cx, y+10, 11, 7), "#6e514b")
            box(draw, (cx, y+9, 10, 6), "#a36653" if index%2 else "#638060")
            line(draw, [(cx+2,y+10), (cx+7,y+13)], "#cc946a")
    if kind == "kitchen":
        draw.ellipse((x+width-56,y+25,x+width-39,y+34), fill="#6e514b")
        draw.ellipse((x+width-55,y+24,x+width-40,y+31), fill="#ae8057")
        line(draw, [(x+width-51,y+25), (x+width-44,y+27)], "#d4b58a")
        line(draw, [(x+width-40,y+29), (x+width-29,y+30)], "#805b47", 2)
    if side != "south":
        zone["markers"]["view"] = [arrival[0]+(26 if side=="west" else -26), camera_mark[1]]
    zone["ground"] = export(image, "architecture", zone_id)
    return zone


def build_interiors(houses, assets):
    for index, (key, house) in enumerate(houses.items()):
        yield courtyard(key, house[-1], assets, index)
        for name, _, _, _, _, side in COURTS[key][2]:
            yield furnished_room(key, name, side, assets, index)
