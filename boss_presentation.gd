extends Control
## Screen-space, asset-free cinematic boss title, docked meter and shatter outro.
signal intro_finished
var state: String = "hidden"
var elapsed: float = 0.0
var hp: float = 420.0
var max_hp: float = 420.0
var _pieces: Array[Dictionary] = []
const INTRO_DURATION := 1.05
const CENTER_HOLD := 0.72
const DOCK_DURATION := 0.85
const DOCK_X := 806.0
const DOCK_Y := 80.0
const CENTER_X := 352.0
const CENTER_Y := 295.0

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    visible = false

func reset_presentation() -> void:
    state = "hidden"
    elapsed = 0.0
    visible = false
    _pieces.clear()

func start_intro() -> void:
    if state != "hidden":
        return
    state = "intro"
    elapsed = 0.0
    visible = true
    queue_redraw()

func set_boss_health(value: float, maximum: float) -> void:
    hp = maxf(value, 0.0)
    max_hp = maxf(maximum, 1.0)

func explode() -> void:
    if state == "hidden" or state == "explode":
        return
    state = "explode"
    elapsed = 0.0
    _pieces.clear()
    for i in range(34):
        var angle := float(i) * 2.39996
        var speed := 160.0 + float(i % 6) * 54.0
        _pieces.append({
            "origin": Vector2(DOCK_X + float(i % 11) * 19.0 - 7.0, DOCK_Y + float(i / 11) * 17.0),
            "velocity": Vector2.from_angle(angle) * speed,
            "size": 3.0 + float(i % 5) * 2.3
        })

func _process(delta: float) -> void:
    if state == "hidden":
        return
    elapsed += delta
    match state:
        "intro":
            if elapsed >= INTRO_DURATION:
                state = "hold"
                elapsed = 0.0
        "hold":
            if elapsed >= CENTER_HOLD:
                state = "dock"
                elapsed = 0.0
        "dock":
            if elapsed >= DOCK_DURATION:
                state = "fight"
                elapsed = 0.0
                intro_finished.emit()
        "explode":
            if elapsed >= 1.15:
                state = "hidden"
                visible = false
    queue_redraw()

func _ease_out(t: float) -> float:
    return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)

func _draw() -> void:
    if state == "hidden":
        return
    if state == "explode":
        for fragment in _pieces:
            var t := elapsed
            var origin: Vector2 = fragment["origin"]
            var velocity: Vector2 = fragment["velocity"]
            var size: float = fragment["size"]
            var location := origin + velocity * t + Vector2(0.0, 175.0 * t * t)
            draw_rect(Rect2(location, Vector2(size, size * 0.7)), Color(1.0, 0.39 + float(int(size) % 4) * 0.1, 0.55, 1.0 - clampf(t / 1.15, 0.0, 1.0)))
        draw_arc(Vector2(922, 89), elapsed * 175.0 + 10.0, 0.0, TAU, 44, Color(1.0, 0.48, 0.59, 1.0 - clampf(elapsed, 0.0, 1.0)), 6.0, true)
        return
    var location := Vector2(DOCK_X, DOCK_Y)
    var scale_value := 1.0
    var title_font := 26
    if state == "intro":
        location = Vector2(lerpf(-660.0, CENTER_X, _ease_out(elapsed / INTRO_DURATION)), CENTER_Y)
        scale_value = 1.7
        title_font = 38
    elif state == "hold":
        location = Vector2(CENTER_X, CENTER_Y)
        scale_value = 1.7
        title_font = 38
    elif state == "dock":
        var t := _ease_out(elapsed / DOCK_DURATION)
        location = Vector2(CENTER_X, CENTER_Y).lerp(Vector2(DOCK_X, DOCK_Y), t)
        scale_value = lerpf(1.7, 1.0, t)
        title_font = 38
    # Skew gives the lettering a distinct italicized, aggressive arcade slant.
    var matrix := Transform2D(Vector2(scale_value, 0.0), Vector2(-0.24 * scale_value, scale_value), location)
    draw_set_transform_matrix(matrix)
    var baseline := 18.0 if state == "fight" else 23.0
    var text_color := Color("ff779b")
    draw_string(ThemeDB.fallback_font, Vector2(3.0, baseline + 3.0), "HEART REGENT", HORIZONTAL_ALIGNMENT_LEFT, -1, title_font, Color("3b071f"))
    draw_string(ThemeDB.fallback_font, Vector2.ZERO + Vector2(0.0, baseline), "HEART REGENT", HORIZONTAL_ALIGNMENT_LEFT, -1, title_font, text_color)
    draw_set_transform_matrix(Transform2D.IDENTITY)
    if state == "fight":
        var bar := Rect2(Vector2(DOCK_X - 8.0, DOCK_Y - 29.0), Vector2(284.0, 15.0))
        draw_rect(bar.grow(3.0), Color("200b20"))
        draw_rect(bar, Color("452138"))
        draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(hp / max_hp, 0.0, 1.0), bar.size.y)), Color("ff678a"))
        draw_rect(bar, Color("f7bfd0", 0.0), false, 2.0)
        draw_line(bar.position, bar.position + Vector2(bar.size.x, 0.0), Color("ffe5e9"), 2.0)
