extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
signal defeated(xp:int)
signal entrance_finished
const MAX_HEALTH:=740.0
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
var frozen_target:=Vector2.ZERO
var fake_positions: Array[Vector2]=[]
const STEP_WINDUP:=0.68
const STEP_RECOVERY:=0.28
var step_clock:=0.0
var step_warning:=0.0
var step_recovery:=0.0
var step_destination:=Vector2.ZERO
var step_count:=0
var reflection_breath:float=0.0
var gesture_clock:float=0.0
var afterimage_remaining:float=0.0
func _ready()->void:
    _home=position
    visible=false
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("mirror_boss")
func begin_entrance()->void:
    if entrance_playing or entrance_complete:
        return
    entrance_playing=true
    entrance_elapsed=0
    position=_home+Vector2(0,-240)
    scale=Vector2(.12,1.8)
    visible=true
func _process(delta:float)->void:
    clock+=delta
    reflection_breath+=delta*(3.2 if phase==2 else 2.0)
    gesture_clock+=delta*(9.5 if warning>0 else 4.1)
    afterimage_remaining=maxf(0.0,afterimage_remaining-delta)
    flash=maxf(0,flash-delta)
    if entrance_playing:
        entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
        var t:float=entrance_elapsed/ENTRANCE_DURATION
        var grown:float=clampf((t-.1)/.78,0,1)
        grown=grown*grown*(3-2*grown)
        scale=Vector2(lerpf(.12,1,grown),lerpf(1.8,1,grown))
        position=_home+Vector2(0,-240*(1-grown))
        if t>=1:
            entrance_playing=false
            entrance_complete=true
            position=_home
            scale=Vector2.ONE
            entrance_finished.emit()
        queue_redraw()
        return
    if not active:
        queue_redraw()
        return
    phase=2 if health<MAX_HEALTH*.5 else 1
    if step_warning>0:
        step_warning=maxf(0,step_warning-delta)
        if step_warning<=0:
            position=step_destination
            step_recovery=STEP_RECOVERY
            afterimage_remaining=.65
            cooldown=0
        queue_redraw()
        return
    if step_recovery>0:
        step_recovery=maxf(0,step_recovery-delta)
        queue_redraw()
        return
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _attack()
    else:
        cooldown+=delta
        step_clock+=delta
        if step_clock>(4.4 if phase==1 else 2.65) and is_instance_valid(target):
            _begin_mirror_step()
            queue_redraw()
            return
        if cooldown>(2.4 if phase==1 else 1.55):
            cooldown=0
            warning=.95 if phase==1 else .7
            pattern=(pattern+1)%3
            if is_instance_valid(target):
                frozen_target=target.global_position
    queue_redraw()
func _begin_mirror_step()->void:
    if not active or warning>0:
        return
    step_clock=0.0
    step_count+=1
    var offset:float=160.0 if step_count%2 else -175.0
    step_destination=Vector2(clampf(target.global_position.x+offset,3070.0,3660.0),_home.y)
    if absf(step_destination.x-position.x)<95:
        step_destination.x=clampf(position.x-offset*1.35,3070.0,3660.0)
    step_warning=STEP_WINDUP
    cooldown=0.0

func warned_attack_contains(point:Vector2)->bool:
    var difference:Vector2=point-global_position
    match pattern:
        0:return absf(difference.x)<300.0 and absf(difference.y)<160.0
        1:return difference.length()<245.0
        2:return point.distance_to(frozen_target)<70.0
    return false
