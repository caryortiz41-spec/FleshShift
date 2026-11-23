extends Node2D
const MUTATION_AURA=preload("res://mutation_pickup_aura.gd")
## Living World: collectible mutation node that awards the Parasite form.
var time_alive: float = 0.0
var collected: bool = false

func _ready()->void:
    var aura:Node2D=MUTATION_AURA.new()
    aura.configure(0)
    add_child(aura)

func _process(delta: float) -> void:
    if collected:
        return
    time_alive += delta
    var player := get_tree().get_first_node_in_group("player") as Node2D
    if is_instance_valid(player) and player.global_position.distance_to(global_position) < 55.0:
        if player.has_method("unlock_parasite"):
            player.call("unlock_parasite")
            collected = true
            queue_free()
            return
    queue_redraw()

func _draw() -> void:
    var pulse := 1.0 + 0.12 * sin(time_alive * 4.5)
    var glow := Color("9aff68")
    draw_circle(Vector2.ZERO, 43.0 * pulse, Color(0.45, 1.0, 0.30, 0.13))
    draw_arc(Vector2.ZERO, 30.0 * pulse, 0.0, TAU, 40, glow, 3.0, true)
    for i in range(7):
        var angle := TAU * float(i) / 7.0 + time_alive
        var tip := Vector2.from_angle(angle) * 27.0
        draw_line(Vector2.ZERO, tip, glow, 4.0, true)
        draw_circle(tip, 5.0, Color("e7ff9b"))
    draw_circle(Vector2.ZERO, 11.0 * pulse, Color("d2ff88"))
    draw_string(ThemeDB.fallback_font, Vector2(-85, -52), "PARASITE MUTATION", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("ddffb3"))
