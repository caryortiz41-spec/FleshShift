extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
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
# The Author edits its own position out of reality, then writes a new one.
const INK_SHIFT_WINDUP:=.9
const INK_SHIFT_RECOVERY:=.35
var ink_shift_clock:=0.0
var ink_shift_warning:=0.0
var ink_shift_recovery:=0.0
var ink_shift_destination:=Vector2.ZERO
var ink_shift_count:=0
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
    if ink_shift_warning>0:
        ink_shift_warning=maxf(0.0,ink_shift_warning-delta)
        if ink_shift_warning<=0:
            position=ink_shift_destination
            ink_shift_recovery=INK_SHIFT_RECOVERY
            cooldown=0.0
        queue_redraw()
        return
    if ink_shift_recovery>0:
        ink_shift_recovery=maxf(0.0,ink_shift_recovery-delta)
        queue_redraw()
        return
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _attack()
    else:
        cooldown+=delta
        ink_shift_clock+=delta
        if ink_shift_clock>(5.1 if phase==1 else 3.0) and is_instance_valid(target):
            _begin_ink_shift()
            queue_redraw()
            return
        if cooldown>(2.55 if phase==1 else 1.65):
            cooldown=0
            warning=.9 if phase==1 else .65
            pattern=(pattern+1)%2
    queue_redraw()
func _begin_ink_shift()->void:
    if not active or warning>0 or ink_shift_warning>0:
        return
    ink_shift_clock=0.0
    ink_shift_count+=1
    var side:float=1.0 if ink_shift_count%2 else -1.0
    ink_shift_destination=Vector2(
        clampf(target.global_position.x+side*175.0,2910.0,3250.0),_home.y)
    if absf(ink_shift_destination.x-position.x)<85.0:
        ink_shift_destination.x=clampf(position.x-side*180,2910.0,3250.0)
    ink_shift_warning=INK_SHIFT_WINDUP
    cooldown=0.0

func warned_attack_contains(point:Vector2)->bool:
    var offset:Vector2=point-global_position
    if pattern==0:
        return absf(offset.x)<345.0 and absf(offset.y)<135.0
    return offset.length()<270.0
func _attack()->void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    target.take_damage(
        (26 if phase==1 else 34) if pattern==0
        else (22 if phase==1 else 31))
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active or ink_shift_warning>0:
        return false
    var rel:Vector2=attacker-global_position
    var bounds:=Rect2(-140,-265,280,290)
    var closest:=Vector2(clampf(rel.x,bounds.position.x,bounds.end.x),
        clampf(rel.y,bounds.position.y,bounds.end.y))
    var delta:=closest-rel
    return delta.length()<=reach and (omni or delta.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active or health<=0 or ink_shift_warning>0:
        return
    health=maxf(0,health-amount)
    flash=.2
    IMPACT_FX.spawn(self,amount,3.30,Color(0.86,0.68,1))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("library_boss")
        DEATH_FX.spawn(self,Color("dfb6ff"),1.65)
        defeated.emit(270)
        queue_free()
func _draw()->void:
    var tint:=Color("fff2ff") if flash>0 else Color("7a739f")
    if ink_shift_warning>0:
        var dest:Vector2=ink_shift_destination-global_position
        var fraction:float=1.0-ink_shift_warning/INK_SHIFT_WINDUP
        draw_circle(dest+Vector2(0,-180),67,Color(.53,.29,.79,.13+.18*fraction))
        draw_arc(dest+Vector2(0,-180),70,0,TAU,55,
            Color(.78,.55,1,.8),5,true)
        draw_line(Vector2(0,-177),dest+Vector2(0,-177),
            Color(.65,.47,.85,.44),4,true)
        draw_string(ThemeDB.fallback_font,Vector2(-88,-355),
            "INK REWRITE!",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("e5cdff"))
    if ink_shift_recovery>0:
        draw_arc(Vector2(0,-178),94,0,TAU,50,
            Color(.85,.65,1,.65),5,true)
    var inhale:float=sin(clock*2.0)*7
    var rise:=sin(clock*3)*6
    var spell:float=1.0-warning/(.9 if phase==1 else .65) if warning>0 else 0.0
    # Its robes inhale as though alive; loose sleeves and ink threads
    # drag behind the written body. During attacks, the quill arm rises.
    for strand in range(11):
        var x:float=-128+strand*25
        var drift:float=sin(clock*3+strand*.8)*15
        draw_line(Vector2(x,-50),Vector2(x+drift,35+absf(drift)),
            Color(.49,.35,.66,.45),4,true)
    var pen_y:float=-195-75*spell+sin(clock*4)*8
    draw_line(Vector2(92,-143),Vector2(141,pen_y),
        Color("a18aba"),17,true)
    draw_line(Vector2(141,pen_y),Vector2(173,pen_y-67),
        Color("d7c0f5"),8,true)
    draw_circle(Vector2(173,pen_y-67),6,Color("e3baff"))
    if ink_shift_warning>0:
        for drop in range(9):
            var a:float=TAU*float(drop)/9+clock*1.5
            var radius:float=80+18*sin(clock*6+drop)
            draw_circle(Vector2(0,-170)+Vector2.from_angle(a)*radius,
                4,Color(.63,.4,.85,.66))
    for i in range(7):
        var x:float=-100+float(i)*32
        draw_line(Vector2(x*.4,0),Vector2(x,-215+rise),
            Color("62547f"),10,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-110-inhale*.25,-30),Vector2(-140-inhale,-211+rise),
        Vector2(0,-272+rise-inhale*.45),
        Vector2(140+inhale,-211+rise),Vector2(110+inhale*.25,-30)
    ]),tint)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-81,-246+rise),Vector2(0,-298+rise),Vector2(81,-246+rise),
        Vector2(0,-202+rise)
    ]),Color("dbcaee"))
    var blink:bool=fposmod(clock,5.3)>.0 and fposmod(clock,5.3)<.13
    for eye in [-32.0,32.0]:
        if blink:
            draw_line(Vector2(eye-9,-159+rise),Vector2(eye+9,-159+rise),
                Color("211c39"),5,true)
        else:
            draw_circle(Vector2(eye,-159+rise),12,Color("211c39"))
            draw_circle(Vector2(eye,-159+rise),5,Color("f2d9ff"))
    for i in range(9):
        var x:float=-115+float(i)*28
        draw_line(Vector2(x,-62),Vector2(x+sin(clock*2+i)*18,-8),
            Color(.75,.65,.95,.65),3,true)
    _draw_author_anatomy()
    if warning>0:
        var duration:float=.9 if phase==1 else .65
        var charge:float=clampf(1.0-warning/duration,0,1)
        var border:Color=Color(.85,.75,1,.54+.42*charge)
        if pattern==0:
            draw_rect(Rect2(-345,-135,690,270),Color(.63,.41,1,.10+.13*charge))
            draw_rect(Rect2(-345,-135,690,270),border,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-158,-163),
                "INK REVISION / EVADE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,border)
        else:
            draw_circle(Vector2.ZERO,270,Color(.68,.50,1,.09+.11*charge))
            draw_arc(Vector2.ZERO,270,0,TAU,62,border,5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-158,-298),
                "ERASURE WAVE / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,border)
        draw_arc(Vector2.ZERO,22+28*(1.0-charge),0,TAU,38,
            Color(.96,.89,1,.55+.4*charge),3,true)
    draw_rect(Rect2(-145,-320,290,12),Color("201a36"))
    draw_rect(Rect2(-141,-316,282*health/MAX_HEALTH,6),Color("d4baf7"))

