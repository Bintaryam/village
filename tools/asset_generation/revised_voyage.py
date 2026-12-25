"""Native artwork for the revised voyage. Run after the base art generators.

Original Red Island assets under existing project terms. This supersedes the
deck, dwelling and mirror output of voyage.py, keeping its seeded hull,
deck planks and dwelling geometry. Reuses sailor.png, the basket, rope,
coffee pot and excavated coral. Python 3.12 and Pillow 13, no external art.
"""
from random import Random
from PIL import Image, ImageDraw
from pixels import ROOT

out = ROOT / 'assets/investigation'
rng = Random(89)
ink, teak, light, bone = '#392f33', '#825340', '#b98759', '#ead6a6'

def object_at(name, x, y):
    prop = Image.open(ROOT / 'assets' / (name + '.png')).convert('RGBA')
    image.alpha_composite(prop, (x-prop.width//2, y-prop.height))


def mirror(d, x, y, room):
    d.rectangle((x-12,y-28,x+12,y),ink)
    d.rectangle((x-10,y-26,x+10,y-2), '#487782')
    d.line((x-12,y-28,x+12,y-28),light)
    for side in (-11,11):
        d.line((x+side,y-26,x+side,y-2),teak)
        for v in (-24,-4):
            d.point((x+side,y+v),bone)
    if room:
        # Warm wall opposite, low threshold and folded mat.
        d.rectangle((x-10,y-26,x+10,y-2),'#c3a67f')
        d.rectangle((x-10,y-12,x+10,y-2),'#997756')
        d.rectangle((x-5,y-22,x+4,y-10),teak,ink)
        d.line((x-7,y-22,x+6,y-22),bone)
        d.rectangle((x-6,y-7,x+6,y-4),'#754e42',light)
        d.point((x+2,y-16),bone)
    else:
        # Planks and two timber uprights against cold horizontal ripples.
        d.line((x-10,y-21,x-3,y-21),'#8fbab8')
        d.line((x+4,y-17,x+9,y-17),'#8fbab8')
        d.rectangle((x-10,y-12,x+10,y-2),light)
        for v in (-12,-8,-4):
            d.line((x-10,y+v,x+10,y+v),teak)
        for post in (-7,6):
            d.rectangle((x+post,y-17,x+post+2,y-11),ink)
            d.line((x+post,y-17,x+post+2,y-17),bone)
        d.line((x-4,y-12,x-8,y-2),teak)
        d.line((x+2,y-12,x+5,y-2),teak)
    d.line((x-9,y-20,x-5,y-24),'#d7ebcf')


for name in ('plain_mirror','deck_mirror'):
    pane = Image.new('RGBA',(25,29))
    mirror(ImageDraw.Draw(pane),12,28,name == 'plain_mirror')
    pane.save(out/f'{name}.png')


def coral_sill(x, y):
    # The same living material rises between water-darkened planks at each end.
    d.ellipse((x-14,y-8,x+14,y+2),'#493e37')
    d.ellipse((x-13,y-9,x+13,y),'#385e64')
    for dx, dy in ((-9,-3), (8,-4), (-1,1)):
        object_at('investigation/coral_find', x+dx, y+dy)
    d.line((x-6,y,x-1,y), '#91b3a5')
    d.line((x+4,y-1,x+10,y-1), '#75978d')


image = Image.new('RGBA',(384,216),'#345863')
d = ImageDraw.Draw(image)
for _ in range(540):
    x,y = rng.randrange(384),rng.randrange(216)
    d.line((x,y,x+rng.randint(2,16),y),rng.choice(('#3b616a','#477178','#2f535f')))
outline = [(37,52),(89,41),(254,41),(310,59),(365,102),(311,150),(254,166),(88,166),(37,150)]
for dy,colour in [(16,'#285263'),(11,ink),(7,teak),(4,ink),(0,light)]:
    d.polygon([(x,y+dy) for x,y in outline],colour)
mask = Image.new('1',image.size)
ImageDraw.Draw(mask).polygon([(46,59),(90,48),(250,48),(305,66),(353,103),(304,143),(250,159),(88,159),(46,145)],1)
timber = Image.new('RGBA',image.size)
boards = ImageDraw.Draw(timber)
for y in range(45,164,7):
    for x in range(-rng.randrange(57),384,57):
        boards.rectangle((x,y,x+56,y+6),rng.choice(('#93674f','#9a6a4b','#956649')),outline='#79513f')
        boards.line((x+1,y+1,x+55,y+1),light)
        boards.point((x+3,y+3),ink)
        boards.line((x+11,y+4,x+rng.randint(15,38),y+4),teak)
image.paste(timber,mask=mask)
for x in (93,126,207,252):
    for y in (42,164):
        d.rectangle((x-3,y-8,x+3,y+1),ink)
        d.rectangle((x-2,y-8,x+2,y-6),light)
mirror(d,68,96,True)
# Sleeping mats and rolled cloth at the crew's place.
for i, edge in enumerate(('#526357','#66544c','#4e5f69')):
    x = 92 + 12*i
    y = 117 + (2,0,3)[i]
    d.rectangle((x+1,y+2,x+11,y+21),'#684736')
    d.rectangle((x,y,x+10,y+20),'#d8b680',edge)
    for row in range(2,19,3):
        d.line((x+1,y+row,x+9,y+row),'#c49f71')
    d.rectangle((x+1,y+1,x+9,y+5),bone,teak)
    d.line((x+2,y+2,x+8,y+2),'#f1dbab')
    d.rectangle((x,y+15,x+10,y+19),edge)
    d.line((x+1,y+16,x+9,y+16),'#d5c299')
# Basket, attached diving weight and neatly coiled spare line.
object_at('furniture/basket',228,79)
object_at('furniture/rope',244,78)
d.line((247,76,245,81,236,83),bone)
d.ellipse((229,79,239,85),'#a9a397',ink)
d.line((232,80,237,80),'#ddd4b5')
d.line((234,79,234,85),teak)
coral_sill(296,103)
image.save(out/'dhow.png')

image = Image.new('RGBA',(384,216),'#1d3c49')
d = ImageDraw.Draw(image)
for rect,color in [((72,31,318,188),'#18333c'),((68,26,313,180),'#517475'),((73,33,308,174),'#81a49a'),((81,46,300,169),'#476569'),((83,66,298,167),'#9d9b80')]:
    d.rounded_rectangle(rect,13,color)
for _ in range(470):
    x,y=rng.randrange(91,285),rng.randrange(73,160)
    d.line((x,y,x+rng.randrange(4),y),rng.choice(('#928f74','#aba78b')))
for x in (102,180,258):
    d.rectangle((x,35,x+25,60),'#335965',bone)
    for i in (6,13,20):
        d.line((x+i,36,x+i,60),'#88afa0')
for x in (118,150):
    d.rectangle((x-12,91,x+12,137),'#80534b',ink)
    for y in (94,98,130,134):
        d.line((x-11,y,x+11,y),bone)
    d.rectangle((x-10,100,x+10,107),'#cba976')
object_at('furniture/dallah',135,90)
d.ellipse((124,83,132,88),teak,bone)
for x,y in ((126,85),(129,84),(128,86)):
    d.line((x,y,x+1,y),ink)
for y in range(78,92,3):
    d.rectangle((192,y,205,y+2),'#405566')
    d.line((192,y,205,y), '#96bbbc')
d.ellipse((202,73,215,80),'#efdfbd',ink)
d.ellipse((204,75,213,78),teak)
d.ellipse((245,93,269,101),'#947053',bone)
object_at('investigation/coral_find',257,98)
coral_sill(192,161)
image.save(out/'dwelling.png')

# Use the sailor's own direction and walk frames. Vary head-wrap folds,
# facial hair, shirts, exposed skin and woven stripes without moving the feet.
source = Image.open(ROOT/'assets/npc/sailor.png').convert('RGBA')
base = ['bc825c','905e47','795744','634c3c','a9977c',
        'c3b792','ded0aa','969683','638080','405c62','95a39a','c4c5a6']
variants = [
    ['995e42','804e3b','693f33','51392d','80533f',
     'e2dabe','faf0cf','b7b195','927357','614a3f','c9a174','e1c797'],
    ['d39a6a','996543','906548','6d4833','ac8761',
     '819a96','acc2b6','587571','b5a278','796748','ded2ab','eee0bf'],
    ['ac7050','8e563d','774a38','5f3d32','89604c',
     'b2a483','dfcbab','978667','525d71','3d4255','a6b3b2','7b8d9a']
]

def colour(value):
    return tuple(bytes.fromhex(value+'ff'))


for number, tones in enumerate(variants,1):
    palette = dict(zip(map(colour,base),map(colour,tones)))
    sheet = source.copy()
    for y in range(sheet.height):
        for x in range(sheet.width):
            c = source.getpixel((x,y))
            sheet.putpixel((x,y),palette.get(c,c))
    brush = ImageDraw.Draw(sheet)
    for row in range(4):
        for frame in range(4):
            x,y = frame*16, row*24
            bob = y + int(frame==2)
            if number == 1:
                brush.line((x+5,bob+4,x+9,bob+4),'#c6c1ae')
                brush.line((x+5,y+20,x+10,y+20),'#e1c797')
            elif number == 2:
                brush.line((x+6,bob+2,x+9,bob+2),'#f8f4e5')
                if row < 3:
                    brush.line((x+6,bob+9,x+9,bob+9),'#765044')
                brush.line((x+6,y+17,x+6,y+21),'#eee0bf')
            else:
                if row < 3:
                    brush.line((x+6,bob+9,x+9,bob+9),'#b2ad99')
                    brush.line((x+7,bob+10,x+8,bob+10),'#928c7e')
                brush.line((x+5,y+18,x+10,y+18),'#a6b3b2')
    sheet.save(ROOT/f'assets/npc/diver_{number}.png')
