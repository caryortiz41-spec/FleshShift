extends Node2D
## Giant friendly-gross entrance creature that spits the player into the library.
signal player_spat
signal escaped
const APPROACH := 1.45
const GAG := 1.0
const SPIT := 0.85
const FLEE := 1.35
var state := 0
var elapsed := 0.0
var clock := 0.0
var emitted := false
func _ready() -> void:
    position=Vector2(-190,486)
    z_index=4
func _process(delta:float)->void:
    clock+=delta
    elapsed+=delta
    match state:
        0:
            var t:float=clampf(elapsed/APPROACH,0,1)
            position.x=lerpf(-190,205,t*t*(3-2*t))
            if t>=1:
                state=1
                elapsed=0
        1:
            if elapsed>=GAG:
                state=2
                elapsed=0
                emitted=true
                player_spat.emit()
        2:
            if elapsed>=SPIT:
                state=3
                elapsed=0
        3:
            var t:float=clampf(elapsed/FLEE,0,1)
            position.x=lerpf(205,-290,t*t)
            if t>=1:
                escaped.emit()
                queue_free()
    queue_redraw()
func _draw()->void:
    var wobble:=sin(clock*7)*8
    var breath:float=sin(clock*2.8)*7
    var retch:=state==1
    var mouth_open:=state==2 or (retch and sin(clock*16)>.0)
    var stretch:=1.14 if retch else 1.0
    _blob_ellipse(Vector2(-78,21),Vector2(115,60),Color(.12,.13,.24,.3))
    # Every phase has a personality: sloppy breathing when approaching,
    # visible full-body retching, a forceful spit, then panicked skittering.
    for blob_foot in range(5):
        var x:float=-98+blob_foot*48
        var step:float=sin(clock*(12 if state==3 else 5)+blob_foot*1.2)*9
        draw_line(Vector2(x,35),Vector2(x+step,59+absf(step)),
            Color("474064"),11,true)
        draw_circle(Vector2(x+step,59+absf(step)),7,Color("625579"))
    # Fat, lumpy, animated puddle/blob body with ink rivulets.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-116-breath*.35,26),Vector2(-123-breath*.55,-32+wobble*.3),
        Vector2(-103-breath,-81+wobble),Vector2(-67,-112+wobble-breath*.4),
        Vector2(-20,-132+wobble-breath),Vector2(30,-126+wobble-breath),
        Vector2(81+breath,-97+wobble),Vector2(116+breath*.55,-40+wobble*.4),
        Vector2(128+breath*.35,25),Vector2(74,53),Vector2(-65,54)
    ]),Color("25243c"))
    draw_circle(Vector2(-58,-71+wobble),42,Color("353251"))
    draw_circle(Vector2(39,-61+wobble),55,Color("302e4b"))
    for i in range(8):
        var x:float=-90+i*27
        draw_line(Vector2(x,18),Vector2(x+sin(clock*3+i)*8,49+float(i%3)*7),
            Color(.22,.19,.37,.9),7,true)
    # Goofy wide eyes; distressingly enormous mouth during the spit.
    for xx in [-36.0,46.0]:
        draw_circle(Vector2(xx,-84+wobble),17,Color("a6a4cb"))
        draw_circle(Vector2(xx+5,-85+wobble),7,Color("151426"))
    var gape:float=40.0 if mouth_open else (24.0 if retch else 12.0)
    _blob_ellipse(Vector2(3,-33+wobble*.4),Vector2(43,gape),Color("100e20"))
    if retch:
        # The rolling throat visibly constricts several times before the spit.
        for ring in range(3):
            var ring_y:float=-35-ring*20+sin(clock*17+ring)*9
            draw_arc(Vector2(4,ring_y),25+ring*11,
                0,PI,32,Color(.68,.53,.82,.25+ring*.11),4,true)
    if mouth_open:
        draw_arc(Vector2(3,-27+wobble*.4),28,0,PI,26,Color("b08ed2"),4,true)
        for i in range(5):
            draw_circle(Vector2(23+i*13,-35+sin(clock*16+i)*11),6,
                Color(.54,.35,.78,.75))
    # Directional motion smear during the cowardly retreat.
    if state==3:
        for i in range(4):
            draw_line(Vector2(95+i*26,-35+i*15),Vector2(150+i*30,-40+i*15),
                Color(.52,.4,.72,.35),5,true)
func _blob_ellipse(center:Vector2,radius:Vector2,color:Color)->void:
    draw_set_transform(center,0,radius)
    draw_circle(Vector2.ZERO,1,color)
    draw_set_transform(Vector2.ZERO)
