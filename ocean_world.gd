extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/ocean_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## World III: a surreal vertical ocean at the ceiling of the sky.
const WIDTH := 1280.0
const TOP := -4400.0
const BOTTOM := 580.0
const POCKETS := [
    Rect2(295,-360,680,915),
    Rect2(215,-1120,770,820),
    Rect2(330,-1880,660,830),
    Rect2(200,-3150,860,1500),
    Rect2(195,-3800,795,850),
    Rect2(270,-4570,760,870)
]
const MONSTER_NAMES := [
    "HOLLOWJAW", "BELLMOTHER", "RIBCAGE TITAN",
    "MANY-EYED MANTA", "LANTERN ANGLER"
]
var _rng := RandomNumberGenerator.new()
var elapsed: float = 0.0
var monster_wait: float = 4.5
var monster_active: bool = false
var monster_kind: int = -1
var monster_height: float = 0.0
var monster_x: float = 0.0
var monster_direction: float = 1.0
var monster_scale: float = 1.0
var monster_speed: float = 0.0
var monster_passes: int = 0
var _player: Node2D
# Aurora illuminates the entire ascent, surging during the Skywhale breach.
var aurora_surge: float = 0.0
var aurora_brightness: float = 0.72

func _draw_aurora() -> void:
    # Flowing emerald light curtains (screen-independent world coordinates).
    # Each curtain uses irregular translucent strips and illuminated crests.
    # A slow phase drift keeps the phenomenon alive without visual flashing.
    var shine := aurora_brightness + aurora_surge*0.50
    var shades := [
        Color(0.20,0.95,0.48,0.21*shine),
        Color(0.39,1.0,0.64,0.14*shine),
        Color(0.10,0.78,0.45,0.21*shine),
        Color(0.58,1.0,0.76,0.13*shine)
    ]
    for curtain in range(4):
        var layer_offset := float(curtain)*318.0
        for segment in range(52):
            var x0 := float(segment)*26.0-25.0
            var x1 := x0+28.0
            var phase := elapsed*(0.18+float(curtain)*0.038)
            var wavex0 := sin(x0*0.0055+phase+float(curtain)*1.2)
            var wavex1 := sin(x1*0.0055+phase+float(curtain)*1.2)
            var detail0 := sin(x0*0.018-phase*0.8+float(curtain))
            var detail1 := sin(x1*0.018-phase*0.8+float(curtain))
            var upper := -4250.0+layer_offset
            var y0 := upper+wavex0*86.0+detail0*22.0
            var y1 := upper+wavex1*86.0+detail1*22.0
            var tip0 := y0+540.0+sin(x0*0.011+phase*1.9)*110.0
            var tip1 := y1+540.0+sin(x1*0.011+phase*1.9)*110.0
            var translucent: Color = shades[curtain]
            var alpha_wave := 0.62+0.35*sin(x0*0.015+phase*2.0+curtain)
            translucent.a *= alpha_wave
            draw_colored_polygon(PackedVector2Array([
                Vector2(x0,y0),Vector2(x1,y1),Vector2(x1,tip1),Vector2(x0,tip0)
            ]), translucent)
            draw_line(Vector2(x0,y0),Vector2(x1,y1),
                Color(0.58,1.0,0.75,0.34*shine*alpha_wave),2.5,true)
    # Smaller green curtains repeat lower down the ascent in the sky haze.
    for bank in range(3):
        var ybase := -1750.0+float(bank)*660.0
        for segment in range(32):
            var x0 := float(segment)*42.0-10.0
            var x1 := x0+44.0
            var phase := elapsed*0.28+float(bank)*2.1
            var wave0 := sin(x0*0.007+phase)*65.0
            var wave1 := sin(x1*0.007+phase)*65.0
            var green := Color(0.28,0.92,0.5,0.052*shine)
            draw_colored_polygon(PackedVector2Array([
                Vector2(x0,ybase+wave0),Vector2(x1,ybase+wave1),
                Vector2(x1,ybase+wave1+310.0),Vector2(x0,ybase+wave0+310.0)
            ]),green)


