#!/usr/bin/env python3
"""Original locally generated illustrated landscapes; Pillow, no paid assets."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
from math import sin,cos,pi
import random
OUT=Path(__file__).resolve().parents[1]/"assets"/"worlds"
OUT.mkdir(parents=True,exist_ok=True)

def paint(name,w,h,seed,top,bottom):
    rng=random.Random(seed)
    img=Image.new("RGB",(w,h)); pixels=img.load()
    for y in range(h):
        v=y/h
        for x in range(w):
            haze=sin(x*.007+y*.011)*sin(x*.021-y*.014)
            pixels[x,y]=tuple(max(0,min(255,int(top[j]*(1-v)+bottom[j]*v+haze*3))) for j in range(3))
    return img.convert("RGBA"),rng

def library():
    w,h=3560,995
    im,r=paint("library",w,h,13006,(12,19,37),(48,29,51))
    fog=Image.new("RGBA",(w,h));f=ImageDraw.Draw(fog,"RGBA")
    for j in range(8):
        yy=280+j*70
        f.line((0,yy,w,yy+r.randrange(-30,30)),fill=(94,74,129,9),width=35)
    im.alpha_composite(fog.filter(ImageFilter.GaussianBlur(28)))
    d=ImageDraw.Draw(im,"RGBA")
    # Vast receding ogive arches, fantasy vaulted nave.
    for depth in range(3):
        for i in range(14):
            x=i*275+depth*67-80
            apex=90+depth*44
            span=120+depth*19
            d.polygon([(x-span,685),(x-span,apex+160),(x-30,apex+24),
                       (x,apex),(x+30,apex+24),(x+span,apex+160),(x+span,685)],
                      fill=(29+depth*9,27+depth*7,46+depth*13,95+depth*21))
            # Gothic arches with fractured floating inscriptions.
            d.line([(x-span+16,540),(x-span+16,apex+165),(x,apex+35),
                    (x+span-16,apex+165),(x+span-16,540)],
                    fill=(134,106,157,40+depth*13),width=5)
            for tier in range(4):
                yy=apex+185+tier*94
                d.line([(x-span+12,yy),(x+span-12,yy)],
                       fill=(130,96,109,67),width=10)
                for book in range(11):
                    bx=x-span+28+book*(span*2-44)/11
                    bh=r.randrange(25,62)
                    d.rectangle((bx,yy-bh,bx+10,yy-5),
                                fill=r.choice([(103,70,111,98),(91,118,146,94),
                                               (155,108,74,86),(87,75,125,100)]))
                    d.line([(bx+3,yy-bh+5),(bx+3,yy-9)],
                           fill=(218,180,161,44),width=1)
    # Oversized ornamental clock-free rose windows and floating forbidden tomes.
    for x in [660,1810,2880]:
        y=216
        for rr in (97,80,61):
            d.ellipse((x-rr,y-rr,x+rr,y+rr),outline=(185,143,184,73),width=5)
        for n in range(12):
            a=2*pi*n/12
            d.line((x+cos(a)*30,y+sin(a)*30,x+cos(a)*96,y+sin(a)*96),
                   fill=(196,159,192,46),width=3)
        d.ellipse((x-23,y-23,x+23,y+23),fill=(28,31,57,205))
    for i in range(80):
        x=r.randrange(w);y=r.randrange(140,710)
        width=r.randrange(13,32)
        theta=r.uniform(-.7,.7)
        x2=x+sin(theta)*width
        d.polygon([(x,y),(x+width,y+4),(x2+width,y+22),(x2,y+18)],
                  fill=(95,108,156,r.randint(32,95)))
        d.line([(x+width*.5,y+4),(x2+width*.5,y+19)],
               fill=(228,208,175,70),width=2)
    # Ghostly suspended writing, dust and far lamp halos.
    for i in range(120):
        x=r.randrange(w);y=r.randrange(95,725)
        ln=r.randrange(7,35)
        d.line((x,y,x+ln,y-8),fill=(208,176,203,r.randint(16,60)),width=1)
    for i in range(270):
        x=r.randrange(w);y=r.randrange(65,760);rr=r.choice((1,1,2,3))
        d.ellipse((x-rr,y-rr,x+rr,y+rr),
                  fill=(182,188,246,r.randint(30,105)))
    path=OUT/"library_backdrop.png"
    im.convert("RGB").save(path,optimize=True)
    print("LIBRARY",path,(w,h))

def clockwork():
    w,h=3700,1060
    im,r=paint("clockwork",w,h,13007,(12,26,37),(69,48,35))
    smog=Image.new("RGBA",(w,h));sd=ImageDraw.Draw(smog,"RGBA")
    for j in range(12):
        y=240+j*52
        sd.line((0,y,w,y+r.randrange(-20,20)),fill=(177,111,52,10),width=35)
    im.alpha_composite(smog.filter(ImageFilter.GaussianBlur(32)))
    d=ImageDraw.Draw(im,"RGBA")
    # Vast layered clocktower skyline, smoke stacks, cable runs.
    for depth in range(3):
        for i in range(22):
            x=55+i*180+r.randint(-33,31)
            top=r.randint(60,275)+depth*68
            width=r.randint(40,88)
            d.polygon([(x-width,770),(x-width,top+75),(x-16,top+10),
                       (x,top-35),(x+20,top+12),(x+width,top+72),(x+width,770)],
                      fill=(36+depth*11,45+depth*6,49+depth*2,125+depth*17))
            if i%3==0:
                d.rectangle((x-width*.5,top-100,x-width*.5+20,top+20),
                            fill=(76,61,51,123))
                for p in range(5):
                    d.ellipse((x-60-p*8,top-112-p*17,x-20+p*9,top-72-p*14),
                              fill=(117,105,98,15))
            # Mechanical window glows and long vertical copper ribs.
            for row in range(4):
                y=top+110+row*93
                d.rectangle((x-24,y,x-10,y+20),fill=(200,141,78,42))
                d.rectangle((x+11,y+2,x+27,y+22),fill=(210,149,91,38))
            d.line((x-width*.72,top+90,x-width*.72,685),
                   fill=(143,111,75,52),width=3)
    # Monumental overlapping toothed gear skeletons.
    for i in range(18):
        x=160+i*210+r.randrange(-22,25)
        y=250+(i%4)*93
        radius=79+(i%5)*21
        col=(141,98,60,74 if i%2 else 104)
        d.ellipse((x-radius,y-radius,x+radius,y+radius),outline=col,width=18)
        d.ellipse((x-radius*.53,y-radius*.53,x+radius*.53,y+radius*.53),
                  outline=(83,74,63,102),width=12)
        d.ellipse((x-20,y-20,x+20,y+20),fill=(72,61,59,128))
        for n in range(16):
            a=2*pi*n/16
            ex=x+cos(a)*radius
            ey=y+sin(a)*radius
            d.line((ex-cos(a)*16,ey-sin(a)*16,ex+cos(a)*19,ey+sin(a)*19),
                   fill=(186,128,77,99),width=14)
    # Ancient pipes, steam valves and suspended drive belts.
    for i in range(43):
        x=r.randrange(w)
        y=r.randrange(100,700)
        dx=r.randrange(75,250)
        d.line([(x,y),(x+dx,y+26),(x+dx+25,y+160)],
               fill=(112,92,68,76),width=r.randrange(4,12),joint="curve")
    # Ember, copper dust and brass highlights.
    for i in range(400):
        x=r.randrange(w);y=r.randrange(45,760);rad=r.choice((1,1,2,3))
        d.ellipse((x-rad,y-rad,x+rad,y+rad),
                  fill=(r.randint(187,247),r.randint(123,192),r.randint(65,119),
                        r.randint(34,119)))
    path=OUT/"clockwork_backdrop.png"
    im.convert("RGB").save(path,optimize=True)
    print("CLOCKWORK",path,(w,h))

if __name__=="__main__":
    library()
    clockwork()
