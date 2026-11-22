extends Node2D
## Organic heartbeat projectile: a traveling red pulse with a gentle wobble.
var velocity := Vector2.ZERO
var age := 0.0
var lifetime := 2.15
var origin_y := 0.0
var target: CharacterBody2D
var damage := 13.0
var phase := 0.0

func _ready() -> void:
    origin_y=global_position.y
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D

func _process(delta: float) -> void:
    var prior := global_position
    age+=delta
    var next := prior+velocity*delta
    # Slow organic oscillation gives an unmistakable visual identity without
    # tracking the player after the telegraph has locked its firing direction.
    next.y+=sin(age*9.0+phase)*18.0*delta
    global_position=next
    if is_instance_valid(target):
        var destination := target.global_position+Vector2(0,-8)
        var segment := next-prior
        var nearest := prior+segment*clampf((destination-prior).dot(segment)/maxf(segment.length_squared(),1.0),0,1)
        if nearest.distance_to(destination)<24:
            target.take_damage(damage)
            queue_free()
            return
    # Each pulse already has a strict 2.15-second lifetime. Do not tie its
    # existence to the original short chapter width: expanded arenas extend
    # well beyond x=2970 and future artillery must still fire correctly.
    if age>=lifetime:
        queue_free()
        return
    queue_redraw()

func _draw() -> void:
    var breathing := 1.0+0.15*sin(age*21)
    for i in range(3):
        draw_circle(-velocity.normalized()*float(i+1)*15,6.0-float(i)*1.3,
            Color(1,.19,.34,.3-float(i)*.07))
    draw_circle(Vector2.ZERO,13*breathing,Color(1,.09,.30,.18))
    draw_circle(Vector2.ZERO,8*breathing,Color("ac233e"))
    draw_circle(Vector2(-2,-2),4*breathing,Color("ffb38e"))
    draw_arc(Vector2.ZERO,11*breathing,age*9,age*9+PI*1.2,24,
        Color("ff8393"),2.6,true)
