"""Original small props and water Foley for the existing village."""
from pathlib import Path
import math
import random
import struct
import wave
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2] / "assets"
SPRITES = {
    "dates_plate": ("............", "..bbbbbbbb..", ".baaaaaaaaa.", ".bacccacca.", ".baccaccaab.", "..bbbbbbbb.."),
    "incense": ("....ss....", "...s......", "....ss....", ".....s....", "...acaa...", "..bbbbbb..", "...bbbb...", "....bb....", "...bbbb..."),
    "falcon": (".....haa", "....ahb.", "...aah..", "..bccb..", ".bbccb..", ".bcbc...", "bb..a...", "b..aa..."),
    "sadu_cushion": ("bbbbbbbbbbb", "aacaacaacaa", "acacacacaca", "aacaacaacaa", "bbbbbbbbbbb"),
    "pearl_scale": ("....aa....", "..aaaaaa..", "..a.aa.a..", ".ac.aa.ca.", "..b.aa.b..", "...bbbb..."),
}
PALETTE = dict(a="#b58a59", b="#624239", c="#8c4a36", h="#ebd2a0", s="#bca695aa")
for name, rows in SPRITES.items():
    image = Image.new("RGBA", (max(map(len, rows)), len(rows)))
    draw = ImageDraw.Draw(image)
    for y, row in enumerate(rows):
        for x, pixel in enumerate(row):
            if pixel in PALETTE:
                draw.point((x, y), fill=PALETTE[pixel])
    image.save(ROOT / "furniture" / f"{name}.png")

rng = random.Random(14)
rate = 22050
filtered = 0.0
with wave.open(str(ROOT / "audio" / "pour.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    samples = []
    for frame in range(int(rate * .72)):
        t = frame / rate
        filtered = .75 * filtered + .25 * rng.uniform(-1, 1)
        envelope = math.sin(math.pi * t / .72)**2
        ripples = .6 + .25 * math.sin(2 * math.pi * (21*t + 9*t*t))
        samples.append(int(3800 * envelope * ripples * filtered))
    stream.writeframes(struct.pack(f"<{len(samples)}h", *samples))
