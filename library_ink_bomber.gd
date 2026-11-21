extends Node2D
## Common World VI close-range ink bomber. A visible swelling tell, then a pop.
signal exploded(screen_power:float)
signal defeated(xp:int)
const TRIGGER_RADIUS := 122.0
const SPLASH_RADIUS := 186.0
const WARNING_SECONDS := .85
var health:=50.0
var warning:=0.0
var triggered:=false
var clock:=0.0
var target:CharacterBody2D
func _ready()->void:
    add_to_group("enemy")
    add_to_group("library_ink_bomber")
    target=get_tree().get_first_node_in_group("player") as CharacterBody2D
func _process(delta:float)->void:
    clock+=delta
    if not is_instance_valid(target):
        target=get_tree().get_first_node_in_group("player") as CharacterBody2D
    if triggered:
        warning=maxf(0,warning-delta)
        if warning<=0:
            _explode()
    elif is_instance_valid(target) and target.global_position.distance_to(global_position)<TRIGGER_RADIUS:
        triggered=true
        warning=WARNING_SECONDS
    queue_redraw()
func _explode()->void:
    if is_instance_valid(target):
        var dist:float=target.global_position.distance_to(global_position)
        if dist<SPLASH_RADIUS:
            # Blind independently of health invulnerability; dodge/morphing can
            # mitigate damage but not prevent ink reaching the camera nearby.
            exploded.emit(1.0 if dist<115 else .78)
            target.take_damage(8.0)
    remove_from_group("enemy")
    remove_from_group("library_ink_bomber")
    queue_free()
func take_damage(amount:float)->void:
    health-=amount
    if health<=0:
        defeated.emit(36)
        remove_from_group("enemy")
        remove_from_group("library_ink_bomber")
        queue_free()
func _draw()->void:
    var alert:float=1.0+(.24*sin(clock*23) if triggered else .08*sin(clock*4))
    var idle_bob:float=sin(clock*3.6)*3
    var color:=Color("6a3f87") if triggered else Color("29223f")
    # Unstable ink bladders pulse, drip, and inflate before they pop.
    for drip in range(4):
        var progress:float=fposmod(clock*(.62 if triggered else .31)+drip*.27,1.0)
        var dx:float=-24+drip*15
        draw_line(Vector2(dx,-2),Vector2(dx+sin(clock*2+drip)*3,6+progress*22),
            Color(.31,.18,.46,.58),3,true)
        draw_circle(Vector2(dx+sin(clock*2+drip)*3,6+progress*22),
            2.8,Color(.62,.34,.75,.4*(1-progress)))
    draw_circle(Vector2(0,-18+idle_bob),30*alert,Color(.52,.31,.72,.18))
    for i in range(10):
        var a:float=TAU*float(i)/10.0+clock*.36
        draw_circle(Vector2(0,-18+idle_bob)+Vector2.from_angle(a)*(23*alert),
            7.0+sin(clock*4+i)*1.2,color)
    draw_circle(Vector2(0,-18+idle_bob),23*alert,color)
    draw_circle(Vector2(-9,-23),7,Color("e6c8fa"))
    draw_circle(Vector2(9,-23),7,Color("e6c8fa"))
    draw_circle(Vector2(-7,-23),3,Color("181029"))
    draw_circle(Vector2(11,-23),3,Color("181029"))
    draw_arc(Vector2(0,-11),9,0,PI,20,Color("141023"),3,true)
    if triggered:
        var intensity:float=.52+.33*sin(clock*21)
        draw_arc(Vector2(0,-18),46*alert,0,TAU,45,
            Color(.97,.49,1,intensity),4.4,true)
        draw_string(ThemeDB.fallback_font,Vector2(-28,-79),"POP!",
            HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("ffe3fb"))
