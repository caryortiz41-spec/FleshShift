extends Node2D
## Players control ordinary speed; sentries and bolts slow in a visible zone.
var field_rect:=Rect2(1160,230,265,300)
var clock:=0.0
func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    var r:Rect2=Rect2(field_rect.position-global_position,field_rect.size)
    draw_rect(r,Color(.94,.7,.32,.085))
    for i in range(25):
        var x:float=r.position.x+fposmod(i*53.0,r.size.x)
        var y:float=r.position.y+fposmod(i*37.0-clock*9,r.size.y)
        draw_circle(Vector2(x,y),3+float(i%3),Color(.98,.77,.38,.36))
    draw_line(r.position,Vector2(r.end.x,r.position.y),Color(.98,.78,.42,.7),4,true)
    draw_string(ThemeDB.fallback_font,r.position+Vector2(11,30),
        "TIME FRACTURE",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("f7ddae"))
