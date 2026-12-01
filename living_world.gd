extends Node2D
## Living World visual prototype. Original procedural drawing; no external assets.
const WORLD_WIDTH := 4380.0
const PAINTED_BRIDGE_WIDTH:=320.0
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/living_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
const PLATFORMS := [
    Rect2(0, 530, 575, 140), Rect2(655, 530, 690, 140),
    Rect2(1435, 530, 1445, 140),
    Rect2(330, 425, 145, 18), Rect2(550, 365, 170, 18),
    Rect2(800, 415, 190, 18), Rect2(1080, 320, 185, 18),
    Rect2(1285, 425, 195, 18), Rect2(1550, 340, 190, 18),
    Rect2(1810, 260, 200, 18), Rect2(2070, 365, 180, 18),
    Rect2(2375, 440, 230, 18)
]
var _t := 0.0
var active_checkpoint: int = 0
var activation_flash: float = 0.0
# Background-only atmosphere. No collision, damage, lighting or save changes.
var _boss_presence: float = 0.0
var _morph_response: float = 0.0
var _beat_clock: float = 0.0
var _heartbeat: float = 0.0
var _encounter_surge: float = 0.0
var _boss_intro_intensity: float = 0.0
var _encounter_shockwave: float = 0.0

func begin_heart_regent_entrance() -> void:
    # Visual-only response to the Regent tearing free of the host.
    _encounter_surge=1.0
    _encounter_shockwave=1.0

func set_boss_intro_intensity(value: float) -> void:
    _boss_intro_intensity=clampf(value,0.0,1.0)

func set_boss_presence(value: float) -> void:
    _boss_presence = clampf(value,0.0,1.0)

func react_to_morph() -> void:
    _morph_response = 1.0

func set_active_checkpoint(index: int) -> void:
    if index > active_checkpoint:
        activation_flash = 2.0
    active_checkpoint = index
var _font: Font

func _ready() -> void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(0,WORLD_WIDTH,-200.0,490.0)
    add_child(layer)
    _font = ThemeDB.fallback_font

func _process(delta: float) -> void:
    _t += delta
    _beat_clock += delta * (1.5 + _boss_presence*.95 + _boss_intro_intensity*1.5)
    _encounter_surge=maxf(0.0,_encounter_surge-delta*.34)
    _encounter_shockwave=maxf(0.0,_encounter_shockwave-delta*.44)
    # Double heartbeat: quick contraction, second lighter beat, then rest.
    var phase: float=fposmod(_beat_clock,TAU)
    var first: float=exp(-pow((phase-1.05)/.22,2))
    var second: float=exp(-pow((phase-1.72)/.28,2))*.62
    _heartbeat=clampf(first+second,0,1)
    _morph_response=maxf(0.0,_morph_response-delta*1.8)
    activation_flash = maxf(0.0, activation_flash - delta)
    queue_redraw()

