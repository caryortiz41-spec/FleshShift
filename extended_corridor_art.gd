extends Node2D
## Atmospheric arches and moving particles for the new long traversal segments.
var span:float=1700.0
var gap_lefts:Array=[440.0,950.0]
var gap_widths:Array=[110.0,110.0]
var region_color:Color=Color("#8192ba")
var biome:String="ruins"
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
    # Biome-specific landmarks vary the rhythm of each 1,700-unit section.
    # These never create hidden collision or block the jump routes.
    _draw_biome_landmarks()
    # Make the extended floors' deliberate gaps unmistakable.
    for i in range(gap_lefts.size()):
        var start:float=gap_lefts[i]
        var width:float=gap_widths[i]
        draw_rect(Rect2(start,531,width,255),Color("#101222"))
        draw_line(Vector2(start-3,531),Vector2(start-3,585),region_color,5)
        draw_line(Vector2(start+width+3,531),Vector2(start+width+3,585),region_color,5)

func _draw_biome_landmarks()->void:
    var ink:Color=region_color.darkened(.48)
    var pale:Color=region_color.lightened(.37)
    for i in range(7):
        var x:float=140.0+float(i)*225.0
        var pulse:float=sin(elapsed*1.5+float(i)*1.3)
        match biome:
            "living","spore":
                var stalk_top:Vector2=Vector2(x,410.0-18.0*pulse)
                draw_line(Vector2(x+12,535),stalk_top,ink,13,true)
                draw_arc(stalk_top,37.0,PI,TAU,24,pale,6,true)
                for bud in range(4):
                    draw_circle(stalk_top+Vector2(-24+bud*16,-7+sin(elapsed+bud)*4),4,region_color)
            "toybox","clockwork":
                draw_circle(Vector2(x,455),32,ink)
                draw_arc(Vector2(x,455),24,0,TAU,28,pale,5,true)
                for spoke in range(8):
                    var dir:Vector2=Vector2.from_angle(TAU*float(spoke)/8.0+elapsed*.20)
                    draw_line(Vector2(x,455)+dir*12,Vector2(x,455)+dir*35,region_color,5,true)
                draw_circle(Vector2(x,455),8,pale)
            "gravity","mirror","void":
                var rise:float=12.0*pulse
                draw_colored_polygon(PackedVector2Array([
                    Vector2(x,405+rise),Vector2(x+33,455+rise),
                    Vector2(x,502+rise),Vector2(x-33,455+rise)]),ink)
                draw_line(Vector2(x,409+rise),Vector2(x+29,454+rise),pale,3,true)
                draw_circle(Vector2(x,455+rise),7,region_color)
            "library":
                draw_rect(Rect2(x-27,407,54,124),ink)
                for book in range(5):
                    var by:float=416+book*22
                    draw_line(Vector2(x-23,by),Vector2(x+24,by),pale,3)
                    draw_rect(Rect2(x-17+book%2*10,by-15,7,13),region_color)
            "sugar":
                draw_circle(Vector2(x,468),34,ink)
                draw_arc(Vector2(x,468),34,PI,TAU,24,pale,8)
                draw_line(Vector2(x,500),Vector2(x,536),pale,7)
                for candy in range(4):
                    var angle:float=TAU*float(candy)/4.0+elapsed*.22
                    draw_circle(Vector2(x,465)+Vector2.from_angle(angle)*19,5,region_color)
            "graveyard":
                draw_rect(Rect2(x-15,462,30,70),ink)
                draw_line(Vector2(x-5,466),Vector2(x-5,430),pale,7)
                draw_line(Vector2(x-22,450),Vector2(x+12,450),pale,5)
                draw_arc(Vector2(x,536),32,PI,TAU,20,ink,5)
            "forge":
                draw_colored_polygon(PackedVector2Array([
                    Vector2(x-27,532),Vector2(x-15,455+pulse*12),
                    Vector2(x+6,487),Vector2(x+19,438-pulse*12),
                    Vector2(x+29,532)]),region_color)
                draw_circle(Vector2(x+6,472+pulse*8),8,pale)
            _:
                draw_line(Vector2(x-24,535),Vector2(x,410),ink,10)
                draw_line(Vector2(x,410),Vector2(x+24,535),pale,4)
