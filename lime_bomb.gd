extends Control
## Shared rare once-per-level lime flyby, caught by touching it.
## Screen-space animation and on-screen-only damage. Bosses are immune.
const CATCH_RADIUS := 68.0
const LIME_RADIUS := 21.0
var rng := RandomNumberGenerator.new()
var player: Node2D
var blocked: bool = false
var started: bool = false
var caught: bool = false
var finished: bool = false
var spawn_delay: float = 0.0
var flight_position := Vector2.ZERO
var flight_direction: float = 1.0
var flight_speed: float = 0.0
var _flight_elapsed: float = 0.0
var splash_position := Vector2.ZERO
var splash_elapsed: float = 0.0
var splash_active: bool = false
var defeated_count: int = 0

func _ready() -> void:
    rng.randomize()
    spawn_delay = rng.randf_range(9.0,21.0)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    player = get_tree().get_first_node_in_group("player") as Node2D

func set_blocked(value: bool) -> void:
    blocked = value
    # A boss starting during a flyby removes the lime immediately.
    if blocked and started and not caught:
        finished = true
    queue_redraw()

func _process(delta: float) -> void:
    if splash_active:
        splash_elapsed += delta
        if splash_elapsed >= 1.65:
            splash_active = false
            finished = true
    if finished or blocked:
        queue_redraw()
        return
    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player") as Node2D
    if not started:
        spawn_delay -= delta
        if spawn_delay <= 0.0 and is_instance_valid(player):
            _launch()
    elif not caught:
        _flight_elapsed += delta
        flight_position.x += flight_direction*flight_speed*delta
        flight_position.y += sin(_flight_elapsed*6.8)*delta*56.0
        if is_instance_valid(player):
            var player_screen: Vector2 = player.get_global_transform_with_canvas().origin
            if player_screen.distance_to(flight_position) <= CATCH_RADIUS:
                _catch_lime()
        if flight_position.x < -95.0 or flight_position.x > size.x+95.0:
            finished = true
    queue_redraw()

func _launch() -> void:
    if started:
        return
    started = true
    flight_direction = -1.0 if rng.randf()<0.5 else 1.0
    flight_speed = rng.randf_range(175.0,245.0)
    var screen_player: Vector2 = player.get_global_transform_with_canvas().origin
    # Fly near the character's height to reward quick movement and catching,
    # rather than spawning somewhere unreachable offscreen.
    flight_position = Vector2(-65.0 if flight_direction > 0 else size.x+65.0,
        clampf(screen_player.y+rng.randf_range(-125.0,95.0),105.0,size.y-105.0))

func _catch_lime() -> void:
    if caught or blocked or finished:
        return
    caught = true
    splash_active = true
    splash_elapsed = 0.0
    splash_position = flight_position
    defeated_count = 0
    var view_rect := Rect2(Vector2.ZERO,size)
    for enemy in get_tree().get_nodes_in_group("enemy"):
        if not enemy is Node2D or not is_instance_valid(enemy):
            continue
        # No boss can be killed, including boss groups from future worlds.
        if enemy.is_in_group("boss") or enemy.is_in_group("toybox_boss") or enemy.is_in_group("ocean_boss"):
            continue
        if not enemy.has_method("take_damage"):
            continue
        var screen_pos: Vector2 = enemy.get_global_transform_with_canvas().origin
        if view_rect.grow(-14.0).has_point(screen_pos):
            enemy.take_damage(1000000.0)
            defeated_count += 1

