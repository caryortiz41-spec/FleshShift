extends CharacterBody2D

# Prototype-only movement and morph data. All meters use the range 0..100.
const FORMS := ["Human", "Wolf", "Golem", "Phoenix", "Parasite"]
const SPEEDS := [245.0, 380.0, 170.0, 270.0, 310.0]
const JUMPS := [440.0, 530.0, 370.0, 490.0, 465.0]
const DAMAGE := [18.0, 25.0, 38.0, 22.0, 27.0]
const REACH := [66.0, 76.0, 91.0, 105.0, 115.0]
const TINTS := [Color("b9d5e4"), Color("8bb2ff"), Color("d9af79"), Color("ff884a"), Color("b7ff72")]

var form_name: String = "Human"
var charge: float = 0.0
var health: float = 100.0
var max_health: float = 100.0
var _form: int = 0
var _meters: Array[float] = [0.0, 100.0, 100.0, 100.0, 100.0]
var _facing: float = 1.0
var _attack_time: float = 0.0
var _super_time: float = 0.0
var _morph_time: float = 0.0
var _hurt_time: float = 0.0
var _extra_jump: bool = true
var _spawn: Vector2
var parasite_unlocked: bool = false
var parasite_xp: int = 0
var parasite_stage: int = 1
var evolution_flash: float = 0.0

func restore_parasite_evolution(xp: int) -> void:
	parasite_xp = clampi(xp, 0, 9999)
	_update_parasite_stage(false)

func add_mutation_xp(amount: int) -> void:
	if not parasite_unlocked:
		return
	parasite_xp = clampi(parasite_xp + maxi(0, amount), 0, 9999)
	_update_parasite_stage(true)

func _update_parasite_stage(animate: bool) -> void:
	var new_stage := 3 if parasite_xp >= 200 else (2 if parasite_xp >= 75 else 1)
	if new_stage > parasite_stage and animate:
		evolution_flash = 1.2
	parasite_stage = new_stage

func parasite_stage_name() -> String:
	return ["", "AWAKENING", "MUTATION", "ASCENSION"][parasite_stage]

func _ready() -> void:
	add_to_group("player")
	_spawn = global_position

func restore_parasite() -> void:
	parasite_unlocked = true

func set_checkpoint(pos: Vector2) -> void:
	_spawn = pos

func apply_boss_reward() -> void:
	max_health = 125.0
	health = minf(max_health, health + 25.0)

func unlock_parasite() -> void:
	if parasite_unlocked:
		return
	parasite_unlocked = true
	_form = 4
	form_name = FORMS[_form]
	_morph_time = 0.4
	charge = _meters[_form]

func _physics_process(delta: float) -> void:
	_attack_time = maxf(0.0, _attack_time - delta)
	_super_time = maxf(0.0, _super_time - delta)
	_morph_time = maxf(0.0, _morph_time - delta)
	_hurt_time = maxf(0.0, _hurt_time - delta)
	evolution_flash = maxf(0.0, evolution_flash - delta)
	if Input.is_action_just_pressed("morph"):
		_form = (_form + 1) % FORMS.size()
		if _form == 4 and not parasite_unlocked:
			_form = 0
		form_name = FORMS[_form]
		_morph_time = 0.4
	if _form != 0:
		_meters[_form] = minf(100.0, _meters[_form] + delta * 9.0)
	charge = _meters[_form]
	var direction := Input.get_axis("ui_left", "ui_right")
	if absf(direction) > 0.01:
		_facing = signf(direction)
	velocity.x = move_toward(velocity.x, direction * float(SPEEDS[_form]), delta * 2300.0)
	if is_on_floor():
		_extra_jump = true
	else:
		velocity.y += 1050.0 * delta
		if _form == 3 and Input.is_action_pressed("ui_up") and velocity.y > 70.0:
			velocity.y = 70.0
	if Input.is_action_just_pressed("ui_up"):
		if is_on_floor():
			velocity.y = -float(JUMPS[_form])
		elif (_form == 1 or _form == 4) and _extra_jump:
			velocity.y = -float(JUMPS[_form]) * 0.82
			_extra_jump = false
	if Input.is_action_just_pressed("attack") and _attack_time <= 0.0:
		_attack_time = 0.25 if _form == 1 else 0.38
		var multiplier := 1.0 + float(parasite_stage - 1) * 0.3 if _form == 4 else 1.0
		_strike(float(DAMAGE[_form]) * multiplier, float(REACH[_form]) + (float(parasite_stage - 1) * 15.0 if _form == 4 else 0.0), false)
	if Input.is_action_just_pressed("super") and _form != 0 and charge >= 100.0:
		_meters[_form] = 0.0
		charge = 0.0
		_super_time = 0.65
		match _form:
			1:
				_strike(72.0, 230.0, false)
				velocity.x = _facing * 640.0
			2:
				_strike(95.0, 185.0, true)
			3:
				_strike(80.0, 265.0, true)
			4:
				# Heartquake: an expanding omni-directional bio-shockwave.
				_strike(115.0 + float(parasite_stage - 1) * 40.0, 245.0 + float(parasite_stage - 1) * 45.0, true)
	move_and_slide()
	if health <= 0.0 or global_position.y > 850.0:
		global_position = _spawn
		velocity = Vector2.ZERO
		health = max_health
		_hurt_time = 1.0
	queue_redraw()

