extends CharacterBody2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
const ENTRANCE_FX=preload("res://heart_regent_entrance_fx.gd")
signal defeated(xp: int)
signal entrance_finished
const ENTRANCE_DURATION := 3.2
var entrance_playing := false
var entrance_complete := false
var entrance_elapsed := 0.0
var _home_position := Vector2.ZERO
var _base_collision_layer := 1
var _base_collision_mask := 1
## Fleshshift v0.2 prototype boss: a telegraphed ground-slam encounter.
@export var max_health: float = 420.0
var health: float = 420.0
var _time: float = 0.0
var _attack_clock: float = 0.0
var _windup: float = 0.0
var _slam_flash: float = 0.0
var _hurt_flash: float = 0.0
var _attack_cooldown: float = 1.6
var _facing: float = -1.0
var phase: int = 1
var encounter_active: bool = false
var _pulse_timer: float = 0.0
var _pulse_warning: float = 0.0
var _pulse_flash: float = 0.0
var _target: Node2D
# The heart-beast has living ribs, dragging claws and an exposed
# organ that convulses ahead of a slam.
var _rib_breath:float=0.0
var _claw_clock:float=0.0
var _heart_pulse:float=0.0

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("boss")
    health = max_health
    var collider := CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 36.0
    capsule.height = 100.0
    collider.shape = capsule
    add_child(collider)
    _target = get_tree().get_first_node_in_group("player") as Node2D
    _home_position = position
    _base_collision_layer = collision_layer
    _base_collision_mask = collision_mask
    visible = false
    collision_layer = 0
    collision_mask = 0

func begin_entrance() -> void:
    if entrance_playing or entrance_complete:
        return
    entrance_playing = true
    entrance_elapsed = 0.0
    # Arena-space artwork complements the existing scaled emergence.
    # It is decoration only; the boss's collision stays disabled until reveal.
    var fx:Node2D=ENTRANCE_FX.new()
    get_parent().add_child(fx)
    fx.configure(self)
    visible = true
    position = _home_position + Vector2(0,165)
    scale = Vector2(.3,.12)
    rotation = .13
    queue_redraw()

func _advance_entrance(delta: float) -> void:
    entrance_elapsed = minf(ENTRANCE_DURATION,entrance_elapsed+delta)
    var t: float=entrance_elapsed/ENTRANCE_DURATION
    var emerging: float=clampf((t-.12)/.72,0,1)
    emerging=emerging*emerging*(3-2*emerging)
    var rise: float=1.0-pow(1.0-emerging,3)
    position=_home_position+Vector2(0,165*(1-rise))
    scale=Vector2(lerpf(.3,1.0,emerging),lerpf(.12,1.0,emerging))
    rotation=.13*(1-emerging)+sin(t*19)*.045*(1-emerging)
    if t>=1.0:
        entrance_playing=false
        entrance_complete=true
        position=_home_position
        rotation=0.0
        scale=Vector2.ONE
        collision_layer=_base_collision_layer
        collision_mask=_base_collision_mask
        entrance_finished.emit()

