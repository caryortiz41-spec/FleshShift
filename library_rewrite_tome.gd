extends Node2D
## A physical book rewrites blank space into a permanent ink-page platform.
signal rewritten
var bridge_rect := Rect2(1050,525,105,18)
var activated := false
var reveal := 0.0
var clock := 0.0
var _body: StaticBody2D
var _shape: CollisionShape2D
func _ready() -> void:
    _body=StaticBody2D.new()
    _body.name="WrittenPagePlatform"
    _body.position=bridge_rect.get_center()-global_position
    _shape=CollisionShape2D.new()
    var shape:=RectangleShape2D.new()
    shape.size=bridge_rect.size
    _shape.shape=shape
    _shape.disabled=true
    _body.add_child(_shape)
    add_child(_body)
func activate() -> bool:
    if activated:
        return false
    activated=true
    # Defer physics mutation to avoid body-state changes in collision callbacks.
    _shape.set_deferred("disabled",false)
    rewritten.emit()
    queue_redraw()
    return true
func _process(delta:float)->void:
    clock+=delta
    if activated:
        reveal=minf(1.0,reveal+delta*1.8)
    queue_redraw()
func _draw()->void:
    # Book and floating ink plume remain anchored near a safe walkway.
    var pulse:float=.5+.5*sin(clock*3.2)
    draw_circle(Vector2(0,-52),25+3*pulse,
        Color(.7,.57,1,.17))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-30,-47),Vector2(-4,-39),Vector2(0,-49),
        Vector2(5,-39),Vector2(30,-47),Vector2(26,-27),
        Vector2(0,-18),Vector2(-26,-27)
    ]),Color("8a78b0") if activated else Color("554879"))
    draw_line(Vector2(0,-45),Vector2(0,-21),Color("d8c5ff"),3,true)
    draw_circle(Vector2(0,-33),5,Color("faf1ff"))
    for i in range(8):
        var a:float=clock*.8+TAU*float(i)/8.0
        var pos:=Vector2(0,-42)+Vector2.from_angle(a)*36
        draw_circle(pos,2+float(i%3),Color(.78,.68,1,.44))
    # Platform is physically real as soon as the book is activated, but the
    # page ink appears to write itself across the gap for visual feedback.
    var local_rect:=Rect2(bridge_rect.position-global_position,
        Vector2(bridge_rect.size.x*reveal,bridge_rect.size.y))
    if activated:
        draw_rect(local_rect,Color(.32,.27,.50,.94))
        draw_rect(Rect2(local_rect.position,Vector2(local_rect.size.x,5)),
            Color("cfb4f7"))
        for i in range(int(local_rect.size.x/16)):
            var x:float=local_rect.position.x+8+i*16
            draw_line(Vector2(x,local_rect.position.y+7),
                Vector2(x+9,local_rect.position.y+12),
                Color(.83,.72,1,.76),2,true)
    else:
        # Transparent preview: a fair clue that an unwritten span is nearby.
        draw_dashed_line(bridge_rect.position-global_position,
            bridge_rect.position-global_position+Vector2(bridge_rect.size.x,0),
            Color(.85,.73,1,.58),2,12,true)
    draw_string(ThemeDB.fallback_font,Vector2(-48,-91),
        "PAGE WRITTEN" if activated else "UNWRITTEN PAGE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("ddcbfa"))
