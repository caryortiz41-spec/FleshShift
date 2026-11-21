#!/usr/bin/env python3
"""Original ten-frame stone Golem metamorph atlas. Pillow, deterministic."""
from PIL import Image,ImageDraw
from pathlib import Path
from math import sin,pi
out=Path(__file__).resolve().parents[1]/'assets'/'hero'
out.mkdir(parents=True,exist_ok=True)
W,H,N=100,112,10
atlas=Image.new('RGBA',(W*N,H))
INK='#181823'; DARK='#38313b'; STONE='#5f5356'; ROCK='#8e7b77'
LIGHT='#b7a69a'; QUARTZ='#e5d7b7'; LAVA='#ffba6b'; RUNE='#fce7b2'
def poly(d,p,c):
 d.polygon(p,fill=c)
 d.line(p+[p[0]],fill=INK,width=3,joint='curve')
def line(d,p,c,w):
 d.line(p,fill=INK,width=w+4,joint='curve')
 d.line(p,fill=c,width=w,joint='curve')
def draw_frame(frame):
 im=Image.new('RGBA',(W,H));d=ImageDraw.Draw(im)
 moving=2<=frame<=5; leap=frame==6; punch=frame in (7,8); damage=frame==9
 walk=round(sin((frame-2)*pi/2)*9) if moving else 0
 bob=-6 if leap else (-abs(walk)//5 if moving else frame%2)
 Y=lambda y:y+bob
 # Jagged stone shoulder mantle and broad plate torso; squat monumental shape.
 for side in [-1,1]:
  lift=walk*side
  thigh=(50+side*16+lift//2,Y(74)-abs(lift)//4)
  boot=(50+side*21+lift,Y(96)-abs(lift)//4)
  line(d,[(50+side*16,Y(65)),thigh,boot],DARK,11)
  poly(d,[(boot[0]-13,boot[1]-9),(boot[0]+13,boot[1]-9),
          (boot[0]+17,boot[1]+3),(boot[0]-17,boot[1]+3)],STONE)
  for notch in range(3):
   x=boot[0]-8+notch*7
   d.line([(x,boot[1]-8),(x+4,boot[1]-3)],fill=QUARTZ,width=2)
 # Back shoulders, thick armor shards.
 poly(d,[(25,Y(33)),(39,Y(22)),(61,Y(22)),(77,Y(33)),(76,Y(70)),
         (61,Y(78)),(39,Y(78)),(23,Y(67))],STONE)
 poly(d,[(30,Y(36)),(45,Y(30)),(62,Y(33)),(68,Y(65)),
         (55,Y(72)),(38,Y(64))],ROCK)
 for x,y in [(37,42),(49,46),(61,40),(56,61),(39,61)]:
  d.line([(x,Y(y)),(x+5,Y(y+7))],fill=DARK,width=3)
  d.line([(x+1,Y(y+1)),(x+3,Y(y+4))],fill=LAVA,width=2)
 # Huge left and right stone fists, striking pose extends forward.
 for side in [-1,1]:
  extra=18 if punch and side==1 else 0
  shoulder=(50+side*30,Y(35))
  elbow=(50+side*(39+extra//3),Y(57)-extra//2)
  fist=(50+side*(43+extra),Y(74)-extra)
  line(d,[shoulder,elbow,fist],DARK,16)
  poly(d,[(fist[0]-13,fist[1]-12),(fist[0]+12,fist[1]-12),
          (fist[0]+17,fist[1]+8),(fist[0]-14,fist[1]+12)],ROCK)
  d.line([(fist[0]-7,fist[1]-2),(fist[0]+8,fist[1]-1)],fill=LIGHT,width=3)
  poly(d,[(shoulder[0]-14,shoulder[1]-10),(shoulder[0],shoulder[1]-20),
          (shoulder[0]+14,shoulder[1]-4),(shoulder[0]+9,shoulder[1]+12)],
       LIGHT)
 # Vaulting jagged stone head and floating broken temple crown.
 poly(d,[(35,Y(20)),(40,Y(7)),(60,Y(5)),(71,Y(17)),
         (68,Y(38)),(55,Y(43)),(35,Y(37))],DARK)
 poly(d,[(38,Y(20)),(46,Y(12)),(60,Y(13)),(65,Y(25)),
         (60,Y(35)),(41,Y(33))],STONE)
 for side in [-1,1]:
  x=50+side*16
  poly(d,[(x-5,Y(12)),(x,Y(-1)),(x+9,Y(11))],ROCK)
 for eye in [44,59]:
  d.rectangle((eye-3,Y(23),eye+3,Y(28)),fill=INK)
  d.rectangle((eye-1,Y(24),eye+2,Y(27)),fill=LAVA)
 d.line([(45,Y(34)),(61,Y(34))],fill=INK,width=4)
 for tooth in range(3):
  d.line([(47+tooth*6,Y(33)),(50+tooth*6,Y(37))],fill=QUARTZ,width=2)
 # Ancient rune across central armor, pulses in first idle frame.
 poly(d,[(49,Y(41)),(58,Y(48)),(49,Y(59)),(40,Y(49))],DARK)
 poly(d,[(49,Y(44)),(54,Y(49)),(49,Y(55)),(44,Y(49))],LAVA)
 d.line([(49,Y(45)),(49,Y(55))],fill=RUNE,width=2)
 if damage:
  for x,y in ((35,47),(59,24),(67,65)):
   d.line([(x,Y(y)),(x+8,Y(y+7))],fill='#fff0c7',width=3)
 if leap:
  for i in range(4):
   x=27+i*14
   d.line([(x,103),(x-4,110)],fill=LIGHT,width=2)
 return im
for i in range(N):atlas.alpha_composite(draw_frame(i),(i*W,0))
path=out/'golem_reliquary_atlas.png'
atlas.save(path,optimize=True)
print('ATLAS:',path,atlas.size)