# Original background painting ends at x=2880; continue its palette and
# anatomy across the final world and boss approach without stretching pixels
# or changing playable geometry.
func _draw_extended_backdrop() -> void:
    var seam_x:float=float(ILLUSTRATED_BACKDROP.get_width())
    var extension_width:float=WORLD_WIDTH-seam_x
    if extension_width<=0.0:
        return
    var top:float=-200.0
    var bottom:float=790.0
    # Vertical colors are sampled from the painting's rightmost palette:
    # deep midnight above, wine-purple tissue near the lower world.
    var stops:Array[Color]=[
        Color8(17,13,28),Color8(25,16,34),
        Color8(30,17,38),Color8(68,40,57),Color8(67,40,57)
    ]
    var fractions:Array[float]=[0.0,.25,.45,.71,1.0]
    for strip in range(50):
        var fraction:float=float(strip)/50.0
        var next_fraction:float=float(strip+1)/50.0
        var stop:int=0
        while stop<3 and fraction>fractions[stop+1]:
            stop+=1
        var within:float=clampf(
            (fraction-fractions[stop])/(fractions[stop+1]-fractions[stop]),0.0,1.0)
        var tissue:Color=stops[stop].lerp(stops[stop+1],within)
        var fade:float=.07*clampf((seam_x+extension_width*.5-2900.0)/1600.0,0,1)
        tissue=tissue.darkened(fade)
        draw_rect(Rect2(seam_x,top+(bottom-top)*fraction,extension_width,
            (bottom-top)*(next_fraction-fraction)+1.0),tissue)
    var inhale:float=sin(_t*.52)
    # Three towering, interwoven internal ribs give the extended corridors
    # landmarks. Individual sine phases suggest a single breathing organism.
    for rib in range(5):
        var base_x:float=3020.0+float(rib)*316.0
        var sway:float=sin(_t*.48+rib*.83)*12.0
        var crest:Vector2=Vector2(base_x+sway,-158.0)
        var root:Vector2=Vector2(base_x+25.0,625.0)
        draw_line(root,crest,Color(.22,.10,.19,.83),67.0,true)
        draw_line(root+Vector2(-13,0),crest+Vector2(-11,0),
            Color(.41,.20,.32,.49),24.0,true)
        for branch in range(5):
            var height:float=32.0+float(branch)*111.0
            var joint:Vector2=Vector2(base_x+12.0+sway*(.2+branch*.15),height)
            var side:float=-1.0 if branch%2==0 else 1.0
            var horn:Vector2=joint+Vector2(side*(95.0+branch*13.0),
                -54.0+7.0*sin(_t*.64+branch+rib))
            draw_line(joint,horn,Color(.29,.12,.23,.48),21.0,true)
            draw_line(joint+Vector2(0,-4),horn,
                Color(.59,.29,.42,.20),4.0,true)
    # Distant arterial knots animate independently and brighten during
    # morphing, boss presence, and the world's heartbeat.
    for heart in range(4):
        var center:Vector2=Vector2(3085.0+heart*380.0,255.0+
            sin(heart*2.3)*65.0)
        var pulse:float=.5+.5*sin(_beat_clock-heart*.55)
        var radius:float=58.0+inhale*7.0+heart*4.0
        draw_circle(center,radius*1.6,Color(.42,.12,.30,.11+.07*pulse))
        draw_circle(center,radius,Color(.29,.11,.24,.55))
        draw_arc(center,radius*.72,PI*.18,PI*1.82,46,
            Color(.81,.34,.50,.29+.22*pulse),4.0,true)
        for vein in range(5):
            var angle:float=TAU*float(vein)/5.0+heart*.5
            var tip:Vector2=center+Vector2.from_angle(angle)*(95.0+heart*15.0)
            draw_line(center+Vector2.from_angle(angle)*35.0,tip,
                Color(.58,.20,.36,.16+.10*pulse),5.0,true)
    # Reflect the painted edge into the procedural approach with a feathered
    # fade. This deliberately uses the last 320px of our *original* backdrop:
    # the first reflected texel matches the seam, then the ghostly tissue
    # dissolves into the procedural biome without stretching any image pixels.
    var bridge_width:float=minf(PAINTED_BRIDGE_WIDTH,extension_width)
    var stripe_width:float=8.0
    var strips:int=int(ceil(bridge_width/stripe_width))
    for stripe in range(strips):
        var offset:float=float(stripe)*stripe_width
        var width:float=minf(stripe_width,bridge_width-offset)
        var fade:float=pow(1.0-offset/bridge_width,1.65)
        var region:Rect2=Rect2(seam_x-offset-width,0,width,990)
        var destination:Rect2=Rect2(seam_x+offset,-200,width,990)
        draw_texture_rect_region(ILLUSTRATED_BACKDROP,destination,region,
            Color(1,1,1,fade))
    # An atmospheric violet veil softens the procedural transition at
    # the final rooms; it has no foreground collision or interaction.
    for panel in range(6):
        var x:float=seam_x+panel*extension_width/6.0
        var glow:float=.055+.025*sin(_t*.31+panel)
        draw_rect(Rect2(x,-200,extension_width/6.0+1.0,990),
            Color(.25,.09,.24,glow))

# Deterministic geometry shared with the no-collision visual regression.
# The last segment ends exactly at WORLD_WIDTH rather than the old 3000px cut.
func _living_depth_ridge(layer:int) -> PackedVector2Array:
    var ridge:=PackedVector2Array([Vector2(0,660)])
    var step:float=96.0
    var samples:int=int(ceil(WORLD_WIDTH/step))
    for i in range(samples+1):
        var xx:float=minf(float(i)*step,WORLD_WIDTH)
        var yy:float=280.0+layer*75.0+sin(xx/step*1.43+layer*2.1+
            _t*(.13+layer*.07))*(38.0+layer*12.0)
        ridge.append(Vector2(xx,yy))
    ridge.append(Vector2(WORLD_WIDTH,790))
    ridge.append(Vector2(0,790))
    return ridge

