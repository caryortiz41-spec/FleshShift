extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
signal defeated(xp:int)
signal entrance_finished
const MAX_HEALTH:=790.0
const ENTRANCE_DURATION:=3.5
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
# Large blows break the confectioner's sugar glaze mid-cast, but only
# occasionally: repeated hits cannot permanently silence a boss.
const SHELL_CRACK_THRESHOLD:=68.0
const SHELL_CRACK_LOCKOUT:=3.4
const SHELL_CRACK_DURATION:=.52
var shell_crack_lockout:float=0.0
var shell_crack_time:float=0.0
var shell_crack_count:int=0
func _ready()->void:
    _home=position
    visible=false
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("sugar_boss")
func begin_entrance()->void:
    if entrance_playing or entrance_complete:return
    entrance_playing=true
    entrance_elapsed=0
    position=_home+Vector2(0,-330)
    scale=Vector2(.34,.34)
    visible=true
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    shell_crack_lockout=maxf(0.0,shell_crack_lockout-delta)
    shell_crack_time=maxf(0.0,shell_crack_time-delta)
    if entrance_playing:
        entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
        var t:float=entrance_elapsed/ENTRANCE_DURATION
        var p:float=clampf((t-.1)/.75,0,1)
        p=p*p*(3-2*p)
        position=_home+Vector2(0,-330*(1-p))
        scale=Vector2.ONE*lerpf(.34,1,p)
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
        if cooldown>(2.5 if phase==1 else 1.6):
            cooldown=0
            warning=.95 if phase==1 else .7
            pattern=(pattern+1)%3
            if is_instance_valid(target):marked=target.global_position
    queue_redraw()
# Use one shared definition for the outlined warning and actual damage.
func warned_attack_contains(point:Vector2)->bool:
    var delta_pos:Vector2=point-global_position
    match pattern:
        0:return absf(delta_pos.x)<305.0 and absf(delta_pos.y)<175.0
        1:return delta_pos.length()<255.0
        2:return point.distance_to(marked)<77.0
    return false
