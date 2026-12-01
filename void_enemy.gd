extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
signal defeated(xp:int)
var health:=135.0
var max_health:=135.0
var clock:=0.0
# Separate hover motion from reality-shard/eye animation during a strike tell.
var hover_clock:=0.0
var warning:=0.0
var cooldown:=.8
var target:CharacterBody2D
var marked:=Vector2.ZERO
var origin:=Vector2.ZERO
var flash:=0.0
# Loose fragments drift out of sync, like a creature barely holding together.
var fracture_clock:float=0.0
var dissolve_clock:float=0.0
var shiver_clock:float=0.0
var rip_afterglow:float=0.0
# Fragmented body recoils without shifting the stored reality-rip target.
const VOID_HIT_DURATION:float=.36
var void_hit_time:float=0.0
var void_hit_strength:float=0.0
var void_hit_direction:float=1.0
func _ready()->void:
    origin=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("void_enemy")
func _process(delta:float)->void:
    clock+=delta
    fracture_clock+=delta*3.1
    dissolve_clock+=delta*.8
    shiver_clock+=delta*(19.0 if warning>0 else 7.5)
    rip_afterglow=maxf(0.0,rip_afterglow-delta)
    void_hit_time=maxf(0.0,void_hit_time-delta)
    flash=maxf(0,flash-delta)
    # The reality-rip impact is committed at windup start; keep the tether
    # anchored until release while fractured body animation still advances.
    if warning<=0.0:
        hover_clock+=delta
        position=origin+Vector2(sin(hover_clock*.85)*20,sin(hover_clock*1.7)*14)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            rip_afterglow=.35
            if is_instance_valid(target) and target.global_position.distance_to(marked)<70:
                target.take_damage(26)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<500:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.35
            warning=.95
            marked=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    if health<=0.0:
        return
    health=maxf(0,health-amount)
    void_hit_time=VOID_HIT_DURATION
    void_hit_strength=.34 if amount<32.0 else (.69 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        void_hit_direction=signf(global_position.x-target.global_position.x)
    flash=.15
    IMPACT_FX.spawn(self,amount,1.00,Color(0.79,0.53,1))
    if health<=0:
        defeated.emit(70)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    # Pull the fading body apart, leaving the attack ring and HP anchored.
    var hit_fraction:float=clampf(void_hit_time/VOID_HIT_DURATION,0.0,1.0)
    var hit_weight:float=hit_fraction*hit_fraction*void_hit_strength
    draw_set_transform(Vector2(void_hit_direction*13.0*hit_weight,-5.0*hit_weight),
        void_hit_direction*.25*hit_weight,
        Vector2(1.0+.14*hit_weight,1.0-.19*hit_weight))
    var tint:Color=Color("ffffff") if flash>0 else Color("c49ae7")
    var breath:float=sin(fracture_clock)*5
    var stutter:float=roundf(sin(shiver_clock)*2.0)*2.5
    var charge:float=1.0-warning/.95 if warning>0 else 0.0
    # Reality fragments blink into and out of existence. A soft ghost
    # silhouette lags behind the body, while tentacles dissolve at the tips.
    for afterimage in range(3):
        var offset:float=float(afterimage+1)*7
        draw_circle(Vector2(-offset, -14+sin(fracture_clock-afterimage)*4),
            27+afterimage*3,Color(.56,.35,.79,.07))
    for limb in range(7):
        var angle:float=TAU*float(limb)/7.0+clock*.2
        var root:Vector2=Vector2(0,-16)+Vector2.from_angle(angle)*20
        var tip:Vector2=root+Vector2.from_angle(angle+sin(fracture_clock+limb)*.4)*(32+sin(shiver_clock+limb)*7)
        draw_line(root,tip,Color(.65,.41,.84,.47),5,true)
        var dissolve:float=fposmod(dissolve_clock+float(limb)*.17,1.0)
        draw_circle(tip+Vector2(0,-dissolve*25),3.8-dissolve*2,
            Color(.86,.57,1,(1-dissolve)*.6))
    for i in range(6):
        var a:float=TAU*float(i)/6+clock*.5
        var drift:float=sin(fracture_clock+i*1.4)*8
        var pos:Vector2=Vector2.from_angle(a)*(30+7*sin(clock*3+i)+drift)
        draw_colored_polygon(PackedVector2Array([
            pos+Vector2(-12,-22),pos+Vector2(16,-8),pos+Vector2(0,20)
        ]),Color(.52,.36,.69,.65))
    draw_circle(Vector2(stutter,-14),26+breath*.35+charge*5,
        Color("342743"))
    # Each eye phases out at a different moment.
    if fposmod(clock,4.6)>.18:
        draw_circle(Vector2(-10+stutter*.4,-19+breath*.3),7,tint)
    if fposmod(clock+.8,3.7)>.15:
        draw_circle(Vector2(10-stutter*.4,-19-breath*.2),7,tint)
    if rip_afterglow>0:
        for shard in range(8):
            var a:float=TAU*shard/8+clock
            draw_circle(Vector2.from_angle(a)*(26+(1-rip_afterglow/.35)*32),
                3,Color(.86,.57,1,rip_afterglow/.35*.7))
    _draw_void_details()
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if warning>0:
        var marker:Vector2=marked-global_position
        draw_arc(marker,70,0,TAU,50,Color(.85,.64,1,.77),4,true)
        draw_line(Vector2.ZERO,marker,Color(.76,.51,.96,.35),3,true)
        draw_string(ThemeDB.fallback_font,marker+Vector2(-62,-83),
            "REALITY RIP",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("f0d4ff"))
    draw_rect(Rect2(-32,-73,64,5),Color("2c263e"))
    draw_rect(Rect2(-31,-72,62*health/max_health,3),tint)

# v13.6: a fractured humanoid-shaped absence formed from past realities.
func _draw_void_details()->void:
    var phase:float=fracture_clock
    var charged:float=clampf(1-warning/.95,0,1) if warning>0 else 0
    # Elongated crown and unaligned skeletal arms add readable anatomy.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*11,-32),Vector2(side*28,-61+sin(phase)*5),
            Vector2(side*19,-24)]),
            Color(.62,.48,.84,.73))
        var elbow:Vector2=Vector2(side*33,-5+sin(phase+side)*6)
        var hand:Vector2=Vector2(side*(47+charged*5),23+sin(shiver_clock+side)*7)
        draw_line(Vector2(side*18,-17),elbow,
            Color(.58,.38,.74,.6),7,true)
        draw_line(elbow,hand,Color(.74,.53,.91,.65),4,true)
        for finger in range(3):
            draw_line(hand,hand+Vector2(side*(7+finger*4),8+finger*3),
                Color(.89,.76,1,.7),2,true)
    # Fragmented jaw opens and closes in a different temporal phase.
    var gape:float=5+absf(sin(shiver_clock*.7))*7
    draw_colored_polygon(PackedVector2Array([
        Vector2(-13,2),Vector2(14,2),Vector2(7,5+gape),
        Vector2(-7,5+gape)]),Color("120c22"))
    for tooth in range(5):
        var x:float=-9+tooth*5
        draw_line(Vector2(x,4),Vector2(x+2,10+gape*.3),
            Color(.84,.71,1,.75),2,true)
    for fragment in range(6):
        var a:float=TAU*fragment/6+clock*.38
        var center:Vector2=Vector2.from_angle(a)*(49+sin(phase+fragment)*8)
        draw_colored_polygon(PackedVector2Array([
            center+Vector2(-5,-7),center+Vector2(6,-2),
            center+Vector2(0,11)]),
            Color(.84,.56,.98,.21+charged*.25))