# Backdrop-only, painterly tissue drapery in the late World I corridors.
# Kept above the gameplay rendering layer so the platforms and creatures
# preserve their readable silhouettes and unchanged collision boundaries.
func _draw_boss_approach_tissue() -> void:
    for strand in range(12):
        var x:float=2890.0+float(strand)*132.0
        var sway:float=sin(_t*.57+strand*.71)*13.0
        var length:float=168.0+float(strand%4)*39.0
        var root:Vector2=Vector2(x,-184)
        var tip:Vector2=root+Vector2(sway*1.8,length)
        draw_line(root,tip,Color(.15,.07,.17,.30),18.0,true)
        draw_line(root+Vector2(3,0),tip+Vector2(2,0),
            Color(.63,.28,.45,.13),4.0,true)
        for nodule in range(3):
            var factor:float=.28+float(nodule)*.28
            var point:Vector2=root.lerp(tip,factor)
            var pulse:float=.65+.35*sin(_beat_clock-strand*.4-nodule*.6)
            draw_circle(point,9.0+float(nodule%2)*3.0,
                Color(.42,.16,.31,.19*pulse))
            draw_circle(point,3.5,Color(.91,.38,.55,.14*pulse))
    # Soft drifting flecks provide depth without introducing an opaque fog
    # layer that might obscure the player's attack and hazard warnings.
    for fleck in range(42):
        var x:float=2890.0+fposmod(float(fleck)*131.0+_t*(3.0+fleck%5),
            WORLD_WIDTH-2890.0)
        var y:float=40.0+fposmod(float(fleck)*83.0+
            sin(_t*.46+fleck)*21.0,370.0)
        var shimmer:float=.07+.04*sin(_t*.88+fleck*1.5)
        draw_circle(Vector2(x,y),1.4+fleck%3*.48,
            Color(.98,.46,.60,shimmer))

