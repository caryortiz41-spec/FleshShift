extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
## Reflection stalkers imitate the hero's previous position, with a wind-up.
signal defeated(xp:int)
var health:=92.0
var max_health:=92.0
var clock:=0.0
# The strike markers are fixed in world space; suspend hover while telegraphing.
var hover_clock:=0.0
var warning:=0.0
var cooldown:=1.2
var mirror_aim:=Vector2.ZERO
var target:CharacterBody2D
var center:=Vector2.ZERO
var reflected:=false
var mirror_axis_x:=0.0
var flash:=0.0
# Each reflection has its own broken cadence rather than organic breathing.
var fracture_clock:=0.0
var stutter_clock:=0.0
var recoil_clock:=0.0
# Separate received-hit glass fracture from post-attack recoil.
const HIT_SHATTER_DURATION:float=.34
var hit_shatter_time:float=0.0
var hit_shatter_strength:float=0.0
var hit_shatter_direction:float=1.0
func _ready()->void:
    center=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("mirror_enemy")
func _process(delta:float)->void:
    clock+=delta
    fracture_clock+=delta*3.9
    stutter_clock+=delta*11.0
    recoil_clock=maxf(0.0,recoil_clock-delta)
    hit_shatter_time=maxf(0.0,hit_shatter_time-delta)
    flash=maxf(0,flash-delta)
    # Keep the targeting tether stationary during the 0.92s warning.
    # Fracture/stutter/body animations continue through `clock` above.
    if warning<=0.0:
        hover_clock+=delta
        position=center+Vector2(sin(hover_clock*1.1)*19,sin(hover_clock*1.8)*12)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0 and is_instance_valid(target):
            recoil_clock=.34
            if (target.global_position-mirror_aim).length()<64:
                target.take_damage(19)
            elif reflected and (target.global_position-Vector2(mirror_axis_x*2-mirror_aim.x,mirror_aim.y)).length()<64:
                target.take_damage(16)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<460:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.6
            warning=.92
            mirror_aim=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    if health<=0.0:
        return
    health=maxf(0,health-amount)
    hit_shatter_time=HIT_SHATTER_DURATION
    hit_shatter_strength=.35 if amount<32.0 else (.7 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        hit_shatter_direction=signf(global_position.x-target.global_position.x)
    flash=.15
    IMPACT_FX.spawn(self,amount,1.00,Color(0.61,0.94,1))
    if health<=0:
        defeated.emit(55)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    # Fracture only the reflected creature silhouette. Both real/echo
    # impact markers and the HP bar remain anchored to world coordinates.
    var shatter:float=pow(clampf(hit_shatter_time/HIT_SHATTER_DURATION,0.0,1.0),2.0)*hit_shatter_strength
    draw_set_transform(Vector2(hit_shatter_direction*12.0*shatter,4.0*shatter),
        hit_shatter_direction*.24*shatter,
        Vector2(1.0+.12*shatter,1.0-.17*shatter))
    var tint:Color=Color("f2feff") if flash>0 else Color("8ac4e5")
    var stutter:float=roundf(sin(stutter_clock)*2.0)*2.5
    var fracture:float=sin(fracture_clock)*4.0
    var buildup:float=1.0-warning/.92 if warning>0 else 0.0
    # Ghostly duplicate panels follow behind as though one reflection
    # cannot quite catch up with the other.
    for echo in range(3,0,-1):
        var delay:float=float(echo)*8.0
        var sway:float=sin(fracture_clock-float(echo)*.55)*9.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(-23-delay*.25+sway,-42),
            Vector2(0+sway,-61-delay*.20),
            Vector2(25+delay*.25+sway,-38),
            Vector2(23+sway,21),Vector2(0+sway,39),
            Vector2(-22+sway,25)
        ]),Color(.55,.85,1,.055+float(4-echo)*.025))
    # Arms droop and twitch independently; they snap upright for the strike.
    for side in [-1.0,1.0]:
        var snap:float=sin(stutter_clock+side*1.7)*7.0
        draw_line(Vector2(side*23,-24),
            Vector2(side*(35+snap),10-25*buildup+fracture),
            Color(.49,.78,.97,.7),6,true)
        draw_line(Vector2(side*(35+snap),10-25*buildup+fracture),
            Vector2(side*(43+snap),36-35*buildup),
            Color("d1efff"),4,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-25+stutter,-40+fracture),Vector2(-1,-58-fracture),
        Vector2(27+stutter,-38),Vector2(26,24-fracture),
        Vector2(0,40),Vector2(-24,25+fracture)
    ]),Color("1e3856"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-20+stutter,-38),Vector2(-2,-52-fracture),Vector2(0,32)
    ]),tint)
    # One eye is always a beat behind the other. Occasionally both blink.
    var blinking:bool=fposmod(clock,5.7)<.14
    if blinking:
        draw_line(Vector2(-15,-18),Vector2(-5,-18),Color("f6faff"),3,true)
        draw_line(Vector2(6,-18),Vector2(16,-18),Color("f6faff"),3,true)
    else:
        draw_circle(Vector2(-10+stutter*.25,-18),6,Color("f6faff"))
        draw_circle(Vector2(11-stutter*.25,-18+sin(fracture_clock-.8)*2),6,Color("f6faff"))
    if recoil_clock>0:
        for piece in range(7):
            var a:float=TAU*float(piece)/7+clock
            var dist:float=19+(1-recoil_clock/.34)*33
            draw_circle(Vector2.from_angle(a)*dist,3,
                Color(.63,.92,1,recoil_clock/.34*.7))
    for i in range(5):
        draw_line(Vector2(-22+i*11,24),Vector2(-34+i*13,46+sin(clock*3+i)*8),
            Color(.55,.84,.96,.7),3,true)
    _draw_mirror_details()
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if warning>0:
        var marker:=mirror_aim-global_position
        draw_arc(marker,64,0,TAU,42,Color(.7,.96,1,.66),3,true)
        draw_line(Vector2.ZERO,marker,Color(.69,.91,1,.35),2,true)
        if reflected:
            var echoed:=Vector2(mirror_axis_x*2-mirror_aim.x,mirror_aim.y)-global_position
            draw_arc(echoed,64,0,TAU,42,Color(.4,.78,1,.48),3,true)
    draw_rect(Rect2(-30,-70,60,5),Color("223246"))
    draw_rect(Rect2(-29,-69,58*health/max_health,3),tint)

