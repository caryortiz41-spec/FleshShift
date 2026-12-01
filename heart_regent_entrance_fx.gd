extends Node2D
## World-space, cosmetic Heart Regent awakening: a rupturing organic cradle.
## Separate from the scaled boss so the arena-sized reveal remains legible.
const DURATION:=3.2
const FADE_OUT:=.65
var boss:CharacterBody2D
var elapsed:=0.0

func configure(owner:CharacterBody2D)->void:
    boss=owner
    name="HeartRegentAwakening"
    z_index=-2
    global_position=owner.global_position

func _process(delta:float)->void:
    if not is_instance_valid(boss):
        queue_free()
        return
    # Keep the presentation keyed to the actual entrance rather than a
    # second gameplay timer; retain an unobtrusive .65s aftershock.
    if boss.entrance_playing:
        elapsed=boss.entrance_elapsed
    else:
        # The finish signal may precede the FX node's final update.
        elapsed=maxf(elapsed,boss.entrance_elapsed)+delta
    if elapsed>=DURATION+FADE_OUT:
        queue_free()
        return
    queue_redraw()

func _draw()->void:
    var phase:float=clampf(elapsed/DURATION,0.0,1.0)
    var linger:float=clampf((DURATION+FADE_OUT-elapsed)/FADE_OUT,0.0,1.0)
    var intensity:float=linger if elapsed>DURATION else 1.0
    var swell:float=sin(elapsed*7.3)*.5+.5
    # A subdued, layered blood-light cone points into the opening ceiling.
    for beam in range(4):
        var radius:float=80.0+float(beam)*40.0+phase*33.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(-radius,-30),Vector2(-radius*.38,-510),
            Vector2(radius*.42,-510),Vector2(radius,-30)
        ]),Color(.76,.20,.38,(.024+float(3-beam)*.007)*intensity))
    # Eight unequally phased tendons pull away as the heart beast rises.
    for i in range(8):
        var side:float=-1.0 if i%2==0 else 1.0
        var shift:float=sin(elapsed*2.1+i*1.47)*(9.0+i%3*4.0)
        var root:Vector2=Vector2(side*(34.0+float(i%4)*16.0),95.0)
        var middle:Vector2=Vector2(side*(62.0+float(i%3)*23.0)+shift,-27.0-float(i%3)*24.0)
        var tip:Vector2=Vector2(side*(94.0+float(i%4)*18.0)+shift*1.7,
            -110.0-float(i%3)*48.0-phase*50.0)
        draw_line(root,middle,Color(.50,.16,.31,.38*intensity),
            8.0+float(i%3)*2.0,true)
        draw_line(middle,tip,Color(.83,.33,.48,.30*intensity),3.2,true)
        draw_circle(tip,3.6+2.5*swell,Color(.99,.44,.58,.24*intensity))
    # A three-ring rupture keeps its footprint in world space, independently
    # of the shrinking/growing body sprite and without covering warning art.
    for ring in range(3):
        var radius:float=62.0+ring*47.0+phase*104.0
        var alpha:float=(.32-float(ring)*.07)*intensity*(.72+.28*swell)
        draw_arc(Vector2(0,50),radius,PI*.08,PI*.92,60,
            Color(1,.40,.56,alpha),4.0-float(ring)*.5,true)
    # Spores fall upward as the organ emerges; deterministic phases avoid
    # noisy flicker and do not create a particle-system gameplay dependency.
    for mote in range(27):
        var progress:float=fposmod(float(mote)*.133+elapsed*(.13+mote%4*.021),1.0)
        var x:float=sin(float(mote)*2.41+elapsed*.36)*(65.0+float(mote%5)*21.0)
        var y:float=105.0-progress*340.0
        draw_circle(Vector2(x,y),1.5+float(mote%3)*.55,
            Color(1,.48,.64,(.16+.17*(1.0-progress))*intensity))