func _draw() -> void:
    if started and not caught and not finished and not blocked:
        var tilt := sin(_flight_elapsed*13.0)*0.19
        # Slightly smaller (82%) fruit and leaf, while keeping catch behavior.
        draw_set_transform(flight_position,tilt,Vector2(0.82,0.82))
        # Bright hand-drawn citrus silhouette based on the supplied reference:
        # upright pear/egg-shaped lime, dark lower-right peel, large top leaf.
        # An extra subtle wobble makes the stem flutter, not the whole lime spin.
        var glow_points := PackedVector2Array([
            Vector2(-34,-17),Vector2(-20,-34),Vector2(3,-38),Vector2(26,-28),
            Vector2(38,-6),Vector2(36,22),Vector2(18,40),Vector2(-10,42),
            Vector2(-36,27),Vector2(-43,0)
        ])
        draw_colored_polygon(glow_points,Color(0.53,1.0,0.20,0.13))
        # Thin dark outline with a slightly narrower neck and broad base.
        var peel_outline := PackedVector2Array([
            Vector2(-7,-29),Vector2(8,-33),Vector2(22,-27),
            Vector2(31,-15),Vector2(35,1),Vector2(33,18),
            Vector2(26,31),Vector2(11,38),Vector2(-7,40),
            Vector2(-23,36),Vector2(-33,26),Vector2(-36,10),
            Vector2(-33,-9),Vector2(-23,-23)
        ])
        draw_colored_polygon(peel_outline,Color("173e1b"))
        var lime_body := PackedVector2Array([
            Vector2(-7,-27),Vector2(8,-31),Vector2(20,-25),
            Vector2(28,-13),Vector2(32,1),Vector2(30,17),
            Vector2(23,29),Vector2(10,35),Vector2(-6,37),
            Vector2(-21,33),Vector2(-30,24),Vector2(-33,10),
            Vector2(-30,-8),Vector2(-21,-21)
        ])
        draw_colored_polygon(lime_body,Color("8bd539"))
        # The curved lower-right dark section makes it read as a lime,
        # not as an oval with flat shading.
        draw_colored_polygon(PackedVector2Array([
            Vector2(29,-4),Vector2(32,1),Vector2(30,17),Vector2(23,29),
            Vector2(10,35),Vector2(-6,37),Vector2(-21,33),
            Vector2(-26,27),Vector2(-9,30),Vector2(8,28),
            Vector2(23,18),Vector2(27,7)
        ]),Color("419d32"))
        draw_colored_polygon(PackedVector2Array([
            Vector2(-29,-9),Vector2(-20,-21),Vector2(-7,-27),
            Vector2(8,-29),Vector2(15,-23),Vector2(-4,-21),
            Vector2(-18,-10),Vector2(-26,6)
        ]),Color(0.83,1.0,0.48,0.27))
        # Soft organic peel markings, as in the provided drawing.
        for spot in [
            Vector2(-14,3),Vector2(-9,10),Vector2(9,17),
            Vector2(18,25),Vector2(-2,24)
        ]:
            draw_circle(spot,1.7,Color(0.24,0.57,0.14,0.32))
        # Brown stem with a single large, raised leaf pointing right.
        draw_line(Vector2(3,-30),Vector2(4,-46),Color("322c17"),6.0,true)
        draw_line(Vector2(3,-31),Vector2(4,-45),Color("a8783f"),3.5,true)
        var leaf := PackedVector2Array([
            Vector2(6,-42),Vector2(13,-54),Vector2(24,-56),
            Vector2(37,-51),Vector2(49,-40),Vector2(50,-31),
            Vector2(39,-34),Vector2(28,-35),Vector2(17,-38)
        ])
        draw_colored_polygon(leaf,Color("234c19"))
        draw_colored_polygon(PackedVector2Array([
            Vector2(9,-42),Vector2(15,-52),Vector2(25,-54),
            Vector2(36,-49),Vector2(46,-41),Vector2(48,-34),
            Vector2(38,-36),Vector2(27,-37),Vector2(17,-40)
        ]),Color("81cb3c"))
        draw_line(Vector2(10,-43),Vector2(44,-37),Color("4f9a2b"),1.7,true)
        draw_set_transform(Vector2.ZERO)
        draw_string_outline(ThemeDB.fallback_font,flight_position+Vector2(-40,-35),
            "LIME BOMB!",HORIZONTAL_ALIGNMENT_LEFT,-1,15,3,Color("0b2712"))
        draw_string(ThemeDB.fallback_font,flight_position+Vector2(-40,-35),
            "LIME BOMB!",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6ff9c"))
    if splash_active:
        _draw_splash()

func _draw_splash() -> void:
    var t := clampf(splash_elapsed/1.65,0.0,1.0)
    var intensity := 1.0-smoothstep(0.42,1.0,t)
    # A full-screen green flash and hundreds of lime juice drops.
    draw_rect(Rect2(Vector2.ZERO,size),Color(0.46,0.95,0.08,0.17*intensity))
    for i in range(112):
        var a := float(i)*2.399963
        var length := (90.0+float(i%8)*42.0)*minf(1.0,t*3.8)
        var p := splash_position+Vector2.from_angle(a)*length
        var radius := (5.0+float(i%7)*3.0)*(1.0-t*0.65)
        draw_circle(p,radius+4.0,Color(0.26,0.65,0.02,0.20*intensity))
        draw_circle(p,radius,Color(0.60,1.0,0.10,0.78*intensity))
    for j in range(12):
        var a := float(j)*TAU/12.0+splash_elapsed*1.5
        var p := splash_position+Vector2.from_angle(a)*(85.0+420.0*t)
        draw_line(splash_position.lerp(p,0.55),p,Color(0.75,1.0,0.28,0.55*intensity),7.0,true)
    draw_arc(splash_position,35.0+t*500.0,0,TAU,70,
        Color(0.82,1.0,0.34,0.75*intensity),11.0,true)
    if t < 0.8:
        var message := "LIME BOMB!  %d FOES ZESTED!" % defeated_count
        draw_string_outline(ThemeDB.fallback_font,Vector2(size.x*0.32,size.y*0.28),
            message,HORIZONTAL_ALIGNMENT_LEFT,-1,25,6,Color("0c2611"))
        draw_string(ThemeDB.fallback_font,Vector2(size.x*0.32,size.y*0.28),
            message,HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("edffa7"))
