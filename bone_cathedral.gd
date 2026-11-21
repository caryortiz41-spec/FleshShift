extends Node2D
signal defeated(xp:int)
signal entrance_finished
const MAX_HEALTH:=850.0
const ENTRANCE_DURATION:=3.8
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
var marked:=Vector2.ZERO
func _ready()->void:
    _home=position
    visible=false
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("bone_boss")
func begin_entrance()->void:
    if entrance_playing or entrance_complete:return
    entrance_playing=true
    entrance_elapsed=0
    position=_home+Vector2(0,-380)
    scale=Vector2(.25,.25)
    visible=true
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    if entrance_playing:
        entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
        var t:float=entrance_elapsed/ENTRANCE_DURATION
        var p:float=clampf((t-.1)/.75,0,1)
        p=p*p*(3-2*p)
        position=_home+Vector2(0,-380*(1-p))
        scale=Vector2.ONE*lerpf(.25,1,p)
        if t>=1:
            position=_home
            scale=Vector2.ONE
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
        if warning<=0:_attack()
    else:
        cooldown+=delta
        if cooldown>(2.55 if phase==1 else 1.65):
            cooldown=0
            warning=1.05 if phase==1 else .78
            pattern=(pattern+1)%3
            if is_instance_valid(target):marked=target.global_position
    queue_redraw()
func _attack()->void:
    if not is_instance_valid(target):return
    var d:Vector2=target.global_position-global_position
    if pattern==0 and absf(d.x)<305 and absf(d.y)<175:
        target.take_damage(29 if phase==1 else 38)
    elif pattern==1 and d.length()<270:
        target.take_damage(27 if phase==1 else 36)
    elif pattern==2 and target.global_position.distance_to(marked)<83:
        target.take_damage(32 if phase==1 else 43)
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active:return false
    var rel:Vector2=attacker-global_position
    var r:=Rect2(-135,-283,270,304)
    var nearest:=Vector2(clampf(rel.x,r.position.x,r.end.x),clampf(rel.y,r.position.y,r.end.y))
    var diff:=nearest-rel
    return diff.length()<=reach and (omni or diff.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active:return
    health=maxf(0,health-amount)
    flash=.17
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("bone_boss")
        defeated.emit(350)
        queue_free()
func _draw()->void:
    var tint:Color=Color("ffffff") if flash>0 else Color("ccd8c8")
    # A walking gothic cathedral made of ribcages, skulls and vertebrae.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-122,-10),Vector2(-145,-215),Vector2(-70,-280),
        Vector2(0,-350),Vector2(70,-280),Vector2(145,-215),Vector2(122,-10)
    ]),Color("334b49"))
    for i in range(7):
        var x:float=-104+i*35
        draw_line(Vector2(x,-20),Vector2(x*.55,-244),tint,12,true)
        draw_arc(Vector2(x*.55,-228),28,PI,TAU,27,tint,6,true)
    draw_circle(Vector2(0,-257),55,tint)
    draw_circle(Vector2(-23,-268),16,Color("233a39"))
    draw_circle(Vector2(23,-268),16,Color("233a39"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(0,-247),Vector2(-12,-224),Vector2(12,-224)
    ]),Color("263d3b"))
    draw_line(Vector2(0,-338),Vector2(0,-380),tint,9,true)
    draw_line(Vector2(-40,-319),Vector2(40,-319),tint,9,true)
    if phase==2:
        for ring in range(3):
            draw_arc(Vector2(0,-200),110+ring*28,0,TAU,42,
                Color(.59,1,.72,.32),3,true)
    if warning>0:
        if pattern==0:draw_rect(Rect2(-310,-170,620,340),Color(.58,.94,.69,.14))
        elif pattern==1:draw_arc(Vector2.ZERO,270,0,TAU,60,Color(.6,1,.76,.72),5,true)
        else:
            var aim:Vector2=marked-global_position
            draw_arc(aim,83,0,TAU,54,Color(.74,1,.7,.8),5,true)
            draw_string(ThemeDB.fallback_font,aim+Vector2(-67,-99),"BONE SPIRE",
                HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("e1ffe5"))
    draw_rect(Rect2(-150,-391,300,14),Color("233a36"))
    draw_rect(Rect2(-147,-388,294*health/MAX_HEALTH,7),tint)
