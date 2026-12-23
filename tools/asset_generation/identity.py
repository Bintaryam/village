"""Original Emirati clothing variants and domestic objects at native pixel density."""
from PIL import Image,ImageDraw
from pixels import ROOT,box,line,polygon
from textiles import mat

DRESSES={'red':('#985b50','#c28b6a'),'green':('#617b61','#a1a980'),'blue':('#526e85','#8da6b0'),'orange':('#b17851','#dab080'),'purple':('#7b627f','#b393a7')}

def woman(row,frame,colours,child=False):
 im=Image.new('RGBA',(16,24));d=ImageDraw.Draw(im);bob=int(frame==2);stride=(0,-1,0,1)[frame]
 base,light=colours if child else ('#29282c', '#454149'); top=9 if child else 3
 # A young girl's uncovered hair is distinct from the adult black shayla.
 polygon(d,[(5,top+6),(10,top+6),(12,20),(12,22),(3,22),(4,top+8)],base)
 line(d,[(5,top+9),(5,18),(4,21)],light)
 box(d,(5+stride,22,2,2),'#805b47');box(d,(9-stride,22,2,2),'#634c3c')
 box(d,(3,top+8+stride,2,4),'#b7825e');box(d,(11,top+8-stride,2,4),'#93684c')
 if not child:
  box(d,(3,top+8+stride,2,3),base);box(d,(11,top+8-stride,2,3),base)
 polygon(d,[(4,top+1),(6,top-1),(9,top-1),(11,top+1),(12,top+7),(10,top+9),(4,top+8)],'#302f32' if not child else '#4d3e36')
 line(d,[(4,top+2),(5,top),(8,top-1)],'#55504d')
 if row!=3:
  profile=row in (1,2); left=7 if profile else 5
  box(d,(left,top+2+bob,4 if profile else 6,4),'#bc825c')
  if not child:
   line(d,[(left,top+2+bob),(left+(3 if profile else 5),top+2+bob)],'#aa803e')
   line(d,[(left,top+5+bob),(left+(3 if profile else 5),top+5+bob)],'#bf9652')
   box(d,(left+(2 if profile else 3),top+3+bob,1,3),'#dbb76e')
  if profile:
   box(d,(left+1,top+3+bob,1,1),'#332722')
  else:
   for eye in (6,9): box(d,(eye,top+3+bob,1,1),'#332722')
 for x,y in ((6,17),(9,19),(5,21),(10,21)):
  d.point((x,y),fill=light)
  if not child:d.point((x+1,y-1),fill='#3a373c')
 line(d,[(5,21),(10,21)],light)
 if row==1:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 return im

def boy(row,frame,green=False):
 im=Image.new('RGBA',(16,24));d=ImageDraw.Draw(im);bob=int(frame==2);s=(0,-1,0,1)[frame]
 base='#dedbd2' if green else '#e9e5da'
 polygon(d,[(5,13),(10,13),(12,21),(4,21)],base)
 line(d,[(5,14),(5,20)],'#f1dfbd');box(d,(10,15,1,6),'#a59f83')
 for x in (5+s,9-s):box(d,(x,22,2,2),'#805b47')
 box(d,(4,15+s,2,3),'#bc825c');box(d,(11,15-s,2,3),'#905e47')
 d.ellipse((4,6+bob,11,13+bob),fill='#f1eee5')
 # The ghutra falls below the crown, with a clear dark agal across it.
 polygon(d,[(4,8+bob),(6,7+bob),(10,7+bob),(12,9+bob),(12,14+bob),(10,14+bob),(9,10+bob),(6,10+bob),(5,14+bob),(3,13+bob)],'#e2dfd6')
 line(d,[(4,8+bob),(6,7+bob),(10,7+bob),(11,8+bob)],'#383437')
 if row!=3:
  box(d,(7 if row in (1,2) else 5,9+bob,5 if row in (1,2) else 6,4),'#bc825c')
  box(d,(9 if row in (1,2) else 6,10+bob,1,1),'#433c37')
  if row==0:d.point((9,10+bob),fill='#433c37')
 if row==1:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 return im

