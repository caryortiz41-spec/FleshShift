extends Node2D
## A page-shaped ink shard that follows its inked trajectory, never homes.
var velocity:=Vector2.RIGHT*295
var age:=0.0
var target:CharacterBody2D
func _ready()->void:
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta:float)->void:
    var old:=global_position
    age+=delta
    global_position+=velocity*delta
    if is_instance_valid(target):
        var point:=target.global_position+Vector2(0,-8)
        var path:=global_position-old
        var t:=clampf((point-old).dot(path)/maxf(path.length_squared(),1),0,1)
        if (old+path*t).distance_to(point)<25:
            target.take_damage(15)
            queue_free()
            return
    # Lifetime and maximum travel—not the old chapter width—bound the
    # projectile, so shots spawned in expanded corridors can still travel.
    if age>2.0:
        queue_free()
        return
    queue_redraw()
func _draw()->void:
    draw_colored_polygon(PackedVector2Array([
        Vector2(-16,-7),Vector2(-4,-19),Vector2(15,-5),Vector2(6,12)
    ]),Color("25223e"))
    draw_line(Vector2(-13,-7),Vector2(9,-3),Color("b3a0f3"),2,true)
    draw_circle(Vector2(0,0),6,Color(.63,.4,.9,.2))
