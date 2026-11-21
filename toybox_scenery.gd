extends Node2D
## Prototype procedural art: a colossal haunted nursery.
const FLOOR_RECTS = [
    Rect2(0,530,690,160), Rect2(780,530,740,160),
    Rect2(1600,530,1100,160),
    Rect2(360,405,185,20),Rect2(610,333,170,20),
    Rect2(915,412,190,20),Rect2(1210,341,190,20),
    Rect2(1470,440,160,20),Rect2(1840,363,190,20),
    Rect2(2100,424,185,20),Rect2(2380,344,165,20)
]
var clock: float = 0.0

func _process(delta: float) -> void:
    clock += delta
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(0,-210,2700,980),Color("131525"))
    for i in range(22):
        var t := float(i)/22.0
        draw_rect(Rect2(0,-210 + i*46,2700,47),Color("24213a").lerp(Color("64435a"),t))
    # Giant dusty nursery wallpaper with glowing stitched seams.
    for x in range(0,2700,190):
        draw_line(Vector2(x,-160),Vector2(x,530),Color("815a6a"),4)
        for j in range(7):
            var y := -85.0 + float(j)*91.0
            draw_circle(Vector2(x+97,y),12.0,Color("b17c92",0.27))
            draw_circle(Vector2(x+97,y),5.0,Color("e5b1bc",0.24))
    # Animated pendulums, giant buttons, missing-eyed dolls.
    for x in [380.0,1120.0,1960.0,2550.0]:
        var swing := sin(clock*0.65 + x*0.001)*21.0
        draw_line(Vector2(x,-170),Vector2(x+swing,160),Color("aea3ab"),6,true)
        draw_circle(Vector2(x+swing,180),47,Color("c19b88"))
        draw_circle(Vector2(x+swing-16,170),10,Color("251e35"))
        draw_line(Vector2(x+swing+9,166),Vector2(x+swing+24,166),Color("3f2e36"),4)
        draw_arc(Vector2(x+swing,187),19,0.15,PI-0.15,16,Color("713b51"),3)
    for x in range(110,2700,355):
        var yy := 340.0 + sin(clock*0.8 + x)*4.0
        draw_rect(Rect2(x,yy,110,110),Color("7c5663"))
        draw_rect(Rect2(x+6,yy+6,98,98),Color("a77782"))
        draw_string(ThemeDB.fallback_font,Vector2(x+40,yy+75),["A","B","C","D"][int(x/355)%4],HORIZONTAL_ALIGNMENT_LEFT,-1,52,Color("f5d5ab"))
    # Toy train cars follow the floor in the distant background.
    for i in range(7):
        var xx := fposmod(float(i)*125.0 + clock*15.0,2700.0)
        draw_rect(Rect2(xx,475,102,43),Color("6c4861"))
        draw_circle(Vector2(xx+23,521),12,Color("bba6b6"))
        draw_circle(Vector2(xx+81,521),12,Color("bba6b6"))
    for rect in FLOOR_RECTS:
        draw_rect(rect,Color("443146"))
        draw_rect(Rect2(rect.position,Vector2(rect.size.x,12)),Color("b18b77"))
        draw_line(rect.position,Vector2(rect.end.x,rect.position.y),Color("f9c4a3"),3)
        for x in range(int(rect.position.x)+20,int(rect.end.x),55):
            draw_line(Vector2(x,rect.position.y+15),Vector2(x+20,rect.position.y+38),Color("81596c"),3)
    draw_string(ThemeDB.fallback_font,Vector2(67,250),"WORLD II  -  THE FORGOTTEN TOYBOX",HORIZONTAL_ALIGNMENT_LEFT,-1,31,Color("ffdbad"))
