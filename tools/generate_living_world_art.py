#!/usr/bin/env python3
"""Original background painting for World I, generated locally with Pillow."""
from PIL import Image, ImageDraw, ImageFilter
from math import sin, cos, pi
from pathlib import Path
import random
rng=random.Random(1207)
W,H=2880,990
out=Path(__file__).resolve().parents[1]/'assets'/'worlds'/'living_backdrop.png'
out.parent.mkdir(parents=True,exist_ok=True)
img=Image.new('RGB',(W,H))
p=img.load()
for y in range(H):
    v=y/H
    for x in range(W):
        u=x/W
        cloud=sin(x*.009+y*.017)*sin(x*.021-y*.013)+.5*sin(x*.037+y*.009)
        stars=sin(u*pi*7)
        r=int(13+42*v+cloud*5+4*stars)
        g=int(12+15*v+cloud*2)
        b=int(26+32*v+cloud*4)
        p[x,y]=(max(0,min(255,r)),max(0,min(255,g)),max(0,min(255,b)))
img=img.convert('RGBA')
def draw():return ImageDraw.Draw(img,'RGBA')
# horizon fog softly separates the background from collidable floor.
fog=Image.new('RGBA',(W,H))
fd=ImageDraw.Draw(fog,'RGBA')
for i in range(8):
    yy=370+i*48
    fd.rectangle((0,yy,W,yy+55),fill=(128,47,80,3+i))
img.alpha_composite(fog.filter(ImageFilter.GaussianBlur(35)))
d=draw()
# Three distant eclipses and arterial halos, corresponding to existing motifs.
for i,x in enumerate((540,1680,2660)):
    cy=275
    for j in range(7,0,-1):
        r=72+j*12
        d.ellipse((x-r,cy-r,x+r,cy+r),fill=(131,37,67,2+j))
    d.ellipse((x-78,cy-78,x+78,cy+78),fill=(117,39,77,210),
        outline=(230,116,148,135),width=3)
    d.ellipse((x-57,cy-87,x+91,cy+58),fill=(29,16,38,248))
    # submerged scar tissue and fine veins inside the eclipse
    for j in range(15):
        angle=2*pi*j/15
        yy=cy+sin(angle)*68
        xx=x+cos(angle)*69
        d.line((xx,yy,x+cos(angle)*97,cy+sin(angle)*95),
            fill=(214,95,130,80),width=2)
# distant asymmetrical organic towers and membrane rigging
for i in range(24):
    x=20+i*127+rng.uniform(-24,24)
    base=780+rng.randrange(0,130)
    peak=rng.randrange(155,390)
    width=rng.randrange(25,66)
    color=(40+rng.randrange(0,28),23+rng.randrange(0,15),45+rng.randrange(0,22),150)
    d.polygon(((x-width,base),(x-width*.54,peak+80),(x,peak),
       (x+width*.32,peak+45),(x+width,base)),fill=color)
    d.line(((x,base),(x+width*.07,peak+29)),fill=(177,82,114,63),width=3)
    for rib in range(5):
        y=peak+90+rib*56
        span=width*(.6+.08*rib)
        d.arc((x-span,y-32,x+span,y+40),0,175,fill=(210,105,132,65),width=4)
# large sine-wave membrane ridges, gently blurred by fog
for layer in range(4):
    pts=[(0,H)]
    for x in range(0,W+32,32):
        y=470+layer*85+sin(x*.009+layer*1.3)*38+sin(x*.021+layer*.8)*15
        pts.append((x,int(y)))
    pts.extend([(W,H),(0,H)])
    cols=((35,21,42,185),(51,26,48,185),(62,34,54,190),(67,40,57,210))
    d.polygon(pts,fill=cols[layer])
    d.line(pts[1:-2],fill=(141+layer*10,59+layer*8,89+layer*6,70),width=2)
# arterial webbing and organic nodes; keep upper center comparatively quiet.
for i in range(55):
    x=rng.uniform(0,W)
    y=rng.uniform(410,770)
    amp=rng.uniform(30,112)
    path=[(x+sin(t*.11+i)*amp*.24,y+t*5) for t in range(-8,12)]
    d.line(path,fill=(173,63,99,rng.randint(26,75)),width=rng.randint(2,5))
    for j in range(2):
        xx,yy=path[rng.randrange(5,15)]
        d.ellipse((xx-6,yy-6,xx+6,yy+6),fill=(202,74,106,76))
# elegant spore silhouettes hang distant from the geometry
for i in range(140):
    x=rng.randrange(0,W)
    y=rng.randrange(40,650)
    radius=rng.choice((1,1,2,2,3))
    d.ellipse((x-radius,y-radius,x+radius,y+radius),
       fill=(rng.randint(180,240),rng.randint(80,150),rng.randint(115,174),rng.randint(50,140)))
# mist between towers and platform layer
veil=Image.new('RGBA',(W,H))
vd=ImageDraw.Draw(veil,'RGBA')
for j in range(9):
    y=555+j*31
    vd.line(((0,y),(W,y+rng.randrange(-10,15))),fill=(182,76,118,9),width=20)
img.alpha_composite(veil.filter(ImageFilter.GaussianBlur(18)))
img.convert('RGB').save(out,optimize=True)
print('GENERATED',out,Image.open(out).size)
