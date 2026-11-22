extends Node2D
## Spore Titan's thrown seed pod, turning into a brief poisonous territory.
## Opponents can walk out of the cloud. No player-friendly-fire.
const POD_SPEED:=395.0
const POD_LIFT:=-200.0
const GRAVITY:=680.0
const BURST_AFTER:=1.1
const CLOUD_DURATION:=2.6
const CLOUD_RADIUS:=95.0
const CLOUD_TICK:=.55
const CLOUD_DAMAGE:=9.0
const MAX_TICKS:=4
var velocity:Vector2=Vector2(POD_SPEED,POD_LIFT)
var shooter:Node2D
var age:float=0.0
var cloud_time:float=0.0
var cloud_tick_clock:float=CLOUD_TICK
var pulse_count:int=0
var erupted:bool=false
var visual_time:float=0.0

func _ready()->void:
    z_index=5
    add_to_group("spore_pod")
    set_physics_process(true)

func _physics_process(delta:float)->void:
    visual_time+=delta
    if erupted:
        cloud_time-=delta
        cloud_tick_clock-=delta
        while cloud_tick_clock<=0.0 and pulse_count<MAX_TICKS and cloud_time>0.0:
            _cloud_pulse()
            cloud_tick_clock+=CLOUD_TICK
        if cloud_time<=0.0:
            queue_free()
        else:
            queue_redraw()
        return
    age+=delta
    var start:Vector2=global_position
    velocity.y+=GRAVITY*delta
    var finish:Vector2=start+velocity*delta
    # A pod detonates when it reaches a solid wall/floor or touches a creature.
    var query:=PhysicsRayQueryParameters2D.create(start,finish,1)
    if shooter is CollisionObject2D:
        query.exclude=[(shooter as CollisionObject2D).get_rid()]
    var hit:Dictionary=get_world_2d().direct_space_state.intersect_ray(query)
    if not hit.is_empty() and hit.get("collider") is StaticBody2D:
        global_position=hit.position
        _burst()
        return
    global_position=finish
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage"):
            continue
        var target:Vector2=foe.global_position+Vector2(0,-10)
        var step:Vector2=finish-start
        var fraction:float=clampf((target-start).dot(step)/maxf(step.length_squared(),.001),0,1)
        if target.distance_to(start+step*fraction)<28.0:
            _burst()
            return
    if age>=BURST_AFTER:
        _burst()
    queue_redraw()

func _burst()->void:
    if erupted:return
    erupted=true
    cloud_time=CLOUD_DURATION
    cloud_tick_clock=CLOUD_TICK
    velocity=Vector2.ZERO
    queue_redraw()

func _cloud_pulse()->void:
    if not erupted or pulse_count>=MAX_TICKS:
        return
    pulse_count+=1
    var hits:int=0
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage"):
            continue
        # Cover area on the ground as well as airborne targets.
        if foe.global_position.distance_to(global_position)>CLOUD_RADIUS:
            continue
        if foe.has_method("can_receive_attack_at"):
            if not bool(foe.can_receive_attack_at(global_position,CLOUD_RADIUS,1.0,true)):
                continue
        foe.take_damage(CLOUD_DAMAGE)
        hits+=1
    if hits>0 and is_instance_valid(shooter):
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(hits,6))

func _draw()->void:
    if not erupted:
        var spin:float=visual_time*9
        var core:Color=Color("99b55c")
        draw_circle(Vector2.ZERO,13,Color("334832"))
        draw_circle(Vector2.ZERO,10,core)
        for i in range(6):
            var v:Vector2=Vector2.from_angle(TAU*float(i)/6.0+spin)
            draw_circle(v*12,3,Color("d9f7a5"))
        draw_line(Vector2(-6,-10),Vector2(4,-19),Color("d7e8a8"),3)
        return
    var strength:float=clampf(cloud_time/CLOUD_DURATION,0,1)
    var haze:Color=Color(.52,.86,.40,.22*strength)
    draw_circle(Vector2.ZERO,CLOUD_RADIUS,Color(.27,.54,.30,.10*strength))
    for i in range(12):
        var angle:float=TAU*float(i)/12.0
        var distance:float=25.0+(i%4)*16.0+sin(visual_time*2.6+i)*9
        var dot:Vector2=Vector2.from_angle(angle+visual_time*.14)*distance
        draw_circle(dot,15+3*sin(visual_time*3+i),haze)
        draw_circle(dot+Vector2(3,-7),3,Color(.84,1,.58,.50*strength))
    draw_arc(Vector2.ZERO,CLOUD_RADIUS*.90,0,TAU,48,Color(.65,.92,.46,.26*strength),3)