func _physics_process(delta: float) -> void:
    if entrance_playing:
        _advance_entrance(delta)
        queue_redraw()
        return
    if not encounter_active:
        return
    _time += delta
    _rib_breath+=delta*(4.8 if phase==2 else 2.5)
    _claw_clock+=delta*(10.0 if _windup>0 else 5.0)
    _heart_pulse+=delta*(13.0 if phase==2 else 8.0)
    _hurt_flash = maxf(0.0, _hurt_flash - delta)
    _slam_flash = maxf(0.0, _slam_flash - delta)
    _pulse_flash = maxf(0.0, _pulse_flash - delta)
    if health <= max_health * 0.5 and phase == 1:
        phase = 2
        _attack_cooldown = 1.05
        _pulse_timer = 0.0
    if phase == 2:
        _pulse_timer += delta
        if _pulse_warning > 0.0:
            _pulse_warning -= delta
            if _pulse_warning <= 0.0:
                _pulse_flash = 0.35
                if is_instance_valid(_target) and _target.global_position.distance_to(global_position) <= 250.0:
                    _target.call("take_damage", 17.0)
        elif _pulse_timer >= 4.4:
            _pulse_timer = 0.0
            _pulse_warning = 1.0
    if not is_instance_valid(_target):
        _target = get_tree().get_first_node_in_group("player") as Node2D
    if not is_on_floor():
        velocity.y += 1050.0 * delta
    velocity.x = 0.0
    if is_instance_valid(_target):
        var offset := _target.global_position - global_position
        _facing = signf(offset.x) if absf(offset.x) > 0.1 else _facing
        if _windup > 0.0:
            _windup -= delta
            if _windup <= 0.0:
                _slam_flash = 0.35
                if offset.length() <= (190.0 if phase == 2 else 160.0) and _target.has_method("take_damage"):
                    _target.take_damage(29.0 if phase == 2 else 22.0)
        else:
            _attack_clock += delta
            if absf(offset.x) > 85.0 and absf(offset.x) < 600.0:
                velocity.x = _facing * (145.0 if phase == 2 else 95.0)
            if absf(offset.x) < 200.0 and _attack_clock >= _attack_cooldown:
                _attack_clock = 0.0
                _windup = 0.7
    move_and_slide()
    queue_redraw()

