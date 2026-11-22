extends Node2D
## Readable region-specific combat traps for the long-world corridors.
## Each hazard sleeps until the hero approaches, shows a warning, then
## releases one short dodgeable pulse followed by a recovery window.
enum Style {SPORE, GEAR, SINGULARITY, BONES, MOLTEN, CANDY}
const WARN_TIME:=1.10
const ACTIVE_TIME:=.52
const REST_TIME:=2.45
const TRIGGER_REACH:=300.0
const HIT_RADIUS:=66.0
const HIT_HEIGHT:=105.0
# The same rectangle is rendered during the warning and used for damage.
func danger_contains(world_point:Vector2)->bool:
    var local_point:Vector2=world_point-global_position
    return absf(local_point.x)<HIT_RADIUS and absf(local_point.y)<HIT_HEIGHT
var style:int=Style.SPORE
var state:int=0 # 0 dormant, 1 warning, 2 active, 3 recovery
var timer:float=0.0
var clock:float=0.0
var has_hit:bool=false
var player:CharacterBody2D
func _ready()->void:
    add_to_group("extended_hazard")
    z_index=2
    player=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta:float)->void:
    clock+=delta
    if not is_instance_valid(player):
        player=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if state==0:
        if is_instance_valid(player) and absf(player.global_position.x-global_position.x)<TRIGGER_REACH and absf(player.global_position.y-global_position.y)<150:
            state=1
            timer=WARN_TIME
    else:
        timer=maxf(0,timer-delta)
        if state==1 and timer<=0:
            state=2
            timer=ACTIVE_TIME
            has_hit=false
        elif state==2 and timer<=0:
            state=3
            timer=REST_TIME
        elif state==3 and timer<=0:
            state=0
    if state==2 and not has_hit and is_instance_valid(player) and not player.transport_locked:
        if danger_contains(player.global_position):
            player.take_damage(_damage())
            has_hit=true
    queue_redraw()
func _damage()->float:
    match style:
        Style.MOLTEN:return 17.0
        Style.BONES:return 15.0
        Style.SINGULARITY:return 12.0
        Style.GEAR:return 13.0
        Style.CANDY:return 11.0
        _:return 12.0
func _draw()->void:
    var tint:Color=_tint()
    var charge:float=1.0-clampf(timer/WARN_TIME,0,1) if state==1 else 0.0
    # Strong yellow warning is shared between biomes for predictable reads.
    draw_rect(Rect2(-71,-3,142,9),Color(tint,.3))
    draw_line(Vector2(-67,-3),Vector2(67,-3),tint,4,true)
    if state==1:
        var bounds:Rect2=Rect2(-HIT_RADIUS,-HIT_HEIGHT,HIT_RADIUS*2,HIT_HEIGHT*2)
        draw_rect(bounds,Color(1,.59,.23,.07+.11*charge))
        draw_rect(bounds,Color(1,.9,.55,.46+.46*charge),false,3,true)
        draw_rect(Rect2(-HIT_RADIUS,-HIT_HEIGHT-13,HIT_RADIUS*2*charge,7),Color("f6e99c"))
        draw_arc(Vector2(0,-14),20+27*(1.0-charge),0,TAU,32,
            Color("ffef9b",.56+.42*charge),3,true)
        draw_string(ThemeDB.fallback_font,Vector2(-45,-HIT_HEIGHT-22),
            "DODGE!",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("fff2b4"))
    elif state==2:
        draw_rect(Rect2(-HIT_RADIUS,-HIT_HEIGHT,HIT_RADIUS*2,HIT_HEIGHT*2),
            Color(1,.53,.28,.32),false,3,true)
        var rise:float=86+8*sin(clock*25)
        match style:
            Style.GEAR:
                draw_circle(Vector2(0,-54),40,Color(tint,.9))
                for j in range(8):
                    var direction:Vector2=Vector2.from_angle(clock*11+TAU*float(j)/8)
                    draw_line(direction*23+Vector2(0,-54),direction*52+Vector2(0,-54),Color("e9ddb7"),9,true)
                draw_circle(Vector2(0,-54),15,Color("29303d"))
            Style.SINGULARITY:
                for j in range(4):
                    draw_arc(Vector2(0,-65),25+j*13,clock*5+j,clock*5+j+PI*1.55,36,Color(tint,.84),5,true)
                draw_circle(Vector2(0,-65),18,Color("120e27"))
            Style.BONES:
                for j in range(5):
                    var x:float=-48+j*23
                    draw_colored_polygon(PackedVector2Array([Vector2(x-10,0),Vector2(x,-rise-(j%2)*19),Vector2(x+10,0)]),tint)
            Style.CANDY:
                for j in range(5):
                    var x:float=-48+j*24
                    draw_circle(Vector2(x,-40-18*sin(clock*13+j)),15,Color(tint,.88))
                    draw_arc(Vector2(x,-43),12,clock+j,clock+j+PI*1.4,12,Color("fff5eb"),3)
            _:
                for j in range(7):
                    var x:float=-57+j*19
                    var top:float=-rise-(j%3)*16
                    draw_colored_polygon(PackedVector2Array([Vector2(x-12,0),Vector2(x+3,top),Vector2(x+15,0)]),Color(tint,.86))
                if style==Style.SPORE:
                    for j in range(5):
                        draw_circle(Vector2(-44+j*22,-112+sin(clock*8+j)*12),7,Color("d4f2a1",.72))
    elif state==3:
        draw_circle(Vector2(0,-15),8,Color(tint,.35))
func _tint()->Color:
    match style:
        Style.GEAR:return Color("e3ad6b")
        Style.SINGULARITY:return Color("b5a4f6")
        Style.BONES:return Color("d9e5cf")
        Style.MOLTEN:return Color("ff8741")
        Style.CANDY:return Color("f5b5d9")
        _:return Color("9cde91")
