extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
signal defeated(xp:int)
signal entrance_finished
signal second_phase_requested
signal slam_impact_triggered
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
const SLAM_WINDUP:=0.53
const SLAM_HOLD:=0.22
const SLAM_STRIKE:=0.14
const SLAM_TOTAL:=SLAM_WINDUP+SLAM_HOLD+SLAM_STRIKE
var slam_playing:=false
var slam_elapsed:=0.0
var slam_impact_done:=false
var slam_glow:=0.0
var clock:=0.0
var cooldown:=0.0
var warning:=0.0
var pattern:=0
var flash:=0.0
var _home:=Vector2.ZERO
var target:CharacterBody2D
var marked:=Vector2.ZERO
# In the underforge, the Smith stalks and withdraws while lining up strikes.
const UNDERFORGE_MIN_X:=4920.0
const UNDERFORGE_MAX_X:=5490.0
var stride_clock:=0.0
var stride_direction:float=1.0
# Unlike clockwork enemies, the Smith is alive inside a heavy furnace suit:
# slow bellows, deliberate dragging steps and a hammer that shakes with heat.
var bellows_clock:float=0.0
var forge_piston_clock:float=0.0
var exhaust_clock:float=0.0
# Boss-scale counterplay: a sufficiently powerful strike can interrupt one
# regular hammer windup, but the furnace must cool before another interrupt.
# The scripted world-shattering phase transition is completely immune.
const HAMMER_INTERRUPT_THRESHOLD:=75.0
const HAMMER_INTERRUPT_LOCKOUT:=3.8
const HAMMER_RECOIL_DURATION:=.44
var hammer_interrupt_lockout:float=0.0
var hammer_recoil_time:float=0.0
var interrupted_hammer_count:int=0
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
    bellows_clock+=delta*(3.4 if phase==2 else 2.0)
    forge_piston_clock+=delta*(9.0 if warning>0 or slam_playing else 4.0)
    exhaust_clock+=delta*(2.1 if phase==2 else 1.25)
    flash=maxf(0,flash-delta)
    hammer_interrupt_lockout=maxf(0.0,hammer_interrupt_lockout-delta)
    hammer_recoil_time=maxf(0.0,hammer_recoil_time-delta)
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
    if slam_playing:
        _advance_slam(delta)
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
        _begin_slam()
        queue_redraw()
        return
    if phase==2 and warning<=0:
        _stride_underforge(delta)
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
func _stride_underforge(delta:float)->void:
    if phase!=2 or not active or phase_transition_locked or not is_instance_valid(target):
        return
    stride_clock+=delta
    var dx:float=target.global_position.x-position.x
    # Advance until striking range, then retreat to create space for the hammer.
    if absf(dx)>215:
        stride_direction=signf(dx)
    elif absf(dx)<145:
        stride_direction=-signf(dx) if absf(dx)>8 else stride_direction
    if absf(dx)<145 or absf(dx)>215:
        position.x=clampf(position.x+stride_direction*85*delta,
            UNDERFORGE_MIN_X,UNDERFORGE_MAX_X)

# The same geometry drives both the telegraph and resolved damage.
# Exact edges are safe, making warnings reliable even when dodging late.
func warned_attack_contains(point:Vector2)->bool:
    var relative:Vector2=point-global_position
    match pattern:
        0:return absf(relative.x)<320.0 and absf(relative.y)<185.0
        1:return relative.length()<280.0
        2:return point.distance_to(marked)<85.0
    return false
func _attack()->void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    match pattern:
        0:target.take_damage(31 if phase==1 else 39)
        1:target.take_damage(29 if phase==1 else 38)
        2:target.take_damage(35 if phase==1 else 45)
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
    # Trigger phase collapse first if this blow crossed its health gate.
    # Never cancel the scripted slam that opens the underforge.
    if warning>0.0 and amount>=HAMMER_INTERRUPT_THRESHOLD and hammer_interrupt_lockout<=0.0 and health>MAX_HEALTH*.5 and not slam_playing:
        warning=0.0
        cooldown=-.85
        hammer_interrupt_lockout=HAMMER_INTERRUPT_LOCKOUT
        hammer_recoil_time=HAMMER_RECOIL_DURATION
        interrupted_hammer_count+=1
    elif warning>0.0 and amount>=HAMMER_INTERRUPT_THRESHOLD and hammer_interrupt_lockout<=0.0 and phase==2 and not slam_playing:
        warning=0.0
        cooldown=-.55
        hammer_interrupt_lockout=HAMMER_INTERRUPT_LOCKOUT
        hammer_recoil_time=HAMMER_RECOIL_DURATION
        interrupted_hammer_count+=1
    flash=.17
    IMPACT_FX.spawn(self,amount,4.40,Color(1,0.61,0.37))
    if phase==1 and health<=MAX_HEALTH*.5 and not phase_transition_requested:
        phase_transition_requested=true
        phase_transition_locked=true
        warning=0.0
        cooldown=0.0
        _begin_slam()
        return
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("forge_boss")
        DEATH_FX.spawn(self,Color("ffad70"),2.0)
        defeated.emit(375)
        queue_free()
