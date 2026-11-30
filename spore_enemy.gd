extends CharacterBody2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
## Two fungal enemies: capcrawler patrol and a dangerous spore spitter.
signal defeated(xp: int)
var kind: int = 0
var health: float = 60.0
var max_health: float = 60.0
var home := 0.0
var facing := -1.0
var clock := 0.0
var warning := 0.0
var cooldown := 0.0
var flash := 0.0
# Creature artwork recoils without moving physics, aim reticle or flying spores.
const SPORE_HIT_RECOIL_DURATION:float=.30
var spore_hit_recoil_time:float=0.0
var spore_hit_recoil_strength:float=0.0
var spore_hit_recoil_direction:float=1.0
var target: CharacterBody2D
var aim_position := Vector2.ZERO
var spore_flying := false
var spore_position := Vector2.ZERO
var spore_velocity := Vector2.ZERO
var spore_lifetime := 0.0
var cough_clock:float=0.0
var breathing_phase:float=0.0
const SPORE_SPEED := 365.0
const SPORE_DAMAGE := 14.0
# Spitters heave and cough when a sufficiently strong blow bursts their
# swollen throat mid-windup. Crawlers keep their simpler contact behavior.
const SPITTER_INTERRUPT_THRESHOLD:=25.0
const SPITTER_COUGH_DURATION:=.48
var forced_cough_time:float=0.0
var interrupted_spits:int=0


func _ready() -> void:
    add_to_group("enemy")
    add_to_group("spore_enemy")
    home = global_position.x
    max_health = 65.0 if kind == 0 else 84.0
    health = max_health
    var hit := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(39,42)
    hit.shape = shape
    add_child(hit)
    target = get_tree().get_first_node_in_group("player") as CharacterBody2D

func _physics_process(delta: float) -> void:
    clock += delta
    cough_clock += delta
    breathing_phase += delta*(7.5 if warning>0 else 3.5)
    cooldown = maxf(0.0,cooldown-delta)
    flash = maxf(0.0,flash-delta)
    spore_hit_recoil_time=maxf(0.0,spore_hit_recoil_time-delta)
    forced_cough_time=maxf(0.0,forced_cough_time-delta)
    if not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    if absf(global_position.x-home)>125.0:
        facing = signf(home-global_position.x)
    # Hold the spitter's feet in place while its target marker is active:
    # a committed aim must be readable rather than drifting with the caster.
    # Crawlers keep their original patrol motion.
    velocity.x = 0.0 if kind==1 and warning>0.0 else facing*(84.0 if kind==0 else 41.0)
    velocity.y = minf(680.0,velocity.y+1150.0*delta)
    move_and_slide()
    if is_on_wall():
        facing *= -1.0
    if kind==1:
        _advance_spore_projectile(delta)
    if forced_cough_time>0.0:
        # Existing airborne spores still travel normally, but this
        # spitter cannot release its interrupted charged projectile.
        queue_redraw()
        return
    if is_instance_valid(target):
        var distance := global_position.distance_to(target.global_position)
        if kind==1:
            if warning>0.0:
                warning=maxf(0.0,warning-delta)
                if warning<=0.0:
                    _launch_spore()
            elif distance<310.0 and cooldown<=0.0:
                # Reticle holds still as the spitter commits to its shot.
                # Players can jump or run away before the projectile arrives.
                aim_position=target.global_position
                warning=0.9
                cooldown=3.1
        if cooldown<=0.0 and distance<39.0:
            target.take_damage(11.0 if kind==0 else 9.0)
            cooldown=1.2
    queue_redraw()

func _launch_spore() -> void:
    spore_position=Vector2(0,-24)
    var destination: Vector2 = to_local(aim_position)
    var direction := (destination-spore_position).normalized()
    if direction.length_squared()<0.5:
        direction=Vector2(facing,0)
    spore_velocity=direction*SPORE_SPEED
    spore_lifetime=1.6
    spore_flying=true

func _advance_spore_projectile(delta: float) -> void:
    if not spore_flying:
        return
    # Move in world space (convert back to local for drawing), preventing
    # spore shots from inheriting the parent's patrol movement.
    var previous: Vector2 = to_global(spore_position)
    var current: Vector2 = previous+spore_velocity*delta
    spore_position=to_local(current)
    spore_lifetime-=delta
    if is_instance_valid(target):
        # Swept collision avoids missing hits at high frame rates / fast shots.
        var player_pos: Vector2 = target.global_position
        var segment: Vector2=current-previous
        var fraction: float=clampf((player_pos-previous).dot(segment)/maxf(segment.length_squared(),1.0),0.0,1.0)
        var closest: Vector2=previous+segment*fraction
        if closest.distance_to(player_pos)<27.0:
            target.take_damage(SPORE_DAMAGE)
            spore_flying=false
    if spore_lifetime<=0.0:
        spore_flying=false

