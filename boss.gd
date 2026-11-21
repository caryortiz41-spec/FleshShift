extends CharacterBody2D
signal defeated(xp: int)
## Fleshshift v0.2 prototype boss: a telegraphed ground-slam encounter.
@export var max_health: float = 420.0
var health: float = 420.0
var _time: float = 0.0
var _attack_clock: float = 0.0
var _windup: float = 0.0
var _slam_flash: float = 0.0
var _hurt_flash: float = 0.0
var _attack_cooldown: float = 1.6
var _facing: float = -1.0
var _target: Node2D

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("boss")
    health = max_health
    var collider := CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 36.0
    capsule.height = 100.0
    collider.shape = capsule
    add_child(collider)
    _target = get_tree().get_first_node_in_group("player") as Node2D

func _physics_process(delta: float) -> void:
    _time += delta
    _hurt_flash = maxf(0.0, _hurt_flash - delta)
    _slam_flash = maxf(0.0, _slam_flash - delta)
    if not is_instance_valid(_target):
        _target = get_tree().get_first_node_in_group("player") as Node2D
    if not is_on_floor():
        velocity.y += 1050.0 * delta
    velocity.x = 0.0
    if is_instance_valid(_target):
        var offset := _target.global_position - global_position
        _facing = signf(offset.x) if absf(offset.x) > 0.1 else _facing
        if _windup > 0.0:
            _windup -= delta
            if _windup <= 0.0:
                _slam_flash = 0.35
                if offset.length() <= 160.0 and _target.has_method("take_damage"):
                    _target.take_damage(22.0)
        else:
            _attack_clock += delta
            if absf(offset.x) > 85.0 and absf(offset.x) < 600.0:
                velocity.x = _facing * 95.0
            if absf(offset.x) < 200.0 and _attack_clock >= _attack_cooldown:
                _attack_clock = 0.0
                _windup = 0.7
    move_and_slide()
    queue_redraw()

func take_damage(amount: float) -> void:
    if health <= 0.0:
        return
    health = maxf(0.0, health - amount)
    _hurt_flash = 0.16
    if health <= 0.0:
        defeated.emit(120)
        remove_from_group("enemy")
        remove_from_group("boss")
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    var color := Color("b36674") if _hurt_flash <= 0.0 else Color("ffddd5")
    var heart := Color("ff4e70")
    var bob := sin(_time * 2.7) * 3.0
    # Ribs, horns and a beating heart: original placeholder boss silhouette.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-30,-41+bob),Vector2(-43,-20+bob),Vector2(-35,31+bob),
        Vector2(0,46+bob),Vector2(35,31+bob),Vector2(43,-20+bob),
        Vector2(30,-41+bob)]), Color("482838"))
    for side in [-1, 1]:
        draw_line(Vector2(side*21,-33+bob),Vector2(side*52,-70+bob),color,10.0,true)
        draw_line(Vector2(side*30,16+bob),Vector2(side*48,45+bob),color,12.0,true)
        for rib in range(3):
            draw_line(Vector2(side*8,-13+rib*13+bob),Vector2(side*34,-20+rib*12+bob),color,5.0,true)
    draw_circle(Vector2(0,-8+bob),14.0+sin(_time*6.0)*2.0,heart)
    draw_circle(Vector2(_facing*13,-45+bob),5.0,Color("ffe4b6"))
    # Telegraph is intentionally visible before damage lands.
    if _windup > 0.0:
        draw_arc(Vector2.ZERO,160.0,0.0,TAU,64,Color(1.0,0.25,0.28,0.75),5.0,true)
        draw_line(Vector2(-160,48),Vector2(160,48),Color(1.0,0.25,0.28,0.8),4.0)
    if _slam_flash > 0.0:
        draw_arc(Vector2.ZERO,160.0,0.0,TAU,64,Color(1.0,0.58,0.32,_slam_flash/0.35),12.0,true)
    draw_rect(Rect2(-65,-92,130,10),Color("191923"))
    draw_rect(Rect2(-63,-90,126.0*health/max_health,6),heart)
