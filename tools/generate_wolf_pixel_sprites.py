#!/usr/bin/env python3
"""Ten original transparent feral-wolf sprite poses, locally generated."""
from pathlib import Path
from PIL import Image, ImageDraw
from math import sin,pi
dest=Path(__file__).resolve().parents[1]/'assets'/'hero'
dest.mkdir(parents=True,exist_ok=True)
W,H,N=112,108,10
sheet=Image.new('RGBA',(W*N,H),(0,0,0,0))
ink='#111726'; dark='#24304b'; fur='#344e72'; blue='#638ab8'; silver='#b4d6e7'; gold='#ffda8a'; scar='#b84f68'
def polygon(d,pts,color):
 d.polygon(pts,fill=color)
 d.line(pts+[pts[0]],fill=ink,width=2,joint='curve')
def limb(d,points,col,width=8):
 d.line(points,fill=ink,width=width+4,joint='curve')
 d.line(points,fill=col,width=width,joint='curve')
def build(i):
 im=Image.new('RGBA',(W,H));d=ImageDraw.Draw(im)
 run=2<=i<=5; air=i==6; attack=i in (7,8); hurt=i==9
 stride=round(sin((i-2)*pi/2)*12) if run else (8 if air else 0)
 bob=-7 if air else (-abs(stride)//3 if run else (i%2)*2)
 Y=lambda y:y+bob
 wag=round(sin(i*1.7)*7)
 # Ragged tail and four carefully separated stride limbs
 polygon(d,[(40,Y(58)),(20,Y(58)+wag),(8,Y(43)+wag),(4,Y(29)+wag),
            (15,Y(37)+wag),(30,Y(41)),(49,Y(48))],dark)
 polygon(d,[(13,Y(40)+wag),(6,Y(29)+wag),(22,Y(45))],blue)
 for j,(hx,delta) in enumerate(((39,-1),(56,1),(75,-1),(88,1))):
  lift=round(stride*delta*(.65 if j%2 else 1))
  knee=(hx-3+lift//2,Y(77)-abs(lift)//3)
  foot=(hx+lift,Y(95)-max(0,lift)//4)
  limb(d,[(hx,Y(58)),knee,foot],dark if j%2 else blue,7)
  polygon(d,[(foot[0]-8,foot[1]-4),(foot[0]+8,foot[1]-4),
             (foot[0]+13,foot[1]+2),(foot[0]-8,foot[1]+3)],dark)
  for t in range(3):
   x=foot[0]+5+t*3
   d.line([(x,foot[1]),(x+4,foot[1]+5)],fill=silver,width=2)
 # muscular chest; dorsal fur plates
 polygon(d,[(31,Y(38)),(47,Y(28)),(70,Y(32)),(91,Y(48)),
            (86,Y(69)),(56,Y(71)),(37,Y(62))],fur)
 polygon(d,[(45,Y(37)),(68,Y(34)),(83,Y(48)),(67,Y(61)),(47,Y(58))],blue)
 for j in range(7):
  x=31+j*8
  polygon(d,[(x,Y(40)),(x-4,Y(26)+j%3*2),(x+10,Y(40))],dark)
 for j in range(6):
  x=51+j*6
  d.line([(x,Y(52)),(x+5,Y(58))],fill=silver,width=2)
 # enlarged forward shoulder, distinct claw lunge, scarf fragments
 if attack:
  reach=12 if i==7 else 19
  limb(d,[(83,Y(46)),(90,Y(65)-reach),(98,Y(83)-reach)],blue,10)
  for j in range(3):
   d.line([(98+j*3,Y(80)-reach),(104+j*2,Y(88)-reach)],fill=silver,width=3)
 polygon(d,[(52,Y(42)),(47,Y(34)),(39,Y(35)),(34,Y(49)),(50,Y(51))],scar)
 polygon(d,[(39,Y(39)),(20,Y(44)),(17,Y(52)),(32,Y(46))],scar)
 # wolf skull, lancing ears, two-color muzzle
 polygon(d,[(72,Y(41)),(71,Y(22)),(81,Y(14)),(98,Y(20)),
            (108,Y(35)),(104,Y(48)),(88,Y(55))],blue)
 polygon(d,[(75,Y(24)),(70,Y(2)),(84,Y(18))],dark)
 polygon(d,[(91,Y(22)),(96,Y(1)),(103,Y(27))],dark)
 polygon(d,[(76,Y(19)),(73,Y(10)),(81,Y(18))],scar)
 polygon(d,[(95,Y(20)),(97,Y(9)),(99,Y(23))],scar)
 polygon(d,[(89,Y(37)),(106,Y(34)),(111,Y(41)),(104,Y(49)),(86,Y(48))],silver)
 gape=9 if attack else (6 if i==1 else 2)
 polygon(d,[(91,Y(48)),(105,Y(46)),(106,Y(49)+gape),
            (94,Y(54)+gape)],dark)
 for j in range(4):
  d.line([(95+j*3,Y(48)),(96+j*3,Y(54)+gape//3)],fill='#f0f5ed',width=2)
 d.ellipse((89,Y(28),98,Y(37)),fill=ink)
 d.ellipse((92,Y(30),96,Y(34)),fill=gold)
 d.rectangle((107,Y(38),111,Y(42)),fill=ink)
 if hurt:
  for x,y in [(60,42),(84,60),(33,55)]:
   d.line([(x,Y(y)),(x+9,Y(y+6))],fill='#f7a6ac',width=3)
 if air:
  for j in range(3):
   d.line([(48+j*17,100),(40+j*17,107)],fill=silver,width=2)
 return im
for frame in range(N):sheet.alpha_composite(build(frame),(frame*W,0))
path=dest/'wolf_revenant_atlas.png'
sheet.save(path,optimize=True)
print(path,sheet.size)
