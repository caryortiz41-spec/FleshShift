#!/usr/bin/env python3
"""Original atmospheric environment paintings for Spore and Gravity. Pillow only."""
from PIL import Image, ImageDraw, ImageFilter
from math import sin, cos, pi
from pathlib import Path
import random

OUTPUT=Path(__file__).resolve().parents[1]/"assets"/"worlds"
OUTPUT.mkdir(parents=True,exist_ok=True)

def spore():
    rng=random.Random(12904)
    W,H=3400,900
    img=Image.new("RGB",(W,H))
    p=img.load()
    for y in range(H):
        v=y/H
        for x in range(W):
            wave=sin(x*.009+y*.018)*sin(x*.023-y*.005)
            p[x,y]=(max(0,int(7+20*v+2*wave)),max(0,int(17+23*v+3*wave)),max(0,int(20+17*v+2*wave)))
    img=img.convert("RGBA")
    fog=Image.new("RGBA",(W,H))
    fd=ImageDraw.Draw(fog,"RGBA")
    for row in range(7):
        y=310+row*70
        fd.line((0,y,W,y+rng.randint(-20,20)),fill=(51,158,94,12),width=35)
    img.alpha_composite(fog.filter(ImageFilter.GaussianBlur(32)))
    d=ImageDraw.Draw(img,"RGBA")
    # Receding giant fungal trunks and gnarled network of roots.
    for depth in range(3):
        for i in range(27):
            x=100+i*135+rng.randint(-35,35)
            cap_y=rng.randint(80,380)+depth*55
            rad=rng.randrange(55,105)+depth*13
            trunk=(25+depth*12,45+depth*10,48+depth*9,100+depth*25)
            cap=(74+depth*11,51+depth*8,85+depth*12,127+depth*18)
            d.polygon(((x-22,730),(x-35,560),(x-13,cap_y+20),
                       (x+19,cap_y+20),(x+27,600),(x+36,730)),fill=trunk)
            d.arc((x-rad,cap_y-55,x+rad,cap_y+65),180,359,fill=(104,224,157,50+depth*6),width=5)
            d.polygon(((x-rad,cap_y),(x-rad*.78,cap_y-43),
                       (x-rad*.25,cap_y-76),(x+rad*.38,cap_y-69),
                       (x+rad*.87,cap_y-35),(x+rad,cap_y+8)),fill=cap)
            for spot in range(5):
                sx=x+rng.uniform(-rad*.68,rad*.68)
                sy=cap_y-rng.randrange(6,52)
                rr=rng.randint(3,9)
                d.ellipse((sx-rr,sy-rr,sx+rr,sy+rr),fill=(144,245,167,70))
            for j in range(3):
                d.line((x,cap_y+j*35,x+rng.randint(-45,45),cap_y+80+j*35),
                       fill=(138,217,160,47),width=3)
    # Monumental alien fungus, silhouettes near distant skyline.
    for i in range(8):
        x=160+i*455
        r=115+rng.randint(0,50)
        cy=115+rng.randint(-50,45)
        d.polygon(((x-38,690),(x-26,cy+36),(x+37,cy+30),(x+48,690)),
                  fill=(21,55,50,146))
        d.ellipse((x-r,cy-r*.42,x+r,cy+r*.37),fill=(55,101,68,126),
                  outline=(116,226,148,70),width=5)
        for j in range(12):
            xx=x-r+j*r*2/11
            d.line((xx,cy+18,x+(xx-x)*.55,cy+66),fill=(134,221,135,44),width=2)
    # Under-canopy braided fungal threads and distant luminous nets.
    for i in range(100):
        x=rng.randrange(0,W)
        y=rng.randrange(185,620)
        ex=x+rng.randint(-125,125)
        ey=y+rng.randint(35,120)
        d.line((x,y,ex,ey),fill=(57,162,107,rng.randint(18,58)),width=rng.randint(1,4))
    for i in range(325):
        x=rng.randrange(W)
        y=rng.randrange(30,790)
        size=rng.choice((1,1,1,2,2,3))
        color=(rng.randint(102,200),rng.randint(176,255),rng.randint(117,214),rng.randint(38,153))
        d.ellipse((x-size,y-size,x+size,y+size),fill=color)
    img.convert("RGB").save(OUTPUT/"spore_backdrop.png",optimize=True)
    print("SPORE",(W,H))

