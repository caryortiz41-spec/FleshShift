extends Node2D
signal defeated(xp:int)
signal entrance_finished
signal second_phase_requested
const MAX_HEALTH:=900.0
const ENTRANCE_DURATION:=3.8
var health:float=MAX_HEALTH
var active:=false
var entrance_playing:=false
var entrance_complete:=false
var entrance_elapsed:=0.0
var phase:=1
var phase_transition_requested:=false
var phase_transition_locked:=false
var clock:=0.0
var cooldown:=0.0
var warning:=0.0
var pattern:=0
var flash:=0.0
var _home:=Vector2.ZERO
var target:CharacterBody2D
var marked:=Vector2.ZERO
func _ready()->void:
    _home=position
    visible=false
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("forge_boss")
func begin_entrance()->void:
    if entrance_playing or entrance_complete:return
    entrance_playing=true
    entrance_elapsed=0
    position=_home+Vector2(0,-370)
    scale=Vector2(.31,.31)
    visible=true
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    if entrance_playing:
        entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
        var t:float=entrance_elapsed/ENTRANCE_DURATION
        var p:float=clampf((t-.1)/.75,0,1)
        p=p*p*(3-2*p)
        position=_home+Vector2(0,-370*(1-p))
        scale=Vector2.ONE*lerpf(.31,1,p)
        if t>=1:
            position=_home
            scale=Vector2.ONE
            entrance_playing=false
            entrance_complete=true
            entrance_finished.emit()
        queue_redraw()
        return
    if not active or phase_transition_locked:
        queue_redraw()
        return
    # Only move to phase two after the stage has played its floor-collapse.
    # Reaching half health pauses the combat and signals the stage once.
    if health<=MAX_HEALTH*.5 and phase==1 and not phase_transition_requested:
        phase_transition_requested=true
        phase_transition_locked=true
        warning=0.0
        cooldown=0.0
        second_phase_requested.emit()
        queue_redraw()
        return
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:_attack()
    else:
        cooldown+=delta
        if cooldown>(2.5 if phase==1 else 1.55):
            cooldown=0
            warning=1.0 if phase==1 else .73
            pattern=(pattern+1)%3
            if is_instance_valid(target):marked=target.global_position
    queue_redraw()
func _attack()->void:
    if not is_instance_valid(target):return
    var d:Vector2=target.global_position-global_position
    if pattern==0 and absf(d.x)<320 and absf(d.y)<185:
        target.take_damage(31 if phase==1 else 39)
    elif pattern==1 and d.length()<280:
        target.take_damage(29 if phase==1 else 38)
    elif pattern==2 and target.global_position.distance_to(marked)<85:
        target.take_damage(35 if phase==1 else 45)
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active:return false
    var rel:Vector2=attacker-global_position
    var r:=Rect2(-140,-285,280,309)
    var nearest:=Vector2(clampf(rel.x,r.position.x,r.end.x),clampf(rel.y,r.position.y,r.end.y))
    var diff:=nearest-rel
    return diff.length()<=reach and (omni or diff.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active or phase_transition_locked:return
    # Phase one cannot be burst past the scripted collapse with a super.
    if phase==1:
        health=maxf(MAX_HEALTH*.5,health-amount)
    else:
        health=maxf(0,health-amount)
    flash=.17
    if phase==1 and health<=MAX_HEALTH*.5 and not phase_transition_requested:
        phase_transition_requested=true
        phase_transition_locked=true
        warning=0.0
        cooldown=0.0
        second_phase_requested.emit()
        return
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("forge_boss")
        defeated.emit(375)
        queue_free()
func resume_second_phase()->void:
    phase=2
    phase_transition_locked=false
    cooldown=0.0
    warning=0.0
    flash=.28

func _draw()->void:
    var metal:Color=Color("fff9e1") if flash>0 else Color("ad8075")
    draw_colored_polygon(PackedVector2Array([
        Vector2(-127,-15),Vector2(-149,-230),Vector2(-65,-284),
        Vector2(0,-350),Vector2(65,-284),Vector2(149,-230),Vector2(127,-15)
    ]),Color("342a33"))
    for i in range(7):
        var x:float=-115+i*38
        draw_line(Vector2(x,-20),Vector2(x*.7,-253),metal,11,true)
    draw_circle(Vector2(0,-251),61,Color("bd6a4b"))
    draw_circle(Vector2(0,-251),48,Color("53333b"))
    for eye in [-24.0,24.0]:
        draw_circle(Vector2(eye,-257),15,Color("ffd9a1"))
        draw_circle(Vector2(eye,-257),6,Color("4b3133"))
    # The smith's hammer doubles as a crucible when it splits in phase two.
    draw_line(Vector2(93,-96),Vector2(153,-270),Color("78656b"),17,true)
    draw_rect(Rect2(113,-296,104,57),Color("76575a"))
    draw_rect(Rect2(121,-285,88,38),Color("dc7b48"))
    if phase==2:
        for i in range(4):
            draw_line(Vector2(136+i*19,-260),Vector2(132+i*19,-329),
                Color(.98,.56,.26,.8),4,true)
    if warning>0:
        if pattern==0:draw_rect(Rect2(-320,-180,640,355),Color(1,.48,.23,.17))
        elif pattern==1:draw_arc(Vector2.ZERO,280,0,TAU,60,Color(1,.65,.34,.75),5,true)
        else:
            var mark:Vector2=marked-global_position
            draw_arc(mark,85,0,TAU,55,Color(1,.81,.37,.89),5,true)
            draw_string(ThemeDB.fallback_font,mark+Vector2(-72,-100),"STAR HAMMER",
                HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("ffe0b9"))
    draw_rect(Rect2(-153,-390,306,13),Color("302734"))
    draw_rect(Rect2(-150,-385,300*health/MAX_HEALTH,7),metal)
