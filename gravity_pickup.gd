extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var elapsed := 0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(4)
    add_child(aura)

func _process(delta: float)->void:
    elapsed+=delta
    var hero:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(hero) and hero.global_position.distance_to(global_position)<61:
        hero.unlock_gravity()
        queue_free()
    queue_redraw()
func _draw()->void:
    draw_circle(Vector2.ZERO,26+4*sin(elapsed*3),Color(.73,.5,1,.19))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-20,-10),Vector2(0,-32),Vector2(20,-10),
        Vector2(20,13),Vector2(0,23),Vector2(-20,13)
    ]),Color("9b8ad8"))
    draw_circle(Vector2.ZERO,8,Color("fff2fa"))
    draw_string(ThemeDB.fallback_font,Vector2(-66,-48),"GRAVITY CROWN",
        HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ecddff"))
