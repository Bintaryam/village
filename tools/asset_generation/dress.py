"""What people wear ashore: white kandura, white ghutra and a black agal for the men, a black abaya and shayla for the women.
Built from this project's own walking sheets (4 x 4 frames of 16 x 24). Khalfan alone is drawn without an agal."""
from PIL import Image, ImageDraw
from pixels import ROOT

NPC = ROOT / "assets/npc"


def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) + (255,)
def lum(p): return (p[0] * 3 + p[1] * 6 + p[2]) / 10


def man(name, skin, shade, beard, full=False, head=None, stoop=False):
    im = Image.open(ROOT / "assets/sprites/player.png").convert("RGBA")
    light, dark = rgb(skin), rgb(shade)
    for y in range(96):
        for x in range(64):
            p = im.getpixel((x, y))
            if p[3] and y % 24 < 20 and p[0] > p[2] * 1.45 and lum(p) > 60:
                im.putpixel((x, y), light if lum(p) > 125 else dark)
    d = ImageDraw.Draw(im)
    hair = rgb(beard)
    for row in range(4):
        for frame in range(4):
            x, y = frame * 16, row * 24
            # The agal sits across every fold and shows at walking size.
            if not head:
                for px in range(16):
                    for py in range(1, 5):
                        p = im.getpixel((x + px, y + py))
                        if p[3] and lum(p) < 80: im.putpixel((x + px, y + py), rgb("#1d1a1e"))
            if row == 0:
                d.line((x + 6, y + 8, x + 9, y + 8), fill=hair)
                if full:
                    d.line((x + 5, y + 7, x + 5, y + 8), fill=hair); d.line((x + 10, y + 7, x + 10, y + 8), fill=hair)
                    d.line((x + 6, y + 9, x + 9, y + 9), fill=hair)
            elif row in (1, 2):
                a = 4 if row == 1 else 9
                d.line((x + a, y + 8, x + a + 2, y + 8), fill=hair)
                if full: d.line((x + a + (1 if row == 1 else 0), y + 9, x + a + (2 if row == 1 else 1), y + 9), fill=hair)
            if head:
                top = head.crop((x, y, x + 16, y + 8))
                im.paste((0, 0, 0, 0), (x, y, x + 16, y + 9))
                im.alpha_composite(top, (x, y))
                if row != 3:
                    d.line((x + 5, y + 8, x + 10, y + 8), fill=hair)
                    d.line((x + 6, y + 9, x + 9, y + 9), fill=hair)
                else: d.line((x + 5, y + 8, x + 10, y + 8), fill=dark)
            if stoop:
                part = im.crop((x, y, x + 16, y + 10))
                im.paste((0, 0, 0, 0), (x, y, x + 16, y + 10))
                im.paste(part, (x, y + 1))
    im.save(NPC / f"{name}.png")


def woman(name, source, edge, skin=None):
    im = Image.open(NPC / f"{source}.png").convert("RGBA")
    for y in range(96):
        for x in range(64):
            p = im.getpixel((x, y))
            if not p[3] or (p[0] > p[2] * 1.45 and lum(p) > 60) and y % 24 > 3 and not cloth_like(p, source): 
                if p[3] and skin and lum(p) > 60:
                    im.putpixel((x, y), rgb(skin[0]) if lum(p) > 125 else rgb(skin[1]))
                continue
            t = min(1, max(0, (lum(p) - 45) / 90))
            a, b = rgb("#1a181d"), rgb(edge)
            im.putpixel((x, y), tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,))
    im.save(NPC / f"{name}.png")


def cloth_like(p, source):
    return source == "woman_brown" and lum(p) < 115


def white(name):
    """Boys wear the same white as their fathers."""
    im = Image.open(NPC / f"{name}.png").convert("RGBA")
    for y in range(96):
        for x in range(64):
            p = im.getpixel((x, y))
            if p[3] and 8 < y % 24 < 21 and lum(p) > 128 and not (p[0] > p[2] * 1.45):
                t = min(1, (lum(p) - 128) / 85)
                im.putpixel((x, y), tuple(round(a + (b - a) * t) for a, b in zip((190, 186, 176), (250, 240, 222))) + (255,))
    im.save(NPC / f"{name}.png")


def main():
    man("yousef", "#a46e4e", "#85563f", "#241c1e")
    man("matar", "#8f5a40", "#744533", "#8d8178", full=True)
    man("salem", "#b87a52", "#905e47", "#5d4f49", full=True)
    man("juma_land", "#b0714b", "#885339", "#241c1e", full=True)
    man("hamad", "#c08a63", "#96664a", "#e4dccd", full=True, stoop=True)
    man("sultan", "#c98d62", "#9b6646", "#3a2b26")
    man("khalfan", "#8f5a40", "#6d4031", "#2a2020", full=True, head=Image.open(NPC / "sailor.png").convert("RGBA"))
    woman("alya", "woman_indigo", "#4d4f5e")
    woman("maryam", "woman_indigo", "#57504f", ("#a86d49", "#84523a"))
    white("mohammed")
    white("saeed")


if __name__ == "__main__":
    main()
