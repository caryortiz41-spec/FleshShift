extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var clock:=0.0
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(7)
    add_child(aura)

func _process(delta:float)->void:
    clock+=delta
    var player:=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(player) and player.global_position.distance_to(global_position)<65:
        player.unlock_mirror()
        queue_free()
    queue_redraw()
func _draw()->void:
    var sway:float=sin(clock*3)*5
    draw_circle(Vector2(0,sway),36,Color(.4,.88,1,.14))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-22,-35+sway),Vector2(0,-49+sway),Vector2(22,-35+sway),
        Vector2(28,20+sway),Vector2(0,34+sway),Vector2(-28,20+sway)
    ]),Color("b4efff"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-11,-28+sway),Vector2(12,-35+sway),Vector2(18,15+sway),
        Vector2(-8,21+sway)
    ]),Color("3c769c"))
    draw_string(ThemeDB.fallback_font,Vector2(-59,-62),"MIRROR HEART",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("dbfaff"))
