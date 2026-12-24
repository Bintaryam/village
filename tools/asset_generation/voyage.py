"""Original hand-placed 384x216 deck and dwelling. Run from repository root."""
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
        d.rectangle((x-10,y-13,x+10,y-2),'#b49c76')
        d.rectangle((x-4,y-19,x+4,y-10),ink)
        d.line((x-8,y-19,x+8,y-19),bone)
    else:
        d.rectangle((x-10,y-12,x+10,y-2),light)
        for v in (-12,-8,-4):
            d.line((x-10,y+v,x+10,y+v),teak)
        d.rectangle((x-2,y-23,x+2,y-7),ink)
        d.rectangle((x-3,y-16,x+3,y-14),'#d4634c')
        d.line((x+2,y-22,x+9,y-12),bone)
    d.line((x-9,y-20,x-5,y-24),'#a9ded1')

pane = Image.new('RGBA',(25,29))
mirror(ImageDraw.Draw(pane),12,28,False)
pane.save(out/'deck_mirror.png')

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
# Split mast and cleanly severed lashings
d.polygon([(154,94),(154,30),(159,33),(161,45),(165,27),(167,94)],ink)
d.line((156,34,156,91),light,2)
d.line((164,36,164,91),teak,3)
for i in (56,60,64):
    d.line((152,i+2,168,i),'#b94236',3)
    d.line((152,i+1,168,i-1),'#f39163')
d.line((167,61,181,67,188,65),'#b94236',3)
for x in (172,178,184):
    d.line((x,82,x-3,88,x,95),ink,3)
    d.line((x,82,x-3,88,x,95),bone)
object_at('furniture/basket',228,79)
object_at('furniture/rope',244,78)
d.ellipse((229,79,239,85),'#a9a397',ink)
object_at('furniture/chest',112,139)
d.rectangle((119,130,128,135),bone,ink)
for x in range(120,129,2):
    d.point((x,135),teak)
d.ellipse((93,127,102,134),'#e7d6ad',ink)
d.rectangle((95,128,97,130),'#a77054')
# Port and starboard ends of the same braided line
for x,n in [(178,5),(219,14)]:
    object_at('furniture/rope',x,145)
    d.line((x,144,x,184),ink,3)
    d.line((x,144,x,184),bone)
    d.line((x-n//2,150,x+n//2,150),bone,3)
    d.arc((x-6,181,x+6,187),0,185,'#8cbbaf')
for x,n in [(188,4),(195,10),(209,4)]:
    d.line((x,137,x+n,137),ink,3)
    d.line((x,137,x+n,137),bone)
d.rectangle((282,85,310,105),ink)
for x in range(284,310,5):
    d.rectangle((x,87,x+3,103),'#528390')
d.rectangle((291,95,299,98),ink,bone)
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
d.rectangle((125,84,129,88),bone,teak)
d.rectangle((141,86,147,89),bone,teak)
object_at('furniture/chest',201,88)
for y in range(78,92,3):
    d.rectangle((192,y,205,y+2),'#405566')
    d.line((192,y,205,y), '#96bbbc')
d.ellipse((202,73,215,80),'#efdfbd',ink)
d.ellipse((204,75,213,78),teak)
d.ellipse((245,93,269,101),'#947053',bone)
object_at('investigation/coral_find',257,98)
d.rectangle((177,150,207,170),ink)
for y in (151,155,159,163,167):
    d.line((180,y,204,y),'#548b93',2)
image.save(out/'dwelling.png')
