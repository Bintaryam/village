"""Final crossing. Paint native pixels over original crew and sailor components."""
from PIL import Image, ImageDraw

from pixels import ROOT, box, canvas, line, polygon

OUT = ROOT / "assets/investigation"
DEEP = "#172f3b"
INK = "#233d47"
FOAM = "#92c5b6"
CREST = "#54938e"
CORAL = "#e6977a"


def presence():
    # Only a submerged shadow and interrupted reflection remain above the surface.
    image = canvas(48, 28)
    draw = ImageDraw.Draw(image)
    for width, height, alpha in [(45, 24, 16), (33, 17, 29), (19, 13, 56)]:
        x, y = (48 - width) // 2, (28 - height) // 2
        draw.ellipse((x, y, x + width, y + height), fill=(240, 180, 135, alpha))
    polygon(draw, [(17, 14), (21, 12), (22, 8), (26, 8), (27, 12),
                   (33, 15), (24, 13)], "#294858")
    line(draw, [(21, 12), (22, 8), (25, 8)], "#af8c80")
    for x, y, count, colour in [(9, 14, 8, CREST), (21, 14, 7, CORAL),
                                 (16, 16, 6, "#ffcb98"), (29, 16, 10, FOAM),
                                 (23, 18, 4, CORAL), (19, 21, 6, "#c99b82")]:
        box(draw, (x, y, count, 1), colour)
    image.save(OUT / "presence.png")


def sailor_frames():
    original = Image.open(ROOT / "assets/npc/sailor.png").convert("RGBA")
    normal = original.crop((0, 48, 16, 72))
    strip = canvas(192, 32)
    for frame in range(6):
        actor = canvas(32, 32)
        draw = ImageDraw.Draw(actor)
        if frame < 3:
            actor.alpha_composite(normal, (8, 8))
        if frame > 0:
            # The shadow gathers at his feet, rises through the striped wizar,
            # and becomes the trailing edge of a hunched sea figure.
            step = 2 if frame == 5 else 0
            box(draw, (12 - step, 26, 4, 6), INK)
            box(draw, (17 + step, 27, 4, 5), DEEP)
            polygon(draw, [(3, 30), (9, 27), (12, 23), (19, 24), (22, 30),
                           (14, 28), (10, 30)], DEEP)
            line(draw, [(8, 28), (12, 26), (18, 26)], CREST)
            line(draw, [(7, 31), (12, 30), (16, 31)], INK)
        if frame >= 2:
            polygon(draw, [(6, 27), (9, 22), (10, 17), (13, 15), (21, 18),
                           (24, 24), (21, 23), (23, 28), (16, 26), (10, 28)], INK)
            line(draw, [(8, 25), (12, 21), (17, 21), (20, 22)], CREST)
            line(draw, [(10, 26), (15, 24), (20, 25)], "#6a9990")
        if frame >= 3:
            rise = 3 if frame == 3 else step // 2
            polygon(draw, [(5, 24), (8, 15 + rise), (11, 10 + rise), (15, 7 + rise),
                           (23, 8 + rise), (27, 14 + rise), (24, 14 + rise),
                           (22, 21 + rise), (16, 18), (12, 20)], DEEP)
            polygon(draw, [(4, 17 + rise), (8, 10 + rise), (6, 11 + rise),
                           (13, 5 + rise), (19, 4 + rise), (24, 7 + rise),
                           (15, 10 + rise), (10, 16 + rise)], INK)
            line(draw, [(6, 13 + rise), (13, 6 + rise), (18, 5 + rise),
                        (22, 6 + rise)], CREST)
            line(draw, [(11, 12 + rise), (15, 9 + rise), (18, 9 + rise)], "#3d666e")
            box(draw, (22, 11 + rise, 2, 1), "#efbf92")
            polygon(draw, [(14, 15 + rise), (17, 18 + rise), (14 + step, 26),
                           (16 + step, 29), (10 + step, 26), (11, 19)], DEEP)
            line(draw, [(10 + step, 24), (12, 17 + rise), (14, 16 + rise)], CREST)
            for x, y in [(6, 21), (20, 22), (24, 18), (8, 26)]:
                draw.point((x, y + rise), FOAM)
        strip.alpha_composite(actor, (32 * frame, 0))
    strip.save(OUT / "transformation.png")


def crew():
    # Retain the swimmer stroke but bring these nearby men into focus.
    for frame in range(3):
        swimmer = Image.open(OUT / f"swimmer_{frame}.png").convert("RGBA")
        for name, skin, shirt in [("juma", "#b58466", "#9fa39a"),
                                  ("bilal", "#855849", "#8ba6a0"),
                                  ("majid", "#ae7757", "#977664")]:
            image = canvas(25, 16)
            draw = ImageDraw.Draw(image)
            image.alpha_composite(swimmer, (4, 4))
            y = 2 if frame == 1 else 3
            box(draw, (8, y + 5, 9, 4), shirt)
            box(draw, (9, y, 7, 6), INK)
            box(draw, (10, y + 1, 5, 4), skin)
            for x in (11, 14):
                draw.point((x, y + 3), DEEP)
            if name == "juma":
                line(draw, [(9, y + 1), (11, y - 1), (14, y - 1), (16, y)], "#3a3935")
            elif name == "bilal":
                box(draw, (9, y - 1, 7, 2), "#ded6bc")
                box(draw, (10, y - 1, 2, 2), "#a57154")
            else:
                box(draw, (9, y + 4, 7, 2), "#c1b7a4")
                box(draw, (11, y + 6, 3, 1), "#9a998a")
            line(draw, [(1, 12), (6, 13), (13, 11), (19, 13), (23, 12)], FOAM)
            box(draw, (9 + frame, 14, 6, 1), CREST)
            image.save(OUT / f"{name}_{frame}.png")


if __name__ == "__main__":
    presence()
    sailor_frames()
    crew()
