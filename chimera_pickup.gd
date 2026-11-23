extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var clock:=0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(11)
    add_child(aura)

func _process(delta:float)->void:
    clock+=delta
    var player:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(player) and player.global_position.distance_to(global_position)<66:
        player.unlock_chimera()
        queue_free()
    queue_redraw()
func _draw()->void:
    var bob:float=sin(clock*3)*6
    draw_circle(Vector2(0,bob),37,Color(.79,.59,.98,.22))
    for i in range(8):
        var a:float=TAU*i/8+clock*.4
        var point:=Vector2(0,bob)+Vector2.from_angle(a)*22
        draw_circle(point,8,[Color("ffbf8b"),Color("7cebd7"),Color("cdb2fa")][i%3])
    draw_circle(Vector2(0,bob),14,Color("f2e5ff"))
    draw_string(ThemeDB.fallback_font,Vector2(-82,-54),"CHIMERA SEED",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("efe0ff"))
