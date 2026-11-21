extends Node2D
## A levitating inverted royal checkpoint emblem.
var activated := false
var clock := 0.0
func _process(delta: float) -> void:
    clock+=delta
    queue_redraw()
func _draw() -> void:
    var float_y := sin(clock*2)*6
    var light := Color("f4d8ff") if activated else Color("9589ba")
    draw_line(Vector2(0,0),Vector2(0,-51),Color("544d7a"),6,true)
    for side in [-1.0,1.0]:
        draw_line(Vector2(side*23,3),Vector2(side*10,-52),Color("716891"),5,true)
        draw_line(Vector2(side*12,-72+float_y),Vector2(side*26,-89+float_y),light,4,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-35,-79+float_y),Vector2(-22,-102+float_y),
        Vector2(0,-93+float_y),Vector2(22,-102+float_y),
        Vector2(35,-79+float_y),Vector2(0,-61+float_y)
    ]),Color("b2a1d8") if activated else Color("645d84"))
    draw_circle(Vector2(0,-82+float_y),9,Color("fbe6ff") if activated else Color("80759b"))
    if activated:
        draw_arc(Vector2(0,-82+float_y),42,0,TAU,48,Color(.86,.7,1,.55),3,true)
        for i in range(6):
            var a := clock*.7+TAU*float(i)/6
            draw_circle(Vector2(0,-82+float_y)+Vector2.from_angle(a)*46,3,light)
    draw_string(ThemeDB.fallback_font,Vector2(-75,-128+float_y),
        "CHECKPOINT SAVED" if activated else "CHECKPOINT",
        HORIZONTAL_ALIGNMENT_LEFT,-1,13,light)
