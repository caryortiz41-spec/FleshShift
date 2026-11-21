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
const DISC = preload("res://gravity_disc.gd")
func _ready() -> void:
    center=position
    add_to_group("enemy")
    add_to_group("gravity_enemy")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta: float) -> void:
    clock+=delta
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
    draw_colored_polygon(PackedVector2Array([
        Vector2(-31,-22),Vector2(0,-50),Vector2(30,-22),
        Vector2(24,19),Vector2(0,39),Vector2(-26,19)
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
