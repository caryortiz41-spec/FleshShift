extends Control
## Shared visual language for the opening gag and proximity Ink Bomb enemies.
## Screen-space splatter stays attached to the camera, then runs downward.
signal cleared
const DURATION := 2.05
var age := 0.0
var active := false
var strength := 1.0
func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    visible=false
func splash(power:float=1.0) -> void:
    strength=clampf(power,.65,1.0)
    age=0.0
    active=true
    visible=true
    queue_redraw()
func _process(delta:float) -> void:
    if not active:
        return
    age+=delta
    if age>=DURATION:
        active=false
        visible=false
        cleared.emit()
        return
    queue_redraw()
func _draw() -> void:
    if not active:
        return
    var size:=get_viewport_rect().size
    if size.x<=0 or size.y<=0:
        return
    # A brief rich splat, then viscous ink drips down the glass and vanishes.
    var fade:float=1.0-smoothstep(1.0,DURATION,age)
    var spread:float=clampf(age/.18,0,1)
    var flow:float=maxf(0,age-.35)
    var c:=Color(.055,.046,.105,.85*strength*fade)
    var secondary:=Color(.23,.15,.33,.74*strength*fade)
    # Islands of dark ink obscure a significant but never total screen area;
    # the hero and scenery remain partially visible through the gaps.
    for i in range(9):
        var nx:float=fposmod(float(i)*.317+.13,1.0)
        var ny:float=fposmod(float(i)*.427+.17,1.0)
        var origin:=Vector2(size.x*nx,size.y*ny)
        var radius:float=(.074+float(i%4)*.018)*size.x*spread
        var drip:float=flow*size.y*(.12+float(i%4)*.08)
        var pos:=origin+Vector2(0,drip)
        draw_circle(pos,radius,c)
        draw_circle(pos+Vector2(radius*.2,-radius*.24),radius*.65,secondary)
        for j in range(3):
            var drop:=pos+Vector2((float(j)-1)*radius*.54,radius*.44+flow*size.y*(.18+float(j)*.06))
            draw_line(pos+Vector2((float(j)-1)*radius*.54,radius*.15),
                drop,Color(.09,.065,.15,.69*strength*fade),
                maxf(4,radius*(.15-float(j)*.024)),true)
            draw_circle(drop,maxf(5,radius*.07),c)
    # A cluster of little drops covers corners while leaving escape sightlines.
    for i in range(28):
        var x:float=fposmod(float(i)*.391+.09,1)*size.x
        var y:float=fposmod(float(i)*.269+.11,1)*size.y
        var drift:float=flow*size.y*(.17+float(i%4)*.045)
        draw_circle(Vector2(x,y+drift),(.006+float(i%3)*.003)*size.x*spread,
            Color(.13,.09,.21,.8*strength*fade))
