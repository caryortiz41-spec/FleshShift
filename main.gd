extends Node2D

const PLAYER_SCRIPT = preload("res://player.gd")
const ENEMY_SCRIPT = preload("res://enemy.gd")
const BOSS_SCRIPT = preload("res://boss.gd")
const WORLD_WIDTH = 2880
const PLATFORMS = [
	Rect2(0, 530, 575, 140), Rect2(655, 530, 690, 140),
	Rect2(1435, 530, 1445, 140),
	Rect2(330, 425, 145, 18), Rect2(550, 365, 170, 18),
	Rect2(800, 415, 190, 18), Rect2(1080, 320, 185, 18),
	Rect2(1285, 425, 195, 18), Rect2(1550, 340, 190, 18),
	Rect2(1810, 260, 200, 18), Rect2(2070, 365, 180, 18),
	Rect2(2375, 440, 230, 18)
]

var player: CharacterBody2D
var form_label: Label
var health_bar: ProgressBar
var super_bar: ProgressBar
var status_label: Label
var ability_label: Label

func _ready() -> void:
	_register_controls()
	for platform in PLATFORMS:
		_make_platform(platform)
	_spawn_player()
	for x in [460.0, 870.0, 1110.0, 1590.0, 1890.0, 2240.0, 2620.0]:
		_spawn_enemy(Vector2(x, 490))
	_spawn_boss(Vector2(2725, 467))
	_make_hud()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart") or player.position.y > 810:
		get_tree().reload_current_scene()
		return
	var form: String = str(player.get("form_name"))
	var energy: float = float(player.get("charge"))
	var hp: float = float(player.get("health"))
	form_label.text = "METAMORPH      /      " + form.to_upper()
	match form:
		"Wolf": ability_label.text = "PRIMAL FURY  /  Double jump and quick strike"
		"Golem": ability_label.text = "EARTHSHATTER  /  Armored heavy attacks"
		"Phoenix": ability_label.text = "INFERNO  /  Hold jump to glide"
		_: ability_label.text = "HUMAN  /  Morph to unleash ancient powers"
	health_bar.value = hp
	super_bar.value = energy
	var remaining: int = get_tree().get_nodes_in_group("enemy").size()
	if hp <= 0.0:
		status_label.text = "FALLEN  /  Press R to restart"
	elif remaining == 0:
		status_label.text = "ARENA CLEARED  /  THE HEART REGENT DEFEATED"
	elif get_tree().get_nodes_in_group("boss").size() > 0 and player.global_position.x > 2350.0:
		status_label.text = "BOSS: THE HEART REGENT  /  Watch for the red slam warning"
	else:
		var progress: String = "SUPER READY" if energy >= 100.0 else "Super recharging..."
		if form == "Human":
			progress = "No super in human form"
		status_label.text = "%d hostile spirits left   •   %s" % [remaining, progress]

