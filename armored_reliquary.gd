extends CharacterBody2D
## Iron Reliquary: directional guard gives ricochet gears and skull bowling
## distinct tactical value. Shield facing is deliberate, not instant tracking.
signal defeated(xp:int)
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const MAX_HEALTH:=118.0
const SHIELD_HEALTH:=62.0
const WARNING_TIME:=.95
const STRIKE_COOLDOWN:=2.4
const ATTACK_RANGE:=115.0
const ATTACK_DAMAGE:=17.0
var health:float=MAX_HEALTH
var shield_health:float=SHIELD_HEALTH
var facing:float=-1.0
var target:CharacterBody2D
var guard_flash:float=0.0
var hurt_flash:float=0.0
var warning:float=0.0
var cooldown:float=.8
var clock:float=0.0
var attack_locked:bool=false
var attack_count:int=0
func _ready()->void:
    add_to_group("enemy")
    add_to_group("armored_enemy")
    var hit:=CollisionShape2D.new()
    var rect:=RectangleShape2D.new()
    rect.size=Vector2(48,69)
    hit.shape=rect
    add_child(hit)
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    z_index=4
func _physics_process(delta:float)->void:
    clock+=delta
    guard_flash=maxf(0.0,guard_flash-delta)
    hurt_flash=maxf(0.0,hurt_flash-delta)
    cooldown=maxf(0.0,cooldown-delta)
    velocity.y=minf(680.0,velocity.y+1050.0*delta)
    move_and_slide()
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if not is_instance_valid(target) or health<=0:
        queue_redraw()
        return
    var offset:Vector2=target.global_position-global_position
    # No instant facing flips: flank attacks and reflected gears are viable.
    if warning>0:
        warning=maxf(0.0,warning-delta)
        if warning<=0 and not target.transport_locked:
            if absf(offset.x)<ATTACK_RANGE and absf(offset.y)<72 and offset.x*facing>=-14:
                target.take_damage(ATTACK_DAMAGE)
                attack_count+=1
    elif cooldown<=0 and absf(offset.x)<ATTACK_RANGE and absf(offset.y)<72 and offset.x*facing>=-14:
        warning=WARNING_TIME
        cooldown=STRIKE_COOLDOWN
    queue_redraw()
func _front_guard(incoming:float)->bool:
    return shield_health>0 and incoming*facing<-.1
func receive_signature_hit(kind:int,amount:float,incoming:float)->bool:
    # 0 gear: bounce harmlessly on the frontal guard, strike from behind.
    # 1 Golem's rolling head: break through guard, then damage the wearer.
    if kind==1 and shield_health>0:
        shield_health=0
        guard_flash=.65
        _apply_damage(amount)
        return true
    if kind==0 and _front_guard(incoming):
        guard_flash=.35
        queue_redraw()
        return false
    _apply_damage(amount)
    return true
func take_damage(amount:float)->void:
    # Conventional sword/tentacle/area attacks damage through the shield,
    # but are reduced while the shield is intact.
    _apply_damage(amount*(.30 if shield_health>0 else 1.0))
func _apply_damage(amount:float)->void:
    if health<=0:
        return
    health=maxf(0.0,health-amount)
    hurt_flash=.18
    if health<=0:
        defeated.emit(65)
        remove_from_group("enemy")
        remove_from_group("armored_enemy")
        queue_free()
    else:
        IMPACT_FX.spawn(self,amount,.8,Color("f3dca2"))
    queue_redraw()
func _draw()->void:
    var bob:float=sin(clock*3.5)*2
    var body:Color=Color("ced4d0") if hurt_flash>0 else Color("586679")
    var bronze:Color=Color("e6bc78")
    draw_rect(Rect2(-18,-56+bob,36,48),Color("25303e"))
    draw_rect(Rect2(-14,-54+bob,28,40),body)
    draw_rect(Rect2(-19,-14+bob,15,28),Color("3a4454"))
    draw_rect(Rect2(4,-14+bob,15,28),Color("3a4454"))
    draw_circle(Vector2(0,-67+bob),17,Color("2a3040"))
    draw_circle(Vector2(0,-67+bob),13,body)
    draw_line(Vector2(-8,-69+bob),Vector2(8,-69+bob),bronze,3)
    var arm:Vector2=Vector2(facing*28,-33+bob)
    draw_line(Vector2(facing*10,-39+bob),arm,Color("63748a"),10,true)
    # A broad, highly visible guard on the protected side.
    if shield_health>0:
        var x:float=facing*36
        var metal:Color=Color("ffe9a7") if guard_flash>0 else bronze
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-facing*12,-68+bob),
            Vector2(x+facing*16,-59+bob),
            Vector2(x+facing*16,-20+bob),
            Vector2(x,-5+bob),
            Vector2(x-facing*12,-20+bob)
        ]),Color("554550"))
        draw_line(Vector2(x,-59+bob),Vector2(x,-14+bob),metal,6,true)
        draw_circle(Vector2(x,-35+bob),7,metal)
    else:
        for i in range(5):
            var x:float=facing*(29+i*8)
            draw_line(Vector2(x,-12+bob),Vector2(x+facing*4,-18-i%3*5+bob),bronze,2)
    if warning>0:
        var progress:float=1.0-warning/WARNING_TIME
        draw_arc(Vector2(0,-73),37,PI,TAU,20,Color("ffb470"),4,true)
        draw_line(Vector2(0,-97),Vector2(0,-97+40*progress),Color("fce19a"),5,true)
        draw_string(ThemeDB.fallback_font,Vector2(-33,-112),"THRUST!",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ffe5a5"))
