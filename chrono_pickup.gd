extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var clock:=0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(6)
    add_child(aura)

func _process(delta:float)->void:
    clock+=delta
    var hero:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(hero) and hero.global_position.distance_to(global_position)<62:
        hero.unlock_chrono()
        queue_free()
    queue_redraw()
func _draw()->void:
    draw_circle(Vector2.ZERO,29+4*sin(clock*3),Color(.9,.7,.34,.22))
    draw_circle(Vector2.ZERO,21,Color("a8834b"))
    draw_circle(Vector2.ZERO,15,Color("2d2933"))
    for i in range(12):
        var a:float=TAU*i/12
        draw_circle(Vector2.from_angle(a)*17,2,Color("f9e9c0"))
    draw_line(Vector2.ZERO,Vector2.from_angle(clock*.5-PI*.5)*13,Color("f6d8a8"),3,true)
    draw_line(Vector2.ZERO,Vector2.from_angle(clock*.12)*8,Color("f6d8a8"),3,true)
    draw_string(ThemeDB.fallback_font,Vector2(-60,-42),"CHRONO RELIC",
        HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f8dfad"))
