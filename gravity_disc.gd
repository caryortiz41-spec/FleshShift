extends Node2D
## A slow drifting disc that curves after launch, not homing.
var direction := Vector2.RIGHT
var traveled := 0.0
var age := 0.0
var target: CharacterBody2D
func _ready() -> void:
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta: float) -> void:
    var old := global_position
    age+=delta
    direction=direction.rotated(sin(age*2.0)*delta*.5).normalized()
    global_position+=direction*225*delta
    traveled+=225*delta
    if is_instance_valid(target):
        var spot:=target.global_position+Vector2(0,-8)
        var path:=global_position-old
        var t:=clampf((spot-old).dot(path)/maxf(path.length_squared(),1),0,1)
        if (old+path*t).distance_to(spot)<27:
            target.take_damage(16.0)
            queue_free()
            return
    # Lifetime and maximum travel—not the old chapter width—bound the
    # projectile, so shots spawned in expanded corridors can still travel.
    if traveled>580.0 or age>2.7:
        queue_free()
        return
    queue_redraw()
func _draw() -> void:
    draw_circle(Vector2.ZERO,16,Color(.74,.54,1,.15))
    draw_arc(Vector2.ZERO,12,age*5,age*5+PI*1.7,26,Color("dfb6ff"),5,true)
    draw_circle(Vector2.ZERO,5,Color("faf0ff"))
