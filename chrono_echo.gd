extends Node2D
## Chrono Phantom basic: a short delayed time echo.
## Strike one occurs immediately; the echo repeats at the same locked location.
## Clockwork sentries are briefly slowed, without altering boss choreography.
const RANGE:=185.0
const RADIUS:=65.0
const ECHO_DELAY:=.62
const FIRST_DAMAGE:=24.0
const ECHO_DAMAGE:=34.0
const CLOCKWORK_SLOW:=.40
const SLOW_DURATION:=1.45
var facing:float=1.0
var shooter:Node2D
var elapsed:float=0.0
var echoed:bool=false
var first_hits:int=0
var echo_hits:int=0
var clock:float=0.0
func _ready()->void:
    z_index=6
    add_to_group("chrono_echo")
    call_deferred("_strike",false)
func _physics_process(delta:float)->void:
    elapsed+=delta
    clock+=delta
    if not echoed and elapsed>=ECHO_DELAY:
        echoed=true
        _strike(true)
    if elapsed>=ECHO_DELAY+.34:
        queue_free()
    else:
        queue_redraw()
func _strike(is_echo:bool)->void:
    var hits:int=0
    for foe in get_tree().get_nodes_in_group("enemy"):
        if not foe is Node2D or not foe.has_method("take_damage"):
            continue
        var diff:Vector2=foe.global_position-global_position
        if diff.x*facing<0 or diff.x*facing>RANGE or absf(diff.y)>RADIUS:
            continue
        if foe.has_method("can_receive_attack_at") and not bool(foe.can_receive_attack_at(global_position,RANGE,facing,false)):
            continue
        foe.take_damage(ECHO_DAMAGE if is_echo else FIRST_DAMAGE)
        hits+=1
        if is_instance_valid(foe) and foe.has_method("apply_chrono_stasis"):
            foe.apply_chrono_stasis(SLOW_DURATION,CLOCKWORK_SLOW)
    if is_echo:
        echo_hits=hits
    else:
        first_hits=hits
    if hits>0 and is_instance_valid(shooter):
        shooter.set("_hit_confirm_remaining",.24)
        shooter.set("_hit_confirm_count",mini(hits,6))
func _draw()->void:
    var glyph:Color=Color("f6d99b")
    if echoed:
        var alpha:float=clampf((ECHO_DELAY+.34-elapsed)/.34,0,1)
        draw_arc(Vector2(facing*RANGE*.5,0),RADIUS,0,TAU,48,Color(glyph,alpha*.73),6,true)
        for i in range(8):
            var r:float=TAU*float(i)/8
            var vec:Vector2=Vector2.from_angle(r)
            draw_line(Vector2(facing*RANGE*.5,0)+vec*45,Vector2(facing*RANGE*.5,0)+vec*71,Color(glyph,alpha),3,true)
        return
    var charge:float=clampf(elapsed/ECHO_DELAY,0,1)
    var center:Vector2=Vector2(facing*RANGE*.5,0)
    draw_arc(center,RADIUS,PI,PI+TAU*charge,48,Color(glyph,.45+charge*.4),5,true)
    draw_line(center,center+Vector2.from_angle(-PI*.5+TAU*charge)*42,Color("fff4c7"),4,true)
    draw_circle(center,7,Color("705685"))
    draw_string(ThemeDB.fallback_font,center+Vector2(-30,-81),"ECHO",HORIZONTAL_ALIGNMENT_LEFT,-1,15,glyph)
