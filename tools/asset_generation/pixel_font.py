"""Turns Handjet Regular (OFL, github.com/rosettatype/Handjet) into an exact 17 px bitmap font.
Handjet is drawn on a 480-unit module; one module becomes one game pixel, so no stroke is ever doubled.
Usage: pixel_font.py path/to/handjet-latin-400-normal.ttf"""
import sys
from pathlib import Path
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont
OUT = Path(__file__).resolve().parents[2] / "assets/fonts"
SCALE = 16
EM = 17
text = "".join(map(chr, range(32, 127))) + "’‘“”…–—éèáíóúāīūḥṣḍṭẓʿʾ·"
font = TTFont(sys.argv[1]); cmap = font.getBestCmap(); widths = font["hmtx"]
draw_font = ImageFont.truetype(sys.argv[1], EM * SCALE, layout_engine=ImageFont.Layout.BASIC)
ASCENT, HEIGHT = 14, 20
sheet = Image.new("RGBA", (256, 160), (255, 255, 255, 0)); x = y = 1; rows = []
for char in text:
    if ord(char) not in cmap: continue
    advance = round(widths[cmap[ord(char)]][0] / 480)
    big = Image.new("L", ((advance + 6) * SCALE, HEIGHT * SCALE)); ImageDraw.Draw(big).text((3 * SCALE, ASCENT * SCALE), char, font=draw_font, fill=255, anchor="ls")
    glyph = Image.new("L", (advance + 6, HEIGHT))
    for gy in range(HEIGHT):
        for gx in range(advance + 6):
            if big.getpixel((gx * SCALE + SCALE // 2, gy * SCALE + SCALE // 2)) > 127: glyph.putpixel((gx, gy), 255)
    box = glyph.getbbox() or (3, 0, 4, 1)
    part = glyph.crop(box)
    if x + part.width + 1 > sheet.width: x = 1; y += HEIGHT
    sheet.paste(Image.merge("RGBA", [Image.new("L", part.size, 255)] * 3 + [part]), (x, y))
    rows.append(f"char id={ord(char)} x={x} y={y} width={part.width} height={part.height} xoffset={box[0]-3} yoffset={box[1]} xadvance={advance} page=0 chnl=15")
    x += part.width + 1
sheet.save(OUT / "red_island_17.png")
(OUT / "red_island_17.fnt").write_text("\n".join([
    f'info face="Red Island 17" size={EM} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
    f"common lineHeight={HEIGHT-2} base={ASCENT} scaleW={sheet.width} scaleH={sheet.height} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
    'page id=0 file="red_island_17.png"', f"chars count={len(rows)}"] + rows) + "\n")
