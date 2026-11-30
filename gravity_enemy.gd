extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
## Floating royal sentries fire slow, two-stage orbiting gravity discs.
signal defeated(xp: int)
var health := 76.0
var max_health := 76.0
var center := Vector2.ZERO
var clock := 0.0
var cooldown := 1.8
var warning := 0.0
var aim := Vector2.ZERO
var direction := Vector2.LEFT
var flash := 0.0
var ink_bound:float=0.0
var target: CharacterBody2D
var orbit_clock:float=0.0
var inversion_clock:float=0.0
var charging_clock:float=0.0
# An intense impact destabilizes the hovering sentry's charged gravity disc.
# Small hits never cancel a warning; a disruption needs actual force.
const DISRUPT_THRESHOLD:=32.0
const DISRUPT_DURATION:=.43
var disrupt_time:float=0.0
var disruption_count:int=0
var orbital_shards:float=0.0
# Visual-only impact wobble, independent of the 32-damage cast disruption.
const HIT_WOBBLE_DURATION:float=.34
var hit_wobble_time:float=0.0
var hit_wobble_strength:float=0.0
var hit_wobble_direction:float=1.0

const DISC = preload("res://gravity_disc.gd")
func _ready() -> void:
    center=position
    add_to_group("enemy")
    add_to_group("gravity_enemy")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta: float) -> void:
    # Keep the origin of the charging aim ray fixed for its full duration.
    # Pause only the hover path, not the breathing/orbiting warning artwork.
    # Resume the exact hover phase after firing or a cast interruption.
    if warning<=0.0:
        clock+=delta
        position=center+Vector2(sin(clock)*24,sin(clock*1.8)*36)
    orbit_clock+=delta*(9.0 if warning>0 else 3.6)
    inversion_clock+=delta*1.9
    charging_clock+=delta*(14.0 if warning>0 else 5.0)
    flash=maxf(0,flash-delta)
    orbital_shards=maxf(0.0,orbital_shards-delta)
    hit_wobble_time=maxf(0.0,hit_wobble_time-delta)
    if disrupt_time>0.0:
        disrupt_time=maxf(0.0,disrupt_time-delta)
        queue_redraw()
        return
    if ink_bound>0:
        ink_bound=maxf(0.0,ink_bound-delta)
        warning=0.0
        queue_redraw()
        return
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _fire()
    elif is_instance_valid(target) and global_position.distance_to(target.global_position)<510:
        cooldown-=delta
        if cooldown<=0:
            cooldown=3.2
            warning=.95
            aim=target.global_position
    queue_redraw()
func apply_ink_bind(duration:float)->void:
    ink_bound=maxf(ink_bound,duration)
    warning=0.0
    cooldown=maxf(cooldown,ink_bound)
    queue_redraw()

func _fire() -> void:
    var disc := Node2D.new()
    disc.set_script(DISC)
    disc.name="GravityDisc"
    get_parent().add_child(disc)
    disc.global_position=global_position
    var diff: Vector2=aim-global_position
    disc.direction=diff.normalized() if diff.length()>1 else Vector2.LEFT
