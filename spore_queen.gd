extends Node2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
const DEATH_FX=preload("res://combat_death_fx.gd")
## Oversized rooted fungal boss with two telegraphed shock patterns.
signal defeated(xp: int)
signal entrance_finished
const ENTRANCE_DURATION := 3.5
var entrance_playing := false
var entrance_complete := false
var entrance_elapsed := 0.0
var _root_position := Vector2.ZERO
const MAX_HEALTH := 560.0
var health: float = MAX_HEALTH
var phase: int = 1
var active := false
var clock := 0.0
var cooldown := 0.0
var warning := 0.0
var pattern := 0
var flash := 0.0
var target: CharacterBody2D
# In phase two, the Queen climbs the cavern ceiling and hunts from above.
const CEILING_Y:=100.0
const FLOOR_Y:=481.0
const CRAWL_MIN_X:=2750.0
const CRAWL_MAX_X:=3200.0
const DROP_WARNING_TIME:=1.05
const DROP_DURATION:=.42
const FLOOR_RECOVERY:=1.1
var ceiling_mode:=false
var ceiling_crawl_clock:=0.0
var drop_warning:=0.0
var drop_time:=0.0
var floor_recovery:=0.0
var drop_mark_x:=0.0
var dive_count:=0

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("spore_boss")
    target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    _root_position = position
    visible = false

func begin_entrance() -> void:
    if entrance_playing or entrance_complete:
        return
    entrance_playing = true
    entrance_elapsed = 0.0
    visible = true
    position = _root_position + Vector2(0,235)
    scale = Vector2(.18,.12)
    rotation = -.15
    queue_redraw()

func _advance_entrance(delta: float) -> void:
    entrance_elapsed = minf(ENTRANCE_DURATION, entrance_elapsed + delta)
    var t: float = entrance_elapsed / ENTRANCE_DURATION
    # First the buried stalk grows, then the giant cap unfolds into a crown.
    var grow: float = clampf((t-.13)/.72,0,1)
    grow = grow*grow*(3.0-2.0*grow)
    var ease: float=1.0-pow(1.0-grow,3.0)
    position = _root_position + Vector2(0,235*(1.0-ease))
    scale = Vector2(lerpf(.18,1.0,grow),lerpf(.12,1.0,grow))
    rotation = -.15*(1.0-grow)+sin(t*16.0)*(1.0-grow)*.07
    if t>=1.0:
        entrance_playing=false
        entrance_complete=true
        scale=Vector2.ONE
        rotation=0.0
        position=_root_position
        entrance_finished.emit()

func _process(delta: float) -> void:
    clock += delta
    flash=maxf(0.0,flash-delta)
    if entrance_playing:
        _advance_entrance(delta)
        queue_redraw()
        return
    if not active:
        queue_redraw()
        return
    if health<MAX_HEALTH*.5:
        phase=2
    if phase==2:
        if not ceiling_mode:
            ceiling_mode=true
            warning=0.0
            cooldown=0.0
            position.y=CEILING_Y
            rotation=PI
            ceiling_crawl_clock=0.0
        _ceiling_behavior(delta)
        queue_redraw()
        return
    if warning>0:
        warning-=delta
        if warning<=0:
            _attack()
    else:
        cooldown+=delta
        if cooldown>(2.75 if phase==1 else 1.75):
            cooldown=0
            warning=.95 if phase==1 else .65
            pattern=(pattern+1)%2
    queue_redraw()

func _ceiling_behavior(delta:float)->void:
    if not is_instance_valid(target):
        return
    if drop_warning>0:
        drop_warning=maxf(0,drop_warning-delta)
        if drop_warning<=0:
            drop_time=DROP_DURATION
        return
    if drop_time>0:
        drop_time=maxf(0,drop_time-delta)
        var progress:float=1.0-drop_time/DROP_DURATION
        position.y=lerpf(CEILING_Y,FLOOR_Y,progress*progress)
        rotation=lerpf(PI,0.0,progress)
        if drop_time<=0:
            position.y=FLOOR_Y
            rotation=0.0
            floor_recovery=FLOOR_RECOVERY
            if dive_attack_contains(target.global_position):
                target.take_damage(35.0)
        return
    if floor_recovery>0:
        floor_recovery=maxf(0,floor_recovery-delta)
        if floor_recovery<=0:
            position.y=CEILING_Y
            rotation=PI
            ceiling_crawl_clock=0.0
        return
    var distance:float=target.global_position.x-position.x
    position.x=clampf(position.x+clampf(distance,-1,1)*(110 if phase==2 else 75)*delta,
        CRAWL_MIN_X,CRAWL_MAX_X)
    ceiling_crawl_clock+=delta
    if ceiling_crawl_clock>(2.15 if dive_count==0 else 2.0):
        dive_count+=1
        ceiling_crawl_clock=0.0
        drop_mark_x=clampf(target.global_position.x,CRAWL_MIN_X,CRAWL_MAX_X)
        # The Queen aligns above the target; the bright warning marks the
        # exact landing point, with time for the player to move sideways.
        position.x=drop_mark_x
        drop_warning=DROP_WARNING_TIME

