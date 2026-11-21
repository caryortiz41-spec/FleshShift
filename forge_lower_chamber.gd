extends Node2D
## The sealed underforge is revealed when the main arena floor breaks.
const ROOM := Rect2(3140,735,755,625)
var clock:=0.0
func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    draw_rect(ROOM,Color("140e18"))
    # Black pillars and an underground river of magma.
    for column in range(9):
        var x:float=3158+column*90
        draw_rect(Rect2(x,750,32,490),Color("292028"))
        draw_line(Vector2(x,765),Vector2(x+14,1160),Color(.95,.45,.21,.2),4,true)
    for i in range(15):
        var x:float=3140+i*52.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(x,1330),Vector2(x+25,1295+sin(clock*2+i)*9),
            Vector2(x+48,1330)
        ]),Color("f78036"))
    draw_rect(Rect2(3140,1332,755,32),Color("b14c2c"))
    draw_line(Vector2(3140,1293),Vector2(3895,1293),Color("e99a5e"),7,true)
    draw_string(ThemeDB.fallback_font,Vector2(3235,960),
        "THE HEART OF THE FORGE",HORIZONTAL_ALIGNMENT_LEFT,-1,26,
        Color("e9ab80"))
    draw_string(ThemeDB.fallback_font,Vector2(3235,991),
        "THE FIRE BELOW HAS AWAKENED",HORIZONTAL_ALIGNMENT_LEFT,-1,15,
        Color("aa6f5d"))
