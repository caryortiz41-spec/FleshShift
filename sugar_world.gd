extends Node2D
## A candy-colored paradise whose sweets conceal teeth and bruised flesh.
const WIDTH:=3750.0
var clock:=0.0
func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    draw_rect(Rect2(0,-250,WIDTH,1100),Color("5c315c"))
    for band in range(16):
        var y:float=-245+band*65
        draw_rect(Rect2(0,y,WIDTH,66),Color("b969aa").lerp(Color("fdbead"),float(band)/16))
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
    draw_string(ThemeDB.fallback_font,Vector2(92,240),"WORLD IX / THE SUGAR APOCALYPSE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("fff4e8"))
    draw_string(ThemeDB.fallback_font,Vector2(92,275),"EVERYTHING IS SWEET. NOTHING IS SAFE.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffe2ec"))
