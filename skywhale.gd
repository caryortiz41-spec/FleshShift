extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
## The Skywhale: a boss that breaches from behind the inverted ocean into
## the player's foreground. All drawing is original placeholder art.
signal emerged
signal defeated(xp: int)

const MAX_HEALTH := 600.0
const BREACH_DURATION := 3.1
const CENTER := Vector2(715,-4225)
var health: float = MAX_HEALTH
var phase: int = 1
var state: String = "hidden"
var combat_enabled: bool = false
var elapsed: float = 0.0
var _pulse: float = 0.0
var _attack_clock: float = 0.0
var _windup: float = 0.0
var _attack_type: int = 0
var _attack_count: int = 0
var _hurt_flash: float = 0.0
var _attack_flash: float = 0.0
var _target: Node2D
var _breach_scale: float = 0.1
var _breach_alpha: float = 0.0
var _splash: float = 0.0
var _fin_clock:float=0.0
var _gill_clock:float=0.0
var _water_drift:float=0.0

func _ready() -> void:
    position = CENTER
    z_index = 9
    add_to_group("enemy")
    add_to_group("ocean_boss")
    _target = get_tree().get_first_node_in_group("player") as Node2D

func start_breach() -> void:
    if state != "hidden":
        return
    state = "breaching"
    elapsed = 0.0
    _breach_scale = 0.1
    _breach_alpha = 0.3
    _splash = 0.0
    queue_redraw()

func _process(delta: float) -> void:
    if state == "hidden" or state == "dead":
        return
    elapsed += delta
    _pulse += delta
    _fin_clock += delta*(4.4 if phase==2 else 2.6)
    _gill_clock += delta*(6.0 if _windup>0 else 2.7)
    _water_drift += delta*.9
    _hurt_flash = maxf(0.0,_hurt_flash-delta)
    _attack_flash = maxf(0.0,_attack_flash-delta)
    if state == "breaching":
        var t := clampf(elapsed/BREACH_DURATION,0.0,1.0)
        # Phase I: tiny underwater shadow; Phase II: accelerates out of
        # the ocean toward the foreground with a violently expanding splash.
        var ease := t*t*(3.0-2.0*t)
        _breach_scale = lerpf(0.11,1.0,ease)
        _breach_alpha = lerpf(0.27,1.0,ease)
        _splash = maxf(0.0,sin(PI*clampf((t-0.23)/0.70,0.0,1.0)))
        if t >= 1.0:
            state = "fight"
            elapsed = 0.0
            emerged.emit()
    elif state == "fight":
        if not combat_enabled:
            queue_redraw()
            return
        if health < MAX_HEALTH*0.5 and phase == 1:
            phase = 2
            _attack_clock = 0.0
            _attack_flash = 0.6
        if _windup > 0.0:
            _windup -= delta
            if _windup <= 0.0:
                _strike()
        else:
            _attack_clock += delta
            if _attack_clock > (2.6 if phase==1 else 1.75):
                _attack_clock = 0.0
                _attack_type = _attack_count%2
                _attack_count += 1
                _windup = 1.1 if phase==1 else 0.72
    queue_redraw()

func can_receive_attack_at(attacker_pos: Vector2, reach: float, facing: float, omnidirectional: bool) -> bool:
    if state != "fight":
        return false
    # Wide body + extended flippers and tail in *world coordinates*.
    # A nearest-point collision test lets any visible part be attacked,
    # while still requiring the attack to reach the silhouette.
    var body_box := Rect2(Vector2(-260,-170),Vector2(550,288))
    var fin_box := Rect2(Vector2(-93,-259),Vector2(210,155))
    var tail_box := Rect2(Vector2(190,-145),Vector2(195,275))
    for shape in [body_box,fin_box,tail_box]:
        var box: Rect2 = shape
        var point := attacker_pos-global_position
        var nearest := Vector2(clampf(point.x,box.position.x,box.end.x),
            clampf(point.y,box.position.y,box.end.y))
        var toward := nearest-point
        if toward.length() <= reach and (omnidirectional or toward.x*facing >= -12.0):
            return true
    return false

func take_damage(amount: float) -> void:
    if state != "fight":
        return
    health = maxf(0.0,health-amount)
    _hurt_flash = 0.14
    IMPACT_FX.spawn(self,amount,4.6,Color("a3fff6"))
    if health <= 0.0:
        state = "dead"
        remove_from_group("enemy")
        remove_from_group("ocean_boss")
        DEATH_FX.spawn(self,Color("a3fff6"),2.2)
        defeated.emit(230)
        queue_free()

# The hit rules and warnings use identical distances and boundaries.
func warned_attack_contains(point:Vector2)->bool:
    var distance:Vector2=point-CENTER
    if _attack_type==0:
        return absf(distance.y)<88.0 and absf(distance.x)<490.0
    return distance.length()<(230.0 if phase==1 else 295.0)
func _strike() -> void:
    _attack_flash = 0.32
    if not is_instance_valid(_target) or not warned_attack_contains(_target.global_position):
        return
    if _attack_type==0:
        _target.call("take_damage",24.0 if phase==1 else 31.0)
    else:
        _target.call("take_damage",20.0 if phase==1 else 27.0)

