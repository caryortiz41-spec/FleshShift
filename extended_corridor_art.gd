extends Node2D
## Atmospheric arches and moving particles for the new long traversal segments.
var span:float=1700.0
var gap_lefts:Array=[440.0,950.0]
var gap_widths:Array=[110.0,110.0]
var region_color:Color=Color("#8192ba")
var elapsed:float=0.0

func _process(delta:float)->void:
    elapsed+=delta
    queue_redraw()

func _draw()->void:
    # Layered backdrop continues beyond the original illustration.
    draw_rect(Rect2(0,-205,span,740),Color(region_color.darkened(.88),.95))
    draw_rect(Rect2(0,535,span,180),Color(region_color.darkened(.65)))
    draw_line(Vector2(0,535),Vector2(span,535),region_color,6,true)
    for i in range(9):
        var x:float=95+float(i)*190
        var high:float=-125+float(i%3)*22
        draw_line(Vector2(x,-170),Vector2(x+sin(elapsed*.7+i)*10,535),Color(region_color,.14),11,true)
        draw_arc(Vector2(x,180),47,PI,TAU,24,Color(region_color,.27),4,true)
        draw_circle(Vector2(x,182),14,Color(region_color,.16))
        for j in range(3):
            var sy:float=high+float(j)*105+sin(elapsed*1.3+i+j)*13
            draw_circle(Vector2(x+float(j)*24,sy),3,Color(region_color,.37))
    # Make the extended floors' deliberate gaps unmistakable.
    for i in range(gap_lefts.size()):
        var start:float=gap_lefts[i]
        var width:float=gap_widths[i]
        draw_rect(Rect2(start,531,width,255),Color("#101222"))
        draw_line(Vector2(start-3,531),Vector2(start-3,585),region_color,5)
        draw_line(Vector2(start+width+3,531),Vector2(start+width+3,585),region_color,5)
