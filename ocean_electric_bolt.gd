extends Node2D
## A committed, dodgeable electric arc from the Volt Jelly.
## Fades out at range, never homes after launch, and leaves a zigzag trail.
var direction := Vector2.RIGHT
var speed := 365.0
var damage := 15.0
var lifetime := 1.45
var elapsed := 0.0
var phase := 0.0
var traveled := 0.0
var player: CharacterBody2D
var _visual_offset := 0.0

func _ready() -> void:
    player = get_tree().get_first_node_in_group("player") as CharacterBody2D

func _process(delta: float) -> void:
    var old := global_position
    elapsed += delta
    traveled += speed*delta
    _visual_offset = sin(elapsed*19.0+phase)*7.0
    global_position += direction.normalized()*speed*delta
    if is_instance_valid(player):
        var spot := player.global_position+Vector2(0,-8)
        var movement := global_position-old
        var fraction := clampf((spot-old).dot(movement)/maxf(movement.length_squared(),1.0),0,1)
        if (old+movement*fraction).distance_to(spot)<24.0:
            player.take_damage(damage)
            queue_free()
            return
    lifetime -= delta
    # Vertical Ocean extends well above the original upper cutoff.
    # Travel distance and finite lifetime already bound every electric arc,
    # including shots spawned near the final upper-water checkpoint.
    if lifetime<=0 or traveled>490.0:
        queue_free()
        return
    queue_redraw()

func _draw() -> void:
    var direction_normal := direction.normalized()
    var side := direction_normal.orthogonal()
    var glow := Color("dca7ff")
    var wiggle := _visual_offset
    for i in range(4):
        var start := -direction_normal*float(i)*12.0 + side*(wiggle if i%2==0 else -wiggle)
        var end := -direction_normal*float(i+1)*12.0 + side*(-wiggle if i%2==0 else wiggle)
        draw_line(start,end,Color(.74,.49,1.0,.68-float(i)*.13),4.2-float(i)*.65,true)
    draw_circle(Vector2.ZERO,12,Color(.68,.35,1.0,.22))
    draw_circle(Vector2.ZERO,6.7,glow)
    draw_circle(Vector2(-2,-2),2.2,Color("fff3ff"))
