extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
signal defeated(xp:int)
const BOLT=preload("res://clockwork_bolt.gd")
var health:=100.0
var max_health:=100.0
var center:=Vector2.ZERO
var clock:=0.0
var cooldown:=.9
var warning:=0.0
var time_slow_factor:=1.0
var chrono_stasis_time:float=0.0
func apply_chrono_stasis(duration:float,factor:float=.40)->void:
    chrono_stasis_time=maxf(chrono_stasis_time,duration)
    time_slow_factor=minf(time_slow_factor,factor)

var target:CharacterBody2D
var aim:=Vector2.RIGHT
var flash:=0.0
var numeral_enemy:=false
var glyph: String = "7"
# Mechanical enemies have driven motions, not the organic breathing of spores.
var spring_compression:float=0.0
var jitter_clock:float=0.0
var motor_beat:float=0.0
# A solid hit during a shot warning can jar the gears out of alignment.
# Weaker pokes still inflict damage but do not indefinitely silence it.
const STAGGER_DAMAGE_THRESHOLD:=30.0
const STAGGER_DURATION:=.30
const STAGGER_RECOVERY:=.95
var stagger_remaining:float=0.0
var stagger_count:int=0
var misfire_sparks:float=0.0
# A committed shot pops the mechanical muzzle, then settles visibly.
const MUZZLE_RECOIL_DURATION:=.32
var muzzle_recoil:float=0.0
# Visual hit response independent of shot/muzzle recoil and chrono slow.
const BODY_HIT_RECOIL_DURATION:float=.30
var body_hit_recoil_time:float=0.0
var body_hit_recoil_strength:float=0.0
var body_hit_recoil_direction:float=1.0
func _ready()->void:
    center=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if numeral_enemy:
        max_health=78.0
        health=max_health
    add_to_group("enemy")
    add_to_group("clockwork_timed")
    add_to_group("clockwork_enemy")
func _process(delta:float)->void:
    if chrono_stasis_time>0.0:
        chrono_stasis_time=maxf(0.0,chrono_stasis_time-delta)
        if chrono_stasis_time==0.0:
            time_slow_factor=1.0
    var step:float=delta*time_slow_factor
    # The two warned bolt lanes must originate at the actual firing point.
    # Pause hover only during charge; mechanical motor/jitter keep animating.
    if warning<=0.0:
        clock+=step
    jitter_clock+=step*11.0
    motor_beat+=step*(14.0 if warning>0 else 7.0)
    spring_compression=maxf(0.0,spring_compression-delta*2.0)
    flash=maxf(0,flash-delta)
    misfire_sparks=maxf(0.0,misfire_sparks-delta)
    muzzle_recoil=maxf(0.0,muzzle_recoil-delta)
    body_hit_recoil_time=maxf(0.0,body_hit_recoil_time-delta)
    if stagger_remaining>0.0:
        stagger_remaining=maxf(0.0,stagger_remaining-delta)
        # Even when stagger finishes this frame, resume the regular
        # warning/cooldown on the following frame; no instant surprise bolt.
        queue_redraw()
        return
    if warning<=0.0:
        position=center+Vector2(sin(clock*.65)*18,sin(clock*1.2)*13)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-step)
        if warning<=0:
            _fire()
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<490:
        cooldown-=step
        if cooldown<=0:
            cooldown=2.4
            warning=.85
            spring_compression=1.0
            var d:Vector2=target.global_position-global_position
            aim=d.normalized() if d.length()>1 else Vector2.RIGHT
    queue_redraw()
func _fire()->void:
    muzzle_recoil=MUZZLE_RECOIL_DURATION
    spring_compression=1.0
    for angle in [-.23,.23]:
        var bolt:=Node2D.new()
        bolt.set_script(BOLT)
        get_parent().add_child(bolt)
        bolt.global_position=global_position
        bolt.velocity=aim.rotated(angle)*290
