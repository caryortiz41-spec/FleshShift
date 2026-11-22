extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
## Smiling gumdrop monsters burst into thorny candy spikes when close.
signal defeated(xp:int)
const TRIGGER_RADIUS:=125.0
const BLAST_RADIUS:=195.0
var health:=78.0
var max_health:=78.0
var clock:=0.0
var triggered:=false
var warning:=0.0
var tint:Color=Color("ff96c0")
# A powerful, timed hit can pop the pressure valve instead of allowing
# the bomb to detonate; the stunned candy re-arms after a short delay.
const DEFUSE_THRESHOLD:=28.0
const DEFUSE_RECOVERY:=1.25
var defuse_remaining:float=0.0
var defuse_count:int=0
var sugar_fizz:float=0.0
# Gelatinous body recoil only; warning ring and actual blast radius stay fixed.
const CANDY_RECOIL_DURATION:float=.32
var candy_recoil_time:float=0.0
var candy_recoil_strength:float=0.0
var candy_recoil_direction:float=1.0
var target:CharacterBody2D
func _ready()->void:
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("sugar_enemy")
func _process(delta:float)->void:
    clock+=delta
    sugar_fizz=maxf(0.0,sugar_fizz-delta)
    candy_recoil_time=maxf(0.0,candy_recoil_time-delta)
    if defuse_remaining>0.0:
        defuse_remaining=maxf(0.0,defuse_remaining-delta)
        queue_redraw()
        return
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if triggered:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _burst()
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<TRIGGER_RADIUS:
        triggered=true
        warning=.85
    queue_redraw()
# Explosion and danger-circle warning share the same full 195px reach.
func blast_contains(point:Vector2)->bool:
    return point.distance_to(global_position)<BLAST_RADIUS
func _burst()->void:
    if is_instance_valid(target) and blast_contains(target.global_position):
        target.take_damage(22)
    remove_from_group("enemy")
    queue_free()
