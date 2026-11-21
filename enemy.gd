extends CharacterBody2D
signal defeated(xp: int)
## A patrol creature for the Fleshshift vertical slice. Uses no external art.

@export var patrol_distance: float = 96.0
@export var move_speed: float = 65.0
@export var max_health: float = 45.0
@export var contact_damage: float = 10.0
@export_enum("Stalker", "Leaper", "Spore") var kind: int = 0
var _special_clock: float = 0.0
var _warn: float = 0.0

var health: float
var _start_x: float
var _direction: float = 1.0
var _hit_flash: float = 0.0
var _contact_cooldown: float = 0.0
var _animation_time: float = 0.0


func _ready() -> void:
	if not is_in_group("enemy"):
		add_to_group("enemy")
	_start_x = global_position.x
	health = max_health
	if kind == 1:
		max_health = 57.0
		health = max_health
		contact_damage = 13.0
	elif kind == 2:
		max_health = 36.0
		health = max_health
		contact_damage = 8.0
	var has_collision := false
	for child in get_children():
		if child is CollisionShape2D:
			has_collision = true
			break
	if not has_collision:
		var collision := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = Vector2(30, 38)
		collision.shape = rectangle
		add_child(collision)


func _physics_process(delta: float) -> void:
	_animation_time += delta
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	_special_clock += delta
	_warn = maxf(0.0, _warn - delta)
	if global_position.x >= _start_x + patrol_distance:
		_direction = -1.0
	elif global_position.x <= _start_x - patrol_distance:
		_direction = 1.0
	velocity.x = _direction * move_speed
	var target := get_tree().get_first_node_in_group("player") as Node2D
	if kind == 1 and is_on_floor() and _special_clock > 2.4 and is_instance_valid(target) and absf(target.global_position.x-global_position.x) < 280.0:
		_direction = signf(target.global_position.x-global_position.x)
		velocity.x = _direction * 230.0
		velocity.y = -420.0
		_special_clock = 0.0
		_warn = 0.45
	elif kind == 2:
		velocity.x *= 0.45
		if _special_clock > 2.9 and is_instance_valid(target) and global_position.distance_to(target.global_position) < 145.0:
			_warn = 0.7
			_special_clock = 0.0
	if not is_on_floor():
		velocity.y = minf(velocity.y + 980.0 * delta, 600.0)
	move_and_slide()
	if is_on_wall():
		_direction *= -1.0

	if _contact_cooldown <= 0.0:
		if is_instance_valid(target):
			var distance := target.global_position.distance_to(global_position)
			if distance < 42.0 and target.has_method("take_damage"):
				target.call("take_damage", contact_damage)
				_contact_cooldown = 1.0
	if kind == 2 and _warn > 0.0 and _warn < 0.11 and is_instance_valid(target):
		if global_position.distance_to(target.global_position) < 120.0:
			target.call("take_damage", 12.0)
		_warn = 0.0
	queue_redraw()


func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health = maxf(0.0, health - amount)
	_hit_flash = 0.18
	if health <= 0.0:
		defeated.emit(25 if kind == 0 else (35 if kind == 1 else 30))
		remove_from_group("enemy")
		queue_free()
	queue_redraw()


func _draw() -> void:
	var bob: float = sin(_animation_time * 8.0) * 1.5
	var body_color := (Color("503744") if kind == 0 else (Color("6d3453") if kind == 1 else Color("466c64"))) if _hit_flash <= 0.0 else Color("ffbab0")
	var outline := Color("201624")
	var accent := Color("fa805c") if kind == 0 else (Color("ffa3dc") if kind == 1 else Color("8bffce"))
	var stride: float = sin(_animation_time * 11.0) * 4.0
	# Angular silhouette: hunched shoulders, horned mask, clawed feet.
	draw_line(Vector2(-9, 7), Vector2(-12 + stride, 18), outline, 7.0, true)
	draw_line(Vector2(9, 7), Vector2(12 - stride, 18), outline, 7.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, -5 + bob), Vector2(-11, -17 + bob),
		Vector2(4, -17 + bob), Vector2(15, -9 + bob),
		Vector2(12, 10 + bob), Vector2(-11, 12 + bob)
	]), body_color)
	var horn := PackedVector2Array([
		Vector2(-12, -13 + bob), Vector2(-16, -25 + bob),
		Vector2(-6, -20 + bob), Vector2(-4, -15 + bob)
	])
	draw_colored_polygon(horn, outline)
	draw_colored_polygon(PackedVector2Array([
		Vector2(5, -15 + bob), Vector2(9, -25 + bob),
		Vector2(15, -20 + bob), Vector2(12, -12 + bob)
	]), outline)
	var eye_position := Vector2(_direction * 7.0, -9.0 + bob)
	draw_circle(eye_position, 5.0, Color(1.0, 0.3, 0.2, 0.17))
	draw_circle(eye_position, 2.0, accent)
	draw_line(Vector2(-11, 0 + bob), Vector2(10, 3 + bob), outline, 2.0)
	if kind == 1:
		# Bone-winged leaper.
		draw_colored_polygon(PackedVector2Array([Vector2(-8,-14),Vector2(-28,-47),Vector2(-31,-11)]), accent)
		draw_colored_polygon(PackedVector2Array([Vector2(8,-14),Vector2(28,-47),Vector2(31,-11)]), accent)
	elif kind == 2:
		# Spore cluster with a visible expanding blast warning.
		for i in range(6):
			var a := float(i) * TAU / 6.0 + _animation_time * 0.4
			draw_circle(Vector2.from_angle(a) * 15.0 + Vector2(0,-6), 5.0, accent)
		if _warn > 0.0:
			draw_arc(Vector2.ZERO, 120.0, 0.0, TAU, 40, Color(0.43,1.0,0.74,0.65), 3.0, true)
	# Clearly readable hit points for the prototype.
	draw_rect(Rect2(-17, -34, 34, 4), outline)
	draw_rect(Rect2(-16, -33, 32.0 * clampf(health / max_health, 0.0, 1.0), 2), accent)
