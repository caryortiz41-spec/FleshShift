extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var clock:=0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(5)
    add_child(aura)

func _process(delta:float)->void:
    clock+=delta
    var hero:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(hero) and hero.global_position.distance_to(global_position)<63:
        hero.unlock_ink()
        queue_free()
    queue_redraw()
func _draw()->void:
    draw_circle(Vector2.ZERO,28+4*sin(clock*3),Color(.65,.52,1,.2))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-19,-29),Vector2(0,-17),Vector2(20,-30),
        Vector2(23,22),Vector2(0,13),Vector2(-22,22)
    ]),Color("a5a1da"))
    draw_line(Vector2(0,-17),Vector2(0,13),Color("f5e8ff"),3,true)
    draw_circle(Vector2(0,-2),6,Color("322645"))
    draw_string(ThemeDB.fallback_font,Vector2(-54,-45),"INK TOME",
        HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f0e8ff"))
