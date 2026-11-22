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
# A shielded guardian should look alive: breathing, weight shifts, attacks,
# stagger responses and armor shatter all have dedicated visible animation.
var stagger_time:float=0.0
var shield_break_time:float=0.0
var strike_recoil:float=0.0
var breath_phase:float=0.0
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
    breath_phase+=delta*2.4
    stagger_time=maxf(0.0,stagger_time-delta)
    shield_break_time=maxf(0.0,shield_break_time-delta)
    strike_recoil=maxf(0.0,strike_recoil-delta)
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
    if stagger_time>0:
        # A real stagger also suspends the attack preparation; a blocked
        # gear only rattles the shield and cannot force permanent stun.
        queue_redraw()
        return
    if warning>0:
        warning=maxf(0.0,warning-delta)
        if warning<=0 and not target.transport_locked:
            if absf(offset.x)<ATTACK_RANGE and absf(offset.y)<72 and offset.x*facing>=-14:
                target.take_damage(ATTACK_DAMAGE)
                attack_count+=1
                strike_recoil=.32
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
        shield_break_time=.85
        stagger_time=.32
        # A committed counterattack must be interruptible by an actual
        # guard breaker. Ordinary chip damage does not cancel windup.
        warning=0.0
        cooldown=maxf(cooldown,1.10)
        _apply_damage(amount)
        return true
    if kind==0 and _front_guard(incoming):
        guard_flash=.35
        stagger_time=.11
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
    stagger_time=maxf(stagger_time,.16)
    if health<=0:
        defeated.emit(65)
        remove_from_group("enemy")
        remove_from_group("armored_enemy")
        queue_free()
    else:
        IMPACT_FX.spawn(self,amount,.8,Color("f3dca2"))
    queue_redraw()
func _draw()->void:
    # Head and chest breathe out of phase; a blocked blow rattles armor.
    var inhale:float=sin(breath_phase)*2.8
    var step:float=sin(clock*3.1)*2.3
    var recoil:float=sin(stagger_time*38.0)*stagger_time*18.0
    var thrust:float=0.0
    if warning>0:
        thrust=-19.0*clampf(1.0-warning/WARNING_TIME,0,1)
    elif strike_recoil>0:
        thrust=34.0*clampf(strike_recoil/.32,0,1)
    var bob:float=sin(clock*3.5)*1.6+inhale*.38
    var body:Color=Color("ced4d0") if hurt_flash>0 else Color("586679")
    var bronze:Color=Color("e6bc78")
    # Heavy feet alternate slowly, lagging behind a body that inhales.
    for side in [-1.0,1.0]:
        var foot_x:float=side*12.0+step*side
        draw_line(Vector2(side*11.0,-14+bob),Vector2(foot_x,15+step*side),
            Color("3a4454"),13,true)
        draw_line(Vector2(foot_x-8,16+step*side),Vector2(foot_x+9,16+step*side),
            Color("9a9b8e"),5,true)
    draw_rect(Rect2(-18+recoil,-56+bob+inhale*.3,36,48),Color("25303e"))
    draw_rect(Rect2(-14+recoil,-54+bob+inhale*.3,28,40),body)
    for rib in range(3):
        draw_line(Vector2(-12+recoil,-39+rib*9+bob),
            Vector2(13+recoil,-39+rib*9+bob),Color("a7aba6",.48),2)
    draw_circle(Vector2(recoil*.55,-67+bob-inhale*.3),17,Color("2a3040"))
    draw_circle(Vector2(recoil*.55,-67+bob-inhale*.3),13,body)
    draw_line(Vector2(-8+recoil*.55,-69+bob),Vector2(8+recoil*.55,-69+bob),bronze,3)
    # Off-hand lifts its spear during windup, visibly extending on impact.
    var shoulder:Vector2=Vector2(-facing*14+recoil,-36+bob)
    var wrist:Vector2=Vector2(-facing*31+recoil,-34+bob+thrust*.35)
    draw_line(shoulder,wrist,Color("63748a"),10,true)
    var spear_start:Vector2=wrist+Vector2(-facing*18,16)
    var spear_end:Vector2=wrist+Vector2(facing*(95+thrust),-13+thrust*.12)
    draw_line(spear_start,spear_end,Color("816653"),5,true)
    draw_colored_polygon(PackedVector2Array([
        spear_end+Vector2(facing*19,0),
        spear_end+Vector2(-facing*7,-9),
        spear_end+Vector2(-facing*7,9)
    ]),Color("e7dfc3"))
    if shield_health>0:
        var x:float=facing*36+recoil*.4
        var metal:Color=Color("ffe9a7") if guard_flash>0 else bronze
        draw_line(Vector2(facing*11,-38+bob),
            Vector2(x,-31+bob),Color("63748a"),10,true)
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-facing*12,-68+bob),
            Vector2(x+facing*16,-59+bob),
            Vector2(x+facing*16,-20+bob),
            Vector2(x,-5+bob),
            Vector2(x-facing*12,-20+bob)
        ]),Color("554550"))
        draw_line(Vector2(x,-59+bob),Vector2(x,-14+bob),metal,6,true)
        draw_circle(Vector2(x,-35+bob),7,metal)
        if guard_flash>0:
            for spark in range(5):
                var angle:float=TAU*float(spark)/5.0+clock*4
                var v:Vector2=Vector2.from_angle(angle)
                draw_line(Vector2(x,-35+bob)+v*15,
                    Vector2(x,-35+bob)+v*(24+guard_flash*16),
                    Color(1,.83,.43,clampf(guard_flash/.65,0,1)),3,true)
    else:
        # Lost guard leaves jagged, detached shield shards that fall away.
        for i in range(5):
            var shatter:float=clampf(shield_break_time/.85,0,1)
            var x:float=facing*(29+i*8)+facing*(1-shatter)*18
            var y:float=-12+bob+(1-shatter)*32-i%3*5
            draw_line(Vector2(x,y),Vector2(x+facing*4,y-8),bronze,3)
            if shield_break_time>0:
                draw_circle(Vector2(x+facing*(6+i*4),y+7),
                    2+float(i%2),Color(1,.78,.35,.7*shatter))
    if warning>0:
        var progress:float=clampf(1.0-warning/WARNING_TIME,0,1)
        draw_arc(Vector2(0,-73),37,PI,TAU,20,Color("ffb470"),4,true)
        draw_line(Vector2(0,-97),Vector2(0,-97+40*progress),Color("fce19a"),5,true)
        draw_string(ThemeDB.fallback_font,Vector2(-33,-112),"THRUST!",
            HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ffe5a5"))
