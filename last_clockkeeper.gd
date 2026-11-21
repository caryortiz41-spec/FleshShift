extends Node2D
signal defeated(xp:int)
signal entrance_finished
const MAX_HEALTH:=700.0
const ENTRANCE_DURATION:=3.4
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
var _home:=Vector2.ZERO
var target:CharacterBody2D
func _ready()->void:
    _home=position
    visible=false
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("clockwork_boss")
func begin_entrance()->void:
    if entrance_playing or entrance_complete:
        return
    entrance_playing=true
    entrance_elapsed=0
    position=_home+Vector2(0,-360)
    scale=Vector2(.3,.3)
    visible=true
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    if entrance_playing:
        entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
        var t:float=entrance_elapsed/ENTRANCE_DURATION
        var p:float=clampf((t-.12)/.72,0,1)
        p=p*p*(3-2*p)
        position=_home+Vector2(0,-360*(1-p))
        scale=Vector2.ONE*lerpf(.3,1,p)
        rotation=sin(t*10)*.15*(1-p)
        if t>=1:
            position=_home
            scale=Vector2.ONE
            rotation=0
            entrance_playing=false
            entrance_complete=true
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
        if cooldown>(2.5 if phase==1 else 1.65):
            cooldown=0
            warning=.85 if phase==1 else .62
            pattern=(pattern+1)%3
    queue_redraw()
func _attack()->void:
    if not is_instance_valid(target):
        return
    var d:Vector2=target.global_position-global_position
    if pattern==0 and absf(d.x)<310 and absf(d.y)<165:
        target.take_damage(27 if phase==1 else 34)
    elif pattern==1 and d.length()<245:
        target.take_damage(23 if phase==1 else 32)
    elif pattern==2 and d.length()<365:
        # The third move is Clock Snare: temporal drag without an unfair stun.
        # It can be sidestepped or jumped out of range during the golden tell.
        target.apply_temporal_slow(2.3 if phase==1 else 2.7)
        target.take_damage(9 if phase==1 else 13)
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active:
        return false
    var rel:Vector2=attacker-global_position
    var r:=Rect2(-116,-255,232,277)
    var near:=Vector2(clampf(rel.x,r.position.x,r.end.x),
        clampf(rel.y,r.position.y,r.end.y))
    var diff:=near-rel
    return diff.length()<=reach and (omni or diff.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active:
        return
    health=maxf(0,health-amount)
    flash=.15
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("clockwork_boss")
        defeated.emit(300)
        queue_free()
func _draw()->void:
    var tint:Color=Color("fff3d2") if flash>0 else Color("b38e5f")
    for ring in range(4):
        var radius:float=95+ring*26
        draw_arc(Vector2(0,-125),radius,0,TAU,60,
            Color(.78,.57,.28,.32),9,true)
        for i in range(8):
            var a:float=TAU*i/8+clock*(.19 if ring%2 else -.12)
            var origin:=Vector2(0,-125)+Vector2.from_angle(a)*radius
            draw_line(origin,origin+Vector2.from_angle(a)*15,tint,8,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-79,-15),Vector2(-116,-209),Vector2(0,-273),
        Vector2(116,-209),Vector2(79,-15)
    ]),Color("383441"))
    draw_circle(Vector2(0,-176),50,tint)
    draw_circle(Vector2(0,-176),37,Color("282936"))
    for i in range(12):
        var a:float=TAU*i/12
        draw_circle(Vector2(0,-176)+Vector2.from_angle(a)*31,2,Color("f4dfbb"))
    draw_line(Vector2(0,-176),Vector2(24,-193),Color("f6d9a6"),4,true)
    draw_line(Vector2(0,-176),Vector2(0,-204),Color("f6d9a6"),3,true)
    if warning>0:
        if pattern==0:
            draw_rect(Rect2(-310,-150,620,310),Color(.99,.7,.32,.14))
        elif pattern==1:
            draw_arc(Vector2.ZERO,245,0,TAU,60,Color(.99,.75,.4,.62),5,true)
        else:
            # Warning halo shows the time-slow range before it hits.
            draw_circle(Vector2.ZERO,365,Color(.9,.57,.18,.12))
            for ring in range(3):
                draw_arc(Vector2.ZERO,270+ring*45,0,TAU,68,
                    Color(1,.81,.4,.56),4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-65,-290),
                "CLOCK SNARE",HORIZONTAL_ALIGNMENT_LEFT,-1,19,
                Color("ffe3a5"))
    draw_rect(Rect2(-144,-317,288,12),Color("302b2c"))
    draw_rect(Rect2(-141,-313,282*health/MAX_HEALTH,6),tint)