def gravity():
    rng=random.Random(12905)
    W,H=3500,1060
    img=Image.new("RGB",(W,H))
    p=img.load()
    for y in range(H):
        v=y/H
        for x in range(W):
            wave=sin(x*.007-y*.015)*sin(x*.017+y*.002)
            p[x,y]=(max(0,int(21+17*v+3*wave)),max(0,int(19+12*v+2*wave)),max(0,int(43+31*v+4*wave)))
    img=img.convert("RGBA")
    d=ImageDraw.Draw(img,"RGBA")
    # Immense upside-down palace floating in the upper sky, distant city
    # hanging below the inverted horizon line.
    for depth in range(3):
        for i in range(19):
            x=80+i*195+rng.randint(-38,25)
            roof=-35+depth*18+rng.randint(-22,18)
            stem=rng.randint(110,265)+depth*25
            width=rng.randint(48,82)
            c=(62+depth*13,48+depth*12,106+depth*11,94+depth*27)
            d.polygon(((x-width,-10),(x+width,-10),
                       (x+width*.72,roof+stem*.63),
                       (x+width*.36,roof+stem),
                       (x-width*.35,roof+stem*.97),
                       (x-width*.65,roof+stem*.55)),fill=c)
            # Suspended palace windows and ribbed masonry.
            for j in range(3):
                yy=roof+32+j*45
                d.rectangle((x-30,yy,x-20,yy+22),fill=(191,164,233,47))
                d.rectangle((x+18,yy+6,x+30,yy+24),fill=(191,164,233,40))
            if i%3==0:
                tip=roof+stem+48
                d.polygon(((x-29,roof+stem-20),(x+29,roof+stem-20),
                           (x,tip)),fill=(139,124,183,91))
    # Separating sky cracks and huge suspended ring architecture.
    for x in (580,1530,2550,3250):
        cy=285+rng.randint(-45,55)
        r=135+rng.randrange(15,48)
        for radius in (r,r+27,r+48):
            d.arc((x-radius,cy-radius,x+radius,cy+radius),
                  12,310,fill=(157,142,228,42),width=6)
        d.line((x-r-31,cy+r+50,x+r+39,cy-r-36),fill=(187,157,252,35),width=4)
    for i in range(110):
        x=rng.randrange(W)
        y=rng.randrange(90,760)
        w=rng.randrange(10,49)
        h=rng.randrange(20,68)
        c=(119+rng.randint(0,40),112,185+rng.randint(0,40),rng.randint(32,96))
        d.polygon(((x-w,y-h*.33),(x+w*.6,y-h),
                   (x+w,y+h*.45),(x-w*.2,y+h)),fill=c)
        d.line((x-w,y-h*.33,x+w*.6,y-h),fill=(204,196,245,57),width=2)
    # Distant upside-down cobbled streets and hanging vines.
    for k in range(6):
        y=300+k*72
        d.arc((-180,y-150,W+180,y+150),180,355,fill=(125,112,182,25),width=4)
    mist=Image.new("RGBA",(W,H))
    md=ImageDraw.Draw(mist,"RGBA")
    for layer in range(10):
        yy=395+layer*40
        md.line((0,yy,W,yy+rng.randint(-18,18)),fill=(177,145,224,8),width=25)
    img.alpha_composite(mist.filter(ImageFilter.GaussianBlur(30)))
    d=ImageDraw.Draw(img,"RGBA")
    for i in range(270):
        x=rng.randrange(W)
        y=rng.randrange(50,780)
        rr=rng.choice((1,1,2,2,3))
        d.ellipse((x-rr,y-rr,x+rr,y+rr),
                  fill=(183,170,247,rng.randint(37,126)))
    img.convert("RGB").save(OUTPUT/"gravity_backdrop.png",optimize=True)
    print("GRAVITY",(W,H))

if __name__=="__main__":
    spore()
    gravity()
