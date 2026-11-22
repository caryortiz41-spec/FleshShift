extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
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
var warning_duration:=.85
var snare_impact_flash:=0.0
var flash:=0.0
var _home:=Vector2.ZERO
var target:CharacterBody2D
var clock_breath:float=0.0
var piston_clock:float=0.0
var ticking_hands:float=0.0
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
    clock_breath+=delta*(3.8 if phase==2 else 2.2)
    piston_clock+=delta*(14.0 if warning>0 else 7.0)
    ticking_hands+=delta*(4.6 if phase==2 else 2.4)
    flash=maxf(0,flash-delta)
    snare_impact_flash=maxf(0,snare_impact_flash-delta)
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
            pattern=(pattern+1)%3
            # Distinct, fair wind-up for the disabling attack, even in phase 2.
            warning_duration=(1.2 if phase==1 else 1.05) if pattern==2 else (.85 if phase==1 else .62)
            warning=warning_duration
    queue_redraw()
func warned_attack_contains(point:Vector2)->bool:
    var difference:Vector2=point-global_position
    match pattern:
        0:return absf(difference.x)<310.0 and absf(difference.y)<165.0
        1:return difference.length()<245.0
        2:return difference.length()<365.0
    return false
func _attack()->void:
    if pattern==2:
        # The snare ring still flashes even when the target escapes.
        snare_impact_flash=.42
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    match pattern:
        0:target.take_damage(27 if phase==1 else 34)
        1:target.take_damage(23 if phase==1 else 32)
        2:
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
    IMPACT_FX.spawn(self,amount,3.70,Color(1,0.79,0.46))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("clockwork_boss")
        DEATH_FX.spawn(self,Color("ffd28a"),1.75)
        defeated.emit(300)
        queue_free()
func _draw()->void:
    var tint:Color=Color("fff3d2") if flash>0 else Color("b38e5f")
    var inhale:float=sin(clock_breath)*5
    var lunge:float=1.0-warning/maxf(.01,warning_duration) if warning>0 else 0.0
    # The Clockkeeper's limbs are enormous pistons which slam together
    # faster as it becomes damaged, with bellows pumping in its chest.
    for piston in [-1.0,1.0]:
        var pump:float=absf(sin(piston_clock+piston))*24
        draw_line(Vector2(piston*83,-177),Vector2(piston*(119+pump),-70),
            Color("7a665a"),18,true)
        draw_line(Vector2(piston*(119+pump),-70),Vector2(piston*(90+12*lunge),12),
            tint,15,true)
        draw_circle(Vector2(piston*(119+pump),-70),11,Color("ead2a7"))
        draw_line(Vector2(piston*65,-9),Vector2(piston*(75+pump*.25),33),
            Color("554d4c"),17,true)
        draw_circle(Vector2(piston*(75+pump*.25),33),11,Color("a68b66"))
    for ring in range(4):
        var radius:float=95+ring*26+inhale*.25
        draw_arc(Vector2(0,-125),radius,0,TAU,60,
            Color(.78,.57,.28,.32),9,true)
        for i in range(8):
            var a:float=TAU*i/8+clock*(.19 if ring%2 else -.12)
            var origin:=Vector2(0,-125)+Vector2.from_angle(a)*radius
            draw_line(origin,origin+Vector2.from_angle(a)*15,tint,8,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-79-inhale*.15,-15),Vector2(-116-inhale,-209),
        Vector2(0,-273-inhale*.4),Vector2(116+inhale,-209),
        Vector2(79+inhale*.15,-15)
    ]),Color("383441"))
    draw_circle(Vector2(0,-176),50+inhale*.45,tint)
    draw_circle(Vector2(0,-176),37,Color("282936"))
    # Clock hands tick in abrupt intervals, not a smooth organic orbit.
    for gear in range(10):
        var a:float=TAU*gear/10+ticking_hands*.45
        var offset:Vector2=Vector2.from_angle(a)*65+Vector2(0,-176)
        draw_circle(offset,5,Color("e5b66d"))
    for i in range(12):
        var a:float=TAU*i/12
        draw_circle(Vector2(0,-176)+Vector2.from_angle(a)*31,2,Color("f4dfbb"))
    var hand_angle:float=floorf(ticking_hands*4)*PI/18
    draw_line(Vector2(0,-176),Vector2(0,-176)+Vector2.from_angle(hand_angle)*32,
        Color("f6d9a6"),4,true)
    draw_line(Vector2(0,-176),
        Vector2(0,-176)+Vector2.from_angle(hand_angle*3-PI*.5)*26,
        Color("f6d9a6"),3,true)
    _draw_clockkeeper_anatomy()
    if warning>0:
        for spark in range(9):
            var spark_angle:float=TAU*spark/9+clock*2
            var spark_pos:Vector2=Vector2.from_angle(spark_angle)*(120+24*lunge)
            draw_circle(spark_pos,3,Color(1,.81,.37,.65))
    if warning>0:
        var charge:float=clampf(1.0-warning/maxf(warning_duration,.01),0,1)
        var edge:Color=Color(1,.82,.47,.53+.42*charge)
        if pattern==0:
            draw_rect(Rect2(-310,-165,620,330),Color(.99,.7,.32,.09+.12*charge))
            draw_rect(Rect2(-310,-165,620,330),edge,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-155,-191),
                "GEAR CRUSH / EVADE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,edge)
        elif pattern==1:
            draw_circle(Vector2.ZERO,245,Color(.93,.66,.27,.08+.12*charge))
            draw_arc(Vector2.ZERO,245,0,TAU,60,edge,5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-157,-272),
                "CLOCK SHOCK / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,edge)
        else:
            # The full 365px boundary remains fixed. Clock hands sweep
            # towards zero, telling the player when the snare will fire.
            var fraction:float=clampf(warning/maxf(warning_duration,.01),0,1)
            var windup:float=1.0-fraction
            draw_circle(Vector2.ZERO,365,Color(.92,.54,.12,.065+.085*windup))
            draw_arc(Vector2.ZERO,365,0,TAU,76,
                Color(1,.77,.36,.48+.35*windup),5,true)
            draw_arc(Vector2.ZERO,330,-PI*.5,-PI*.5+TAU*windup,72,
                Color(1,.9,.58,.88),8,true)
            for hour in range(12):
                var angle:float=TAU*float(hour)/12
                var direction:=Vector2.from_angle(angle)
                draw_line(direction*345,direction*361,Color(1,.93,.71,.88),
                    5,true)
            var hand:Vector2=Vector2.from_angle(-PI*.5+TAU*windup)
            draw_line(Vector2.ZERO,hand*280,Color(1,.92,.64,.85),6,true)
            draw_string(ThemeDB.fallback_font,Vector2(-95,-287),
                "CLOCK SNARE",HORIZONTAL_ALIGNMENT_LEFT,-1,23,
                Color("ffe3a5"))
            draw_string(ThemeDB.fallback_font,Vector2(-31,-260),
                "%.1fs" % warning,HORIZONTAL_ALIGNMENT_LEFT,-1,21,
                Color("fff0c7"))
    if snare_impact_flash>0:
        var fade:float=snare_impact_flash/.42
        draw_arc(Vector2.ZERO,365+(1-fade)*55,0,TAU,80,
            Color(.99,.85,.47,.80*fade),12,true)
    if warning>0 and pattern!=2:
        var charge:float=clampf(1.0-warning/maxf(warning_duration,.01),0,1)
        draw_arc(Vector2.ZERO,20+28*(1.0-charge),0,TAU,36,
            Color(1,.95,.75,.56+.39*charge),3,true)
    draw_rect(Rect2(-144,-317,288,12),Color("302b2c"))
    draw_rect(Rect2(-141,-313,282*health/MAX_HEALTH,6),tint)

