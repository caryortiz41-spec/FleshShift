extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/library_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## Twilight library: shelves slide in parallax, sentences drift out of books.
const WIDTH := 3560.0
var clock := 0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(5,WIDTH,-225.0,485.0)
    add_child(layer)

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    # Original illustrated architecture behind moving shelves and gameplay.
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-225))
    for shelf in range(24):
        var x:float=float(shelf)*150+sin(clock*.35+shelf)*10
        draw_rect(Rect2(x,-140,114,570),Color("131d2c"))
        draw_rect(Rect2(x+9,-129,96,550),Color("3c3246"))
        for tier in range(4):
            var y:float=-112+float(tier)*130
            draw_rect(Rect2(x+6,y+95,105,13),Color("796049"))
            for book in range(7):
                var xx:float=x+14+book*13
                var height:float=37+float((book+shelf+tier)%4)*14
                var colors:=[Color("935e79"),Color("5d8099"),Color("a78c63"),Color("7163a3")]
                draw_rect(Rect2(xx,y+94-height,11,height),colors[(book+shelf+tier)%4])
                draw_line(Vector2(xx+3,y+90-height),Vector2(xx+3,y+89),Color(.95,.84,.7,.28),1.2)
        draw_line(Vector2(x+55,430),Vector2(x+55,475),Color("a99cbb"),2,true)
    for i in range(130):
        var x:float=fposmod(float(i)*87+clock*float(5+i%7),WIDTH)
        var y:float=fposmod(float(i)*71-clock*float(13+i%4*4),620)-100
        draw_circle(Vector2(x,y),1.7+float(i%3),Color(.69,.83,1,.20))
    draw_rect(Rect2(0,535,WIDTH,235),Color("292336"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("b69baa"),6,true)
    for i in range(76):
        var x:float=i*48.0
        draw_line(Vector2(x,545),Vector2(x+12,557),Color(.8,.62,.8,.38),2,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(55,240),"WORLD VI / LIBRARY OF LOST REALITIES",
        HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("e5d9f4"))
    draw_string(ThemeDB.fallback_font,Vector2(55,279),"EVERY STORY CAN REWRITE THE WAY FORWARD.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("adbed4"))
