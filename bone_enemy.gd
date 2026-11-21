extends Node2D
## Rattling skulls launch telegraphed bone volleys at a fixed position.
signal defeated(xp:int)
var health:=115.0
var max_health:=115.0
var clock:=0.0
var warning:=0.0
var cooldown:=.7
var target:CharacterBody2D
var aiming:=Vector2.ZERO
var flash:=0.0
var origin:=Vector2.ZERO
func _ready()->void:
    origin=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("bone_enemy")
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    position=origin+Vector2(sin(clock*.8)*17,sin(clock*1.4)*10)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0 and is_instance_valid(target):
            if target.global_position.distance_to(aiming)<69:
                target.take_damage(20)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<455:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.6
            warning=.9
            aiming=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    health=maxf(0,health-amount)
    flash=.13
    if health<=0:
        defeated.emit(60)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var bone:Color=Color("ffffff") if flash>0 else Color("d2d8c4")
    draw_circle(Vector2(0,-18),36,bone)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-26,2),Vector2(26,2),Vector2(22,25),Vector2(-22,25)
    ]),bone)
    draw_circle(Vector2(-14,-23),11,Color("273a38"))
    draw_circle(Vector2(14,-23),11,Color("273a38"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(0,-6),Vector2(-8,6),Vector2(8,6)
    ]),Color("314439"))
    for i in range(5):
        var x:float=-20+i*10
        draw_line(Vector2(x,15),Vector2(x,27),Color("40534a"),3,true)
    if warning>0:
        var marker:Vector2=aiming-global_position
        draw_arc(marker,69,0,TAU,50,Color(.6,.98,.76,.78),4,true)
        draw_line(Vector2.ZERO,marker,Color(.54,.9,.7,.31),3,true)
        draw_string(ThemeDB.fallback_font,marker+Vector2(-48,-75),
            "BONE RAIN",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("d7ffe6"))
    draw_rect(Rect2(-34,-70,68,6),Color("243c38"))
    draw_rect(Rect2(-32,-69,64*health/max_health,4),bone)