func take_damage(amount: float) -> void:
    if health <= 0.0 or not encounter_active or not entrance_complete:
        return
    health = maxf(0.0, health - amount)
    _hurt_flash = 0.16
    IMPACT_FX.spawn(self,amount,3.0,Color("ff9ab0"))
    if health <= 0.0:
        DEATH_FX.spawn(self,Color("ff9ab0"),1.25)
        defeated.emit(120)
        remove_from_group("enemy")
        remove_from_group("boss")
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    var color := (Color("d65a81") if phase == 2 else Color("b36674")) if _hurt_flash <= 0.0 else Color("ffddd5")
    var heart := Color("ff4e70")
    var bob := sin(_time * 2.7) * 3.0
    var inhale:float=sin(_rib_breath)*6.0
    var windup:float=1.0-_windup/.7 if _windup>0 else 0.0
    # The creature's chest slowly brightens as it tears out of the host.
    # This stays in boss-local space; the larger awakening is world-anchored.
    if entrance_playing:
        var emergence:float=clampf(entrance_elapsed/ENTRANCE_DURATION,0.0,1.0)
        var glow:float=(.34+.43*emergence)*(.82+.18*sin(entrance_elapsed*14))
        draw_circle(Vector2(0,-9),39.0+emergence*30.0,
            Color(.99,.27,.49,.11*glow))
        for vessel in range(5):
            var angle:float=TAU*float(vessel)/5.0+entrance_elapsed*.62
            var direction:Vector2=Vector2.from_angle(angle)
            draw_line(Vector2(0,-9)+direction*(24+emergence*8),
                Vector2(0,-9)+direction*(44+emergence*19),
                Color(.99,.50,.60,.33*glow),3,true)
    # Dragging claws and a hunched, pulsing chest precede the attack.
    for hand in [-1.0,1.0]:
        var drag:float=sin(_claw_clock+hand*1.8)*14
        var wrist:Vector2=Vector2(hand*(64+drag),-8-55*windup)
        draw_line(Vector2(hand*35,-34+bob),wrist,color,13,true)
        for finger in range(3):
            draw_line(wrist,wrist+Vector2(hand*(10+finger*5),15+finger*7),
                Color("8b3f57"),4,true)
    # Ribs, horns and a beating heart: original placeholder boss silhouette.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-30-inhale*.25,-41+bob),
        Vector2(-43-inhale,-20+bob),
        Vector2(-35-inhale*.25,31+bob),
        Vector2(0,46+bob),
        Vector2(35+inhale*.25,31+bob),
        Vector2(43+inhale,-20+bob),
        Vector2(30+inhale*.25,-41+bob)]), Color("482838"))
    for side in [-1, 1]:
        draw_line(Vector2(side*21,-33+bob),Vector2(side*52,-70+bob),color,10.0,true)
        draw_line(Vector2(side*30,16+bob),Vector2(side*48,45+bob),color,12.0,true)
        for rib in range(3):
            draw_line(Vector2(side*8,-13+rib*13+bob),
                Vector2(side*(34+inhale*.65),-20+rib*12+bob),
                color,5.0,true)
    draw_circle(Vector2(0,-8+bob),14.0+sin(_heart_pulse)*3.5+
        windup*4.0,heart)
    for vein in range(5):
        var a:float=TAU*float(vein)/5+_time*.4
        var pos:Vector2=Vector2.from_angle(a)*18+Vector2(0,-8+bob)
        draw_line(pos,pos+Vector2.from_angle(a)*10,
            Color(1,.38,.57,.48),3,true)
    draw_circle(Vector2(_facing*13,-45+bob),5.0,Color("ffe4b6"))
    if phase == 2:
        for i in range(6):
            var angle := float(i) * TAU / 6.0 + _time * 0.65
            draw_circle(Vector2.from_angle(angle) * 64.0 + Vector2(0,-8), 6.0, Color("ff95cf"))
        draw_string(ThemeDB.fallback_font, Vector2(-62,-118), "PHASE II: ENRAGED", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("ffb3d7"))
    _draw_heart_beast_details()
    if _pulse_warning > 0.0:
        var pulse_charge:float=clampf(1.0-_pulse_warning/1.0,0,1)
        draw_circle(Vector2.ZERO,250.0,Color(1,.42,.77,.07+.1*pulse_charge))
        draw_arc(Vector2.ZERO,250.0,0.0,TAU,60,
            Color(1.0,.42,.77,.56+.42*pulse_charge),5.0,true)
        draw_arc(Vector2.ZERO,25.0+24.0*(1.0-pulse_charge),
            0.0,TAU,36,Color(1,.83,.95,.55+.35*pulse_charge),3,true)
        draw_string(ThemeDB.fallback_font,Vector2(-105,-274),
            "HEART PULSE / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,17,
            Color("ffd7ee"))
    if _pulse_flash > 0.0:
        draw_arc(Vector2.ZERO, 250.0, 0.0, TAU, 60, Color(1.0,0.8,0.95, _pulse_flash / 0.35), 14.0, true)
    # Telegraph is intentionally visible before damage lands.
    if _windup > 0.0:
        var slam_charge:float=clampf(1.0-_windup/.7,0,1)
        var slam_radius:float=190.0 if phase==2 else 160.0
        draw_circle(Vector2.ZERO,slam_radius,
            Color(1,.25,.28,.08+.11*slam_charge))
        draw_arc(Vector2.ZERO,slam_radius,0.0,TAU,64,
            Color(1,.25,.28,.59+.38*slam_charge),5.0,true)
        draw_line(Vector2(-slam_radius,48),Vector2(slam_radius,48),
            Color(1,.25,.28,.8),4.0,true)
        draw_arc(Vector2.ZERO,23+24*(1.0-slam_charge),0,TAU,36,
            Color(1,.83,.68,.52+.43*slam_charge),3,true)
        draw_string(ThemeDB.fallback_font,Vector2(-95,-slam_radius-26),
            "RIB SLAM / EVADE",HORIZONTAL_ALIGNMENT_LEFT,-1,17,
            Color("ffd7ce"))
    if _slam_flash > 0.0:
        draw_arc(Vector2.ZERO,190.0 if phase == 2 else 160.0,0.0,TAU,64,Color(1.0,0.58,0.32,_slam_flash/0.35),12.0,true)
    draw_rect(Rect2(-65,-92,130,10),Color("191923"))
    draw_rect(Rect2(-63,-90,126.0*health/max_health,6),heart)