func _attack()->void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    match pattern:
        0:target.take_damage(28 if phase==1 else 35)
        1:target.take_damage(25 if phase==1 else 34)
        2:target.take_damage(31 if phase==1 else 41)
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active:return false
    var rel:Vector2=attacker-global_position
    var rect:=Rect2(-124,-255,248,285)
    var near:=Vector2(clampf(rel.x,rect.position.x,rect.end.x),
        clampf(rel.y,rect.position.y,rect.end.y))
    var diff:=near-rel
    return diff.length()<=reach and (omni or diff.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active:return
    # The shell fractures only during a genuine visible attack warning.
    # Large hits still do full damage during the lockout, just no interrupt.
    if warning>0.0 and amount>=SHELL_CRACK_THRESHOLD and shell_crack_lockout<=0.0:
        warning=0.0
        cooldown=-.65
        shell_crack_lockout=SHELL_CRACK_LOCKOUT
        shell_crack_time=SHELL_CRACK_DURATION
        shell_crack_count+=1
    health=maxf(0,health-amount)
    flash=.15
    IMPACT_FX.spawn(self,amount,3.80,Color(1,0.74,0.83))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("sugar_boss")
        DEATH_FX.spawn(self,Color("ffb0d4"),1.7)
        defeated.emit(330)
        queue_free()
func _draw()->void:
    var tint:Color=Color("fff6e2") if flash>0 else Color("ff93b7")
    draw_colored_polygon(PackedVector2Array([
        Vector2(-92,-12),Vector2(-123,-186),Vector2(-75,-260),
        Vector2(0,-298),Vector2(75,-260),Vector2(123,-186),Vector2(92,-12)
    ]),Color("8c416b"))
    for i in range(6):
        var x:float=-82+i*33
        draw_line(Vector2(x,-40),Vector2(x+sin(clock*2+i)*9,-200),
            Color(.99,.67,.77,.45),9,true)
    draw_circle(Vector2(0,-199),69,tint)
    draw_circle(Vector2(0,-199),56,Color("743e62"))
    for eye in [-26.0,26.0]:
        draw_circle(Vector2(eye,-209),17,Color("fff9ec"))
        draw_circle(Vector2(eye+4,-210),7,Color("4f2949"))
    draw_arc(Vector2(0,-169),37,0,PI,30,Color("321f38"),9,true)
    for i in range(6):
        draw_line(Vector2(-42+i*15,-156),Vector2(-40+i*15,-141),Color("f9e7cf"),5,true)
    # Candy chef's tall white hat gradually cracks during phase two.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-53,-245),Vector2(-65,-318),Vector2(62,-318),Vector2(52,-245)
    ]),Color("f7e9e8"))
    draw_line(Vector2(-63,-278),Vector2(62,-278),Color("c96d95"),6,true)
    if phase==2:
        draw_line(Vector2(0,-316),Vector2(21,-280),Color("683355"),6,true)
    _draw_confectioner_anatomy()
    if shell_crack_time>0.0:
        var glaze:float=clampf(shell_crack_time/SHELL_CRACK_DURATION,0,1)
        for shard in range(15):
            var angle:float=TAU*float(shard)/15.0+clock*1.3
            var spread:float=78+75*(1.0-glaze)+float(shard%3)*11
            var pos:Vector2=Vector2(0,-176)+Vector2.from_angle(angle)*spread
            draw_colored_polygon(PackedVector2Array([
                pos+Vector2(-7,-9),pos+Vector2(8,-2),pos+Vector2(0,8)
            ]),Color(1,.78,.9,.73*glaze))
        draw_string(ThemeDB.fallback_font,Vector2(-105,-361),
            "SUGAR SHELL CRACKED",HORIZONTAL_ALIGNMENT_LEFT,-1,18,
            Color(1,.93,.78,glaze))
    if warning>0:
        var duration:float=.95 if phase==1 else .7
        var charge:float=clampf(1.0-warning/duration,0,1)
        var ring:Color=Color(1,.87,.58,.46+.45*charge)
        var label_color:Color=Color("ffefd5")
        if pattern==0:
            # The previous fill stopped 5px short of the actual vertical hitbox.
            draw_rect(Rect2(-305,-175,610,350),Color(.98,.54,.65,.12+.12*charge))
            draw_rect(Rect2(-305,-175,610,350),ring,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-165,-205),
                "CANDY SWEEP / EVADE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,label_color)
        elif pattern==1:
            draw_circle(Vector2.ZERO,255,Color(1,.68,.42,.10+.08*charge))
            draw_arc(Vector2.ZERO,255,0,TAU,60,ring,5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-144,-280),
                "SUGAR SHOCK / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,label_color)
        else:
            var aim:Vector2=marked-global_position
            draw_circle(aim,77,Color(1,.65,.26,.10+.12*charge))
            draw_arc(aim,77,0,TAU,55,ring,5,true)
            draw_string(ThemeDB.fallback_font,aim+Vector2(-72,-99),
                "SUGAR CRASH / MOVE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,label_color)
        var origin:Vector2=marked-global_position if pattern==2 else Vector2.ZERO
        draw_arc(origin,19+24*(1.0-charge),0,TAU,32,
            Color(1,.96,.75,.56+.38*charge),3,true)
    draw_rect(Rect2(-146,-353,292,13),Color("572b4a"))
    draw_rect(Rect2(-143,-348,286*health/MAX_HEALTH,7),tint)

# v13.9 — false-friendly chef dissolves into an enormous candy predator.
func _draw_confectioner_anatomy()->void:
    var rattle:float=sin(clock*3)*5
    var rage:float=1.0 if phase==2 else 0.0
    var glaze:Color=Color("fff1d9")
    # Jellybean shoulder pads, batter-smeared forearms and syrup claws.
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*97,-170+rattle),22,
            Color("b96995"))
        var elbow:=Vector2(side*149,-107+sin(clock*3+side)*11)
        var wrist:=Vector2(side*171,-25+sin(clock*5+side)*14)
        draw_line(Vector2(side*100,-165),elbow,Color("e69db3"),14,true)
        draw_line(elbow,wrist,Color("a95b80"),11,true)
        for finger in range(4):
            draw_line(wrist,wrist+Vector2(side*(11+finger*5),
                16+finger*6),glaze,3.2,true)
    # Dripping confectionery cap and candy-button asymmetrical coat.
    for drip in range(11):
        var x:float=-93+drip*18
        draw_line(Vector2(x,-100+rattle*.2),
            Vector2(x+sin(clock+drip)*3,-81+drip%3*11+rattle*.2),
            Color("f6c3d7"),5,true)
    for button in range(5):
        var x:float=15+button%2*19
        draw_circle(Vector2(x,-105+button*20),5,
            Color("ffdf94") if button%2==0 else Color("b6eddd"))
    # The smile hides a deep throat with two serrated rows of sugar teeth.
    var jaw:float=5+absf(sin(clock*4.6))*9+rage*10
    draw_colored_polygon(PackedVector2Array([
        Vector2(-47,-174),Vector2(48,-174),
        Vector2(40,-160+jaw),Vector2(-41,-160+jaw)]),
        Color("43233f"))
    for tooth in range(11):
        var x:float=-41+tooth*8
        draw_line(Vector2(x,-171),Vector2(x+3,-162+jaw*.37),
            glaze,3,true)
        draw_line(Vector2(x,-158+jaw),Vector2(x+2,-166+jaw*.7),
            glaze,2.4,true)
    # Chef hat sprouts eerie candle flames when enraged.
    for candle in range(6):
        var x:float=-48+candle*19
        draw_circle(Vector2(x,-320-rage*7+sin(clock*5+candle)*5),
            3+rage*3,Color("ffe3ae"))
    if phase==2:
        for candy in range(10):
            var a:float=TAU*candy/10+clock*.55
            var point:Vector2=Vector2(0,-176)+Vector2.from_angle(a)*118
            draw_circle(point,4,Color("ffdb9b"))
