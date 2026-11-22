extends Node2D
## Bone Colossus basic: three sequential ground-spike eruptions.
## Each spike is telegraphed before it emerges; airborne foes are safer.
const SPIKE_COUNT:=3
const FIRST_DELAY:=.16
const INTERVAL:=.20
const STEP:=92.0
const RADIUS:=46.0
const GROUND_TOLERANCE:=75.0
const DAMAGE:=31.0
var facing:float=1.0
var shooter:Node2D
var elapsed:float=0.0
var erupted_count:int=0
var total_hits:int=0
var struck:Array[Node2D]=[]
func _ready()->void:
    z_index=5
    add_to_group("bone_spike_wave")
func _physics_process(delta:float)->void:
    elapsed+=delta
    while erupted_count<SPIKE_COUNT and elapsed>=FIRST_DELAY+INTERVAL*erupted_count:
        _erupt(erupted_count)
        erupted_count+=1
    if elapsed>=FIRST_DELAY+INTERVAL*SPIKE_COUNT+.40:
        queue_free()
    else:
        queue_redraw()
func _erupt(index:int)->void:
    var impact:Vector2=global_position+Vector2(facing*(index+1)*STEP,0)
    var hits:int=0
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage") or foe in struck:
            continue
        var enemy:Node2D=foe as Node2D
        if absf(enemy.global_position.x-impact.x)>RADIUS:
            continue
        if absf(enemy.global_position.y-impact.y)>GROUND_TOLERANCE:
            continue
        if enemy.has_method("can_receive_attack_at"):
            if not bool(enemy.can_receive_attack_at(impact,RADIUS,facing,true)):
                continue
        struck.append(enemy)
        enemy.take_damage(DAMAGE)
        hits+=1
    total_hits+=hits
    if hits>0 and is_instance_valid(shooter):
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(hits,6))
func _draw()->void:
    var pale:Color=Color("dcebd2")
    for index in range(SPIKE_COUNT):
        var center:Vector2=Vector2(facing*(index+1)*STEP,0)
        var start:float=FIRST_DELAY+INTERVAL*index
        if elapsed<start:
            var urgency:float=clampf(1.0-(start-elapsed)/.20,0,1)
            draw_arc(center,32,PI,TAU,20,Color("edbf80",.30+urgency*.65),4,true)
            draw_line(center+Vector2(-27,0),center+Vector2(27,0),Color("f9c782",urgency),3,true)
            continue
        var grow:float=clampf((elapsed-start)/.12,0,1)
        var fade:float=clampf(1.0-(elapsed-start-.18)/.5,0,1)
        var height:float=100.0*grow
        draw_colored_polygon(PackedVector2Array([
            center+Vector2(-28,4),
            center+Vector2(0,-height),
            center+Vector2(28,4)
        ]),Color(pale,.88*fade))
        draw_line(center+Vector2(-6,-height*.12),center+Vector2(0,-height*.80),Color("fffcef",fade),3,true)
        for side in [-1.0,1.0]:
            draw_colored_polygon(PackedVector2Array([
                center+Vector2(side*22,0),
                center+Vector2(side*43,-height*.54),
                center+Vector2(side*36,0)
            ]),Color("9ba99b",fade*.8))
