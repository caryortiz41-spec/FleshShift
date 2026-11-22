extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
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
# A colossal walking skeleton: ribs breathe apart, vertebrae flex, broken
# hands drag, and the spire rocks violently before each strike.
var rib_breath_clock:=0.0
var footstep_clock:=0.0
var bone_clatter_clock:=0.0
var jaw_clench_clock:=0.0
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
    rib_breath_clock+=delta*(3.2 if phase==2 else 2.15)
    footstep_clock+=delta*(7.8 if phase==2 else 4.6)
    bone_clatter_clock+=delta*(16.0 if warning>0 else 6.5)
    jaw_clench_clock+=delta*5.0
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
# A shared geometry contract makes each green warning a trustworthy
# representation of where the Bone Cathedral can actually hurt the player.
func warned_attack_contains(point:Vector2)->bool:
    var delta_pos:Vector2=point-global_position
    match pattern:
        0:return absf(delta_pos.x)<305.0 and absf(delta_pos.y)<175.0
        1:return delta_pos.length()<270.0
        2:return point.distance_to(marked)<83.0
    return false
func _attack()->void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    match pattern:
        0:target.take_damage(29 if phase==1 else 38)
        1:target.take_damage(27 if phase==1 else 36)
        2:target.take_damage(32 if phase==1 else 43)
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
    IMPACT_FX.spawn(self,amount,4.00,Color(0.8,1,0.82))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("bone_boss")
        DEATH_FX.spawn(self,Color("d9ffe0"),2.0)
        defeated.emit(350)
        queue_free()