# The boss's dive warning is a floor collision lane, not a circular area.
# Using one definition keeps the warning honest at the landing edge.
func dive_attack_contains(point:Vector2)->bool:
    return absf(point.x-drop_mark_x)<82.0 and absf(point.y-FLOOR_Y)<125.0
func warned_attack_contains(point:Vector2)->bool:
    var distance:Vector2=point-global_position
    if pattern==0:
        return absf(distance.x)<335.0 and absf(distance.y)<110.0
    return distance.length()<280.0
func _attack() -> void:
    if not is_instance_valid(target) or not warned_attack_contains(target.global_position):
        return
    if pattern==0:
        target.take_damage(24.0 if phase==1 else 31.0)
    else:
        target.take_damage(20.0 if phase==1 else 28.0)

func can_receive_attack_at(attacker: Vector2, reach: float, facing: float, omnidirectional: bool) -> bool:
    if not active or (ceiling_mode and floor_recovery<=0):
        return false
    var relative := attacker-global_position
    var box := Rect2(-150,-250,300,280)
    var closest := Vector2(clampf(relative.x,box.position.x,box.end.x),
        clampf(relative.y,box.position.y,box.end.y))
    var to_hit := closest-relative
    return to_hit.length()<=reach and (omnidirectional or to_hit.x*facing>=-12)

func take_damage(amount: float) -> void:
    if not active or health<=0 or (ceiling_mode and floor_recovery<=0):
        return
    health=maxf(0.0,health-amount)
    flash=.18
    IMPACT_FX.spawn(self,amount,3.30,Color(0.75,1,0.55))
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("spore_boss")
        DEATH_FX.spawn(self,Color("beff87"),1.85)
        defeated.emit(210)
        queue_free()

