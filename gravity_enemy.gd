extends Node2D
## Floating royal sentries fire slow, two-stage orbiting gravity discs.
signal defeated(xp: int)
var health := 76.0
var max_health := 76.0
var center := Vector2.ZERO
var clock := 0.0
var cooldown := 1.8
var warning := 0.0
var aim := Vector2.ZERO
var direction := Vector2.LEFT
var flash := 0.0
var target: CharacterBody2D
var orbit_clock:float=0.0
var inversion_clock:float=0.0
var charging_clock:float=0.0
const DISC = preload("res://gravity_disc.gd")
func _ready() -> void:
    center=position
    add_to_group("enemy")
    add_to_group("gravity_enemy")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta: float) -> void:
    clock+=delta
    orbit_clock+=delta*(9.0 if warning>0 else 3.6)
    inversion_clock+=delta*1.9
    charging_clock+=delta*(14.0 if warning>0 else 5.0)
    position=center+Vector2(sin(clock)*24,sin(clock*1.8)*36)
    flash=maxf(0,flash-delta)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _fire()
    elif is_instance_valid(target) and global_position.distance_to(target.global_position)<510:
        cooldown-=delta
        if cooldown<=0:
            cooldown=3.2
            warning=.95
            aim=target.global_position
    queue_redraw()
func _fire() -> void:
    var disc := Node2D.new()
    disc.set_script(DISC)
    disc.name="GravityDisc"
    get_parent().add_child(disc)
    disc.global_position=global_position
    var diff: Vector2=aim-global_position
    disc.direction=diff.normalized() if diff.length()>1 else Vector2.LEFT
func take_damage(amount: float) -> void:
    health=maxf(0,health-amount)
    flash=.15
    if health<=0:
        defeated.emit(44)
        remove_from_group("enemy")
        remove_from_group("gravity_enemy")
        queue_free()
func _draw() -> void:
    var tint := Color("e9f1ff") if flash>0 else Color("867fd0")
    var inverse:float=sin(inversion_clock)*7
    var compression:float=sin(charging_clock)*4
    # Gravitation distorts the body and draws spectral copies in
    # counter-rotating orbital paths while a disc is charging.
    for echo in range(3):
        var a:float=orbit_clock*(1.0 if echo%2==0 else -1.0)+echo*TAU/3
        var offset:Vector2=Vector2.from_angle(a)*(25+echo*5)
        draw_circle(offset,14+compression*.3,
            Color(.72,.56,1,.09+echo*.018))
    for tether in range(6):
        var a:float=TAU*tether/6+orbit_clock*.65
        draw_line(Vector2.from_angle(a)*14,
            Vector2.from_angle(a+inverse*.018)*(46+compression),
            Color(.83,.73,1,.43),3,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-31-inverse*.4,-22),
        Vector2(0,-50-inverse),
        Vector2(30+inverse*.4,-22),
        Vector2(24,19),Vector2(inverse*.3,39+inverse*.4),
        Vector2(-26,19)
    ]),tint)
    draw_circle(Vector2.ZERO,18,Color("272343"))
    draw_circle(Vector2.ZERO,9,Color("d2b7ff"))
    for a in range(4):
        var angle := clock*1.1+TAU*a/4.0
        draw_circle(Vector2.from_angle(angle)*35,5,Color("e5d9ff"))
    if warning>0:
        draw_line(Vector2.ZERO,to_local(aim),Color(.96,.8,1,.55),3,true)
        draw_arc(Vector2.ZERO,54,0,TAU,46,Color(.95,.69,1,.5),4,true)
    draw_rect(Rect2(-31,-66,62,5),Color("292039"))
    draw_rect(Rect2(-30,-65,60*health/max_health,3),Color("dec4ff"))
