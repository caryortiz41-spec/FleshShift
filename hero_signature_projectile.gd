extends Node2D
## Two hero-only projectiles: ricocheting gear and piercing bowling head.
## World walls come from the physics collision system, not hard-coded coordinates.
const GEAR:=0
const GOLEM_HEAD:=1
var kind:int=GEAR
var direction:float=1.0
var speed:float=460.0
var damage:float=28.0
var lifetime:float=2.5
var remaining_bounces:int=3
var distance_traveled:float=0.0
var shooter:CollisionObject2D
var struck:Array[Node]=[]
var spin:float=0.0
var previous_position:Vector2
func _ready()->void:
    previous_position=global_position
    z_index=6
    set_physics_process(true)

func _physics_process(delta:float)->void:
    lifetime-=delta
    if lifetime<=0:
        queue_free()
        return
    var step:Vector2=Vector2(direction*speed*delta,0)
    var start:Vector2=global_position
    var finish:Vector2=start+step
    # Only terrain should reflect a gear; ordinary creatures must not.
    var query:=PhysicsRayQueryParameters2D.create(start,finish,1)
    if is_instance_valid(shooter):
        query.exclude=[shooter.get_rid()]
    var hit:=get_world_2d().direct_space_state.intersect_ray(query)
    if not hit.is_empty() and hit.get("collider") is StaticBody2D:
        if kind==GEAR and remaining_bounces>0:
            remaining_bounces-=1
            direction*=-1.0
            finish=start+Vector2(direction*speed*delta*.5,0)
        else:
            queue_free()
            return
    global_position=finish
    distance_traveled+=start.distance_to(finish)
    spin+=delta*(13.0 if kind==GEAR else 8.0)*direction
    _damage_along_segment(start,finish)
    if distance_traveled>1650.0:
        queue_free()
        return
    queue_redraw()

func _damage_along_segment(start:Vector2,finish:Vector2)->void:
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage") or foe in struck:
            continue
        var target_pos:Vector2=foe.global_position+Vector2(0,-10)
        var segment:Vector2=finish-start
        var t:float=clampf((target_pos-start).dot(segment)/maxf(segment.length_squared(),.001),0.0,1.0)
        var nearest:Vector2=start+segment*t
        if nearest.distance_to(target_pos) <= (26.0 if kind==GOLEM_HEAD else 20.0):
            # Protected boss phases are intangible to signature shots. Do
            # not deflect a gear or consume a bowling head on an immune boss.
            if foe.has_method("can_receive_attack_at"):
                var reach:float=26.0 if kind==GOLEM_HEAD else 20.0
                if not bool(foe.can_receive_attack_at(nearest,reach,direction,true)):
                    continue
            var connected:bool=true
            if foe.has_method("receive_signature_hit"):
                connected=bool(foe.receive_signature_hit(kind,damage,direction))
            else:
                foe.take_damage(damage)
            # A frontal armored block does not count as hitting this enemy;
            # the next reflected strike may land on the unguarded side.
            if connected:
                struck.append(foe)
                if is_instance_valid(shooter) and shooter.has_method("set"):
                    shooter.set("_hit_confirm_remaining",.24)
                    shooter.set("_hit_confirm_count",mini(struck.size(),6))
            if kind==GEAR:
                direction*=-1.0
                remaining_bounces=maxi(remaining_bounces-1,0)
                break

func _draw()->void:
    if kind==GEAR:
        draw_circle(Vector2.ZERO,19,Color("#ab793d"))
        for tooth in range(10):
            var a:float=TAU*float(tooth)/10.0+spin
            var pos:Vector2=Vector2.from_angle(a)*20.0
            draw_rect(Rect2(pos-Vector2(5,5),Vector2(10,10)),Color("#dfb56b"))
        draw_circle(Vector2.ZERO,11,Color("#3f3341"))
        draw_circle(Vector2.ZERO,5,Color("#eae4ba"))
        draw_arc(Vector2.ZERO,17,spin,spin+TAU,24,Color("#f4d996"),2)
    else:
        draw_circle(Vector2.ZERO,24,Color("#564c57"))
        draw_circle(Vector2.ZERO,20,Color("#8a7875"))
        draw_line(Vector2(-12,-6),Vector2(-3,-2),Color("#e8b86c"),3)
        draw_circle(Vector2(-8,-5),4,Color("#ffbd79"))
        draw_circle(Vector2(8,-5),4,Color("#ffbd79"))
        for hole in range(3):
            draw_circle(Vector2(-9+hole*9,8),3,Color("#352e39"))
