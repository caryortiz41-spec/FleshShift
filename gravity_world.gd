extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/gravity_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## An upside-down royal city where architecture hangs over broken sky.
const WIDTH := 3500.0
var clock := 0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(4,WIDTH,-240.0,485.0)
    add_child(layer)

func _process(delta: float) -> void:
    clock+=delta
    queue_redraw()
func _draw() -> void:
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-240))
    # Ceiling is a glowing, upside-down boulevard in impossible perspective.
    for i in range(26):
        var x := float(i)*140.0
        var roof_y := -155.0+sin(float(i)*1.1)*24.0
        var sway := sin(clock*.35+i)*8.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-65,-240),Vector2(x+66,-240),
            Vector2(x+45+sway,roof_y),Vector2(x-42+sway,roof_y)
        ]),Color("595481"))
        draw_rect(Rect2(x-24+sway,roof_y,48,55),Color("39365d"))
        for j in range(2):
            draw_rect(Rect2(x-14+sway+j*20,roof_y+9,11,17),Color("c1a7e7"))
        draw_line(Vector2(x+sway,roof_y+54),Vector2(x+sway,roof_y+96),Color("867ab8"),4,true)
    # Tall inverted spires and slowly orbiting floating fragments.
    for i in range(23):
        var x := 35.0+float(i)*155.0
        var y := 105.0+float(i%4)*47.0+sin(clock*.55+i)*7.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-26,y-55),Vector2(x+24,y-55),
            Vector2(x+36,y),Vector2(x,y+90),Vector2(x-35,y)
        ]),Color(0.62,.55,.79,.29))
        draw_circle(Vector2(x,y+11),4,Color(.96,.86,1,.35))
    for i in range(150):
        var x := fposmod(float(i)*97.0+sin(clock*.35+i)*22,WIDTH)
        var y := fposmod(float(i)*53.0-clock*(9+float(i%6)*4),780.0)-160
        draw_circle(Vector2(x,y),1.4+float(i%3)*.7,Color(.73,.78,1,.2))
    draw_rect(Rect2(0,535,WIDTH,250),Color("26233e"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("aca3dc"),7,true)
    for i in range(76):
        var x := float(i)*47.0
        draw_line(Vector2(x,543),Vector2(x+17,567),Color(.55,.52,.73,.55),3,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(85,262),"WORLD V / THE UPSIDE-DOWN KINGDOM",
        HORIZONTAL_ALIGNMENT_LEFT,-1,28,Color("e9d9ff"))
    draw_string(ThemeDB.fallback_font,Vector2(88,297),"THE CROWN IS BELOW. THE STREETS ARE ABOVE.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c1b7dd"))