func _attack()->void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    match pattern:
        0:target.take_damage(28 if phase==1 else 36)
        1:target.take_damage(24 if phase==1 else 31)
        2:target.take_damage(32 if phase==1 else 39)
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active or step_warning>0:
        return false
    var rel:Vector2=attacker-global_position
    var bounds:=Rect2(-117,-258,234,285)
    var near:=Vector2(clampf(rel.x,bounds.position.x,bounds.end.x),
        clampf(rel.y,bounds.position.y,bounds.end.y))
    var diff:=near-rel
    return diff.length()<=reach and (omni or diff.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active or step_warning>0:
        return
    health=maxf(0,health-amount)
    flash=.16
    IMPACT_FX.spawn(self,amount,3.80,Color(0.6,0.95,1))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("mirror_boss")
        DEATH_FX.spawn(self,Color("b4f7ff"),1.8)
        defeated.emit(315)
        queue_free()
func _draw()->void:
    var tint:Color=Color("ffffff") if flash>0 else Color("a7def2")
    if step_warning>0:
        var destination:Vector2=step_destination-global_position
        draw_arc(destination+Vector2(0,-130),65,0,TAU,48,Color(.64,.94,1,.8),5,true)
        draw_line(Vector2(0,-130),destination+Vector2(0,-130),Color(.68,.91,1,.35),3,true)
        draw_string(ThemeDB.fallback_font,Vector2(-78,-354),"MIRROR STEP!",
            HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("d6f7ff"))
    if step_recovery>0:
        draw_arc(Vector2(0,-132),80,0,TAU,45,Color(.73,.97,1,.68),5,true)
    var wobble:float=sin(clock*3)*6
    var breath:float=sin(reflection_breath)*6.0
    var stutter:float=roundf(sin(gesture_clock)*2.0)*4.0
    var anticipation:float=1.0-warning/(.95 if phase==1 else .7) if warning>0 else 0.0
    # It briefly leaves overlapping fractured silhouettes after Mirror Step.
    if afterimage_remaining>0:
        for ghost in range(3):
            var offset:float=(-1 if ghost%2==0 else 1)*float(30+ghost*24)
            draw_colored_polygon(PackedVector2Array([
                Vector2(-95+offset,-18),Vector2(-124+offset,-200),
                Vector2(offset,-280),Vector2(125+offset,-200),
                Vector2(95+offset,-18)
            ]),Color(.46,.83,1,.07*afterimage_remaining/.65))
    # Five segmented arms hang at different angles and snap up in warning.
    for limb in range(5):
        var side:float=-1.0 if limb%2==0 else 1.0
        var anchor:Vector2=Vector2(side*(65+limb*7),-183+limb*28)
        var swing:float=sin(gesture_clock+limb*1.4)*16.0
        draw_line(anchor,
            anchor+Vector2(side*(36+swing),36-48*anticipation),
            Color(.45,.79,.95,.52),7,true)
        draw_circle(anchor+Vector2(side*(36+swing),36-48*anticipation),
            6,Color("c6f5ff"))
    # Dozens of glass panels fold into a many-faceted version of the player.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-98-breath*.25,-17),Vector2(-126-breath,-206+wobble),
        Vector2(stutter,-287+wobble-breath),
        Vector2(126+breath,-206+wobble),Vector2(98+breath*.25,-17)
    ]),Color("203b56"))
    for i in range(7):
        var x:float=-98+float(i)*32
        draw_line(Vector2(x,-31),Vector2(x*1.13,-208+wobble),
            Color(.45,.84,1,.44),4,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-72+stutter,-221+wobble),Vector2(stutter,-273+wobble-breath*.4),
        Vector2(72+stutter,-221+wobble),Vector2(stutter,-167+wobble)
    ]),tint)
    # Eyes twitch independently, producing a disturbing mismatch.
    var blink:bool=fposmod(clock,6.1)<.17
    for eye in [-30.0,30.0]:
        if blink:
            draw_line(Vector2(eye-12,-150+wobble),
                Vector2(eye+12,-150+wobble),Color("11263e"),6,true)
        else:
            draw_circle(Vector2(eye+stutter*.4,-150+wobble+sin(clock*5+eye)*3),
                12,Color("11263e"))
    for i in range(5):
        draw_line(Vector2(-75+i*38,-18),Vector2(-83+i*39,42+sin(clock*4+i)*7),
            Color(.57,.84,1,.6),4,true)
    _draw_other_self_anatomy()
    if warning>0:
        var duration:float=.95 if phase==1 else .7
        var charge:float=clampf(1.0-warning/duration,0,1)
        var edge:Color=Color(.75,.95,1,.54+.42*charge)
        if pattern==0:
            # Exact +/-300 by +/-160 area (previous warning missed 5px).
            draw_rect(Rect2(-300,-160,600,320),Color(.4,.8,1,.09+.12*charge))
            draw_rect(Rect2(-300,-160,600,320),edge,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-165,-188),
                "MIRROR SLASH / EVADE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,edge)
        elif pattern==1:
            draw_circle(Vector2.ZERO,245,Color(.52,.85,1,.09+.12*charge))
            draw_arc(Vector2.ZERO,245,0,TAU,60,edge,5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-135,-271),
                "REFLECTION BURST / OUT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,edge)
        else:
            var marker:Vector2=frozen_target-global_position
            draw_circle(marker,70,Color(.66,.92,1,.08+.13*charge))
            draw_arc(marker,70,0,TAU,50,edge,5,true)
            for a in range(4):
                draw_line(marker+Vector2.from_angle(a*TAU/4)*38,
                    marker+Vector2.from_angle(a*TAU/4)*65,edge,4,true)
            draw_string(ThemeDB.fallback_font,marker+Vector2(-99,-98),
                "ECHO STRIKE / MOVE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,edge)
        var timer_center:Vector2=frozen_target-global_position if pattern==2 else Vector2.ZERO
        draw_arc(timer_center,21+26*(1.0-charge),0,TAU,36,
            Color(.91,.99,1,.56+.4*charge),3,true)
    draw_rect(Rect2(-143,-318,286,12),Color("203449"))
    draw_rect(Rect2(-139,-314,279*health/MAX_HEALTH,6),tint)

# v13.9 — mirror doppelganger: split body, dangling crystalline talons.
func _draw_other_self_anatomy()->void:
    var breath:float=sin(reflection_breath)*5
    var glitch:float=roundf(sin(gesture_clock)*2)*4
    var charge:float=clampf(warning/.95,0,1)
    # Jagged transparent cape and multiple displaced broken-face shards.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*47,-194),Vector2(side*112,-234+breath),
            Vector2(side*152,-138),Vector2(side*117,5),
            Vector2(side*89,-52)]),Color(.35,.64,.79,.36))
        for cut in range(4):
            var yy:float=-199+cut*41
            draw_line(Vector2(side*(83+cut*4),yy),
                Vector2(side*(118+sin(clock+cut)*9),yy+17),
                Color(.76,.97,1,.48),3,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-53,-217),Vector2(-14,-262+breath),
        Vector2(37,-259),Vector2(51,-206),
        Vector2(33,-128),Vector2(-35,-126)]),Color("3d6b85"))
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*24,-186+glitch*.35),12,
            Color("102e46"))
        draw_circle(Vector2(side*24,-186+glitch*.35),6+charge,
            Color("e6fcff"))
    # Shattered reflection jaw, one half moves in a different direction.
    var gape:float=7+absf(sin(gesture_clock*.55))*7
    draw_colored_polygon(PackedVector2Array([
        Vector2(-29,-149),Vector2(30,-149),
        Vector2(25,-143+gape),Vector2(-21,-143+gape)]),
        Color("0c263d"))
    for tooth in range(8):
        var x:float=-26+tooth*7
        draw_line(Vector2(x,-147),Vector2(x+2,-142+gape*.6),
            Color("c5f2fd"),2,true)
    if phase==2:
        for shard in range(9):
            var a:float=TAU*shard/9+clock*.44
            var point:Vector2=Vector2(0,-164)+Vector2.from_angle(a)*112
            draw_colored_polygon(PackedVector2Array([
                point+Vector2(-5,-10),point+Vector2(6,-4),
                point+Vector2(0,10)]),Color(.76,.94,1,.42))
