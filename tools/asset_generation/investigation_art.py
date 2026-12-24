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
    image.save(OUT/"open_water.png")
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


def burial_patch(draw, damp=False):
    fill, dark, light = ('#a58b68', '#836f57', '#c0a27b') if damp else ('#c29d71', '#a47e53', '#dfbb89')
    polygon(draw, [(1,9),(4,5),(10,3),(18,4),(23,8),(21,12),(13,14),(4,13)], fill)
    for x,y,length in [(3,9,4),(6,6,3),(14,5,5),(17,10,4),(9,12,5)]:
        line(draw, [(x,y),(x+length,y)], dark if y%2 else light)


def savings_site(draw):
    burial_patch(draw)
    for x,y in [(4,8),(10,4),(16,8)]:
        polygon(draw, [(x,y+2),(x+1,y),(x+4,y),(x+5,y+3),(x+2,y+4)], '#ac9b82')
        line(draw,[(x+1,y),(x+4,y)],'#f0dfb9')


def cord_site(draw):
    burial_patch(draw)
    line(draw, [(7,10),(9,8),(14,8),(16,6)], '#70523e', 2)
    line(draw, [(7,9),(9,7),(14,7),(16,5)], '#b68862')


def fossil_site(draw):
    burial_patch(draw)
    polygon(draw,[(11,10),(10,7),(13,5),(17,6),(19,9),(15,11)],'#9d8d70')
    line(draw,[(12,8),(13,6),(16,6),(17,8),(15,9)],'#e5ca9d')


def coral_site(draw):
    burial_patch(draw, True)
    line(draw,[(11,9),(13,7),(13,5)],'#a64d57',2)
    line(draw,[(13,7),(16,6)],'#e78c79')
    box(draw,(13,5,2,1),'#f0ae83')


def savings_find(draw):
    polygon(draw,[(4,2),(10,2),(10,5),(13,10),(11,14),(3,14),(1,11),(4,5)],'#896149')
    polygon(draw,[(5,3),(9,3),(9,6),(11,10),(9,12),(3,12),(3,9)],'#bb8e5c')
    line(draw,[(3,5),(10,5)],'#e0b981')
    draw.ellipse((4,8,10,12),fill='#dba952',outline='#8d633b')
    line(draw,[(6,8),(8,8)],'#f3d487')


def cord_find(draw):
    draw.ellipse((2,4,13,14),outline='#614b3b',width=2)
    draw.ellipse((3,4,13,13),outline='#b08b61')
    line(draw,[(7,5),(5,3),(3,3),(2,1)],'#c7a578',2)
    for x,y in [(4,4),(11,6),(10,12),(3,10)]: box(draw,(x,y,1,1),'#e0bf8d')


def fossil_find(draw):
    polygon(draw,[(1,11),(2,5),(6,2),(10,2),(14,6),(13,12),(9,14),(4,14)],'#948365')
    polygon(draw,[(3,11),(3,6),(7,3),(10,3),(12,6),(12,10),(9,13),(5,13)],'#bdab89')
    line(draw,[(4,10),(4,7),(7,4),(10,5),(11,8),(9,11),(6,10),(6,7),(8,6),(9,8),(8,9)],'#e6d2aa')


def coral_find(draw):
    for points,colour in [
        ([(7,14),(7,8),(4,5),(4,2)],'#bf5862'),
        ([(7,10),(10,6),(13,5)],'#d76e70'),
        ([(7,12),(11,11),(13,9)],'#af536c'),
        ([(7,8),(8,4),(8,1)],'#eb987e'),
        ([(5,7),(2,7),(1,5)],'#e18579'),
    ]:
        line(draw,points,colour,2)
    for x,y in [(4,2),(8,1),(13,5),(1,5)]: box(draw,(x,y,2,1),'#f4bc9b')
    line(draw,[(4,14),(10,14)],'#a45d69',2)


def mooring_post(draw):
    line(draw,[(3,16),(8,16)],'#816a51',2)
    box(draw,(3,3,5,13),'#735a48')
    box(draw,(3,3,1,11),'#aa8661')
    box(draw,(4,2,4,2),'#b8926b')
    line(draw,[(2,7),(8,8)],'#c0a37b',2)
    line(draw,[(1,10),(4,9),(8,10)],'#9f815e')


def swimmer(draw, frame):
    # The water cuts across the figure at elbow height.
    arm = (1,3,4)[frame]
    line(draw,[(2,8),(5,7),(11,7),(15,8)], '#658d89')
    box(draw,(7,2,3,3),'#a08e81')
    box(draw,(7,2,3,1),'#454a4c')
    polygon(draw,[(5,6),(7,5),(10,5),(12,6),(11,8),(6,8)],'#7c7772')
    line(draw,[(5,6),(3,arm+3),(1,arm+4)],'#91877d')
    line(draw,[(11,6),(13,8-arm),(15,9-arm)],'#91877d')
    line(draw,[(3,9),(8,8),(13,9)], '#9eb6a9')


def buried_things():
    for name,paint in [('savings_site',savings_site),('cord_site',cord_site),
                       ('fossil_site',fossil_site),('coral_site',coral_site)]:
        art(name,(25,16),paint)
    for name,paint in [('savings_find',savings_find),('cord_find',cord_find),
                       ('fossil_find',fossil_find),('coral_find',coral_find)]:
        art(name,(16,16),paint)
    art('mooring_post',(11,18),mooring_post)
    for frame in range(3):
        art(f'swimmer_{frame}',(17,11),lambda d,f=frame: swimmer(d,f))


if __name__ == '__main__':
    sea()
    art('shovel',(22,22),shovel)
    art('sailor_bundle',(22,14),stones)
    art('loose_button',(22,14),sand)
    art('excavated',(22,14),hole)
    art('button',(12,12),lambda d: (d.ellipse((2,2,10,10),fill='#aaa494',outline='#635e53'),box(d,(5,5,3,2),'#635e53')))
    for i,(hide,lit) in enumerate([('#82736a','#a49380'),('#a3947e','#bcb198'),('#71675f','#98877b')]):
        art('donkey_%d'%i,(28,23),lambda d,h=hide,l=lit: donkey(d,h,l))
    buried_things()
