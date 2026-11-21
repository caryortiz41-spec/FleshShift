extends Node2D
signal defeated(xp: int)
signal entrance_finished
const ENTRANCE_DURATION := 3.3
var entrance_playing := false
var entrance_elapsed := 0.0
var entrance_complete := false
var _throne_position := Vector2.ZERO
const MAX_HEALTH := 610.0
var health: float=MAX_HEALTH
var active:=false
var phase:=1
var clock:=0.0
var cooldown:=0.0
var warning:=0.0
var pattern:=0
var flash:=0.0
var target: CharacterBody2D
func _ready()->void:
    add_to_group("enemy")
    add_to_group("gravity_boss")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    _throne_position=position
    visible=false

func begin_entrance() -> void:
    if entrance_playing or entrance_complete:
        return
    entrance_playing=true
    entrance_elapsed=0.0
    visible=true
    position=_throne_position+Vector2(0,-640)
    rotation=PI
    scale=Vector2(.48,.48)
    queue_redraw()

func _advance_entrance(delta: float) -> void:
    entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
    var t: float=entrance_elapsed/ENTRANCE_DURATION
    # Inverted silhouette appears high overhead before rotating downward.
    var turn: float=clampf((t-.18)/.52,0,1)
    turn=turn*turn*(3-2*turn)
    rotation=PI*(1-turn)
    scale=Vector2.ONE*lerpf(.48,1.0,turn)
    var fall: float=clampf((t-.28)/.57,0,1)
    fall=1.0-pow(1.0-fall,3)
    var overshoot: float=26.0*sin((t-.84)*PI/.16) if t>.84 and t<1.0 else 0.0
    position=_throne_position+Vector2(0,lerpf(-640,0,fall)+overshoot)
    if t>=1.0:
        entrance_playing=false
        entrance_complete=true
        rotation=0.0
        scale=Vector2.ONE
        position=_throne_position
        entrance_finished.emit()

func _process(delta: float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    if entrance_playing:
        _advance_entrance(delta)
        queue_redraw()
        return
    if not active:
        queue_redraw()
        return
    phase=2 if health<MAX_HEALTH*.5 else 1
    if warning>0:
        warning-=delta
        if warning<=0:
            _attack()
    else:
        cooldown+=delta
        if cooldown>(2.7 if phase==1 else 1.7):
            cooldown=0
            warning=.95 if phase==1 else .7
            pattern=(pattern+1)%2
    queue_redraw()
func _attack()->void:
    if not is_instance_valid(target):
        return
    var offset:=target.global_position-global_position
    if pattern==0 and absf(offset.x)<330 and absf(offset.y)<140:
        target.take_damage(25.0 if phase==1 else 33.0)
    elif pattern==1 and offset.length()<260:
        target.take_damage(21.0 if phase==1 else 30.0)
func can_receive_attack_at(attacker: Vector2, reach: float, facing: float, omni: bool)->bool:
    if not active:
        return false
    var relative:=attacker-global_position
    var bounds:=Rect2(-130,-240,260,265)
    var closest:=Vector2(clampf(relative.x,bounds.position.x,bounds.end.x),
        clampf(relative.y,bounds.position.y,bounds.end.y))
    var delta:=closest-relative
    return delta.length()<=reach and (omni or delta.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active or health<=0:
        return
    health=maxf(0,health-amount)
    flash=.18
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("gravity_boss")
        defeated.emit(250)
        queue_free()
func _draw()->void:
    var pulse:=sin(clock*2.8)*8
    var armor:=Color("f2f3ff") if flash>0 else Color("7c74b6")
    for i in range(9):
        var x:float=-116+float(i)*29
        draw_line(Vector2(x*.4,0),Vector2(x,-170+pulse),Color("69618b"),10,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-110,-42),Vector2(-127,-195+pulse),Vector2(-68,-227+pulse),
        Vector2(0,-207+pulse),Vector2(75,-229+pulse),
        Vector2(130,-195+pulse),Vector2(108,-42)
    ]),armor)
    draw_circle(Vector2(0,-174+pulse),39,Color("28223d"))
    for x in [-16.0,16.0]:
        draw_circle(Vector2(x,-179+pulse),7,Color("ecb7ff"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-76,-219+pulse),Vector2(-57,-279+pulse),
        Vector2(-21,-232+pulse),Vector2(0,-296+pulse),
        Vector2(26,-233+pulse),Vector2(59,-278+pulse),
        Vector2(78,-217+pulse)
    ]),Color("d9c3f5"))
    if warning>0:
        if pattern==0:
            draw_rect(Rect2(-330,-140,660,280),Color(.77,.51,1,.15))
        else:
            draw_arc(Vector2.ZERO,260,0,TAU,64,Color(.85,.73,1,.6),5,true)
    draw_rect(Rect2(-142,-322,284,12),Color("241e37"))
    draw_rect(Rect2(-139,-319,278*health/MAX_HEALTH,6),Color("dbb9ff"))
