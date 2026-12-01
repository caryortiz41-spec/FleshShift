extends CharacterBody2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
## Original Toybox foes: wind-up tin soldiers and hostile stitched dolls.
signal defeated(xp: int)
@export_enum("Tin Soldier", "Stitched Doll") var kind: int = 0
var health: float = 65.0
var max_health: float = 65.0
var _home_x: float = 0.0
var _direction: float = -1.0
var _time: float = 0.0
var _hit_flash: float = 0.0
var _attack_clock: float = 0.0
var _hurt_cooldown: float = 0.0
# Tin soldiers advertise their close-range strike before damage is possible.
const SOLDIER_WINDUP:float=0.48
const SOLDIER_REACH:float=75.0
var _soldier_windup_remaining:float=0.0
var _soldier_facing:float=-1.0
var _target: CharacterBody2D
var _windup_clock:float=0.0
var _puppet_clock:float=0.0
var _spring_recoil:float=0.0
# A tin soldier compresses its frame on impact; a doll swings loosely.
# Sprite-only reaction keeps patrol, collision and attack spring authoritative.
const HIT_REACTION_DURATION:float=.34
var _hit_reaction_time:float=0.0
var _hit_reaction_strength:float=0.0
var _hit_reaction_direction:float=1.0

func _ready() -> void:
    add_to_group("enemy")
    _home_x = position.x
    max_health = 85.0 if kind == 0 else 60.0
    health = max_health
    var hitbox := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(36, 48)
    hitbox.shape = shape
    add_child(hitbox)
    _target = get_tree().get_first_node_in_group("player") as CharacterBody2D

func _physics_process(delta: float) -> void:
    _time += delta
    _windup_clock += delta*(13.0 if kind==0 else 5.0)
    _puppet_clock += delta*(3.1 if kind==0 else 8.5)
    _spring_recoil=maxf(0.0,_spring_recoil-delta)
    _hit_reaction_time=maxf(0.0,_hit_reaction_time-delta)
    _attack_clock += delta
    var soldier_strike_due:bool=false
    if _soldier_windup_remaining>0.0:
        _soldier_windup_remaining=maxf(0.0,_soldier_windup_remaining-delta)
        soldier_strike_due=_soldier_windup_remaining<=0.0
    _hit_flash = maxf(0.0, _hit_flash-delta)
    _hurt_cooldown = maxf(0.0, _hurt_cooldown-delta)
    if absf(global_position.x-_home_x) > 108.0:
        _direction = signf(_home_x-global_position.x)
    if is_instance_valid(_target):
        var dx := _target.global_position.x-global_position.x
        if absf(dx) < 165.0 and kind == 1:
            _direction = signf(dx) if absf(dx)>8.0 else _direction
            if is_on_floor() and _attack_clock >= 2.25:
                _attack_clock = 0.0
                velocity.y = -390.0
                _spring_recoil=.48
        elif kind == 0 and _soldier_windup_remaining<=0.0 and not soldier_strike_due and _attack_clock >= 1.65 and absf(dx)<SOLDIER_REACH and absf(_target.global_position.y-global_position.y)<60.0:
            _begin_soldier_windup(dx)
    if soldier_strike_due:
        _finish_soldier_strike()
    velocity.x = 0.0 if kind==0 and _soldier_windup_remaining>0.0 else _direction * (80.0 if kind == 0 else 113.0)
    if not is_on_floor():
        velocity.y = minf(velocity.y + 1050.0*delta,700.0)
    move_and_slide()
    if is_on_wall():
        _direction *= -1.0
    if is_instance_valid(_target) and _hurt_cooldown <= 0.0:
        if _target.global_position.distance_to(global_position) < 38.0:
            _target.call("take_damage", 11.0 if kind == 0 else 8.0)
            _hurt_cooldown = 1.0
    queue_redraw()

func _begin_soldier_windup(dx:float)->void:
    _soldier_windup_remaining=SOLDIER_WINDUP
    _soldier_facing=1.0 if dx>=0.0 else -1.0
    _direction=_soldier_facing
    _attack_clock=0.0

func _finish_soldier_strike()->void:
    # The player can escape the announced lane; no distant or across-floor
    # damage and no instant tracking once the clockwork strike commits.
    _spring_recoil=.33
    if not is_instance_valid(_target) or _hurt_cooldown>0.0:
        return
    var offset:Vector2=_target.global_position-global_position
    if absf(offset.x)<SOLDIER_REACH and absf(offset.y)<60.0 and offset.x*_soldier_facing>=-12.0:
        _target.call("take_damage",12.0)
        _hurt_cooldown=1.0

