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
    var inhale:float=sin(elapsed*3.2)*3.5
    var recoil:float=(1.0-warning/.85)*7.0 if warning>0 else 0.0
    var gagging:bool=warning>0 and warning<.42
    # Floating ink specters swell like lungs, drag tentacles, and
    # contract their mouths before spitting three dark pages.
    for tendril in range(5):
        var x:float=-27+tendril*14.0
        var whip:float=sin(elapsed*4.5+tendril*1.7)*12
        draw_line(Vector2(x,10),Vector2(x+whip,43+inhale),
            Color(.56,.45,.76,.55),4,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-25-inhale*.25,-27-recoil),Vector2(5,-39-inhale-recoil),
        Vector2(30+inhale*.25,-22-recoil),Vector2(23,26),Vector2(-16,34)
    ]),Color("2f294b"))
    draw_arc(Vector2(0,-recoil*.45),30+inhale,PI*.1,TAU-PI*.1,38,glow,6,true)
    if gagging:
        draw_circle(Vector2(0,11),7+4*sin(elapsed*20),Color("161024"))
        for bubble in range(4):
            var t:float=fposmod(elapsed*1.7+bubble*.28,1.0)
            draw_circle(Vector2(-10+bubble*7,5-t*36),
                2.5+t*3.0,Color(.71,.57,.95,.47*(1-t)))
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