# v13.8 — levitating manuscript anatomy and a vicious living quill crown.
func _draw_author_anatomy()->void:
    var inhale:float=sin(clock*2.0)*6
    var charge:float=clampf(warning/.9,0,1)
    # A floating ring of annotated pages opens around the hood.
    for page in range(12):
        var angle:float=TAU*page/12+clock*.28
        var direction:Vector2=Vector2.from_angle(angle)
        var center:Vector2=Vector2(0,-164)+direction*(121+sin(clock*3+page)*11)
        draw_colored_polygon(PackedVector2Array([
            center+Vector2(-9,-14),center+Vector2(7,-12),
            center+Vector2(10,13),center+Vector2(-7,11)]),
            Color(.79,.7,.9,.33+charge*.12))
        for row in range(3):
            draw_line(center+Vector2(-5,-7+row*6),
                center+Vector2(5,-8+row*6),Color(.28,.17,.43,.55),1.3,true)
    # Manuscript ribbons and sleeve claws stretch over the existing body.
    for side in [-1.0,1.0]:
        var curl:float=sin(clock*3+side)*12
        for ribbon in range(3):
            var offset:float=float(ribbon)*14
            draw_line(Vector2(side*(81+offset),-153),
                Vector2(side*(106+offset)+curl,-12+offset+inhale),
                Color(.55,.43,.7,.68),5,true)
        var wrist:=Vector2(side*(119+curl),-35-charge*25)
        draw_line(Vector2(side*91,-139),wrist,Color("a88dbb"),9,true)
        for talon in range(4):
            draw_line(wrist,wrist+Vector2(side*(10+talon*5),
                15+talon*5),Color("e5d7f6"),2.8,true)
    # Quill halo pierces the hood at asymmetric angles.
    for quill in range(7):
        var x:float=-78+quill*26
        var tall:float=32+quill%3*15
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-6,-253+inhale),Vector2(x+3,-253-tall+inhale),
            Vector2(x+10,-250+inhale)]),
            Color("e4cafa") if quill%2==0 else Color("70587c"))
    # Central third eye and ink splitting the author's mouth.
    draw_circle(Vector2(0,-188+inhale),15,Color("251c38"))
    draw_circle(Vector2(0,-188+inhale),7+charge*3,Color("e2adfc"))
    var maw:float=6+absf(sin(ink_shift_clock*2+clock))*8+charge*8
    draw_colored_polygon(PackedVector2Array([
        Vector2(-32,-119),Vector2(31,-119),
        Vector2(25,-116+maw),Vector2(-24,-116+maw)]),
        Color("241630"))
    for tooth in range(10):
        var x:float=-28+tooth*6
        draw_line(Vector2(x,-118),Vector2(x+2,-113+maw*.4),
            Color("ebdcff"),2.3,true)
    if phase==2:
        for droplet in range(8):
            var a:float=TAU*droplet/8+clock*.8
            var point:Vector2=Vector2(0,-176)+Vector2.from_angle(a)*92
            draw_circle(point,4,Color(.64,.39,.89,.62))
