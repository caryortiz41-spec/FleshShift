extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
signal defeated(xp:int)
signal entrance_finished
const MAX_HEALTH:=1050.0
const ENTRANCE_DURATION:=4.0
const REGEN_THRESHOLD:=MAX_HEALTH*.5
const REGEN_TARGET:=MAX_HEALTH*.75
const REGEN_WINDUP:=1.15
const REGEN_HEAL_DURATION:=1.45
const REGEN_TOTAL:=REGEN_WINDUP+REGEN_HEAL_DURATION
var health:float=MAX_HEALTH
var active:=false
var entrance_playing:=false
var entrance_complete:=false
var entrance_elapsed:=0.0
var phase:=1
var regeneration_used:=false
var regeneration_casting:=false
var regeneration_time:=0.0
var regeneration_start_health:=0.0
var regeneration_flash:=0.0
var clock:=0.0
var cooldown:=0.0
var warning:=0.0
var pattern:=0
var flash:=0.0
var _home:=Vector2.ZERO
var target:CharacterBody2D
var marked:=Vector2.ZERO
const WARP_WINDUP:=.83
const WARP_RECOVERY:=.35
var warp_clock:=0.0
var warp_warning:=0.0
var warp_recovery:=0.0
var warp_destination:=Vector2.ZERO
var warp_count:=0
# The final boss never holds a stable shape. Its limbs unravel, the chest
# pulses, and torn pieces visibly stitch together during restoration.
var reality_breath:float=0.0
var entropy_clock:float=0.0
var limb_clock:float=0.0
var warp_afterimage:float=0.0
func _ready()->void:
    _home=position
    visible=false
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("void_boss")
func begin_entrance()->void:
    if entrance_playing or entrance_complete:return
    entrance_playing=true
    entrance_elapsed=0
    position=_home+Vector2(0,-360)
    scale=Vector2(.18,.18)
    visible=true
func _process(delta:float)->void:
    clock+=delta
    reality_breath+=delta*(3.7 if phase==2 else 2.2)
    entropy_clock+=delta*(1.8 if regeneration_casting else 1.1)
    limb_clock+=delta*(11.0 if warning>0 or regeneration_casting else 5.0)
    warp_afterimage=maxf(0.0,warp_afterimage-delta)
    flash=maxf(0,flash-delta)
    regeneration_flash=maxf(0,regeneration_flash-delta)
    if entrance_playing:
        entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
        var p:float=clampf((entrance_elapsed/ENTRANCE_DURATION-.1)/.76,0,1)
        p=p*p*(3-2*p)
        position=_home+Vector2(0,-360*(1-p))
        scale=Vector2.ONE*lerpf(.18,1,p)
        if entrance_elapsed>=ENTRANCE_DURATION:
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
    if regeneration_casting:
        _advance_regeneration(delta)
        queue_redraw()
        return
    # Phase two is permanent after the one-time regeneration, even if the
    # spell restores health above the original 50% threshold.
    phase=2 if regeneration_used else 1
    if warp_warning>0:
        warp_warning=maxf(0,warp_warning-delta)
        if warp_warning<=0:
            position=warp_destination
            warp_recovery=WARP_RECOVERY
            warp_afterimage=.7
            cooldown=0
        queue_redraw()
        return
    if warp_recovery>0:
        warp_recovery=maxf(0,warp_recovery-delta)
        queue_redraw()
        return
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:_attack()
    else:
        cooldown+=delta
        warp_clock+=delta
        if warp_clock>(5.25 if phase==1 else 2.8) and is_instance_valid(target):
            _begin_warp()
            queue_redraw()
            return
        if cooldown>(2.45 if phase==1 else 1.38):
            cooldown=0
            warning=1.05 if phase==1 else .7
            pattern=(pattern+1)%3
            if is_instance_valid(target):marked=target.global_position
    queue_redraw()
func _begin_warp()->void:
    if regeneration_casting or warning>0 or not active:
        return
    warp_clock=0
    warp_count+=1
    var displacement:float=190.0 if warp_count%2 else -200.0
    warp_destination=Vector2(clampf(target.global_position.x+displacement,3155.0,3695.0),_home.y)
    if absf(warp_destination.x-position.x)<100:
        warp_destination.x=clampf(position.x-displacement*1.3,3155.0,3695.0)
    warp_warning=WARP_WINDUP
    cooldown=0

# Warning and impact use one geometry definition, including safe edges.
func warned_attack_contains(point:Vector2)->bool:
    var d:Vector2=point-global_position
    match pattern:
        0:return absf(d.x)<330.0 and absf(d.y)<195.0
        1:return d.length()<285.0
        2:return point.distance_to(marked)<91.0
    return false
