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