func _draw() -> void:
    if state == "hidden" or state == "dead":
        return
    # Sea erupts in front of the player as the leviathan breaches.
    if state == "breaching":
        _draw_breach_fx()
    draw_set_transform_matrix(Transform2D(0.0, Vector2.ZERO).scaled(Vector2(_breach_scale,_breach_scale)))
    var hide_blue := Color(0.025,0.18,0.29,_breach_alpha) if _hurt_flash<=0.0 else Color(0.52,0.93,0.99,_breach_alpha)
    var rim := Color(0.17,0.68,0.82,_breach_alpha)
    var pale := Color(0.35,0.87,0.95,_breach_alpha)
    var bob := sin(_pulse*1.8)*7.0
    var fin:float=sin(_fin_clock)*24.0
    var gill:float=sin(_gill_clock)*7.0
    var current:float=sin(_water_drift)*9.0
    # Massive flippers roll through the water, gills contract and
    # bubbles trail toward the surface during each powerful breath.
    for bubble in range(16):
        var t:float=fposmod(_pulse*.3+bubble*.11,1.0)
        var pos:Vector2=Vector2(-210+bubble*28+sin(_water_drift+bubble)*9,
            60-t*270)
        draw_circle(pos,3.5+(1-t)*3,
            Color(.59,.94,1,(1-t)*.26*_breach_alpha))
    # Enormous whale torso, fins, eldritch crown and glowing ribbed belly.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-240,-50+bob),Vector2(-155,-132+bob),Vector2(75,-147+bob),
        Vector2(230,-82+bob),Vector2(274,-15+bob),Vector2(201,64+bob),
        Vector2(-128,92+bob),Vector2(-241,40+bob)
    ]),hide_blue)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-118,40+bob),Vector2(60,69+bob),Vector2(216,10+bob),
        Vector2(171,78+bob),Vector2(-120,100+bob)
    ]),Color(0.25,0.52,0.62,_breach_alpha))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-100,-98+bob),Vector2(-74,-201+bob-fin),
        Vector2(-15,-120+bob)
    ]),rim)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-23,-87+bob),Vector2(57,-245+bob-fin),
        Vector2(91,-110+bob)
    ]),hide_blue)
    draw_colored_polygon(PackedVector2Array([
        Vector2(195,-38+bob),Vector2(335,-119+bob+fin),
        Vector2(302,14+bob),Vector2(368,111+bob-fin),
        Vector2(240,55+bob)
    ]),hide_blue)
    for i in range(9):
        var xx := float(i)*36.0-137.0
        draw_arc(Vector2(xx,45+bob),31,0.1,PI-0.1,18,Color(0.54,0.90,0.94,0.33*_breach_alpha),4,true)
    # Distinct face: luminous cold eye, split jaws and deep-sea teeth.
    draw_circle(Vector2(-167,-23+bob),23,pale)
    draw_circle(Vector2(-170,-24+bob),10,Color(0.02,0.12,0.2,_breach_alpha))
    draw_line(Vector2(-231,31+bob),Vector2(-110,56+bob+gill),
        Color(0.01,0.08,0.16,_breach_alpha),11,true)
    for i in range(11):
        var xx := -225.0+float(i)*10.0
        draw_line(Vector2(xx,30+bob),Vector2(xx+3.0,47+bob),pale,3,true)
    # Bioluminescent dorsal seams make it stand out from ambient whales.
    draw_arc(Vector2(-5,-22+bob),205,PI*1.16,PI*1.76,32,Color(0.25,0.85,1.0,0.50*_breach_alpha),5,true)
    if phase==2:
        for i in range(8):
            var a := TAU*float(i)/8.0+_pulse*0.5
            draw_circle(Vector2.from_angle(a)*220,5,Color("9ffff6"))
    _draw_skywhale_details()
    draw_set_transform_matrix(Transform2D.IDENTITY)
    if state == "fight":
        if _windup > 0.0:
            var total:float=1.1 if phase==1 else .72
            var charge:float=clampf(1.0-_windup/total,0,1)
            var bright:Color=Color(.72,.95,1,.56+.42*charge)
            if _attack_type == 0:
                draw_rect(Rect2(-490,-88,980,176),Color(.35,.84,1,.1+.13*charge))
                draw_rect(Rect2(-490,-88,980,176),bright,false,5,true)
                draw_string(ThemeDB.fallback_font,Vector2(-205,-110),
                    "TIDAL LANCE / SWIM UP OR DOWN",HORIZONTAL_ALIGNMENT_LEFT,-1,19,
                    Color("defcff"))
            else:
                var radius:float=230.0 if phase==1 else 295.0
                draw_circle(Vector2.ZERO,radius,Color(.3,.78,1,.09+.12*charge))
                draw_arc(Vector2.ZERO,radius,0,TAU,58,bright,6,true)
                draw_string(ThemeDB.fallback_font,Vector2(-165,-radius-27),
                    "WHIRLPOOL / ESCAPE THE RING",HORIZONTAL_ALIGNMENT_LEFT,-1,19,
                    Color("defcff"))
            draw_arc(Vector2.ZERO,20+28*(1.0-charge),0,TAU,32,
                Color(.84,1,1,.55+.4*charge),4,true)
        if _attack_flash > 0.0:
            draw_arc(Vector2.ZERO,340,0,TAU,52,Color(0.65,0.93,1,_attack_flash/0.32),11,true)

