#!/usr/bin/env python3
"""Original, local, reproducible FLESHSHIFT illustration and wordmark.
Uses Pillow shipped with Genesis; no third-party downloaded imagery.
"""
from PIL import Image,ImageDraw,ImageFont,ImageFilter
from math import sin,cos,pi,hypot
import random
from pathlib import Path
random.seed(5047)
OUT=Path(__file__).resolve().parent.parent/'assets'/'title'
OUT.mkdir(parents=True,exist_ok=True)
S=2
W,H=1152,648
sz=(W*S,H*S)
bg=Image.new('RGB',sz)
px=bg.load()
# dark ink with teal near the creature, deep purple-violet towards the floor.
for y in range(H*S):
    yn=y/(H*S)
    for x in range(W*S):
        xn=x/(W*S)
        mist=max(0.0,1-hypot((xn-.77)*1.2,(yn-.44)*1.42))
        left=max(0,1-xn*1.9)
        cloud=(sin(xn*31+yn*18)*sin(xn*13-yn*34)+sin(xn*67+yn*29))*.5
        grain=random.randrange(-4,5)
        r=int(9+yn*10+mist*13+cloud*3+grain)
        g=int(11+mist*14+cloud*3+grain)
        b=int(22+yn*11+mist*23+cloud*5+grain)
        px[x,y]=(max(0,min(255,r)),max(0,min(255,g)),max(0,min(255,b)))
bg=bg.convert('RGBA')
def draw_on(im):
    return ImageDraw.Draw(im,'RGBA')
def xy(x,y):return (int(x*S),int(y*S))
def points(p):return [xy(x,y) for x,y in p]
def polygon(im,p,fill):draw_on(im).polygon(points(p),fill=fill)
def line(im,p,fill,width=1,joint='curve'):draw_on(im).line(points(p),fill=fill,width=max(1,int(width*S)),joint=joint)
def ellipse(im,box,fill,outline=None,width=1):
    d=draw_on(im);d.ellipse((box[0]*S,box[1]*S,box[2]*S,box[3]*S),fill=fill,outline=outline,width=int(width*S))
def glow_poly(im,p,color,blur):
    overlay=Image.new('RGBA',sz)
    polygon(overlay,p,color)
    im.alpha_composite(overlay.filter(ImageFilter.GaussianBlur(blur*S)))
def glow_ellipse(im,box,color,blur):
    overlay=Image.new('RGBA',sz)
    ellipse(overlay,box,color)
    im.alpha_composite(overlay.filter(ImageFilter.GaussianBlur(blur*S)))
# Environment: haze, distant tormented arches, cracked ground.
env=Image.new('RGBA',sz)
for i in range(7):
    cx=660+i*105
    y=140+(i%3)*43
    line(env,[(cx-55,650),(cx-8,y),(cx+34,y-29),(cx+85,650)],(102,65,95,34),12)
    line(env,[(cx-55,650),(cx-8,y)],(9,8,23,105),5)
for i in range(16):
    x=400+i*60
    line(env,[(x,648),(x+random.randint(-22,25),505)],(115,55,94,28),1.2)
ellipse(env,(560,356,1210,850),(126,31,64,28))
bg.alpha_composite(env)
glow_ellipse(bg,(619,80,1143,570),(40,163,148,63),75)
glow_ellipse(bg,(730,129,1080,501),(201,50,111,55),79)
# Creature silhouettes and layered chitin, asymmetrical wings.
body=Image.new('RGBA',sz)
# far wing left, dark membrane with torn lobes
polygon(body,[(810,363),(757,300),(705,174),(685,235),(640,191),(667,322),(638,364),(714,412),(807,440)],
        (43,42,75,255))
polygon(body,[(803,359),(750,299),(703,220),(724,339),(683,359),(748,398)],
        (75,90,124,215))
for j in range(5):
    line(body,[(800,369),(729-j*11,270-j*18)],(100,156,162,116),2.3)
# far wing right fire-stained bone
polygon(body,[(911,338),(985,264),(1053,142),(1091,252),(1136,202),(1107,358),(1161,390),(1044,441),(937,432)],
        (65,35,56,255))
polygon(body,[(924,347),(1016,284),(1057,208),(1072,338),(1121,368),(1021,415)],(136,53,71,217))
for i in range(5):
    line(body,[(933,368),(1047+i*11,282+i*24)],(206,111,96,106),2.5)
# serpentine tail behind legs: multiple heavy tapered strokes
line(body,[(867,464),(801,512),(859,565),(945,581),(1012,550),(1037,602)],
     (23,62,73,245),31)
