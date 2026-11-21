#!/usr/bin/env python3
"""Procedural original illustrated backdrops for Toybox and Ocean. Pillow only."""
from PIL import Image, ImageDraw, ImageFilter
from math import sin, cos, pi
from pathlib import Path
import random
OUT=Path(__file__).resolve().parents[1]/"assets"/"worlds"
OUT.mkdir(parents=True,exist_ok=True)

def toybox():
    r=random.Random(12082)
    W,H=2700,980
    im=Image.new("RGB",(W,H));pix=im.load()
    for y in range(H):
        v=y/H
        for x in range(W):
            wav=sin(x*.006+y*.02)*sin(x*.011-y*.013)
            pix[x,y]=(int(28+29*v+wav*3),int(22+21*v+wav*2),int(44+19*v+wav*4))
    im=im.convert("RGBA")
    d=ImageDraw.Draw(im,"RGBA")
    # Satin wallpaper, seams, heavily shadowed old nursery alcoves.
    for x in range(-70,W+150,260):
        d.rectangle((x,-10,x+258,805),outline=(172,116,147,49),width=5)
        for y in range(90,700,160):
            d.ellipse((x+93,y,x+159,y+65),outline=(217,153,170,29),width=3)
            d.ellipse((x+115,y+22,x+139,y+47),fill=(167,107,138,35))
            d.line([(x+126,y-20),(x+126,y+90)],fill=(188,137,160,30),width=2)
    # Pillars, stage scenery, curtains and skewed wooden toy-shelf silhouettes.
    for i in range(12):
        x=145+i*228+r.randint(-15,20)
        d.rectangle((x-23,150,x+24,880),fill=(41,28,55,142),outline=(166,108,121,70),width=4)
        for j in range(4):
            y=210+j*154
            d.polygon(((x-80,y+20),(x+90,y+20),(x+73,y+37),(x-70,y+37)),
                      fill=(62,38,66,163))
            for n in range(3):
                tx=x-55+n*47
                d.rectangle((tx,y-23,tx+20,y+18),fill=(153,95,124,48))
                d.ellipse((tx+3,y-35,tx+17,y-19),fill=(206,148,176,54))
    for i in range(7):
        x=285+i*385
        d.polygon(((x-170,-60),(x-145,260),(x-65,500),(x,600),(x+25,190),(x+100,-60)),
                  fill=(78,43,78,100))
        d.line(((x-170,0),(x-130,280),(x-78,380)),fill=(206,147,176,53),width=6)
    # Broad disused proscenium arches and gigantic cut-out doll eyes.
    for i,x in enumerate((400,1150,1940,2510)):
        y=330+(i%2)*20
        d.arc((x-175,y-195,x+175,y+155),185,350,fill=(188,125,157,96),width=18)
        d.arc((x-145,y-160,x+145,y+125),182,350,fill=(30,24,50,142),width=12)
        d.ellipse((x-80,y-85,x+70,y+60),fill=(55,35,62,170))
        for dx in (-33,29):
            d.ellipse((x+dx-14,y-24,x+dx+14,y+12),fill=(221,190,196,80))
            d.ellipse((x+dx-6,y-14,x+dx+7,y+2),fill=(21,21,40,154))
        d.arc((x-35,y-6,x+30,y+57),10,170,fill=(234,153,177,75),width=4)
    # Dangling puppet strings; all behind active scenery and platform edges.
    for i in range(60):
        x=r.randrange(W)
        h=r.randrange(110,780)
        d.line(((x,0),(x+r.randrange(-20,20),h)),fill=(211,173,192,r.randrange(18,53)),width=1)
    # Stacked far scenery toys and a low bed of violet dust.
    for i in range(46):
        x=r.randrange(W)
        y=r.randrange(590,815)
        size=r.randrange(17,54)
        d.rectangle((x,y,x+size,y+size),fill=(96,63,91,110),outline=(209,143,152,42),width=2)
    shade=Image.new("RGBA",(W,H));sd=ImageDraw.Draw(shade,"RGBA")
    for j in range(10):
        y=610+j*32
        sd.line(((0,y),(W,y+r.randint(-10,10))),fill=(209,106,151,8),width=23)
    im.alpha_composite(shade.filter(ImageFilter.GaussianBlur(23)))
    for i in range(180):
        x=r.randint(0,W-1);y=r.randint(0,790)
        rad=r.choice((1,1,2,2,3))
        d.ellipse((x-rad,y-rad,x+rad,y+rad),fill=(244,171,213,r.randint(42,110)))
    path=OUT/"toybox_backdrop.png"
    im.convert("RGB").save(path,optimize=True)
    print("TOYBOX",path,Image.open(path).size)

