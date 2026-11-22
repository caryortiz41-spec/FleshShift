extends Node2D
## One-shot, noncolliding impact burst in world space. Does not alter damage.
const DURATION:float=.34
var elapsed:float=0.0
var intensity:float=1.0
var radius:float=27.0
var accent:Color=Color("ffe9b2")
var impact_seed:float=0.0
# Visual categories only; the damage remains owned by the target.
const HEAVY_THRESHOLD:float=32.0
const CRUSHING_THRESHOLD:float=70.0
var hit_tier:int=0
var last_damage:float=0.0

static func spawn(source:Node2D, damage:float, size:float=1.0, color:Color=Color("ffe9b2"))->Node2D:
    if not is_instance_valid(source) or not is_instance_valid(source.get_parent()):
        return null
    var effect:Node2D=load("res://combat_impact_fx.gd").new()
    effect.name="HitImpactFX"
    effect.radius=24.0*size
    effect.last_damage=damage
    effect.hit_tier=2 if damage>=CRUSHING_THRESHOLD else (1 if damage>=HEAVY_THRESHOLD else 0)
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
    # Heavy hits shear an angular shock crest. Crushing supers add a second
    # delayed, jagged wave; both are purely visual with no collision nodes.
    if hit_tier>=1:
        var crest_radius:float=extent*(.78+progress*.15)
        var crest_color:Color=Color(accent,.58*fade)
        for slash in range(6):
            var theta:float=TAU*float(slash)/6.0+impact_seed*.6
            var radial:Vector2=Vector2.from_angle(theta)
            var tangent:Vector2=radial.rotated(PI*.5)
            var point:Vector2=radial*crest_radius
            draw_line(point-tangent*(9.0+intensity*4.0),
                point+tangent*(12.0+intensity*6.0)+radial*9.0,
                crest_color,3.0+intensity*.5,true)
    if hit_tier>=2:
        var wave_radius:float=radius*(.48+progress*2.04)
        draw_arc(Vector2.ZERO,wave_radius,0.0,TAU,52,
            Color(1,.97,.87,.50*fade),4.5,true)
        for fracture in range(8):
            var theta:float=TAU*float(fracture)/8.0-impact_seed*.31
            var vector:Vector2=Vector2.from_angle(theta)
            var cross:Vector2=vector.rotated(PI*.5)
            var near:Vector2=vector*(wave_radius*.78)
            var far:Vector2=vector*(wave_radius+15.0)+cross*(8 if fracture%2==0 else -8)
            draw_line(near,far,Color(accent,.68*fade),4.0,true)