# v13.9 — clockwork deity body-art; all attack timing remains unchanged.
func _draw_clockkeeper_anatomy()->void:
    var wind:float=sin(clock_breath)*5
    var charge:float=clampf(warning/maxf(.1,warning_duration),0,1)
    # Cathedral-like bell shoulders and elongated iron claws.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*55,-225),Vector2(side*93,-275),
            Vector2(side*129,-229),Vector2(side*113,-151)]),
            Color("53444d"))
        draw_arc(Vector2(side*91,-208),27,PI*.05,PI*.95,20,
            Color("e8b878"),3,true)
        for finger in range(4):
            var x:float=side*(108+finger*10)
            draw_line(Vector2(side*100,-24),Vector2(x,10+finger*12),
                Color("dbb08b"),3,true)
    # Clock face beneath a separate ivory mask with multiple ticking eyes.
    for eye in [-41.0,41.0]:
        draw_circle(Vector2(eye,-197+wind*.2),15,Color("302731"))
        draw_circle(Vector2(eye,-197+wind*.2),7+charge*2,
            Color("ffe5b3"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-27,-149),Vector2(28,-149),
        Vector2(17,-105),Vector2(-18,-105)]),Color("423944"))
    for tooth in range(6):
        var x:float=-24+tooth*9
        draw_line(Vector2(x,-138),Vector2(x+3,-119),
            Color("d7a875"),3,true)
    # Smaller parasitic gears tick independently around the main dial.
    for cog in range(8):
        var a:float=TAU*cog/8+ticking_hands*.36
        var pos:Vector2=Vector2(0,-175)+Vector2.from_angle(a)*105
        draw_circle(pos,8,Color(.81,.65,.39,.63))
        draw_circle(pos,3,Color("39303a"))
        for tooth in range(4):
            var n:Vector2=Vector2.from_angle(TAU*tooth/4+clock*.35)
            draw_line(pos+n*7,pos+n*12,Color("f3d29c"),2,true)
    if phase==2:
        for spark in range(8):
            var a:float=TAU*spark/8+clock*.7
            draw_circle(Vector2(0,-170)+Vector2.from_angle(a)*141,
                4,Color(1,.81,.45,.52))