func take_damage(amount: float) -> void:
    if health <= 0.0:
        return
    health = maxf(0.0,health-amount)
    var attacker:Node2D=get_tree().get_first_node_in_group("player") as Node2D
    if is_instance_valid(attacker):
        _hit_reaction_direction=1.0 if global_position.x>=attacker.global_position.x else -1.0
    _hit_reaction_strength=.3 if amount<32 else (.62 if amount<70 else 1.0)
    _hit_reaction_time=HIT_REACTION_DURATION
    _hit_flash = 0.15
    IMPACT_FX.spawn(self,amount,.95,Color("f9d1bc"))
    if health <= 0.0:
        defeated.emit(45 if kind == 0 else 35)
        remove_from_group("enemy")
        queue_free()

func _draw() -> void:
    # Mechanical soldiers squash rigidly; dolls swing with loose fabric joints.
    # The health bar and physics collision are never transformed.
    var fraction:float=clampf(_hit_reaction_time/HIT_REACTION_DURATION,0.0,1.0)
    var weight:float=fraction*fraction*_hit_reaction_strength
    var tilt:float=_hit_reaction_direction*weight*(.09 if kind==0 else .27)
    var squash:Vector2=Vector2(1.0+weight*.05,1.0-weight*(.15 if kind==0 else .07))
    draw_set_transform(Vector2(_hit_reaction_direction*weight*9.0,weight*6.0),tilt,squash)
    if kind==0:
        _draw_tin_soldier()
    else:
        _draw_stitched_doll()
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if kind==0 and _soldier_windup_remaining>0.0:
        var warn_progress:float=1.0-_soldier_windup_remaining/SOLDIER_WINDUP
        var center:=Vector2(_soldier_facing*38.0,-7.0)
        draw_arc(center,30.0,0,TAU,40,Color(1.0,.73,.38,.45+.48*warn_progress),3.5,true)
        draw_line(Vector2(_soldier_facing*14,-13),Vector2(_soldier_facing*69,-13),Color(1.0,.83,.47,.64+.30*warn_progress),3.0,true)
    draw_rect(Rect2(-23,-78,46,5),Color("2b2132"))
    draw_rect(Rect2(-22,-77,44.0*clampf(health/maxf(max_health,1),0,1),3),
        Color("ffbd82"))

