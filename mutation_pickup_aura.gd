extends Node2D
## Cosmetic aura for collectible transformation cores. No collision/input.
const COLORS:=[
    Color("b0ff81"),Color("ffe2aa"),Color("97fff1"),
    Color("b6fa85"),Color("d2baff"),Color("d1d3ff"),
    Color("ffd399"),Color("baf3ff"),Color("ffc5d9"),
    Color("deffe4"),Color("ffb87b"),Color("dab6ff")
]
var kind:int=0
var time:float=0.0
func configure(index:int)->void:
    kind=clampi(index,0,COLORS.size()-1)
    name="MutationAura"
    z_index=-1
    process_mode=Node.PROCESS_MODE_INHERIT
func _process(delta:float)->void:
    time+=delta
    queue_redraw()
func _draw()->void:
    var color:Color=COLORS[kind]
    var pulse:float=.65+.35*sin(time*2.2+float(kind))
    var bob:float=sin(time*3.0)*4.0
    var center:=Vector2(0,bob)
    # A low-opacity halo gives the pickup depth without covering its symbol.
    draw_circle(center,53,Color(color,.055+.018*pulse))
    draw_arc(center,46,0,TAU,52,Color(color,.12+.07*pulse),2,true)
    for i in range(9):
        var a:float=TAU*float(i)/9.0+time*(.28 if kind%2==0 else -.22)
        var radius:float=49.0+sin(time*1.6+float(i)) * 7.0
        var pt:Vector2=center+Vector2.from_angle(a)*radius
        draw_circle(pt,1.8+float(i%3)*.65,Color(color,.32+.23*pulse))
        if i%3==0:
            draw_line(pt,pt+Vector2.from_angle(a)*8,Color(color,.19*pulse),1.5,true)
    # Falling sparks are slow enough to remain visually separate from combat.
    for i in range(5):
        var drift:float=fposmod(time*(7.0+float(i%3)*3.0)+float(i)*31.0,110.0)
        var x:float=sin(float(i)*2.1+time*.45)*39.0
        draw_circle(Vector2(x,53.0-drift),1.5,Color(color,.16+.12*pulse))