func _draw_breach_fx() -> void:
    var t := clampf(elapsed/BREACH_DURATION,0.0,1.0)
    var shadow_radius := lerpf(45,360,t)
    # Massive silhouette swelling behind translucent water before surfacing.
    if t<0.53:
        for k in range(5):
            draw_circle(Vector2(0,-45),shadow_radius+float(k)*18,Color(0.01,0.09,0.17,0.10*(1.0-t)))
    if _splash<=0.0:
        return
    for i in range(72):
        var a := float(i)*2.39996
        var direction := Vector2.from_angle(a)
        var radius := 95.0+t*(220.0+float(i%6)*31.0)
        var pos := direction*radius
        var size := 3.5+float(i%5)*3.0
        draw_circle(pos,size,Color(0.65,0.95,1.0,_splash*0.72))
        if i%4==0:
            draw_line(pos,pos+direction*(22.0+float(i%5)*13.0),Color(0.80,0.98,1.0,_splash*0.68),3,true)
    draw_arc(Vector2.ZERO,110.0+t*285.0,0,TAU,65,Color(0.66,0.98,1.0,_splash*0.85),14,true)
    draw_arc(Vector2.ZERO,160.0+t*330.0,0,TAU,65,Color(0.24,0.72,0.94,_splash*0.5),8,true)

# v13.7 original illustrated anatomy inside the existing breach transform.
# This method is called BEFORE restoring Transform2D.IDENTITY.
func _draw_skywhale_details()->void:
    var bob:float=sin(_pulse*1.8)*7
    var fin:float=sin(_fin_clock)*24
    var gill:float=sin(_gill_clock)*7
    var pale:Color=Color(.55,.94,.97,_breach_alpha)
    var dark:Color=Color(.02,.18,.26,_breach_alpha)
    # Deep-sea ridges, independently bending gill shelves and plate armor.
    for plate in range(10):
        var xx:float=-125+plate*35
        var yy:float=-70+sin(_fin_clock*.14+plate)*6+bob
        draw_colored_polygon(PackedVector2Array([
            Vector2(xx-18,yy+6),Vector2(xx,yy-18),
            Vector2(xx+23,yy+6),Vector2(xx+6,yy+19)]),
            Color(.15,.48,.59,.55*_breach_alpha))
        draw_line(Vector2(xx-7,yy+7),Vector2(xx+15,yy+8),
            Color(.51,.91,.94,.5*_breach_alpha),2,true)
    for gill_index in range(7):
        var xx:float=-68+gill_index*31
        draw_arc(Vector2(xx,24+bob),27+gill*.22,
            PI*.13,PI*.87,18,pale,3,true)
    # Large fleshy flippers have pale joints and serrated trailing edges.
    for side in [-1.0,1.0]:
        var root:Vector2=Vector2(side*62,35+bob)
        var tip:Vector2=Vector2(side*(105+fin*.6),130+fin*.7+bob)
        draw_colored_polygon(PackedVector2Array([
            root,Vector2(side*38,64+bob),tip,
            Vector2(side*126,106+fin*.4+bob)]),dark)
        draw_line(root,tip,Color(.29,.76,.8,.72*_breach_alpha),7,true)
        for finger in range(4):
            draw_line(tip,tip+Vector2(side*(9+finger*6),10+finger*6),
                pale,3.3,true)
    # Glow from submerged organ sacs builds as the second phase arrives.
    var rage:float=1.0 if phase==2 else .25
    for organ in range(7):
        var xx:float=-107+organ*42
        var pulse:float=sin(_gill_clock+organ)*3
        draw_circle(Vector2(xx,62+bob+pulse),10+rage*3,
            Color(.31,.99,.91,.33*_breach_alpha))
        draw_circle(Vector2(xx,62+bob+pulse),3.5,
            Color(.71,1,.94,.75*_breach_alpha))
    # Throat plates line the gaping jaw as a frozen-blue chasm.
    draw_line(Vector2(-232,30+bob),Vector2(-115,58+bob+gill),
        Color(.46,.85,.91,.48*_breach_alpha),3,true)
    for tooth in range(15):
        var xx:float=-231+tooth*9.1
        draw_line(Vector2(xx,31+bob),Vector2(xx+3,43+bob+gill*.25),
            pale,2.5,true)
    if phase==2:
        for vent in range(9):
            var xx:float=-145+vent*42
            var rise:float=fposmod(_pulse*.47+vent*.19,1)
            draw_circle(Vector2(xx,-85+bob-rise*60),3.5,
                Color(.53,1,.94,(1-rise)*.5*_breach_alpha))
