extends Node2D
## Foreground-depth atmospheric art shared by twelve worlds.
## Intentionally has no CollisionObject, hitboxes, lights or input handling.
const PALETTES := [
    [Color("a94668"),Color("f19aab")], # Living / blood vessels
    [Color("8e6aa8"),Color("ffd3ed")], # Toybox / porcelain dust
    [Color("3fa9bd"),Color("a2fff1")], # Ocean / light in suspension
    [Color("508e66"),Color("c3f7a2")], # Spore / living spores
    [Color("7664ad"),Color("e1d4ff")], # Gravity / levitating stone
    [Color("5a81ab"),Color("e3d0a5")], # Library / ink flecks
    [Color("9e734b"),Color("f3cb85")], # Clockwork / brass
    [Color("679fa9"),Color("ddf8ff")], # Mirror / glints
    [Color("e69ab4"),Color("ffeed4")], # Sugar / syrup crystals
    [Color("7b8c8d"),Color("dce4d6")], # Graveyard / cold ash
    [Color("cd653f"),Color("ffdf96")], # Forge / rising cinders
    [Color("8876b3"),Color("d1f8ee")]  # Void / broken reality
]
var biome:int=0
var span:float=3800.0
var top:float=-180.0
var bottom:float=460.0
var _clock:float=0.0

func configure(id:int,world_span:float,upper:float=-180.0,lower:float=460.0)->void:
    biome=clampi(id,0,PALETTES.size()-1)
    span=maxf(100.0,world_span)
    top=upper
    bottom=maxf(top+100.0,lower)
    name="AtmosphericPresentation"

func _process(delta:float)->void:
    _clock+=delta
    queue_redraw()

func _draw()->void:
    var shade:Color=PALETTES[biome][0]
    var accent:Color=PALETTES[biome][1]
    var vertical:float=bottom-top
    # Wide, deliberately low-opacity beams: atmosphere without washed-out combat.
    var columns:int=maxi(1,int(ceil(span/325.0)))
    for i in range(columns):
        var x:float=118.0+float(i)*325.0+sin(_clock*.13+float(i)) * 12.0
        var breathe:float=.75+.25*sin(_clock*.56+float(i)*1.9)
        var width:float=32.0+float(i%4)*9.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-width,top),Vector2(x+width,top),
            Vector2(x+width*2.8,bottom),Vector2(x-width*2.2,bottom)
        ]),Color(shade,.022*breathe))
        draw_line(Vector2(x,top+27.0),Vector2(x+sin(_clock*.24+i)*18,bottom-80),
            Color(accent,.037*breathe),2.0,true)
    # Two subtly different drift speeds establish depth; fixed seeded offsets
    # guarantee deterministic positions and no frame-to-frame random flicker.
    var count:int=mini(170,maxi(25,int(span/25.0)))
    for i in range(count):
        var lane:float=fposmod(float(i)*199.0+float(i%7)*23.0,span)
        var drift:float=_clock*(4.0+float(i%6)*1.45)
        var x:float=fposmod(lane+drift,span)
        var y:float=top+fposmod(float(i)*83.0+_clock*(7.0+float(i%5)*2.0),vertical)
        var alpha:float=.105+.075*(.5+.5*sin(_clock*.73+i*1.71))
        var radius:float=1.0+float(i%3)*.48
        if biome==10: # Forge cinders rise instead of settling.
            y=bottom-fposmod(float(i)*83.0+_clock*(13.0+float(i%5)*3.0),vertical)
            alpha*=1.35
        elif biome==2: # Ocean blooms: bubbles drift against gravity.
            y=bottom-fposmod(float(i)*101.0+_clock*(9.0+float(i%4)*3.0),vertical)
        elif biome==7: # Glass specks catch light as slender shards.
            draw_line(Vector2(x,y-6),Vector2(x+2,y+4),Color(accent,alpha),1.5,true)
            continue
        elif biome==9: # Gravestone cold ash has a slow lateral fall.
            x=fposmod(lane+_clock*2.0,span)
            alpha*=.72
        draw_circle(Vector2(x,y),radius,Color(accent,alpha))
    # Distinct slow architectural strokes and restrained near-ground glows.
    for i in range(maxi(1,int(span/540.0))):
        var center:=Vector2(195.0+float(i)*540.0,bottom-145.0)
        var pulse:float=.6+.4*sin(_clock*.43+i*.9)
        if biome in [0,3]: # roots, vessels or mushroom gill arcs
            draw_arc(center,61.0+float(i%3)*13.0,PI*.16,PI*.88,34,
                Color(accent,.095*pulse),3.0,true)
        elif biome in [4,7,11]: # dislocated arcs of gravity, glass, reality
            draw_arc(center,45.0,PI*.95,PI*1.88,35,
                Color(accent,.12*pulse),2.2,true)
            draw_line(center+Vector2(-58,-25),center+Vector2(41,-59),
                Color(accent,.075*pulse),2.0,true)
        elif biome in [6,10]: # furnace / clock mechanism breathing
            draw_arc(center,35.0,PI*.18,PI*.84,32,
                Color(accent,.12*pulse),4.0,true)
            draw_circle(center,5.0,Color(accent,.12*pulse))
        else: # restrained candle and dust halos in quieter biomes
            draw_arc(center,38.0,PI*.12,PI*.92,32,
                Color(accent,.055*pulse),2.2,true)
        _draw_biome_motif(center+Vector2(0,-8),accent,pulse)
    # The Ocean route runs vertically for several screens. Place quiet bubble
    # halos throughout the climb, not only near the bottom of the map.
    if biome==2:
        for tier in range(maxi(1,int(vertical/480.0))):
            var y:float=top+225.0+float(tier)*480.0
            var x:float=235.0+float(tier%3)*310.0
            var float_offset:float=sin(_clock*.36+float(tier)*.8)*13.0
            _draw_biome_motif(Vector2(x+float_offset,y),accent,
                .72+.28*sin(_clock*.4+float(tier)))

