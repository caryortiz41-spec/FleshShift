extends Node2D
signal defeated(xp:int)
var health:=120.0
var max_health:=120.0
var clock:=0.0
var warning:=0.0
var cooldown:=.8
var target:CharacterBody2D
var marked:=Vector2.ZERO
var flash:=0.0
var origin:=Vector2.ZERO
func _ready()->void:
    origin=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("forge_enemy")
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    position=origin+Vector2(sin(clock*.9)*16,sin(clock*1.5)*10)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0 and is_instance_valid(target):
            if target.global_position.distance_to(marked)<72:
                target.take_damage(22)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<475:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.5
            warning=.95
            marked=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    health=maxf(0,health-amount)
    flash=.14
    if health<=0:
        defeated.emit(64)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var metal:Color=Color("fff1c9") if flash>0 else Color("ad7466")
    draw_colored_polygon(PackedVector2Array([
        Vector2(-26,-40),Vector2(0,-66),Vector2(29,-40),
        Vector2(40,12),Vector2(0,37),Vector2(-39,12)
    ]),Color("4e343b"))
    for i in range(4):
        draw_line(Vector2(-29+i*18,-22),Vector2(-15+i*15,30),metal,7,true)
    draw_circle(Vector2(0,-19),21,Color("ff9d53"))
    draw_circle(Vector2(-11,-25),7,Color("fff1d9"))
    draw_circle(Vector2(11,-25),7,Color("fff1d9"))
    draw_circle(Vector2(-11,-25),3,Color("4f2c37"))
    draw_circle(Vector2(11,-25),3,Color("4f2c37"))
    if warning>0:
        var marker:Vector2=marked-global_position
        draw_arc(marker,72,0,TAU,50,Color(1,.6,.29,.85),4,true)
        draw_line(Vector2.ZERO,marker,Color(.93,.49,.28,.45),3,true)
        draw_string(ThemeDB.fallback_font,marker+Vector2(-53,-83),
            "MOLTEN STRIKE",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffe0b5"))
    draw_rect(Rect2(-33,-78,66,6),Color("3b2633"))
    draw_rect(Rect2(-32,-77,64*health/max_health,4),metal)