func take_damage(amount: float) -> void:
    if health<=0:
        return
    if kind==1 and warning>0.0 and amount>=SPITTER_INTERRUPT_THRESHOLD:
        warning=0.0
        forced_cough_time=SPITTER_COUGH_DURATION
        cooldown=maxf(cooldown,1.0)
        interrupted_spits+=1
    health=maxf(0.0,health-amount)
    flash=.2
    spore_hit_recoil_time=SPORE_HIT_RECOIL_DURATION
    spore_hit_recoil_strength=.34 if amount<32.0 else (.67 if amount<70.0 else 1.0)
    if is_instance_valid(target) and absf(global_position.x-target.global_position.x)>1.0:
        spore_hit_recoil_direction=signf(global_position.x-target.global_position.x)
    IMPACT_FX.spawn(self,amount,0.90,Color(0.78,1,0.57))
    if health<=0:
        defeated.emit(32 if kind==0 else 48)
        remove_from_group("enemy")
        remove_from_group("spore_enemy")
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    if spore_hit_recoil_time>0.0:
        var weight:float=pow(spore_hit_recoil_time/SPORE_HIT_RECOIL_DURATION,2.0)*spore_hit_recoil_strength
        # Crawler caps wobble broadly; spitters hunch and cough on impact.
        draw_set_transform(Vector2(spore_hit_recoil_direction*10.0*weight,4.0*weight),
            spore_hit_recoil_direction*(.18 if kind==0 else .11)*weight,
            Vector2(1.0+(.13 if kind==0 else .07)*weight,1.0-(.13 if kind==0 else .17)*weight))
    var cap := Color("e4ffdb") if flash>0 else (Color("9865a0") if kind==0 else Color("b85d69"))
    var bob := sin(clock*6.0)*2.0
    var inhale:float=sin(breathing_phase)*3.0
    var stance:float=sin(clock*(8.0 if kind==0 else 4.0))*5.0
    var coughing:bool=kind==1 and (fposmod(cough_clock,5.8)>5.15 or forced_cough_time>0.0)
    for side in [-1.0,1.0]:
        # Crawlers drag cap-legs; spitters brace with a staggered step.
        var drag:float=sin(clock*(9 if kind==0 else 4)+side*PI*.5)*5
        draw_line(Vector2(side*10,10),Vector2(side*16+drag,25+stance*side),
            Color("92ae82"),5,true)
    draw_rect(Rect2(-13-inhale*.2,-14+bob,26+inhale*.4,29),Color("b2ba85"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-29-inhale,-13+bob),Vector2(-20-inhale*.5,-37+bob),
        Vector2(0,-46+bob-inhale*.3),Vector2(20+inhale*.5,-37+bob),
        Vector2(29+inhale,-13+bob)
    ]),cap)
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*8,-5+bob),4,Color("1c2830"))
        draw_circle(Vector2(side*9,-6+bob),1.5,Color("c9ff8e"))
    if kind==0:
        for spot in [-12.0,0.0,12.0]:
            draw_circle(Vector2(spot,-30+bob+sin(spot)*3),4,Color("edc7e4"))
    else:
        # A swelling throat coughs visible spores before regular attacks.
        if coughing:
            var cough_t:float=(fposmod(cough_clock,5.8)-5.15)/.65
            draw_arc(Vector2(0,-10),11+cough_t*8,0,PI,22,
                Color("c9ef97"),4,true)
            for puff in range(6):
                var a:float=PI*(.18+.64*float(puff)/5)
                var drift:float=17+cough_t*(22+puff*7)
                draw_circle(Vector2.from_angle(a)*drift+Vector2(0,-24),
                    (5-puff*.45)*(1-cough_t*.35),Color(.78,1,.53,.45))
            if forced_cough_time>0.0:
                var burst:float=clampf(forced_cough_time/SPITTER_COUGH_DURATION,0,1)
                for drop in range(8):
                    var angle:float=PI*(.12+.76*float(drop)/7)
                    var offset:Vector2=Vector2.from_angle(angle)*(24+28*(1-burst))
                    draw_circle(offset+Vector2(0,-22),2+float(drop%3),
                        Color(.78,1.0,.4,burst*.82))
        for i in range(5):
            var a := float(i)*TAU/5.0+clock
            draw_circle(Vector2.from_angle(a)*24+Vector2(0,-23),4,Color("d0f9aa"))
    _draw_fungal_anatomy()
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if kind==1:
        if warning>0.0:
            # Warning line leads toward the position the enemy will fire at.
            var local_target := to_local(aim_position)
            draw_line(Vector2(0,-24),local_target,Color(1,.74,.49,.48),3,true)
            draw_circle(local_target,18.0,Color(1,.58,.34,.30))
            draw_arc(local_target,19.0,clock*3,clock*3+PI*1.6,24,Color("d9f9a0"),3,true)
        if spore_flying:
            draw_circle(spore_position,13.0,Color(.65,1,.45,.22))
            draw_circle(spore_position,8.0,Color("b9f06e"))
            draw_circle(spore_position+Vector2(-2,-2),3.2,Color("f4ffc4"))
            for n in range(3):
                draw_circle(spore_position-spore_velocity.normalized()*float(n+1)*10.0,
                    4.0-float(n)*.7,Color(.68,1,.48,.22))
    draw_rect(Rect2(-21,-59,42,5),Color("1c2724"))
    draw_rect(Rect2(-20,-58,40*health/max_health,3),Color("bef2a0"))