func _ready() -> void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(2,WIDTH,TOP,BOTTOM)
    add_child(layer)
    _rng.randomize()
    _player = get_tree().get_first_node_in_group("player") as Node2D

func _process(delta: float) -> void:
    elapsed += delta
    if monster_active:
        monster_x += monster_direction*monster_speed*delta
        if monster_x < -1000.0 or monster_x > WIDTH+1000.0:
            monster_active = false
            monster_passes += 1
            monster_wait = _rng.randf_range(7.0,15.0)
    else:
        monster_wait -= delta
        if monster_wait <= 0.0:
            _spawn_monster()
    queue_redraw()

func _spawn_monster() -> void:
    monster_kind = _rng.randi_range(0,4)
    monster_direction = -1.0 if _rng.randf() < 0.5 else 1.0
    monster_scale = _rng.randf_range(0.8,1.55)
    monster_speed = _rng.randf_range(105.0,225.0)
    monster_x = WIDTH+620.0 if monster_direction < 0.0 else -620.0
    var center_y: float = _player.global_position.y if is_instance_valid(_player) else 0.0
    monster_height = clampf(center_y+_rng.randf_range(-255.0,245.0),TOP+120.0,BOTTOM-200.0)
    monster_active = true

# The vertical painting finishes above the ocean's last traversable pocket.
# Extend its true bottom-edge palette to the seabed, never the water hitboxes.
func _draw_deep_seabed_extension()->void:
    var edge_y:float=TOP+float(ILLUSTRATED_BACKDROP.get_height())
    if edge_y>=BOTTOM:return
    var remaining:float=BOTTOM-edge_y
    draw_texture_rect_region(ILLUSTRATED_BACKDROP,
        Rect2(0,edge_y,WIDTH,remaining),
        Rect2(0,ILLUSTRATED_BACKDROP.get_height()-1,WIDTH,1))
    # Sediment bands and eroded shadow columns continue the drowned ruins.
    for depth in range(5):
        var y:float=edge_y+depth*remaining/5.0
        var alpha:float=.045+.012*depth
        draw_rect(Rect2(0,y,WIDTH,remaining/5.0+1),Color(.04,.18,.27,alpha))
    for ruin in range(7):
        var x:float=50+ruin*191.0
        var column_height:float=170+float(ruin%3)*65.0
        var y:float=BOTTOM-column_height
        draw_rect(Rect2(x,y,54,column_height),Color(.07,.20,.27,.31))
        draw_rect(Rect2(x-12,y-18,78,20),Color(.19,.43,.49,.30))
        for fissure in range(3):
            draw_line(Vector2(x+8+fissure*14,y+22),
                Vector2(x+16+fissure*11,y+column_height*.62),
                Color(.41,.68,.72,.14),2,true)
    for bubble in range(36):
        var x:float=fposmod(39.0+bubble*83.0+elapsed*(3+bubble%4),WIDTH)
        var y:float=edge_y+fposmod(float(bubble)*51.0-elapsed*(10+bubble%5*3),remaining)
        draw_arc(Vector2(x,y),2+float(bubble%3),0,TAU,16,
            Color(.70,.95,1,.22),1.5,true)

