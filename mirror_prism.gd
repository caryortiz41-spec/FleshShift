extends Node2D
## Mirror Wraith basic: a glass duplicate strikes in front, then flips to
## the opposite side for a timed counter. Each phase hits each enemy once.
const FRONT_REACH:=205.0
const BACK_REACH:=165.0
const VERTICAL_TOLERANCE:=84.0
const REFLECTION_DELAY:=.38
const FRONT_DAMAGE:=35.0
const BACK_DAMAGE:=24.0
var facing:float=1.0
var shooter:Node2D
var elapsed:float=0.0
var reflected:bool=false
var initial_hits:int=0
var reflection_hits:int=0
var first_struck:Array[Node2D]=[]
var second_struck:Array[Node2D]=[]
func _ready()->void:
    z_index=6
    add_to_group("mirror_prism")
    call_deferred("_front_cut")
func _physics_process(delta:float)->void:
    elapsed+=delta
    if not reflected and elapsed>=REFLECTION_DELAY:
        reflected=true
        _back_cut()
    if elapsed>=REFLECTION_DELAY+.42:
        queue_free()
    else:
        queue_redraw()
func _front_cut()->void:
    initial_hits=_cut(facing,FRONT_REACH,FRONT_DAMAGE,first_struck)
func _back_cut()->void:
    reflection_hits=_cut(-facing,BACK_REACH,BACK_DAMAGE,second_struck)
func _cut(attack_facing:float,reach:float,damage:float,already:Array[Node2D])->int:
    var hits:int=0
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage") or foe in already:
            continue
        var offset:Vector2=foe.global_position-global_position
        if offset.x*attack_facing<0 or offset.x*attack_facing>reach or absf(offset.y)>VERTICAL_TOLERANCE:
            continue
        if foe.has_method("can_receive_attack_at"):
            if not bool(foe.can_receive_attack_at(global_position,reach,attack_facing,false)):
                continue
        already.append(foe)
        foe.take_damage(damage)
        hits+=1
    if hits>0 and is_instance_valid(shooter):
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(hits,6))
    return hits
func _draw()->void:
    var time_alpha:float=clampf((REFLECTION_DELAY+.42-elapsed)/.42,0,1) if reflected else 1.0
    var side:float=-facing if reflected else facing
    var span:float=BACK_REACH if reflected else FRONT_REACH
    var center:Vector2=Vector2(side*span*.55,-14)
    var cyan:Color=Color(.60,.92,1.0,.68*time_alpha)
    var white:Color=Color(.88,.98,1.0,.85*time_alpha)
    draw_colored_polygon(PackedVector2Array([
        center+Vector2(0,-62),center+Vector2(side*35,-6),
        center+Vector2(0,55),center+Vector2(-side*35,-6)
    ]),Color(.33,.60,.83,.19*time_alpha))
    draw_line(Vector2.ZERO,Vector2(side*span,-14),cyan,5,true)
    for i in range(6):
        var x:float=side*(24+float(i)*span/7)
        var y:float=sin(elapsed*21+i*2.1)*22-14
        var tri:PackedVector2Array=PackedVector2Array([
            Vector2(x,y-11),Vector2(x+side*12,y),Vector2(x,y+13)
        ])
        draw_colored_polygon(tri,white)
    if not reflected:
        var progress:float=clampf(elapsed/REFLECTION_DELAY,0,1)
        draw_arc(center,42,-PI*.5,-PI*.5+TAU*progress,36,white,3,true)
        draw_string(ThemeDB.fallback_font,center+Vector2(-40,-77),"REFLECT",HORIZONTAL_ALIGNMENT_LEFT,-1,13,white)
    else:
        draw_arc(center,55,0,TAU,40,cyan,4,true)
