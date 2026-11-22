extends Node2D
## Short, non-colliding boss death dissolution, detached from the defeated node.
const DURATION:float=.82
var elapsed:float=0.0
var radius:float=115.0
var accent:Color=Color("d9baff")
var seed:float=0.0

static func spawn(source:Node2D,color:Color,scale_factor:float=1.0)->Node2D:
    if not is_instance_valid(source) or not is_instance_valid(source.get_parent()):
        return null
    var effect:Node2D=load("res://combat_death_fx.gd").new()
    effect.radius=105.0*scale_factor
    effect.accent=color
    effect.seed=fposmod(source.global_position.x*.013+source.global_position.y*.017,TAU)
    effect.z_index=15
    source.get_parent().add_child(effect)
    effect.global_position=source.global_position+Vector2(0,-70.0*scale_factor)
    return effect

func _process(delta:float)->void:
    elapsed+=delta
    if elapsed>=DURATION:
        queue_free()
        return
    queue_redraw()

func _draw()->void:
    var progress:float=clampf(elapsed/DURATION,0,1)
    var vanish:float=pow(1.0-progress,1.5)
    var bloom:float=radius*(.28+progress*1.35)
    # The bright core implodes while colored fragments break away.
    draw_circle(Vector2.ZERO,radius*.2*(1.0-progress),Color(accent,.24*vanish))
    draw_arc(Vector2.ZERO,bloom,0,TAU,56,Color(accent,.72*vanish),4.5,true)
    draw_arc(Vector2.ZERO,bloom*.68,0,TAU,44,Color(1,1,1,.38*vanish),2.0,true)
    for shard in range(18):
        var angle:float=TAU*float(shard)/18.0+seed
        var direction:Vector2=Vector2.from_angle(angle)
        var tangent:Vector2=Vector2(-direction.y,direction.x)
        var distance:float=radius*(.18+progress*(.88+float(shard%4)*.14))
        var pos:Vector2=direction*distance+Vector2(0,-progress*progress*(16.0+float(shard%5)*10.0))
        var size:float=(9.0+float(shard%4)*2.0)*(1.0-.65*progress)
        draw_colored_polygon(PackedVector2Array([
            pos+direction*size,pos-tangent*size*.62,pos-direction*size*.48+tangent*size*.5
        ]),Color(accent,vanish*(.5+float(shard%3)*.17)))
        if shard%3==0:
            draw_line(pos-direction*size*1.6,pos-direction*size*.3,
                Color(1,1,1,.55*vanish),2.2,true)