func take_damage(amount: float) -> void:
	if _hurt_time > 0.0:
		return
	health = maxf(0.0, health - amount * (0.55 if _form == 2 else 1.0))
	_hurt_time = 0.8
	velocity.y = -185.0

func _strike(amount: float, reach: float, omnidirectional: bool) -> void:
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if not enemy is Node2D or not enemy.has_method("take_damage"):
			continue
		var offset: Vector2 = enemy.global_position - global_position
		if offset.length() <= reach and (omnidirectional or offset.x * _facing >= -12.0):
			enemy.take_damage(amount)

func _draw() -> void:
	var tint: Color = TINTS[_form]
	if _hurt_time > 0.0 and int(_hurt_time * 18.0) % 2 == 0:
		tint = Color.WHITE
	# Different silhouettes and strong colors make form changes clear without art assets.
	match _form:
		0:
			draw_circle(Vector2(0, -16), 8, tint)
			draw_rect(Rect2(-9, -8, 18, 20), tint)
			draw_line(Vector2(-4, 10), Vector2(-6, 22), tint, 5)
			draw_line(Vector2(4, 10), Vector2(7, 22), tint, 5)
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(-13,-13), Vector2(-7,-27), Vector2(0,-19), Vector2(9,-27), Vector2(14,-9), Vector2(8,15), Vector2(-12,18)]), tint)
			draw_circle(Vector2(_facing * 12,-9), 7, tint)
			draw_line(Vector2(-10,10), Vector2(-_facing*25,0), tint, 5)
			draw_line(Vector2(-8,12), Vector2(-11,23), tint, 6)
			draw_line(Vector2(8,12), Vector2(9,23), tint, 6)
		2:
			draw_rect(Rect2(-13,-20,26,37), tint)
			draw_rect(Rect2(-22,-11,8,23), tint.darkened(0.18))
			draw_rect(Rect2(14,-11,8,23), tint.darkened(0.18))
			draw_rect(Rect2(-12,15,10,9), tint)
			draw_rect(Rect2(2,15,10,9), tint)
			draw_circle(Vector2(0,-3), 6, Color("e9f8b0"))
		4:
			# Each stage grows a larger core and additional living tendrils.
			var core_radius := 17.0 + float(parasite_stage - 1) * 6.0
			draw_circle(Vector2(0, -8), core_radius, tint.darkened(0.45))
			for i in range(4 + parasite_stage * 2):
				var a := float(i) * TAU / float(4 + parasite_stage * 2)
				var v := Vector2.from_angle(a)
				var tip := v * (28.0 + float(parasite_stage) * 8.0) + Vector2(0, -7)
				draw_line(v * core_radius * 0.7 + Vector2(0, -7), tip, tint, 4.0 + parasite_stage, true)
				draw_circle(tip, 4.0 + float(parasite_stage), tint.lightened(0.25))
			for i in range(2 + parasite_stage):
				draw_circle(Vector2(-14 + i * 8, -16), 3.0 + float(parasite_stage) * 0.4, Color("f5ffb0"))
			if parasite_stage == 3:
				draw_arc(Vector2(0,-8), 45.0, 0, TAU, 40, Color("dfff91"), 3.0, true)
		3:
			draw_colored_polygon(PackedVector2Array([Vector2(0,-11), Vector2(-29,-20), Vector2(-16,9), Vector2(0,18), Vector2(16,9), Vector2(29,-20)]), tint)
			draw_circle(Vector2(0,-11), 9, tint.lightened(0.4))
			draw_colored_polygon(PackedVector2Array([Vector2(-8,12),Vector2(0,28),Vector2(8,12)]), Color("fff0a0"))
	draw_circle(Vector2(_facing * 4,-14), 2.5, Color("152031"))
	if _attack_time > 0.0:
		draw_arc(Vector2.ZERO, float(REACH[_form]) * 0.72, -0.8 if _facing > 0 else PI - 0.8, 0.8 if _facing > 0 else PI + 0.8, 18, tint.lightened(0.35), 5.0, true)
	if _super_time > 0.0:
		var progress := 1.0 - _super_time / 0.65
		draw_arc(Vector2.ZERO, 30.0 + progress * 180.0, 0.0, TAU, 48, Color(tint, _super_time / 0.65), 8.0, true)
	if _morph_time > 0.0:
		draw_arc(Vector2.ZERO, 35.0 + (0.4 - _morph_time) * 75.0, 0.0, TAU, 36, Color(tint, _morph_time / 0.4), 5.0, true)
	_draw_combat_fx(tint)
	if _form == 4 and evolution_flash > 0.0:
		for ring in range(3):
			draw_arc(Vector2.ZERO, 45.0 + ring * 26.0 + (1.2-evolution_flash) * 60.0, 0, TAU, 40, Color(0.68, 1.0, 0.35, evolution_flash / 1.2), 6.0, true)

