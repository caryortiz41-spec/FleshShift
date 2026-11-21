extends Node2D
## Sweet-faced cupcakes open their icing into a jaw and lunge forward.
## Unlike gumdrop bombs they survive the chomp, with a long recovery.
signal defeated(xp:int)
const NOTICE_RANGE:=310.0
const ATTACK_RANGE:=151.0
const TELEGRAPH_SECONDS:=.95
const SUGAR_PILE=preload("res://sugar_pile.gd")
const DEVOUR_DURATION:=2.55
var devouring:=false
var devour_clock:=0.0
var sugar_spat:=false
var health:=112.0
var max_health:=112.0
var clock:=0.0
var warning:=0.0
var recovery:=1.3
var lunge_time:=0.0
var lunge_direction:=1.0
var has_bitten:=false
var flash:=0.0
var target:CharacterBody2D
var base_position:=Vector2.ZERO
var frosting_tint:=Color("ffcfed")
func _ready()->void:
    base_position=position
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    add_to_group("enemy")
    add_to_group("sugar_cupcake")
func _process(delta:float)->void:
    clock+=delta
    flash=maxf(0,flash-delta)
    if devouring:
        _process_devour(delta)
        queue_redraw()
        return
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            lunge_time=.36
            has_bitten=false
    elif lunge_time>0:
        lunge_time=maxf(0,lunge_time-delta)
        # Fast sweeping jaws strike along a short, readable horizontal path.
        position.x+=lunge_direction*265*delta
        if not has_bitten and is_instance_valid(target):
            var offset:Vector2=target.global_position-global_position
            if absf(offset.x)<47 and absf(offset.y)<94:
                # Only the final lethal bite triggers this comedic death.
                # Non-lethal hits preserve the ordinary knockback/hurt rules.
                if target.health<=23 and not target.transport_locked and target._hurt_time<=0:
                    _begin_devour()
                else:
                    target.take_damage(23)
                has_bitten=true
        if lunge_time<=0:
            recovery=2.2
            base_position=position
    else:
        position.y=base_position.y+sin(clock*3.3)*5
        recovery=maxf(0,recovery-delta)
        if recovery<=0 and is_instance_valid(target):
            var distance:float=global_position.distance_to(target.global_position)
            if distance<NOTICE_RANGE and distance<ATTACK_RANGE:
                lunge_direction=1 if target.global_position.x>=global_position.x else -1
                warning=TELEGRAPH_SECONDS
                recovery=2.0
    queue_redraw()
func _begin_devour()->void:
    if devouring or not is_instance_valid(target):
        return
    devouring=true
    devour_clock=0.0
    sugar_spat=false
    warning=0.0
    lunge_time=0.0
    target.begin_cupcake_death()
    # Keep camera on the cupcake so the special animation remains visible.
    var camera:=target.get_node_or_null("Camera2D") as Camera2D
    if camera:
        camera.position=global_position-target.global_position+Vector2(0,-70)

func _process_devour(delta:float)->void:
    devour_clock+=delta
    if devour_clock>=1.45 and not sugar_spat:
        sugar_spat=true
        var sugar:=Node2D.new()
        sugar.set_script(SUGAR_PILE)
        sugar.name="SpatOutSugarPile"
        get_parent().add_child(sugar)
        sugar.global_position=global_position+Vector2(lunge_direction*43,16)
    if devour_clock>=DEVOUR_DURATION:
        devouring=false
        if is_instance_valid(target):
            target.finish_cupcake_death()

func take_damage(amount:float)->void:
    if devouring:
        return
    health=maxf(0,health-amount)
    flash=.15
    if health<=0:
        defeated.emit(62)
        remove_from_group("enemy")
        queue_free()