func _draw()->void:
    var tint:Color=Color("ffffff") if flash>0 else Color("ccd8c8")
    var inhale:float=sin(rib_breath_clock)*8.0
    var stagger:float=sin(footstep_clock)*6.0
    var rattle:float=sin(bone_clatter_clock)*3.5
    var windup:float=1.0-warning/(1.05 if phase==1 else .78) if warning>0 else 0.0
    # Vertebrae articulate from head to pelvis while enormous bone
    # legs drag in alternating steps beneath the cathedral.
    for foot in [-1.0,1.0]:
        var shamble:float=sin(footstep_clock+(0.0 if foot<0 else PI))*18
        draw_line(Vector2(foot*68,-32),
            Vector2(foot*75+shamble,21+absf(shamble)*.3),
            Color("8bada5"),18,true)
        draw_line(Vector2(foot*75+shamble,21+absf(shamble)*.3),
            Vector2(foot*90+shamble*1.5,42+absf(shamble)*.2),
            tint,14,true)
        draw_circle(Vector2(foot*90+shamble*1.5,42+absf(shamble)*.2),
            13,Color("9cbab0"))
        # Cathedral arms unfold like swinging skeletal flying buttresses.
        var swing:float=sin(footstep_clock+foot)*20.0
        draw_line(Vector2(foot*116,-211),
            Vector2(foot*(163+swing),-110-35*windup),
            Color("dbe9d3"),15,true)
        draw_line(Vector2(foot*(163+swing),-110-35*windup),
            Vector2(foot*(178+swing),-35-85*windup),
            Color("9ebbac"),12,true)
        for claw in range(3):
            draw_line(Vector2(foot*(178+swing),-35-85*windup),
                Vector2(foot*(186+swing+claw*9),-15-80*windup+claw*9),
                tint,4,true)
    # A walking gothic cathedral made of ribcages, skulls and vertebrae.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-122-inhale*.2,-10),Vector2(-145-inhale,-215+stagger),
        Vector2(-70,-280+stagger*.5),Vector2(rattle,-350-inhale*.35),
        Vector2(70,-280-stagger*.5),Vector2(145+inhale,-215-stagger),
        Vector2(122+inhale*.2,-10)
    ]),Color("334b49"))
    for i in range(7):
        var x:float=-104+i*35
        var rib_spread:float=inhale*(.4+absf(x)/110.0)
        draw_line(Vector2(x+rib_spread,-20),
            Vector2(x*.55+rib_spread*.5,-244+stagger*.5),tint,12,true)
        draw_arc(Vector2(x*.55+rib_spread*.5,-228+stagger*.5),
            28+absf(inhale)*.22,PI,TAU,27,tint,6,true)
    draw_circle(Vector2(rattle,-257+stagger*.45),55+inhale*.18,tint)
    draw_circle(Vector2(-23+rattle,-268+stagger*.45),16,Color("233a39"))
    draw_circle(Vector2(23+rattle,-268+stagger*.45),16,Color("233a39"))
    var jaws:float=absf(sin(jaw_clench_clock))*8+windup*15
    draw_line(Vector2(-31+rattle,-216),Vector2(31+rattle,-216+jaws),
        Color("b3cdbf"),7,true)
    for tooth in range(5):
        var tx:float=-24+tooth*12
        draw_line(Vector2(tx+rattle,-216),
            Vector2(tx+rattle,-207+jaws),Color("f0f4e1"),3,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(0,-247),Vector2(-12,-224),Vector2(12,-224)
    ]),Color("263d3b"))
    draw_line(Vector2(rattle,-338),Vector2(rattle+stagger,-380-18*windup),
        tint,9,true)
    draw_line(Vector2(-40-rattle,-319),Vector2(40+rattle,-319),
        tint,9,true)
    if phase==2:
        for ring in range(3):
            draw_arc(Vector2(0,-200),110+ring*28,0,TAU,42,
                Color(.59,1,.72,.32),3,true)
    _draw_cathedral_anatomy()
    if warning>0:
        var duration:float=1.05 if phase==1 else .78
        var charge:float=clampf(1.0-warning/duration,0,1)
        var ring:Color=Color(.7,1,.76,.52+.43*charge)
        var caption_color:Color=Color("e1ffe5")
        if pattern==0:
            # +/-305 by +/-175, exactly matching the rib-sweep hit area.
            draw_rect(Rect2(-305,-175,610,350),Color(.58,.94,.69,.09+.12*charge))
            draw_rect(Rect2(-305,-175,610,350),ring,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-145,-201),
                "RIB SWEEP / EVADE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,caption_color)
        elif pattern==1:
            draw_circle(Vector2.ZERO,270,Color(.48,.84,.61,.08+.11*charge))
            draw_arc(Vector2.ZERO,270,0,TAU,60,ring,5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-160,-299),
                "BONE SHOCK / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,caption_color)
        else:
            var aim:Vector2=marked-global_position
            draw_circle(aim,83,Color(.52,.95,.5,.09+.12*charge))
            draw_arc(aim,83,0,TAU,54,ring,5,true)
            draw_string(ThemeDB.fallback_font,aim+Vector2(-95,-109),
                "BONE SPIRE / MOVE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,caption_color)
        var center:Vector2=marked-global_position if pattern==2 else Vector2.ZERO
        draw_arc(center,21+26*(1.0-charge),0,TAU,36,
            Color(.84,1,.8,.55+.41*charge),3,true)
    draw_rect(Rect2(-150,-391,300,14),Color("233a36"))
    draw_rect(Rect2(-147,-388,294*health/MAX_HEALTH,7),tint)

# v14.0 — bone architecture is fully part of the monster, not background.
func _draw_cathedral_anatomy()->void:
    var breath:float=sin(rib_breath_clock)*8
    var rattle:float=sin(bone_clatter_clock)*4
    var wrath:float=1.0 if phase==2 else 0.0
    var ivory:Color=Color("e5e7d2")
    var crypt:Color=Color("536d65")
    # Rib buttresses jut out to form a walking Gothic cathedral.
    for side in [-1.0,1.0]:
        for tier in range(5):
            var y:float=-253+tier*42
            var width:float=67+tier*10+breath*.32
            draw_line(Vector2(side*38,y-25),
                Vector2(side*width,y+12+rattle*.1),ivory,8,true)
            draw_line(Vector2(side*width,y+12+rattle*.1),
                Vector2(side*(width+14),y+42),crypt,5,true)
            draw_circle(Vector2(side*width,y+12+rattle*.1),4,ivory)
        # Spires made from long femur shafts sweep above skull and shoulders.
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*66,-268),Vector2(side*88,-373-rattle),
            Vector2(side*114,-278)]),ivory)
        draw_line(Vector2(side*88,-318),Vector2(side*97,-278),
            crypt,3,true)
    # Rattling central sternum and vaulted rose-window sockets.
    for vertebra in range(10):
        var y:float=-257+vertebra*28
        draw_circle(Vector2(rattle*.2,y),5.5,ivory)
        for side in [-1.0,1.0]:
            draw_arc(Vector2(side*33,y+7),17,
                PI*.1 if side>0 else PI*1.1,
                PI*.9 if side>0 else PI*1.9,16,ivory,2.5,true)
    for eye in [-25.0,25.0]:
        draw_circle(Vector2(eye,-270),19,Color("263e36"))
        draw_circle(Vector2(eye,-270),9+wrath*3,
            Color("b8ffd0"))
    # Skull-crown, opening jaw and elongated fossil teeth.
    for crown in range(7):
        var x:float=-51+crown*17
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-8,-292),Vector2(x,-317-(crown%2)*18+rattle),
            Vector2(x+8,-292)]),ivory)
    var jaws:float=7+absf(sin(jaw_clench_clock))*9
    draw_colored_polygon(PackedVector2Array([
        Vector2(-39,-223),Vector2(41,-223),
        Vector2(31,-219+jaws),Vector2(-30,-219+jaws)]),
        Color("26392f"))
    for tooth in range(11):
        var x:float=-34+tooth*7
        draw_line(Vector2(x,-222),Vector2(x+2,-217+jaws*.45),
            ivory,3,true)
    if phase==2:
        for wisp in range(9):
            var a:float=TAU*wisp/9+clock*.42
            var pos:Vector2=Vector2(0,-215)+Vector2.from_angle(a)*125
            draw_circle(pos,4,Color(.65,1,.74,.52))
