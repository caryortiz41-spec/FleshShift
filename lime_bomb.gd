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
        draw_set_transform(flight_position,tilt)
        draw_circle(Vector2.ZERO,LIME_RADIUS+7.0,Color(0.55,1.0,0.18,0.19))
        draw_circle(Vector2.ZERO,LIME_RADIUS,Color("3e9818"))
        draw_circle(Vector2(-3,-2),LIME_RADIUS-3.0,Color("8fe62d"))
        draw_arc(Vector2(-5,-7),11.0,PI*1.05,PI*1.7,16,Color("e2ff94"),3.5,true)
        draw_line(Vector2(2,-18),Vector2(7,-27),Color("427c1e"),4.0,true)
        draw_colored_polygon(PackedVector2Array([Vector2(7,-25),Vector2(23,-32),Vector2(13,-17)]),Color("40a629"))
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