func take_damage(amount:float)->void:
    if health<=0.0:
        return
    # A heavy attack breaks an active firing tell. The new cooldown is
    # finite and applies only after warning was genuinely underway.
    if warning>0.0 and amount>=STAGGER_DAMAGE_THRESHOLD:
        warning=0.0
        stagger_remaining=STAGGER_DURATION
        cooldown=maxf(cooldown,STAGGER_RECOVERY)
        misfire_sparks=.42
        spring_compression=1.0
        stagger_count+=1
    health=maxf(0,health-amount)
    flash=.18
    body_hit_recoil_time=BODY_HIT_RECOIL_DURATION
    body_hit_recoil_strength=.30 if amount<32.0 else (.62 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        body_hit_recoil_direction=signf(global_position.x-target.global_position.x)
    IMPACT_FX.spawn(self,amount,1.00,Color(1,0.77,0.4))
    if health<=0:
        defeated.emit(54)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var tint:Color=Color("ffedcb") if flash>0 else Color("b68d58")
    if muzzle_recoil>0.0:
        var strength:float=muzzle_recoil/MUZZLE_RECOIL_DURATION
        var nozzle:Vector2=aim.normalized()*48
        for spark in range(7):
            var spread:float=(float(spark)-3.0)*.16
            var ray:Vector2=aim.rotated(spread).normalized()
            draw_line(nozzle+ray*6,nozzle+ray*(12+20*(1-strength)),
                Color(1,.92,.6,.8*strength),3,true)
        draw_circle(nozzle,10*strength,Color(1,.83,.4,.55*strength))
    var tick:float=sin(floorf(clock*6.0)*.92)*3.5
    var windup:float=1.0-warning/.85 if warning>0 else 0.0
    if misfire_sparks>0.0:
        var intensity:float=clampf(misfire_sparks/.42,0.0,1.0)
        for burst in range(7):
            var direction:Vector2=Vector2.from_angle(TAU*float(burst)/7.0+clock*3.8)
            var inner:Vector2=direction*23
            var outer:Vector2=direction*(34+12*(1.0-intensity))
            draw_line(inner,outer,Color(1.0,.75,.27,.85*intensity),3,true)
    # Rigid gears rock slightly, while crooked numerals bend more sharply.
    # Drawing-only transform never changes aim, collision or warning geometry.
    if body_hit_recoil_time>0.0:
        var weight:float=pow(body_hit_recoil_time/BODY_HIT_RECOIL_DURATION,2.0)*body_hit_recoil_strength
        var tilt:float=body_hit_recoil_direction*weight*(.23 if numeral_enemy else .10)
        draw_set_transform(Vector2(body_hit_recoil_direction*10.0*weight,3.0*weight),
            tilt,Vector2(1.0+.05*weight,1.0-(.09 if numeral_enemy else .14)*weight))
    if numeral_enemy:
        # Animated numerals jerk between crooked poses like broken digits.
        var bend:float=sin(motor_beat)*8
        var glitch:float=sin(jitter_clock)*3.5
        for limb in [-1.0,1.0]:
            draw_line(Vector2(limb*21,17),Vector2(limb*32+bend,38+tick),
                Color("8d6b4f"),6,true)
            draw_line(Vector2(limb*22,-16),Vector2(limb*42+glitch,-26+tick),
                Color("d6a36d"),5,true)
        if warning>0:
            for digit in range(5):
                var jitter:float=sin(clock*23+digit)*7
                draw_line(Vector2(-26+digit*13,-42),
                    Vector2(-26+digit*13+jitter,-49-windup*9),
                    Color("f9cf77"),3,true)
        draw_circle(Vector2.ZERO,38,Color(.55,.37,.2,.28))
        draw_colored_polygon(PackedVector2Array([
            Vector2(-24,-30),Vector2(20,-32),Vector2(33,20),Vector2(-28,28)
        ]),Color("3a2c38"))
        draw_string(ThemeDB.fallback_font,Vector2(-18+glitch,17+tick),glyph,
            HORIZONTAL_ALIGNMENT_LEFT,-1,53,Color("f2c876"))
        draw_arc(Vector2.ZERO,41,0,TAU,38,Color(.98,.72,.35,.62),4,true)
        draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
        if warning>0:
            draw_line(Vector2.ZERO,aim*350,Color(.99,.7,.3,.55),3,true)
        _draw_numeral_details()
        draw_rect(Rect2(-31,-64,62,5),Color("2e2624"))
        draw_rect(Rect2(-30,-63,60*health/max_health,3),tint)
        return
    # Walking clock gears rotate, stomp on articulated clockwork legs,
    # and snap spring-loaded arms back before releasing a bolt pair.
    var foot_phase:float=clock*9.0
    for foot in [-1.0,1.0]:
        var step:float=sin(foot_phase+(0.0 if foot<0 else PI))*9.0
        draw_line(Vector2(foot*15,14),Vector2(foot*27+step,39+absf(step)*.3),
            Color("806049"),8,true)
        draw_circle(Vector2(foot*27+step,39+absf(step)*.3),7,
            Color("bda278"))
        var arm_recoil:float=spring_compression*14.0
        draw_line(Vector2(foot*26,-8),
            Vector2(foot*(49-arm_recoil),-15+sin(clock*7+foot)*6),
            Color("aa8b63"),7,true)
        draw_circle(Vector2(foot*(49-arm_recoil),-15+sin(clock*7+foot)*6),5,
            Color("e7bf84"))
    draw_circle(Vector2(0,tick),36,Color(.55,.37,.2,.28))
    for i in range(8):
        var angle:float=TAU*float(i)/8+clock*(1.55 if warning>0 else .8)
        draw_line(Vector2.from_angle(angle)*24,Vector2.from_angle(angle)*41,tint,9,true)
    draw_circle(Vector2(0,tick),28+spring_compression*3,Color("55433e"))
    draw_circle(Vector2(0,tick),18,tint)
    for tooth in range(6):
        var a:float=TAU*tooth/6-clock*1.6
        draw_line(Vector2.from_angle(a)*8+Vector2(0,tick),
            Vector2.from_angle(a)*16+Vector2(0,tick),
            Color("f5daaa"),3,true)
    draw_circle(Vector2(-8,-4),6,Color("241f29"))
    draw_circle(Vector2(8,-4),6,Color("241f29"))
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if warning>0:
        draw_line(Vector2.ZERO,aim*360,Color(.99,.7,.33,.55),3,true)
        draw_arc(Vector2.ZERO,47,0,TAU,35,Color(.98,.7,.3,.8),3,true)
    _draw_gear_details()
    draw_rect(Rect2(-31,-58,62,5),Color("2e2624"))
    draw_rect(Rect2(-30,-57,60*health/max_health,3),tint)

# v13.6: living mechanical anatomy, separate clockwork and numeral identities.
func _draw_numeral_details()->void:
    var jitter:float=sin(jitter_clock)*4
    var pull:float=clampf(warning/.85,0,1)
    # Enormous brass calliper hands gesture beside a buckling numeral body.
    for side in [-1.0,1.0]:
        var joint:=Vector2(side*(34+jitter),-15-pull*7)
        draw_circle(joint,6,Color("f3c57b"))
        draw_line(joint,joint+Vector2(side*(8+pull*7),15-pull*9),
            Color("b88c68"),5,true)
        for tip in range(3):
            draw_line(joint+Vector2(side*(8+pull*7),15-pull*9),
                joint+Vector2(side*(14+tip*5),23-pull*12+tip*2),
                Color("f7dcaa"),2,true)
    # Broken outer dial and floating numerals visually distinguish this foe.
    for index in range(9):
        var angle:float=TAU*float(index)/9+clock*.35
        var axis:Vector2=Vector2.from_angle(angle)
        draw_line(axis*41,axis*(46+pull*4),Color(.95,.77,.49,.65),2,true)

func _draw_gear_details()->void:
    var pressure:float=clampf(spring_compression,0,1)
    # Front of torso is a working clock, with counter-rotating inner hand.
    draw_circle(Vector2(0,1),10,Color("40313a"))
    draw_circle(Vector2(0,1),4,Color("e8c389"))
    for hand in range(3):
        var angle:float=clock*(.45+hand*.4)+hand*TAU/3
        draw_line(Vector2(0,1),Vector2(0,1)+Vector2.from_angle(angle)*15,
            Color("fbe4b3"),2.2,true)
    # Tooth plates open around the clock as the springs compress.
    for spoke in range(8):
        var angle:float=TAU*spoke/8+clock*.35
        var n:Vector2=Vector2.from_angle(angle)
        draw_line(n*25,n*(30+pressure*4),Color("e8bc77"),3,true)
    # Exposed coils along each reaching arm.
    for side in [-1.0,1.0]:
        for coil in range(5):
            var xx:float=side*(28+coil*3.5)
            draw_arc(Vector2(xx,-14+sin(clock*7+side)*3),3,
                0,TAU,12,Color(.98,.76,.44,.7),1.4,true)
