extends Node2D
## Haunted jack-in-the-box turret. Telegraphs a bouncing glass marble.
signal defeated(xp: int)
const MARBLE = preload("res://toybox_marble.gd")
var health := 105.0
var max_health := 105.0
var clock := 0.0
var cooldown := 1.5
var warning := 0.0
var flash := 0.0
var target: CharacterBody2D
var aim := Vector2.ZERO
var shots_fired := 0
var crank_clock:float=0.0
var spring_clock:float=0.0
var lid_shudder:float=0.0

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("toybox_shooter")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D

func _process(delta: float) -> void:
    clock+=delta
    crank_clock+=delta*(13.0 if warning>0 else 3.0)
    spring_clock+=delta*(16.0 if warning>0 else 6.0)
    lid_shudder=maxf(0.0,lid_shudder-delta)
    flash=maxf(0.0,flash-delta)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0.0,warning-delta)
        if warning<=0:
            lid_shudder=.42
            _fire()
    elif is_instance_valid(target):
        var dist := global_position.distance_to(target.global_position)
        if dist<530 and dist>48:
            cooldown-=delta
            if cooldown<=0:
                cooldown=3.4
                warning=0.85
                aim=target.global_position
    queue_redraw()

func _fire() -> void:
    if not is_inside_tree():
        return
    var marble := Node2D.new()
    marble.set_script(MARBLE)
    marble.name="CursedMarble"
    # Projectile lives at the stage root so its movement is independent of
    # parent transformation and deleting a turret doesn't erase its shots.
    get_parent().add_child(marble)
    marble.global_position=global_position+Vector2(0,-36)
    var dx: float=aim.x-marble.global_position.x
    # The arc is consistent and fair, even if the player moves after warning.
    marble.velocity=Vector2(signf(dx)*clampf(absf(dx)*0.92,185.0,330.0),-360.0)
    shots_fired+=1

func take_damage(amount: float) -> void:
    if health<=0:
        return
    health=maxf(0.0,health-amount)
    flash=.16
    if health<=0:
        defeated.emit(55)
        remove_from_group("enemy")
        remove_from_group("toybox_shooter")
        queue_free()

func _draw() -> void:
    var box_color := Color("e1bfd9") if flash>0 else Color("715179")
    # The little jack winds its crank and strains the spring before firing.
    var coil:float=sin(spring_clock)*6.0
    var crank:float=crank_clock
    draw_arc(Vector2(40,-12),10,crank,crank+PI*1.5,20,
        Color("fbe6bb"),3,true)
    if lid_shudder>0:
        for chip in range(5):
            var a:float=TAU*chip/5+clock*4
            draw_circle(Vector2.from_angle(a)*(29+(1-lid_shudder/.42)*17),
                2.3,Color(1,.72,.91,lid_shudder/.42*.6))
    # Box and painted crank anchor the mechanical shooter in Toybox.
    draw_rect(Rect2(-28,-37,56,39),Color("342b41"))
    draw_rect(Rect2(-23,-32,46,30),box_color)
    draw_rect(Rect2(-33,-45+coil*.5,66,10),Color("bc91a1"))
    draw_line(Vector2(26,-12),Vector2(38,-12),Color("dcc9a4"),5,true)
    draw_circle(Vector2(40,-12),6,Color("ffe1aa"))
    var bounce := sin(spring_clock)*4.0+coil*.4
    draw_line(Vector2(0,-35),Vector2(0,-61+bounce),Color("c4b0d2"),5,true)
    draw_circle(Vector2(0,-72+bounce),15,Color("8a679a"))
    draw_circle(Vector2(-5,-74+bounce),3.5,Color("ffb2ce"))
    draw_circle(Vector2(5,-74+bounce),3.5,Color("ffb2ce"))
    draw_arc(Vector2(0,-70+bounce),8,0.3,PI-.3,14,Color("251b2e"),2.5,true)
    if warning>0:
        var local_aim := to_local(aim)
        draw_line(Vector2(0,-45),local_aim,Color(1,.62,.87,.4),2.8,true)
        draw_arc(Vector2.ZERO+Vector2(0,-69+bounce),23.0,clock*5,clock*5+PI*1.4,24,Color("ffd2f5"),3,true)
        draw_circle(local_aim,16,Color(1,.67,.92,.16))
        draw_arc(local_aim,15,0,TAU,28,Color("ffd0ef"),2,true)
    draw_rect(Rect2(-26,-94,52,5),Color("2b2132"))
    draw_rect(Rect2(-25,-93,50*health/max_health,3),Color("efb0ed"))
