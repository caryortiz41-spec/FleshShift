#!/usr/bin/env python3
"""Original ten-frame floating Gravity Beast art with orbiting monolith shards."""
from PIL import Image,ImageDraw
from pathlib import Path
from math import pi,sin,cos
W,H,N=128,132,10
sheet=Image.new('RGBA',(W*N,H))
INK='#1c1634'; NIGHT='#3c325e'; STONE='#63558a'; VIOLET='#8d77cd'; LILAC='#c3b1f0'; WHITE='#f6e9ff'
def poly(d,p,c):
 d.polygon(p,fill=c)
 d.line(p+[p[0]],fill=INK,width=3,joint='curve')
def stroke(d,p,c,w):
 d.line(p,fill=INK,width=w+4,joint='curve')
 d.line(p,fill=c,width=w,joint='curve')
def frame(i):
 im=Image.new('RGBA',(W,H));d=ImageDraw.Draw(im)
 running=2<=i<=5; leap=i==6; attack=i in (7,8); hurt=i==9
 phase=i*pi/2 if running else i*.75
 bob=-9 if leap else int(sin(phase)*3)
 cx,cy=64,61+bob
 # Floating shards orbit their own elliptical tracks.
 for j in range(8):
  a=2*pi*j/8+phase*.3
  x=cx+int(cos(a)*49)
  y=cy+int(sin(a)*44)
  size=7+j%3
  poly(d,[(x-size,y+size),(x-3,y-size),(x+size,y-2),
          (x+size//2,y+size+3)],STONE if j%2 else VIOLET)
  d.line((x-2,y-2,x+size//2,y+1),fill=LILAC,width=2)
 # segmented inverted legs
 for side in (-1,1):
  legx=cx+side*16
  knee=(cx+side*(28+(8 if running else 0)),cy+28)
  foot=(cx+side*31,cy+46+(4 if attack else 0))
  stroke(d,[(legx,cy+8),knee,foot],STONE,10)
  poly(d,[(foot[0]-10,foot[1]-3),(foot[0]+9,foot[1]-3),
          (foot[0]+12,foot[1]+8),(foot[0]-7,foot[1]+7)],LILAC)
 # arms separated in staccato floating angular sections
 for side in (-1,1):
  raise_amt=22 if attack and side==1 else (8 if running else 0)
  shoulder=(cx+side*27,cy-18)
  elbow=(cx+side*40,cy-28-raise_amt//2)
  hand=(cx+side*(47+raise_amt//2),cy-40-raise_amt)
  stroke(d,[shoulder,elbow,hand],STONE,9)
  poly(d,[(hand[0]-9,hand[1]-10),(hand[0]+9,hand[1]-10),
          (hand[0]+11,hand[1]+7),(hand[0]-9,hand[1]+9)],VIOLET)
 # floating core body and jagged crown
 poly(d,[(cx-26,cy-21),(cx-19,cy-42),(cx,cy-51),(cx+21,cy-42),
         (cx+27,cy-18),(cx+15,cy+12),(cx,cy+22),
         (cx-17,cy+12)],NIGHT)
 poly(d,[(cx-20,cy-25),(cx,cy-45),(cx+20,cy-25),
         (cx+13,cy-13),(cx-14,cy-13)],STONE)
 for j in (-1,0,1):
  x=cx+j*18
  poly(d,[(x-7,cy-39),(x,cy-59-(9 if j==0 else 0)),
          (x+7,cy-38)],VIOLET)
 # gravity singularity with concentric concentric rings
 d.ellipse((cx-17,cy-17,cx+17,cy+17),fill=VIOLET,outline=INK,width=3)
 d.ellipse((cx-11,cy-11,cx+11,cy+11),fill=INK)
 d.ellipse((cx-5,cy-5,cx+5,cy+5),fill=WHITE)
 for j in range(3):
  a=phase+j*2*pi/3
  x=cx+int(cos(a)*23);y=cy+int(sin(a)*21)
  d.ellipse((x-3,y-3,x+3,y+3),fill=LILAC)
 if attack:
  for j in range(3):
   y=cy-30+j*14
   d.line((104,y,121,y-6),fill=WHITE,width=3)
 if leap:
  for j in range(3):
   x=39+j*26
   d.line((x,121,x-4,131),fill=LILAC,width=2)
 if hurt:
  for x,y in ((47,cy-14),(69,cy-33),(79,cy+9)):
   d.line((x,y,x+9,y+10),fill=WHITE,width=3)
 return im
for i in range(N):sheet.alpha_composite(frame(i),(i*W,0))
dest=Path(__file__).resolve().parents[1]/'assets/hero/gravity_beast_atlas.png'
sheet.save(dest,optimize=True)
print(dest,sheet.size)
