"""Gives each speaking villager a walking sprite that matches their portrait.
Recolours the project's own 4x4 sheets (16x24 frames); no outside art is used."""
from pathlib import Path
from PIL import Image
import colorsys
NPC = Path(__file__).resolve().parents[2] / "assets/npc"

def sheet(name): return Image.open(NPC / f"{name}.png").convert("RGBA")
def light(p): return (p[0] * 3 + p[1] * 6 + p[2]) / 10
def cloth(p): return p[3] and max(p[:3]) - min(p[:3]) < 50 and light(p) > 140
def ramp(p, dark, bright):
    t = min(1, max(0, (light(p) - 120) / 130))
    return tuple(round(a + (b - a) * t) for a, b in zip(dark, bright)) + (255,)

def frames(im, change):
    out = im.copy()
    for fy in range(4):
        for fx in range(4):
            box = im.crop((fx * 16, fy * 24, fx * 16 + 16, fy * 24 + 24))
            top = box.getbbox()[1]
            for y in range(24):
                for x in range(16):
                    p = box.getpixel((x, y))
                    if p[3]:
                        q = change(p, x, y - top, fy)
                        if q is not None: out.putpixel((fx * 16 + x, fy * 24 + y), q)
    return out

def shirt(dark, bright, turban=None, legs=17):
    def change(p, x, y, row):
        if y < 8: return ramp(p, *turban) if turban and cloth(p) else None
        skin = p[0] > p[2] * 1.45
        if y < legs - 3 and not skin and light(p) > 70: return ramp(p, dark, bright)
    return change

def boy(hair, robe=None):
    def change(p, x, y, row):
        skin = p[0] > p[2] * 1.45 and light(p) > 60
        if y < 8 and not skin:
            keep = y < 5 if row != 3 else y < 7
            if light(p) < 80 and 1 < y < 7 and row != 3: return hair + (255,) if y < 3 else None
            return (hair + (255,)) if keep else (0, 0, 0, 0)
        if robe and not skin and light(p) > 120: return ramp(p, *robe)
    return change

def merchant(p, x, y, row):
    if y < 8:
        if light(p) < 80 and y < 5: return (214, 196, 158, 255)
        return ramp(p, (178, 152, 108), (236, 217, 176)) if cloth(p) else None
    if cloth(p): return ramp(p, (112, 128, 96), (190, 202, 164))

for name, source, change in [
    ("juma", "diver_1", shirt((120, 44, 40), (196, 84, 68))),
    ("obaid", "diver_3", shirt((140, 122, 88), (214, 196, 156), ((150, 108, 58), (216, 172, 104)))),
    ("saeed", "boy_cream", boy((44, 30, 28))),
    ("mohammed", "boy_green", boy((58, 38, 30), ((150, 132, 104), (218, 202, 170)))),
    ("yousef", "man_white", merchant),
]:
    frames(sheet(source), change).save(NPC / f"{name}.png")
