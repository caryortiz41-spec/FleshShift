extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/void_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## The last realm tears fragments of all previous worlds into the void.
const WIDTH:=3900.0
var clock:=0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(11,WIDTH,-250.0,485.0)
    add_child(layer)

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-250))
    for shard in range(37):
        var x:float=50+shard*111.0
        var y:float=30+sin(clock*.47+shard*.8)*65+float(shard%6)*42
        var r:float=48+float(shard%4)*24
        var tint:Color=[Color("83dbd4"),Color("b8a5eb"),Color("ec9f8a"),Color("c5b183")][shard%4]
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-r,y-20),Vector2(x+5,y-r),Vector2(x+r,y+23),
            Vector2(x-10,y+r)
        ]),Color(tint.r,tint.g,tint.b,.23))
        draw_line(Vector2(x-r,y-20),Vector2(x+r,y+23),Color(tint.r,tint.g,tint.b,.5),3,true)
    for i in range(90):
        var x:float=fposmod(i*119.0+clock*float(7+i%4),WIDTH)
        var y:float=fposmod(i*71.0-clock*float(6+i%7),620)-130
        draw_circle(Vector2(x,y),1.5+float(i%3),Color(.85,.88,1,.32))
    draw_rect(Rect2(0,535,WIDTH,240),Color("232538"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("dba4e7"),7,true)
    for i in range(98):
        var x:float=i*40.0
        draw_line(Vector2(x,540),Vector2(x+17,562),Color(.72,.49,.79,.44),3,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(91,236),"WORLD XII / THE END OF EVERYTHING",
        HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("ebdffd"))
    draw_string(ThemeDB.fallback_font,Vector2(91,269),"EVERY WORLD IS FALLING INTO ONE.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("d4b8f2"))