# Atmospheric composition for the full upside-down ascent. These shapes are
# drawn inside the background CanvasItem, not on the collision/water layers.
# Their subdued colors frame the traverse while preserving hazard contrast.
func _draw_abyssal_garden()->void:
    for garden in range(12):
        var base_y:float=410.0-float(garden)*410.0
        var on_left:bool=garden%2==0
        var anchor_x:float=26.0 if on_left else WIDTH-26.0
        var inward:float=1.0 if on_left else -1.0
        # Several broad translucent fronds form a silhouette against the
        # illuminated water pockets, but stop outside their central lanes.
        for frond in range(5):
            var height:float=135.0+float((garden+frond)%4)*51.0
            var sway:float=sin(elapsed*.57+garden*.9+frond*1.25)*18.0
            var reach:float=23.0+frond*20.0
            var root:Vector2=Vector2(anchor_x,base_y)
            var shoulder:Vector2=root+Vector2(inward*(reach+sway*.38),-height*.54)
            var tip:Vector2=root+Vector2(inward*(reach*1.7+sway),-height)
            # Two convex triangles form the slender frond. A five-vertex
            # bent polygon can self-intersect as the current sways.
            draw_colored_polygon(PackedVector2Array([
                root+Vector2(-inward*5.0,0),
                shoulder+Vector2(-inward*13.0,9),
                root+Vector2(inward*10.0,0)
            ]),Color(.055,.24,.28,.27))
            draw_colored_polygon(PackedVector2Array([
                shoulder+Vector2(-inward*13.0,9),
                tip,
                shoulder+Vector2(inward*12.0,-13)
            ]),Color(.055,.24,.28,.27))
            draw_line(root,shoulder,Color(.22,.67,.64,.25),3,true)
            draw_line(shoulder,tip,Color(.31,.86,.72,.24),2,true)
            for bud in range(3):
                var factor:float=.35+float(bud)*.23
                var pos:Vector2=shoulder.lerp(tip,factor)
                var glow:float=.68+.32*sin(elapsed*1.4+garden+frond*.8+bud)
                draw_circle(pos,5.3,Color(.17,.89,.79,.13*glow))
                draw_circle(pos,1.9,Color(.62,1,.86,.39*glow))
    # A scattering of luminous jelly spores at every depth keeps the abyss
    # alive without casting fake solid floors or hiding active enemies.
    for mote in range(86):
        var x:float=fposmod(37.0+mote*193.0+sin(elapsed*.39+mote)*13.0,WIDTH)
        var y:float=TOP+fposmod(mote*137.0-elapsed*(6.0+mote%4*2.0),BOTTOM-TOP)
        var pulse:float=.65+.35*sin(elapsed*.82+mote*1.21)
        draw_circle(Vector2(x,y),1.5+mote%3*.45,
            Color(.47,.99,.88,.12*pulse))
    # Broken reef arches and strands at the seabed emphasize depth and the
    # final transition of the original 4,080px illustration.
    for ruin in range(8):
        var x:float=70.0+ruin*158.0
        var column_height:float=90.0+ruin%3*39.0
        var peak:Vector2=Vector2(x,BOTTOM-column_height)
        draw_line(Vector2(x-21,BOTTOM),peak,Color(.07,.31,.35,.33),18,true)
        draw_arc(peak,25.0,PI,TAU,24,Color(.29,.64,.64,.23),5,true)
        for coral in range(3):
            var tip:Vector2=peak+Vector2((coral-1)*22,-19.0-coral%2*18)
            draw_line(peak,tip,Color(.15,.53,.51,.31),4,true)
            draw_circle(tip,3.3,Color(.49,.94,.78,.25))

