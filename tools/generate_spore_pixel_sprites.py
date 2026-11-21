#!/usr/bin/env python3
"""Original Spore Titan mushroom guardian animation atlas (ten poses)."""
from PIL import Image,ImageDraw
from pathlib import Path
from math import sin,pi
W,H,N=128,128,10
sheet=Image.new('RGBA',(W*N,H))
INK='#1a2b2e'; DARK='#345b50'; BARK='#527e60'; MOSS='#96c78e'
CAP='#764d89'; CAP_HI='#b48dc0'; GILL='#e2c5d7'; SPORE='#e0f59b'
def poly(d,p,col):
 d.polygon(p,fill=col)
 d.line(p+[p[0]],fill=INK,width=3,joint='curve')
def limb(d,p,col,w):
 d.line(p,fill=INK,width=w+4,joint='curve')
 d.line(p,fill=col,width=w,joint='curve')
def frame(i):
 im=Image.new('RGBA',(W,H));d=ImageDraw.Draw(im)
 walking=2<=i<=5; leap=i==6; slam=i in (7,8); hurt=i==9
 cycle=(i-2)*pi/2 if walking else i*.75
 stride=round(sin(cycle)*10) if walking else 0
 bob=-9 if leap else (-abs(stride)//3 if walking else i%2*2)
 cap_y=28+bob+(-5 if slam and i==7 else 0)
 # roots touch the earth while moving
 for side in (-1,1):
  x=64+side*16
  tip=(x+side*stride,112-abs(stride)//3)
  limb(d,[(x,84+bob),(x+stride//2,100+bob),tip],BARK,11)
  for root in range(3):
   endx=tip[0]+side*(root*7+5)
   d.line((tip[0],tip[1],endx,117-(root%2)*4),fill=MOSS,width=3)
 # thorny arms broaden and punch down
 for side in (-1,1):
  shoulder=(64+side*25,67+bob)
  elbow=(64+side*43,77+bob-(6 if walking else 0))
  hand=(64+side*(49+(12 if slam else 0)),92+bob-(16 if slam else 0))
  limb(d,[shoulder,elbow,hand],DARK,12)
  d.ellipse((hand[0]-9,hand[1]-9,hand[0]+9,hand[1]+9),fill=BARK,outline=INK,width=3)
  for claw in range(3):
   d.line((hand[0]+side*(claw*4),hand[1]+4,
           hand[0]+side*(5+claw*5),hand[1]+13),fill=SPORE,width=2)
 # heavy breathing fungal body
 poly(d,[(39,48+bob),(48,35+bob),(80,35+bob),
         (91,51+bob),(89,91+bob),(63,100+bob),(40,90+bob)],DARK)
 poly(d,[(45,50+bob),(53,45+bob),(77,45+bob),
         (83,58+bob),(79,88+bob),(59,94+bob),(46,86+bob)],BARK)
 for j in range(5):
  x=49+j*8
  d.line((x,57+bob,x+4,83+bob),fill=MOSS,width=3)
 # cap has dramatic, different heights on breathing and impact
 poly(d,[(9,53+bob),(18,31+bob),(37,19+bob),(61,12+bob),
         (86,19+bob),(109,32+bob),(119,53+bob),
         (103,58+bob),(25,58+bob)],CAP)
 poly(d,[(21,42+bob),(39,25+bob),(61,19+bob),
         (85,27+bob),(109,45+bob),(96,48+bob),(32,48+bob)],CAP_HI)
 d.line((15,54+bob,113,54+bob),fill=GILL,width=5)
 for j in range(5):
  x=31+j*16
  d.ellipse((x-5,27+bob+(j%2)*7,x+5,32+bob+(j%2)*7),fill=SPORE)
 # gills, pale pupils, dripping luminous fungal spores
 for eye in (-11,11):
  x=64+eye
  d.ellipse((x-6,64+bob,x+6,77+bob),fill=INK)
  d.ellipse((x-3,67+bob,x+3,73+bob),fill=SPORE)
 d.arc((54,74+bob,75,92+bob),5,175,fill=INK,width=3)
 for k in range(4):
  x=33+k*20
  drop=2*((i+k)%3)
  d.ellipse((x,59+bob+drop,x+3,65+bob+drop),fill=SPORE)
 if slam:
  for k in range(4):
   x=15+k*31
   d.line((x,111,x+(3 if k%2 else -3),124),fill=SPORE,width=2)
 if leap:
  for k in range(4):
   x=34+k*18
   d.line((x,115,x-5,125),fill=MOSS,width=2)
 if hurt:
  for x,y in ((47,72),(75,51),(87,89)):
   d.line((x,y+bob,x+9,y+8+bob),fill=GILL,width=3)
 return im
for n in range(N):sheet.alpha_composite(frame(n),(n*W,0))
dest=Path(__file__).resolve().parents[1]/'assets/hero/spore_titan_atlas.png'
sheet.save(dest,optimize=True)
print(dest,sheet.size)
