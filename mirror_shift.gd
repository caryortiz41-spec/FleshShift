extends Node2D
## A region where spectral reflections swap lanes. Visual telegraph first.
var field_rect:=Rect2(1180,270,230,265)
var clock:=0.0
func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    var r:Rect2=field_rect
    draw_rect(r,Color(.37,.73,1,.07))
    draw_line(Vector2(r.position.x,r.position.y),Vector2(r.end.x,r.position.y),
        Color(.64,.93,1,.55),3,true)
    for i in range(10):
        var x:float=r.position.x+float(i)*r.size.x/10
        var y:float=r.position.y+fposmod(clock*26+i*41,r.size.y)
        draw_line(Vector2(x,y),Vector2(x+9,y+15),Color(.66,.93,1,.32),2,true)
    draw_string(ThemeDB.fallback_font,r.position+Vector2(13,31),"REFLECTION FIELD",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("b9efff"))
