extends Node2D
## Molten Juggernaut basic: crushing close impact and lingering slag heat.
const SMASH_DELAY:=.24
const SMASH_REACH:=118.0
const SMASH_DAMAGE:=56.0
const EMBER_INTERVAL:=.55
const EMBER_DAMAGE:=9.0
const EMBER_RADIUS:=112.0
const EMBER_PULSES:=3
var facing:float=1.0
var shooter:Node2D
var elapsed:float=0.0
var smashed:bool=false
var pulse_count:int=0
var pulse_clock:float=SMASH_DELAY+EMBER_INTERVAL
var smash_hits:int=0
var ember_hits:int=0
var impacted:Array[Node2D]=[]
func _ready()->void:
    z_index=4
    add_to_group("molten_impact")
func _physics_process(delta:float)->void:
    elapsed+=delta
    if not smashed and elapsed>=SMASH_DELAY:
        smashed=true
        _smash()
    while smashed and pulse_count<EMBER_PULSES and elapsed>=pulse_clock:
        _ember_pulse()
        pulse_clock+=EMBER_INTERVAL
    if elapsed>=SMASH_DELAY+EMBER_INTERVAL*(EMBER_PULSES+1)+.18:
        queue_free()
    else:
        queue_redraw()
func _smash()->void:
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage") or foe in impacted:
            continue
        var diff:Vector2=foe.global_position-global_position
        if diff.x*facing<0 or diff.x*facing>SMASH_REACH or absf(diff.y)>94:
            continue
        if not _can_damage(foe,SMASH_REACH):
            continue
        impacted.append(foe)
        foe.take_damage(SMASH_DAMAGE)
        smash_hits+=1
    _confirm(smash_hits)
func _ember_pulse()->void:
    pulse_count+=1
    var hits:int=0
    var ember_center:Vector2=global_position+Vector2(facing*85,0)
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage"):
            continue
        if foe.global_position.distance_to(ember_center)>EMBER_RADIUS:
            continue
        if not _can_damage(foe,EMBER_RADIUS,ember_center):
            continue
        foe.take_damage(EMBER_DAMAGE)
        hits+=1
    ember_hits+=hits
    _confirm(hits)
func _can_damage(foe:Node2D,reach:float,source:Vector2=Vector2.INF)->bool:
    if not foe.has_method("can_receive_attack_at"):
        return true
    var origin:Vector2=global_position if source==Vector2.INF else source
    # Molten embers cover a circle; the initial smash has a facing.
    return bool(foe.can_receive_attack_at(origin,reach,facing,source!=Vector2.INF))
func _confirm(hits:int)->void:
    if hits>0 and is_instance_valid(shooter):
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(hits,6))
func _draw()->void:
    var center:Vector2=Vector2(facing*85,0)
    var gold:Color=Color("ffc46d")
    if not smashed:
        var charge:float=clampf(elapsed/SMASH_DELAY,0,1)
        draw_arc(center,46,PI,TAU,30,Color(gold,.3+charge*.7),5,true)
        draw_colored_polygon(PackedVector2Array([
            center+Vector2(-30,-24-charge*24),center+Vector2(30,-24-charge*24),
            center+Vector2(40,4),center+Vector2(-40,4)
        ]),Color("873e32",.7))
        draw_string(ThemeDB.fallback_font,center+Vector2(-37,-90),"SMASH!",HORIZONTAL_ALIGNMENT_LEFT,-1,14,gold)
        return
    var fade:float=clampf(1-(elapsed-SMASH_DELAY)/(EMBER_INTERVAL*(EMBER_PULSES+1)),0,1)
    draw_circle(center,EMBER_RADIUS,Color(1,.22,.04,.1*fade))
    draw_arc(center,EMBER_RADIUS,0,TAU,48,Color(1,.45,.07,.22*fade),4,true)
    for i in range(10):
        var v:Vector2=Vector2.from_angle(TAU*float(i)/10.0+elapsed*.6)
        var pos:Vector2=center+v*(33+(i%4)*17)
        draw_circle(pos,5+(i%3)*2,Color(1,.44,.08,.45*fade))
        draw_line(pos,pos+Vector2(0,-17-8*sin(elapsed*4+i)),Color(1,.77,.32,.64*fade),3,true)
