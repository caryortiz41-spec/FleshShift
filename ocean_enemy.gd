extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
## World III foreground foes: hunters, electric jellies, bonefish, barracudas.
## Distinct from the enormous non-colliding atmospheric sea giants.
signal defeated(xp: int)
const ELECTRIC_BOLT = preload("res://ocean_electric_bolt.gd")

enum Type { RAZORFIN, VOLT_JELLY, BONEFISH, BARRACUDA }
var kind: int = Type.RAZORFIN
var max_health: float = 68.0
var health: float = 68.0
var center: Vector2 = Vector2.ZERO
var target: CharacterBody2D
var elapsed: float = 0.0
var _strike_timer: float = 0.0
var _contact_cooldown: float = 0.0
var _spark_warning: float = 0.0
var _bolt_direction: Vector2 = Vector2.LEFT
var _bolt_count: int = 0
var _flash: float = 0.0
# Short-lived body squash/tilt only; patrol, projectile aim, and hit logic stay unchanged.
const IMPACT_RECOIL_DURATION:float = 0.30
var _impact_recoil_time:float = 0.0
var _impact_recoil_strength:float = 0.0
var _impact_recoil_direction:float = 1.0
var _facing: float = -1.0
var _motion: Vector2 = Vector2.ZERO
var _active: bool = false
var _dart_state: int = 0  # 0 patrol, 1 telegraph, 2 lunging, 3 recover
var _dart_timer: float = 1.0
var _dart_heading: Vector2 = Vector2.LEFT
var _dart_origin: Vector2 = Vector2.ZERO
var _dart_travel: float = 0.0
var _dart_cooldown: float = 0.0
var fin_clock:float=0.0
var gill_clock:float=0.0
var current_clock:float=0.0
# Discharging a real two-bolt volley makes the jelly contract and spark.
# This occurs only after a completed warning, never on a canceled cast.
const ELECTRIC_RELEASE_DURATION:=.38
var electric_release:float=0.0
var electric_release_count:int=0

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("ocean_enemy")
    center = global_position
    max_health = [62.0,85.0,74.0,105.0][kind]
    health = max_health
    target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    _strike_timer = float(kind)*0.62

