extends Node2D
## A bouncing cursed-glass marble. Harmful only while in flight.
const SCENERY = preload("res://toybox_scenery.gd")
var velocity := Vector2.ZERO
var life := 3.1
var bounces := 0
var previous := Vector2.ZERO
var clock := 0.0
var target: CharacterBody2D

func _ready() -> void:
    target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    previous=global_position

func _process(delta: float) -> void:
    clock+=delta
    var old := global_position
    velocity.y += 660.0*delta
    var next := old + velocity*delta
    # Continuous downward surface crossing: bounce off foreground shelves and
    # ground instead of tunneling through them at high travel speeds.
    if velocity.y>0.0:
        for floor_rect in SCENERY.FLOOR_RECTS:
            if old.y<=floor_rect.position.y and next.y>=floor_rect.position.y:
                var t: float = (floor_rect.position.y-old.y)/maxf(next.y-old.y,0.001)
                var hit_x := lerpf(old.x,next.x,t)
                if hit_x>=floor_rect.position.x-7 and hit_x<=floor_rect.end.x+7:
                    next.y=floor_rect.position.y-2.0
                    velocity.y=-absf(velocity.y)*0.72
                    velocity.x*=0.91
                    bounces+=1
                    break
    global_position=next
    life-=delta
    if is_instance_valid(target):
        var point := target.global_position+Vector2(0,-5)
        var travel := next-old
        var nearest := old+travel*clampf((point-old).dot(travel)/maxf(travel.length_squared(),1),0,1)
        if nearest.distance_to(point)<25:
            target.take_damage(12.0)
            queue_free()
            return
    if life<=0 or bounces>=4 or next.y>800 or next.x< -100 or next.x>2800:
        queue_free()
        return
    queue_redraw()

func _draw() -> void:
    # Glass-like reflective marble and an eerie bouncing trail.
    for i in range(3):
        var point := -velocity.normalized()*float(i+1)*11.0
        draw_circle(point,5-float(i),Color(.88,.42,1.0,.15))
    draw_circle(Vector2.ZERO,12.0,Color(.55,.23,.84,.21))
    draw_circle(Vector2.ZERO,8.5,Color("6d418e"))
    draw_arc(Vector2.ZERO,6.5,clock*4,clock*4+PI*1.4,25,Color("e3a9ff"),2.5,true)
    draw_circle(Vector2(-2,-3),2.5,Color("fff1ff"))
