extends Node2D
## Visible living lantern; represents one of World IV's saved checkpoints.
var clock := 0.0
var activated := false
func _process(delta: float) -> void:
    clock+=delta
    queue_redraw()
func _draw() -> void:
    var light := Color("c4ff9b") if activated else Color("829e76")
    var pulse := 3.0*sin(clock*(3.4 if activated else 1.4))
    draw_line(Vector2(0,0),Vector2(0,-78),Color("426345"),9.0,true)
    draw_circle(Vector2(0,-86),24.0+pulse,Color(.59,1,.39,.15) if activated else Color(.3,.56,.32,.1))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-39,-78),Vector2(-30,-96),Vector2(-12,-110),
        Vector2(11,-110),Vector2(31,-96),Vector2(39,-78)
    ]),Color("619d51") if activated else Color("41584c"))
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*13,-89),5.0,light)
        draw_line(Vector2(side*10,-60),Vector2(side*26,-50),light,3,true)
    draw_circle(Vector2(0,-55),7.0,light)
    if activated:
        draw_arc(Vector2(0,-87),28.0+pulse,0,TAU,32,Color(.61,1,.54,.6),3,true)
    draw_string(ThemeDB.fallback_font,Vector2(-68,-123),
        "CHECKPOINT SAVED" if activated else "CHECKPOINT",
        HORIZONTAL_ALIGNMENT_LEFT,-1,13,light)