func _process(delta: float) -> void:
    elapsed += delta
    fin_clock += delta*(19.0 if _dart_state==2 else 7.2)
    gill_clock += delta*(7.6 if _spark_warning>0 else 3.8)
    current_clock += delta*1.5
    _contact_cooldown = maxf(0.0,_contact_cooldown-delta)
    _flash = maxf(0.0,_flash-delta)
    _impact_recoil_time = maxf(0.0,_impact_recoil_time-delta)
    electric_release=maxf(0.0,electric_release-delta)
    _dart_cooldown = maxf(0.0,_dart_cooldown-delta)
    if not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    if not is_instance_valid(target):
        queue_redraw()
        return
    var offset := target.global_position-global_position
    _active = offset.length()<680.0
    if not _active:
        queue_redraw()
        return
    if absf(offset.x)>1.0:
        _facing = signf(offset.x)
    match kind:
        Type.RAZORFIN:
            # A swift predatory fish patrols and chases inside its own water pocket.
            var desired := Vector2(cos(elapsed*1.2)*135.0,sin(elapsed*1.8)*75.0)
            if offset.length()<370.0:
                desired += offset.normalized()*155.0
            _motion = _motion.lerp(desired,clampf(delta*2.5,0.0,1.0))
            position += _motion*delta
            if _contact_cooldown<=0.0 and offset.length()<54.0:
                target.take_damage(12.0)
                _contact_cooldown = 1.25
        Type.VOLT_JELLY:
            # The jelly's old instant radius hit is now a pair of traveling
            # violet lightning bolts. Aim commits as soon as the warning begins.
            position = center+Vector2(sin(elapsed*1.1)*55.0,sin(elapsed*1.7)*48.0)
            if _spark_warning>0.0:
                _spark_warning = maxf(0.0,_spark_warning-delta)
                if _spark_warning<=0.0:
                    _fire_electric_pair()
            else:
                _strike_timer += delta
                if _strike_timer>3.6 and offset.length()<475.0:
                    _strike_timer = 0.0
                    _spark_warning = 0.9
                    _bolt_direction = offset.normalized() if offset.length()>1.0 else Vector2.LEFT
        Type.BARRACUDA:
            # A visible red/green eye glint and straight-line aim precede
            # an exceptionally fast, committed charge. It cannot instantly
            # turn toward the player once the dart has begun.
            match _dart_state:
                0:
                    position = center+Vector2(sin(elapsed*1.1)*70.0,cos(elapsed*1.6)*65.0)
                    _dart_timer -= delta
                    if offset.length()<480.0 and _dart_timer<=0.0:
                        _dart_state=1
                        _dart_timer=0.72
                        _dart_heading = offset.normalized()
                        if _dart_heading.length()<0.1:
                            _dart_heading=Vector2.LEFT
                1:
                    _dart_timer -= delta
                    if _dart_timer<=0.0:
                        _dart_state=2
                        _dart_timer=0.85
                        _dart_travel=0.0
                        _dart_origin=position
                        # Preserve heading already advertised by the red
                        # warning line at telegraph onset. Retargeting here
                        # made a last-second dodge ineffective and visually
                        # contradicted the 0.72-second aiming indicator.
                2:
                    var move_step := _dart_heading*760.0*delta
                    position+=move_step
                    _dart_travel+=move_step.length()
                    _dart_timer-=delta
                    if _contact_cooldown<=0.0 and target.global_position.distance_to(global_position)<53.0:
                        target.take_damage(24.0)
                        _contact_cooldown=1.6
                    if _dart_timer<=0.0 or _dart_travel>570.0:
                        _dart_state=3
                        _dart_timer=1.1
                3:
                    _dart_timer-=delta
                    position=position.lerp(center,clampf(delta*1.8,0.0,1.0))
                    if _dart_timer<=0.0:
                        _dart_state=0
                        _dart_timer=1.0
        Type.BONEFISH:
            # Skeletal fish darts in a straight line, then returns to its patrol.
            var desired := Vector2(sin(elapsed*1.45)*165.0,cos(elapsed*1.18)*83.0)
            if offset.length()<280.0 and _contact_cooldown<=0.0:
                desired = offset.normalized()*365.0
            _motion = _motion.lerp(desired,clampf(delta*3.4,0.0,1.0))
            position += _motion*delta
            if _contact_cooldown<=0.0 and offset.length()<50.0:
                target.take_damage(16.0)
                _contact_cooldown = 1.7
    # Preserve local patrol and keep monsters within the climb corridor.
    position.x = clampf(position.x,180.0,1100.0)
    position.y = clampf(position.y,center.y-(430.0 if kind==Type.BARRACUDA and _dart_state==2 else 215.0),
        center.y+(430.0 if kind==Type.BARRACUDA and _dart_state==2 else 215.0))
    queue_redraw()

func _fire_electric_pair() -> void:
    if not is_inside_tree():
        return
    electric_release=ELECTRIC_RELEASE_DURATION
    electric_release_count+=1
    # Small spread makes the pair feel electric rather than like a rifle shot,
    # while preserving a wide dodge lane between the two trajectories.
    for angle in [-0.19,0.19]:
        var bolt := Node2D.new()
        bolt.set_script(ELECTRIC_BOLT)
        bolt.name = "JellyLightning_%d" % _bolt_count
        get_parent().add_child(bolt)
        bolt.global_position = global_position
        bolt.direction = _bolt_direction.rotated(angle)
        bolt.phase = float(_bolt_count)*1.7
        _bolt_count += 1

