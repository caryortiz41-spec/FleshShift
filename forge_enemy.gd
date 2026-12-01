extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
signal defeated(xp:int)
var health:=120.0
var max_health:=120.0
var clock:=0.0
# The furnace can animate without floating away from its targeted marker.
var hover_clock:=0.0
var warning:=0.0
var cooldown:=.8
var target:CharacterBody2D
var marked:=Vector2.ZERO
var flash:=0.0
var origin:=Vector2.ZERO
# Molten sentries shudder like failing furnaces, leaking sparks as their
# pressure rises before a fixed-target molten strike.
var piston_clock:float=0.0
var furnace_pulse:float=0.0
var ember_clock:float=0.0
var strike_recoil:float=0.0
# High-impact hits during furnace buildup can vent its pressure.
const PRESSURE_VENT_THRESHOLD:=38.0
const PRESSURE_VENT_DURATION:=.65
var vent_time:float=0.0
var vent_count:int=0
# Furnace-shell recoil is purely visual, separate from the pressure vent.
const FURNACE_HIT_DURATION:float=.36
var furnace_hit_time:float=0.0
var furnace_hit_strength:float=0.0
var furnace_hit_direction:float=1.0
func _ready()->void:
    origin=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("forge_enemy")
func _process(delta:float)->void:
    clock+=delta
    piston_clock+=delta*(10.0 if warning>0 else 4.6)
    furnace_pulse+=delta*(12.0 if warning>0 else 3.2)
    ember_clock+=delta*1.8
    strike_recoil=maxf(0.0,strike_recoil-delta)
    flash=maxf(0,flash-delta)
    furnace_hit_time=maxf(0.0,furnace_hit_time-delta)
    if vent_time>0.0:
        vent_time=maxf(0.0,vent_time-delta)
        queue_redraw()
        return
    # Hold the warning tether fixed while the pistons and flames still cycle.
    if warning<=0.0:
        hover_clock+=delta
        position=origin+Vector2(sin(hover_clock*.9)*16,sin(hover_clock*1.5)*10)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0 and is_instance_valid(target):
            strike_recoil=.32
            if target.global_position.distance_to(marked)<72:
                target.take_damage(22)
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<475:
        cooldown-=delta
        if cooldown<=0:
            cooldown=2.5
            warning=.95
            marked=target.global_position
    queue_redraw()