def ocean():
    r=random.Random(12083)
    W,H=1280,4080
    # pixel y=0 corresponds to world y=-3200
    im=Image.new("RGB",(W,H));pix=im.load()
    for y in range(H):
        v=y/H
        for x in range(W):
            u=x/W
            swell=sin(x*.012+y*.003)*sin(x*.003-y*.005)
            # luminous upper abyss, cobalt lower sky
            pix[x,y]=(int(4+10*v+3*swell),
                      int(19+30*v+12*(1-v)+3*swell),
                      int(39+27*v+13*(1-v)+4*swell))
    im=im.convert("RGBA")
    # Translucent diagonal shafts diverging through multiple water chambers
    beams=Image.new("RGBA",(W,H));d=ImageDraw.Draw(beams,"RGBA")
    for i in range(22):
        x=r.randrange(-350,1400);y=r.randrange(-350,3500)
        width=r.randrange(60,185);length=r.randrange(420,1250)
        d.polygon(((x,y),(x+width,y),(x+width+220,y+length),(x+155,y+length)),
                  fill=(87,222,223,r.randrange(7,20)))
    im.alpha_composite(beams.filter(ImageFilter.GaussianBlur(15)))
    d=ImageDraw.Draw(im,"RGBA")
    # Receding abyssal cliffs with ruined towers and rib cages.
    for side in (-1,1):
        for i in range(26):
            y=i*165+r.randint(-35,65)
            x=(0 if side<0 else W)
            inward=r.randrange(70,260)
            cliff=(23,69,85,91) if i%2 else (14,48,72,120)
            d.polygon(((x,y-140),(x-side*inward*.75,y-60),
                       (x-side*inward,y+90),(x,y+300)),fill=cliff)
            if i%3==0:
                tx=x-side*inward*.52
                d.line(((tx,y-90),(tx,y+235)),fill=(64,144,153,101),width=9)
                for j in range(4):
                    yy=y-40+j*63
                    d.arc((tx-42,yy-28,tx+42,yy+40),
                          200 if side<0 else 20,340 if side<0 else 160,
                          fill=(122,202,202,67),width=5)
    # Ancient towers / windows, fading vertically in the background.
    for i in range(19):
        y=85+i*203
        side=-1 if i%2 else 1
        x=(50 if side<0 else 1190)+r.randrange(-40,40)
        w=r.randrange(70,150)
        d.polygon(((x-w,y+110),(x-w,y-110),(x-30,y-160),
                   (x+w,y-95),(x+w,y+120)),fill=(15,50,65,133))
        for window in range(3):
            xx=x-50+window*46
            d.arc((xx,y-80,xx+22,y-10),180,360,
                  fill=(53,154,166,85),width=4)
    # Distant ancient creatures, ambient only
    for i in range(12):
        x=r.randint(200,1090);y=r.randint(100,3800)
        width=r.randint(60,180)
        d.ellipse((x-width,y-width*.3,x+width,y+width*.3),fill=(8,42,59,110))
        d.polygon(((x+width*.5,y-9),(x+width*1.25,y-40),
                   (x+width*1.2,y+38),(x+width*.5,y+13)),fill=(11,48,65,98))
        d.ellipse((x-width*.65,y-5,x-width*.65+5,y+2),fill=(113,233,224,140))
    # Bioluminescent particulate slowly fading into depth.
    for i in range(670):
        x=r.randint(0,W-1);y=r.randint(0,H-1);rad=r.choice((1,1,2,3))
        d.ellipse((x-rad,y-rad,x+rad,y+rad),fill=(130,242,230,r.randint(33,120)))
    # A visible inverted far surface with fine luminous foam.
    for x in range(0,W,6):
        wave=sin(x*.02)*9+sin(x*.054)*4
        y=145+wave
        d.line(((x,y),(x+6,y+sin((x+6)*.02)*9-wave)),fill=(139,248,239,65),width=3)
    path=OUT/"ocean_backdrop.png"
    im.convert("RGB").save(path,optimize=True)
    print("OCEAN",path,Image.open(path).size)

if __name__=="__main__":
    toybox()
    ocean()
