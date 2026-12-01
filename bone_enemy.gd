extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
## Rattling skulls launch telegraphed bone volleys at a fixed position.
signal defeated(xp:int)
var health:=115.0
var max_health:=115.0
var clock:=0.0
# Separate floating movement from jaw/limb animation during Bone Rain windup.
var hover_clock:=0.0
var warning:=0.0
var cooldown:=.7
var target:CharacterBody2D
var aiming:=Vector2.ZERO
var flash:=0.0
var origin:=Vector2.ZERO
# A floating skull rattles its jaw, drags spectral bone arms, and
# locks its jaws open when a telegraphed bone rain is about to fire.
var jaw_clock:=0.0
var bone_rattle_clock:=0.0
var lurch_clock:=0.0
var impact_shiver:=0.0
# Body-only recoil: telegraphed impact zone and life bar stay anchored.
const BODY_RECOIL_DURATION:float=.30
var body_recoil_time:float=0.0
var body_recoil_strength:float=0.0
var body_recoil_direction:float=1.0
# A decisive hit can dislocate the skull's jaw before a bone-rain cast.
# A short lockout preserves enemy pressure and prevents indefinite stuns.
const JAW_BREAK_DAMAGE:=31.0
const JAW_BREAK_DURATION:=.43
const JAW_BREAK_LOCKOUT:=1.55
var jaw_break:float=0.0
var jaw_break_lockout:float=0.0
var interrupted_rains:int=0
func _ready()->void:
    origin=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("bone_enemy")
func _process(delta:float)->void:
    clock+=delta
    jaw_clock+=delta*(13.5 if warning>0 else 4.8)
    bone_rattle_clock+=delta*(19.0 if warning>0 else 7.2)
    lurch_clock+=delta*2.1
    impact_shiver=maxf(0.0,impact_shiver-delta)
    body_recoil_time=maxf(0.0,body_recoil_time-delta)
    jaw_break_lockout=maxf(0.0,jaw_break_lockout-delta)
    flash=maxf(0,flash-delta)
    if jaw_break>0.0:
        jaw_break=maxf(0.0,jaw_break-delta)
        queue_redraw()
        return
    # Markers already target a fixed world position, so anchor the skull and
    # its tether for the full 0.9-second tell while the jaw keeps rattling.
    if warning<=0.0:
        hover_clock+=delta
        position=origin+Vector2(sin(hover_clock*.8)*17,sin(hover_clock*1.4)*10)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0 and is_instance_valid(target):
            impact_shiver=.28
            if target.global_position.distance_to(aiming)<69:
                target.take_damage(20)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<455:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.6
            warning=.9
            aiming=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    if health<=0.0:
        return
    if warning>0.0 and amount>=JAW_BREAK_DAMAGE and jaw_break_lockout<=0.0:
        warning=0.0
        jaw_break=JAW_BREAK_DURATION
        jaw_break_lockout=JAW_BREAK_LOCKOUT
        cooldown=maxf(cooldown,1.25)
        interrupted_rains+=1
    health=maxf(0,health-amount)
    flash=.13
    body_recoil_time=BODY_RECOIL_DURATION
    body_recoil_strength=.33 if amount<32.0 else (.65 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        body_recoil_direction=signf(global_position.x-target.global_position.x)
    IMPACT_FX.spawn(self,amount,1.00,Color(0.78,1,0.79))
    if health<=0:
        defeated.emit(60)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    # A free-floating skull recoils like a loose collection of bones.
    # Transform is canvas-only and reset before world-space warning cues.
    if body_recoil_time>0.0:
        var weight:float=pow(body_recoil_time/BODY_RECOIL_DURATION,2.0)*body_recoil_strength
        draw_set_transform(Vector2(body_recoil_direction*12.0*weight,4.0*weight),
            body_recoil_direction*.19*weight,
            Vector2(1.0-.10*weight,1.0+.12*weight))
    var bone:Color=Color("ffffff") if flash>0 else Color("d2d8c4")
    var lurch:float=sin(lurch_clock)*5.0
    var rattle:float=sin(bone_rattle_clock)*3.0
    var jaw_open:float=(1.0-warning/.9)*12.0 if warning>0 else 2.5+absf(sin(jaw_clock))*4.0
    if jaw_break>0.0:
        jaw_open=20.0+8.0*sin((1.0-jaw_break/JAW_BREAK_DURATION)*PI)
    # Spine and arms hang loosely, never quite attached to the skull.
    for arm in [-1.0,1.0]:
        var loose:float=sin(jaw_clock+arm*1.8)*10.0
        draw_line(Vector2(arm*28,-8),
            Vector2(arm*(39+loose),18+lurch),
            Color("aab9a7"),7,true)
        draw_line(Vector2(arm*(39+loose),18+lurch),
            Vector2(arm*(43+loose),40+absf(loose)),
            bone,5,true)
        draw_circle(Vector2(arm*(43+loose),40+absf(loose)),5,bone)
    draw_circle(Vector2(rattle,-18+lurch),36,bone)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-26+rattle,2+lurch+jaw_open*.15),
        Vector2(26+rattle,2+lurch+jaw_open*.15),
        Vector2(22+rattle,25+jaw_open),
        Vector2(-22+rattle,25+jaw_open)
    ]),bone)
    draw_circle(Vector2(-14+rattle*.5,-23+lurch),11,Color("273a38"))
    draw_circle(Vector2(14+rattle*.5,-23+lurch),11,Color("273a38"))
    if jaw_break>0.0:
        var recovery:float=jaw_break/JAW_BREAK_DURATION
        for splinter in range(10):
            var angle:float=TAU*float(splinter)/10.0+clock*.6
            var ray:Vector2=Vector2.from_angle(angle)
            var start:Vector2=Vector2(0,16)+ray*(26+19*(1.0-recovery))
            draw_line(start,start+ray*(10+13*(1.0-recovery)),
                Color(.87,.96,.79,.78*recovery),3,true)
        draw_string(ThemeDB.fallback_font,Vector2(-78,-106),
            "JAW SHATTERED",HORIZONTAL_ALIGNMENT_LEFT,-1,15,
            Color(.89,1,.82,recovery))
    if impact_shiver>0.0:
        for shard in range(8):
            var angle:float=TAU*shard/8+clock
            var radius:float=25+(1-impact_shiver/.28)*24
            draw_circle(Vector2.from_angle(angle)*radius,
                3.0,Color(.7,1,.82,impact_shiver/.28*.72))
    draw_colored_polygon(PackedVector2Array([
        Vector2(0,-6),Vector2(-8,6),Vector2(8,6)
    ]),Color("314439"))
    for i in range(5):
        var x:float=-20+i*10
        draw_line(Vector2(x+rattle,15+jaw_open*.3),
            Vector2(x+rattle+sin(jaw_clock+i)*2,27+jaw_open),
            Color("40534a"),3,true)
    _draw_bone_details()
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if warning>0:
        var marker:Vector2=aiming-global_position
        draw_arc(marker,69,0,TAU,50,Color(.6,.98,.76,.78),4,true)
        draw_line(Vector2.ZERO,marker,Color(.54,.9,.7,.31),3,true)
        draw_string(ThemeDB.fallback_font,marker+Vector2(-48,-75),
            "BONE RAIN",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("d7ffe6"))
    draw_rect(Rect2(-34,-70,68,6),Color("243c38"))
    draw_rect(Rect2(-32,-69,64*health/max_health,4),bone)

