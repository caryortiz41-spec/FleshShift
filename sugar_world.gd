extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/sugar_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## A candy-colored paradise whose sweets conceal teeth and bruised flesh.
const WIDTH:=3750.0
var clock:=0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(8,WIDTH,-250.0,485.0)
    add_child(layer)

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    # False-sweet painted candy city under active predatory sweets.
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-250))
    for i in range(24):
        var x:float=70+i*165.0
        var y:float=190+sin(float(i)*.7)*42
        var sway:float=sin(clock*.42+i)*12
        draw_line(Vector2(x,y+105),Vector2(x+sway,y-25),Color("eed0ad"),12,true)
        for ring in range(5):
            draw_arc(Vector2(x+sway,y-35),38+ring*7,clock*.13+ring*.25,
                clock*.13+TAU-ring*.25,55,
                [Color("ff7fc5"),Color("ffe5a4"),Color("a6e9df")][ring%3],7,true)
        draw_circle(Vector2(x+sway,y-35),15,Color("6c3153"))
        # The happy lollipops have disturbing eyes behind their sugar shells.
        draw_circle(Vector2(x-9+sway,y-38),4,Color("fff5ef"))
        draw_circle(Vector2(x+9+sway,y-38),4,Color("fff5ef"))
        draw_circle(Vector2(x-9+sway,y-38),2,Color("482d48"))
        draw_circle(Vector2(x+9+sway,y-38),2,Color("482d48"))
    for i in range(90):
        var x:float=fposmod(float(i)*127+clock*(6+i%4),WIDTH)
        var y:float=fposmod(float(i)*67-clock*(8+i%5),720)-140
        draw_circle(Vector2(x,y),2+float(i%3),Color(.98,.83,.90,.25))
    draw_rect(Rect2(0,535,WIDTH,245),Color("7a3f65"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("ffb6d3"),9,true)
    for i in range(95):
        var x:float=i*41.0
        draw_line(Vector2(x,545),Vector2(x+13,572),Color(.98,.7,.75,.44),4,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(92,240),"WORLD IX / THE SUGAR APOCALYPSE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("fff4e8"))
    draw_string(ThemeDB.fallback_font,Vector2(92,275),"EVERYTHING IS SWEET. NOTHING IS SAFE.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffe2ec"))