line(body,[(867,463),(812,509),(863,553),(948,572),(1013,547)],(47,155,148,162),13)
polygon(body,[(1024,578),(1073,592),(1069,635),(1037,604),(1017,620)],(55,182,168,233))
# legs (long digitigrade)
for side in [-1,1]:
    x=880+side*55
    line(body,[(x,420),(x+side*21,504),(x+side*3,550)],(25,25,45,255),37)
    line(body,[(x-7,437),(x+side*14,495)],(91,83,105,220),17)
    polygon(body,[(x+side*3,535),(x-side*11,563),(x+side*7,589),(x+side*38,573),(x+side*36,548)],(38,37,56,255))
    for j in range(3):
        line(body,[(x+side*17,572),(x+side*(27+j*13),583-j*4)],(201,201,185,190),5)
# body silhouette with shoulder hump and flared pelvis
polygon(body,[(824,309),(845,255),(887,225),(931,248),(965,289),(985,403),(938,494),(873,506),(813,444),(796,358)],
        (21,22,39,255))
polygon(body,[(837,313),(851,278),(891,251),(930,272),(955,309),(961,418),(932,464),(868,475),(830,420)],
        (48,45,72,255))
# sculpted chitin panels
polygon(body,[(838,310),(879,271),(885,345),(866,432),(831,401)],(68,69,102,238))
polygon(body,[(901,278),(933,293),(949,380),(930,438),(892,458)],(77,57,92,242))
polygon(body,[(847,306),(864,320),(854,390),(840,375)],(109,117,139,180))
polygon(body,[(917,310),(936,321),(938,385),(922,404)],(139,76,101,201))
# rib structures
for side in [-1,1]:
    for j in range(5):
        yy=315+j*23
        line(body,[(892,yy),(892+side*(34-j),yy+10),(891+side*(53-j*4),yy+25)],
             (144,139,151,135),4)
# huge arms and talon clusters
for side in [-1,1]:
    x=890+side*70
    shoulder=(x,292)
    elbow=(x+side*65,397)
    wrist=(x+side*57,485)
    line(body,[shoulder,elbow,wrist],(24,31,47,255),33)
    line(body,[(x+side*5,310),(x+side*57,384)],(103,111,131,192),13)
    ellipse(body,(elbow[0]-17,elbow[1]-17,elbow[0]+17,elbow[1]+17),(60,63,80,255))
    polygon(body,[(wrist[0]-22,472),(wrist[0]+21,468),(wrist[0]+14,513),(wrist[0]-12,515)],(39,46,61,255))
    for j in range(4):
        xf=wrist[0]+side*(j-1.5)*11
        line(body,[(xf,499),(xf+side*(10+j*4),531+j*5)],(118,133,141,232),5)
        polygon(body,[(xf+side*(9+j*4),526+j*5),(xf+side*(18+j*5),552+j*5),(xf+side*(5+j*3),539+j*5)],(209,210,188,249))
# horned head as elongated animal skull
polygon(body,[(846,254),(833,215),(837,165),(864,144),(892,158),(909,146),(935,177),(937,231),(911,265),(875,276)],
        (25,27,43,255))
polygon(body,[(849,213),(854,169),(876,157),(895,173),(883,244),(861,256)],(99,105,129,218))
polygon(body,[(901,174),(927,185),(924,220),(909,252),(893,251)],(66,53,81,249))
# horns curving upward
polygon(body,[(843,192),(809,124),(809,67),(833,119),(864,172)],(182,189,193,242))
polygon(body,[(923,189),(962,125),(971,69),(981,134),(939,208)],(154,178,183,250))
polygon(body,[(863,150),(882,96),(898,131),(909,158)],(97,102,136,240))
# muzzle and tooth grille
polygon(body,[(867,223),(902,229),(920,245),(903,266),(870,257)],(39,42,63,255))
line(body,[(872,243),(913,244)],(203,199,174,220),3)
for tooth in range(6):
    x=878+tooth*6
    polygon(body,[(x,241),(x+4,241),(x+1,252)],(217,218,204,245))
# emissive eye sockets
ellipse(body,(850,191,876,205),(4,15,26,255))
ellipse(body,(899,194,924,208),(7,12,25,255))
# pale green eyes and tiny red tracer 
ellipse(body,(860,194,869,201),(125,250,204,255))
ellipse(body,(908,196,917,203),(255,159,113,255))
# precious core & organic filaments
for j in range(13):
    ang=2*pi*j/13
    p1=(898+cos(ang)*28,365+sin(ang)*28)
    p2=(898+cos(ang)*62,365+sin(ang)*68)
    line(body,[p1,p2],(76,209,179,180),3)