func _draw() -> void:
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,TOP))
    _draw_deep_seabed_extension()
    # Moving aurora layers sit behind the ruins and passing sea giants.
    _draw_aurora()
    for i in range(64):
        var x := fposmod(float(i)*143.0+17.0,WIDTH)
        var y := TOP + fposmod(float(i)*263.0,3600.0)
        draw_circle(Vector2(x,y),1.5+float(i%3),Color(0.56,0.91,1.0,0.26))
    # Drowned ruins and broken spires stretch through the vertical world.
    for i in range(15):
        var y := 330.0-float(i)*247.0
        var side_x := -22.0 if i%2 == 0 else WIDTH-176.0
        draw_rect(Rect2(side_x,y-120,215,210),Color("1b4656"))
        draw_rect(Rect2(side_x+16,y-138,183,30),Color("477482"))
        for j in range(3):
            draw_rect(Rect2(side_x+30.0+j*53.0,y-90,28,56),Color("082738"))
            draw_arc(Vector2(side_x+44+j*53,y-90),14,PI,TAU,16,Color("082738"),6,true)
    # The upside-down sea ceiling has a rippling shoreline.
    draw_rect(Rect2(0,TOP,WIDTH,265),Color(0.05,0.32,0.49,0.7))
    for x in range(0,1280,32):
        var wave := sin(float(x)*0.017+elapsed*1.6)*17.0+sin(float(x)*0.039-elapsed)*7.0
        draw_line(Vector2(x,TOP+260+wave),Vector2(x+33,TOP+260+sin(float(x+33)*0.017+elapsed*1.6)*17.0),Color("9becfa"),4,true)
    # Swaying fronds, luminous spores and old reef arches sit below the
    # interactive water pockets and their intentionally bright boundaries.
    _draw_abyssal_garden()
    # Monsters are drawn far behind all water, stone and the playable actor.
    if monster_active:
        _draw_sea_monster()
    # Vertical waterfalls that flow upward and connect through water pockets.
    for i in range(10):
        var x := 115.0 + float(i%3)*490.0
        var y := 350.0 - float(i)*370.0
        var sway := sin(elapsed*1.4+float(i))*10.0
        draw_rect(Rect2(x+sway,y-355,28,388),Color(0.20,0.75,0.94,0.12))
        for k in range(8):
            var rise := fposmod(elapsed*103.0+float(k)*54.0,388.0)
            draw_line(Vector2(x+sway+7,y-rise),Vector2(x+sway+19,y-rise-24),Color(0.60,0.95,1.0,0.42),2,true)
    for i in range(POCKETS.size()):
        var r: Rect2 = POCKETS[i]
        var pulse := sin(elapsed*1.7+float(i))*5.0
        draw_rect(r.grow(pulse),Color(0.18,0.60,0.83,0.17))
        draw_rect(r.grow(1.0),Color(0.30,0.75,0.95,0.13))
        draw_arc(r.get_center(),minf(r.size.x,r.size.y)*0.43,0,TAU,60,Color(0.48,0.93,1.0,0.18),3,true)
        # The floating water catches flickers of the emerald aurora.
        for stripe in range(7):
            var xx := r.position.x+(float(stripe)+0.5)*r.size.x/7.0
            var flicker := 0.6+0.4*sin(elapsed*1.5+float(stripe)*1.7+float(i))
            draw_line(Vector2(xx,r.position.y+7),Vector2(xx+27.0,r.position.y+27),
                Color(0.38,1.0,0.56,0.11*flicker*(1.0+aurora_surge)),4.0,true)
        for j in range(17):
            var bx := r.position.x+fposmod(float(j)*83.0+elapsed*8.0,r.size.x)
            var by := r.end.y-fposmod(float(j)*49.0+elapsed*(23.0+float(j%4)*8.0),r.size.y)
            draw_circle(Vector2(bx,by),2.0+float(j%4),Color(0.76,0.98,1.0,0.36))
    draw_string(ThemeDB.fallback_font,Vector2(320,240),"WORLD III  /  THE OCEAN ABOVE",HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color("b6edfc"))
    draw_string(ThemeDB.fallback_font,Vector2(405,274),"THE WATER FLOATS. THE RUINS SINK.",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("b5d8e5"))