func _draw() -> void:
    # Painted opening plus animated procedural continuation throughout the
    # expanded Living World. All foreground gameplay remains unchanged.
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-200))
    _draw_extended_backdrop()
    # Distant breathing membranes: translucent curved folds that move behind
    # landmarks and gameplay. They are intentionally faint and non-colliding.
    var breath: float=sin(_t*.58)
    for sheet in range(5):
        var x0:float=105.0+float(sheet)*580.0
        var offset:float=breath*(15+float(sheet%3)*7)
        var membrane:=PackedVector2Array([
            Vector2(x0-200,-195),
            Vector2(x0+115+offset,-176),
            Vector2(x0+180+offset,18),
            Vector2(x0+60-offset,165),
            Vector2(x0-120-offset,240),
            Vector2(x0-255,95)
        ])
        draw_colored_polygon(membrane,Color(.56,.22,.43,.085))
        draw_line(Vector2(x0+112+offset,-168),Vector2(x0+57-offset,155),
            Color(.8,.34,.49,.13),3,true)
    # Looming slow organs: broad silhouettes slide behind the membranes.
    for organism in range(3):
        var x:float=480.0+float(organism)*1120.0+sin(_t*.13+organism)*125.0
        var y:float=185.0+sin(_t*.45+organism)*19.0
        var diameter:float=105+float(organism%2)*50
        draw_circle(Vector2(x,y),diameter*1.28,Color(.025,.018,.05,.28))
        draw_circle(Vector2(x+12,y-15),diameter,Color(.34,.16,.29,.17))
        for rib in range(4):
            draw_arc(Vector2(x,y),diameter*.6+rib*14.0,
                PI*.16,PI*.9,34,Color(.62,.32,.44,.13),3,true)
    # Heartbeat lighting propagates in staggered rings down deep vessel paths.
    var power:float=clampf(
        _heartbeat*(.46+_boss_presence*.24+_boss_intro_intensity*.30)
        +_morph_response*.38+_boss_presence*.12
        +_encounter_surge*.19,0,1)
    if power>.02:
        for vessel in range(8):
            var center:=Vector2(140.0+vessel*370.0,115.0+sin(float(vessel)*1.7)*52)
            var delay:float=fposmod(_beat_clock-float(vessel)*.17,TAU)
            var pulse:float=exp(-pow((delay-1.05)/.32,2))*.75
            var alpha:float=power*(.19+.24*pulse)
            draw_circle(center,50+30*pulse,Color(.88,.23,.41,.09*power))
            draw_arc(center,30+18*pulse,PI*.17,PI*1.87,28,
                Color(1,.38,.53,alpha),3,true)
            if vessel<7:
                var next:=center+Vector2(320,sin(float(vessel+1)*1.7)*48)
                draw_line(center,next,Color(.77,.27,.45,.075+.10*alpha),9,true)
    # The host organism flashes through its *background only* while the
    # Regent rises. No screen-covering flash or foreground hitbox changes.
    if _encounter_surge>.01:
        var focus:=Vector2(2725,160)
        var strength:float=_encounter_surge*(.55+.45*_heartbeat)
        draw_circle(focus,245.0+25.0*sin(_t*6.0),
            Color(.85,.17,.36,.095*strength))
        draw_circle(focus,136.0,Color(1,.39,.55,.065*strength))
        for i in range(7):
            var angle:float=PI*.17+float(i)*PI*.10
            var r:float=60+float(i%3)*36
            var origin:=focus+Vector2.from_angle(angle)*r
            var tip:=focus+Vector2.from_angle(angle)*(r+120)
            draw_line(origin,tip,Color(.97,.33,.48,.21*strength),7,true)
    if _encounter_shockwave>.01:
        var progress:float=1.0-_encounter_shockwave
        for ring in range(3):
            draw_arc(Vector2(2725,170),75.0+progress*250+ring*48.0,
                PI*.14,PI*1.86,58,
                Color(1,.54,.67,.29*_encounter_shockwave),4,true)
    for i in range(125):
        var px := float((i * 1739 + 117) % int(WORLD_WIDTH))
        var py := float((i * 619 + 83) % 610) - 100.0
        var pulse := 0.45 + sin(_t * 1.2 + float(i) * 2.7) * 0.25
        draw_circle(Vector2(px, py), 1.2 + float(i % 3), Color(0.95, 0.39, 0.56, pulse))
    # Breath-like silhouettes now run all the way to the world boundary.
    # Previously these layers stopped at x=3000 and left the last third
    # visually bare, despite the painted/procedural boss approach behind it.
    for layer in range(3):
        var ridge:PackedVector2Array=_living_depth_ridge(layer)
        draw_colored_polygon(ridge,[Color("25152d"),Color("381b36"),Color("4b293c")][layer])
    _draw_boss_approach_tissue()
    # Sparse drifting bio-luminescent sacs and migrating blood cells.
    for i in range(32):
        var x:float=fposmod(130.0+float(i)*117.0+_t*(8.0+float(i%5)*3),WORLD_WIDTH)
        var y:float=fposmod(60.0+float(i)*71.0+sin(_t*.43+i)*27.0,470.0)-55
        var bright:float=.15+.12*sin(_t*.8+i)
        draw_circle(Vector2(x,y),4.0+float(i%3)*2,Color(.91,.37,.64,bright))
        draw_line(Vector2(x-12,y+3),Vector2(x-3,y),
            Color(.74,.29,.47,bright*.7),2,true)
    # Vertebrae rise from the distance; each is subtly alive.
    for x in range(95, 2920, 285):
        var base := Vector2(float(x), 525)
        var sway := sin(_t * 0.95 + float(x) * 0.02) * 12.0
        draw_line(base, Vector2(float(x) + sway, 228), Color("65384d"), 23, true)
        for j in range(4):
            var y := float(255 + j * 55)
            var root := float(x) + sway * (525.0 - y) / 297.0
            draw_arc(Vector2(root, y), 45.0, 0.20, PI - 0.20, 19, Color("93516b"), 9.0, true)
    # Sturdy collidable platforms are painted as glowing living tissue.
    for rect in PLATFORMS:
        draw_rect(rect, Color("3e2137"))
        draw_rect(Rect2(rect.position, Vector2(rect.size.x, minf(rect.size.y, 12.0))), Color("8b4b60"))
        draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), Color("da8293"), 3)
        for xx in range(int(rect.position.x) + 25, int(rect.end.x), 75):
            var xx_f := float(xx)
            var y0: float = rect.position.y + 12.0
            var y1: float = minf(rect.end.y, y0 + 55.0)
            draw_line(Vector2(xx_f, y0), Vector2(xx_f + 17, y1), Color("a74e65"), 3, true)
            draw_circle(Vector2(xx_f + 17, y1), 3.0, Color("dd7888"))
    # Checkpoints are shown as distinct amber arches, separate from scenery.
    for i in range(1, 5):
        var x:float = [0.0,1000.0,2110.0,3520.0,4090.0][i]
        var ground_y := 365.0 if i == 2 else 530.0
        var top := Vector2(x, ground_y - 70.0)
        var activated := i <= active_checkpoint
        var color := Color("7bffab") if activated else Color("ffbb68")
        var glow := 0.55 + sin(_t * 3.0 + x) * 0.3
        # A distinct fleshy cathedral framing each saved waypoint. The
        # asymmetrical membrane stays behind the inner activation glyph.
        var width:float=29.0+float(i)*4.0
        var wave:float=sin(_t*.87+i*.93)*4.0
        var anatomy:Color=Color("3c2039") if activated else Color("4b293d")
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-width-9,ground_y),
            Vector2(x-width-16+wave,ground_y-39),
            Vector2(x-width*.7+wave,ground_y-88-float(i)*3),
            Vector2(x,ground_y-108-float(i)*2),
            Vector2(x+width*.7-wave,ground_y-88-float(i)*3),
            Vector2(x+width+16-wave,ground_y-39),
            Vector2(x+width+9,ground_y)
        ]),Color(anatomy,.84))
        for seam in range(5):
            var yy:float=ground_y-14.0-float(seam)*16.0
            var flare:float=width*(.9-float(seam)*.11)
            draw_arc(Vector2(x,yy),flare,.17,PI-.17,24,
                Color("b76b80",.23 if activated else .17),2.6,true)
        # Biome identity: living ribs and pulsing veins.
        var growth := float(i)
        for side in [-1.0, 1.0]:
            var foot := Vector2(x + side * (20.0 + 5.0 * growth), ground_y)
            var shoulder := Vector2(x + side * (20.0 + 7.0 * growth), ground_y - 44.0)
            draw_line(foot, shoulder, Color("56304d"), 13.0, true)
            draw_line(shoulder, top + Vector2(side * 4.0, 0), Color("a35a70"), 9.0, true)
            draw_line(foot, top + Vector2(side * 3.0, 0), color.darkened(0.36), 2.0, true)
            # Checkpoint two grows extra feelers; animations strengthen as world progresses.
            for j in range(i + 1):
                var offset := float(j) * 17.0
                var sway := sin(_t * (1.7 + i * 0.2) + float(j) + side) * (5.0 + growth * 2.0)
                var start := Vector2(x + side * (22.0 + offset), ground_y - 22.0 - offset)
                var tip := start + Vector2(side * (12.0 + growth * 6.0) + sway, -28.0 - 6.0 * growth)
                draw_line(start, tip, Color("bf7184"), 3.0 + 0.5 * growth, true)
                draw_circle(tip, 3.2 + 0.5 * growth, color)
        # Bioluminescent roots brighten when activated.
        for j in range(i + 3):
            var a := TAU * float(j) / float(i + 3) + _t * (0.25 + 0.1 * growth)
            var orb := top + Vector2.from_angle(a) * (30.0 + sin(_t * 2.0 + j) * 4.0)
            draw_circle(orb, 3.0 + growth * 0.6, Color(color, 0.9 if activated else 0.45))
        draw_line(Vector2(x-20.0, ground_y), top, color, 3.5, true)
        draw_line(Vector2(x+20.0, ground_y), top, color, 3.5, true)
        draw_circle(top, 23.0, Color(color, 0.2))
        draw_circle(top, 14.0, Color(color, glow))
        # The save core is a small beating seed, not a flat colored disk.
        for petal in range(6):
            var theta:float=TAU*float(petal)/6.0+_t*.19
            var direction:Vector2=Vector2.from_angle(theta)
            var wing:Vector2=direction.rotated(PI*.5)
            var tip:Vector2=top+direction*(18.0+2.0*sin(_t*1.8+petal+i))
            draw_colored_polygon(PackedVector2Array([
                top+direction*6-wing*4,tip,top+direction*6+wing*4
            ]),Color(color,.35))
        draw_circle(top,5.0,Color("f8e2cc" if activated else "df8d8e",.86))
        if activated:
            draw_line(top + Vector2(-8, 0), top + Vector2(-1, 8), Color("103825"), 4.0, true)
            draw_line(top + Vector2(-1, 8), top + Vector2(10, -8), Color("103825"), 4.0, true)
            if activation_flash > 0.0 and i == active_checkpoint:
                draw_arc(top, 25.0 + (2.0-activation_flash) * 60.0, 0.0, TAU, 48, Color(color, activation_flash / 2.0), 5.0, true)
        draw_string(_font, Vector2(x-54, ground_y-105), "ACTIVATED" if activated else "CHECKPOINT", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)
    # Luminescent hearts function as visual landmarks.
    for x in [190.0, 990.0, 2510.0]:
        var p := Vector2(x, 453)
        var throb := 8.0 + sin(_t * 4.0 + x) * 2.5
        draw_line(p + Vector2(0, 26), p + Vector2(0, 66), Color("713547"), 7, true)
        draw_circle(p, throb * 2.0, Color(0.98, 0.26, 0.39, 0.12))
        draw_circle(p, throb, Color("f66c82"))
    draw_string(_font, Vector2(100, 347), "THE LIVING WORLD", HORIZONTAL_ALIGNMENT_LEFT, -1, 31, Color("f0b0bb"))
    draw_string(_font, Vector2(100, 378), "THE FLESHBOUND RUINS", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("c88eaa"))
