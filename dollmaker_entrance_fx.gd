extends Node2D
## Arena-fixed haunted marionette theatre during Dollmaker's 3.5s descent.
## Cosmetic only; never adds hitboxes, lights or attack targets.
const DURATION:float=3.5
const AFTERGLOW:float=.65
var boss:CharacterBody2D
var elapsed:float=0.0

func configure(owner:CharacterBody2D)->void:
    boss=owner
    name="DollmakerCurtainReveal"
    z_index=-2
    global_position=owner.get_parent().to_global(owner._home_position)

func _process(delta:float)->void:
    if not is_instance_valid(boss):
        queue_free()
        return
    if boss.entrance_playing:
        elapsed=boss.entrance_elapsed
    else:
        elapsed=maxf(elapsed,boss.entrance_elapsed)+delta
    if elapsed>=DURATION+AFTERGLOW:
        queue_free()
        return
    queue_redraw()

func _draw()->void:
    var phase:float=clampf(elapsed/DURATION,0.0,1.0)
    var fade:float=clampf((DURATION+AFTERGLOW-elapsed)/AFTERGLOW,0.0,1.0) if elapsed>DURATION else 1.0
    var pulse:float=.75+.25*sin(elapsed*5.7)
    # Two immense embroidered theatrical curtains open unevenly.
    for side in [-1.0,1.0]:
        var open:float=phase*93.0+sin(elapsed*1.8+side)*9.0
        var close_x:float=side*(46+open)
        var far_x:float=side*(260+open*.4)
        draw_colored_polygon(PackedVector2Array([
            Vector2(close_x,-525),Vector2(far_x,-525),
            Vector2(far_x+side*25,88),Vector2(close_x+side*12,79)
        ]),Color(.16,.055,.22,.37*fade))
        for pleat in range(5):
            var x:float=lerpf(close_x,far_x,float(pleat)/4.0)
            draw_line(Vector2(x,-520),Vector2(x+side*(10+pleat%2*7),67),
                Color(.75,.42,.69,.16*fade),3.0,true)
        # Stitching curls into crooked filigree instead of straight bars.
        for seam in range(5):
            var yy:float=-442.0+seam*109.0
            draw_arc(Vector2(close_x+side*38,yy),28.0,PI*.12,PI*.86,
                28,Color(.96,.63,.80,.24*fade),2.5,true)
    # Giant puppet hand silhouette pulls nine strings over the descending boss.
    var finger_span:float=130.0+phase*38.0
    for finger in range(9):
        var off:float=float(finger-4)*23.0
        var root:Vector2=Vector2(off*.85,-535)
        var tip:Vector2=Vector2(off+sin(elapsed*2.7+finger*.63)*9.0,-115+phase*100)
        draw_line(root,tip,Color(.88,.65,.93,.15*fade),1.6+finger%3*.5,true)
        draw_circle(tip,3.0,Color(.99,.72,.96,.26*fade))
    draw_arc(Vector2(0,-500),finger_span,PI*.11,PI*.90,54,
        Color(.42,.20,.45,.30*fade),13.0,true)
    # The shattered porcelain halo expands during the final landing.
    for shard in range(13):
        var angle:float=TAU*float(shard)/13.0+elapsed*.28
        var direction:Vector2=Vector2.from_angle(angle)
        var radius:float=68.0+phase*124.0+shard%3*13.0
        var center:Vector2=Vector2(0,-22)+direction*radius
        var tangent:Vector2=direction.rotated(PI*.5)
        draw_colored_polygon(PackedVector2Array([
            center+direction*17,center+tangent*7,center-tangent*6
        ]),Color(.96,.73,.87,(.16+.12*pulse)*fade))
    for mote in range(35):
        var progress:float=fposmod(float(mote)*.141+elapsed*(.09+mote%4*.023),1.0)
        var xx:float=sin(mote*2.11+elapsed*.42)*(88.0+mote%5*31.0)
        var yy:float=64.0-progress*460.0
        draw_circle(Vector2(xx,yy),1.3+mote%3*.6,
            Color(.98,.73,1.0,(.08+.18*(1.0-progress))*fade))
