extends Control
## A full-screen chapter-complete interlude. ESC or Enter returns to exploration.
const CHAPTER_ART=preload("res://chapter_completion_art.gd")
signal closed
var _time: float = 0.0

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    var art:Control=CHAPTER_ART.new()
    art.configure(0)
    add_child(art)
    queue_redraw()

func _process(delta: float) -> void:
    _time += delta
    queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_SPACE]:
            get_viewport().set_input_as_handled()
            closed.emit()

func _draw() -> void:
    var width := size.x
    var height := size.y
    if width < 100 or height < 100:
        width = 1152.0
        height = 648.0
    draw_rect(Rect2(Vector2.ZERO, Vector2(width,height)), Color(0.045,0.035,0.075,0.97))
    # Silver-chrome divider and folding toy silhouettes tease the next biome.
    for i in range(24):
        var x := float(i) * (width / 23.0)
        var y := 410.0 + sin(float(i) * 1.7 + _time * 0.6) * 22.0
        draw_line(Vector2(x,y), Vector2(x + 11.0,y - 40.0 - float(i % 4) * 16.0), Color(0.27,0.17,0.3,0.65), 5.0, true)
    draw_line(Vector2(204,206), Vector2(width-204,206), Color("6d8197"), 5.0, true)
    draw_line(Vector2(204,205), Vector2(width-204,205), Color("eef5ff"), 2.0, true)
    var font := ThemeDB.fallback_font
    _centered("THE LIVING WORLD", 101, 27, Color("c8d5e5"), width, font)
    _centered("WORLD I COMPLETE", 176, 48, Color("f5f9ff"), width, font)
    _centered("THE HEART REGENT HAS FALLEN", 253, 21, Color("ff9cb8"), width, font)
    _centered("A NEW REALITY IS WAITING", 338, 21, Color("e9e3f5"), width, font)
    _centered("WORLD II  /  THE FORGOTTEN TOYBOX", 393, 27, Color("ffd2a1"), width, font)
    _centered("Abandoned playthings. Winding gears. Something still watching.", 431, 16, Color("c6bbd4"), width, font)
    _centered("THE NEXT TRANSFORMATION AWAITS", 502, 15, Color("bac6d6"), width, font)
    _centered("ENTER / ESC  -  ENTER THE FORGOTTEN TOYBOX", 576, 17, Color("ffffff"), width, font)

func _centered(value: String, y: float, font_size: int, color: Color, width: float, font: Font) -> void:
    var text_width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
    var text_at := Vector2((width - text_width) / 2.0, y)
    draw_string_outline(font, text_at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color("171322"))
    draw_string(font, text_at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
