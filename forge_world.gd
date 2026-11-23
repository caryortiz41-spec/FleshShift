extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/forge_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## Blackened celestial foundry, immense chains and ever-burning crucibles.
const WIDTH:=3900.0
var clock:=0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(10,WIDTH,-245.0,485.0)
    add_child(layer)

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-245))
    for forge in range(13):
        var x:float=70+forge*305.0
        var flicker:float=sin(clock*2.7+forge)*13
        draw_rect(Rect2(x,-160,166,440),Color("251e28"))
        draw_rect(Rect2(x+18,-139,132,315),Color("4b3537"))
        draw_circle(Vector2(x+84,81),75,Color("cc6131"))
        draw_circle(Vector2(x+84,81),52+flicker*.2,Color("f4ac58"))
        draw_circle(Vector2(x+84,81),29,Color("ffe5a1"))
        for chain in range(3):
            var cx:float=x+29+chain*55.0
            for link in range(10):
                draw_arc(Vector2(cx+sin(clock*.4+chain)*5,-190+link*49),13,
                    0,TAU,24,Color(.63,.53,.51,.43),5,true)
        draw_colored_polygon(PackedVector2Array([
            Vector2(x+36,150),Vector2(x+75,106+flicker),
            Vector2(x+109,165),Vector2(x+144,257),Vector2(x+30,257)
        ]),Color(.91,.36,.16,.31))
    for sparks in range(125):
        var x:float=fposmod(float(sparks)*137+clock*(7+sparks%5),WIDTH)
        var y:float=fposmod(float(sparks)*61-clock*(20+sparks%11),760)-110
        draw_circle(Vector2(x,y),2+float(sparks%3),Color(1,.76,.39,.42))
    draw_rect(Rect2(0,535,WIDTH,240),Color("342830"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("ffa254"),8,true)
    for i in range(100):
        var x:float=i*40.0
        draw_line(Vector2(x,540),Vector2(x+18,556),Color(.8,.36,.22,.4),3,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(94,238),"WORLD XI / THE FORGE OF GODS",
        HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("ffead0"))
    draw_string(ThemeDB.fallback_font,Vector2(94,270),"WHERE THE FIRST WEAPONS WERE BORN.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("f8be99"))
