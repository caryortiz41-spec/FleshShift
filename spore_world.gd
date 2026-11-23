extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/spore_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## World IV original procedural background: spores, luminous mycelium, mushrooms.
const WIDTH := 3400.0
var elapsed := 0.0

const GAP_RECTS := [Vector2(1020, 1100), Vector2(2340, 2440)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(3,WIDTH,-180.0,485.0)
    add_child(layer)

func _process(delta: float) -> void:
    elapsed += delta
    queue_redraw()

func _draw() -> void:
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-180))
    # A ribbed fungal canopy far behind the platforms.
    for i in range(42):
        var x := float(i)*91.0
        var height := 85.0+float(i%5)*20.0
        draw_line(Vector2(x,-140),Vector2(x+sin(elapsed*0.25+i)*16.0,height),
            Color(0.32,0.47,0.39,0.24),14,true)
        draw_circle(Vector2(x+sin(elapsed*0.25+i)*16.0,height),31.0+float(i%3)*9.0,
            Color(0.23,0.47,0.31,0.18))
    # Glowing mycelium web crawls through the cavern.
    for i in range(60):
        var x := float(i)*61.0
        var phase := elapsed*0.75+float(i)*0.46
        var pos := Vector2(x,410.0+sin(i*1.3)*38.0)
        draw_line(pos,Vector2(x+120.0,330.0+cos(i)*35.0),
            Color(0.30,0.91,0.64,0.14+0.05*sin(phase)),3,true)
        draw_circle(pos,4.0+sin(phase)*1.5,Color(0.52,1.0,0.71,0.31))
    # Towering background fungi, with undulating luminous gill lines.
    for i in range(23):
        var x := 95.0+float(i)*155.0
        var cap_y := 225.0-float(i%4)*72.0
        var width := 69.0+float(i%3)*22.0
        draw_line(Vector2(x,585),Vector2(x+sin(elapsed*.4+i)*8,cap_y+15),
            Color("334b42"),18,true)
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-width,cap_y+10),Vector2(x-width*.57,cap_y-28),
            Vector2(x,cap_y-45),Vector2(x+width*.55,cap_y-28),
            Vector2(x+width,cap_y+10)
        ]),Color(0.33,0.24+float(i%4)*0.03,0.42,0.72))
        draw_arc(Vector2(x,cap_y+10),width*.82,PI*.15,PI*.85,24,
            Color(0.57,1.0,0.71,0.23),3.0,true)
        for spot in range(4):
            var xx := x+(float(spot)-1.5)*width*.28
            draw_circle(Vector2(xx,cap_y-9.0-float(spot%2)*13.0),4.0,
                Color(0.54,0.98,0.65,0.25))
    # Slow drifting spores in three depth bands.
    for i in range(230):
        var x := fposmod(float(i)*137.0+sin(elapsed*.27+i)*31.0,WIDTH)
        var y := fposmod(float(i)*67.0-elapsed*(13.0+float(i%6)*8.0),730.0)-115.0
        var brightness := 0.17+0.12*sin(elapsed*.9+i)
        draw_circle(Vector2(x,y),1.0+float(i%4)*0.6,
            Color(0.59,1.0,0.62,brightness))
    draw_rect(Rect2(0,535,WIDTH,175),Color("243428"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("7dae5f"),7,true)
    for i in range(80):
        var x := float(i)*44.0
        var glimmer := .25+.1*sin(elapsed*2+i)
        draw_line(Vector2(x,541),Vector2(x+25,560),Color(.27,.72,.38,glimmer),3,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(115,270),"WORLD IV / THE SPORE EMPIRE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,29,Color("b8f2bb"))
    draw_string(ThemeDB.fallback_font,Vector2(118,303),"EVERYTHING THAT BREATHES BECOMES PART OF THE FOREST.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("a5c7ab"))

func draw_mushroom_platform(_rect: Rect2) -> void:
    pass
