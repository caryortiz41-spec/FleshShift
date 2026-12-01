extends Node2D
## The Living World's beating dimensional doorway. Drawn without external assets.
var enabled: bool = false
var _time: float = 0.0
var transport_active: bool = false
var transport_progress: float = 0.0

func set_transport(active: bool, progress: float = 0.0) -> void:
    transport_active = active
    transport_progress = clampf(progress, 0.0, 1.0)
    queue_redraw()


func _process(delta: float) -> void:
    _time += delta
    queue_redraw()

func _draw() -> void:
    _draw_living_gate_frame()
    if not enabled:
        # A dormant, obviously sealed organic gateway before boss victory.
        draw_arc(Vector2(0,-62), 51.0, PI * 0.88, TAU + PI * 0.12, 36, Color("59394d"), 10, true)
        draw_line(Vector2(-32,-16), Vector2(31,-105), Color("4a3345"), 6.0, true)
        draw_line(Vector2(28,-18), Vector2(-30,-105), Color("4a3345"), 6.0, true)
        return
    var breathe := sin(_time * 3.3)
    var glow := 0.75 + breathe * 0.14
    # Wide, grounded ellipse built from hand-drawn portal layers.
    draw_circle(Vector2(0,-62), 56.0 + breathe * 2.0, Color(0.44,0.13,0.44,0.30))
    draw_arc(Vector2(0,-62), 52.0 + breathe * 2.0, 0, TAU, 52, Color("bccbe0"), 10, true)
    draw_arc(Vector2(0,-62), 46.0 + breathe * 1.5, 0, TAU, 52, Color("f8faff"), 3, true)
    for ring in range(4):
        var radius := 39.0 - float(ring) * 8.0
        draw_arc(Vector2(0,-62), radius + sin(_time * 2.0 + float(ring)) * 2.0, _time * 0.6 + float(ring), _time * 0.6 + float(ring) + PI * 1.55, 44, Color(0.78,0.48 + 0.08 * float(ring),1.0, glow), 5.0, true)
    for i in range(8):
        var a := float(i) * TAU / 8.0 + _time * 0.8
        var pos := Vector2(0,-62) + Vector2.from_angle(a) * 63.0
        draw_circle(pos, 3.0 + float(i % 3), Color("e7f5ff"))
    if transport_active:
        _draw_transport_beam()
    draw_string(ThemeDB.fallback_font, Vector2(-68,-139), "WORLD EXIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("f5e9ff"))
    draw_string(ThemeDB.fallback_font, Vector2(-65,27), "E  ENTER", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffffff"))


# An uneven organic mandible holds the dimensional iris, whether sealed or
# active. It draws only in the existing WorldExit CanvasItem, no colliders.
func _draw_living_gate_frame()->void:
    var pulse:float=.7+.3*sin(_time*2.1)
    for side in [-1.0,1.0]:
        var foot:Vector2=Vector2(side*57,4)
        var shoulder:Vector2=Vector2(side*81,-64)
        var crown:Vector2=Vector2(side*39,-124)
        draw_line(foot,shoulder,Color("351b34"),21,true)
        draw_line(shoulder,crown,Color("4e2947"),16,true)
        draw_line(foot+Vector2(-side*3,0),shoulder+Vector2(-side*3,0),
            Color("a95e79",.44),4,true)
        draw_line(shoulder,crown,Color("d18a9d",.41),3,true)
        for tooth in range(4):
            var start:Vector2=Vector2(side*(74-tooth*8),-31-tooth*22)
            var end:Vector2=start+Vector2(-side*(17+tooth%2*5),-9-tooth%3*2)
            draw_colored_polygon(PackedVector2Array([
                start+Vector2(0,-5),end,start+Vector2(0,5)
            ]),Color("8a4e68",.77))
        for node in range(3):
            var seed:Vector2=Vector2(side*(69-node*12),-33-node*35)
            draw_circle(seed,6.0+2.0*pulse,Color(.82,.30,.51,.19*pulse))
            draw_circle(seed,2.5,Color(.98,.54,.64,.60*pulse))
    draw_arc(Vector2(0,-68),85,PI*1.12,PI*1.88,36,
        Color("9f5878",.53),8,true)
    # Fleshy roots join the gateway to the ground; never form a walkable ledge.
    for branch in range(7):
        var xx:float=-80+branch*27.0
        draw_line(Vector2(xx,0),Vector2(xx+sin(_time*.6+branch)*5,8),
            Color("7b405b",.58),3,true)

func _draw_transport_beam() -> void:
    # A dramatic transparent violet column leading up beyond the screen.
    # Drawn in front of the character, but transparent enough to reveal ascent.
    var height := 760.0
    var top := -height
    var bottom := -14.0
    var intensity := minf(1.0, transport_progress * 5.0 + 0.35)
    var beam_layers := [
        {"half_width": 74.0, "color": Color(0.16, 0.035, 0.32, 0.32 * intensity)},
        {"half_width": 53.0, "color": Color(0.27, 0.07, 0.47, 0.48 * intensity)},
        {"half_width": 31.0, "color": Color(0.48, 0.22, 0.72, 0.28 * intensity)}
    ]
    for layer in beam_layers:
        var half_width: float = layer["half_width"]
        draw_colored_polygon(PackedVector2Array([
            Vector2(-half_width, bottom),
            Vector2(-half_width * 0.52, top),
            Vector2(half_width * 0.52, top),
            Vector2(half_width, bottom)
        ]), layer["color"])
    for side in [-1.0, 1.0]:
        draw_line(Vector2(side * 67.0, bottom), Vector2(side * 33.0, top), Color(0.78, 0.52, 1.0, 0.48 * intensity), 2.5, true)
    # White motes orbit a tightening helix while drifting continuously upward.
    for i in range(47):
        var phase := float(i) * 2.39996 + _time * (3.2 + float(i % 3) * 0.23)
        var ascent := fposmod(float(i) * 43.0 + _time * (95.0 + float(i % 5) * 17.0), height)
        var depth := (height - ascent) / height
        var swirl_width := 8.0 + depth * 43.0
        var x := sin(phase + ascent * 0.013) * swirl_width
        var y := bottom - ascent
        var sparkle := 1.3 + float(i % 4) * 0.55 + maxf(0.0, sin(_time * 7.0 + i)) * 0.9
        draw_circle(Vector2(x, y), sparkle + 1.5, Color(0.83, 0.70, 1.0, 0.18 * intensity))
        draw_circle(Vector2(x, y), sparkle, Color(1.0, 1.0, 1.0, (0.66 + 0.30 * sin(_time * 4.0 + i)) * intensity))
    # Concentric lift rings accelerate out of the mouth of the portal.
    for j in range(4):
        var rise := fposmod(_time * 130.0 + float(j) * 85.0, 470.0)
        var r := maxf(8.0, 52.0 - rise * 0.055)
        draw_arc(Vector2(0, -24 - rise), r, 0, TAU, 44, Color(0.88,0.73,1.0, (1.0-rise/470.0)*0.48*intensity), 2.0, true)
