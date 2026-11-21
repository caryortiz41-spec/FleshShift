#!/usr/bin/env python3
"""Generate original ten-pose Phoenix pixel atlas, without external assets."""
from PIL import Image,ImageDraw
from pathlib import Path
from math import sin,cos,pi
W,H,N=112,112,10
atlas=Image.new("RGBA",(W*N,H))
ink="#261c35"; deep="#632c45"; red="#bc3b4b"; orange="#ef7044"; gold="#ffbf65"; light="#ffe7aa"
def frame(i):
 im=Image.new("RGBA",(W,H));d=ImageDraw.Draw(im)
 run=2<=i<=5; flight=i==6; attack=i in (7,8); hurt=i==9
 phase=(i-2)*pi/2 if run else i*.75
 bob=(-6 if flight else round(sin(phase)*3))
 cy=50+bob
 flap=round(sin(phase)*13) if run or flight else (3 if i==1 else -3)
 if attack:flap=-14
 def poly(points,c,outline=True):
  d.polygon(points,fill=c)
  if outline:d.line(points+[points[0]],fill=ink,width=3,joint="curve")
 # trailing tail: three distinct embers with silhouette separation
 for j in range(3):
  x=40+j*12
  tail_y=83+j*4+round(sin(phase+j)*5)
  poly([(x-6,cy+20),(x+5,cy+16),(x+8,tail_y),(x+2,tail_y+15),(x-4,tail_y+7)],red)
  poly([(x-2,cy+25),(x+5,tail_y+1),(x+1,tail_y+10)],gold,False)
 # wings: broaden and raise/lower from shoulder
 for side in (-1,1):
  root=(56+side*12,cy-5)
  tip=(56+side*(43 if not attack else 49),cy-28+flap)
  mid=(56+side*27,cy-8+flap//2)
  poly([root,mid,tip,(tip[0]-side*5,tip[1]+17),(56+side*22,cy+15)],deep)
  poly([root,(56+side*29,cy-15+flap//2),tip,
        (56+side*26,cy+1+flap//2)],orange)
  for k in range(3):
   bx=56+side*(25+k*7)
   by=cy+2+flap//2+k*3
   d.line((bx,by,bx+side*4,by+9),fill=gold,width=3)
 # feet and talons
 for side in (-1,1):
  x=56+side*11
  d.line((x,cy+19,x+side*4,cy+32),fill=ink,width=7)
  d.line((x,cy+19,x+side*4,cy+32),fill=gold,width=4)
  for toe in range(2):
   d.line((x+side*4,cy+32,x+side*(8+toe*4),cy+36-toe*3),fill=ink,width=3)
 # layered breast
 poly([(39,cy-14),(56,cy-24),(72,cy-13),(76,cy+9),(61,cy+25),(47,cy+23),(35,cy+8)],red)
 poly([(45,cy-12),(57,cy-18),(69,cy-8),(68,cy+12),(56,cy+22),(44,cy+7)],orange)
 poly([(53,cy-10),(60,cy-2),(58,cy+13),(50,cy+6)],gold,False)
 # head with flaring crest and beak
 poly([(45,cy-29),(47,cy-43),(54,cy-35),(60,cy-48),(65,cy-33),
       (72,cy-34),(73,cy-20),(65,cy-10),(49,cy-14)],red)
 poly([(52,cy-30),(59,cy-35),(68,cy-27),(66,cy-17),(55,cy-19)],orange)
 poly([(67,cy-25),(84+(11 if attack else 0),cy-18),
       (69,cy-11)],gold)
 d.rectangle((63,cy-27,68,cy-23),fill=ink)
 d.rectangle((65,cy-26,66,cy-25),fill=light)
 if attack:
  # clearly different forward flame plume, contained within atlas cell
  poly([(81,cy-17),(92,cy-25),(100,cy-17),(106,cy-11),
        (97,cy-8),(87,cy-11)],orange,False)
  poly([(87,cy-16),(100,cy-14),(95,cy-11)],light,False)
 if flight:
  for n in range(3):
   x=35+n*17
   d.line((x,100,x-3,107),fill=gold,width=2)
 if hurt:
  d.line((40,cy-21,75,cy+8),fill=light,width=4)
  d.line((43,cy+9,69,cy-13),fill=light,width=3)
 return im
for i in range(N): atlas.alpha_composite(frame(i),(i*W,0))
p=Path(__file__).resolve().parents[1]/"assets/hero/phoenix_ascendant_atlas.png"
atlas.save(p,optimize=True)
print(p,atlas.size)
