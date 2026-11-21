extends Node2D
## Pulsating corrosive tissue, telegraphs before it becomes dangerous.
@export var radius: float = 52.0
@export var damage: float = 14.0
var _clock: float = 0.0
var _cooldown: float = 0.0
var _target: Node2D

func _ready() -> void:
    _target = get_tree().get_first_node_in_group("player") as Node2D

func is_active() -> bool:
    return fmod(_clock, 3.5) > 1.5

func _process(delta: float) -> void:
    _clock += delta
    _cooldown = maxf(0.0, _cooldown - delta)
    if is_active() and _cooldown <= 0.0 and is_instance_valid(_target):
        var horizontal := absf(_target.global_position.x - global_position.x)
        var vertical := absf(_target.global_position.y - global_position.y)
        if horizontal < radius and vertical < 49.0:
            _target.call("take_damage", damage)
            _cooldown = 1.0
    queue_redraw()

func _draw() -> void:
    var activated := is_active()
    var shade := Color("ff5975") if activated else Color("60435b")
    var pulse := 1.0 + sin(_clock * 9.0) * 0.09
    _draw_pool_ellipse(Vector2.ZERO, radius * pulse, 10.0, Color(shade, 0.22))
    draw_arc(Vector2.ZERO, radius * pulse, PI, TAU, 35, shade, 4.0, true)
    for i in range(7):
        var px := (float(i) - 3.0) * radius / 3.8
        var height := 16.0 + (1.0 + sin(_clock * 5.0 + i)) * (8.0 if activated else 3.0)
        draw_line(Vector2(px, 0), Vector2(px + sin(_clock * 4.0 + i) * 4.0, -height), shade, 5.0, true)
        draw_circle(Vector2(px, -height), 3.0, Color("ffbfd1") if activated else Color("b48aa2"))

func _draw_pool_ellipse(center: Vector2, width: float, height: float, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(40):
        var angle := TAU * float(i) / 40.0
        points.append(center + Vector2(cos(angle) * width, sin(angle) * height))
    draw_colored_polygon(points, color)
