extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var clock:=0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(9)
    add_child(aura)

func _process(delta:float)->void:
    clock+=delta
    var hero:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(hero) and hero.global_position.distance_to(global_position)<65:
        hero.unlock_bone()
        queue_free()
    queue_redraw()
func _draw()->void:
    var bob:float=sin(clock*2.5)*6
    draw_circle(Vector2(0,bob),34,Color(.64,.95,.76,.17))
    draw_circle(Vector2(0,bob),22,Color("cfdecb"))
    draw_circle(Vector2(-8,-5+bob),7,Color("38584e"))
    draw_circle(Vector2(8,-5+bob),7,Color("38584e"))
    for i in range(4):
        draw_line(Vector2(-12+i*8,12+bob),Vector2(-12+i*8,21+bob),
            Color("3a5648"),3,true)
    draw_string(ThemeDB.fallback_font,Vector2(-73,-49),"BONE HEART",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e2ffe6"))
