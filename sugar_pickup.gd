extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var clock:=0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(8)
    add_child(aura)

func _process(delta:float)->void:
    clock+=delta
    var hero:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(hero) and hero.global_position.distance_to(global_position)<63:
        hero.unlock_glutton()
        queue_free()
    queue_redraw()
func _draw()->void:
    var y:float=sin(clock*3)*6
    draw_circle(Vector2(0,y),35,Color(.98,.64,.78,.2))
    draw_circle(Vector2(0,y),24,Color("ed7bac"))
    draw_circle(Vector2(0,y),15,Color("723f67"))
    for i in range(10):
        var angle:float=TAU*i/10
        draw_circle(Vector2(0,y)+Vector2.from_angle(angle)*20,3,
            Color("fff4c3"))
    draw_string(ThemeDB.fallback_font,Vector2(-75,-51),"GLUTTON CROWN",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffe8ef"))