func _draw_tin_soldier() -> void:
    var step:float=sin(_windup_clock)*8
    var recoil:float=_spring_recoil/.33
    var metal:Color=Color("bd987f") if _hit_flash<=0 else Color("fff1d5")
    var shadow:Color=Color("3b3549")
    var brass:Color=Color("f0c785")
    var bob:float=sin(_windup_clock*2)*1.2
    # An exposed brass clockwork key winds independently of marching feet.
    var key_pos:Vector2=Vector2(25,-9+bob)
    var key_angle:float=_windup_clock*.47
    draw_line(Vector2(11,-9+bob),key_pos,brass,6,true)
    for arm in [-1.0,1.0]:
        var dir:Vector2=Vector2.from_angle(key_angle+arm*.8)
        draw_line(key_pos+dir*7,key_pos+dir*19,brass,4,true)
        draw_circle(key_pos+dir*19,4,Color("fff0b5"))
    # Geared shins have rigid axes and rectangular boot caps.
    for side in [-1.0,1.0]:
        var lift:float=step*side
        var knee:Vector2=Vector2(side*11,16-absf(lift)*.23)
        var ankle:Vector2=Vector2(side*(14+lift*.35),30-lift*.33)
        draw_line(Vector2(side*9,9),knee,shadow,9,true)
        draw_circle(knee,4.6,brass)
        draw_line(knee,ankle,metal,7,true)
        draw_rect(Rect2(ankle.x-9,ankle.y-3,18,7),shadow)
        draw_line(Vector2(ankle.x-8,ankle.y+1),
            Vector2(ankle.x+10,ankle.y+1),brass,2,true)
    # Blocky ceremonial body, engraved rivets and a chest keyhole.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-19,-26+bob),Vector2(18,-26+bob),
        Vector2(21,10),Vector2(-20,10)]),shadow)
    draw_rect(Rect2(-14,-24+bob,28,30),metal)
    draw_line(Vector2(-11,-21+bob),Vector2(11,-21+bob),
        Color("e6c7a2"),3,true)
    for button in range(3):
        draw_circle(Vector2(0,-14+button*9+bob),2.5,
            Color("4e3546") if button%2 else brass)
    # Heavy square arms, one snapping forward during attack recoil.
    for side in [-1.0,1.0]:
        var swing:float=step*.5*side
        var elbow:Vector2=Vector2(side*(27+swing*.4),-2)
        var fist:Vector2=Vector2(side*(31+swing*.6+recoil*11),16-recoil*28)
        draw_line(Vector2(side*17,-19+bob),elbow,shadow,9,true)
        draw_circle(elbow,4,brass)
        draw_line(elbow,fist,metal,8,true)
        draw_rect(Rect2(fist.x-6,fist.y-4,12,9),shadow)
        draw_circle(Vector2(side*18,-18+bob),5,brass)
    # Tall military shako, ivory top plume, fixed brass brows.
    draw_rect(Rect2(-17,-53+bob,34,26),shadow)
    draw_rect(Rect2(-13,-50+bob,26,18),Color("70516a"))
    draw_rect(Rect2(-20,-32+bob,40,7),brass)
    draw_rect(Rect2(-12,-46+bob,24,5),Color("343046"))
    for eye in [-7.0,7.0]:
        draw_circle(Vector2(eye,-44+bob),2.5,Color("ffab7d"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(0,-54+bob),Vector2(-5,-67+bob),
        Vector2(2,-74+bob),Vector2(9,-62+bob)]),Color("e8d8dd"))
    draw_line(Vector2(-7,-28+bob),Vector2(7,-28+bob),
        Color("513448"),2,true)
    # Ceremonial clockwork silhouette: high pointed shoulders, an uneven
    # enamel breastplate, and brass chain tassels that swing when marching.
    for side in [-1.0,1.0]:
        var shoulder:Vector2=Vector2(side*19,-21+bob)
        var peak:Vector2=Vector2(side*29,-34+bob)
        draw_colored_polygon(PackedVector2Array([
            shoulder,peak,Vector2(side*38,-19+bob),
            Vector2(side*24,-13+bob)
        ]),Color("4a3549"))
        draw_line(peak,Vector2(side*33,-18+bob),Color("f6cc8b",.75),2.2,true)
        var chain_swing:float=sin(_windup_clock*.8+side)*3.0
        draw_line(Vector2(side*22,4),Vector2(side*(25+chain_swing),23),
            Color("edc48b",.62),2.1,true)
        draw_circle(Vector2(side*(25+chain_swing),23),3.1,brass)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-10,-19+bob),Vector2(10,-19+bob),
        Vector2(12,-1+bob),Vector2(0,8+bob),Vector2(-12,-1+bob)
    ]),Color("70536b",.88))
    draw_line(Vector2(0,-16+bob),Vector2(0,5+bob),brass,2.3,true)
    for rivet in [-7.0,7.0]:
        draw_circle(Vector2(rivet,-9+bob),2.0,Color("ffe2a9"))