func take_damage(amount:float)->void:
    if health<=0:
        return
    if triggered and warning>0 and amount>=DEFUSE_THRESHOLD:
        triggered=false
        warning=0.0
        defuse_remaining=DEFUSE_RECOVERY
        sugar_fizz=.62
        defuse_count+=1
    health-=amount
    candy_recoil_time=CANDY_RECOIL_DURATION
    candy_recoil_strength=.34 if amount<32 else (.66 if amount<70 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        candy_recoil_direction=signf(global_position.x-target.global_position.x)
    IMPACT_FX.spawn(self,amount,1.00,Color(1,.75,.87))
    if health<=0:
        defeated.emit(44)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    # Candy stretches and squashes on impact. Only the artwork transforms.
    if candy_recoil_time>0.0:
        var fraction:float=candy_recoil_time/CANDY_RECOIL_DURATION
        var bounce:float=fraction*fraction*candy_recoil_strength
        draw_set_transform(Vector2(candy_recoil_direction*11.0*bounce,4.0*bounce),
            candy_recoil_direction*.15*bounce,
            Vector2(1.0+.16*bounce,1.0-.19*bounce))
    var wobble:float=1+.15*sin(clock*23) if triggered else 1+.06*sin(clock*3)
    var hop:float=absf(sin(clock*(19 if triggered else 4.4)))*(4 if triggered else 2)
    # Candy feet alternate between planted and airborne; warning speeds up
    # the jiggle and pulls the smile into a nervous grimace.
    for foot in [-1.0,1.0]:
        var lift:float=absf(sin(clock*6+foot*PI*.5))*3
        draw_line(Vector2(foot*19,-2),Vector2(foot*24,12+lift),
            Color("a7568b"),7,true)
        draw_circle(Vector2(foot*24,12+lift),6,Color("ffe4f2"))
    draw_circle(Vector2(0,-24),34*wobble,Color(.98,.78,.84,.21))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-38*wobble,-12-hop),Vector2(-28*wobble,-51-hop),
        Vector2(0,-70-hop),Vector2(29*wobble,-51-hop),
        Vector2(39*wobble,-12-hop),Vector2(20,5-hop),Vector2(-20,5-hop)
    ]),tint)
    draw_circle(Vector2(-13,-28),10,Color("fff8e6"))
    draw_circle(Vector2(13,-28),10,Color("fff8e6"))
    draw_circle(Vector2(-11,-27),4,Color("633755"))
    draw_circle(Vector2(15,-27),4,Color("633755"))
    if triggered:
        draw_arc(Vector2(0,-13-hop),12,PI,TAU,20,Color("633755"),4,true)
        for i in range(7):
            var a:float=TAU*i/7+clock*8
            draw_line(Vector2.from_angle(a)*35+Vector2(0,-24),
                Vector2.from_angle(a)*(42+8*sin(clock*22))+Vector2(0,-24),
                Color("fff0a3"),3,true)
    else:
        draw_arc(Vector2(0,-13-hop),12,0,PI,20,Color("633755"),4,true)
    for i in range(5):
        draw_circle(Vector2(-27+i*13,0),4,Color("ffeee6"))
    _draw_sugar_details()
    if sugar_fizz>0.0:
        var sparkle:float=clampf(sugar_fizz/.62,0,1)
        for puff in range(9):
            var a:float=TAU*float(puff)/9.0+clock*2
            var dir:Vector2=Vector2.from_angle(a)
            var pos:Vector2=Vector2(0,-23)+dir*(30+24*(1-sparkle))
            draw_circle(pos,3+float(puff%3),Color(1,.91,.63,sparkle*.9))
            draw_line(pos,pos+dir*8,Color(.99,.55,.82,sparkle*.7),2,true)
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if triggered:
        # The old 48px decorative ring badly understated the real 195px
        # explosion. Show the actual radius as a subtle, timed danger field.
        var charge:float=clampf(1.0-warning/.85,0,1)
        var edge:Color=Color(1,.92,.56,.53+.42*charge)
        draw_circle(Vector2.ZERO,BLAST_RADIUS,
            Color(1,.42,.67,.055+.11*charge))
        draw_arc(Vector2.ZERO,BLAST_RADIUS,0,TAU,76,edge,4,true)
        draw_arc(Vector2.ZERO,35.0+45.0*(1.0-charge),
            0,TAU,48,Color(1,.96,.65,.6+.35*charge),3,true)
        draw_string(ThemeDB.fallback_font,Vector2(-107,-BLAST_RADIUS-15),
            "CANDY BURST / ESCAPE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,edge)

# v13.6: frosting drips, colorful sprinkles and visible sinister dentures.
func _draw_sugar_details()->void:
    var excitement:float=1.0-clampf(warning/1.0,0,1) if triggered else 0.0
    var wobble:float=sin(clock*(13.0 if triggered else 4.0))*3
    for drip in range(8):
        var x:float=-29+drip*8
        var y:float=-7+sin(clock*2+drip)*2
        draw_line(Vector2(x,y),Vector2(x+2,y+8+drip%3*4+wobble*.3),
            Color("fff3df"),3,true)
    # Sprinkles, tiny candy horns, and translucent jam-filled blush.
    for sugar in range(13):
        var x:float=-29+(sugar%7)*9
        var y:float=-44+(sugar/7)*15
        draw_line(Vector2(x,y),Vector2(x+4,y+3),
            Color("f7e38b") if sugar%2 else Color("7be7d0"),2.5,true)
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*22,-48),Vector2(side*29,-59+wobble),
            Vector2(side*33,-40)]),Color("f2e1a2"))
        draw_circle(Vector2(side*24,-18),5,Color(.94,.3,.53,.31))
    if triggered:
        # The cheerful icing separates to expose tiny jagged mandibles.
        var gape:float=5+absf(sin(clock*15))*7+excitement*2
        draw_colored_polygon(PackedVector2Array([
            Vector2(-15,-14),Vector2(15,-14),
            Vector2(13,-9+gape),Vector2(-13,-9+gape)]),
            Color("54304d"))
        for tooth in range(6):
            var x:float=-12+tooth*5
            draw_line(Vector2(x,-12),Vector2(x+2,-3+gape*.3),
                Color("fff9e8"),2.3,true)
