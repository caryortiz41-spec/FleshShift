extends CharacterBody2D
## Original Toybox foes: wind-up tin soldiers and hostile stitched dolls.
signal defeated(xp: int)
@export_enum("Tin Soldier", "Stitched Doll") var kind: int = 0
var health: float = 65.0
var max_health: float = 65.0
var _home_x: float = 0.0
var _direction: float = -1.0
var _time: float = 0.0
var _hit_flash: float = 0.0
var _attack_clock: float = 0.0
var _hurt_cooldown: float = 0.0
var _target: CharacterBody2D

func _ready() -> void:
    add_to_group("enemy")
    _home_x = position.x
    max_health = 85.0 if kind == 0 else 60.0
    health = max_health
    var hitbox := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(36, 48)
    hitbox.shape = shape
    add_child(hitbox)
    _target = get_tree().get_first_node_in_group("player") as CharacterBody2D

func _physics_process(delta: float) -> void:
    _time += delta
    _attack_clock += delta
    _hit_flash = maxf(0.0, _hit_flash-delta)
    _hurt_cooldown = maxf(0.0, _hurt_cooldown-delta)
    if absf(global_position.x-_home_x) > 108.0:
        _direction = signf(_home_x-global_position.x)
    if is_instance_valid(_target):
        var dx := _target.global_position.x-global_position.x
        if absf(dx) < 165.0 and kind == 1:
            _direction = signf(dx) if absf(dx)>8.0 else _direction
            if is_on_floor() and _attack_clock >= 2.25:
                _attack_clock = 0.0
                velocity.y = -390.0
        elif kind == 0 and absf(dx) < 75.0 and _attack_clock >= 1.65:
            _attack_clock = 0.0
            if _hurt_cooldown <= 0.0:
                _target.call("take_damage", 12.0)
    velocity.x = _direction * (80.0 if kind == 0 else 113.0)
    if not is_on_floor():
        velocity.y = minf(velocity.y + 1050.0*delta,700.0)
    move_and_slide()
    if is_on_wall():
        _direction *= -1.0
    if is_instance_valid(_target) and _hurt_cooldown <= 0.0:
        if _target.global_position.distance_to(global_position) < 38.0:
            _target.call("take_damage", 11.0 if kind == 0 else 8.0)
            _hurt_cooldown = 1.0
    queue_redraw()

func take_damage(amount: float) -> void:
    if health <= 0.0:
        return
    health = maxf(0.0,health-amount)
    _hit_flash = 0.15
    if health <= 0.0:
        defeated.emit(45 if kind == 0 else 35)
        remove_from_group("enemy")
        queue_free()

func _draw() -> void:
    var tint := Color("fff1d5") if _hit_flash>0.0 else (Color("bf8f70") if kind==0 else Color("b5a3d1"))
    var shadow := Color("4c334c")
    var bob := sin(_time*(8.0 if kind==0 else 5.0))*2.0
    if kind == 0:
        # Marching tin soldier, tall hat, key and square armor.
        draw_rect(Rect2(-16,-28+bob,32,42),shadow)
        draw_rect(Rect2(-12,-25+bob,24,35),tint)
        draw_rect(Rect2(-12,-52+bob,24,22),Color("76526d"))
        draw_rect(Rect2(-18,-32+bob,36,5),Color("edc486"))
        draw_circle(Vector2(5,-18+bob),3.0,Color("f04665"))
        draw_line(Vector2(-11,14),Vector2(-13,26),shadow,7,true)
        draw_line(Vector2(11,14),Vector2(13,26),shadow,7,true)
        draw_line(Vector2(-16,-2),Vector2(-27,16),tint,7,true)
        draw_line(Vector2(16,-2),Vector2(27,16),tint,7,true)
        draw_line(Vector2(0,-44+bob),Vector2(0,-63+bob),Color("eef3f9"),3,true)
        draw_line(Vector2(-8,-63+bob),Vector2(8,-63+bob),Color("eef3f9"),3,true)
    else:
        # Stitched rag doll with long dangling limbs and mismatched eyes.
        draw_circle(Vector2(0,-24+bob),18.0,tint)
        draw_colored_polygon(PackedVector2Array([Vector2(-18,-7+bob),Vector2(18,-7+bob),Vector2(22,25+bob),Vector2(-22,25+bob)]),tint.darkened(0.3))
        draw_circle(Vector2(-8,-26+bob),5.0,Color("141524"))
        draw_circle(Vector2(8,-26+bob),3.5,Color("e8c3c9"))
        for i in range(4):
            var x := -10.0+float(i)*7.0
            draw_line(Vector2(x,-13+bob),Vector2(x+3,-11+bob),shadow,1.7,true)
        draw_line(Vector2(-19,0),Vector2(-33,27),tint,6,true)
        draw_line(Vector2(19,0),Vector2(33,27),tint,6,true)
        draw_line(Vector2(-9,24),Vector2(-16,37),shadow,6,true)
        draw_line(Vector2(9,24),Vector2(16,37),shadow,6,true)
    draw_rect(Rect2(-23,-76,46,5),Color("2b2132"))
    draw_rect(Rect2(-22,-75,44.0*health/max_health,3),Color("ffbd82"))
