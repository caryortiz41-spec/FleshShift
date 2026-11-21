extends Node2D
## The Living World's beating dimensional doorway. Drawn without external assets.
var enabled: bool = false
var _time: float = 0.0

func _process(delta: float) -> void:
    _time += delta
    queue_redraw()

func _draw() -> void:
    if not enabled:
        # A dormant, obviously sealed organic gateway before boss victory.
        draw_arc(Vector2(0,-62), 51.0, PI * 0.88, TAU + PI * 0.12, 36, Color("59394d"), 10, true)
        draw_line(Vector2(-32,-16), Vector2(31,-105), Color("4a3345"), 6.0, true)
        draw_line(Vector2(28,-18), Vector2(-30,-105), Color("4a3345"), 6.0, true)
        return
    var breathe := sin(_time * 3.3)
    var glow := 0.75 + breathe * 0.14
    # Wide, grounded ellipse built from hand-drawn portal layers.
    draw_circle(Vector2(0,-62), 56.0 + breathe * 2.0, Color(0.44,0.13,0.44,0.30))
    draw_arc(Vector2(0,-62), 52.0 + breathe * 2.0, 0, TAU, 52, Color("bccbe0"), 10, true)
    draw_arc(Vector2(0,-62), 46.0 + breathe * 1.5, 0, TAU, 52, Color("f8faff"), 3, true)
    for ring in range(4):
        var radius := 39.0 - float(ring) * 8.0
        draw_arc(Vector2(0,-62), radius + sin(_time * 2.0 + float(ring)) * 2.0, _time * 0.6 + float(ring), _time * 0.6 + float(ring) + PI * 1.55, 44, Color(0.78,0.48 + 0.08 * float(ring),1.0, glow), 5.0, true)
    for i in range(8):
        var a := float(i) * TAU / 8.0 + _time * 0.8
        var pos := Vector2(0,-62) + Vector2.from_angle(a) * 63.0
        draw_circle(pos, 3.0 + float(i % 3), Color("e7f5ff"))
    draw_string(ThemeDB.fallback_font, Vector2(-68,-139), "WORLD EXIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("f5e9ff"))
    draw_string(ThemeDB.fallback_font, Vector2(-65,27), "E  ENTER", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffffff"))