func take_damage(amount:float)->void:
    if health<=0.0:
        return
    if warning>0.0 and amount>=PRESSURE_VENT_THRESHOLD:
        warning=0.0
        vent_time=PRESSURE_VENT_DURATION
        cooldown=maxf(cooldown,1.1)
        vent_count+=1
    health=maxf(0,health-amount)
    furnace_hit_time=FURNACE_HIT_DURATION
    furnace_hit_strength=.32 if amount<32.0 else (.66 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        furnace_hit_direction=signf(global_position.x-target.global_position.x)
    flash=.14
    IMPACT_FX.spawn(self,amount,1.00,Color(1,0.58,0.37))
    if health<=0:
        defeated.emit(64)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    # Crunch the mechanical body, not the targeting reticle or the HP bar.
    var hit:float=pow(clampf(furnace_hit_time/FURNACE_HIT_DURATION,0.0,1.0),2.0)*furnace_hit_strength
    draw_set_transform(Vector2(furnace_hit_direction*10.0*hit,5.0*hit),
        furnace_hit_direction*.11*hit,
        Vector2(1.0+.16*hit,1.0-.23*hit))
    var metal:Color=Color("fff1c9") if flash>0 else Color("ad7466")
    var pressure:float=sin(furnace_pulse)*4.5
    var lurch:float=sin(piston_clock)*5.0
    var charging:float=1.0-warning/.95 if warning>0 else 0.0
    # Heavy articulated clamps alternately drag behind a molten shell.
    for side in [-1.0,1.0]:
        var step:float=sin(piston_clock+(0.0 if side<0 else PI))*9
        draw_line(Vector2(side*22,6),
            Vector2(side*(34+step),32+absf(step)*.5),
            Color("88605b"),9,true)
        draw_circle(Vector2(side*(34+step),32+absf(step)*.5),
            8,Color("c28a73"))
        draw_line(Vector2(side*24,-30),
            Vector2(side*(48+step),-6-21*charging),
            Color("a96a59"),8,true)
        draw_circle(Vector2(side*(48+step),-6-21*charging),
            7,Color("eaa371"))
    # Cooling plates open and squeeze while sparks escape the furnace.
    for spark in range(6):
        var age:float=fposmod(ember_clock+float(spark)*.18,1.0)
        var x:float=-22+float(spark)*9+sin(clock*3+spark)*5
        draw_circle(Vector2(x,-50-age*26),
            1.8+2.4*(1.0-age),
            Color(1,.63,.24,(1.0-age)*(.4+.4*charging)))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-26-pressure*.2,-40+lurch),
        Vector2(0,-66-pressure*.5),
        Vector2(29+pressure*.2,-40-lurch),
        Vector2(40+pressure*.3,12),
        Vector2(0,37),Vector2(-39-pressure*.3,12)
    ]),Color("4e343b"))
    for i in range(4):
        draw_line(Vector2(-29+i*18,-22),Vector2(-15+i*15,30),metal,7,true)
    draw_circle(Vector2(0,-19),21+pressure*.45+charging*5,
        Color("ff9d53"))
    draw_circle(Vector2(0,-19),10+charging*6,
        Color(1,.78,.32,.24+.35*charging))
    if strike_recoil>0:
        for shard in range(9):
            var angle:float=TAU*float(shard)/9+clock
            draw_circle(Vector2.from_angle(angle)*(20+(1-strike_recoil/.32)*35),
                3,Color(1,.65,.32,strike_recoil/.32*.7))
    if vent_time>0.0:
        var pressure_drop:float=clampf(vent_time/PRESSURE_VENT_DURATION,0,1)
        for steam in range(11):
            var x:float=-27+float(steam)*5.4+sin(clock*11+steam)*8
            var y:float=-48-(1.0-pressure_drop)*(30+steam%3*16)
            draw_circle(Vector2(x,y),4+float(steam%3)*2,
                Color(.78,.87,.91,.46*pressure_drop))
            draw_line(Vector2(x,y+7),Vector2(x+sin(clock*5+steam)*4,y-5),
                Color(.96,.79,.67,.53*pressure_drop),2,true)
    draw_circle(Vector2(-11,-25),7,Color("fff1d9"))
    draw_circle(Vector2(11,-25),7,Color("fff1d9"))
    draw_circle(Vector2(-11,-25),3,Color("4f2c37"))
    draw_circle(Vector2(11,-25),3,Color("4f2c37"))
    _draw_forge_details()
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if warning>0:
        var marker:Vector2=marked-global_position
        draw_arc(marker,72,0,TAU,50,Color(1,.6,.29,.85),4,true)
        draw_line(Vector2.ZERO,marker,Color(.93,.49,.28,.45),3,true)
        draw_string(ThemeDB.fallback_font,marker+Vector2(-53,-83),
            "MOLTEN STRIKE",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffe0b5"))
    draw_rect(Rect2(-33,-78,66,6),Color("3b2633"))
    draw_rect(Rect2(-32,-77,64*health/max_health,4),metal)

# v13.6: industrial pistons, vent lattice and articulated hammer claws.
func _draw_forge_details()->void:
    var heat:float=sin(furnace_pulse)*3
    var charge:float=clampf(1-warning/.95,0,1) if warning>0 else 0
    for side in [-1.0,1.0]:
        # Silhouette reads as a forged machine, not a round fire elemental.
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*23,-32),Vector2(side*35,-55),
            Vector2(side*48,-42),Vector2(side*36,-14)]),
            Color("47323a"))
        draw_line(Vector2(side*36,-18),Vector2(side*53,-2-14*charge),
            Color("e2a37b"),6,true)
        draw_line(Vector2(side*53,-2-14*charge),
            Vector2(side*59,23-14*charge),Color("67454a"),8,true)
        for finger in range(3):
            draw_line(Vector2(side*59,23-14*charge),
                Vector2(side*(64+finger*4),29+finger*6-14*charge),
                Color("ffb377"),2.7,true)
        for piston in range(3):
            draw_line(Vector2(side*(25+piston*4),-16),
                Vector2(side*(30+piston*4),1+heat),
                Color("e47e55"),2,true)
    # Porthole and sharp seam lines on a blackened smelter hull.
    draw_arc(Vector2(0,-19),24,0,TAU,32,Color("302632"),4,true)
    for crack in range(7):
        var angle:float=TAU*crack/7+clock*.08
        var v:Vector2=Vector2.from_angle(angle)
        draw_line(Vector2(0,-19)+v*21,
            Vector2(0,-19)+v*(34+heat*.25),
            Color("ff9b51"),2.6,true)
    for vent in range(4):
        draw_line(Vector2(-15+vent*10,-49),
            Vector2(-12+vent*10,-54-absf(sin(ember_clock+vent))*8),
            Color(.98,.66,.36,.65),3,true)
