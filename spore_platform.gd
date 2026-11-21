extends Node2D
var width: float = 180.0
var clock := 0.0
func _process(delta: float) -> void:
    clock += delta
    queue_redraw()
func _draw() -> void:
    draw_rect(Rect2(0,0,width,18),Color("344f37"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-7,4),Vector2(22,-17),Vector2(width-22,-17),
        Vector2(width+7,4),Vector2(width,13),Vector2(0,13)
    ]),Color("855b8c"))
    draw_line(Vector2(0,5),Vector2(width,5),Color("bbf2a3"),4,true)
    for i in range(int(width/30)):
        var x := float(i)*30+18
        draw_circle(Vector2(x,-5),3+sin(clock*2+i),Color("d3f7a7"))
