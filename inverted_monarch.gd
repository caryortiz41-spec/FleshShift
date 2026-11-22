extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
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
var inversion_clock:float=0.0
var mantle_clock:float=0.0
var court_clock:float=0.0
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
    inversion_clock+=delta*(3.9 if phase==2 else 2.1)
    mantle_clock+=delta*(10.0 if warning>0 else 3.8)
    court_clock+=delta*1.7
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
func warned_attack_contains(point:Vector2)->bool:
    var offset:Vector2=point-global_position
    if pattern==0:
        return absf(offset.x)<330.0 and absf(offset.y)<140.0
    return offset.length()<260.0
func _attack()->void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    target.take_damage(
        (25.0 if phase==1 else 33.0) if pattern==0
        else (21.0 if phase==1 else 30.0))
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
    IMPACT_FX.spawn(self,amount,3.40,Color(0.78,0.67,1))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("gravity_boss")
        DEATH_FX.spawn(self,Color("c6afff"),1.7)
        defeated.emit(250)
        queue_free()
func _draw()->void:
    var pulse:=sin(clock*2.8)*8
    var inversion:float=sin(inversion_clock)*8.0
    var mantle:float=sin(mantle_clock)*13.0
    var anticipation:float=1.0-warning/(.95 if phase==1 else .7) if warning>0 else 0.0
    # Gravity pulls the king in two directions at once: levitating
    # strands, inverted spectral arms and a floating crown.
    for hand in [-1.0,1.0]:
        var pull:float=sin(mantle_clock+hand)*22
        draw_line(Vector2(hand*95,-165),
            Vector2(hand*(148+pull),-110-57*anticipation),
            Color("a99fda"),13,true)
        draw_circle(Vector2(hand*(148+pull),-110-57*anticipation),
            11,Color("ded3ff"))
    for mote in range(11):
        var a:float=TAU*float(mote)/11+court_clock
        var offset:Vector2=Vector2.from_angle(a)*(126+inversion*.6)
        draw_circle(Vector2(0,-165)+offset,4,
            Color(.75,.57,1,.43))
    var armor:=Color("f2f3ff") if flash>0 else Color("7c74b6")
    for i in range(9):
        var x:float=-116+float(i)*29
        draw_line(Vector2(x*.4,0),Vector2(x,-170+pulse),Color("69618b"),10,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-110-inversion*.25,-42),
        Vector2(-127-inversion,-195+pulse),
        Vector2(-68,-227+pulse+mantle*.25),
        Vector2(0,-207+pulse-inversion*.4),
        Vector2(75,-229+pulse-mantle*.25),
        Vector2(130+inversion,-195+pulse),
        Vector2(108+inversion*.25,-42)
    ]),armor)
    draw_circle(Vector2(0,-174+pulse),39+inversion*.3,
        Color("28223d"))
    for x in [-16.0,16.0]:
        draw_circle(Vector2(x,-179+pulse),7,Color("ecb7ff"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-76,-219+pulse),Vector2(-57,-279+pulse+mantle*.5),
        Vector2(-21,-232+pulse),Vector2(0,-296+pulse-inversion*.6),
        Vector2(26,-233+pulse),Vector2(59,-278+pulse-mantle*.5),
        Vector2(78,-217+pulse)
    ]),Color("d9c3f5"))
    _draw_monarch_anatomy()
    if warning>0:
        var duration:float=.95 if phase==1 else .7
        var charge:float=clampf(1.0-warning/duration,0,1)
        var halo:Color=Color(.85,.73,1,.53+.43*charge)
        if pattern==0:
            draw_rect(Rect2(-330,-140,660,280),Color(.77,.51,1,.10+.12*charge))
            draw_rect(Rect2(-330,-140,660,280),halo,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-168,-168),
                "INVERSION WAVE / ESCAPE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,halo)
        else:
            draw_circle(Vector2.ZERO,260,Color(.73,.54,1,.10+.1*charge))
            draw_arc(Vector2.ZERO,260,0,TAU,64,halo,5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-152,-289),
                "ROYAL GRAVITY / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,halo)
        draw_arc(Vector2.ZERO,20+28*(1.0-charge),0,TAU,36,
            Color(.94,.88,1,.58+.38*charge),3,true)
    draw_rect(Rect2(-142,-322,284,12),Color("241e37"))
    draw_rect(Rect2(-139,-319,278*health/MAX_HEALTH,6),Color("dbb9ff"))

# v13.8 — ornate gravity-cursed royal anatomy, without touching attack logic.
func _draw_monarch_anatomy()->void:
    var floating:float=sin(inversion_clock)*6
    var cloak:float=sin(mantle_clock)*13
    var charged:float=clampf(warning/.95,0,1)
    # Floating crown fragments orbit at different heights above the old crown.
    for shard in range(9):
        var theta:float=TAU*shard/9+court_clock*.42
        var dir:Vector2=Vector2.from_angle(theta)
        var origin:Vector2=Vector2(0,-252)+dir*(68+sin(clock*2+shard)*8)
        draw_colored_polygon(PackedVector2Array([
            origin+Vector2(-5,-10),origin+Vector2(5,-5),
            origin+Vector2(1,11)]),
            Color(.82,.72,1,.45+charged*.25))
    # Gold inlay and broken marble breastplate, breathing in two directions.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*21,-193+floating),
            Vector2(side*77,-199+cloak*.3),
            Vector2(side*91,-134),Vector2(side*42,-107)]),
            Color("4f4a76"))
        for engraved in range(4):
            var y:float=-182+engraved*17+floating*.2
            draw_line(Vector2(side*39,y),Vector2(side*(72-engraved*4),y+7),
                Color("d5c7fc"),2,true)
        # Hanging gravity-broken cape ribbons flutter independently.
        for ribbon in range(4):
            var x:float=side*(82+ribbon*12)
            draw_line(Vector2(side*70,-169),
                Vector2(x+sin(mantle_clock*.7+ribbon)*14,-23-ribbon*7),
                Color(.49,.41,.73,.65),5,true)
    # Faceplate with multiple sockets, an angular nose and toothed mouth.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-35,-197+floating),Vector2(-19,-219+floating),
        Vector2(23,-219+floating),Vector2(37,-196+floating),
        Vector2(24,-153+floating),Vector2(-24,-153+floating)]),
        Color("373047"))
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*16,-190+floating),10,Color("17182d"))
        draw_circle(Vector2(side*16,-190+floating),5+charged*2,
            Color("e5c1fa"))
    var speaking:float=2+absf(sin(court_clock*3))*4
    draw_line(Vector2(-18,-167+floating),
        Vector2(18,-167+floating+speaking),Color("b7a3e0"),4,true)
    for fang in range(6):
        var x:float=-15+fang*6
        draw_line(Vector2(x,-166+floating),Vector2(x+2,-160+speaking*.4+floating),
            Color("f1e4ff"),2,true)
    if phase==2:
        # Coronation by reversed gravity: inverted slivers gather below.
        for shard in range(7):
            var x:float=-112+shard*36
            draw_line(Vector2(x,-12),Vector2(x+sin(clock+shard)*9,29),
                Color(.76,.5,1,.47),3,true)