# v13.5 World IV bestiary details, painted in local space.
# All targeting, warning windows, projectile trajectories and hitboxes unchanged.
func _draw_fungal_anatomy() -> void:
    var breath:float=sin(breathing_phase)*3.0
    var bob:float=sin(clock*6.0)*2.0
    if kind==0:
        # Capcrawler: armored segmented mushroom-crab with multiple feelers.
        for side in [-1.0,1.0]:
            var foot:Vector2=Vector2(side*18,19+sin(clock*9.0+side)*4)
            draw_line(Vector2(side*14,5),foot,Color("5b7565"),8,true)
            for claw in range(3):
                draw_line(foot,foot+Vector2(side*(7+claw*4),4+claw*3),
                    Color("cee3a7"),2.4,true)
            draw_line(Vector2(side*12,-12),Vector2(side*36,-23+breath),
                Color("627c6b"),4,true)
            draw_circle(Vector2(side*36,-23+breath),5,Color("d8f3c2"))
            draw_circle(Vector2(side*36,-23+breath),2,Color("2c4034"))
        # Crowded spotted shell with irregular hard rings.
        for scallop in range(7):
            var xx:float=-21+scallop*7
            var yy:float=-27-absf(sin(scallop*1.4))*9+bob
            draw_arc(Vector2(xx,yy),7,PI*1.08,TAU-PI*.18,12,
                Color("d9c4e6"),2.6,true)
            draw_circle(Vector2(xx,yy-5),2.1,Color("f9e6fc"))
        for segment in range(3):
            draw_line(Vector2(-11,-6+segment*5),
                Vector2(12,-4+segment*5),Color("425d4b"),2.3,true)
        draw_line(Vector2(-10,7),Vector2(9,7+breath*.22),
            Color("283b38"),3,true)
    else:
        # Spitter: enormous cystic throat, segmented gill valves and
        # tiny chimney fungus clusters; visible before a warned shot.
        var readiness:float=clampf(warning/.9,0,1)
        var swell:float=2+readiness*4+breath*.3
        draw_circle(Vector2(0,-9+bob),11+swell,Color("5f7c52"))
        draw_circle(Vector2(0,-9+bob),7+swell*.7,Color("e0aa83"))
        draw_circle(Vector2(0,-9+bob),3+swell*.6,Color("613c40"))
        for side in [-1.0,1.0]:
            for pore in range(3):
                var xx:float=side*(17+pore*8)
                var yy:float=-22-pore*7+bob
                draw_line(Vector2(side*10,-14),Vector2(xx,yy),
                    Color("607b51"),3,true)
                draw_circle(Vector2(xx,yy),4+pore*.6,
                    Color("e0e6a7"))
                draw_circle(Vector2(xx,yy),1.5,Color("7bb462"))
        for seam in range(5):
            var xx:float=-20+seam*10
            draw_line(Vector2(xx,-34+bob),
                Vector2(xx+3,-39+bob-breath*.15),
                Color("f1bfad"),2,true)
        for blister in range(6):
            var angle:float=TAU*blister/6.0+clock*.35
            draw_circle(Vector2(0,-20)+Vector2.from_angle(angle)*(25+breath*.2),
                3+readiness*1.3,Color("d8ff9b"))
