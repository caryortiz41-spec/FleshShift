extends Node2D
## Reflection stalkers imitate the hero's previous position, with a wind-up.
signal defeated(xp:int)
var health:=92.0
var max_health:=92.0
var clock:=0.0
var warning:=0.0
var cooldown:=1.2
var mirror_aim:=Vector2.ZERO
var target:CharacterBody2D
var center:=Vector2.ZERO
var reflected:=false
var mirror_axis_x:=0.0
var flash:=0.0
func _ready()->void:
    center=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("mirror_enemy")
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    position=center+Vector2(sin(clock*1.1)*19,sin(clock*1.8)*12)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0 and is_instance_valid(target):
            if (target.global_position-mirror_aim).length()<64:
                target.take_damage(19)
            elif reflected and (target.global_position-Vector2(mirror_axis_x*2-mirror_aim.x,mirror_aim.y)).length()<64:
                target.take_damage(16)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<460:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.6
            warning=.92
            mirror_aim=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    health=maxf(0,health-amount)
    flash=.15
    if health<=0:
        defeated.emit(55)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var tint:Color=Color("f2feff") if flash>0 else Color("8ac4e5")
    draw_colored_polygon(PackedVector2Array([
        Vector2(-25,-40),Vector2(-1,-58),Vector2(27,-38),
        Vector2(26,24),Vector2(0,40),Vector2(-24,25)
    ]),Color("1e3856"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-20,-38),Vector2(-2,-52),Vector2(0,32)
    ]),tint)
    draw_circle(Vector2(-10,-18),6,Color("f6faff"))
    draw_circle(Vector2(11,-18),6,Color("f6faff"))
    for i in range(5):
        draw_line(Vector2(-22+i*11,24),Vector2(-34+i*13,46+sin(clock*3+i)*8),
            Color(.55,.84,.96,.7),3,true)
    if warning>0:
        var marker:=mirror_aim-global_position
        draw_arc(marker,64,0,TAU,42,Color(.7,.96,1,.66),3,true)
        draw_line(Vector2.ZERO,marker,Color(.69,.91,1,.35),2,true)
        if reflected:
            var echoed:=Vector2(mirror_axis_x*2-mirror_aim.x,mirror_aim.y)-global_position
            draw_arc(echoed,64,0,TAU,42,Color(.4,.78,1,.48),3,true)
    draw_rect(Rect2(-30,-70,60,5),Color("223246"))
    draw_rect(Rect2(-29,-69,58*health/max_health,3),tint)
