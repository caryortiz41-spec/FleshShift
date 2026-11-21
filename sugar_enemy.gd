extends Node2D
## Smiling gumdrop monsters burst into thorny candy spikes when close.
signal defeated(xp:int)
const TRIGGER_RADIUS:=125.0
const BLAST_RADIUS:=195.0
var health:=78.0
var max_health:=78.0
var clock:=0.0
var triggered:=false
var warning:=0.0
var tint:Color=Color("ff96c0")
var target:CharacterBody2D
func _ready()->void:
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("sugar_enemy")
func _process(delta:float)->void:
    clock+=delta
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if triggered:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _burst()
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<TRIGGER_RADIUS:
        triggered=true
        warning=.85
    queue_redraw()
func _burst()->void:
    if is_instance_valid(target) and target.global_position.distance_to(global_position)<BLAST_RADIUS:
        target.take_damage(22)
    remove_from_group("enemy")
    queue_free()
func take_damage(amount:float)->void:
    health-=amount
    if health<=0:
        defeated.emit(44)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var wobble:float=1+.15*sin(clock*23) if triggered else 1+.06*sin(clock*3)
    draw_circle(Vector2(0,-24),34*wobble,Color(.98,.78,.84,.21))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-38,-12),Vector2(-28,-51),Vector2(0,-70),
        Vector2(29,-51),Vector2(39,-12),Vector2(20,5),Vector2(-20,5)
    ]),tint)
    draw_circle(Vector2(-13,-28),10,Color("fff8e6"))
    draw_circle(Vector2(13,-28),10,Color("fff8e6"))
    draw_circle(Vector2(-11,-27),4,Color("633755"))
    draw_circle(Vector2(15,-27),4,Color("633755"))
    draw_arc(Vector2(0,-13),12,0,PI,20,Color("633755"),4,true)
    for i in range(5):
        draw_circle(Vector2(-27+i*13,0),4,Color("ffeee6"))
    if triggered:
        draw_arc(Vector2(0,-24),48,0,TAU,40,Color("fff6af"),5,true)
        draw_string(ThemeDB.fallback_font,Vector2(-31,-88),"POP!",
            HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("fff5de"))
