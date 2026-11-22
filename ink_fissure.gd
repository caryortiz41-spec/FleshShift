extends Node2D
## Ink Demon basic: a quick whip creates a creeping, persistent ink fissure.
## Foes crossing the line take limited damage; ink-sensitive ranged foes are silenced.
const RANGE:=178.0
const LIFETIME:=2.25
const TICK_INTERVAL:=.46
const DAMAGE:=13.0
const MAX_TICKS:=4
const BAND_HEIGHT:=66.0
var facing:float=1.0
var shooter:Node2D
var age:float=0.0
var pulse_clock:float=.08
var pulse_count:int=0
var touched:Dictionary={}
func _ready()->void:
    z_index=3
    add_to_group("ink_fissure")
func _physics_process(delta:float)->void:
    age+=delta
    pulse_clock-=delta
    while pulse_clock<=0 and pulse_count<MAX_TICKS and age<LIFETIME:
        _pulse()
        pulse_clock+=TICK_INTERVAL
    if age>=LIFETIME:
        queue_free()
    else:
        queue_redraw()
func _pulse()->void:
    if pulse_count>=MAX_TICKS:return
    pulse_count+=1
    var hits:int=0
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage"):
            continue
        var offset:Vector2=foe.global_position-global_position
        if offset.x*facing < 0 or offset.x*facing>RANGE or absf(offset.y)>BAND_HEIGHT:
            continue
        if foe.has_method("can_receive_attack_at"):
            if not bool(foe.can_receive_attack_at(global_position,RANGE,facing,false)):
                continue
        var key:int=foe.get_instance_id()
        var count:int=int(touched.get(key,0))
        if count>=MAX_TICKS:continue
        touched[key]=count+1
        foe.take_damage(DAMAGE)
        hits+=1
        if is_instance_valid(foe) and foe.has_method("apply_ink_bind"):
            # Short disable makes ranged foes lose their windup.
            foe.apply_ink_bind(1.1)
    if hits>0 and is_instance_valid(shooter):
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(hits,6))
func _draw()->void:
    var fade:float=clampf((LIFETIME-age)/.7,0,1)
    var black:Color=Color(.10,.07,.20,.65*fade)
    var purple:Color=Color(.64,.44,.92,.54*fade)
    draw_colored_polygon(PackedVector2Array([
        Vector2.ZERO,Vector2(facing*RANGE*.35,-24),
        Vector2(facing*RANGE*.74,-15),Vector2(facing*RANGE,0),
        Vector2(facing*RANGE*.78,16),Vector2(facing*RANGE*.31,25)
    ]),black)
    draw_line(Vector2(0,-2),Vector2(facing*RANGE,0),purple,3,true)
    for i in range(10):
        var x:float=facing*float(i+1)*RANGE/11
        var height:float=12+float(i%4)*9+sin(age*7+i)*6
        draw_line(Vector2(x,0),Vector2(x+facing*5,-height),
            Color(.72,.51,1,.40*fade),4,true)
        draw_circle(Vector2(x+facing*5,-height),3,Color(.88,.72,1,.53*fade))
