extends Node2D
## Phoenix basic: three scorching feather darts, angled vertically for air play.
## One hit per dart; a struck target receives two delayed burn ticks.
const FEATHER_SPEED:=650.0
const INITIAL_DAMAGE:=12.0
const BURN_DAMAGE:=4.0
const BURN_INTERVAL:=.52
const BURN_TICKS:=2
const MAX_FLIGHT:=1.05
var direction:Vector2=Vector2.RIGHT
var speed:float=FEATHER_SPEED
var base_damage:float=INITIAL_DAMAGE
var lifetime:float=MAX_FLIGHT
var target:Node2D
var shooter:Node2D
var embedded:bool=false
var burn_ticks_left:int=BURN_TICKS
var burn_clock:float=BURN_INTERVAL
var glow_time:float=0.0
func _ready()->void:
    z_index=6
    add_to_group("phoenix_feather")
func _physics_process(delta:float)->void:
    if embedded:
        _advance_burn(delta)
        queue_redraw()
        return
    lifetime-=delta
    if lifetime<=0:
        queue_free()
        return
    var from:Vector2=global_position
    var to:Vector2=from+direction.normalized()*speed*delta
    var wall_query:=PhysicsRayQueryParameters2D.create(from,to,1)
    if shooter is CollisionObject2D:
        wall_query.exclude=[(shooter as CollisionObject2D).get_rid()]
    var wall_hit:=get_world_2d().direct_space_state.intersect_ray(wall_query)
    if not wall_hit.is_empty() and wall_hit.get("collider") is StaticBody2D:
        to=wall_hit.position
        global_position=to
        queue_free()
        return
    global_position=to
    _hit_segment(from,to)
    glow_time+=delta
    queue_redraw()
func _hit_segment(from:Vector2,to:Vector2)->void:
    if embedded:return
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage"):
            continue
        var enemy:Node2D=foe as Node2D
        var offset:Vector2=enemy.global_position+Vector2(0,-10)
        var delta:Vector2=to-from
        var fraction:float=clampf((offset-from).dot(delta)/maxf(delta.length_squared(),.001),0,1)
        var nearest:Vector2=from+delta*fraction
        if offset.distance_to(nearest)>23:
            continue
        if enemy.has_method("can_receive_attack_at"):
            if not bool(enemy.can_receive_attack_at(nearest,23.0,direction.x,true)):
                continue
        # A shielded target still reduces the initial feather damage.
        enemy.take_damage(base_damage)
        target=enemy
        embedded=true
        burn_ticks_left=BURN_TICKS
        burn_clock=BURN_INTERVAL
        if is_instance_valid(shooter):
            shooter.set("_hit_confirm_remaining",.24)
            shooter.set("_hit_confirm_count",1)
        return
func _advance_burn(delta:float)->void:
    if not is_instance_valid(target):
        queue_free()
        return
    global_position=target.global_position+Vector2(0,-23)
    burn_clock-=delta
    if burn_clock<=0 and burn_ticks_left>0:
        # Catch up if a frame stalls, but do not create infinite ticks.
        while burn_clock<=0 and burn_ticks_left>0:
            if not is_instance_valid(target):
                queue_free()
                return
            # Once a boss enters a protected phase, residual feathers
            # burn out rather than dealing invisible transition damage.
            var burn_allowed:bool=true
            if target.has_method("can_receive_attack_at"):
                burn_allowed=bool(target.can_receive_attack_at(global_position,24.0,direction.x,true))
            if burn_allowed:
                target.take_damage(BURN_DAMAGE)
            burn_ticks_left-=1
            burn_clock+=BURN_INTERVAL
    if burn_ticks_left<=0:
        queue_free()
func _draw()->void:
    var opacity:float=.90 if not embedded else .53
    var axis:Vector2=direction.normalized()
    var normal:Vector2=Vector2(-axis.y,axis.x)
    if embedded:
        draw_circle(Vector2.ZERO,12+sin(glow_time*6)*3,Color(1,.32,.04,.20))
        for i in range(4):
            var x:float=-10+float(i)*7
            var height:float=18+float(i%3)*7+sin(glow_time*7+i)*3
            draw_colored_polygon(PackedVector2Array([
                Vector2(x,5),Vector2(x+4,-height),Vector2(x+9,5)
            ]),Color(1,.45,.05,.43))
        return
    var tip:Vector2=axis*18
    var tail:Vector2=-axis*23
    draw_colored_polygon(PackedVector2Array([
        tip,normal*8-axis*3,tail,normal*-8-axis*3
    ]),Color(1,.66,.13,opacity))
    draw_line(tail,tip,Color("fff3bd"),3,true)
    for i in range(3):
        draw_line(-axis*(5+i*7),-axis*(13+i*9)+normal*(i-1)*5,Color(1,.31,.07,.64),3,true)
    draw_circle(tip,3,Color("fff8dc"))
