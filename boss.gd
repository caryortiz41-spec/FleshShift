extends CharacterBody2D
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
    if health <= 0.0:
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
    if _pulse_warning > 0.0:
        draw_arc(Vector2.ZERO, 250.0, 0.0, TAU, 60, Color(1.0,0.42,0.77, 0.75), 5.0, true)
    if _pulse_flash > 0.0:
        draw_arc(Vector2.ZERO, 250.0, 0.0, TAU, 60, Color(1.0,0.8,0.95, _pulse_flash / 0.35), 14.0, true)
    # Telegraph is intentionally visible before damage lands.
    if _windup > 0.0:
        draw_arc(Vector2.ZERO,190.0 if phase == 2 else 160.0,0.0,TAU,64,Color(1.0,0.25,0.28,0.75),5.0,true)
        var slam_radius:float=190.0 if phase==2 else 160.0
        draw_line(Vector2(-slam_radius,48),Vector2(slam_radius,48),
            Color(1.0,0.25,0.28,0.8),4.0)
    if _slam_flash > 0.0:
        draw_arc(Vector2.ZERO,190.0 if phase == 2 else 160.0,0.0,TAU,64,Color(1.0,0.58,0.32,_slam_flash/0.35),12.0,true)
    draw_rect(Rect2(-65,-92,130,10),Color("191923"))
    draw_rect(Rect2(-63,-90,126.0*health/max_health,6),heart)
