"""Original native-scale modular villagers for Red Island (Python/Pillow)."""
from pathlib import Path
import math, random, struct, wave
from PIL import Image, ImageDraw
from pixels import ROOT, box, line, polygon


def worker(row, frame, woman=False, shade=0):
    im=Image.new('RGBA',(16,24)); d=ImageDraw.Draw(im)
    bob=1 if frame==2 else 0
    stride=(0,-1,0,1)[frame]
    skin,skin_dark='#bc825c','#905e47'
    if woman:
        base,light,dark=(('#424953','#66717b','#303b43'),('#53604f','#78816a','#354b42'),('#655049','#8b6b58','#453d3a'))[shade]
        for x in (5,9): box(d,(x,21,2,3 if x==5+stride else 2),'#634c3c')
        polygon(d,[(5,8+bob),(10,8+bob),(12,12),(13,21),(3,21),(4,13)],base)
        line(d,[(5,12),(5,17),(4,20)],light)
        polygon(d,[(9,12),(11,14),(12,21),(9,21)],dark)
        box(d,(3,12+bob,2,4+stride),base);box(d,(11,12+bob,2,4-stride),base)
        box(d,(3,16+bob+stride,2,2),skin);box(d,(11,16+bob-stride,2,2),skin_dark)
        polygon(d,[(4,4+bob),(6,2+bob),(9,2+bob),(11,4+bob),(12,11+bob),(10,13+bob),(4,11+bob)],base)
        line(d,[(4,5+bob),(5,3+bob),(8,2+bob)],light)
        if row!=3:
            box(d,(7 if row in (1,2) else 5,5+bob,5,4),skin)
            box(d,(9 if row in (1,2) else 6,6+bob,1,1),'#433c37')
            if row==0: box(d,(9,6+bob,1,1),'#433c37')
            box(d,(6,8+bob,3,1),skin_dark)
        else: line(d,[(9,4+bob),(10,9+bob),(9,12+bob)],light)
        for y in (15,19): d.point((5,y),fill='#a58e71')
    else:
        # Maritime shirt and waist wrap have separate, readable silhouettes.
        box(d,(5+stride,21,2,3),'#795744');box(d,(9-stride,21,2,3),'#634c3c')
        polygon(d,[(5,15),(10,15),(12,21),(4,21)],'#638080')
        line(d,[(4,16),(10,16)],'#c4c5a6');line(d,[(5,19),(11,19)],'#95a39a')
        box(d,(9,17,2,4),'#405c62');box(d,(6,20,3,1),'#405c62')
        polygon(d,[(5,9+bob),(10,9+bob),(12,11+bob),(11,15),(4,15),(3,11+bob)],'#c3b792')
        box(d,(9,11+bob,2,4),'#969683');line(d,[(5,10+bob),(5,13+bob)],'#ded0aa')
        box(d,(3,12+bob+stride,2,4),skin);box(d,(11,12+bob-stride,2,4),skin_dark)
        box(d,(5,4+bob,6,5),skin)
        box(d,(6,8+bob,4,2),skin_dark)
        if row!=3:
            box(d,(10 if row in (1,2) else 6,6+bob,1,1),'#433c37')
            if row==0: box(d,(9,6+bob,1,1),'#433c37')
            line(d,[(7,8+bob),(9,8+bob)],'#634c3c')
        else: box(d,(5,5+bob,6,4),'#a9977c')
        # Isama, with overlapping bands and a loose side end; no agal.
        polygon(d,[(4,3+bob),(7,1+bob),(10,2+bob),(12,4+bob),(10,5+bob),(4,5+bob)],'#b89b72')
        line(d,[(4,3+bob),(9,3+bob),(11,4+bob)],'#e0c79c')
        line(d,[(6,2+bob),(10,4+bob)],'#806b53')
        box(d,(11,4+bob,2,5),'#b89b72')
    if row==1: im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    return im


def main():
    target=ROOT/'assets/npc';target.mkdir(exist_ok=True)
    player=Image.open(ROOT/'assets/sprites/player.png').convert('RGBA')
    for name, tint in [('man_white',None),('man_sand',(0.88,.81,.67)),('man_olive',(.67,.76,.65))]:
        image=player.copy()
        if tint:
            pixels=[]
            for r,g,b,a in image.get_flattened_data():
                if r>150 and g>145 and b>130 and abs(r-g)<45:
                    r,g,b=int(r*tint[0]),int(g*tint[1]),int(b*tint[2])
                pixels.append((r,g,b,a))
            image.putdata(pixels)
        image.save(target/f'{name}.png')
    for name,woman,shade in [('sailor',False,0),('woman_indigo',True,0),('woman_olive',True,1),('woman_brown',True,2)]:
        sheet=Image.new('RGBA',(64,96))
        for row in range(4):
            for frame in range(4): sheet.alpha_composite(worker(row,frame,woman,shade),(frame*16,row*24))
        sheet.save(target/f'{name}.png')
    for name,colour in [('child_rust',(1,.70,.59)),('child_green',(.69,.82,.65))]:
        sheet=Image.new('RGBA',(64,96))
        for row in range(4):
            for frame in range(4):
                tile=player.crop((frame*16,row*24,frame*16+16,row*24+24)).resize((12,18),Image.Resampling.NEAREST)
                pixels=[]
                for r,g,b,a in tile.get_flattened_data():
                    if r>150 and g>145 and b>130: r,g,b=int(r*colour[0]),int(g*colour[1]),int(b*colour[2])
                    pixels.append((r,g,b,a))
                tile.putdata(pixels);sheet.alpha_composite(tile,(frame*16+2,row*24+6))
        sheet.save(target/f'{name}.png')
    # Indistinct, original breath-like murmurs. No speech samples or intelligible words.
    rate=22050;duration=8;rng=random.Random(301);buf=[];smooth=0.
    for i in range(rate*duration):
        t=i/rate;smooth=.96*smooth+.04*rng.uniform(-1,1)
        value=0.
        for start,freq in ((.3,137),(1.7,194),(3.1,168),(4.9,220),(6.2,151)):
            age=t-start
            if 0<age<.65:
                env=math.sin(age/.65*math.pi)**2
                value+=(smooth*.24+math.sin(t*math.tau*freq)*.025+math.sin(t*math.tau*freq*2.16)*.009)*env
        value*=min(1,t*2,(duration-t)*2)
        buf.append(struct.pack('<h',int(value*32767)))
    with wave.open(str(ROOT/'assets/audio/crowd.wav'),'wb') as f:
        f.setparams((1,2,rate,0,'NONE','not compressed'));f.writeframes(b''.join(buf))
    print('Built nine modular NPC sheets and original crowd ambience.')

if __name__=='__main__': main()