func take_damage(amount: float) -> void:
    if health<=0.0:
        return
    if warning>0.0 and amount>=DISRUPT_THRESHOLD:
        warning=0.0
        disrupt_time=DISRUPT_DURATION
        cooldown=maxf(cooldown,1.1)
        orbital_shards=.62
        disruption_count+=1
    health=maxf(0,health-amount)
    hit_wobble_time=HIT_WOBBLE_DURATION
    hit_wobble_strength=.34 if amount<32.0 else (.68 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        hit_wobble_direction=signf(global_position.x-target.global_position.x)
    flash=.15
    IMPACT_FX.spawn(self,amount,0.92,Color(0.83,0.72,1))
    if health<=0:
        defeated.emit(44)
        remove_from_group("enemy")
        remove_from_group("gravity_enemy")
        queue_free()
func _draw() -> void:
    # Warp only the hovering creature's art. The aiming reticle, HP bar,
    # hover center and projectile spawn remain in unshifted world space.
    var reaction:float=pow(clampf(hit_wobble_time/HIT_WOBBLE_DURATION,0.0,1.0),2.0)*hit_wobble_strength
    var wobble:float=sin((1.0-hit_wobble_time/HIT_WOBBLE_DURATION)*PI*3.0)*reaction
    draw_set_transform(Vector2(hit_wobble_direction*12.0*reaction,4.0*reaction),
        hit_wobble_direction*.21*wobble,
        Vector2(1.0+.11*reaction,1.0-.16*reaction))
    var tint := Color("e9f1ff") if flash>0 else Color("867fd0")
    var inverse:float=sin(inversion_clock)*7
    var compression:float=sin(charging_clock)*4
    # Gravitation distorts the body and draws spectral copies in
    # counter-rotating orbital paths while a disc is charging.
    for echo in range(3):
        var a:float=orbit_clock*(1.0 if echo%2==0 else -1.0)+echo*TAU/3
        var offset:Vector2=Vector2.from_angle(a)*(25+echo*5)
        draw_circle(offset,14+compression*.3,
            Color(.72,.56,1,.09+echo*.018))
    for tether in range(6):
        var a:float=TAU*tether/6+orbit_clock*.65
        draw_line(Vector2.from_angle(a)*14,
            Vector2.from_angle(a+inverse*.018)*(46+compression),
            Color(.83,.73,1,.43),3,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-31-inverse*.4,-22),
        Vector2(0,-50-inverse),
        Vector2(30+inverse*.4,-22),
        Vector2(24,19),Vector2(inverse*.3,39+inverse*.4),
        Vector2(-26,19)
    ]),tint)
    draw_circle(Vector2.ZERO,18,Color("272343"))
    draw_circle(Vector2.ZERO,9,Color("d2b7ff"))
    for a in range(4):
        var angle := clock*1.1+TAU*a/4.0
        draw_circle(Vector2.from_angle(angle)*35,5,Color("e5d9ff"))
    _draw_royal_anatomy()
    if orbital_shards>0.0:
        var glow:float=clampf(orbital_shards/.62,0.0,1.0)
        for shard in range(9):
            var angle:float=TAU*float(shard)/9.0+clock*2.4
            var vec:Vector2=Vector2.from_angle(angle)
            var near:Vector2=vec*(30+24*(1-glow))
            var far:Vector2=vec*(54+34*(1-glow))
            draw_line(near,far,Color(.9,.78,1.0,glow*.87),4,true)
            draw_circle(far,3,Color(1,.93,1,glow))
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if warning>0:
        draw_line(Vector2.ZERO,to_local(aim),Color(.96,.8,1,.55),3,true)
        draw_arc(Vector2.ZERO,54,0,TAU,46,Color(.95,.69,1,.5),4,true)
    draw_rect(Rect2(-31,-66,62,5),Color("292039"))
    draw_rect(Rect2(-30,-65,60*health/max_health,3),Color("dec4ff"))


# v13.5: crown, cloak and distorted limbs of a royal gravity sentry.
func _draw_royal_anatomy() -> void:
    var phase:float=inversion_clock
    var compress:float=sin(charging_clock)*3.0
    var charged:float=clampf(warning/.95,0,1)
    # Two opposing semi-transparent cloaks react to the orbiting body.
    for side in [-1.0,1.0]:
        var wave:float=sin(phase*1.2+side)*6
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*18,-25),Vector2(side*33,-14+wave),
            Vector2(side*43,32+wave),Vector2(side*20,26),
            Vector2(side*13,6)]),Color(.36,.3,.59,.65))
        # Dislocated spectral arms reach past the torso.
        var elbow:Vector2=Vector2(side*(34+compress*.2),-10+wave)
        var wrist:Vector2=Vector2(side*(46+charged*8),19+wave)
        draw_line(Vector2(side*18,-18),elbow,Color("b6a6e8"),6,true)
        draw_line(elbow,wrist,Color("8d7bbf"),5,true)
        draw_circle(wrist,6+charged*2,Color("d8c6ff"))
        for finger in range(3):
            draw_line(wrist,wrist+Vector2(side*(7+finger*3),5+finger*3),
                Color("f1dfff"),2,true)
    # Shattered monarch mask and metallic crown of misaligned spikes.
    var nod:float=sin(phase*1.5)*3
    draw_colored_polygon(PackedVector2Array([
        Vector2(-18,-32+nod),Vector2(-10,-43+nod),
        Vector2(13,-42+nod),Vector2(19,-30+nod),
        Vector2(12,-14+nod),Vector2(-12,-14+nod)]),Color("555075"))
    for spike in range(5):
        var xx:float=-19+spike*9.5
        var height:float=13+float(spike%2)*8
        draw_colored_polygon(PackedVector2Array([
            Vector2(xx-5,-39+nod),Vector2(xx,-39-height+nod),
            Vector2(xx+5,-38+nod)]),
            Color("dfc6f4") if spike%2==0 else Color("938aca"))
    for eye in [-7.5,7.5]:
        draw_circle(Vector2(eye,-28+nod),4,Color("f4eaff"))
        draw_circle(Vector2(eye,-28+nod),1.8,Color("513675"))
    draw_line(Vector2(-8,-19+nod),Vector2(8,-19+nod),
        Color("281e42"),2,true)
    # Gravity pulls geometric crystal fragments into counter-orbits.
    for shard in range(7):
        var angle:float=TAU*float(shard)/7+orbit_clock*(.34 if shard%2 else -.27)
        var point:Vector2=Vector2.from_angle(angle)*(52+sin(phase+shard)*4)
        draw_colored_polygon(PackedVector2Array([
            point+Vector2(-4,-8),point+Vector2(5,-3),
            point+Vector2(1,9)]),
            Color(.82,.72,1,.28+charged*.23))
