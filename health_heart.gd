extends Control
## Compact percentage heart that visibly drains from top to bottom.
var health: float = 100.0
var max_health: float = 100.0
var _outline: PackedVector2Array

func _ready() -> void:
    custom_minimum_size = Vector2(86, 82)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _outline = PackedVector2Array()
    for i in range(80):
        var a := TAU * float(i) / 80.0
        var x := 16.0 * pow(sin(a), 3.0)
        var y := 13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a)
        _outline.append(Vector2(43.0 + x * 2.0, 39.0 - y * 2.0))

func set_health(current: float, maximum: float) -> void:
    if is_equal_approx(health, current) and is_equal_approx(max_health, maximum):
        return
    health = current
    max_health = maxf(1.0, maximum)
    queue_redraw()

func _draw() -> void:
    if _outline.is_empty():
        return
    var ratio := clampf(health / max_health, 0.0, 1.0)
    draw_colored_polygon(_outline, Color("351b2d"))
    var cutoff := lerpf(68.0, 12.0, ratio)
    var filled := _clip_below(_outline, cutoff)
    if filled.size() >= 3:
        draw_colored_polygon(filled, Color("db304a"))
    # Multilayer metallic rim: dark chrome shadow, midtone silver and bright bevel.
    for i in range(_outline.size()):
        var a := _outline[i]
        var b := _outline[(i + 1) % _outline.size()]
        draw_line(a + Vector2(1.4, 1.6), b + Vector2(1.4, 1.6), Color("242837"), 6.5, true)
        draw_line(a, b, Color("8b9aaa"), 5.0, true)
        var shine := clampf(0.65 - 0.28 * (a.x - 43.0) / 43.0 - 0.14 * (a.y - 40.0) / 42.0, 0.12, 1.0)
        var metal := Color("a3adba").lerp(Color("f5f9ff"), shine)
        draw_line(a, b, metal, 2.3, true)
    # Glints imply a polished silver edge rather than a flat white border.
    draw_line(Vector2(17, 25), Vector2(24, 16), Color(1.0, 1.0, 1.0, 0.92), 2.0, true)
    draw_line(Vector2(65, 18), Vector2(73, 25), Color(0.97, 1.0, 1.0, 0.6), 1.5, true)
    var caption := "%d%%" % roundi(ratio * 100.0)
    var font := ThemeDB.fallback_font
    var size := 19
    var position := Vector2(43.0 - font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0, 47.0)
    draw_string_outline(font, position, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color("170d1a"))
    draw_string(font, position, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)

func _clip_below(poly: PackedVector2Array, cutoff: float) -> PackedVector2Array:
    var result := PackedVector2Array()
    for i in range(poly.size()):
        var a := poly[i]
        var b := poly[(i + 1) % poly.size()]
        var a_inside := a.y >= cutoff
        var b_inside := b.y >= cutoff
        if a_inside:
            result.append(a)
        if a_inside != b_inside:
            var t := (cutoff - a.y) / (b.y - a.y)
            result.append(a.lerp(b, t))
    return result
