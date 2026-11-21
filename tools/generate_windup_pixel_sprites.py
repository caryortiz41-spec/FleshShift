#!/usr/bin/env python3
"""Original ten-pose brass clockwork warrior sprite strip."""
from pathlib import Path
from PIL import Image,ImageDraw
from math import sin,cos,pi
W=112; H=112; COUNT=10
atlas=Image.new('RGBA',(W*COUNT,H))
INK='#262035'; SHADOW='#4a3b48'; BRASS='#c39056'; GOLD='#f3d394'
STEEL='#8ea5b3'; SHINE='#e2e8d8'; RED='#e87970'
def polygon(draw,pts,color):
 draw.polygon(pts,fill=color)
 draw.line(pts+[pts[0]],fill=INK,width=3,joint='curve')
def segment(draw,pts,color,width=7):
 draw.line(pts,fill=INK,width=width+4,joint='curve')
 draw.line(pts,fill=color,width=width,joint='curve')
def pose(i):
 img=Image.new('RGBA',(W,H));d=ImageDraw.Draw(img)
 walking=2<=i<=5; leap=i==6; punch=i in (7,8); hurt=i==9
 cycle=(i-2)*pi/2 if walking else i*.7
 stride=int(sin(cycle)*9) if walking else 0
 bounce=-9 if leap else (abs(stride)//3*-1 if walking else i%2)
 Y=lambda y:y+bounce
 # feet, piston springs, and independently cycling legs
 for side in (-1,1):
  x=56+side*13
  shift=side*stride
  foot_x=x+shift
  segment(d,[(x,Y(67)),(x+shift//2,Y(79)),(foot_x,Y(94))],STEEL,8)
  polygon(d,[(foot_x-12,Y(91)),(foot_x+12,Y(91)),
             (foot_x+16,Y(99)),(foot_x-13,Y(99))],SHADOW)
  for coil in range(3):
   d.line((x-6,Y(74+coil*5),x+6,Y(77+coil*5)),fill=GOLD,width=2)
 # heavy gear housing and brass chest
 polygon(d,[(34,Y(38)),(44,Y(29)),(68,Y(29)),(79,Y(43)),
            (76,Y(72)),(35,Y(72))],SHADOW)
 polygon(d,[(40,Y(40)),(49,Y(34)),(65,Y(34)),(73,Y(44)),
            (69,Y(65)),(43,Y(65))],BRASS)
 d.ellipse((44,Y(41),68,Y(63)),fill=INK)
 d.ellipse((48,Y(45),64,Y(59)),fill=STEEL)
 for tooth in range(8):
  a=2*pi*tooth/8+cycle*.4
  px=56+cos(a)*9; py=Y(52)+sin(a)*9
  d.ellipse((px-2,py-2,px+2,py+2),fill=GOLD)
 d.ellipse((53,Y(49),59,Y(55)),fill=RED)
 # big gauntlets, one lunging through attacks
 for side in (-1,1):
  reach=(16 if i==7 else 26) if punch and side==1 else 0
  sx=56+side*29
  elbow=(56+side*(38+reach//2),Y(52)-reach//3)
  fist=(56+side*(42+reach),Y(65)-reach)
  segment(d,[(sx,Y(40)),elbow,fist],STEEL,10)
  polygon(d,[(fist[0]-10,fist[1]-10),(fist[0]+11,fist[1]-10),
             (fist[0]+14,fist[1]+8),(fist[0]-12,fist[1]+10)],BRASS)
  for rivet in range(2):
   d.ellipse((fist[0]-5+rivet*9,fist[1],fist[0]-2+rivet*9,fist[1]+3),fill=SHINE)
  d.ellipse((sx-8,Y(32),sx+8,Y(47)),fill=SHADOW)
  d.ellipse((sx-4,Y(35),sx+4,Y(43)),fill=GOLD)
 # head and oversized rotary wind-up key
 polygon(d,[(43,Y(21)),(48,Y(13)),(65,Y(13)),(70,Y(23)),
            (67,Y(38)),(47,Y(37))],BRASS)
 d.rectangle((51,Y(25),56,Y(28)),fill=RED)
 d.rectangle((60,Y(25),64,Y(28)),fill=INK)
 d.line((57,Y(12),57,Y(0)),fill=STEEL,width=5)
 # key is readable even on little sprites
 d.ellipse((46,Y(0),54,Y(9)),outline=GOLD,width=3)
 d.ellipse((61,Y(0),69,Y(9)),outline=GOLD,width=3)
 d.line((51,Y(4),65,Y(4)),fill=STEEL,width=3)
 if hurt:
  for x,y in ((37,44),(68,28)):
   d.line((x,Y(y),x+8,Y(y+9)),fill=RED,width=3)
 if leap:
  for x in (38,57,75):
   d.line((x,104,x-4,111),fill=SHINE,width=2)
 return img
for f in range(COUNT):atlas.alpha_composite(pose(f),(f*W,0))
dest=Path(__file__).resolve().parents[1]/'assets/hero/windup_mechanist_atlas.png'
atlas.save(dest,optimize=True)
print(dest,atlas.size)
