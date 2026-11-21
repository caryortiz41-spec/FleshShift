#!/usr/bin/env python3
"""Original hand-authored 10-frame 80x100 pixel-art Human sprite atlas."""
from pathlib import Path
from PIL import Image,ImageDraw
import math
OUT=Path(__file__).resolve().parents[1]/"assets"/"hero"
OUT.mkdir(parents=True,exist_ok=True)
SW,SH,FRAMES=80,100,10
atlas=Image.new("RGBA",(SW*FRAMES,SH),(0,0,0,0))
INK="#101824"; DARK="#202b39"; MID="#39485c"; LIGHT="#69839b"
ICE="#aed0d8"; BONE="#ded6c7"; SHADOW="#5e5660"; SCARF="#a74254"
SCARF_LIGHT="#e27177"; CYAN="#70e5eb"; GLOW="#c4faf0"
GOLD="#dbac70"; BOOT="#1b2533"; SHINE="#f3e5c9"
def polygon(d,points,color,outline=INK,width=2):
    d.polygon(points,fill=color)
    if outline:
        d.line(points+[points[0]],fill=outline,width=width,joint="curve")
def joint(d,x,y,r,c):
    d.ellipse((x-r,y-r,x+r,y+r),fill=c,outline=INK,width=2)
def limb(d,pts,base,accent):
    d.line(pts,fill=INK,width=10,joint="curve")
    d.line(pts,fill=base,width=7,joint="curve")
    d.line(pts[:-1],fill=accent,width=2,joint="curve")
