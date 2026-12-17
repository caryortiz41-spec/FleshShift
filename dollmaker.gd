extends CharacterBody2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
const ENTRANCE_FX=preload("res://dollmaker_entrance_fx.gd")
## World II boss: a porcelain doll puppeteer with readable attack telegraphs.
signal defeated(xp: int)
signal entrance_finished
const ENTRANCE_DURATION := 3.5
# Final Toybox floor: x=3875..4200; keep the full boss capsule on it.
const ARENA_LEFT:float=3909.0
const ARENA_RIGHT:float=4166.0
var entrance_playing := false
var entrance_complete := false
var entrance_elapsed := 0.0
var _home_position := Vector2.ZERO
var _base_collision_layer := 1
var _base_collision_mask := 1
var max_health: float = 490.0
var health: float = 490.0
var phase: int = 1
var encounter_active: bool = false
var _clock: float = 0.0
var _attack_timer: float = 0.0
var _warning_timer: float = 0.0
var _strike_flash: float = 0.0
var _hurt_flash: float = 0.0
var _attack_kind: int = 0
var _attack_index: int = 0
var _target: CharacterBody2D
var _facing: float = -1.0
# Attack direction is locked when the visible warning begins so
# a player can safely dodge *behind* the warned thread lash.
var _locked_attack_facing:float = -1.0
var _phase_warning: float = 0.0
var _center_x: float = 0.0
var _puppet_twitch:float=0.0
var _thread_clock:float=0.0
var _neck_clock:float=0.0

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("boss")
    add_to_group("toybox_boss")
    _center_x = global_position.x
    var shape := CollisionShape2D.new()
    var body := CapsuleShape2D.new()
    body.radius = 32.0
    body.height = 124.0
    shape.shape = body
    add_child(shape)
    _target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    _home_position=position
    _base_collision_layer=collision_layer
    _base_collision_mask=collision_mask
    visible=false
    collision_layer=0
    collision_mask=0

func begin_entrance() -> void:
    if entrance_playing or entrance_complete:
        return
    entrance_playing=true
    entrance_elapsed=0.0
    if is_instance_valid(get_parent()):
        var curtain:Node2D=ENTRANCE_FX.new()
        get_parent().add_child(curtain)
        curtain.configure(self)
    visible=true
    position=_home_position+Vector2(0,-440)
    rotation=.24
    scale=Vector2(.55,.55)
    queue_redraw()

func _advance_entrance(delta: float) -> void:
    entrance_elapsed=minf(ENTRANCE_DURATION,entrance_elapsed+delta)
    var t: float=entrance_elapsed/ENTRANCE_DURATION
    # Puppet strings lower her in uneven, theatrical pauses.
    var drop: float=clampf((t-.14)/.67,0,1)
    drop=drop*drop*(3-2*drop)
    position=_home_position+Vector2(sin(t*19.0)*(1-drop)*28.0,
        lerpf(-440,0,drop))
    rotation=sin(t*14.0)*.20*(1-drop)
    scale=Vector2.ONE*lerpf(.55,1.0,drop)
    if t>=1.0:
        entrance_playing=false
        entrance_complete=true
        position=_home_position
        rotation=0.0
        scale=Vector2.ONE
        collision_layer=_base_collision_layer
        collision_mask=_base_collision_mask
        entrance_finished.emit()

