"""Original milestone art and synthesized audio; run after build_art.py."""
from pathlib import Path
import json, math, random, struct, wave
from PIL import Image, ImageDraw
from pixels import ROOT, box, line, polygon
from textiles import mat


def sprite(name, size, paint):
    image = Image.new('RGBA', size)
    paint(ImageDraw.Draw(image))
    path = ROOT/'assets/adventure'/f'{name}.png'
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


def basin(d):
    d.ellipse((1,8,30,23), fill='#6e514b')
    d.ellipse((1,5,30,20), fill='#a37d60', outline='#e3c591')
    d.ellipse((5,8,26,17), fill='#346b75', outline='#805b47')
    line(d, [(13,10),(18,10),(21,12)], '#79b6a5')
    for x,y in ((6,5),(24,5),(6,19),(24,19)):
        box(d,(x,y,2,2),'#a36653')


def shutter(d):
    box(d,(1,1,22,20),'#4d3e36')
    for x in (2,14):
        box(d,(x,2,8,17),'#805b47')
        for y in (5,9,13): line(d,[(x+1,y),(x+6,y)],'#ae8057')
    box(d,(10,10,4,2),'#d5b78d')


def tray(d):
    d.ellipse((1,3,25,16),fill='#6e514b')
    d.ellipse((1,1,25,14),fill='#ae8057',outline='#e3c591')
    d.ellipse((5,3,21,12),fill='#95a36e',outline='#805b47')
    polygon(d,[(13,4),(17,7),(13,11),(9,7)],'#dedbca')


def main():
    def fissure(d):
        rng=random.Random(410271)
        top=[(x,3+rng.randrange(3)) for x in range(0,194,4)]
        bottom=[(x,13+rng.randrange(3)) for x in range(193,-1,-4)]
        polygon(d,top+bottom,'#292d40')
        line(d,top,'#c0afb4')
        for x in range(5,192,13): line(d,[(x,7),(x+4,7),(x+4,10)],'#465765')
    sprite('fissure',(194,20),fissure)
    sprite('basin',(32,25),basin)
    sprite('shutter',(24,23),shutter)
    sprite('tray',(27,18),tray)
    sprite('fragment',(24,14),lambda d: mat(d,1,2,21,9,'majlis'))
    sprite('runner',(72,27),lambda d: mat(d,1,2,69,23,'majlis'))
    sprite('screen',(52,38),lambda d: (mat(d,2,2,46,31,'sleep'),box(d,(0,0,2,38),'#805b47'),box(d,(49,0,2,38),'#805b47')))
    sprite('silhouette',(16,28),lambda d: (polygon(d,[(5,5),(10,5),(11,12),(14,26),(1,26),(4,12)],'#414a51'),d.ellipse((4,0,11,7),fill='#414a51')))
    # Material-specific moonlit counterparts retain pixel marks and dimensions.
    for folder in ('architecture','environment','furniture'):
        for source in (ROOT/'assets'/folder).glob('*.png'):
            image=Image.open(source).convert('RGBA')
            def tint(p):
                r,g,b,a=p
                if a==0: return p
                lum=.30*r+.55*g+.15*b
                if g>r*1.03 and g>b*.98: return (int(lum*.52),int(lum*.78),int(lum*.74),a)
                if r>g*1.25 and r>b*1.3: return (int(lum*.86),int(lum*.57),int(lum*.67),a)
                return (int(lum*.65),int(lum*.69),int(lum*.80),a)
            image.putdata([tint(p) for p in image.getdata()])
            if source.stem=='village_ground':
                d=ImageDraw.Draw(image)
                # Still, crosswise sea strata contradict the living Gulf's waves.
                for y in range(0,656,13):
                    line(d,[(778,y),(895,y)],'#82778d')
                for x in (794,831,873):
                    line(d,[(x,0),(x,655)],'#3d4b60')
            if source.stem.endswith('_courtyard'):
                d=ImageDraw.Draw(image)
                for y in (101,104): line(d,[(150,y),(228,y)],'#c6b5b0')
            target=ROOT/'assets/other'/folder/source.name
            target.parent.mkdir(parents=True,exist_ok=True)
            image.save(target)
    audio=ROOT/'assets/audio'
    audio.mkdir(exist_ok=True)
    rng=random.Random(410271)
    rate=22050
    for name,duration in [('shore',8),('hollow',8),('step',.10),('wood',.20),('chime',1.6),('motif',5)]:
        values=[]; smooth=0.
        for i in range(int(rate*duration)):
            t=i/rate; envelope=min(1,t/.15,(duration-t)/.35) if duration>1 else math.exp(-t*32)
            smooth=.96*smooth+.04*rng.uniform(-1,1)
            if name=='shore': value=smooth*(.35+.17*math.sin(t*math.tau/8))
            elif name=='hollow': value=smooth*.15+math.sin(t*math.tau*73.416)*.012
            elif name=='step': value=rng.uniform(-1,1)*.13*envelope
            elif name=='wood': value=(smooth+math.sin(t*math.tau*160)*.15)*envelope
            elif name=='chime': value=(math.sin(t*math.tau*440)+.3*math.sin(t*math.tau*659.255))*.10*math.exp(-t*3)
            else:
                value=0
                for start,freq in ((0,293.665),(1,329.628),(2.5,440)):
                    if t>=start:
                        age=t-start
                        value+=math.sin(age*math.tau*freq)*.055*math.exp(-age*2)*min(1,age*30)
            if duration>1: value*=max(0,envelope)
            values.append(struct.pack('<h',int(max(-1,min(1,value))*32767)))
        with wave.open(str(audio/f'{name}.wav'),'wb') as f:
            f.setparams((1,2,rate,0,'NONE','not compressed')); f.writeframes(b''.join(values))
    print('Built original counterpart materials, mechanism sprites, and six synthesized sounds.')

if __name__=='__main__': main()