func take_damage(amount: float) -> void:
    if health<=0.0:
        return
    health = maxf(0.0,health-amount)
    _flash = 0.18
    _impact_recoil_time = IMPACT_RECOIL_DURATION
    _impact_recoil_strength = .34 if amount<32.0 else (.66 if amount<70.0 else 1.0)
    _impact_recoil_direction = signf(global_position.x-target.global_position.x) if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0 else -_facing
    IMPACT_FX.spawn(self,amount,1.1,Color("90f9eb"))
    if health<=0.0:
        defeated.emit([35,48,42,65][kind])
        remove_from_group("enemy")
        remove_from_group("ocean_enemy")
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    # Every species moves with its own aquatic rhythm: fin undulation,
    # pulsating jelly membranes, and skeletal caudal flutter.
    var fin_wave:float=sin(fin_clock)*12.0
    var gill:float=sin(gill_clock)*3.5
    var current:float=sin(current_clock)*4.0
    if kind==Type.VOLT_JELLY:
        for bubble in range(7):
            var t:float=fposmod(elapsed*.43+bubble*.16,1.0)
            draw_circle(Vector2(-42+bubble*14+sin(elapsed+bubble)*4,
                20-t*93),2.5+2.0*(1-t),Color(.67,.87,1,(1-t)*.34))
    elif kind==Type.RAZORFIN or kind==Type.BONEFISH:
        for fin in [-1.0,1.0]:
            draw_line(Vector2(fin*15,8),
                Vector2(fin*(37+fin_wave),20+current),Color(.41,.88,.93,.65),4,true)
    elif kind==Type.BARRACUDA:
        for wake in range(4):
            var t:float=fposmod(elapsed*1.9+wake*.27,1.0)
            draw_line(Vector2(-_facing*(65+40*t),-7+wake*7),
                Vector2(-_facing*(82+40*t),-7+wake*7),
                Color(.43,.89,.85,(1-t)*.42),2,true)
    # The draw transform affects the creature's artwork only, not its Node2D
    # transform, patrol center, projectiles or gameplay geometry.
    if _impact_recoil_time>0.0:
        var recoil:float=_impact_recoil_time/IMPACT_RECOIL_DURATION
        var magnitude:float=_impact_recoil_strength*recoil
        var squash:Vector2=Vector2(1.0-.13*magnitude,1.0+.10*magnitude)
        if kind==Type.VOLT_JELLY:
            squash=Vector2(1.0+.14*magnitude,1.0-.17*magnitude)
        elif kind==Type.BONEFISH:
            squash=Vector2(1.0-.08*magnitude,1.0+.06*magnitude)
        draw_set_transform(Vector2(_impact_recoil_direction*12.0*magnitude,0.0),
            _impact_recoil_direction*.11*magnitude,squash)
    var tint: Color = Color("edfffc") if _flash>0.0 else [Color("259aa9"),Color("a991d2"),Color("a9d7dd"),Color("428fa0")][kind]
    var glow := Color("92faff") if kind!=Type.VOLT_JELLY else Color("e8aeff")
    var sway := sin(elapsed*8.0)*6.0
    match kind:
        Type.RAZORFIN:
            draw_colored_polygon(PackedVector2Array([
                Vector2(-38,-7),Vector2(-16,-23),Vector2(21,-19),Vector2(39,-3),
                Vector2(14,17),Vector2(-19,17)]),tint)
            draw_colored_polygon(PackedVector2Array([
                Vector2(-35,0),Vector2(-66,-25+sway),Vector2(-61,28+sway)]),Color("216d7d"))
            draw_colored_polygon(PackedVector2Array([
                Vector2(-12,-20),Vector2(2,-45),Vector2(17,-20)]),Color("55d6d8"))
            draw_circle(Vector2(_facing*25,-7),6,glow)
            draw_circle(Vector2(_facing*26,-7),2,Color("0b2632"))
            for i in range(5):
                var xx := _facing*(27.0+float(i)*3.2)
                draw_line(Vector2(xx,3),Vector2(xx-_facing*4,11),Color("e5fffd"),2,true)
        Type.VOLT_JELLY:
            draw_colored_polygon(PackedVector2Array([
                Vector2(-34,-6),Vector2(-31,-33),Vector2(-12,-53),
                Vector2(12,-53),Vector2(31,-33),Vector2(34,-6)]),Color(0.65,0.41,0.85,0.62))
            draw_arc(Vector2(0,-8),39+gill,PI,TAU,30,tint,9,true)
            for i in range(7):
                var x := float(i-3)*11.0
                draw_line(Vector2(x,-5),Vector2(x+sin(fin_clock*.6+i)*18,
                    61+float(i%3)*20+fin_wave*.5),Color(0.74,0.61,1.0,0.68),3,true)
            for x in [-13.0,13.0]:
                draw_circle(Vector2(x,-22),6,glow)
                draw_circle(Vector2(x,-22),2,Color("231739"))
            if electric_release>0.0:
                var strength:float=electric_release/ELECTRIC_RELEASE_DURATION
                var muzzle:Vector2=_bolt_direction.normalized()
                var origin:Vector2=muzzle*36.0
                draw_circle(origin,24.0*strength,Color(.86,.65,1,.33*strength))
                for spark in range(11):
                    var angle:float=TAU*float(spark)/11.0+elapsed*2.4
                    var ray:Vector2=Vector2.from_angle(angle)
                    var inner:Vector2=origin+ray*(14+13*(1.0-strength))
                    var outer:Vector2=origin+ray*(24+42*(1.0-strength))
                    draw_line(inner,outer,Color(.88,.69,1,.85*strength),3.0,true)
                # Spent bell contracts and recoils while sparks disperse.
                draw_arc(Vector2(0,-8),32.0-7.0*strength,PI,TAU,32,
                    Color(1,.86,1,.65*strength),6.0,true)
            if _spark_warning>0.0:
                draw_arc(Vector2.ZERO,74.0+7.0*sin(elapsed*18.0),0,TAU,52,Color(0.89,0.54,1.0,0.78),5,true)
                # A fixed aim ray and two pale spread guides let the player
                # see the firing angle before the projectiles emerge.
                draw_line(Vector2.ZERO,_bolt_direction*460.0,Color(.88,.6,1.0,.38),3.5,true)
                for angle in [-0.19,0.19]:
                    draw_line(Vector2.ZERO,_bolt_direction.rotated(angle)*220.0,
                        Color(.75,.48,1.0,.30),2.5,true)
                for j in range(9):
                    var a := TAU*float(j)/9.0+elapsed*1.9
                    var start := Vector2.from_angle(a)*47
                    draw_line(start,start+Vector2.from_angle(a+0.18)*19,glow,3,true)
        Type.BARRACUDA:
            # Long needle-like predator, sawtooth jaw and menacing eye.
            # The charge leaves a turquoise streak and orange warning ray.
            var sign: float = _facing
            if _dart_state==2:
                sign = 1.0 if _dart_heading.x>=0.0 else -1.0
                for j in range(5):
                    var trail := -_dart_heading*(35.0+float(j)*39.0)
                    draw_line(trail,trail-_dart_heading*45.0,
                        Color(0.2,1.0,0.84,0.42-float(j)*0.07),7.0-float(j),true)
            draw_colored_polygon(PackedVector2Array([
                Vector2(sign*85,0),Vector2(sign*31,-18),Vector2(sign*-45,-22),
                Vector2(sign*-96,-6),Vector2(sign*-45,16),Vector2(sign*39,12)
            ]),tint)
            draw_colored_polygon(PackedVector2Array([
                Vector2(sign*-48,-18),Vector2(sign*-15,-42),Vector2(sign*9,-16)
            ]),Color("6dc8b7"))
            draw_colored_polygon(PackedVector2Array([
                Vector2(sign*-85,0),Vector2(sign*-112,-35+sway+fin_wave),
                Vector2(sign*-107,31+sway+fin_wave)
            ]),Color("1d6276"))
            draw_line(Vector2(sign*25,9),Vector2(sign*83,13),Color("173e49"),5,true)
            for j in range(10):
                var xx := sign*(36.0+float(j)*4.5)
                draw_line(Vector2(xx,7),Vector2(xx+sign*3,15),Color("eafff3"),2,true)
            draw_circle(Vector2(sign*37,-8),6,Color("ff654c") if _dart_state==1 else glow)
            draw_circle(Vector2(sign*39,-8),2.5,Color("0a1e2b"))
            if _dart_state==1:
                draw_line(Vector2.ZERO,_dart_heading*470.0,Color(1.0,0.36,0.17,0.65),4,true)
                draw_arc(Vector2.ZERO,50,0,TAU,30,Color("ff8255"),3,true)
        Type.BONEFISH:
            draw_line(Vector2(-42,0),Vector2(39,0),tint,11,true)
            draw_colored_polygon(PackedVector2Array([
                Vector2(-39,0),Vector2(-72,-31+sway),Vector2(-67,30+sway)]),Color("5e8298"))
            for i in range(7):
                var xx := -30.0+float(i)*10.0
                draw_arc(Vector2(xx,0),18.0,PI*0.25,PI*1.75,22,Color("b2e5e9"),3.5,true)
            draw_circle(Vector2(40,-3),21,Color("759aa8"))
            draw_circle(Vector2(45,-7),5,Color("a3f8fa"))
            draw_line(Vector2(41,10),Vector2(60,18),Color("d7ffff"),3,true)
    _draw_anatomical_details()
    draw_rect(Rect2(-34,-71,68,6),Color("102f3d"))
    draw_rect(Rect2(-33,-70,66.0*(health/max_health),4),glow)
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