# Each biome gets a quiet, recognisable visual motif behind its characters.
# These outlines carry no collision and are deliberately lower contrast than
# hazard telegraphs or foreground platform rims.
func _draw_biome_motif(center:Vector2,accent:Color,pulse:float)->void:
    var ink:Color=Color(accent,.12*pulse)
    var dim:Color=Color(accent,.065*pulse)
    match biome:
        0: # Pulsing organic capillaries with branching veins.
            for vein in range(3):
                var origin:Vector2=center+Vector2(-45+vein*35,27)
                draw_line(origin,origin+Vector2(sin(_clock*.5+vein)*9,-68),ink,2.0,true)
                draw_line(origin+Vector2(0,-30),origin+Vector2(18,-52),dim,1.4,true)
        1: # Suspended, stitched nursery mobiles.
            draw_line(center+Vector2(0,-84),center+Vector2(0,-18),dim,1.8,true)
            draw_arc(center+Vector2(0,-11),26,PI*.1,PI*.9,24,ink,2.5,true)
            for j in range(3):
                var x:float=-19+float(j)*19
                draw_line(center+Vector2(x,-1),center+Vector2(x,16+j%2*9),dim,1.4,true)
        2: # Floating translucent water-ring silhouettes.
            draw_arc(center,34,0,TAU,36,dim,2.1,true)
            draw_arc(center+Vector2(16,-31),13,PI*.18,PI*1.65,22,ink,2.0,true)
        3: # Fungal gills and thin curling stalks.
            draw_line(center+Vector2(0,32),center+Vector2(4,-10),dim,3.0,true)
            draw_arc(center+Vector2(4,-10),43,PI*1.05,PI*1.95,30,ink,2.4,true)
            for j in range(4):
                draw_line(center+Vector2(-21+j*14,-22),center+Vector2(-16+j*12,-10),dim,1.8,true)
        4: # Inverted royal crown floating upward.
            draw_colored_polygon(PackedVector2Array([
                center+Vector2(-28,-24),center+Vector2(-18,-52),
                center+Vector2(0,-30),center+Vector2(17,-55),
                center+Vector2(29,-22)
            ]),Color(accent,.055*pulse))
            draw_line(center+Vector2(-25,-20),center+Vector2(25,-20),ink,2.2,true)
        5: # Thin open books shedding illuminated glyph-dust.
            draw_line(center+Vector2(-29,10),center+Vector2(0,-2),ink,2.4,true)
            draw_line(center+Vector2(0,-2),center+Vector2(28,10),ink,2.4,true)
            draw_line(center+Vector2(0,-2),center+Vector2(0,21),dim,1.8,true)
            for j in range(3):
                draw_circle(center+Vector2(-13+j*13,-33-sin(_clock*.5+j)*10),2.2,ink)
        6: # Delicate clock dial with drifting mechanical hands.
            draw_arc(center,29,0,TAU,34,dim,2.3,true)
            var hand:Vector2=Vector2.from_angle(_clock*.2)*22
            draw_line(center,center+hand,ink,2.0,true)
            draw_circle(center,3.0,ink)
        7: # Fractured reflections with dislocated counterparts.
            for side in [-1.0,1.0]:
                draw_line(center+Vector2(side*12,-40),center+Vector2(side*28,31),ink,2.1,true)
                draw_line(center+Vector2(side*28,31),center+Vector2(side*13,6),dim,1.7,true)
        8: # Sweet-looking swirls with a subtly sharp core.
            draw_arc(center,27,-PI*.25,PI*1.4,32,ink,3.0,true)
            draw_circle(center+Vector2(4,-6),7.0,dim)
            draw_line(center+Vector2(-6,12),center+Vector2(11,23),dim,1.8,true)
        9: # Dim crooked crosses and weathered memorial halos.
            draw_line(center+Vector2(2,-39),center+Vector2(-3,21),ink,2.4,true)
            draw_line(center+Vector2(-19,-21),center+Vector2(22,-26),ink,2.4,true)
            draw_arc(center+Vector2(0,-13),36,PI*1.05,PI*1.9,26,dim,1.8,true)
        10: # Foundry sparks and hanging crucible silhouettes.
            draw_line(center+Vector2(-22,-51),center+Vector2(-16,2),dim,2.0,true)
            draw_line(center+Vector2(22,-51),center+Vector2(16,2),dim,2.0,true)
            draw_arc(center+Vector2(0,2),19,0,PI,25,ink,3.0,true)
        11: # Broken rings of reality with a missing segment.
            for section in range(3):
                var start:float=PI*.12+float(section)*PI*.56+_clock*.025
                draw_arc(center,25.0+section*7.0,start,start+PI*.43,18,ink,2.5,true)
            draw_line(center+Vector2(-23,-22),center+Vector2(17,15),dim,1.5,true)
