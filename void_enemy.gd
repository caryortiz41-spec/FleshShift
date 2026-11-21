extends Node2D
signal defeated(xp:int)
var health:=135.0
var max_health:=135.0
var clock:=0.0
var warning:=0.0
var cooldown:=.8
var target:CharacterBody2D
var marked:=Vector2.ZERO
var origin:=Vector2.ZERO
var flash:=0.0
func _ready()->void:
    origin=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("void_enemy")
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    position=origin+Vector2(sin(clock*.85)*20,sin(clock*1.7)*14)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0 and is_instance_valid(target) and target.global_position.distance_to(marked)<70:
            target.take_damage(26)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<500:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.35
            warning=.95
            marked=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    health=maxf(0,health-amount)
    flash=.15
    if health<=0:
        defeated.emit(70)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var tint:Color=Color("ffffff") if flash>0 else Color("c49ae7")
    for i in range(6):
        var a:float=TAU*float(i)/6+clock*.5
        var pos:Vector2=Vector2.from_angle(a)*(30+7*sin(clock*3+i))
        draw_colored_polygon(PackedVector2Array([
            pos+Vector2(-12,-22),pos+Vector2(16,-8),pos+Vector2(0,20)
        ]),Color(.52,.36,.69,.65))
    draw_circle(Vector2(0,-14),26,Color("342743"))
    draw_circle(Vector2(-10,-19),7,tint)
    draw_circle(Vector2(10,-19),7,tint)
    if warning>0:
        var marker:Vector2=marked-global_position
        draw_arc(marker,70,0,TAU,50,Color(.85,.64,1,.77),4,true)
        draw_line(Vector2.ZERO,marker,Color(.76,.51,.96,.35),3,true)
        draw_string(ThemeDB.fallback_font,marker+Vector2(-62,-83),
            "REALITY RIP",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("f0d4ff"))
    draw_rect(Rect2(-32,-73,64,5),Color("2c263e"))
    draw_rect(Rect2(-31,-72,62*health/max_health,3),tint)
