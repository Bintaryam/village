"""Original investigation props, dock scene and donkey variants, using native pixels."""
from PIL import Image, ImageDraw
from random import Random
from pixels import ROOT, box, line, polygon
from build_art import pier

OUT = ROOT / 'assets/investigation'
OUT.mkdir(exist_ok=True)
def art(name, size, paint):
    image = Image.new('RGBA', size)
    paint(ImageDraw.Draw(image))
    image.save(OUT / (name + '.png'))

def sea():
    image = Image.new('RGBA', (512, 320), '#45696d')
    draw = ImageDraw.Draw(image)
    rng = Random(41)
    for y in range(320):
        line(draw, [(0,y),(511,y)], (55+y//17,86+y//10,98+y//12))
    for _ in range(1200):
        x,y = rng.randrange(512),rng.randrange(320)
        line(draw, [(x,y),(x+rng.randrange(2,14),y)], rng.choice(('#507577','#42676e','#5c8080','#4a7277')))
    dock = Image.new('RGBA',(896,656))
    pier(ImageDraw.Draw(dock))
    cropped = dock.crop((631,448,750,495))
    pixels = cropped.load()
    for y in range(cropped.height):
        for x in range(cropped.width):
            r, g, b, alpha = pixels[x,y]
            if (r,g,b) == (110,135,115):
                pixels[x,y] = (54,86,89,alpha)
            else:
                pixels[x,y] = (int(r*.84),int(g*.88),int(b*.94),alpha)
    # Repeat an actual board run so the long approach shares the existing pier's grain.
    boards = cropped.crop((36,4,56,31))
    for x in range(0,266,boards.width):
        strip = boards.crop((0,0,min(266-x,boards.width),boards.height))
        image.alpha_composite(strip,(x,146))
    image.alpha_composite(cropped,(266,142))
    image.save(OUT/'sea.png')

def hole(draw):
    draw.ellipse((1,3,19,11),fill='#9b7652')
    draw.ellipse((4,4,16,9),fill='#765943')
    line(draw,[(6,10),(14,10)],'#bf9869')

def stones(draw):
    for x,y in [(3,6),(9,3),(15,7)]:
        box(draw,(x,y,5,3),'#ae905f')
        line(draw,[(x,y),(x+3,y)],'#eadab0')

def sand(draw):
    for x,y in [(3,5),(7,7),(11,6),(14,9)]:
        line(draw,[(x,y),(x+4,y)],'#ad885f')
        line(draw,[(x+1,y-1),(x+4,y-1)],'#e2c38e')

def shovel(draw):
    line(draw,[(5,2),(15,15)],'#624938',2)
    line(draw,[(5,2),(14,14)],'#bb9266')
    box(draw,(3,1,5,2),'#825d40')
    polygon(draw,[(12,15),(16,12),(20,16),(18,20),(15,19)],'#6f7773')
    line(draw,[(16,13),(19,16)],'#abb6a6')

def donkey(draw, hide, lit):
    draw.ellipse((3,17,24,21),fill='#9d8059')
    for x,y in [(8,14),(11,15),(19,14),(21,15)]:
        line(draw,[(x,y),(x,y+5)],'#605247',2)
    polygon(draw,[(5,10),(8,7),(18,8),(23,11),(22,16),(9,16),(5,14)],hide)
    line(draw,[(8,8),(16,8),(20,10)],lit)
    line(draw,[(22,11),(25,12),(25,16)],'#605247')
    polygon(draw,[(8,12),(3,12),(1,9),(3,5),(6,5),(9,8)],hide)
    line(draw,[(4,6),(3,1),(2,2),(3,6)],lit)
    line(draw,[(6,6),(7,1),(8,2),(7,7)],hide)
    box(draw,(2,9,3,3),'#bdb097')
    box(draw,(5,7,1,1),'#312c2b')

sea()
art('shovel',(22,22),shovel)
art('sailor_bundle',(22,14),stones)
art('loose_button',(22,14),sand)
art('excavated',(22,14),hole)
art('button',(12,12),lambda d: (d.ellipse((2,2,10,10),fill='#aaa494',outline='#635e53'),box(d,(5,5,3,2),'#635e53')))
for i,(hide,lit) in enumerate([('#82736a','#a49380'),('#a3947e','#bcb198'),('#71675f','#98877b')]):
    art('donkey_%d'%i,(28,23),lambda d,h=hide,l=lit: donkey(d,h,l))
