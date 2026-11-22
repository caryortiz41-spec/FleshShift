extends Node2D
## Leviathan pressure lance: a sweeping, piercing current that pushes small foes.
## It travels faster and farther underwater; terrain blocks it.
const DRY_SPEED:=540.0
const SWIM_SPEED:=770.0
const DRY_LIFETIME:=.58
const SWIM_LIFETIME:=.78
const DAMAGE:=32.0
const SWIM_DAMAGE:=42.0
const HIT_WIDTH:=45.0
var direction:float=1.0
var underwater:bool=false
var shooter:Node2D
var speed:float=DRY_SPEED
var lifetime:float=DRY_LIFETIME
var damage:float=DAMAGE
var traveled:float=0.0
var visual_time:float=0.0
var struck:Array[Node2D]=[]
func _ready()->void:
    z_index=6
    speed=SWIM_SPEED if underwater else DRY_SPEED
    lifetime=SWIM_LIFETIME if underwater else DRY_LIFETIME
    damage=SWIM_DAMAGE if underwater else DAMAGE
    add_to_group("leviathan_pressure_wave")
func _physics_process(delta:float)->void:
    lifetime-=delta
    if lifetime<=0:
        queue_free()
        return
    visual_time+=delta
    var start:Vector2=global_position
    var finish:Vector2=start+Vector2(direction*speed*delta,0)
    var query:=PhysicsRayQueryParameters2D.create(start,finish,1)
    if shooter is CollisionObject2D:
        query.exclude=[(shooter as CollisionObject2D).get_rid()]
    var terrain:Dictionary=get_world_2d().direct_space_state.intersect_ray(query)
    if not terrain.is_empty() and terrain.get("collider") is StaticBody2D:
        finish=terrain.position
        _damage_segment(start,finish)
        global_position=finish
        queue_free()
        return
    _damage_segment(start,finish)
    global_position=finish
    traveled+=start.distance_to(finish)
    queue_redraw()
func _damage_segment(start:Vector2,finish:Vector2)->void:
    var line:Vector2=finish-start
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage") or foe in struck:
            continue
        var target:Node2D=foe as Node2D
        var point:Vector2=target.global_position+Vector2(0,-10)
        var t:float=clampf((point-start).dot(line)/maxf(line.length_squared(),.001),0,1)
        var near:Vector2=start+line*t
        if point.distance_to(near)>HIT_WIDTH:
            continue
        if target.has_method("can_receive_attack_at"):
            if not bool(target.can_receive_attack_at(near,HIT_WIDTH,direction,true)):
                continue
        struck.append(target)
        target.take_damage(damage)
        if not is_instance_valid(target):
            continue
        # Bosses are anchored; ordinary CharacterBody foes receive water knockback.
        if not target.is_in_group("boss") and not target.has_method("can_receive_attack_at"):
            if target is CharacterBody2D:
                var body:CharacterBody2D=target as CharacterBody2D
                body.velocity.x=direction*(385.0 if underwater else 255.0)
                body.velocity.y=-145.0
        if is_instance_valid(shooter):
            shooter.set("_hit_confirm_remaining",.24)
            shooter.set("_hit_confirm_count",mini(struck.size(),6))
func _draw()->void:
    var alpha:float=clampf(lifetime/(SWIM_LIFETIME if underwater else DRY_LIFETIME),0,1)
    var base:Color=Color("61dce9",.60*alpha)
    var bright:Color=Color("cefaff",.82*alpha)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-direction*39,-22),Vector2(direction*30,-14),
        Vector2(direction*57,0),Vector2(direction*30,14),
        Vector2(-direction*39,22)
    ]),base)
    for i in range(5):
        var a:float=visual_time*13+i*TAU/5
        var trail_x:float=-direction*(15+i*13)
        draw_circle(Vector2(trail_x,20*sin(a)),5+float(i%2)*3,bright)
    draw_line(Vector2(-direction*26,0),Vector2(direction*48,0),bright,5,true)
    draw_arc(Vector2(direction*15,0),22,0,TAU,28,Color("8cf9ff",.30*alpha),3)
