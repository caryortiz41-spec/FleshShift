#!/usr/bin/env python3
"""Original Abyssal Leviathan ten-frame manta/sea-dragon morph atlas."""
from pathlib import Path
from PIL import Image,ImageDraw
from math import sin,cos,pi
W=160;H=120;N=10
atlas=Image.new('RGBA',(W*N,H))
INK='#101f32'; ABYSS='#174253'; DEEP='#215e6e'; TEAL='#38acb5'
GLOW='#90f2dc'; SHELL='#81aabd'; BONE='#d8eeea'; RED='#f17887'
def poly(d,p,c):
 d.polygon(p,fill=c);d.line(p+[p[0]],fill=INK,width=3,joint='curve')
def stroke(d,p,c,w):
 d.line(p,fill=INK,width=w+4,joint='curve')
 d.line(p,fill=c,width=w,joint='curve')
def paint(i):
 img=Image.new('RGBA',(W,H));d=ImageDraw.Draw(img)
 move=2<=i<=5; flight=i==6; attack=i in (7,8); hurt=i==9
 wave=sin(i*pi/2) if move else sin(i*.7)*.4
 lift=int(12*wave)
 cy=58+(-8 if flight else (i%2))
 # recurved tail segmented into glowing fin nodes
 tail=[(74,cy+16),(61,cy+33),(45,cy+40+lift//4),(28,cy+37+lift//2),(13,cy+46+lift)]
 stroke(d,tail,ABYSS,12)
 for x,y in tail[1:]:
  d.ellipse((x-3,y-3,x+3,y+3),fill=GLOW)
 poly(d,[(14,cy+42+lift),(2,cy+28+lift),(15,cy+30+lift),(10,cy+58+lift)],TEAL)
 # huge twin manta/dragon wing shapes; small silhouette changes encode swimming
 for side in (-1,1):
  x=lambda dist:80+side*dist
  poly(d,[(x(9),cy-18),(x(38),cy-38-lift),
          (x(73),cy-30-2*lift),(x(57),cy-4-lift),
          (x(28),cy+14),(x(8),cy+16)],ABYSS)
  poly(d,[(x(17),cy-16),(x(41),cy-28-lift),
          (x(66),cy-23-2*lift),(x(43),cy-3-lift),
          (x(22),cy+5)],TEAL)
  for k in range(4):
   offset=k*9
   d.line((x(23+offset),cy-12-k*2-lift,
           x(33+offset),cy-4+k-lift),fill=GLOW,width=2)
 # pointed armored body and sweeping side gills
 poly(d,[(71,cy-24),(84,cy-33),(104,cy-13),
         (101,cy+16),(81,cy+28),(67,cy+13)],DEEP)
 poly(d,[(74,cy-21),(87,cy-24),(97,cy-11),
         (93,cy+13),(79,cy+18),(72,cy+8)],SHELL)
 for j in range(4):
  y=cy-13+j*9
  d.line((76,y,90,y+4),fill=ABYSS,width=3)
  d.line((78,y+1,87,y+3),fill=GLOW,width=1)
 # dragonlike head with crest, predatory eye, bioluminescent whiskers
 poly(d,[(92,cy-21),(98,cy-39),(108,cy-27),
         (117,cy-37),(119,cy-18),(130,cy-11),
         (123,cy+4),(102,cy+3)],ABYSS)
 poly(d,[(105,cy-22),(118,cy-22),(133,cy-7),
         (119,cy-1),(105,cy-6)],TEAL)
 d.ellipse((112,cy-16,119,cy-10),fill=INK)
 d.ellipse((114,cy-15,117,cy-12),fill=GLOW)
 stroke(d,[(111,cy-1),(120,cy+8),(130,cy+13)],GLOW,3)
 # long maw snaps forward in offensive frames
 if attack:
  reach=10 if i==7 else 19
  poly(d,[(119,cy-1),(140+reach//2,cy+3),
          (145+reach//2,cy+11),(121,cy+10)],INK)
  for tooth in range(3):
   x=127+tooth*5+reach//4
   d.line((x,cy+3,x+2,cy+8),fill=BONE,width=2)
  poly(d,[(134,cy-11),(146,cy-17),(153,cy-7),(157,cy-2),
          (147,cy+2)],GLOW)
 if hurt:
  for x,y in ((81,cy-20),(106,cy+1),(51,cy-9)):
   d.line((x,y,x+11,y+10),fill=RED,width=3)
 if flight:
  for k in range(4):
   x=40+k*19
   d.line((x,106,x-4,116),fill=GLOW,width=2)
 return img
for i in range(N):atlas.alpha_composite(paint(i),(i*W,0))
dest=Path(__file__).resolve().parents[1]/'assets/hero/abyssal_leviathan_atlas.png'
atlas.save(dest,optimize=True)
print(dest,atlas.size)
