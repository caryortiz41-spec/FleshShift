extends Node2D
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

func _attack() -> void:
    if not is_instance_valid(target):
        return
    var distance := target.global_position-global_position
    if pattern==0 and absf(distance.x)<335.0 and absf(distance.y)<110.0:
        target.take_damage(24.0 if phase==1 else 31.0)
    elif pattern==1 and distance.length()<280.0:
        target.take_damage(20.0 if phase==1 else 28.0)

func can_receive_attack_at(attacker: Vector2, reach: float, facing: float, omnidirectional: bool) -> bool:
    if not active:
        return false
    var relative := attacker-global_position
    var box := Rect2(-150,-250,300,280)
    var closest := Vector2(clampf(relative.x,box.position.x,box.end.x),
        clampf(relative.y,box.position.y,box.end.y))
    var to_hit := closest-relative
    return to_hit.length()<=reach and (omnidirectional or to_hit.x*facing>=-12)

func take_damage(amount: float) -> void:
    if not active or health<=0:
        return
    health=maxf(0.0,health-amount)
    flash=.18
    if health<=0:
        active=false
        remove_from_group("enemy")
        remove_from_group("spore_boss")
        defeated.emit(210)
        queue_free()

func _draw() -> void:
    var glow := Color("fdffc4") if flash>0 else Color("abf570")
    var rise := sin(clock*2.2)*7.0
    # Huge central stalk and mushroom crown.
    for i in range(11):
        var x := -138.0+float(i)*27.0
        draw_line(Vector2(x*.6,0),Vector2(x,-190+rise),Color("5c7560"),11,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-159,-155+rise),Vector2(-124,-231+rise),
        Vector2(-42,-282+rise),Vector2(49,-282+rise),
        Vector2(128,-234+rise),Vector2(164,-155+rise)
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
        draw_line(Vector2(x,0),Vector2(x+sin(clock+i)*23,45),Color("7bab73"),6,true)
    if warning>0:
        var intensity := .35+.3*sin(clock*17)
        if pattern==0:
            draw_rect(Rect2(-335,-110,670,220),Color(1,.47,.52,intensity*.24))
            draw_line(Vector2(-335,-110),Vector2(335,-110),Color(1,.49,.55,intensity),4,true)
        else:
            draw_arc(Vector2.ZERO,280,0,TAU,70,Color(.82,1,.44,intensity),6,true)
    draw_rect(Rect2(-145,-323,290,11),Color("14241a"))
    draw_rect(Rect2(-142,-320,284*health/MAX_HEALTH,5),glow)
