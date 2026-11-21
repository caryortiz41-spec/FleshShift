#!/usr/bin/env python3
"""Original, deterministic World X-XII backdrops. Zero external assets."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
from math import sin,cos,pi
import random
OUT=Path(__file__).resolve().parents[1]/"assets"/"worlds"
OUT.mkdir(parents=True,exist_ok=True)
W=3900
def base(height,upper,lower):
    im=Image.new("RGB",(W,height))
    pixels=im.load()
    for y in range(height):
        v=y/height
        for x in range(W):
            haze=sin(x*.006+y*.012)*sin(x*.015-y*.009)
            pixels[x,y]=tuple(max(0,min(255,int(upper[k]*(1-v)+lower[k]*v+haze*3))) for k in range(3))
    return im.convert("RGBA")
def fog(im,rgb,seed):
    r=random.Random(seed);w,h=im.size
    layer=Image.new("RGBA",(w,h))
    d=ImageDraw.Draw(layer,"RGBA")
    for i in range(12):
        y=170+i*58
        d.line([(0,y),(w,y+r.randint(-30,30))],fill=(*rgb,8+i//4),width=24)
    im.alpha_composite(layer.filter(ImageFilter.GaussianBlur(32)))
def motes(d,r,w,h,colors,n):
    for i in range(n):
        x=r.randint(0,w);y=r.randint(25,h-135);rr=r.choice((1,1,2,3))
        color=r.choice(colors)
        d.ellipse((x-rr,y-rr,x+rr,y+rr),fill=(*color,r.randint(28,116)))
def graveyard():
    r=random.Random(13210);h=1040
    im=base(h,(13,20,29),(49,52,61))
    fog(im,(130,167,149),13211)
    d=ImageDraw.Draw(im,"RGBA")
    # Deep funerary city; vaults and steep tomb spires.
    for layer in range(3):
        for i in range(18):
            x=i*233+r.randint(-75,65)+layer*35
            top=r.randint(80,325)+layer*50
            width=r.randint(42,83)
            tone=(42+layer*10,51+layer*9,57+layer*10,102+layer*23)
            d.polygon([(x-width,805),(x-width,top+150),(x-17,top+20),
                       (x,top-60),(x+16,top+20),(x+width,top+150),
                       (x+width,805)],fill=tone)
            for row in range(3):
                yy=top+110+row*120
                d.arc((x-28,yy-30,x+28,yy+40),180,360,
                      fill=(157,179,164,46),width=5)
                d.rectangle((x-17,yy,x+17,yy+39),fill=(18,34,39,85))
    # Colossal distant rib-like bridges — painterly bones, not interactive geometry.
    for i in range(7):
        x=140+i*595
        y=240+r.randint(-55,45)
        d.line([(x-125,815),(x-96,y),(x+20,y-55),(x+97,800)],
               fill=(122,133,120,95),width=25)
        for rib in range(7):
            yy=y+rib*65
            width=115-rib*6
            d.arc((x-width,yy-45,x+width,yy+85),8,174,
                  fill=(150,162,139,66),width=10)
            d.arc((x-width,yy-45,x+width,yy+85),186,352,
                  fill=(150,162,139,66),width=10)
        # Green, unquiet eyes in otherwise faint skyline silhouettes.
        for side in (-1,1):
            d.ellipse((x+side*31-11,y-65,x+side*31+11,y-49),fill=(91,168,128,70))
    for i in range(110):
        x=r.randint(0,W);y=r.randint(360,840);rad=r.randint(4,18)
        d.arc((x-rad,y-rad,x+rad,y+rad),180,360,fill=(148,153,141,r.randint(22,70)),width=3)
    motes(d,r,W,h,[(170,205,181),(210,226,206),(116,187,155)],320)
    out=OUT/"graveyard_backdrop.png"
    im.convert("RGB").save(out,optimize=True)
    print("GRAVEYARD",im.size)
def forge():
    r=random.Random(13211);h=1090
    im=base(h,(19,16,27),(89,41,34))
    fog(im,(195,88,45),13212)
    d=ImageDraw.Draw(im,"RGBA")
    # Layered titanic crucibles, cliff-side steel smelters, glowing furnace eyes.
    for layer in range(3):
        for i in range(19):
            x=95+i*207+r.randint(-33,36)+layer*24
            top=55+r.randint(0,260)+layer*60
            w=r.randint(58,102)
            steel=(35+layer*11,27+layer*7,32+layer*7,104+layer*25)
            d.polygon([(x-w,795),(x-w,top+80),(x-w*.6,top),(x+w*.5,top+2),
                       (x+w,top+85),(x+w,795)],fill=steel)
            d.line([(x-w+14,top+104),(x+w-12,top+104)],fill=(194,116,72,52),width=8)
            for j in range(4):
                y=top+155+j*120
                d.rectangle((x-37,y,x+39,y+42),fill=(110,50,36,89))
                d.ellipse((x-27,y+4,x+29,y+39),fill=(240,128,52,38+layer*13))
                d.line([(x-29,y+10),(x+29,y+10)],fill=(249,169,78,68),width=3)
            for j in range(3):
                xx=x-w+24+j*(w*2-48)/2
                d.line([(xx,top-50),(xx,top+70)],fill=(123,91,87,83),width=9)
                for k in range(4):
                    d.ellipse((xx-8,top-49+k*34,xx+8,top-28+k*34),
                              outline=(205,169,128,77),width=4)
    # Steel cathedrals, giant cog teeth and lava-vein cracks.
    for i,x in enumerate((340,1210,2220,3180)):
        y=240+(i%2)*64
        rad=170
        d.ellipse((x-rad,y-rad,x+rad,y+rad),outline=(135,74,56,89),width=24)
        d.ellipse((x-rad*.55,y-rad*.55,x+rad*.55,y+rad*.55),
                  outline=(77,58,56,103),width=16)
        for j in range(18):
            a=2*pi*j/18
            xx=x+rad*cos(a);yy=y+rad*sin(a)
            d.line([(xx-cos(a)*20,yy-sin(a)*20),(xx+cos(a)*18,yy+sin(a)*18)],
                   fill=(159,102,65,75),width=16)
    for i in range(90):
        x=r.randint(0,W);y=r.randint(350,865)
        d.line([(x,y),(x+r.randint(-18,18),y+r.randint(20,70))],
               fill=(237,95,48,r.randint(20,63)),width=r.randint(1,4))
    motes(d,r,W,h,[(251,145,68),(250,209,125),(211,101,74)],410)
    out=OUT/"forge_backdrop.png"
    im.convert("RGB").save(out,optimize=True)
    print("FORGE",im.size)
def void():
    r=random.Random(13212);h=1100
    im=base(h,(7,11,26),(56,25,68))
    fog(im,(109,55,169),13213)
    d=ImageDraw.Draw(im,"RGBA")
    # Three fractured worlds visible at once: library, forge, coral ruin.
    palettes=[(92,171,171),(210,117,78),(170,136,217),(176,169,126)]
    for layer in range(3):
        for i in range(30):
            x=i*137+r.randint(-55,55)
            y=r.randint(90,750)
            rx=r.randint(45,117)
            ry=r.randint(70,180)
            col=palettes[(i+layer)%len(palettes)]
            alpha=29+layer*13
            d.polygon([(x-rx,y-ry*.38),(x+rx*.5,y-ry),
                       (x+rx,y+ry*.5),(x-rx*.4,y+ry)],
                      fill=(*col,alpha),outline=(*col,alpha+30),width=3)
            # Each shard contains broken geometry from another realm.
            for j in range(3):
                yy=y-ry*.4+j*ry*.45
                d.line([(x-rx*.4,yy),(x+rx*.5,yy-r.randint(8,48))],
                       fill=(*col,alpha+20),width=3)
    # Torn arcs in spacetime and a distant impossible singularity.
    for i,x in enumerate((520,1710,2870,3610)):
        cy=290+r.randint(-30,30)
        rad=110+i%3*48
        for j in range(3):
            rr=rad+j*39
            d.arc((x-rr,cy-rr,x+rr,cy+rr),r.randint(0,40),r.randint(250,348),
                  fill=(154+j*18,134+j*17,235,32+j*16),width=5)
        d.ellipse((x-48,cy-48,x+48,cy+48),fill=(21,13,43,135))
    for i in range(27):
        x=r.randint(0,W);y=r.randint(70,700)
        d.line([(x-55,y+50),(x+35,y-30)],fill=(175,105,206,r.randint(23,77)),width=2)
    motes(d,r,W,h,[(148,239,220),(238,151,157),(200,185,255),(221,208,142)],490)
    out=OUT/"void_backdrop.png"
    im.convert("RGB").save(out,optimize=True)
    print("VOID",im.size)
if __name__=="__main__":
    graveyard()
    forge()
    void()