func _physics_process(delta: float) -> void:
    if entrance_playing:
        _advance_entrance(delta)
        queue_redraw()
        return
    if not encounter_active:
        return
    _clock += delta
    _puppet_twitch += delta*(10.0 if _warning_timer>0 else 4.5)
    _thread_clock += delta*(8.0 if phase==2 else 3.0)
    _neck_clock += delta*2.8
    _strike_flash = maxf(0.0,_strike_flash-delta)
    _hurt_flash = maxf(0.0,_hurt_flash-delta)
    _phase_warning = maxf(0.0,_phase_warning-delta)
    if health <= max_health*0.50 and phase==1:
        phase = 2
        _phase_warning = 2.0
        _attack_timer = 0.0
    if not is_instance_valid(_target):
        _target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    if not is_on_floor():
        velocity.y += delta*1050.0
    else:
        velocity.y = 0.0
    velocity.x = 0.0
    if is_instance_valid(_target):
        var dx := _target.global_position.x-global_position.x
        # Outside attack windups, track the player normally. The pose and
        # damage direction must not flip midway through a shown warning.
        if absf(dx)>0.1 and _warning_timer<=0.0:
            _facing = signf(dx)
        if absf(dx)>110.0 and absf(dx)<410.0 and absf(global_position.x-_center_x)<135.0 and _warning_timer<=0.0:
            velocity.x = _facing*(105.0 if phase==1 else 154.0)
    if _phase_warning>0.0:
        _move_inside_arena()
        queue_redraw()
        return
    if _warning_timer>0.0:
        _warning_timer -= delta
        if _warning_timer<=0.0:
            _strike_flash = 0.34
            _resolve_attack()
    else:
        _attack_timer += delta
        if _attack_timer >= (2.25 if phase==1 else 1.55):
            _attack_timer = 0.0
            _attack_kind = _attack_index%2
            _attack_index += 1
            _locked_attack_facing=_facing
            _warning_timer = 0.95 if phase==1 else 0.72
    _move_inside_arena()
    queue_redraw()

# The preceding pit must never swallow the live boss during pursuit.
func _move_inside_arena()->void:
    if global_position.x<=ARENA_LEFT and velocity.x<0.0:
        velocity.x=0.0
    elif global_position.x>=ARENA_RIGHT and velocity.x>0.0:
        velocity.x=0.0
    move_and_slide()
    var safe_x:float=clampf(global_position.x,ARENA_LEFT,ARENA_RIGHT)
    if not is_equal_approx(global_position.x,safe_x):
        global_position.x=safe_x
        velocity.x=0.0

# Telegraph visuals and damage use exactly the same attack geometry.
func warned_attack_contains(point:Vector2)->bool:
    var offset:Vector2=point-global_position
    if _attack_kind==0:
        return offset.x*_locked_attack_facing>=-22.0 and absf(offset.x)<=245.0 and absf(offset.y)<100.0
    return absf(offset.x)<=155.0 and absf(offset.y)<125.0
func _resolve_attack() -> void:
    if not is_instance_valid(_target) or not warned_attack_contains(_target.global_position):
        return
    _target.take_damage(
        (19.0 if phase==1 else 26.0) if _attack_kind==0
        else (22.0 if phase==1 else 30.0))

