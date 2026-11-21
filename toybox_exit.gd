extends Node2D
## The Toybox's haunted music-box gateway: unlocked by clearing foes for now.
var enabled: bool = false
var _clock: float = 0.0
var transporting: bool = false
var transport_amount: float = 0.0

func _process(delta: float) -> void:
    _clock += delta
    queue_redraw()

func set_transport(active: bool, amount: float) -> void:
    transporting = active
    transport_amount = clampf(amount,0.0,1.0)
    queue_redraw()

func _draw() -> void:
    # Wooden toy chest frame with brass bolted corners and oversized key.
    draw_rect(Rect2(-82,-124,164,119),Color("38263c"))
    draw_rect(Rect2(-76,-119,152,113),Color("a87960"))
    draw_rect(Rect2(-69,-111,138,95),Color("654459"))
    for side in [-1.0,1.0]:
        draw_rect(Rect2(side*65.0-8.0,-117,13,106),Color("d6ad74"))
        for j in range(3):
            draw_circle(Vector2(side*67.0,-98.0+j*36.0),3.5,Color("fff0b5"))
    draw_line(Vector2(-79,-124),Vector2(79,-124),Color("e8c48d"),7,true)
    draw_line(Vector2(-78,-8),Vector2(78,-8),Color("e8c48d"),6,true)
    # Lid opens like a grinning mouth as soon as the stage is cleared.
    var lid_rise := 20.0 if enabled else 0.0
    draw_colored_polygon(PackedVector2Array([
        Vector2(-94,-125-lid_rise),Vector2(-69,-166-lid_rise),
        Vector2(68,-166-lid_rise),Vector2(94,-125-lid_rise)
    ]),Color("8b5471"))
    draw_line(Vector2(-72,-160-lid_rise),Vector2(72,-160-lid_rise),Color("f9d5aa"),5,true)
    # Brass winding handle turns above the haunted chest.
    draw_line(Vector2(0,-168-lid_rise),Vector2(0,-195-lid_rise),Color("ccd7df"),6,true)
    var key_angle := _clock*(2.1 if enabled else 0.3)
    var key_dir := Vector2.from_angle(key_angle)*23.0
    draw_line(Vector2.ZERO + Vector2(0,-195-lid_rise)-key_dir,
              Vector2(0,-195-lid_rise)+key_dir,Color("fff0b5"),7,true)
    for sign in [-1.0,1.0]:
        draw_circle(Vector2(0,-195-lid_rise)+key_dir*sign,6.0,Color("a8c0d4"))
    # Stitched doll eyes watch from the chest's lid.
    for eye in [-31.0,31.0]:
        draw_circle(Vector2(eye,-145-lid_rise),10,Color("322137"))
        draw_circle(Vector2(eye+2.0,-145-lid_rise),4.7,Color("ff658c") if enabled else Color("635065"))
    # Open interior: rippling warp patterned like a spinning music-box disc.
    if enabled:
        draw_circle(Vector2(0,-65),50.0,Color("261338"))
        draw_circle(Vector2(0,-65),45.0 + sin(_clock*4.0)*1.8,Color("614579"))
        for ring in range(4):
            var radius := 38.0 - float(ring)*8.0
            draw_arc(Vector2(0,-65),radius, _clock*(1.0+ring*0.2),
                 _clock*(1.0+ring*0.2)+TAU*0.78,48,
                 Color(0.75+float(ring)*0.05,0.51,0.98,0.72),3.8,true)
        for i in range(12):
            var theta := float(i)*TAU/12.0 + _clock*1.6
            var orb := Vector2(0,-65)+Vector2.from_angle(theta)*37.0
            draw_circle(orb,2.2+float(i%3),Color("fff9e8"))
        # Mechanical teeth open around the portal disc.
        for i in range(12):
            var angle := TAU*float(i)/12.0 + _clock*0.15
            var a := Vector2(0,-65)+Vector2.from_angle(angle)*49.0
            var b := Vector2(0,-65)+Vector2.from_angle(angle)*60.0
            draw_line(a,b,Color("f3d3a1"),6,true)
        if transporting:
            _draw_windup_transport()
    else:
        draw_rect(Rect2(-44,-107,88,77),Color("24202c"))
        for i in range(5):
            draw_line(Vector2(-39,-95+i*13),Vector2(39,-95+i*13),Color("9d8391"),3,true)
        draw_circle(Vector2(0,-66),13,Color("d0b075"))
        draw_rect(Rect2(-3,-74,6,14),Color("5b455d"))
    var font := ThemeDB.fallback_font
    draw_string_outline(font,Vector2(-100,-221),"CLOCKWORK GATE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,17,4,Color("23192e"))
    draw_string(font,Vector2(-100,-221),"CLOCKWORK GATE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("ffe0b0"))
    if enabled:
        draw_string(font,Vector2(-58,25),"E  ENTER",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("ffefff"))
    else:
        draw_string(font,Vector2(-88,25),"CLEAR TOYBOX FOES",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f6cfcd"))

func _draw_windup_transport() -> void:
    var p := transport_amount
    # Unlike the Living World's beam, this gateway uses rotating brass rings,
    # a glowing music-box spindle and little floating gears.
    for i in range(7):
        var radius := 48.0 + float(i)*13.0 + p*14.0
        draw_arc(Vector2(0,-65),radius,_clock*float(i%2*2-1),
            _clock*float(i%2*2-1)+TAU*0.72,48,
            Color(0.89,0.69,0.97,0.4*(1.0-p*0.65)),3.5,true)
    for i in range(30):
        var a := float(i)*2.39996 + _clock*4.5
        var drift := fposmod(float(i)*35.0 + _clock*95.0,360.0)
        var pos := Vector2(sin(a)*47.0,-28.0-drift)
        draw_circle(pos,1.8+float(i%4)*0.7,Color("fff8e8",0.9-p*0.35))