func _draw()->void:
    var opening:float=(1-warning/TELEGRAPH_SECONDS if warning>0 else 1.0 if lunge_time>0 else 0.0)
    if devouring:
        opening=1.0 if devour_clock<.65 else (.0 if devour_clock<1.2 else 1.0 if devour_clock<1.63 else 0.0)
    var icing:Color=Color.WHITE if flash>0 else frosting_tint
    # Striped paper wrapper and visible ruffled top.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-29,-8),Vector2(29,-8),Vector2(22,30),Vector2(-22,30)
    ]),Color("b982a3"))
    for stripe in range(5):
        var x:float=-24+stripe*12
        draw_line(Vector2(x,-5),Vector2(x*.75,26),Color("fae3cb"),3,true)
    draw_circle(Vector2(0,-22),38,icing)
    draw_circle(Vector2(-23,-36),17,icing)
    draw_circle(Vector2(22,-35),18,icing)
    draw_circle(Vector2(0,-53),18,icing)
    # A cherry perched on top, even when the cupcake is attacking.
    draw_circle(Vector2(2,-73),10,Color("bd3d65"))
    draw_line(Vector2(3,-80),Vector2(13,-94),Color("427655"),3,true)
    draw_circle(Vector2(-14,-36),6,Color("fff9ee"))
    draw_circle(Vector2(14,-36),6,Color("fff9ee"))
    if devouring and devour_clock>.7 and devour_clock<1.4:
        # Triumphant, squinty-eyed gulp.
        draw_arc(Vector2(-14,-36),7,PI,TAU,13,Color("57354d"),3,true)
        draw_arc(Vector2(14,-36),7,PI,TAU,13,Color("57354d"),3,true)
    else:
        draw_circle(Vector2(-12,-36),3,Color("57354d"))
        draw_circle(Vector2(16,-36),3,Color("57354d"))
    if opening>0:
        # Frosting parts into a monstrous dark jaw full of sugar teeth.
        draw_colored_polygon(PackedVector2Array([
            Vector2(-33,-16),Vector2(33,-16),
            Vector2(27,-14+opening*25),Vector2(-27,-14+opening*25)
        ]),Color("49233f"))
        for tooth in range(7):
            var x:float=-27+tooth*9.0
            draw_line(Vector2(x,-13),Vector2(x+3,-13+opening*17),
                Color("fff5e1"),4,true)
        draw_line(Vector2(-33,-13-opening*12),Vector2(33,-13-opening*12),
            Color("fff6fd"),6,true)
    else:
        draw_arc(Vector2(0,-18),12,0,PI,20,Color("824d76"),4,true)
    if devouring and devour_clock<.68:
        # A tiny version of the swallowed hero visibly slides into the open
        # icing jaw before disappearing; the real player remains hidden.
        var consume:float=clampf(devour_clock/.68,0,1)
        var figurine_size:float=lerpf(13.0,2.0,consume)
        var mini_center:=Vector2(
            lunge_direction*(50-50*consume),
            -14-14*(1-consume))
        draw_circle(mini_center+Vector2(0,-figurine_size*.85),
            figurine_size*.38,Color("b9d5e4"))
        draw_line(mini_center,
            mini_center+Vector2(0,figurine_size),
            Color("b9d5e4"),maxf(1,figurine_size*.30),true)
        for side in [-1,1]:
            draw_line(mini_center+Vector2(0,figurine_size*.25),
                mini_center+Vector2(side*figurine_size*.6,figurine_size*.75),
                Color("b9d5e4"),maxf(1,figurine_size*.2),true)
    if devouring:
        var message:String="GULP!" if devour_clock<1.4 else "PTOOEY!" if devour_clock<1.92 else "SUGAR'D!"
        draw_string(ThemeDB.fallback_font,Vector2(-49,-111),
            message,HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("fff5d1"))
        if devour_clock>.45 and devour_clock<1.45:
            draw_circle(Vector2(0,-16),39+7*sin(devour_clock*17),
                Color(.99,.83,.91,.21))
    if warning>0:
        # The icing begins to crack; bright directional arrows mark the bite.
        var t:float=1-warning/TELEGRAPH_SECONDS
        draw_arc(Vector2(0,-26),49,0,TAU,44,Color(1,.85,.45,.55+.35*t),5,true)
        var direction:float=lunge_direction
        draw_line(Vector2(28*direction,-14),Vector2(125*direction,-14),
            Color(1,.80,.34,.55+.35*t),5,true)
        draw_line(Vector2(125*direction,-14),Vector2(108*direction,-25),
            Color("fff1b7"),4,true)
        draw_line(Vector2(125*direction,-14),Vector2(108*direction,-3),
            Color("fff1b7"),4,true)
        draw_string(ThemeDB.fallback_font,Vector2(-36,-110),
            "CHOMP!",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff1ce"))
    draw_rect(Rect2(-31,-111,62,5),Color("6f3b5b"))
    draw_rect(Rect2(-30,-110,60*health/max_health,3),icing)