func _draw_stitched_doll() -> void:
    var t:float=_time
    var jerk:float=roundf(sin(_puppet_clock)*2)*4
    var flop:float=sin(_puppet_clock*.49)*4
    var rag:Color=Color("b3a0ca") if _hit_flash<=0 else Color("fff1d5")
    var thread:Color=Color("ded4e4")
    var seam:Color=Color("57415d")
    # Detached strings extend well above the head, with sharp tugging motion.
    for side in [-1.0,1.0]:
        var x:float=side*(19+jerk*.2)
        draw_line(Vector2(x,-4+flop),Vector2(x+side*4,-75),thread,1.8,true)
        draw_circle(Vector2(x+side*4,-75),2,Color("f7dfc2"))
    draw_line(Vector2(-8,-33+flop),Vector2(-8,-72),thread,1.5,true)
    # Different-length fabric legs are strung to tiny wooden feet.
    for side in [-1.0,1.0]:
        var kick:float=sin(_puppet_clock+side*1.8)*6
        draw_line(Vector2(side*11,15+flop),Vector2(side*(17+jerk*.3),28+kick),
            seam,8,true)
        draw_circle(Vector2(side*(17+jerk*.3),28+kick),6,rag)
        draw_line(Vector2(side*(17+jerk*.3),28+kick),
            Vector2(side*(25+jerk*.3),34+kick),thread,3,true)
    # Patchwork triangular skirt, visible embroidered seams and buttons.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-13,-18+flop),Vector2(12,-18+flop),
        Vector2(27,18+flop),Vector2(-25,18+flop)]),
        Color("72627f"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-10,-13+flop),Vector2(-1,-18+flop),
        Vector2(10,14+flop),Vector2(-21,13+flop)]),rag)
    for stitch in range(6):
        var xx:float=-18+stitch*7
        draw_line(Vector2(xx,14+flop),Vector2(xx+3,19+flop),
            thread,1.5,true)
    for button in range(3):
        draw_circle(Vector2(6,-11+flop+button*9),2.6,
            Color("e5a6af"))
    # Very long swinging arms, articulated at visible button joints.
    for side in [-1.0,1.0]:
        var elbow:Vector2=Vector2(side*(24+jerk*.6),-7+flop)
        var wrist:Vector2=Vector2(side*(36+jerk),23-12*_spring_recoil+flop)
        draw_line(Vector2(side*13,-15+flop),elbow,seam,7,true)
        draw_circle(elbow,5,Color("dfc1c8"))
        draw_line(elbow,wrist,rag,6,true)
        for finger in range(3):
            draw_line(wrist,wrist+Vector2(side*(5+finger*3),5+finger*3),
                thread,1.6,true)
    # Asymmetric fabric head; large button eye and stitched, sunken other eye.
    var tilt:float=sin(_puppet_clock*.53)*3.5
    draw_circle(Vector2(0,-36+tilt),23,rag)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-22,-34+tilt),Vector2(-17,-54+tilt),
        Vector2(-3,-59+tilt),Vector2(12,-55+tilt),
        Vector2(23,-37+tilt)]),Color("c0b0d1"))
    draw_circle(Vector2(-9,-41+tilt),8,seam)
    draw_circle(Vector2(-9,-41+tilt),5,Color("211b2c"))
    for n in range(4):
        var a:float=TAU*float(n)/4
        draw_circle(Vector2(-9,-41+tilt)+Vector2.from_angle(a)*2.8,
            1,thread)
    draw_circle(Vector2(10,-39+tilt),5,Color("f3c1c3"))
    draw_line(Vector2(7,-41+tilt),Vector2(13,-37+tilt),seam,2,true)
    draw_line(Vector2(7,-37+tilt),Vector2(13,-41+tilt),seam,2,true)
    var smile:float=2+absf(sin(t*3.7))*2
    draw_arc(Vector2(1,-31+tilt),11,.18,PI-.18,16,seam,2.5,true)
    for stitch in range(5):
        var xx:float=-6+stitch*4
        draw_line(Vector2(xx,-24+tilt),Vector2(xx+1,-21+tilt+smile*.25),
            seam,1.5,true)
    # Unequal torn fabric ears and neck bows give dolls a disturbing,
    # unmistakable silhouette while their independent puppet joints move.
    var flutter:float=sin(_puppet_clock*.38)*4.0
    draw_colored_polygon(PackedVector2Array([
        Vector2(-17,-51+tilt),Vector2(-39,-79+tilt+flutter),
        Vector2(-31,-42+tilt),Vector2(-19,-35+tilt)
    ]),Color("b4a0c9",.94))
    draw_colored_polygon(PackedVector2Array([
        Vector2(15,-50+tilt),Vector2(33,-69+tilt-flutter*.5),
        Vector2(29,-40+tilt),Vector2(18,-34+tilt)
    ]),Color("77617f",.94))
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*5,-16+flop),Vector2(side*27,-26+flop),
            Vector2(side*22,-4+flop)
        ]),Color("e4aec2",.82))
        draw_circle(Vector2(side*9,-15+flop),2.6,Color("fff2e5"))
    # Pale dangling stitch tails stop the dress from reading as a plain cone.
    for loose in range(5):
        var sx:float=-22+loose*11.0
        var sy:float=18+flop+sin(_puppet_clock*.55+loose)*3.0
        draw_line(Vector2(sx,sy),Vector2(sx+sin(_puppet_clock+loose)*4,sy+12+loose%3*4),
            Color("f3d4e5",.65),1.4,true)
