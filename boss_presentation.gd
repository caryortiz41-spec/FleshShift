extends Control
## Screen-space, asset-free cinematic boss title, docked meter and shatter outro.
signal intro_finished
var state: String = "hidden"
var boss_title: String = "HEART REGENT"
var title_fill: Color = Color("ff779b")
var meter_fill: Color = Color("ff678a")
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
        title_font = 26
    elif state == "hold":
        location = Vector2(CENTER_X, CENTER_Y)
        scale_value = 1.7
        title_font = 26
    elif state == "dock":
        var t := _ease_out(elapsed / DOCK_DURATION)
        location = Vector2(CENTER_X, CENTER_Y).lerp(Vector2(DOCK_X, DOCK_Y), t)
        scale_value = lerpf(1.7, 1.0, t)
        title_font = 26
    # Skew gives the lettering a distinct italicized, aggressive arcade slant.
    var matrix := Transform2D(Vector2(scale_value, 0.0), Vector2(-0.24 * scale_value, scale_value), location)
    draw_set_transform_matrix(matrix)
    var baseline := 18.0 if state == "fight" else 23.0
    var font := ThemeDB.fallback_font
    var title := boss_title
    var origin := Vector2(0.0, baseline)
    # Layered beveled chrome border inspired by the player's silver heart.
    # A deep steel cast shadow gives depth; thick silver beneath narrow bright
    # edges keeps the pink/red letter interiors readable at docked size.
    draw_string_outline(font, origin + Vector2(2.5, 3.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_font, 9, Color("222938"))
    draw_string_outline(font, origin + Vector2(0.3, 0.8), title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_font, 7, Color("617285"))
    draw_string_outline(font, origin, title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_font, 4, Color("c4d0dc"))
    draw_string_outline(font, origin + Vector2(-0.7, -1.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_font, 2, Color("f6fbff"))
    draw_string(font, origin, title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_font, title_fill)
    # Restrained chrome glints track the name as it flies in and docks.
    var glint_alpha := 0.48 + 0.24 * sin(elapsed * 3.8)
    draw_line(Vector2(5.0, -8.0), Vector2(21.0, -8.0), Color(1.0, 1.0, 1.0, glint_alpha), 1.4, true)
    draw_line(Vector2(235.0, 25.0), Vector2(250.0, 25.0), Color(0.91, 0.98, 1.0, glint_alpha * 0.8), 1.2, true)
    draw_set_transform_matrix(Transform2D.IDENTITY)
    if state == "fight":
        var bar := Rect2(Vector2(DOCK_X - 8.0, DOCK_Y - 29.0), Vector2(284.0, 15.0))
        # Matching raised silver bezel around the boss-health meter.
        draw_rect(bar.grow(5.0), Color("202633"))
        draw_rect(bar.grow(3.0), Color("718397"))
        draw_rect(bar.grow(1.0), Color("d4dfe9"))
        draw_rect(bar, Color("452138"))
        draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(hp / max_hp, 0.0, 1.0), bar.size.y)), meter_fill)
        draw_line(bar.position + Vector2(1.0, -2.0), bar.position + Vector2(bar.size.x - 1.0, -2.0), Color("f7fbff"), 2.0, true)
        draw_line(bar.position + Vector2(-2.0, 1.0), bar.position + Vector2(-2.0, bar.size.y - 1.0), Color("e4edf5"), 1.6, true)
        draw_line(bar.end + Vector2(-1.0, 3.0), bar.end + Vector2(-bar.size.x, 3.0), Color("465567"), 2.0, true)
        draw_line(bar.position + Vector2(18.0, -4.0), bar.position + Vector2(34.0, -4.0), Color("ffffff"), 2.0, true)
