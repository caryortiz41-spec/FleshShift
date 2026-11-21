#!/usr/bin/env python3
"""Reproducible original Mirror Realm and Sugar Nightmare backdrops. Pillow only."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter
from math import sin,cos,pi
import random
OUT=Path(__file__).resolve().parents[1]/"assets"/"worlds"
OUT.mkdir(parents=True,exist_ok=True)
W=3750
def gradient(h,top,bottom):
    im=Image.new("RGB",(W,h))
    pix=im.load()
    for y in range(h):
        t=y/h
        for x in range(W):
            haze=sin(x*.006+y*.012)*sin(x*.013-y*.017)
            pix[x,y]=tuple(max(0,min(255,round(top[c]*(1-t)+bottom[c]*t+4*haze))) for c in range(3))
    return im.convert("RGBA")
def mirror():
    r=random.Random(13108)
    H=1120
    im=gradient(H,(8,20,32),(36,39,76))
    # Mist and refracted light as faint atmospheric layers.
    haze=Image.new("RGBA",(W,H));d=ImageDraw.Draw(haze,"RGBA")
    for k in range(14):
        y=200+60*k
        d.line([(0,y),(W,y+r.randint(-30,30))],fill=(63,178,213,5+k//3),width=31)
    im.alpha_composite(haze.filter(ImageFilter.GaussianBlur(42)))
    d=ImageDraw.Draw(im,"RGBA")
    # Mismatched arches and transparent glass ribs, reflections do not agree.
    for layer in range(3):
        for i in range(17):
            x=i*237+r.randint(-80,60)+layer*29
            roof=80+layer*34+r.randint(-55,45)
            width=r.randint(58,99)
            c=(40+layer*11,76+layer*12,102+layer*13,55+layer*23)
            d.polygon([(x-width,815),(x-width,roof+167),(x-30,roof+38),
                       (x,roof-4),(x+31,roof+49),(x+width,roof+163),(x+width,815)],fill=c)
            d.line([(x-width+9,640),(x-width+9,roof+173),(x,roof+36),
                    (x+width-9,roof+173),(x+width-9,640)],
                   fill=(117,224,235,44+layer*10),width=4)
            # Apparent mirror frames float apart from their own reflection.
            yy=roof+152
            d.polygon([(x-width*.74,yy),(x+width*.71,yy-16),
                       (x+width*.75,yy+250),(x-width*.76,yy+248)],
                      fill=(73,150,181,15+layer*9))
    # Huge diamond mirrors and self-contradicting horizons.
    for i,x in enumerate((420,1320,2360,3300)):
        cy=274+(-1)**i*45
        rad=140+i%2*24
        for k in (1.2,1.04,.84):
            rr=rad*k
            d.polygon([(x,cy-rr*1.5),(x+rr*.78,cy),
                       (x,cy+rr*1.5),(x-rr*.78,cy)],
                      outline=(146,204,243,int(30+k*38)),width=5)
        d.polygon([(x,cy-rad*1.25),(x+rad*.58,cy),
                   (x,cy+rad*1.25),(x-rad*.58,cy)],
                  fill=(23,62,93,105))
        d.polygon([(x-7,cy-rad),(x+rad*.52,cy),(x-6,cy+rad)],
                  fill=(106,185,199,47))
        for j in range(7):
            a=2*pi*j/7
            d.line([(x+cos(a)*rad*.15,cy+sin(a)*rad*.35),
                    (x+cos(a)*rad*.68,cy+sin(a)*rad*1.1)],
                   fill=(199,241,252,50),width=2)
    # Glass shards and floating fragments, sharp edged but far-background.
    for i in range(145):
        x=r.randint(0,W);y=r.randint(30,820)
        scale=r.randint(9,49)
        shape=[(x-scale,y-scale*.6),(x+scale*.4,y-scale*1.2),
               (x+scale,y+scale*.3),(x-scale*.3,y+scale)]
        d.polygon(shape,fill=(76,179,205,r.randint(24,81)),
                  outline=(166,232,241,r.randint(34,85)),width=1)
    for i in range(250):
        x=r.randint(0,W-1);y=r.randint(20,830);rr=r.choice((1,1,2,3))
        d.ellipse((x-rr,y-rr,x+rr,y+rr),
                  fill=(150,230,245,r.randint(35,118)))
    out=OUT/"mirror_backdrop.png"
    im.convert("RGB").save(out,optimize=True)
    print("MIRROR",out,(W,H))
def sugar():
    r=random.Random(13109)
    H=1100
    im=gradient(H,(103,54,103),(211,123,137))
    mist=Image.new("RGBA",(W,H));d=ImageDraw.Draw(mist,"RGBA")
    for k in range(13):
        y=180+k*55
        d.line([(0,y),(W,y+r.randint(-16,16))],fill=(248,209,194,7),width=38)
    im.alpha_composite(mist.filter(ImageFilter.GaussianBlur(34)))
    d=ImageDraw.Draw(im,"RGBA")
    # Deep oversized candy citadel, scalloped gingerbread towers.
    for layer in range(3):
        for i in range(17):
            x=70+i*238+r.randint(-35,40)+layer*45
            y=230+layer*65+r.randint(-40,40)
            w=r.randint(50,105)
            height=r.randint(220,410)
            chocolate=(82+layer*10,37+layer*7,67+layer*3,90+layer*20)
            d.rectangle((x-w,y,x+w,y+height),fill=chocolate)
            d.polygon([(x-w-25,y+12),(x,y-100),(x+w+25,y+12)],
                      fill=(165+layer*13,83+layer*8,119+layer*4,120+layer*18))
            d.line([(x-w,y+20),(x,y-75),(x+w,y+20)],
                   fill=(255,215,181,60),width=7)
            for j in range(3):
                yy=y+60+j*75
                d.ellipse((x-15,yy,x+15,yy+40),fill=(43,30,55,102))
                d.arc((x-20,yy-5,x+20,yy+45),10,175,
                      fill=(254,197,211,63),width=4)
            for icing in range(7):
                xx=x-w+icing*2*w/7
                d.line([(xx,y+height),(xx+4,y+height+25+r.randint(0,24))],
                       fill=(232,162,199,65),width=5)
    # Gigantic pastel cake formations, slowly becoming more organic.
    for i,x in enumerate((330,1050,1860,2730,3440)):
        y=420+r.randint(-35,60)
        width=r.randint(175,285)
        d.ellipse((x-width,y-65,x+width,y+90),
                  fill=(242,161,180,57),outline=(255,225,200,80),width=7)
        for j in range(4):
            rr=width*(1-.16*j)
            cy=y-45*j
            d.arc((x-rr,cy-45,x+rr,cy+65),175,355,
                  fill=(240,210,168,66),width=6)
        # Small distant eyes in icing — first signs of a living cake.
        for side in (-1,1):
            d.ellipse((x+side*40-11,y-20,x+side*40+11,y+4),
                      fill=(74,36,73,72))
    # Suspended hard-candy rings and stretched taffy ribbons.
    for i in range(75):
        x=r.randint(0,W);y=r.randint(50,700)
        radius=r.randint(15,62)
        color=r.choice([(249,194,142,77),(244,164,206,74),(156,233,216,67)])
        d.arc((x-radius,y-radius,x+radius,y+radius),
              r.randint(0,45),r.randint(260,345),fill=color,width=r.randint(5,11))
        if i%3==0:
            d.line([(x,y),(x+35,y+70),(x+15,y+135)],
                   fill=(202,112,159,49),width=5)
    # Giant candy cane ruins with occasional blood-dark cracks.
    for i in range(14):
        x=i*275+r.randint(0,180)
        y=r.randint(80,260)
        d.arc((x-70,y-90,x+100,y+110),190,350,
              fill=(255,219,205,75),width=18)
        d.line([(x-70,y),(x-70,y+390)],fill=(225,163,189,64),width=16)
        for stripe in range(5):
            yy=y+25+stripe*53
            d.line([(x-83,yy),(x-56,yy-19)],fill=(149,61,100,52),width=7)
    for i in range(330):
        x=r.randint(0,W-1);y=r.randint(40,790);rr=r.choice((1,1,2,3))
        d.ellipse((x-rr,y-rr,x+rr,y+rr),
                  fill=(255,r.randint(174,235),r.randint(193,230),r.randint(35,120)))
    out=OUT/"sugar_backdrop.png"
    im.convert("RGB").save(out,optimize=True)
    print("SUGAR",out,(W,H))
if __name__=="__main__":
    mirror()
    sugar()
