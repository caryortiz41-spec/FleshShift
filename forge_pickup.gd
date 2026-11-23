extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var clock:=0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(10)
    add_child(aura)

func _process(delta:float)->void:
    clock+=delta
    var hero:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(hero) and hero.global_position.distance_to(global_position)<65:
        hero.unlock_molten()
        queue_free()
    queue_redraw()
func _draw()->void:
    var bob:float=sin(clock*2.7)*6
    draw_circle(Vector2(0,bob),36,Color(1,.55,.24,.22))
    draw_colored_polygon(PackedVector2Array([
        Vector2(0,-34+bob),Vector2(24,-8+bob),Vector2(10,30+bob),
        Vector2(-16,20+bob),Vector2(-24,-9+bob)
    ]),Color("f4934a"))
    draw_circle(Vector2(0,bob),11,Color("fff0a7"))
    draw_string(ThemeDB.fallback_font,Vector2(-77,-59),"MOLTEN CORE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffe1b6"))
