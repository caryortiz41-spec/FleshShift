extends Node2D
signal defeated(xp:int)
const BOLT=preload("res://library_ink_bolt.gd")
var health:=85.0
var max_health:=85.0
var center:=Vector2.ZERO
var elapsed:=0.0
var cooldown:=1.0
var warning:=0.0
var target:CharacterBody2D
var aim:=Vector2.RIGHT
var shot_count:=0
var flash:=0.0
func _ready()->void:
    center=position
    add_to_group("enemy")
    add_to_group("library_enemy")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta:float)->void:
    elapsed+=delta
    flash=maxf(0,flash-delta)
    position=center+Vector2(sin(elapsed*.9)*18,sin(elapsed*1.4)*20)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _fire()
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<470:
        cooldown-=delta
        if cooldown<=0:
            cooldown=3.2
            warning=.85
            var diff:Vector2=target.global_position-global_position
            aim=diff.normalized() if diff.length()>1 else Vector2.RIGHT
    queue_redraw()
func _fire()->void:
    for angle in [-.18,.0,.18]:
        var shot:=Node2D.new()
        shot.set_script(BOLT)
        shot.name="InkShard_%d" % shot_count
        get_parent().add_child(shot)
        shot.global_position=global_position
        shot.velocity=aim.rotated(angle)*290
        shot_count+=1
func take_damage(amount:float)->void:
    health=maxf(0,health-amount)
    flash=.15
    if health<=0:
        defeated.emit(48)
        remove_from_group("enemy")
        remove_from_group("library_enemy")
        queue_free()
func _draw()->void:
    var glow:=Color("f3ebff") if flash>0 else Color("a695d6")
    draw_colored_polygon(PackedVector2Array([
        Vector2(-25,-27),Vector2(5,-39),Vector2(30,-22),
        Vector2(23,26),Vector2(-16,34)
    ]),Color("2f294b"))
    draw_arc(Vector2.ZERO,30,PI*.1,TAU-PI*.1,38,glow,6,true)
    draw_circle(Vector2(-7,-10),6,Color("d7d1ff"))
    draw_circle(Vector2(12,-8),6,Color("d7d1ff"))
    for i in range(4):
        draw_line(Vector2(-30+i*20,26),Vector2(-37+i*22,50+sin(elapsed*3+i)*8),
            glow,3,true)
    if warning>0:
        draw_line(Vector2.ZERO,aim*420,Color(.75,.61,1,.4),2.5,true)
        for angle in [-.18,.18]:
            draw_line(Vector2.ZERO,aim.rotated(angle)*230,Color(.76,.6,1,.42),2,true)
        draw_arc(Vector2.ZERO,48,0,TAU,35,Color(.85,.73,1,.6),3,true)
    draw_rect(Rect2(-34,-62,68,6),Color("201e32"))
    draw_rect(Rect2(-33,-61,66*health/max_health,4),glow)