func take_damage(amount: float) -> void:
    if health<=0.0 or not encounter_active:
        return
    health = maxf(0.0,health-amount)
    _hurt_flash = 0.16
    IMPACT_FX.spawn(self,amount,3.1,Color("f8bedc"))
    if health<=0.0:
        remove_from_group("toybox_boss")
        remove_from_group("boss")
        remove_from_group("enemy")
        DEATH_FX.spawn(self,Color("f8bedc"),1.35)
        defeated.emit(180)
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    var bob := sin(_clock*3.7)*3.0
    var jerk:float=roundf(sin(_puppet_twitch)*2.0)*3.0
    var pull:float=1.0-_warning_timer/(.95 if phase==1 else .72) if _warning_timer>0 else 0.0
    var head_tilt:float=sin(_neck_clock)*6.0
    var face_color := Color("fff0df") if _hurt_flash>0.0 else Color("d8bdc2")
    var hair := Color("302236") if phase==1 else Color("51213b")
    var dress := Color("6a405f") if phase==1 else Color("9a3159")
    # Silhouette: hanging porcelain head, skirt, and unsettling long arms.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-27,-15+bob),Vector2(25,-15+bob),Vector2(54,64+bob),Vector2(-54,64+bob)
    ]),Color("302037"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-24,-18+bob),Vector2(24,-18+bob),Vector2(44,57+bob),Vector2(-43,57+bob)
    ]),dress)
    for side in [-1.0,1.0]:
        var sway := sin(_thread_clock+side)*12.0
        sway+=jerk
        draw_line(Vector2(side*21,-13+bob),Vector2(side*81,-8+sway+bob),face_color,9,true)
        draw_line(Vector2(side*81,-8+sway+bob),
            Vector2(side*105,54+sway+bob-55*pull),face_color,8,true)
        draw_circle(Vector2(side*105,54+sway+bob),10,Color("e4c6c7"))
        draw_line(Vector2(side*20,54+bob),Vector2(side*29,89+bob),hair,10,true)
        for i in range(3):
            var thread_x: float = float(side)*(33.0+float(i)*27.0)
            draw_line(Vector2(thread_x,-196),Vector2(thread_x,-49+sway),Color(0.86,0.76,0.91,0.45),1.5,true)
    draw_circle(Vector2(head_tilt,-77+bob),43,face_color)
    for thread in range(7):
        var tx:float=-93+thread*31
        draw_line(Vector2(tx,-206),Vector2(tx+sin(_thread_clock+thread)*10,-55),
            Color(.94,.76,.95,.15+.12*pull),1.5,true)
    draw_arc(Vector2(0,-89+bob),43,PI,TAU,28,hair,12,true)
    for side in [-1.0,1.0]:
        draw_circle(Vector2(head_tilt+side*16,-85+bob),9,Color("17111e"))
        draw_circle(Vector2(side*15,-87+bob),5,Color("ff6b8f") if phase==1 else Color("ff245a"))
        draw_line(Vector2(side*5,-111+bob),Vector2(side*29,-97+bob),hair,5,true)
    # Cracked porcelain and jagged stitched smile.
    draw_line(Vector2(8,-64+bob),Vector2(3,-55+bob),Color("866d7b"),2,true)
    draw_line(Vector2(3,-55+bob),Vector2(14,-45+bob),Color("866d7b"),2,true)
    draw_arc(Vector2(0,-68+bob),22,0.15,PI-0.15,24,Color("38192a"),4,true)
    if phase==2:
        for i in range(6):
            var a := TAU*float(i)/6.0+_clock*0.9
            draw_circle(Vector2.from_angle(a)*77.0+Vector2(0,-30),4,Color("ff9fbf"))
        draw_string(ThemeDB.fallback_font,Vector2(-90,-150),"PHASE II: BROKEN STRINGS",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffd4ea"))
    _draw_dollmaker_details()
    if _phase_warning>0.0:
        draw_arc(Vector2(0,-44),100.0+sin(_clock*12.0)*12.0,0,TAU,44,Color(1,0.35,0.59,0.7),5,true)
    if _warning_timer>0.0:
        var total:float=.95 if phase==1 else .72
        var charge:float=clampf(1.0-_warning_timer/total,0,1)
        var glow:Color=Color(1,.58,.84,.52+.4*charge)
        if _attack_kind==0:
            var start_x:float=-22.0 if _locked_attack_facing>0 else -245.0
            var rect:Rect2=Rect2(start_x,-100.0,267.0,200.0)
            draw_rect(rect,Color(.96,.4,.7,.11+.13*charge))
            draw_rect(rect,glow,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(start_x,-126),
                "THREAD LASH / DODGE BEHIND",HORIZONTAL_ALIGNMENT_LEFT,-1,16,
                Color("ffe3ef"))
        else:
            draw_rect(Rect2(-155,-125,310,250),Color(.95,.4,.85,.10+.12*charge))
            draw_rect(Rect2(-155,-125,310,250),glow,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-140,-154),
                "FALLING STRINGS / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,16,
                Color("ffe3ef"))
            for j in range(7):
                var xx:float=float(j-3)*40.0
                draw_line(Vector2(xx,-125),Vector2(xx,125),Color(.92,.5,.94,.35+.3*charge),2,true)
        draw_arc(Vector2.ZERO,21+24*(1.0-charge),0,TAU,32,
            Color(1,.88,.96,.55+.4*charge),3,true)
    if _strike_flash>0.0:
        draw_arc(Vector2.ZERO,245.0 if _attack_kind==0 else 155.0,0,TAU,50,
            Color(1,0.85,0.96,_strike_flash/0.34),10,true)
    draw_rect(Rect2(-65,-154,130,10),Color("231b28"))
    draw_rect(Rect2(-63,-152,126.0*health/max_health,6),Color("ff6c9e"))

