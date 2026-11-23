extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/graveyard_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
## A vast necropolis walking on the backs of colossal, articulated skeletons.
const WIDTH:=3900.0
var clock:=0.0
const GAP_RECTS := [Vector2(1060, 1140), Vector2(2400, 2480)]
func _ready()->void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(9,WIDTH,-250.0,485.0)
    add_child(layer)

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-250))
    # World-sized undead carriers move behind all terrain and characters.
    for giant in range(4):
        var center:=Vector2(420+giant*1030.0,170+sin(clock*.33+giant)*28)
        var tilt:float=sin(clock*.24+giant)*11
        var bone:=Color(.55,.59,.54,.35)
        draw_line(center+Vector2(-120,-180),center+Vector2(110,-180+tilt),bone,37,true)
        for rib in range(7):
            var dy:float=-145+rib*34
            draw_arc(center+Vector2(0,dy),120-rib*3,PI*.15,PI*.85,29,bone,9,true)
            draw_arc(center+Vector2(0,dy),120-rib*3,PI*1.15,PI*1.85,29,bone,9,true)
        draw_line(center+Vector2(-72,75),center+Vector2(-130,370+tilt),bone,25,true)
        draw_line(center+Vector2(74,75),center+Vector2(150,380-tilt),bone,25,true)
        draw_circle(center+Vector2(0,-215),91,Color("626860"))
        draw_circle(center+Vector2(-35,-228),26,Color("111c27"))
        draw_circle(center+Vector2(35,-228),26,Color("111c27"))
        draw_colored_polygon(PackedVector2Array([
            center+Vector2(0,-190),center+Vector2(-20,-161),
            center+Vector2(19,-161)
        ]),Color("16212a"))
        for tooth in range(9):
            var x:float=-54+tooth*13
            draw_line(center+Vector2(x,-147),center+Vector2(x,-132),bone,5,true)
    for tomb in range(33):
        var x:float=40+tomb*125.0
        var h:float=45+float(tomb%4)*18
        draw_rect(Rect2(x,535-h,54,h),Color("485660"))
        draw_arc(Vector2(x+27,535-h),27,PI,TAU,25,Color("77877f"),6,true)
        draw_line(Vector2(x+27,535-h+13),Vector2(x+27,535-12),Color("26343e"),4,true)
        draw_line(Vector2(x+12,535-h+29),Vector2(x+42,535-h+29),Color("26343e"),4,true)
    for motes in range(95):
        var x:float=fposmod(motes*137.0+clock*(4+motes%5),WIDTH)
        var y:float=fposmod(motes*73.0-clock*(7+motes%8),630)-140
        draw_circle(Vector2(x,y),2+float(motes%3),Color(.67,.87,.74,.15))
    draw_rect(Rect2(0,535,WIDTH,240),Color("2b333b"))
    draw_line(Vector2(0,535),Vector2(WIDTH,535),Color("a5b5a4"),7,true)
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
    draw_string(ThemeDB.fallback_font,Vector2(89,240),"WORLD X / THE WALKING GRAVEYARD",
        HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("e2e9dd"))
    draw_string(ThemeDB.fallback_font,Vector2(89,273),"THE DEAD HAVE NOT STOPPED WALKING.",
        HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("b8ccc0"))