# v13.6: double-faced glass anatomy, independent reflection fractures.
func _draw_mirror_details()->void:
    var phase:float=fracture_clock
    var snap:float=roundf(sin(stutter_clock)*2)*2
    # A glass-face aperture, divided by a moving fracture.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-15,-34),Vector2(0,-49),
        Vector2(16,-34),Vector2(14,0),Vector2(0,16),
        Vector2(-14,0)]),Color(.48,.75,.87,.3))
    draw_line(Vector2(-4,-43),Vector2(5,-20+snap),
        Color("ccefff"),2,true)
    draw_line(Vector2(5,-20+snap),Vector2(-3,5),
        Color("ccefff"),2,true)
    for side in [-1.0,1.0]:
        # Two incomplete jaw plates never align in the same phase.
        var yy:float=14+sin(phase+side)*4
        draw_line(Vector2(side*4,yy),Vector2(side*18,25+snap),
            Color(.68,.92,1,.7),3,true)
        for shard in range(3):
            var x:float=side*(25+shard*8)
            var y:float=-40+shard*23+sin(phase+shard)*6
            draw_colored_polygon(PackedVector2Array([
                Vector2(x-4,y-8),Vector2(x+6,y-3),
                Vector2(x+1,y+11)]),Color(.68,.92,1,.28))
    # Reflected light scatters in distinct shard patterns on attack windup.
    if warning>0:
        for beam in range(6):
            var angle:float=TAU*beam/6+clock*.22
            var dir:Vector2=Vector2.from_angle(angle)
            draw_line(dir*31,dir*(39+warning*13),
                Color(.75,1,.98,.54),2,true)