def build(index):
    im=Image.new("RGBA",(SW,SH),(0,0,0,0))
    d=ImageDraw.Draw(im)
    t=index
    walk=(2<=index<=5)
    jump=index==6
    attack=(index in (7,8))
    hurt=index==9
    phase=(index-2)/4*2*math.pi if walk else index*math.pi
    sway=round(math.sin(phase)*2)
    hop=round(-3*abs(math.sin(phase))) if walk else (-9 if jump else 0)
    kick=round(math.sin(phase)*10) if walk else (8 if jump else 0)
    elbow=round(math.sin(phase)*5) if walk else 0
    hurt_shift=4 if hurt else 0
    Y=lambda y:y+hop
    # Blood-dark cloak hangs behind both knees, beating gently with the run.
    polygon(d,[(27,Y(43)),(51,Y(42)),(54,Y(64)),(62,Y(85)+kick//3),
               (45,Y(76)),(28,Y(89)-kick//3),(22,Y(72))],DARK,INK)
    polygon(d,[(27,Y(46)),(35,Y(53)),(33,Y(79)),(26,Y(87))],SCARF,INK,1)
    d.line([(32,Y(56)),(31,Y(74)),(27,Y(83))],fill=SCARF_LIGHT,width=2)
    # Rear boot and articulated greave.
    rx,ry=33-kick//2,83+kick//2+hop
    limb(d,[(33,Y(60)),(32-kick//3,Y(73)),(rx,ry)],MID,LIGHT)
    polygon(d,[(rx-6,ry-5),(rx+4,ry-6),(rx+9,ry+1),(rx-8,ry+2)],BOOT)
    d.line([(rx-5,ry-2),(rx+7,ry-2)],fill=ICE,width=2)
    # Front leg: animated by distinct readable gait poses.
    fx,fy=48+kick//2,84-kick//3+hop
    limb(d,[(47,Y(61)),(48+kick//2,Y(71)),(fx,fy)],MID,ICE)
    polygon(d,[(fx-6,fy-5),(fx+6,fy-6),(fx+11,fy),(fx-7,fy+2)],BOOT)
    d.line([(fx-3,fy-3),(fx+8,fy-2)],fill=GOLD,width=2)
    for xx,yy in [(35,Y(73)),(48+kick//2,Y(71))]:
        joint(d,xx,yy,3,GOLD)
    # Neck cowl and torso undercoat, with illuminated segmented armor.
    polygon(d,[(33,Y(35)),(49,Y(32)),(54,Y(41)),(55,Y(62)),
               (43,Y(68)),(27,Y(60)),(28,Y(42))],MID,INK)
    polygon(d,[(33,Y(39)),(41,Y(41)),(39,Y(58)),(30,Y(54))],SHADOW,INK,1)
    polygon(d,[(39,Y(39)),(51,Y(39)),(51,Y(58)),(43,Y(60))],LIGHT,INK,1)
    for y in (47,54):
        d.line([(31,Y(y)),(49,Y(y)+1)],fill=INK,width=2)
    d.line([(34,Y(46)),(43,Y(47))],fill=ICE,width=2)
    d.rectangle((38,Y(52),46,Y(57)),fill=INK)
    d.rectangle((40,Y(52),44,Y(56)),fill=CYAN)
    d.point((42,Y(53)),fill=GLOW)
    polygon(d,[(29,Y(60)),(51,Y(62)),(50,Y(66)),(30,Y(65))],BOOT,INK,1)
    d.rectangle((40,Y(62),44,Y(65)),fill=GOLD)
    # Back arm is exposed at side, clenched in a segmented glove.
    limb(d,[(30,Y(41)),(22,Y(51)+elbow//2),(25,Y(63)+elbow)],MID,LIGHT)
    polygon(d,[(19,Y(60)+elbow),(29,Y(60)+elbow),
               (29,Y(67)+elbow),(22,Y(70)+elbow)],BOOT)
    d.line([(22,Y(61)+elbow),(28,Y(63)+elbow)],fill=ICE,width=2)
    # Crimson scarf: hanging tails give a kinetic and unmistakable silhouette.
    polygon(d,[(30,Y(35)),(47,Y(34)),(52,Y(41)),(42,Y(44)),
               (30,Y(41))],SCARF)
    polygon(d,[(29,Y(37)),(26,Y(44)),(18-2*sway,Y(49)),
               (11-3*sway,Y(46)),(20,Y(39))],SCARF)
    d.line([(26,Y(40)),(17,Y(46)),(13-sway,Y(45))],fill=SCARF_LIGHT,width=2)
    # Direction-specific front weapon arm, only extends during attack frames.
    if attack:
        handx=62 if index==7 else 68
        handy=28 if index==7 else 48
        limb(d,[(51,Y(41)),(59,Y(42)),(handx,Y(handy))],LIGHT,ICE)
        joint(d,59,Y(42),4,GOLD)
        polygon(d,[(handx-4,Y(handy-4)),(handx+4,Y(handy-5)),
                   (handx+7,Y(handy+2)),(handx-3,Y(handy+5))],BOOT)
        # Broken reliquary blade, not a copied fantasy weapon.
        bx,by=handx+4,handy-5
        if index==7:
            polygon(d,[(bx,Y(by)),(bx+11,Y(by-29)),(bx+7,Y(by-34)),
                       (bx-4,Y(by-21))],ICE,INK,1)
            d.line([(bx+2,Y(by-14)),(bx+7,Y(by-27))],fill=CYAN,width=2)
        else:
            polygon(d,[(bx,Y(by)),(bx+12,Y(by+11)),(bx+17,Y(by+5)),
                       (bx+4,Y(by-6))],ICE,INK,1)
            d.line([(bx+4,Y(by+1)),(bx+13,Y(by+5))],fill=CYAN,width=2)
    else:
        limb(d,[(50,Y(41)),(57,Y(52)-elbow//2),
                (56,Y(62)-elbow)],LIGHT,ICE)
        joint(d,57,Y(52)-elbow//2,3,GOLD)
        polygon(d,[(50,Y(58)-elbow),(61,Y(59)-elbow),
                   (62,Y(68)-elbow),(54,Y(70)-elbow)],BOOT)
    # Angular plated shoulders and gold-studded clasp.
    polygon(d,[(25,Y(38)),(31,Y(31)),(39,Y(35)),(36,Y(44)),
               (26,Y(46))],MID)
    polygon(d,[(47,Y(34)),(53,Y(32)),(61,Y(41)),
               (58,Y(47)),(49,Y(44))],ICE)
    polygon(d,[(52,Y(35)),(59,Y(40)),(57,Y(43)),(49,Y(41))],LIGHT,INK,1)
    d.point((55,Y(39)),fill=GLOW)
    # Hooded helmet is taller and narrower than the old primitive ball head.
    polygon(d,[(30,Y(31)),(27,Y(20)),(31,Y(11)),
               (44,Y(7)),(54,Y(14)),(57,Y(26)),
               (52,Y(35)),(34,Y(35))],DARK,INK)
    polygon(d,[(32,Y(20)),(38,Y(13)),(51,Y(15)),(54,Y(26)),
               (48,Y(32)),(34,Y(30))],MID,INK,1)
    polygon(d,[(38,Y(18)),(50,Y(17)),(55,Y(22)),
               (49,Y(27)),(34,Y(27))],BOOT,INK,1)
    polygon(d,[(40,Y(20)),(51,Y(20)),(54,Y(22)),
               (45,Y(24)),(38,Y(23))],CYAN,None)
    d.line([(41,Y(20)),(53,Y(21))],fill=GLOW,width=1)
    # Carved steel brow, chipped visor and a warm, half-hidden lower face.
    d.line([(34,Y(19)),(40,Y(16)),(53,Y(17))],fill=ICE,width=2)
    polygon(d,[(35,Y(28)),(45,Y(29)),(53,Y(26)),
               (49,Y(33)),(41,Y(35)),(34,Y(33))],BONE,INK,1)
    d.line([(43,Y(32)),(50,Y(31))],fill=SHADOW,width=1)
    # Tiny cracked devotional metal medallions on each armor plate.
    for px,py in ((31,43),(53,38),(48,58)):
        d.point((px,Y(py)),fill=GOLD)
    # Injured frame glows through plates, while silhouette stays consistent.
    if hurt:
        for x,y in ((31,36),(52,25),(49,59),(34,69)):
            d.line([(x-4,Y(y-3)),(x+3,Y(y+4))],fill="#fff3d5",width=2)
        d.line([(15,34),(6,29)],fill="#f7a4a7",width=3)
    if jump:
        d.line([(28,90),(20,97)],fill="#a3cedd",width=2)
        d.line([(56,92),(62,98)],fill="#a3cedd",width=2)
    return im

for i in range(FRAMES):
    frame=build(i)
    atlas.alpha_composite(frame,(i*SW,0))
atlas.save(OUT/"human_reliquary_atlas.png",optimize=True)
print("OUTPUT",OUT/"human_reliquary_atlas.png",atlas.size)
