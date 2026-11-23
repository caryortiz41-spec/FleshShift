extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var _clock: float = 0.0
var taken: bool = false
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(1)
    add_child(aura)

func _process(delta: float) -> void:
    _clock += delta
    if not taken:
        var p := get_tree().get_first_node_in_group("player") as Node2D
        if is_instance_valid(p) and p.global_position.distance_to(global_position) < 48.0:
            p.call("unlock_windup")
            taken = true
            queue_free()
    queue_redraw()
func _draw() -> void:
    var bob := sin(_clock*4.0)*6.0
    draw_arc(Vector2(0,bob),28,0,TAU,36,Color("fbce8b"),3.0,true)
    draw_circle(Vector2(0,bob),18,Color("6e435e"))
    draw_line(Vector2(0,-12+bob),Vector2(0,11+bob),Color("e7e7ef"),5)
    draw_line(Vector2(-12,-12+bob),Vector2(12,-12+bob),Color("e7e7ef"),5)
    draw_circle(Vector2(-12,-12+bob),4,Color("ffffff"))
    draw_circle(Vector2(12,-12+bob),4,Color("ffffff"))
    draw_string(ThemeDB.fallback_font,Vector2(-77,54+bob),"WIND-UP WARRIOR",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffe4ae"))
