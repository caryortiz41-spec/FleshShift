extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
## A glowing fossilized abyssal pearl unlocks World III's aquatic form.
var elapsed: float = 0.0
var taken: bool = false

func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(2)
    add_child(aura)

func _process(delta: float) -> void:
    elapsed += delta
    if not taken:
        var player := get_tree().get_first_node_in_group("player") as Node2D
        if is_instance_valid(player) and player.global_position.distance_to(global_position) < 63.0:
            player.call("unlock_leviathan")
            taken = true
            queue_free()
    queue_redraw()

func _draw() -> void:
    var bob := sin(elapsed*3.2)*7.0
    var center := Vector2(0,bob)
    draw_circle(center,46,Color(0.16,0.82,0.76,0.15))
    draw_arc(center,40.0+sin(elapsed*4.0)*2.0,0,TAU,45,Color("5cfff0"),4.0,true)
    # Fractured nautilus spiral enclosing the glowing abyssal heart.
    for i in range(5):
        var angle := float(i)*TAU/5.0+elapsed*0.25
        draw_arc(center,15.0+float(i)*5.0,angle,angle+PI*1.45,29,Color(0.27,0.96,0.92,0.78),2.5,true)
    draw_circle(center,13,Color("0e4056"))
    draw_circle(center,8.0+sin(elapsed*7.0)*1.0,Color("bbffec"))
    for side in [-1.0,1.0]:
        draw_line(center+Vector2(side*13,-14),center+Vector2(side*34,-34),Color("40cbc7"),4,true)
        draw_line(center+Vector2(side*17,16),center+Vector2(side*35,30),Color("40cbc7"),4,true)
    draw_string_outline(ThemeDB.fallback_font,Vector2(-99,62+bob),"ABYSSAL LEVIATHAN",HORIZONTAL_ALIGNMENT_LEFT,-1,17,4,Color("051b2e"))
    draw_string(ThemeDB.fallback_font,Vector2(-99,62+bob),"ABYSSAL LEVIATHAN",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("bdfff3"))
