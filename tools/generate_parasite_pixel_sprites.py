#!/usr/bin/env python3
"""Original 3-stage, 10-frame-per-stage evolving Parasite sprite atlas."""
from PIL import Image,ImageDraw
from pathlib import Path
from math import sin,cos,pi
W=112; H=112; N=10
atlas=Image.new('RGBA',(W*N,H*3))
INK='#152723'; DARK='#294139'; BODY='#426958'; GREEN='#78a76c'
ACID='#caff79'; BONE='#e5e7a9'; RED='#bd5b77'; PURPLE='#665176'
def polygon(d,points,color):
 d.polygon(points,fill=color)
 d.line(points+[points[0]],fill=INK,width=2,joint='curve')
def line(d,points,color,width):
 d.line(points,fill=INK,width=width+3,joint='curve')
 d.line(points,fill=color,width=width,joint='curve')
def paint(stage,i):
 im=Image.new('RGBA',(W,H));d=ImageDraw.Draw(im)
 run=2<=i<=5; jump=i==6; attack=i in (7,8); hurt=i==9
 phase=(i-2)*pi/2 if run else i*.6
 bob=-10 if jump else (-4 if run and i%2 else i%2*2)
 cx,cy=56,52+bob
 rad=15+stage*5
 flesh=(BODY,DARK,PURPLE)[stage-1]
 # Long segmented tentacles make a readable radial silhouette.
 arms=5+stage*2
 for j in range(arms):
  angle=2*pi*j/arms+sin(phase+j)*.15-pi/2
  stretch=30+stage*6+(12 if attack and j in (1,2) else 0)
  x1=cx+cos(angle)*rad*.65
  y1=cy+sin(angle)*rad*.65
  x2=cx+cos(angle+.20)*stretch*.68
  y2=cy+sin(angle+.20)*stretch*.68
  x3=cx+cos(angle)*stretch
  y3=cy+sin(angle)*stretch
  line(d,[(x1,y1),(x2,y2),(x3,y3)],flesh,5+stage)
  d.ellipse((x3-3,y3-3,x3+3,y3+3),fill=ACID)
  if stage>1:
   d.line((x3,y3,x3+cos(angle)*7,y3+sin(angle)*7),fill=BONE,width=2)
 # broad web of plated body
 polygon(d,[(cx-25,cy-14),(cx-14,cy-30),(cx+8,cy-33),
            (cx+25,cy-19),(cx+29,cy+14),(cx+10,cy+30),
            (cx-18,cy+24),(cx-28,cy+4)],INK)
 polygon(d,[(cx-20,cy-13),(cx-10,cy-24),(cx+11,cy-25),
            (cx+22,cy-11),(cx+23,cy+11),(cx+7,cy+23),
            (cx-15,cy+16)],flesh)
 for k in range(4):
  y=cy-12+k*9
  d.arc((cx-17,y-7,cx+18,y+11),5,165,fill=GREEN,width=3)
 # small pulsing ribs
 for k in range(3):
  x=cx-13+k*13
  polygon(d,[(x,cy-5),(x+5,cy+1),(x+2,cy+9),(x-4,cy+2)],GREEN)
 # face evolves from larval to horned multiple-eyed predator
 for j in range(stage+2):
  x=cx+(j-(stage+1)/2)*10
  y=cy-14+(j%2)*5
  d.ellipse((x-4,y-4,x+4,y+4),fill=INK)
  d.ellipse((x-2,y-2,x+2,y+2),fill=ACID)
 if stage>=2:
  for side in (-1,1):
   polygon(d,[(cx+side*13,cy-22),(cx+side*24,cy-44-stage*5),
              (cx+side*4,cy-30)],BONE)
 if stage==3:
  for j in range(3):
   x=cx-14+j*14
   polygon(d,[(x-5,cy-29),(x,cy-53+(j%2)*7),(x+5,cy-30)],ACID)
 if attack:
  # Maw opens, and a barbed tongue strikes forward.
  polygon(d,[(cx-10,cy+7),(cx+10,cy+6),(cx+15,cy+17),
             (cx,cy+23),(cx-12,cy+15)],INK)
  for j in range(4):
   x=cx-7+j*5
   d.line((x,cy+8,x+2,cy+13),fill=BONE,width=2)
  if i==8:
   line(d,[(cx+9,cy+12),(cx+27,cy+10),(cx+42,cy+3)],RED,5)
 if jump:
  for j in range(3):
   d.line((33+j*21,102,29+j*21,109),fill=GREEN,width=2)
 if hurt:
  for j in range(3):
   x=cx-21+j*19
   d.line((x,cy-18,x+10,cy-7),fill=RED,width=3)
 return im
for stage in range(1,4):
 for i in range(N):
  atlas.alpha_composite(paint(stage,i),(i*W,(stage-1)*H))
out=Path(__file__).resolve().parents[1]/'assets'/'hero'/'parasite_evolution_atlas.png'
atlas.save(out,optimize=True)
print(out,atlas.size)
