extends Node2D
## Gravity Beast basic attack: temporary telegraphed pull and outward fling.
## Ordinary enemies move toward the well, then are knocked away on collapse.
## Major bosses remain anchored and take reduced direct collapse damage.
const FIELD_RADIUS:=175.0
const PULL_DURATION:=.46
const COLLAPSE_DAMAGE:=27.0
const BOSS_DAMAGE:=14.0
const PULL_SPEED:=160.0
const FLING_SPEED:=440.0
var shooter:Node2D
var direction:float=1.0
var elapsed:float=0.0
var collapsed:bool=false
var visual_clock:float=0.0
var locked_targets:Array[Node2D]=[]
var lifetime:float=.8
func _ready()->void:
    z_index=5
    add_to_group("gravity_well")
func _physics_process(delta:float)->void:
    visual_clock+=delta
    if collapsed:
        lifetime-=delta
        if lifetime<=0:queue_free()
        queue_redraw()
        return
    elapsed+=delta
    _pull_targets(delta)
    if elapsed>=PULL_DURATION:
        _collapse()
    queue_redraw()
func _nearby_enemies()->Array[Node2D]:
    var eligible:Array[Node2D]=[]
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage"):
            continue
        if foe.global_position.distance_to(global_position)>FIELD_RADIUS:
            continue
        # A boss in an untouchable cinematic/teleport phase is not a
        # valid pull or collapse target. Don't announce a false hit.
        if foe.has_method("can_receive_attack_at"):
            if not bool(foe.can_receive_attack_at(global_position,FIELD_RADIUS,direction,true)):
                continue
        eligible.append(foe)
    return eligible
func _is_anchored(foe:Node2D)->bool:
    # Do not reposition arena bosses or damage their encounter choreography.
    return foe.is_in_group("boss") or foe.has_method("can_receive_attack_at")
func _pull_targets(delta:float)->void:
    for foe in _nearby_enemies():
        if foe not in locked_targets:
            locked_targets.append(foe)
        if _is_anchored(foe):
            continue
        var toward:Vector2=global_position-foe.global_position
        if toward.length()<35.0:
            continue
        var step:Vector2=toward.normalized()*minf(PULL_SPEED*delta,toward.length()-35)
        # Terrain always wins: never pull enemies through solid geometry.
        var query:=PhysicsRayQueryParameters2D.create(foe.global_position,foe.global_position+step,1)
        if foe is CollisionObject2D:
            query.exclude=[(foe as CollisionObject2D).get_rid()]
        if is_instance_valid(shooter) and shooter is CollisionObject2D:
            query.exclude.append((shooter as CollisionObject2D).get_rid())
        if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
            continue
        foe.global_position+=step
func _collapse()->void:
    if collapsed:return
    collapsed=true
    lifetime=.45
    var hits:int=0
    for foe in _nearby_enemies():
        if not is_instance_valid(foe):
            continue
        var anchored:bool=_is_anchored(foe)
        foe.take_damage(BOSS_DAMAGE if anchored else COLLAPSE_DAMAGE)
        hits+=1
        if not anchored and foe is CharacterBody2D and is_instance_valid(foe):
            var enemy:CharacterBody2D=foe as CharacterBody2D
            var push_dir:float=signf(enemy.global_position.x-global_position.x)
            if push_dir==0:push_dir=direction
            enemy.velocity.x=push_dir*FLING_SPEED
            enemy.velocity.y=-235.0
        elif not anchored and is_instance_valid(foe):
            # Floating sentries and non-character opponents get visible drift.
            var push:float=signf(foe.global_position.x-global_position.x)
            if push==0:push=direction
            foe.global_position.x+=push*24
    if hits>0 and is_instance_valid(shooter):
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(hits,6))
func _draw()->void:
    var charge:float=clampf(elapsed/PULL_DURATION,0,1)
    var ink:Color=Color("7162c9")
    var rim:Color=Color("d2baf9")
    if collapsed:
        var radius:float=FIELD_RADIUS*minf(1,visual_clock*6)
        draw_arc(Vector2.ZERO,radius,0,TAU,52,Color(rim,.7*(lifetime/.45)),5,true)
        draw_circle(Vector2.ZERO,30,Color(ink,.12*(lifetime/.45)))
        return
    draw_circle(Vector2.ZERO,32+charge*10,Color(ink,.18+charge*.15))
    draw_arc(Vector2.ZERO,FIELD_RADIUS,0,TAU,64,Color(rim,.17+charge*.32),3,true)
    for i in range(8):
        var a:float=TAU*float(i)/8.0+visual_clock*5.5
        var r:float=FIELD_RADIUS*(1-charge*.60)
        var pos:Vector2=Vector2.from_angle(a)*r
        draw_line(pos,pos+Vector2.from_angle(a+1.65)*18,Color(rim,.85),4,true)
    draw_circle(Vector2.ZERO,15+sin(visual_clock*13)*3,Color("f6d7fc"))
    draw_circle(Vector2.ZERO,8,Color("322b68"))
