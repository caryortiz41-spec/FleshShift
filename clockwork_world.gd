extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/clockwork_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## A fractured timeline: enormous rusted gears turn behind a ruined clock city.
const WIDTH:=3700.0
var clock:=0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(6,WIDTH,-230.0,485.0)
    add_child(layer)

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    # Original clock-city painting beneath the animated gears and ground.
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-230))
    for gear in range(20):
        var x:float=100+gear*192.0
        var y:float=115+float(gear%5)*47
        var r:float=54+float(gear%4)*24
        var a:float=clock*(.12 if gear%2 else -.16)
        draw_circle(Vector2(x,y),r+9,Color(.23,.20,.19,.38))
        draw_arc(Vector2(x,y),r,0,TAU,52,Color(.62,.45,.27,.45),10,true)
        draw_circle(Vector2(x,y),r*.6,Color("263340"))
        draw_circle(Vector2(x,y),r*.2,Color(.74,.57,.35,.55))
        for tooth in range(12):
            var angle:float=TAU*float(tooth)/12+a
            draw_line(Vector2(x,y)+Vector2.from_angle(angle)*(r-12),
                Vector2(x,y)+Vector2.from_angle(angle)*(r+17),
                Color(.72,.53,.32,.57),13,true)
    for tower in range(14):
        var x:float=tower*285.0
        draw_rect(Rect2(x,-150,90,450),Color("27313b"))
        draw_rect(Rect2(x+17,-117,57,160),Color("4d473f"))
        draw_circle(Vector2(x+45,44),36,Color("b48b56"))
        draw_circle(Vector2(x+45,44),29,Color("211f25"))
        for hour in range(12):
            var angle:float=TAU*float(hour)/12
            draw_circle(Vector2(x+45,44)+Vector2.from_angle(angle)*23,2,Color("e6c58c"))
        draw_line(Vector2(x+45,44),Vector2(x+45+sin(clock*.18+tower)*21,32),
            Color("e9b97b"),3,true)
    for i in range(140):
        var x:float=fposmod(float(i)*91+clock*float(5+i%4),WIDTH)
        var y:float=fposmod(float(i)*55-clock*float(8+i%7),620)-80
        draw_circle(Vector2(x,y),1+float(i%3),Color(.95,.75,.48,.19))
    draw_rect(Rect2(0,535,WIDTH,240),Color("38302c"))
    draw_line(Vector2.ZERO+Vector2(0,535),Vector2(WIDTH,535),Color("bd9161"),7,true)
    for i in range(90):
        draw_line(Vector2(i*43.0,550),Vector2(i*43.0+13,568),Color(.64,.48,.32,.4),2,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(100,237),"WORLD VII / THE CLOCKWORK WASTELAND",
        HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("f6d9aa"))
    draw_string(ThemeDB.fallback_font,Vector2(100,268),"THE HOUR IS BROKEN. TIME IS NOT.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c7b69e"))