# v13.4 additional readable anatomy layered over original ocean silhouettes.
# The animation and combat states already computed above are retained verbatim.
func _draw_anatomical_details() -> void:
    var undulate:float=sin(fin_clock)*4.0
    var breath:float=sin(gill_clock)*2.3
    match kind:
        Type.RAZORFIN:
            # Razorfin has plated scales, independent gills, and a serrated
            # sharklike chin. Distinct from the needle-slim Barracuda.
            for plate in range(6):
                var x:float=-19+plate*8
                draw_colored_polygon(PackedVector2Array([
                    Vector2(x,-9),Vector2(x+8,-15),
                    Vector2(x+12,-3),Vector2(x+5,5)]),
                    Color(.35,.79,.81,.64))
                draw_line(Vector2(x+4,-12),Vector2(x+9,-2),
                    Color(.65,.98,.96,.56),1.5,true)
            for gill in range(3):
                var xx:float=11+gill*5
                draw_line(Vector2(xx,-10),Vector2(xx+2,2+breath),
                    Color("215664"),2,true)
            for tooth in range(6):
                draw_line(Vector2(_facing*(18+tooth*4),8),
                    Vector2(_facing*(19+tooth*4),12+tooth%2*2),
                    Color("f7ffff"),2,true)
            draw_line(Vector2(-15,14),Vector2(8,17+undulate*.15),
                Color("1b697a"),2,true)
        Type.VOLT_JELLY:
            # A pulsating cathedral bell under a cracked lightning dome,
            # glowing power organ, dangling nematocyst beads.
            var bell:float=sin(gill_clock)*3.2
            draw_arc(Vector2(0,-8),33+bell,PI*1.1,PI*1.9,22,
                Color(.88,.73,1,.68),3.5,true)
            for stripe in range(5):
                var x:float=-25+stripe*12
                draw_line(Vector2(x*.7,-37),Vector2(x,-14),
                    Color(.93,.77,1,.37),2,true)
            draw_circle(Vector2(0,-34),10+bell*.25,Color(.83,.51,1,.24))
            draw_circle(Vector2(0,-34),5+bell*.18,Color("f3d5ff"))
            for tentacle in range(5):
                var x:float=-22+tentacle*11
                var swing:float=sin(fin_clock*.35+tentacle)*10
                var yy:float=49+float(tentacle%3)*12
                draw_circle(Vector2(x+swing,yy),3,
                    Color(.81,.74,1,.78))
                draw_line(Vector2(x+swing,yy),Vector2(x+swing+3,yy+10),
                    Color(.77,.57,1,.35),2,true)
        Type.BONEFISH:
            # Each vertebra is separate; sweeping ribs, head sutures and
            # pale bone spikes emphasize the skeletal form.
            for index in range(8):
                var xx:float=-35+index*10
                draw_circle(Vector2(xx,0),3.2,Color("e6fff5"))
                draw_line(Vector2(xx,-5),Vector2(xx+4,-21-undulate*.25),
                    Color("8cc9cb"),2.3,true)
                draw_line(Vector2(xx,5),Vector2(xx+5,17+undulate*.25),
                    Color("c1eeef"),2.0,true)
            for tooth in range(4):
                var xx:float=48+tooth*3.6
                draw_line(Vector2(xx,6),Vector2(xx+2,12),
                    Color("f1fffa"),2,true)
            draw_arc(Vector2(41,-3),14,PI*.15,PI*.85,14,
                Color("d0f7f4"),2,true)
            draw_circle(Vector2(45,-7),2.3,Color("102e3c"))
        Type.BARRACUDA:
            # Segmented armored flank, long dorsal saw and narrowing
            # cheek vents; warning ray and dash trail remain unobstructed.
            var sign:float=_facing
            if _dart_state==2:
                sign=1.0 if _dart_heading.x>=0.0 else -1.0
            for spine in range(9):
                var xx:float=sign*(-43+spine*10)
                var height:float=12+float(spine%3)*4
                draw_colored_polygon(PackedVector2Array([
                    Vector2(xx,-18),Vector2(xx+sign*3,-18-height),
                    Vector2(xx+sign*10,-17)]),Color("8bd1c8"))
            for plate in range(11):
                var xx:float=sign*(-45+plate*10)
                draw_line(Vector2(xx,-11),Vector2(xx+sign*8,3),
                    Color(.55,.84,.78,.56),2.2,true)
            for gill in range(3):
                var xx:float=sign*(31+gill*5)
                draw_line(Vector2(xx,-11),Vector2(xx-sign*2,-2+breath),
                    Color("1b4a50"),2,true)
            draw_circle(Vector2(sign*35,-8),2.4,
                Color("fff6bc") if _dart_state==1 else Color("112b3d"))