func _attack()->void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    match pattern:
        0:target.take_damage(32 if phase==1 else 42)
        1:target.take_damage(30 if phase==1 else 41)
        2:target.take_damage(38 if phase==1 else 48)
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    if not active or regeneration_casting or warp_warning>0:return false
    var rel:Vector2=attacker-global_position
    var rect:=Rect2(-143,-295,286,318)
    var near:=Vector2(clampf(rel.x,rect.position.x,rect.end.x),clampf(rel.y,rect.position.y,rect.end.y))
    var diff:=near-rel
    return diff.length()<=reach and (omni or diff.x*facing>=-12)
func take_damage(amount:float)->void:
    if not active or regeneration_casting or warp_warning>0:return
    if not regeneration_used:
        # Prevent even a massive single hit from skipping the spell.
        health=maxf(REGEN_THRESHOLD,health-amount)
        flash=.16
        IMPACT_FX.spawn(self,amount,4.80,Color(0.83,0.57,1))
        if health<=REGEN_THRESHOLD:
            _begin_regeneration()
        return
    health=maxf(0,health-amount)
    flash=.16
    IMPACT_FX.spawn(self,amount,4.80,Color(0.83,0.57,1))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("void_boss")
        DEATH_FX.spawn(self,Color("d4a1ff"),2.2)
        defeated.emit(450)
        queue_free()

func _begin_regeneration()->void:
    if regeneration_used or regeneration_casting:
        return
    regeneration_used=true
    regeneration_casting=true
    regeneration_time=0.0
    regeneration_start_health=health
    warning=0.0
    cooldown=0.0
    phase=2
    warp_warning=0
    warp_recovery=0
    warp_clock=0
    regeneration_flash=.7

func _advance_regeneration(delta:float)->void:
    regeneration_time=minf(REGEN_TOTAL,regeneration_time+delta)
    if regeneration_time>=REGEN_WINDUP:
        var fraction:float=clampf(
            (regeneration_time-REGEN_WINDUP)/REGEN_HEAL_DURATION,0.0,1.0)
        var eased:float=fraction*fraction*(3.0-2.0*fraction)
        health=lerpf(regeneration_start_health,REGEN_TARGET,eased)
    if regeneration_time>=REGEN_TOTAL:
        regeneration_casting=false
        health=REGEN_TARGET
        regeneration_flash=1.0
        cooldown=0.0
        warning=0.0
        phase=2