ellipse(body,(858,324,937,404),(39,107,117,242))
ellipse(body,(869,334,926,394),(124,215,198,255))
ellipse(body,(880,345,915,382),(12,30,47,255))
ellipse(body,(886,353,911,376),(160,255,224,255))
# seams / smaller engraved organic plates
for j in range(17):
    x=random.randint(831,955)
    y=random.randint(283,450)
    if (x-893)**2/120**2+(y-368)**2/145**2 <1 and not (861<x<929 and 324<y<406):
        line(body,[(x,y),(x+random.choice([-1,1])*random.randint(8,19),y+random.randint(4,14))],
             (157,138,156,random.randint(70,150)),random.uniform(1,2.2))
# Creature cast shadow, then foreground.
shadow=body.filter(ImageFilter.GaussianBlur(12*S))
bg.alpha_composite(Image.blend(Image.new('RGBA',sz),shadow,.18))
bg.alpha_composite(body)
# Core glow over head/chest, sparse floating dust
glow_ellipse(bg,(860,326,936,402),(85,255,212,70),32)
glow_ellipse(bg,(860,190,877,207),(125,255,212,61),14)
fx=Image.new('RGBA',sz)
for i in range(110):
    x=random.uniform(550,1150)
    y=random.uniform(20,625)
    c=random.choice([(98,219,202,120),(204,111,146,95),(219,184,143,80)])
    r=random.choice([.6,.8,1.3,1.9])
    ellipse(fx,(int(x-r),int(y-r),int(x+r),int(y+r)),c)
for j in range(12):
    x=random.randint(700,1140);y=random.randint(60,580)
    line(fx,[(x,y),(x+random.randint(-17,17),y+random.randint(17,38))],(174,109,130,65),1)
bg.alpha_composite(fx)
# darken left 60% for text legibility via horizontal transparent overlay
veil=Image.new('RGBA',sz)
vpx=veil.load()
for x in range(665*S):
    alpha=int(80*(1-max(0,x/(665*S))**1.25))
    for y in range(H*S):vpx[x,y]=(4,6,15,alpha)
bg.alpha_composite(veil)
bg=bg.convert('RGB').resize((W,H),Image.Resampling.LANCZOS)
bg.save(OUT/'title_painting.png',optimize=True)
# Separate typographic wordmark with custom metal fill, micro-cracks.
logo=Image.new('RGBA',(1150,240))
font_candidates=[
 '/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf',
 '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf']
fontfile=next(p for p in font_candidates if Path(p).exists())
font=ImageFont.truetype(fontfile,107)
mask=Image.new('L',logo.size,0);md=ImageDraw.Draw(mask)
text='FLESHSHIFT'; spacing=9
widths=[md.textbbox((0,0),c,font=font,stroke_width=0)[2] for c in text]
width=sum(widths)+spacing*(len(text)-1)
cursor=8
for c,w in zip(text,widths):
    md.text((cursor,25),c,font=font,fill=255,stroke_width=0)
    cursor+=w+spacing
# Crop to actual glyphs and center within 1150 wide.
bounds=mask.getbbox()
if bounds:
    crop=mask.crop(bounds)
    nw=min(1100,crop.width)
    crop=crop.resize((nw,142),Image.Resampling.LANCZOS)
    mask=Image.new('L',logo.size,0)
    mask.paste(crop,(7,10))
m=mask.filter(ImageFilter.GaussianBlur(14))
halo=Image.new('RGBA',logo.size,(100,225,209,0));halo.putalpha(m.point(lambda a:int(a*.43)))
logo.alpha_composite(halo)
letters=Image.new('RGBA',logo.size)
data=letters.load();alpha=mask.load()
for y in range(logo.height):
    for x in range(logo.width):
        a=alpha[x,y]
        if not a:continue
        shade=y/155
        metal=(min(255,int(240-18*shade)),min(255,int(218-67*shade)),min(255,int(192-61*shade)))
        # hairline texture makes it look forged, not a default UI font
        grain=random.randrange(-11,11)
        data[x,y]=tuple(max(0,min(255,z+grain)) for z in metal)+(a,)
logo.alpha_composite(letters)
# sparse diagonal cuts across glyphs
cuts=Image.new('RGBA',logo.size);d=ImageDraw.Draw(cuts)
for j in range(20):
    x=random.randrange(15,1050)
    y=random.randrange(15,130)
    d.line([(x,y),(x+random.randrange(4,25),y+random.randrange(2,8))],fill=(14,16,28,130),width=2)
cuts.putalpha(Image.composite(cuts.getchannel('A'),Image.new('L',logo.size),mask))
logo.alpha_composite(cuts)
logo=logo.crop((0,0,1150,170)).resize((575,85),Image.Resampling.LANCZOS)
logo.save(OUT/'fleshshift_logo.png',optimize=True)
print('GENERATED',OUT/'title_painting.png',bg.size)
print('GENERATED',OUT/'fleshshift_logo.png',logo.size)
