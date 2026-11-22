extends Node2D
## Glutton Beast basic: an appetizing false-lunge and a brutal double chomp.
## The second bite can catch an enemy that approached during the windup.
const BITE_DELAY:=.11
const SECOND_DELAY:=.35
const REACH:=135.0
const HEIGHT:=90.0
const FIRST_DAMAGE:=29.0
const SECOND_DAMAGE:=38.0
const HEAL_PER_HIT:=5.0
var shooter:CharacterBody2D
var facing:float=1.0
var elapsed:float=0.0
var first_fired:bool=false
var second_fired:bool=false
var first_hits:int=0
var second_hits:int=0
var hit_once:Array[Node2D]=[]
var hit_twice:Array[Node2D]=[]
func _ready()->void:
    z_index=6
    add_to_group("glutton_chomp")
func _physics_process(delta:float)->void:
    elapsed+=delta
    if not first_fired and elapsed>=BITE_DELAY:
        first_fired=true
        first_hits=_bite(FIRST_DAMAGE,hit_once)
    if not second_fired and elapsed>=SECOND_DELAY:
        second_fired=true
        second_hits=_bite(SECOND_DAMAGE,hit_twice)
    if elapsed>=.68:
        queue_free()
    else:
        queue_redraw()
func _bite(amount:float,struck:Array[Node2D])->int:
    var total:int=0
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage") or foe in struck:
            continue
        var offset:Vector2=foe.global_position-global_position
        if offset.x*facing<0 or offset.x*facing>REACH or absf(offset.y)>HEIGHT:
            continue
        if foe.has_method("can_receive_attack_at"):
            if not bool(foe.can_receive_attack_at(global_position,REACH,facing,false)):
                continue
        struck.append(foe)
        foe.take_damage(amount)
        total+=1
    if total>0 and is_instance_valid(shooter):
        shooter.health=minf(shooter.max_health,shooter.health+float(total)*HEAL_PER_HIT)
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(total,6))
    return total
func _draw()->void:
    var phase:float=clampf(elapsed/SECOND_DELAY,0,1)
    var opening:float=24+17*sin(phase*PI*2)
    var teeth:Color=Color("fff3d2")
    var gum:Color=Color("d55287")
    var tip:float=REACH*.70
    var jaw:float=tip*facing
    draw_arc(Vector2(jaw,0),53,PI*.18,PI*.82,22,gum,10,true)
    draw_arc(Vector2(jaw,0),53,-PI*.82,-PI*.18,22,gum,10,true)
    for i in range(6):
        var x:float=jaw+facing*(i-2.5)*16
        draw_colored_polygon(PackedVector2Array([
            Vector2(x,-opening),Vector2(x+facing*6,-3),
            Vector2(x+facing*12,-opening)
        ]),teeth)
        draw_colored_polygon(PackedVector2Array([
            Vector2(x,opening),Vector2(x+facing*6,3),
            Vector2(x+facing*12,opening)
        ]),teeth)
    if not first_fired:
        draw_string(ThemeDB.fallback_font,Vector2(jaw-21,-84),"YUM!",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffc7e0"))
    elif not second_fired:
        draw_arc(Vector2(jaw,0),67,0,TAU,28,Color("ffafcb"),3,true)
