extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
var elapsed := 0.0
var consumed := false
func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(3)
    add_child(aura)

func _process(delta: float) -> void:
    elapsed+=delta
    if consumed:
        return
    var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
    if is_instance_valid(player) and global_position.distance_to(player.global_position)<65:
        consumed=true
        player.unlock_spore()
        queue_free()
    queue_redraw()
func _draw() -> void:
    var pulse := sin(elapsed*5)*4
    draw_circle(Vector2.ZERO,29+pulse,Color(.52,1,.34,.16))
    draw_circle(Vector2.ZERO,16,Color("3e593d"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-21,-3),Vector2(-13,-23),Vector2(0,-31),Vector2(13,-23),Vector2(21,-3)
    ]),Color("a7ed5b"))
    draw_circle(Vector2(0,-8),5,Color("faffb2"))
    draw_string(ThemeDB.fallback_font,Vector2(-66,-49),"SPORE CORE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e5ffbf"))
