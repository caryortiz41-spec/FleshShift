extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
signal defeated(xp:int)
const BOLT=preload("res://library_ink_bolt.gd")
var health:=85.0
var max_health:=85.0
var center:=Vector2.ZERO
var elapsed:=0.0
# Separate hover movement from visual animation while the aimed volley charges.
var hover_clock:=0.0
var cooldown:=1.0
var warning:=0.0
var ink_bound:float=0.0
var target:CharacterBody2D
var aim:=Vector2.RIGHT
var shot_count:=0
var flash:=0.0
# Organic counterplay: heavy hits during a spit warning cause coughing,
# breaking the chant. A weak hit cannot silence the specter.
const COUGH_THRESHOLD:=26.0
const COUGH_DURATION:=.47
var coughing:float=0.0
var interrupted_spells:int=0
# Wraith briefly recoils and exhales ink after finishing a real three-shard cast.
const SPIT_RECOVERY_DURATION:=.38
var spit_recovery:float=0.0
# Ink-body rebound only: no changes to hover, aim or shard spawn.
const HIT_INK_RECOIL_DURATION:float=.32
var hit_ink_recoil_time:float=0.0
var hit_ink_recoil_strength:float=0.0
var hit_ink_recoil_direction:float=1.0
func _ready()->void:
    center=position
    add_to_group("enemy")
    add_to_group("library_enemy")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta:float)->void:
    elapsed+=delta
    flash=maxf(0,flash-delta)
    spit_recovery=maxf(0.0,spit_recovery-delta)
    hit_ink_recoil_time=maxf(0.0,hit_ink_recoil_time-delta)
    if coughing>0.0:
        coughing=maxf(0.0,coughing-delta)
        queue_redraw()
        return
    if ink_bound>0:
        ink_bound=maxf(0.0,ink_bound-delta)
        warning=0.0
        queue_redraw()
        return
    # Lock the launch origin for the complete 0.85s warning. The three
    # annotated rays therefore predict where all three ink shards will fire.
    # Keep elapsed advancing so ink, mouth and tendrils still animate.
    if warning<=0.0:
        hover_clock+=delta
        position=center+Vector2(sin(hover_clock*.9)*18,sin(hover_clock*1.4)*20)
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if warning>0:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _fire()
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<470:
        cooldown-=delta
        if cooldown<=0:
            cooldown=3.2
            warning=.85
            var diff:Vector2=target.global_position-global_position
            aim=diff.normalized() if diff.length()>1 else Vector2.RIGHT
    queue_redraw()
func apply_ink_bind(duration:float)->void:
    ink_bound=maxf(ink_bound,duration)
    warning=0.0
    cooldown=maxf(cooldown,ink_bound)
    queue_redraw()

func _fire()->void:
    spit_recovery=SPIT_RECOVERY_DURATION
    for angle in [-.18,.0,.18]:
        var shot:=Node2D.new()
        shot.set_script(BOLT)
        shot.name="InkShard_%d" % shot_count
        get_parent().add_child(shot)
        shot.global_position=global_position
        shot.velocity=aim.rotated(angle)*290
        shot_count+=1
