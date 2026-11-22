extends Node2D
var velocity:=Vector2.RIGHT*245
var age:=0.0
var target:CharacterBody2D
var time_slow_factor:=1.0
func _ready()->void:
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("clockwork_timed")
func _process(delta:float)->void:
    age+=delta
    var step:float=delta*time_slow_factor
    var old:Vector2=global_position
    global_position+=velocity*step
    if is_instance_valid(target):
        var path:Vector2=global_position-old
        var t:float=clampf((target.global_position-old).dot(path)/maxf(1,path.length_squared()),0,1)
        if (old+t*path).distance_to(target.global_position)<27:
            target.take_damage(14)
            queue_free()
            return
    # Lifetime and maximum travel—not the old chapter width—bound the
    # projectile, so shots spawned in expanded corridors can still travel.
    if age>5.0:
        queue_free()
        return
    queue_redraw()
func _draw()->void:
    draw_circle(Vector2.ZERO,13,Color(.77,.53,.19,.3))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-15,-5),Vector2(0,-12),Vector2(16,0),
        Vector2(1,13)
    ]),Color("a77c42"))
    draw_line(Vector2(-8,0),Vector2(8,0),Color("f3d5a7"),3,true)