# v13.7 illustrated boss silhouette pass. Collision, windups, pulses and phase
# transitions are owned by the unchanged gameplay code above.
func _draw_heart_beast_details()->void:
    var breath:float=sin(_rib_breath)*6
    var flutter:float=sin(_heart_pulse)*3
    var rage:float=1.0 if phase==2 else 0.0
    var blood:Color=Color("e96a86") if phase==1 else Color("ff5c99")
    var ivory:Color=Color("d2b6b2")
    # Broad arched spine and a cage of irregular independently expanding ribs.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-27,-59),Vector2(-10,-78),Vector2(12,-81),
        Vector2(28,-56),Vector2(23,-31),Vector2(-25,-31)]),
        Color("6a354a"))
    for rib in range(5):
        var yy:float=-36+rib*13+breath*.23
        var width:float=23+rib%2*7+breath*.4
        for side in [-1.0,1.0]:
            draw_arc(Vector2(0,yy),width,
                PI*.12 if side>0 else PI*1.11,
                PI*.89 if side>0 else PI*1.88,20,ivory,3.4,true)
            draw_circle(Vector2(side*width*.87,yy+2),2.7,
                Color("9f5669"))
    # Twin bone-spurs curl outward, with muscle fibers pulsing between them.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*17,-57),Vector2(side*38,-96-rage*8),
            Vector2(side*52,-101-rage*11),
            Vector2(side*41,-75),Vector2(side*31,-53)]),
            ivory)
        for muscle in range(4):
            draw_line(Vector2(side*22,-28+muscle*12),
                Vector2(side*(41+breath*.35),-38+muscle*12),
                Color(.91,.36,.49,.67),2.4,true)
    # The exposed heart now has four beating chambers and arterial tendrils.
    var core:Vector2=Vector2(0,-8+sin(_time*2.7)*3)
    var size:float=13+flutter*.65+rage*3
    draw_circle(core,size+5,Color("441e36"))
    for chamber in range(4):
        var a:float=TAU*chamber/4+PI*.25
        var n:Vector2=Vector2.from_angle(a)
        draw_circle(core+n*7,size*.58,blood)
    draw_circle(core,7+flutter*.25,Color("ffc0b4"))
    for vein in range(7):
        var a:float=TAU*vein/7+_time*.13
        var n:Vector2=Vector2.from_angle(a)
        draw_line(core+n*16,core+n*(30+rage*5),
            Color(.96,.33,.53,.66),3,true)
    # A split skull and sniffing nostrils sit over the organ.
    var jaw:float=2+absf(sin(_claw_clock*.65))*5
    draw_colored_polygon(PackedVector2Array([
        Vector2(-16,-48),Vector2(-14,-66),Vector2(-1,-72),
        Vector2(15,-67),Vector2(20,-49),Vector2(11,-34),
        Vector2(-11,-35)]),Color("7a3c55"))
    for eye in [-8.0,8.0]:
        draw_circle(Vector2(eye,-53),4.5,
            Color("ffe1a5") if phase==1 else Color("ffb5d9"))
        draw_circle(Vector2(eye+_facing,-53),1.7,Color("321e30"))
    draw_line(Vector2(-12,-37),Vector2(12,-37+jaw),
        Color("351b2c"),4,true)
    for tooth in range(5):
        var x:float=-10+tooth*5
        draw_line(Vector2(x,-39),Vector2(x+1,-34+jaw),
            ivory,2,true)
    # Phase two unfolds extra barbed ribs during the existing warning.
    if phase==2:
        for barb in range(8):
            var a:float=TAU*barb/8+_time*.33
            var n:Vector2=Vector2.from_angle(a)
            var point:Vector2=core+n*(50+sin(_heart_pulse+barb)*4)
            draw_colored_polygon(PackedVector2Array([
                point+Vector2(-4,-9),point+Vector2(5,-2),
                point+Vector2(0,10)]),Color(.98,.41,.63,.5))