func take_damage(amount:float)->void:
    if health<=0.0:
        return
    if warning>0.0 and amount>=COUGH_THRESHOLD:
        warning=0.0
        coughing=COUGH_DURATION
        interrupted_spells+=1
        cooldown=maxf(cooldown,1.1)
    health=maxf(0,health-amount)
    hit_ink_recoil_time=HIT_INK_RECOIL_DURATION
    hit_ink_recoil_strength=.35 if amount<32.0 else (.68 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        hit_ink_recoil_direction=signf(global_position.x-target.global_position.x)
    flash=.15
    IMPACT_FX.spawn(self,amount,0.92,Color(0.84,0.7,1))
    if health<=0:
        defeated.emit(48)
        remove_from_group("enemy")
        remove_from_group("library_enemy")
        queue_free()
func _draw()->void:
    # Distort only the wraith and its loose paper mantle. The targeting
    # guides and health bar are drawn after restoring the base transform.
    var recoil_weight:float=pow(clampf(hit_ink_recoil_time/HIT_INK_RECOIL_DURATION,0.0,1.0),2.0)*hit_ink_recoil_strength
    draw_set_transform(Vector2(hit_ink_recoil_direction*11.0*recoil_weight,4.0*recoil_weight),
        hit_ink_recoil_direction*.23*recoil_weight,
        Vector2(1.0+.13*recoil_weight,1.0-.15*recoil_weight))
    var glow:=Color("f3ebff") if flash>0 else Color("a695d6")
    var inhale:float=sin(elapsed*3.2)*3.5
    var recoil:float=(1.0-warning/.85)*7.0 if warning>0 else 0.0
    if spit_recovery>0.0:
        recoil-=9.0*spit_recovery/SPIT_RECOVERY_DURATION
    var gagging:bool=(warning>0 and warning<.42) or coughing>0
    # Floating ink specters swell like lungs, drag tentacles, and
    # contract their mouths before spitting three dark pages.
    for tendril in range(5):
        var x:float=-27+tendril*14.0
        var whip:float=sin(elapsed*4.5+tendril*1.7)*12
        draw_line(Vector2(x,10),Vector2(x+whip,43+inhale),
            Color(.56,.45,.76,.55),4,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-25-inhale*.25,-27-recoil),Vector2(5,-39-inhale-recoil),
        Vector2(30+inhale*.25,-22-recoil),Vector2(23,26),Vector2(-16,34)
    ]),Color("2f294b"))
    draw_arc(Vector2(0,-recoil*.45),30+inhale,PI*.1,TAU-PI*.1,38,glow,6,true)
    if spit_recovery>0.0:
        var exhale:float=spit_recovery/SPIT_RECOVERY_DURATION
        for ink in range(7):
            var angle:float=-.5+float(ink)*.17
            var drip:Vector2=aim.rotated(angle)*(26+26*(1-exhale))
            draw_circle(drip+Vector2(0,6),2+float(ink%3),
                Color(.71,.57,.95,.57*exhale))
    if gagging:
        draw_circle(Vector2(0,11),7+4*sin(elapsed*20),Color("161024"))
        if coughing>0:
            var cough_strength:float=clampf(coughing/COUGH_DURATION,0,1)
            for splash in range(6):
                var vx:float=-21+float(splash)*9+sin(elapsed*15+splash)*5
                var vy:float=22+float(splash%3)*9+(1.0-cough_strength)*22
                draw_circle(Vector2(vx,vy),3+float(splash%2)*2,
                    Color(.56,.40,.81,.75*cough_strength))
        for bubble in range(4):
            var t:float=fposmod(elapsed*1.7+bubble*.28,1.0)
            draw_circle(Vector2(-10+bubble*7,5-t*36),
                2.5+t*3.0,Color(.71,.57,.95,.47*(1-t)))
    draw_circle(Vector2(-7,-10),6,Color("d7d1ff"))
    draw_circle(Vector2(12,-8),6,Color("d7d1ff"))
    for i in range(4):
        draw_line(Vector2(-30+i*20,26),Vector2(-37+i*22,50+sin(elapsed*3+i)*8),
            glow,3,true)
    _draw_manuscript_anatomy()
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if warning>0:
        draw_line(Vector2.ZERO,aim*420,Color(.75,.61,1,.4),2.5,true)
        for angle in [-.18,.18]:
            draw_line(Vector2.ZERO,aim.rotated(angle)*230,Color(.76,.6,1,.42),2,true)
        draw_arc(Vector2.ZERO,48,0,TAU,35,Color(.85,.73,1,.6),3,true)
    draw_rect(Rect2(-34,-62,68,6),Color("201e32"))
    draw_rect(Rect2(-33,-61,66*health/max_health,4),glow)


# v13.5: ink-wraith anatomy: orbiting books, calligraphic ribs, exposed quill
# crown and a mouth that contracts before its existing three-shard volley.
func _draw_manuscript_anatomy() -> void:
    var breath:float=sin(elapsed*3.2)*3.5
    var charge:float=clampf(warning/.85,0,1)
    # Floating book-page mantle, offset from the soft central ink mass.
    for side in [-1.0,1.0]:
        var curl:float=sin(elapsed*3.4+side)*9
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*19,-27),Vector2(side*(33+curl*.25),-38),
            Vector2(side*(48+curl),-13),
            Vector2(side*(42+curl),19+breath),
            Vector2(side*24,28)]),Color(.45,.37,.62,.61))
        for stripe in range(4):
            var yy:float=-21+stripe*10+breath*.15
            draw_line(Vector2(side*27,yy),Vector2(side*(36+curl*.6),yy-3),
                Color(.79,.69,.9,.42),1.6,true)
    # Floating spines and page fragments pulled around the body.
    for page in range(7):
        var angle:float=TAU*page/7+elapsed*.47
        var point:Vector2=Vector2.from_angle(angle)*(44+sin(elapsed+page)*5)
        draw_colored_polygon(PackedVector2Array([
            point+Vector2(-6,-8),point+Vector2(5,-6),
            point+Vector2(7,8),point+Vector2(-4,6)]),
            Color(.83,.78,.89,.45))
        draw_line(point+Vector2(-3,-1),point+Vector2(4,0),
            Color(.33,.24,.45,.61),1.5,true)
    # Crown consists of three sharp broken quills dripping black ink.
    for quill in range(3):
        var xx:float=-17+quill*16
        var height:float=15+quill%2*11
        draw_colored_polygon(PackedVector2Array([
            Vector2(xx-5,-29),Vector2(xx+3,-39-height),
            Vector2(xx+8,-27)]),Color("aeb0df"))
        draw_circle(Vector2(xx+3,-39-height),2,Color("21192f"))
    # Face gapes while warning and develops multiple lit iris slits.
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*10,-10),7,Color("28223d"))
        draw_circle(Vector2(side*10,-10),3.8,
            Color("f2e3ff") if warning==0 else Color("e7a5fa"))
        draw_line(Vector2(side*6,-13),Vector2(side*14,-9),
            Color("786a96"),1.5,true)
    var maw:float=4.0+charge*8.0+absf(sin(elapsed*5))*2
    draw_colored_polygon(PackedVector2Array([
        Vector2(-11,11),Vector2(11,11),
        Vector2(8,11+maw),Vector2(-8,11+maw)]),
        Color("100d1f"))
    for tooth in range(5):
        var xx:float=-8+tooth*4
        draw_line(Vector2(xx,12),Vector2(xx+1,17+charge*2),
            Color("ead9f5"),1.7,true)