func _draw() -> void:
    var glow := Color("fdffc4") if flash>0 else Color("abf570")
    if drop_warning>0:
        var center:Vector2=to_local(Vector2(drop_mark_x,FLOOR_Y))
        var charge:float=clampf(1.0-drop_warning/DROP_WARNING_TIME,0,1)
        draw_rect(Rect2(center.x-82,center.y-125,164,250),
            Color(1,.46,.78,.10+.13*charge))
        draw_rect(Rect2(center.x-82,center.y-125,164,250),
            Color(1,.6,.83,.57+.40*charge),false,4,true)
        draw_arc(center,22+29*(1.0-charge),0,TAU,40,
            Color(1,.93,.8,.6+.36*charge),4,true)
        draw_line(Vector2.ZERO,center,Color(1,.7,.8,.55),3,true)
        draw_string(ThemeDB.fallback_font,center+Vector2(-91,-153),
            "QUEEN DROP! / MOVE SIDEWAYS",
            HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("ffdded"))
    elif drop_time>0:
        draw_arc(Vector2.ZERO,110,0,TAU,52,Color(1,.75,.55,.65),6,true)
    elif floor_recovery>0:
        draw_arc(Vector2(0,-90),105,0,TAU,54,Color(.7,1,.57,.56),4,true)
    var inhale:float=sin(clock*2.5)*6.5
    var cough:bool=not ceiling_mode and fposmod(clock,6.4)>5.65 and warning<=0
    var rise := sin(clock*2.2)*7.0
    # Heavy fungal breathing, twitching roots and phase-two crawler legs.
    for leg in range(4):
        var x:float=-106+leg*71
        var drag:float=sin(clock*5+leg)*19
        draw_line(Vector2(x,-45),Vector2(x+drag,29+drag*.4),
            Color("92af79"),10,true)
        draw_circle(Vector2(x+drag,29+drag*.4),9,Color("b5d28b"))
    if cough:
        var cough_t:float=(fposmod(clock,6.4)-5.65)/.75
        for puff in range(8):
            var angle:float=TAU*float(puff)/8+clock
            var radius:float=25+cough_t*float(20+puff*7)
            draw_circle(Vector2.from_angle(angle)*radius+Vector2(0,-83),
                5-cough_t*2,Color(.75,1,.59,.54*(1-cough_t)))
    # Huge central stalk and mushroom crown.
    for i in range(11):
        var x := -138.0+float(i)*27.0
        draw_line(Vector2(x*.6,0),Vector2(x,-190+rise),Color("5c7560"),11,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-159-inhale*.5,-155+rise),Vector2(-124-inhale,-231+rise),
        Vector2(-42,-282+rise-inhale*.4),Vector2(49,-282+rise-inhale*.4),
        Vector2(128+inhale,-234+rise),Vector2(164+inhale*.5,-155+rise)
    ]),Color("673e67") if flash<=0 else Color("e4ffdb"))
    draw_arc(Vector2(0,-151+rise),153.0,PI*.08,PI*.93,45,Color("dca5d7"),9,true)
    for i in range(8):
        var x := -112.0+float(i)*33.0
        draw_circle(Vector2(x,-208+sin(i*1.7)*21+rise),10,Color("c9ef97"))
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*48,-76+rise),19,Color("18232b"))
        draw_circle(Vector2(side*48,-77+rise),9,glow)
        draw_line(Vector2(side*24,-22),Vector2(side*72,-18),Color("334734"),7,true)
    for i in range(9):
        var x := -140.0+float(i)*35.0
        draw_line(Vector2(x,0),Vector2(x+sin(clock*(7 if ceiling_mode else 2)+i)*23,45),
            Color("7bab73"),6,true)
    _draw_queen_anatomy()
    if warning>0:
        var charge:float=clampf(1.0-warning/.95,0,1)
        var ring:Color=Color(.86,1,.60,.52+.45*charge)
        if pattern==0:
            draw_rect(Rect2(-335,-110,670,220),Color(1,.47,.52,.10+.10*charge))
            draw_rect(Rect2(-335,-110,670,220),ring,false,4,true)
            draw_string(ThemeDB.fallback_font,Vector2(-170,-138),
                "FUNGAL SWEEP / MOVE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,ring)
        else:
            draw_circle(Vector2.ZERO,280,Color(.78,1,.44,.09+.11*charge))
            draw_arc(Vector2.ZERO,280,0,TAU,70,ring,6,true)
            draw_string(ThemeDB.fallback_font,Vector2(-165,-305),
                "SPORE SHOCK / RETREAT",HORIZONTAL_ALIGNMENT_LEFT,-1,18,ring)
        draw_arc(Vector2.ZERO,20+27*(1.0-charge),0,TAU,36,
            Color(1,.96,.8,.56+.4*charge),3,true)
    draw_rect(Rect2(-145,-323,290,11),Color("14241a"))
    draw_rect(Rect2(-142,-320,284*health/MAX_HEALTH,5),glow)

# v13.8 — purely decorative, articulated fungal queen structures.
func _draw_queen_anatomy()->void:
    var beat:float=sin(clock*3.7)*7
    var scuttle:float=sin(ceiling_crawl_clock*7)*8
    var rage:float=1.0 if phase==2 else 0.0
    # Segmented long climbing extremities support her existing ceiling move.
    for side in [-1.0,1.0]:
        for limb in range(3):
            var y:float=-93+limb*32
            var elbow:=Vector2(side*(136+limb*16),y-18+scuttle)
            var claw:=Vector2(side*(164+limb*18),y-72+beat*.6)
            draw_line(Vector2(side*94,y),elbow,Color("506a59"),10,true)
            draw_circle(elbow,6,Color("bfd4a0"))
            draw_line(elbow,claw,Color("94b080"),7,true)
            for talon in range(3):
                draw_line(claw,claw+Vector2(side*(9+talon*6),
                    -11-talon*6),Color("e0e8c2"),2.7,true)
    # A scalloped canopy made of irregular fungal plates and soft pores.
    for plate in range(9):
        var x:float=-127+plate*32
        var y:float=-236+sin(float(plate)*1.7)*11+beat*.23
        draw_arc(Vector2(x,y),20,PI*1.04,PI*1.96,16,
            Color("e3a0db"),4,true)
        for pore in range(3):
            draw_circle(Vector2(x-9+pore*8,y+8+sin(clock*2+pore)*2),
                2.6+rage,Color("dcf5aa"))
    # The grotesque underside is a breathing set of gill frills and blisters.
    for gill in range(8):
        var x:float=-105+gill*30
        var swell:float=sin(clock*2.9+gill*.7)*5
        draw_line(Vector2(x,-138),Vector2(x+swell,-98+beat*.2),
            Color("b9d69c"),4,true)
        draw_circle(Vector2(x+swell,-98+beat*.2),5+rage*2,
            Color("e0f6a9"))
    # Three asymmetric eyes open under the cap; the middle one swells.
    for eye in range(3):
        var x:float=-63+eye*63
        var radius:float=10+absf(sin(clock*2.4+eye))*3
        draw_circle(Vector2(x,-86),radius,Color("162a26"))
        draw_circle(Vector2(x+sin(clock+eye)*2,-86),5.3,
            Color("e7ffa6"))
    var gape:float=6+absf(sin(clock*3.2))*8
    draw_colored_polygon(PackedVector2Array([
        Vector2(-39,-46),Vector2(39,-46),
        Vector2(25,-45+gape),Vector2(-25,-45+gape)]),Color("273a2c"))
    for tooth in range(9):
        var xx:float=-32+tooth*8
        draw_line(Vector2(xx,-46),Vector2(xx+3,-40+gape*.4),
            Color("d6edb4"),2.5,true)
    if ceiling_mode:
        # Climbing limbs angle outward and luminescent spore dust falls.
        for particle in range(12):
            var phase_angle:float=fposmod(clock*.35+particle*.13,1)
            var x:float=-135+particle*25
            draw_circle(Vector2(x,-34+phase_angle*65),3*(1-phase_angle)+1,
                Color(.68,1,.55,.52*(1-phase_angle)))