def sheet(name,paint):
 out=Image.new('RGBA',(64,96))
 for row in range(4):
  for f in range(4):out.alpha_composite(paint(row,f),(f*16,row*24))
 out.save(ROOT/'assets/npc'/f'{name}.png')

def main():
 for key,colours in DRESSES.items():sheet('woman_'+key,lambda r,f,c=colours:woman(r,f,c))
 sheet('girl_orange',lambda r,f:woman(r,f,DRESSES['orange'],True))
 sheet('girl_purple',lambda r,f:woman(r,f,DRESSES['purple'],True))
 sheet('boy_cream',lambda r,f:boy(r,f))
 sheet('boy_green',lambda r,f:boy(r,f,True))
 # Men retain the common body animation but gain individual complexion, facial hair and wraps.
 for name,beard,skin in [('man_white','#a89f92','#a46e4e'),('man_sand','#634c3c','#bd825c'),('man_olive','#55433b','#cb9670'),('man_elder','#c1b8aa','#a97050')]:
  im=Image.open(ROOT/'assets/sprites/player.png').convert('RGBA')
  for r in range(4):
   for f in range(4):
    d=ImageDraw.Draw(im);x=f*16;y=r*24+int(f==2)
    if r==0:
     box(d,(x+5,y+5,6,4),skin)
     for eye in (6,9):d.point((x+eye,y+6),fill='#433c37')
     line(d,[(x+6,y+8),(x+9,y+8)],beard)
    elif r in (1,2):
     d.point((x+(5 if r==1 else 10),y+8),fill=beard)
    # Preserve the original white ghutra silhouette and accent the agal.
    line(d,[(x+4,y+4),(x+6,y+3),(x+10,y+3),(x+11,y+4)],'#383437')
    if name=='man_elder':
     # Lower the head one pixel, leaving the feet and native art resolution fixed.
     top=r*24
     head=im.crop((x,top,x+16,top+10))
     im.paste((0,0,0,0),(x,top,x+16,top+10))
     im.paste(head,(x,top+1))
  im.save(ROOT/'assets/npc'/f'{name}.png')
 home=ROOT/'assets/home';home.mkdir(exist_ok=True)
 for opened in (False,True):
  im=Image.new('RGBA',(30,30 if opened else 24));d=ImageDraw.Draw(im);y=im.height-15
  box(d,(2,y,26,13),'#79523f');box(d,(3,y,24,2),'#ae8057');box(d,(2,y+11,26,2),'#4d3e36')
  if opened:
   polygon(d,[(2,y),(4,1),(26,1),(28,y)],'#805b47');box(d,(5,3,20,6),'#4d3e36')
   box(d,(4,1,22,2),'#c59d58');box(d,(4,y+1,22,3),'#433c37')
  else:box(d,(2,y-6,26,7),'#a97950');box(d,(3,y-6,24,2),'#c09662')
  for x in (4,24):
   box(d,(x,y,2,11),'#c59d58')
   for yy in (y+1,y+8):box(d,(x-1,yy,4,2),'#dbb66f')
  box(d,(13,y+1,4,6),'#c59d58');box(d,(14,y+4,2,2),'#4d3e36')
  for x in (9,19):d.point((x,y+6),fill='#d3ac68');d.point((x+1,y+7),fill='#a97b42')
  im.save(home/('mandoos_open.png' if opened else 'mandoos_closed.png'))
 im=Image.new('RGBA',(30,13));d=ImageDraw.Draw(im);mat(d,1,2,28,9,'majlis')
 line(d,[(4,6),(25,6)],'#526e85',2);im.save(home/'home_mat.png')
 print('Built original clothing variants, children and two mandoos states.')
if __name__=='__main__':main()