func _begin_slam()->void:
    # Half health locks attacks and starts the theatrical ground-strike.
    slam_playing=true
    slam_elapsed=0.0
    slam_impact_done=false
    slam_glow=0.0
    second_phase_requested.emit()

func _advance_slam(delta:float)->void:
    slam_elapsed=minf(SLAM_TOTAL,slam_elapsed+delta)
    slam_glow=clampf(slam_elapsed/(SLAM_WINDUP+SLAM_HOLD),0,1)
    if slam_elapsed>=SLAM_TOTAL and not slam_impact_done:
        slam_impact_done=true
        slam_playing=false
        flash=.45
        slam_impact_triggered.emit()

func resume_second_phase()->void:
    phase=2
    phase_transition_locked=false
    cooldown=0.0
    warning=0.0
    flash=.28
    slam_playing=false
    slam_glow=0.0

func _draw()->void:
    var metal:Color=Color("fff9e1") if flash>0 else Color("ad8075")
    var inhale:float=sin(bellows_clock)*7.5
    var hammer_tremor:float=sin(forge_piston_clock)*5.0
    var windup:float=1.0-warning/(1.0 if phase==1 else .73) if warning>0 else 0.0
    # Heavy feet and dragging joints: phase two strides in the Underforge.
    for side in [-1.0,1.0]:
        var step:float=sin(stride_clock*8+(0.0 if side<0 else PI))*12.0 if phase==2 else sin(clock*2+side)*2.5
        draw_line(Vector2(side*78,-36),Vector2(side*97+step,40+absf(step)*.2),
            Color("765d58"),20,true)
        draw_circle(Vector2(side*97+step,40+absf(step)*.2),15,
            Color("b58a75"))
        # Pistons on the shoulders compress before the next hammer strike.
        var pump:float=absf(sin(forge_piston_clock+side))*12
        draw_line(Vector2(side*106,-207),
            Vector2(side*(142+pump),-131-55*windup),
            Color("8d6660"),17,true)
        draw_circle(Vector2(side*(142+pump),-131-55*windup),
            12,Color("cf9673"))
    # Soot and embers leak from the hot, breathing furnace head.
    for ember in range(10):
        var t:float=fposmod(exhaust_clock+float(ember)*.12,1.0)
        var pos:Vector2=Vector2(-45+float(ember)*10+sin(clock*4+ember)*12,
            -293-115*t)
        draw_circle(pos,2.2+(1-t)*2.5,
            Color(1,.47+.25*(1-t),.16,(1-t)*.48))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-127-inhale*.15,-15),
        Vector2(-149-inhale,-230),
        Vector2(-65-inhale*.3,-284),
        Vector2(0,-350-inhale*.5),
        Vector2(65+inhale*.3,-284),
        Vector2(149+inhale,-230),
        Vector2(127+inhale*.15,-15)
    ]),Color("342a33"))
    for i in range(7):
        var x:float=-115+i*38
        draw_line(Vector2(x,-20),Vector2(x*.7,-253),metal,11,true)
    draw_circle(Vector2(0,-251),61+inhale*.45,Color("bd6a4b"))
    draw_circle(Vector2(0,-251),48+inhale*.25,Color("53333b"))
    for vent in range(6):
        var x:float=-38+vent*15
        draw_line(Vector2(x,-232),Vector2(x+sin(forge_piston_clock+vent)*3,-218),
            Color("ffb16c"),5,true)
    for eye in [-24.0,24.0]:
        draw_circle(Vector2(eye,-257),15,Color("ffd9a1"))
        draw_circle(Vector2(eye,-257),6,Color("4b3133"))
    # Animating the hammer separately means its strike visibly CAUSES the
    # arena break instead of the floor arbitrarily vanishing at half health.
    var recoil_offset:float=0.0
    if hammer_recoil_time>0.0:
        var strength:float=hammer_recoil_time/HAMMER_RECOIL_DURATION
        recoil_offset=sin(clock*42)*13*strength
    var hammer_head:=Vector2(153+hammer_tremor+recoil_offset,-270-absf(recoil_offset)*.7)
    var shaft_base:=Vector2(93,-96)
    if slam_playing:
        if slam_elapsed<SLAM_WINDUP:
            var w:float=slam_elapsed/SLAM_WINDUP
            w=w*w*(3-2*w)
            hammer_head=Vector2(lerpf(153,-70,w),lerpf(-270,-410,w))
            shaft_base=Vector2(lerpf(93,72,w),lerpf(-96,-178,w))
        elif slam_elapsed<SLAM_WINDUP+SLAM_HOLD:
            hammer_head=Vector2(-70,-410)
            shaft_base=Vector2(72,-178)
        else:
            var strike:float=clampf((slam_elapsed-SLAM_WINDUP-SLAM_HOLD)/SLAM_STRIKE,0,1)
            strike=strike*strike
            hammer_head=Vector2(lerpf(-70,75,strike),lerpf(-410,28,strike))
            shaft_base=Vector2(lerpf(72,75,strike),lerpf(-178,-97,strike))
    draw_line(shaft_base,hammer_head,Color("78656b"),17,true)
    draw_rect(Rect2(hammer_head+Vector2(-42,-26),Vector2(104,57)),Color("76575a"))
    draw_rect(Rect2(hammer_head+Vector2(-34,-15),Vector2(88,38)),Color("dc7b48"))
    # The active hammer has a furnace-hot edge and orbiting metal sparks.
    draw_line(hammer_head+Vector2(-31,20),
        hammer_head+Vector2(55,20),Color(1,.74,.35,.62),6,true)
    for spark in range(5):
        var a:float=TAU*float(spark)/5+clock*2.2
        var radius:float=47+sin(clock*6+spark)*7
        draw_circle(hammer_head+Vector2(8,0)+Vector2.from_angle(a)*radius,
            2.5,Color(1,.81,.42,.48))
    if slam_playing:
        var glow:float=slam_glow
        draw_circle(hammer_head+Vector2(10,0),39+11*sin(clock*24),
            Color(1,.55,.13,.1+.24*glow))
        draw_arc(hammer_head+Vector2(10,0),51,0,TAU,40,
            Color(1,.83,.42,.65*glow),4,true)
        for spark in range(9):
            var angle:float=TAU*float(spark)/9+clock*3
            var origin:Vector2=hammer_head+Vector2(10,0)+Vector2.from_angle(angle)*(53+glow*24)
            draw_circle(origin,2+glow*2,Color(1,.8,.36,.7*glow))
        var label:String="THE FIRST SMITH RAISES HIS HAMMER!"
        if slam_elapsed>=SLAM_WINDUP:
            label="THE FURNACE HAMMER IS CHARGED!"
        draw_string(ThemeDB.fallback_font,Vector2(-170,-443),
            label,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("ffdfa0"))
    if phase==2:
        for i in range(4):
            draw_line(Vector2(136+i*19,-260),Vector2(132+i*19,-329),
                Color(.98,.56,.26,.8),4,true)
    if hammer_recoil_time>0.0:
        var recoil_glow:float=hammer_recoil_time/HAMMER_RECOIL_DURATION
        for spark in range(12):
            var angle:float=TAU*float(spark)/12+clock*2
            var pos:Vector2=Vector2(90,-196)+Vector2.from_angle(angle)*(36+30*(1-recoil_glow))
            draw_line(pos,pos+Vector2.from_angle(angle)*16,
                Color(1,.7,.31,recoil_glow*.82),4,true)
        draw_string(ThemeDB.fallback_font,Vector2(-136,-422),
            "HAMMER STAGGERED",HORIZONTAL_ALIGNMENT_LEFT,-1,18,
            Color(1,.85,.59,recoil_glow))
    _draw_smith_anatomy()
    if warning>0:
        var duration:float=1.0 if phase==1 else .73
        var charge:float=clampf(1.0-warning/duration,0.0,1.0)
        var pulse:float=.45+.45*charge
        var aura:Color=Color(1,.64,.29,.17+.11*charge)
        var text_color:Color=Color("ffe0b9")
        if pattern==0:
            # Exactly the same +/-320 by +/-185 damage area as _attack.
            draw_rect(Rect2(-320,-185,640,370),aura)
            draw_rect(Rect2(-320,-185,640,370),Color(1,.68,.27,pulse),false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-174,-215),
                "FURNACE SWEEP  /  DODGE OUT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,text_color)
        elif pattern==1:
            draw_circle(Vector2.ZERO,280,Color(1,.48,.21,.10+.08*charge))
            draw_arc(Vector2.ZERO,280,0,TAU,60,Color(1,.7,.35,pulse),5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-150,-302),
                "HAMMER SHOCK  /  RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,text_color)
        else:
            var mark:Vector2=marked-global_position
            draw_circle(mark,85,Color(1,.53,.21,.11+.12*charge))
            draw_arc(mark,85,0,TAU,55,Color(1,.81,.37,pulse),5,true)
            draw_string(ThemeDB.fallback_font,mark+Vector2(-72,-109),
                "STAR HAMMER  /  MOVE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,text_color)
        # A shrinking ring is a consistent countdown for all three moves.
        var timing_origin:Vector2=marked-global_position if pattern==2 else Vector2.ZERO
        draw_arc(timing_origin,23+25*(1.0-charge),0,TAU,32,
            Color(1,.92,.64,.50+.4*charge),3,true)
    draw_rect(Rect2(-153,-390,306,13),Color("302734"))
    draw_rect(Rect2(-150,-385,300*health/MAX_HEALTH,7),metal)

# v14.0 — smith anatomy, added around the existing floor-smash hammer.
func _draw_smith_anatomy()->void:
    var heat:float=sin(bellows_clock)*6
    var piston:float=sin(forge_piston_clock)*7
    var brute:Color=Color("3d323a")
    var iron:Color=Color("8b7675")
    var flame:Color=Color("ffc08a")
    # Oversized horned forge helm and dark iron faceplate.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*44,-282),Vector2(side*79,-359+piston*.25),
            Vector2(side*93,-352+piston*.25),
            Vector2(side*72,-270)]),iron)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-66,-289),Vector2(-32,-321),
        Vector2(32,-321),Vector2(70,-287),
        Vector2(57,-214),Vector2(-56,-214)]),brute)
    draw_line(Vector2(-53,-288),Vector2(55,-288),Color("d58a68"),7,true)
    for eye in [-29.0,29.0]:
        draw_circle(Vector2(eye,-262),11,Color("2b222c"))
        draw_circle(Vector2(eye,-262),6,flame)
    # Piston cheek joints and vents belch heat with each mechanical breath.
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*70,-248),15,iron)
        draw_circle(Vector2(side*70,-248),5,flame)
        for rib in range(5):
            var y:float=-195+rib*34
            draw_line(Vector2(side*17,y),Vector2(side*(76+heat*.4),y+7),
                Color("a56a55"),7,true)
            draw_line(Vector2(side*30,y+4),Vector2(side*58,y+4),
                Color("f49d61"),2.7,true)
    # Continuous forged-plate torso ribbing reinforces giant scale.
    for plate in range(7):
        var x:float=-72+plate*24
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-8,-195),Vector2(x+7,-204),
            Vector2(x+19,-146),Vector2(x,-140)]),
            iron if plate%2==0 else Color("5f4d51"))
    # Glowing triangular furnace grille beneath the face.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-43,-220),Vector2(40,-220),Vector2(0,-170)]),
        Color("332b2e"))
    for vent in range(7):
        var x:float=-32+vent*11
        draw_line(Vector2(x,-211),Vector2(x+3,-199+heat*.3),
            flame,3,true)
    # Bellows-pumped smoke wisps are visible on both phases.
    for smoke in range(9):
        var lift:float=fposmod(exhaust_clock+smoke*.19,1)
        var x:float=-57+smoke*14+sin(clock+smoke)*7
        draw_circle(Vector2(x,-344-lift*59),
            4*(1-lift)+1,Color(.95,.55,.34,.35*(1-lift)))
    if phase==2:
        for blast in range(7):
            var x:float=-116+blast*40
            draw_line(Vector2(x,-16),Vector2(x,-34-absf(sin(clock*4+blast))*18),
                Color(.99,.56,.22,.65),4,true)
