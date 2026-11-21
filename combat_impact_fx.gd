extends Node2D
## One-shot, noncolliding impact burst in world space. Does not alter damage.
const DURATION:float=.34
var elapsed:float=0.0
var intensity:float=1.0
var radius:float=27.0
var accent:Color=Color("ffe9b2")
var impact_seed:float=0.0

static func spawn(source:Node2D, damage:float, size:float=1.0, color:Color=Color("ffe9b2"))->Node2D:
    if not is_instance_valid(source) or not is_instance_valid(source.get_parent()):
        return null
    var effect:Node2D=load("res://combat_impact_fx.gd").new()
    effect.name="HitImpactFX"
    effect.radius=24.0*size
    effect.intensity=clampf(damage/40.0,.35,1.6)
    effect.accent=color
    effect.impact_seed=float(Time.get_ticks_msec()%2000)*.003
    effect.z_index=12
    source.get_parent().add_child(effect)
    effect.global_position=source.global_position
    return effect

func _process(delta:float)->void:
    elapsed+=delta
    if elapsed>=DURATION:
        queue_free()
        return
    queue_redraw()

func _draw()->void:
    var progress:float=clampf(elapsed/DURATION,0.0,1.0)
    var fade:float=(1.0-progress)*(1.0-progress)
    var extent:float=radius*(.7+progress*1.5)
    # An outward shock ring, visible even when the defeated sprite despawns.
    draw_arc(Vector2.ZERO,extent,0,TAU,48,Color(accent,fade*.71),3.3,true)
    draw_arc(Vector2.ZERO,extent*.59,0,TAU,36,
        Color(.99,.99,1,fade*.44),2,true)
    # Radiating impact fractures are deterministic per spawned effect.
    for shard in range(11):
        var angle:float=TAU*float(shard)/11+impact_seed
        var vector:Vector2=Vector2.from_angle(angle)
        var start:Vector2=vector*(radius*.25+extent*.58)
        var finish:Vector2=start+vector*(9+intensity*12+progress*8)
        draw_line(start,finish,Color(accent,fade*.77),2.4,true)
        if shard%2==0:
            var point:Vector2=vector*(extent+8*progress)
            draw_colored_polygon(PackedVector2Array([
                point+Vector2(-3,-5),point+Vector2(6,-2),
                point+Vector2(0,8)]),Color(accent,fade*.49))
    draw_circle(Vector2.ZERO,(6+intensity*6)*(1-progress),Color(1,.97,.89,fade*.42))