func _make_platform(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _spawn_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector2(100, 490)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(28, 48)
	collision.shape = shape
	player.add_child(collision)
	player.add_to_group("player")
	add_child(player)
	var camera := Camera2D.new()
	camera.position = Vector2(0, -115)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.limit_left = 0
	camera.limit_right = WORLD_WIDTH
	camera.limit_top = -150
	camera.limit_bottom = 710
	player.add_child(camera)
	camera.make_current()

func _spawn_enemy(pos: Vector2) -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(ENEMY_SCRIPT)
	enemy.position = pos
	enemy.add_to_group("enemy")
	add_child(enemy)

func _spawn_boss(pos: Vector2) -> void:
	var boss := CharacterBody2D.new()
	boss.name = "HeartRegent"
	boss.set_script(BOSS_SCRIPT)
	boss.position = pos
	add_child(boss)

func _register_controls() -> void:
	for action in [&"attack", &"morph", &"super", &"restart"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_bind_key(&"ui_left", KEY_A)
	_bind_key(&"ui_right", KEY_D)
	_bind_key(&"ui_up", KEY_W)
	_bind_key(&"ui_up", KEY_SPACE)
	_bind_key(&"attack", KEY_J)
	_bind_key(&"morph", KEY_K)
	_bind_key(&"super", KEY_L)
	_bind_key(&"restart", KEY_R)
	_bind_button(&"ui_left", JOY_BUTTON_DPAD_LEFT)
	_bind_button(&"ui_right", JOY_BUTTON_DPAD_RIGHT)
	_bind_button(&"ui_up", JOY_BUTTON_A)
	_bind_button(&"attack", JOY_BUTTON_X)
	_bind_button(&"morph", JOY_BUTTON_Y)
	_bind_button(&"super", JOY_BUTTON_B)
	_bind_button(&"restart", JOY_BUTTON_START)
	_bind_axis(&"ui_left", -1.0)
	_bind_axis(&"ui_right", 1.0)

func _bind_key(action: StringName, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func _bind_button(action: StringName, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func _bind_axis(action: StringName, direction: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = direction
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func _make_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(380, 170)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.08, 0.94)
	style.border_color = Color("8f7963")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	canvas.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	panel.add_child(stack)
	form_label = _label(stack, "METAMORPH", 20, Color("f1d3a3"))
	_label(stack, "VITALITY", 11, Color("c4b6bf"))
	health_bar = _bar(stack, Color("c64c59"))
	_label(stack, "SUPER POWER", 11, Color("c4b6bf"))
	super_bar = _bar(stack, Color("d9ac54"))
	status_label = _label(stack, "", 12, Color("c4b6bf"))
	ability_label = _label(stack, "", 12, Color("f1d3a3"))
	var help := Label.new()
	help.text = "MOVE A / D     JUMP SPACE     ATTACK J     MORPH K     SUPER L     RESTART R\nGAMEPAD: STICK / D-PAD     JUMP A     ATTACK X     MORPH Y     SUPER B     RESTART START"
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", Color("e8dcc9"))
	help.add_theme_color_override("font_shadow_color", Color.BLACK)
	help.add_theme_constant_override("shadow_offset_y", 2)
	help.position = Vector2(16, 200)
	canvas.add_child(help)

func _label(parent: Control, caption: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _bar(parent: Control, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(200, 13)
	var background := StyleBoxFlat.new()
	background.bg_color = Color("242936")
	background.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	parent.add_child(bar)
	return bar

func _draw() -> void:
	# Original procedural artwork: layers of night sky, mountains and ruins.
	draw_rect(Rect2(0, -150, WORLD_WIDTH, 850), Color("161827"))
	for band in range(24):
		var tint := Color("131525").lerp(Color("544052"), float(band) / 24.0)
		draw_rect(Rect2(0, -150 + band * 30, WORLD_WIDTH, 31), tint)
	for x in [280, 1210, 2160]:
		draw_circle(Vector2(x, 100), 56, Color("e5cbae"))
		draw_circle(Vector2(x + 15, 91), 52, Color("292539"))
	for i in range(120):
		var star_x: float = float((i * 1777) % WORLD_WIDTH)
		var star_y: float = float((i * 71) % 300) - 100.0
		draw_circle(Vector2(star_x, star_y), 1.0 + float(i % 3) * 0.35, Color(0.86, 0.8, 0.73, 0.48))
	for layer in range(3):
		var ridge := PackedVector2Array([Vector2(0, 560)])
		for i in range(31):
			var xx := float(i * 100)
			var yy := 295.0 + layer * 58.0 + sin(i * 1.76 + layer * 3) * 72 + cos(i * 0.7) * 31
			ridge.append(Vector2(xx, yy))
		ridge.append(Vector2(3000, 700))
		ridge.append(Vector2(0, 700))
		draw_colored_polygon(ridge, [Color("343044"), Color("292739"), Color("222334")][layer])
	for x in range(160, WORLD_WIDTH, 240):
		var tower_h := float(100 + (x * 13) % 150)
		var top := 530.0 - tower_h
		draw_rect(Rect2(x, top, 65, tower_h), Color("282c39"))
		for j in range(3):
			draw_rect(Rect2(x + j * 24, top - 14, 16, 14), Color("282c39"))
		draw_rect(Rect2(x + 25, top + 35, 14, 42), Color("151924"))
		draw_arc(Vector2(x + 32, top + 35), 7, PI, TAU, 10, Color("151924"), 14)
	for rect in PLATFORMS:
		draw_rect(rect, Color("262836"))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, minf(rect.size.y, 9.0))), Color("727079"))
		draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), Color("aaa28c"), 2)
		if rect.size.y > 60:
			for x in range(int(rect.position.x), int(rect.end.x), 64):
				draw_line(Vector2(x, rect.position.y + 12), Vector2(x + 20, rect.position.y + 75), Color("3c3c46"), 2)
	# Wayfinding and a distant shrine make the test area feel intentional.
	for marker in [Vector2(190, 520), Vector2(990, 520), Vector2(2510, 520)]:
		draw_rect(Rect2(marker - Vector2(3, 65), Vector2(6, 65)), Color("77604c"))
		draw_circle(marker - Vector2(0, 65), 22, Color(0.95, 0.57, 0.3, 0.10))
		draw_circle(marker - Vector2(0, 65), 9, Color("e0a156"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(96, 360), "THE HOLLOW KEEP", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("d2bd9e"))
	draw_string(font, Vector2(96, 384), "TRIAL GROUNDS  /  V0.1", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("a19a9e"))
	draw_string(font, Vector2(2410, 390), "THE ANCIENT SHRINE", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("d2bd9e"))
