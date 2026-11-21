extends Node2D
## Optional environmental mystery. It never transports the player.
## The 13th-floor button is physically absent until the Library clue is known.
const INTERACT_RADIUS := 100.0
var discovered_clue := false
var clock := 0.0
var response_remaining := 0.0
var response: String = ""
var seen_response := false

func _ready() -> void:
    name = "ForgottenElevator"
    z_index = -1

func near_player(hero: Node2D) -> bool:
    return is_instance_valid(hero) and hero.global_position.distance_to(global_position)<INTERACT_RADIUS

func interact(has_clue: bool) -> bool:
    if response_remaining>0:
        return false
    discovered_clue=has_clue
    seen_response=true
    response_remaining=4.2
    if has_clue:
        response="THE BUTTON IS MISSING. BUT SOMETHING ON THE OTHER SIDE HEARD YOU."
    else:
        response="OUT OF SERVICE / FLOORS 11, 12, 14 / NO RECORD OF FLOOR 13."
    queue_redraw()
    return true

func _process(delta: float) -> void:
    clock+=delta
    response_remaining=maxf(0.0,response_remaining-delta)
    queue_redraw()

func _draw() -> void:
    # A weathered elevator shaft has been stuck to the inverted palace wall.
    # All geometry is visual only and stays behind the character.
    var pulse: float=.55+.45*sin(clock*2.8)
    draw_rect(Rect2(-74,-213,148,242),Color("171426"))
    draw_rect(Rect2(-67,-204,134,225),Color("756585"))
    draw_rect(Rect2(-58,-195,116,211),Color("2b263f"))
    draw_rect(Rect2(-53,-189,106,199),Color("3b3554"))
    draw_line(Vector2(0,-188),Vector2(0,9),Color("8a7b9c"),3,true)
    draw_line(Vector2(-53,-189),Vector2(-53,10),Color("b1a1b8"),3,true)
    draw_line(Vector2(53,-189),Vector2(53,10),Color("b1a1b8"),3,true)
    # Top-floor indicator skips 13; clue owners see a briefly ghosted 13.
    draw_rect(Rect2(-51,-180,102,40),Color("100e1e"))
    draw_string(ThemeDB.fallback_font,Vector2(-42,-155),
        "11   12   14",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e4c4f4"))
    draw_line(Vector2(-18,-143),Vector2(17,-143),Color("6b4c84"),2,true)
    # Bent indicator needle points at the impossible gap.
    draw_line(Vector2(-8,-136),Vector2(0,-124),Color("9b85b3"),3,true)
    draw_rect(Rect2(77,-134,36,107),Color("50405c"))
    for i in range(3):
        var label: String=["11","12","14"][i]
        draw_circle(Vector2(95,-117+i*32),10,Color("8c7d9d"))
        draw_string(ThemeDB.fallback_font,Vector2(86,-112+i*32),
            label,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("201b32"))
    # A clean space where a button was deliberately removed.
    draw_circle(Vector2(95,-21),12,Color("211a32"))
    draw_arc(Vector2(95,-21),12,PI*.05,PI*1.95,32,Color("a28cb3"),2,true)
    draw_string(ThemeDB.fallback_font,Vector2(-67,-226),
        "THE FORGOTTEN LIFT",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e1d2f0"))
    for i in range(5):
        var x:float=-49+float(i)*24
        draw_line(Vector2(x,10),Vector2(x-9,26),Color("513c69"),2,true)
    if response_remaining>0 and discovered_clue:
        var alpha:float=minf(1.0,response_remaining*.65)
        var ghost:float=.45+.45*pulse
        draw_string(ThemeDB.fallback_font,Vector2(86,-15),
            "13",HORIZONTAL_ALIGNMENT_LEFT,-1,15,
            Color(.95,.66,1,alpha*ghost))
        draw_circle(Vector2(95,-21),25+8*pulse,
            Color(.72,.4,1,.12*alpha))
    elif response_remaining>0:
        draw_circle(Vector2(95,-21),16,Color(.75,.24,.38,.15*pulse))
