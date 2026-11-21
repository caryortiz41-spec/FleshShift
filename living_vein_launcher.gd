extends Node2D
## A rooted organic sac that pumps three visible blood pulses in a volley.
signal defeated(xp: int)
const BOLT_SCRIPT = preload("res://living_vein_bolt.gd")
var health := 90.0
var max_health := 90.0
var clock := 0.0
var warning := 0.0
var cooldown := 1.7
var volley_remaining := 0
var volley_clock := 0.0
var aim := Vector2.ZERO
var shot_direction := Vector2.RIGHT
var shot_count := 0
var flash := 0.0
var target: CharacterBody2D
var breathing_clock:float=0.0
var root_clock:float=0.0
var pressure_clock:float=0.0

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("living_vein_launcher")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D

func _process(delta: float) -> void:
    clock+=delta
    breathing_clock+=delta*(11.0 if warning>0 else 4.2)
    root_clock+=delta*3.5
    pressure_clock+=delta*(16.0 if volley_remaining>0 else 5.0)
    flash=maxf(0.0,flash-delta)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0.0:
        warning=maxf(0.0,warning-delta)
        if warning<=0.0:
            _begin_volley()
    elif volley_remaining>0:
        volley_clock-=delta
        if volley_clock<=0:
            _launch_beat()
            volley_remaining-=1
            volley_clock=0.22
    elif is_instance_valid(target):
        var dist := global_position.distance_to(target.global_position)
        if dist<485 and dist>70:
            cooldown-=delta
            if cooldown<=0:
                cooldown=3.6
                warning=.95
                aim=target.global_position+Vector2(0,-8)
    queue_redraw()

func _begin_volley() -> void:
    var start := global_position+Vector2(0,-51)
    shot_direction=(aim-start).normalized()
    if shot_direction.length_squared()<0.5:
        shot_direction=Vector2.RIGHT
    volley_remaining=3
    volley_clock=0.0

func _launch_beat() -> void:
    var bolt := Node2D.new()
    bolt.set_script(BOLT_SCRIPT)
    bolt.name="VeinPulse"
    get_parent().add_child(bolt)
    bolt.global_position=global_position+Vector2(0,-51)
    bolt.velocity=shot_direction*305.0
    bolt.phase=float(shot_count%3)*1.7
    shot_count+=1

func take_damage(amount: float) -> void:
    if health<=0:
        return
    health=maxf(0,health-amount)
    flash=.18
    if health<=0:
        defeated.emit(46)
        remove_from_group("enemy")
        remove_from_group("living_vein_launcher")
        queue_free()

func _draw() -> void:
    var throb := sin(breathing_clock)*4.0
    var pressure:float=1.0-warning/.95 if warning>0 else 0.0
    var rim := Color("ffd0bc") if flash>0 else Color("8f3d5d")
    # Dark roots permanently anchor the launcher to the ground.
    for side in [-1.0,1.0]:
        draw_line(Vector2(0,-16),Vector2(side*23,5),Color("562a43"),9,true)
        var twitch:float=sin(root_clock+side*2.1)*9.0
        draw_line(Vector2(side*23,5),Vector2(side*52+twitch,10),
            Color("71374d"),5,true)
        draw_line(Vector2(side*9,-29),
            Vector2(side*26+twitch,-58+throb),Color("9d5268"),5,true)
    # The heart's membrane swells like a working lung and spurts
    # tiny beads as it charges its three-beat volley.
    for drip in range(6):
        var t:float=fposmod(clock*.55+drip*.19,1.0)
        var x:float=-25+drip*10+sin(root_clock+drip)*4
        draw_circle(Vector2(x,-10+t*27),2.5,
            Color(.96,.39,.55,(1-t)*(.3+pressure*.45)))
    draw_circle(Vector2(0,-39),31.0+throb*.3+pressure*4,
        Color("361c33"))
    draw_circle(Vector2(0,-39),24.0+throb*.3,rim)
    draw_circle(Vector2(0,-40),15.0+throb*.4+pressure*3,
        Color("bf6379"))
    draw_circle(Vector2(0,-43),8.5+sin(pressure_clock)*2.0,
        Color("ffab8d"))
    for i in range(6):
        var a := TAU*float(i)/6.0+clock*.3
        var offset := Vector2.from_angle(a)*19.0
        draw_circle(Vector2(0,-39)+offset,4.0,Color("e98b98"))
    if warning>0.0:
        var strength := .5+.3*sin(clock*15)
        var local_aim := to_local(aim)
        draw_line(Vector2(0,-51),local_aim,Color(1,.35,.44,strength),3.4,true)
        draw_circle(local_aim,17,Color(1,.21,.37,.16))
        draw_arc(local_aim,18,0,TAU,36,Color(1,.46,.53,strength),3,true)
        draw_arc(Vector2(0,-39),45+4*sin(clock*16),0,TAU,30,
            Color(1,.4,.5,strength),4,true)
    elif volley_remaining>0:
        draw_arc(Vector2(0,-39),43,0,TAU,32,Color(.94,.35,.55,.45),3,true)
    draw_rect(Rect2(-29,-84,58,5),Color("2b1a2b"))
    draw_rect(Rect2(-28,-83,56*health/max_health,3),Color("ff8c9b"))
