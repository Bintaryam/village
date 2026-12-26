"""Turns Jersey 20 Regular (OFL, github.com/scfried/soft-type-jersey) into the large-print bitmap font.
Two-pixel strokes and a taller letter than the ordinary face, for the Text size setting.
Usage: large_font.py path/to/jersey-20-latin-400-normal.ttf"""
import sys
from pathlib import Path
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont
OUT = Path(__file__).resolve().parents[2] / "assets/fonts"
EM, ASCENT, HEIGHT = 20, 15, 22
text = "".join(map(chr, range(32, 127))) + "’‘“”…–—éèáíóú·×"
cmap = TTFont(sys.argv[1]).getBestCmap(); face = ImageFont.truetype(sys.argv[1], EM, layout_engine=ImageFont.Layout.BASIC)
sheet = Image.new("RGBA", (256, 192), (255, 255, 255, 0)); x = y = 1; rows = []
for char in text:
    if ord(char) not in cmap: continue
    advance = round(face.getlength(char))
    glyph = Image.new("1", (advance + 8, HEIGHT)); ImageDraw.Draw(glyph).text((4, ASCENT), char, font=face, fill=1, anchor="ls")
    glyph = glyph.convert("L"); box = glyph.getbbox() or (4, 0, 5, 1); part = glyph.crop(box)
    if x + part.width + 1 > sheet.width: x = 1; y += HEIGHT
    sheet.paste(Image.merge("RGBA", [Image.new("L", part.size, 255)] * 3 + [part]), (x, y))
    rows.append(f"char id={ord(char)} x={x} y={y} width={part.width} height={part.height} xoffset={box[0]-4} yoffset={box[1]} xadvance={advance} page=0 chnl=15"); x += part.width + 1
sheet.save(OUT / "red_island_large.png")
(OUT / "red_island_large.fnt").write_text("\n".join([
    f'info face="Red Island Large" size={EM} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
    f"common lineHeight=19 base={ASCENT} scaleW={sheet.width} scaleH={sheet.height} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
    'page id=0 file="red_island_large.png"', f"chars count={len(rows)}"] + rows) + "\n")
