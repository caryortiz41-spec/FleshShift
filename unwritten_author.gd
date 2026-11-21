extends Node2D
signal defeated(xp:int)
signal entrance_finished
const MAX_HEALTH:=650.0
const ENTRANCE_DURATION:=3.3
var health:float=MAX_HEALTH
var active:=false
var entrance_playing:=false
var entrance_complete:=false
var entrance_elapsed:=0.0
var phase:=1
var clock:=0.0
var cooldown:=0.0
var warning:=0.0
var pattern:=0
var flash:=0.0
var target:CharacterBody2D
var _home:=Vector2.ZERO
func _ready()->void:
    add_to_group("enemy")
    add_to_group("library_boss")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    _home=position
    visible=false
func begin_entrance()->void:
    if entrance_playing or entrance_complete:
        return
    entrance_playing=true
    entrance_elapsed=0
    visible=true
    position=_home+Vector2(0,-410)
    scale=Vector2(.18,.18)
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    if entrance_playing:
        entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
        var t:float=entrance_elapsed/ENTRANCE_DURATION
        var grow:float=clampf((t-.1)/.78,0,1)
        grow=grow*grow*(3-2*grow)
        scale=Vector2.ONE*lerpf(.18,1.0,grow)
        position=_home+Vector2(0,-410*(1-grow))
        if t>=1:
            entrance_playing=false
            entrance_complete=true
            scale=Vector2.ONE
            position=_home
            entrance_finished.emit()
        queue_redraw()
        return
    if not active:
        queue_redraw()
        return
    phase=2 if health<MAX_HEALTH*.5 else 1
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _attack()
    else:
        cooldown+=delta
        if cooldown>(2.55 if phase==1 else 1.65):
            cooldown=0
            warning=.9 if phase==1 else .65
            pattern=(pattern+1)%2
    queue_redraw()
func _attack()->void:
    if not is_instance_valid(target):
        return
    var offset:Vector2=target.global_position-global_position
    if pattern==0 and absf(offset.x)<345 and absf(offset.y)<135:
        target.take_damage(26 if phase==1 else 34)
    elif pattern==1 and offset.length()<270:
        target.take_damage(22 if phase==1 else 31)
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active:
        return false
    var rel:Vector2=attacker-global_position
    var bounds:=Rect2(-140,-265,280,290)
    var closest:=Vector2(clampf(rel.x,bounds.position.x,bounds.end.x),
        clampf(rel.y,bounds.position.y,bounds.end.y))
    var delta:=closest-rel
    return delta.length()<=reach and (omni or delta.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active or health<=0:
        return
    health=maxf(0,health-amount)
    flash=.2
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("library_boss")
        defeated.emit(270)
        queue_free()
func _draw()->void:
    var tint:=Color("fff2ff") if flash>0 else Color("7a739f")
    var rise:=sin(clock*3)*6
    for i in range(7):
        var x:float=-100+float(i)*32
        draw_line(Vector2(x*.4,0),Vector2(x,-215+rise),
            Color("62547f"),10,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-110,-30),Vector2(-140,-211+rise),Vector2(0,-272+rise),
        Vector2(140,-211+rise),Vector2(110,-30)
    ]),tint)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-81,-246+rise),Vector2(0,-298+rise),Vector2(81,-246+rise),
        Vector2(0,-202+rise)
    ]),Color("dbcaee"))
    for eye in [-32.0,32.0]:
        draw_circle(Vector2(eye,-159+rise),12,Color("211c39"))
        draw_circle(Vector2(eye,-159+rise),5,Color("f2d9ff"))
    for i in range(9):
        var x:float=-115+float(i)*28
        draw_line(Vector2(x,-62),Vector2(x+sin(clock*2+i)*18,-8),
            Color(.75,.65,.95,.65),3,true)
    if warning>0:
        if pattern==0:
            draw_rect(Rect2(-345,-135,690,270),Color(.63,.41,1,.17))
        else:
            draw_arc(Vector2.ZERO,270,0,TAU,62,Color(.83,.75,1,.62),5,true)
    draw_rect(Rect2(-145,-320,290,12),Color("201a36"))
    draw_rect(Rect2(-141,-316,282*health/MAX_HEALTH,6),Color("d4baf7"))