func _draw()->void:
    var aura:Color=Color("fff5ff") if flash>0 else Color("bda0eb")
    var inhale:float=sin(reality_breath)*9
    var distortion:float=sin(limb_clock)*5.0
    var anticipation:float=1.0-warning/(1.05 if phase==1 else .7) if warning>0 else 0.0
    # Multiple fading versions of the boss briefly overlap after teleport.
    if warp_afterimage>0:
        for copy in range(3):
            var offset:float=(float(copy)-1.0)*42
            draw_colored_polygon(PackedVector2Array([
                Vector2(-119+offset,6),Vector2(-136+offset,-205),
                Vector2(offset,-317),Vector2(136+offset,-205),
                Vector2(119+offset,6)
            ]),Color(.73,.42,.95,.09*warp_afterimage/.7))
    # Nonphysical arms drift independently, tearing at their own endpoints.
    for limb in range(8):
        var side:float=-1.0 if limb%2==0 else 1.0
        var layer:float=float(limb/2)
        var base:Vector2=Vector2(side*(88+layer*11),-203+layer*44)
        var wriggle:float=sin(limb_clock*.65+limb)*23
        var tip:Vector2=base+Vector2(side*(43+wriggle),17-53*anticipation)
        draw_line(base,tip,Color(.63,.4,.82,.61),8,true)
        var fragment:float=fposmod(entropy_clock+float(limb)*.14,1.0)
        draw_circle(tip+Vector2(0,-fragment*28),5-fragment*2,
            Color(.89,.59,1,(1-fragment)*.69))
    if warp_warning>0:
        var destination:Vector2=warp_destination-global_position
        draw_arc(destination+Vector2(0,-175),86,0,TAU,65,Color(.92,.57,1,.82),6,true)
        draw_line(Vector2(0,-170),destination+Vector2(0,-170),Color(.88,.61,1,.4),4,true)
        draw_string(ThemeDB.fallback_font,Vector2(-105,-433),"REALITY WARP!",
            HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("f7dcff"))
    if warp_recovery>0:
        draw_arc(Vector2(0,-176),100,0,TAU,60,Color(.95,.74,1,.69),5,true)
    for ring in range(4):
        var r:float=82+ring*29
        draw_arc(Vector2(0,-177),r,0,TAU,60,Color(.6,.37,.84,.32),7,true)
        for shard in range(6):
            var a:float=TAU*shard/6+clock*(.14 if ring%2 else -.21)
            var pos:=Vector2(0,-177)+Vector2.from_angle(a)*r
            draw_line(pos,pos+Vector2.from_angle(a)*15,aura,5,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-126-inhale*.2,7),
        Vector2(-143-inhale,-215+distortion),
        Vector2(distortion,-324-inhale*.55),
        Vector2(143+inhale,-215-distortion),
        Vector2(126+inhale*.2,7)
    ]),Color("2e2440"))
    draw_circle(Vector2(0,-210),68+inhale*.4,aura)
    draw_circle(Vector2(0,-210),50+inhale*.24,Color("211b32"))
    for tear in range(7):
        var a:float=TAU*float(tear)/7+entropy_clock*.8
        var radius:float=54+10*sin(entropy_clock*3+tear)
        var p:Vector2=Vector2(0,-210)+Vector2.from_angle(a)*radius
        draw_line(p,p+Vector2.from_angle(a+.5)*12,
            Color(.83,.58,.97,.48),4,true)
    for eye in [-24.0,24.0]:
        var blink:bool=fposmod(clock+(0.4 if eye>0 else 0.0),5.3)<.16
        if blink:
            draw_line(Vector2(eye-12,-222),Vector2(eye+12,-222),
                Color("e7c8ff"),5,true)
        else:
            draw_circle(Vector2(eye+distortion*.4,-222+sin(clock*4+eye)*3),
                13,Color("e7c8ff"))
    draw_line(Vector2(-42,-163),Vector2(42,-163+sin(limb_clock)*4),
        Color("d8aaf7"),9,true)
    _draw_unmaking_anatomy()
    if regeneration_casting:
        # Prismatic sigils spiral inward while torn reality stitches itself
        # back around the boss. The green light makes healing unmistakable.
        var progress_t:float=regeneration_time/REGEN_TOTAL
        var glow:float=.35+.2*sin(clock*12)
        # Regeneration looks like disconnected chunks of the monster
        # reattaching, with healing seams converging on its heart.
        for piece in range(10):
            var a:float=TAU*float(piece)/10+clock*.4
            var distance:float=lerpf(164,58,progress_t)
            var piece_pos:Vector2=Vector2(0,-196)+Vector2.from_angle(a)*distance
            draw_line(piece_pos,Vector2(0,-196),
                Color(.4,1,.7,.14+.25*progress_t),2,true)
            draw_colored_polygon(PackedVector2Array([
                piece_pos+Vector2(-9,-11),
                piece_pos+Vector2(12,-4),
                piece_pos+Vector2(-2,15)
            ]),Color(.55,1,.71,.6+.3*progress_t))
        draw_circle(Vector2(0,-180),103,Color(.39,.98,.66,.12+glow*.3))
        for i in range(3):
            var radius:float=165-i*35+sin(clock*2+i)*10
            draw_arc(Vector2(0,-183),radius,0,TAU,68,
                Color(.48,1,.72,.50+.2*sin(clock*5+i)),6,true)
        for sigil in range(12):
            var a:float=TAU*float(sigil)/12-clock*(1.4+progress_t)
            var pos:=Vector2(0,-187)+Vector2.from_angle(a)*(167-progress_t*66)
            draw_colored_polygon(PackedVector2Array([
                pos+Vector2(-8,-13),pos+Vector2(12,-6),pos+Vector2(0,17)
            ]),Color(.58,1,.79,.8))
        var text_label:String="REALITY RESTORATION!" if regeneration_time<REGEN_WINDUP else "REGENERATING..."
        draw_string(ThemeDB.fallback_font,Vector2(-141,-434),
            text_label,HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("b9ffd5"))
        if regeneration_time>=REGEN_WINDUP:
            draw_string(ThemeDB.fallback_font,Vector2(-92,-404),
                "+%.0f HP" % (health-regeneration_start_health),
                HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("dbffe9"))
    elif regeneration_flash>0:
        draw_arc(Vector2(0,-180),105+(1-regeneration_flash)*55,
            0,TAU,60,Color(.63,1,.78,.75*regeneration_flash),6,true)
    if phase==2:
        for i in range(7):
            var a:float=TAU*i/7+clock*.9
            var pos:=Vector2(0,-190)+Vector2.from_angle(a)*160
            draw_circle(pos,7,Color(.95,.58,1,.75))
    if warning>0:
        var duration:float=1.05 if phase==1 else .7
        var charge:float=clampf(1.0-warning/duration,0,1)
        var ring:Color=Color(.85,.57,1,.55+.4*charge)
        var label:Color=Color("f8ddff")
        if pattern==0:
            # Full +/-195 vertical reach, not the old asymmetric -184..196.
            draw_rect(Rect2(-330,-195,660,390),Color(.7,.4,1,.1+.11*charge))
            draw_rect(Rect2(-330,-195,660,390),ring,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-155,-224),
                "REALITY RIP / EVADE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,label)
        elif pattern==1:
            draw_circle(Vector2.ZERO,285,Color(.6,.36,.9,.09+.10*charge))
            draw_arc(Vector2.ZERO,285,0,TAU,65,ring,5,true)
            draw_string(ThemeDB.fallback_font,Vector2(-130,-307),
                "VOID SHOCK / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,label)
        else:
            var aim:Vector2=marked-global_position
            draw_circle(aim,91,Color(.78,.4,1,.10+.1*charge))
            draw_arc(aim,91,0,TAU,60,ring,5,true)
            draw_string(ThemeDB.fallback_font,aim+Vector2(-92,-116),
                "ERASE / MOVE NOW",HORIZONTAL_ALIGNMENT_LEFT,-1,18,label)
        var origin:Vector2=marked-global_position if pattern==2 else Vector2.ZERO
        draw_arc(origin,24+27*(1.0-charge),0,TAU,36,
            Color(.98,.9,1,.55+.4*charge),4,true)
    draw_rect(Rect2(-154,-387,308,13),Color("2d223d"))
    draw_rect(Rect2(-150,-383,300*health/MAX_HEALTH,7),aura)

# v14.0 — the final body becomes an impossible many-limbed creature.
# The existing regeneration sigils are drawn AFTER this so they remain visible.
func _draw_unmaking_anatomy()->void:
    var breath:float=sin(reality_breath)*8
    var shiver:float=sin(limb_clock)*5
    var mending:float=1.0 if regeneration_casting else 0.0
    # Asymmetrical antlers and overlapping crystalline jaws suggest fragments
    # of every form that came before.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*44,-268+breath*.2),
            Vector2(side*65,-349+shiver),
            Vector2(side*98,-380+shiver),
            Vector2(side*82,-297+breath*.2)]),
            Color("b59bcf"))
        for limb in range(4):
            var y:float=-184+limb*49
            var twitch:float=sin(limb_clock*.42+limb+side)*12
            var elbow:Vector2=Vector2(side*(134+limb*4),y-21+twitch)
            var hand:Vector2=Vector2(side*(158+limb*4),y+22+twitch)
            draw_line(Vector2(side*78,y-13),elbow,
                Color(.55,.36,.74,.83),9,true)
            draw_line(elbow,hand,Color("c49ce4"),6,true)
            for digit in range(3):
                draw_line(hand,hand+Vector2(side*(10+digit*6),
                    10+digit*7),Color("e6c9fb"),2.8,true)
    # Many overlapping faceplates surround a dark central void.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-58,-251+breath*.15),
        Vector2(-24,-289+breath*.15),Vector2(34,-286),
        Vector2(64,-246),Vector2(46,-160),Vector2(-49,-157)]),
        Color("65517f"))
    for eye in [-39.0,-14.0,15.0,40.0]:
        draw_circle(Vector2(eye,-228+shiver*.2),8,Color("271d3e"))
        draw_circle(Vector2(eye,-228+shiver*.2),4+mending*2,
            Color("d8bdff") if eye<0 else Color("a5ffce"))
    # Six inward-pointing teeth and expanding cosmic heart.
    var mouth:float=8+absf(sin(entropy_clock*4))*10
    draw_colored_polygon(PackedVector2Array([
        Vector2(-34,-177),Vector2(36,-177),
        Vector2(28,-175+mouth),Vector2(-28,-175+mouth)]),
        Color("160e29"))
    for tooth in range(8):
        var x:float=-30+tooth*8
        draw_line(Vector2(x,-175),Vector2(x+2,-168+mouth*.4),
            Color("f1dfff"),2.8,true)
    draw_circle(Vector2(0,-84),24+breath*.3,
        Color("5a426b"))
    draw_circle(Vector2(0,-84),12+mending*5,
        Color("b9ffde") if regeneration_casting else Color("e6baff"))
    # A rotating ring of foreign body fragments marks the final phase.
    for fragment in range(13):
        var a:float=TAU*fragment/13+entropy_clock*.38
        var point:Vector2=Vector2(0,-157)+Vector2.from_angle(a)*135
        draw_colored_polygon(PackedVector2Array([
            point+Vector2(-5,-10),point+Vector2(6,-4),
            point+Vector2(0,11)]),
            Color(.64,.48,.86,.28+mending*.2))