# v13.6: separate skull plates, free-moving ribs and ossified claws.
func _draw_bone_details()->void:
    var rattle:float=sin(bone_rattle_clock)*3
    var jaw:float=sin(jaw_clock)*3
    for side in [-1.0,1.0]:
        # Two bony horn prongs make the gravedigger readable at distance.
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*18,-44+rattle),Vector2(side*32,-67+rattle),
            Vector2(side*29,-36+rattle)]),Color("f0e9cf"))
        for finger in range(4):
            var x:float=side*(44+sin(jaw_clock+side)*9)
            draw_line(Vector2(x,40),Vector2(x+side*(8+finger*4),
                50+finger*4+sin(lurch_clock)*3),Color("e4dcc8"),2.8,true)
    draw_line(Vector2(-26,-11),Vector2(26,-11),
        Color("93ac9d"),2,true)
    for rib in range(4):
        var yy:float=-8+rib*11+rattle*.2
        draw_arc(Vector2(0,yy),24+rib%2*3,
            PI*.12,PI*.89,18,Color(.76,.84,.73,.7),2.4,true)
        draw_arc(Vector2(0,yy),24+rib%2*3,
            PI*1.11,PI*1.88,18,Color(.76,.84,.73,.7),2.4,true)
    # Cracked bone plates and a hanging jaw react to the impact animation.
    draw_line(Vector2(-6,-47+rattle),Vector2(3,-29+jaw),
        Color("8c9f8d"),2,true)
    draw_line(Vector2(3,-29+jaw),Vector2(12,-12),
        Color("8c9f8d"),2,true)
