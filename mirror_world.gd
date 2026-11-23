extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/mirror_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## Fractured glass halls: reflected versions of distant architecture drift apart.
const WIDTH := 3750.0
var clock:=0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(7,WIDTH,-245.0,485.0)
    add_child(layer)

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    # Original painted hall beneath animated shifting reflections.
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-245))
    # Tall imperfect mirrors: duplicated horizons move in opposite directions.
    for i in range(24):
        var x:float=45+i*165.0
        var sway:float=sin(clock*.4+i*.73)*14
        var top:float=-155+float(i%3)*24
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-58,top),Vector2(x+47,top-19),Vector2(x+57+sway,456),
            Vector2(x-66+sway,446)
        ]),Color("1e3244"))
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-47,top+9),Vector2(x+33,top),
            Vector2(x+44+sway,428),Vector2(x-51+sway,420)
        ]),Color(.37,.69,.83,.22))
        for shard in range(3):
            var yy:float=top+80+float(shard)*125
            draw_line(Vector2(x-36,yy),Vector2(x+22+sway,yy-28),
                Color(.78,.94,1,.28),2,true)
            draw_line(Vector2(x+22+sway,yy-28),Vector2(x+9+sway,yy+37),
                Color(.74,.89,1,.18),2,true)
    for i in range(105):
        var x:float=fposmod(float(i)*127+clock*(5+float(i%4)),WIDTH)
        var y:float=fposmod(float(i)*59-clock*float(7+i%6),650)-100
        draw_line(Vector2(x,y),Vector2(x+3,y-11),Color(.72,.91,1,.22),2,true)
    draw_rect(Rect2(0,535,WIDTH,240),Color("263449"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("a7def0"),7,true)
    for i in range(90):
        var x:float=float(i)*43
        draw_line(Vector2(x,548),Vector2(x+20,568),Color(.59,.78,.89,.4),2,true)
    # Exact collision gaps: render dangerous pits as open space rather
    # than painting an apparently safe, uninterrupted ground strip.
    for span in GAP_RECTS:
        var left:float=span.x
        var right:float=span.y
        draw_rect(Rect2(left,531,right-left,310),Color("101321"))
        draw_line(Vector2(left-3,531),Vector2(left-3,597),
            Color("ffd3aa"),5,true)
        draw_line(Vector2(right+3,531),Vector2(right+3,597),
            Color("ffd3aa"),5,true)
        for stripe in range(3):
            var depth:float=550+stripe*30
            draw_line(Vector2(left+7,depth),Vector2(right-7,depth+11),
                Color(.63,.39,.45,.16),2,true)
    draw_string(ThemeDB.fallback_font,Vector2(93,242),"WORLD VIII / THE MIRROR DIMENSION",
        HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("d8f7ff"))
    draw_string(ThemeDB.fallback_font,Vector2(93,273),"NOT EVERYTHING THAT FOLLOWS YOU IS YOUR REFLECTION.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("a4d4e7"))