func _draw_combat_fx(tint: Color) -> void:
	# Every morph has its own readable visual signature during attacks and supers.
	if _morph_time > 0.0:
		var wave := (0.4 - _morph_time) * 2.5
		for i in range(12):
			var angle := TAU * float(i) / 12.0 + wave * 2.0
			var start := Vector2.from_angle(angle) * (23.0 + wave * 36.0)
			var finish := start + Vector2.from_angle(angle) * (12.0 + wave * 23.0)
			draw_line(start, finish, Color(tint, _morph_time / 0.4), 3.0, true)
	if _attack_time > 0.0:
		match _form:
			1: # Wolf claws
				for i in range(3):
					var x := _facing * (32.0 + float(i) * 9.0)
					draw_line(Vector2(x, -26), Vector2(x + _facing * 19.0, 13), Color("b9d9ff"), 3.0, true)
			2: # Golem shock fractures
				for i in range(4):
					var x := _facing * (28.0 + float(i) * 15.0)
					draw_line(Vector2(x, 24), Vector2(x + _facing * 6.0, 9 - float(i % 2) * 9.0), Color("f2c887"), 4.0, true)
			4: # Parasite tendrils
				for i in range(4):
					var x := _facing * (30.0 + i * 14.0)
					draw_arc(Vector2(x, -4.0), 13.0, -PI/2.0, PI/2.0, 12, Color("c7ff79"), 3.0, true)
			3: # Phoenix embers
				for i in range(6):
					var x := _facing * (30.0 + float(i) * 13.0)
					draw_circle(Vector2(x, -17.0 + sin(float(i) * 2.0) * 14.0), 4.0, Color("ffb457"))
	if _super_time > 0.0:
		var power := _super_time / 0.65
		match _form:
			1:
				for i in range(5):
					draw_line(Vector2(-_facing * (12.0 + i * 12.0), -30 + i * 12), Vector2(-_facing * (58.0 + i * 17.0), -30 + i * 12), Color(0.45, 0.76, 1.0, power), 4.0, true)
			2:
				for i in range(8):
					var a := TAU * float(i) / 8.0
					draw_line(Vector2.from_angle(a) * 50.0, Vector2.from_angle(a) * 155.0, Color(0.96, 0.72, 0.4, power), 6.0, true)
			4:
				for i in range(4):
					draw_arc(Vector2.ZERO, 65.0 + i * 38.0, 0.0, TAU, 48, Color(0.58, 1.0, 0.31, power * (1.0 - float(i) * 0.13)), 7.0, true)
			3:
				for i in range(12):
					var a := TAU * float(i) / 12.0
					var pos := Vector2.from_angle(a) * (60.0 + 40.0 * (1.0 - power))
					draw_circle(pos, 8.0 * power + 2.0, Color(1.0, 0.44 + float(i % 3) * 0.1, 0.12, power))