# v13.7 porcelain-and-thread visual refinement. Existing aim-lock, warning
# lanes, entrance and the second-phase logic are intentionally unchanged.
func _draw_dollmaker_details()->void:
    var sway:float=sin(_thread_clock)*6
    var nod:float=sin(_neck_clock)*4
    var broken:bool=phase==2
    var porcelain:Color=Color("f2dfd5")
    var thread:Color=Color("ffe3ee")
    # Tall, torn hair loops and a jagged crown of needle fragments.
    for side in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*26,-99+nod),Vector2(side*39,-149+sway),
            Vector2(side*37,-93+nod)]),
            Color("43273f"))
        for needle in range(3):
            var xx:float=side*(11+needle*13)
            draw_line(Vector2(xx,-108+nod),Vector2(xx+side*4,-126-needle*9+sway),
                porcelain,2.5,true)
    # Frayed doll-dress panels, suspended under visible stitched straps.
    for panel in range(7):
        var x:float=-39+panel*13
        var hem:float=sin(_puppet_twitch*.5+panel)*4
        draw_colored_polygon(PackedVector2Array([
            Vector2(x,-3),Vector2(x+14,-3),
            Vector2(x+19,48+hem),Vector2(x+3,64+hem)]),
            Color("b87791") if panel%2==0 else Color("6c425e"))
        draw_line(Vector2(x+5,10),Vector2(x+8,43+hem),
            Color(.93,.75,.84,.48),1.7,true)
    # Elbow buttons and rattling porcelain finger joints.
    for side in [-1.0,1.0]:
        var curl:float=sin(_thread_clock+side)*12
        var elbow:Vector2=Vector2(side*81,-8+curl+roundf(sin(_puppet_twitch)*2)*3)
        var wrist:Vector2=Vector2(side*105,54+curl-55*(1-_warning_timer/.95) if _warning_timer>0 and phase==1 else 54+curl)
        draw_circle(elbow,7,Color("5f3c58"))
        draw_circle(elbow,3,porcelain)
        for finger in range(4):
            draw_line(wrist,wrist+Vector2(side*(8+finger*4),12+finger*5),
                porcelain,3,true)
            draw_circle(wrist+Vector2(side*(8+finger*4),12+finger*5),
                2.5,Color("d99fae"))
    # A cracked faceplate splits wider and exposes a stitched nightmare grin.
    var gape:float=5+absf(sin(_neck_clock*1.7))*4
    var off:float=sin(_neck_clock)*6
    draw_line(Vector2(-12+off,-114),Vector2(-6+off,-97),
        Color("75536d"),2,true)
    draw_line(Vector2(-6+off,-97),Vector2(-14+off,-73),
        Color("75536d"),2,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-23+off,-62),Vector2(23+off,-62),
        Vector2(19+off,-57+gape),Vector2(-19+off,-57+gape)]),
        Color("2d1629"))
    for tooth in range(8):
        var xx:float=-19+tooth*5.2+off
        draw_line(Vector2(xx,-61),Vector2(xx+2,-54+gape*.4),
            porcelain,2,true)
    if broken:
        # A crown of free-floating porcelain splinters announces phase II.
        for splinter in range(10):
            var angle:float=TAU*splinter/10+_clock*.39
            var point:Vector2=Vector2(0,-70)+Vector2.from_angle(angle)*65
            draw_colored_polygon(PackedVector2Array([
                point+Vector2(-5,-9),point+Vector2(6,-3),
                point+Vector2(0,10)]),
                Color(.97,.79,.91,.53))
