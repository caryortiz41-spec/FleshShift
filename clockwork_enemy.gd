extends Node2D
signal defeated(xp:int)
const BOLT=preload("res://clockwork_bolt.gd")
var health:=100.0
var max_health:=100.0
var center:=Vector2.ZERO
var clock:=0.0
var cooldown:=.9
var warning:=0.0
var time_slow_factor:=1.0
var target:CharacterBody2D
var aim:=Vector2.RIGHT
var flash:=0.0
var numeral_enemy:=false
var glyph: String = "7"
func _ready()->void:
    center=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if numeral_enemy:
        max_health=78.0
        health=max_health
    add_to_group("enemy")
    add_to_group("clockwork_timed")
    add_to_group("clockwork_enemy")
func _process(delta:float)->void:
    var step:float=delta*time_slow_factor
    clock+=step
    flash=maxf(0,flash-delta)
    position=center+Vector2(sin(clock*.65)*18,sin(clock*1.2)*13)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-step)
        if warning<=0:
            _fire()
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<490:
        cooldown-=step
        if cooldown<=0:
            cooldown=2.4
            warning=.85
            var d:Vector2=target.global_position-global_position
            aim=d.normalized() if d.length()>1 else Vector2.RIGHT
    queue_redraw()
func _fire()->void:
    for angle in [-.23,.23]:
        var bolt:=Node2D.new()
        bolt.set_script(BOLT)
        get_parent().add_child(bolt)
        bolt.global_position=global_position
        bolt.velocity=aim.rotated(angle)*290
func take_damage(amount:float)->void:
    health=maxf(0,health-amount)
    flash=.18
    if health<=0:
        defeated.emit(54)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var tint:Color=Color("ffedcb") if flash>0 else Color("b68d58")
    if numeral_enemy:
        draw_circle(Vector2.ZERO,38,Color(.55,.37,.2,.28))
        draw_colored_polygon(PackedVector2Array([
            Vector2(-24,-30),Vector2(20,-32),Vector2(33,20),Vector2(-28,28)
        ]),Color("3a2c38"))
        draw_string(ThemeDB.fallback_font,Vector2(-18,17),glyph,
            HORIZONTAL_ALIGNMENT_LEFT,-1,53,Color("f2c876"))
        draw_arc(Vector2.ZERO,41,0,TAU,38,Color(.98,.72,.35,.62),4,true)
        if warning>0:
            draw_line(Vector2.ZERO,aim*350,Color(.99,.7,.3,.55),3,true)
        draw_rect(Rect2(-31,-64,62,5),Color("2e2624"))
        draw_rect(Rect2(-30,-63,60*health/max_health,3),tint)
        return
    draw_circle(Vector2.ZERO,36,Color(.55,.37,.2,.28))
    for i in range(8):
        var angle:float=TAU*float(i)/8+clock*.6
        draw_line(Vector2.from_angle(angle)*24,Vector2.from_angle(angle)*41,tint,9,true)
    draw_circle(Vector2.ZERO,28,Color("55433e"))
    draw_circle(Vector2.ZERO,18,tint)
    draw_circle(Vector2(-8,-4),6,Color("241f29"))
    draw_circle(Vector2(8,-4),6,Color("241f29"))
    if warning>0:
        draw_line(Vector2.ZERO,aim*360,Color(.99,.7,.33,.55),3,true)
        draw_arc(Vector2.ZERO,47,0,TAU,35,Color(.98,.7,.3,.8),3,true)
    draw_rect(Rect2(-31,-58,62,5),Color("2e2624"))
    draw_rect(Rect2(-30,-57,60*health/max_health,3),tint)