func _draw_sea_monster() -> void:
    var xf := Transform2D(0.0,Vector2(monster_x,monster_height))
    xf = xf.scaled(Vector2(monster_scale,monster_scale))
    draw_set_transform_matrix(xf)
    var flip := monster_direction
    var dark := Color(0.015,0.07,0.12,0.70)
    var edge := Color(0.13,0.48,0.62,0.62)
    match monster_kind:
        0: # Hollowjaw, an enormous eel with an open mouth.
            for i in range(11):
                var xx := float(i)*62.0
                draw_circle(Vector2(flip*xx,sin(elapsed*1.5+float(i)*0.6)*47.0),53.0-float(i)*2.0,dark)
            draw_circle(Vector2.ZERO,88,dark)
            draw_colored_polygon(PackedVector2Array([
                Vector2(flip*-80,-20),Vector2(flip*-143,-75),
                Vector2(flip*-135,89),Vector2(flip*-67,33)]),Color("020b17"))
            for i in range(6):
                var x := flip*(-129.0+float(i)*10.0)
                draw_line(Vector2(x,-31),Vector2(x+flip*4.0,-9),Color("d4ffff"),3,true)
                draw_line(Vector2(x,42),Vector2(x+flip*4.0,20),Color("d4ffff"),3,true)
            draw_circle(Vector2(-flip*45,-38),12,Color("71edff"))
        1: # Bellmother, translucent jellyfish with impossibly long tendrils.
            draw_arc(Vector2.ZERO,150,PI,TAU,58,edge,28,true)
            draw_colored_polygon(PackedVector2Array([
                Vector2(-150,0),Vector2(-105,-118),Vector2(0,-155),
                Vector2(105,-118),Vector2(150,0)]),Color(0.30,0.71,0.84,0.33))
            for i in range(13):
                var xx := float(i-6)*23.0
                var sway := sin(elapsed*1.5+float(i))*27.0
                draw_line(Vector2(xx,4),Vector2(xx+sway,290.0+float(i%3)*48.0),Color(0.46,0.92,1.0,0.33),2.6,true)
            draw_circle(Vector2(0,-80),20,Color(0.59,0.97,1.0,0.58))
        2: # Ribcage Titan: spectral skeletal leviathan.
            draw_line(Vector2(flip*-230,0),Vector2(flip*280,5),edge,17,true)
            for i in range(10):
                var xx := flip*(-186.0+float(i)*47.0)
                var yy := sin(float(i)*0.5)*18.0
                draw_arc(Vector2(xx,yy),75.0-float(i%3)*9.0,-PI*0.50,PI*0.63,32,Color(0.45,0.72,0.82,0.43),8,true)
                draw_circle(Vector2(xx,yy),8,Color(0.62,0.91,0.99,0.52))
            draw_circle(Vector2(flip*-235,-8),66,dark)
            draw_circle(Vector2(flip*-259,-18),11,Color("abf7e8"))
            draw_line(Vector2(flip*270,0),Vector2(flip*352,-90),edge,12,true)
            draw_line(Vector2(flip*270,0),Vector2(flip*352,90),edge,12,true)
        3: # Many-eyed manta, wide wing with an eye constellation.
            draw_colored_polygon(PackedVector2Array([
                Vector2(flip*-60,-28),Vector2(-340,-134),Vector2(-470,45),
                Vector2(-100,85),Vector2(0,140),Vector2(100,85),
                Vector2(470,45),Vector2(340,-134),Vector2(flip*60,-28)
            ]),dark)
            draw_line(Vector2(-375,-100),Vector2(0,105),edge,6,true)
            draw_line(Vector2(375,-100),Vector2(0,105),edge,6,true)
            for i in range(18):
                var xx := float(i%9-4)*85.0
                var yy := float(i/9)*48.0-16.0
                draw_circle(Vector2(xx,yy),12,Color("4c8999"))
                draw_circle(Vector2(xx,yy),4,Color("d8f9ff"))
        4: # Lantern Angler: lure first, massive abyssal mouth behind.
            draw_circle(Vector2(flip*130,-108),23.0+sin(elapsed*4.0)*5.0,Color(0.72,1.0,0.86,0.58))
            draw_line(Vector2(flip*130,-108),Vector2(flip*65,-150),Color("72bac6"),5,true)
            draw_line(Vector2(flip*65,-150),Vector2(flip*-40,-55),edge,8,true)
            draw_circle(Vector2(flip*-100,20),151,dark)
            draw_colored_polygon(PackedVector2Array([
                Vector2(flip*-222,0),Vector2(flip*-95,-37),
                Vector2(flip*-70,66),Vector2(flip*-212,112)
            ]),Color("010c14"))
            for i in range(9):
                var xx := flip*(-206.0+float(i)*14.0)
                draw_line(Vector2(xx,9),Vector2(xx+flip*7,38),Color("9cdbdf"),4,true)
            draw_circle(Vector2(flip*-64,-48),13,Color("8ff7e9"))
    draw_set_transform_matrix(Transform2D.IDENTITY)
