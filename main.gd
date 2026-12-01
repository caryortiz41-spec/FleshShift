extends Node2D

const LIME_BOMB_SCRIPT = preload("res://lime_bomb.gd")
const PLAYER_SCRIPT = preload("res://player.gd")
const ENEMY_SCRIPT = preload("res://enemy.gd")
const VEIN_LAUNCHER_SCRIPT = preload("res://living_vein_launcher.gd")
const BOSS_SCRIPT = preload("res://boss.gd")
const BOSS_PRESENTATION_SCRIPT = preload("res://boss_presentation.gd")
const WORLD_EXIT_SCRIPT = preload("res://world_exit.gd")
const WORLD_COMPLETE_SCRIPT = preload("res://world_complete.gd")
const BIO_HAZARD_SCRIPT = preload("res://bio_hazard.gd")
const LIVING_WORLD_SCRIPT = preload("res://living_world.gd")
const PARASITE_PICKUP_SCRIPT = preload("res://parasite_pickup.gd")
const PROGRESS = preload("res://progress.gd")
const HEALTH_HEART_SCRIPT = preload("res://health_heart.gd")
const CONTROLS_MENU_SCRIPT = preload("res://controls_menu.gd")
const CHECKPOINT_POSITIONS = [Vector2(100, 490), Vector2(1000, 490), Vector2(2110, 325), Vector2(3520,490), Vector2(4090,490)]
const WORLD_WIDTH = 4380
const PLATFORMS = [
	Rect2(0, 530, 575, 140), Rect2(655, 530, 690, 140),
	Rect2(1435, 530, 1445, 140),
	Rect2(2860,530,490,140),Rect2(3455,530,470,140),Rect2(4030,530,350,140),
	Rect2(3260,411,200,18),Rect2(3690,367,210,18),Rect2(3990,417,200,18),
	Rect2(330, 425, 145, 18), Rect2(550, 365, 170, 18),
	Rect2(800, 415, 190, 18), Rect2(1080, 320, 185, 18),
	Rect2(1285, 425, 195, 18), Rect2(1550, 340, 190, 18),
	Rect2(1810, 260, 200, 18), Rect2(2070, 365, 180, 18),
	Rect2(2375, 440, 230, 18)
]

var lime_bomb: Control
var player: CharacterBody2D
var form_label: Label
var health_heart: Control
var controls_menu: Control
var scenery: Node2D
var super_bar: ProgressBar
var status_label: Label
var ability_label: Label
var progress: Dictionary = {}
var _last_checkpoint: int = 0
var _had_boss: bool = false
var _save_notice: float = 0.0
var _checkpoint_notice: float = 0.0
var _evolution_notice: float = 0.0
var evolution_banner: Label
var boss_presentation: Control
var _boss_intro_started: bool = false
var _heart_entrance_impact := 0.0
var _heart_entrance_clock := 0.0
var _heart_entrance_impacted := false
var _previous_parasite_stage: int = 1
var _last_ambient_form: String = ""
var world_exit: Node2D
var world_complete_screen: Control
var _exit_key_held: bool = false
var _world_screen_open: bool = false
var _transporting: bool = false
var _transport_clock: float = 0.0
var _transport_origin: Vector2 = Vector2.ZERO
const TRANSPORT_DURATION := 2.25

func _ready() -> void:
	progress = PROGRESS.load_progress()
	_last_checkpoint = int(progress["checkpoint"])
	scenery = Node2D.new()
	scenery.name = "LivingWorld"
	scenery.set_script(LIVING_WORLD_SCRIPT)
	scenery.z_index = -5
	add_child(scenery)
	scenery.call("set_active_checkpoint", _last_checkpoint)
	_register_controls()
	CONTROLS_MENU_SCRIPT.install_hero_shortcuts()
	CONTROLS_MENU_SCRIPT.apply_saved_bindings()
	for platform in PLATFORMS:
		_make_platform(platform)
	# Surface paint tracks the exact physical platforms, including the
	# expanded late corridors, while remaining behind entities and attacks.
	var living_finish:=Node2D.new()
	living_finish.set_script(preload("res://living_platform_finish.gd"))
	living_finish.configure(PLATFORMS)
	add_child(living_finish)
	var extension_art:=Node2D.new()
	extension_art.name="ExpandedTraversalScenery"
	extension_art.set_script(preload("res://extended_corridor_art.gd"))
	extension_art.position=Vector2(2880,0)
	extension_art.region_color=Color("e5a1a5")
	extension_art.biome="living"
	extension_art.span=1500.0
	extension_art.gap_lefts=[470.0,1045.0]
	extension_art.gap_widths=[105.0,105.0]
	extension_art.z_index=-4
	add_child(extension_art)
	# World-wide low-z lighting/architectural layer is fully cosmetic.
	var living_lighting:=Node2D.new()
	living_lighting.set_script(preload("res://living_cinematic_lighting.gd"))
	add_child(living_lighting)
	var hazard_0:Node2D=Node2D.new()
	hazard_0.set_script(preload("res://extended_encounter_hazard.gd"))
	hazard_0.style=0
	hazard_0.position=Vector2(2950,530)
	hazard_0.name="ExtendedHazard1"
	add_child(hazard_0)
	var hazard_1:Node2D=Node2D.new()
	hazard_1.set_script(preload("res://extended_encounter_hazard.gd"))
	hazard_1.style=4
	hazard_1.position=Vector2(3690,530)
	hazard_1.name="ExtendedHazard2"
	add_child(hazard_1)
	_spawn_player()
	player.respawned.connect(_on_player_respawned)
	player.position = CHECKPOINT_POSITIONS[_last_checkpoint]
	player.call("set_checkpoint", CHECKPOINT_POSITIONS[_last_checkpoint])
	if bool(progress["parasite"]):
		player.call("restore_parasite")
	if bool(progress.get("windup", false)):
		player.call("restore_windup")
	if bool(progress.get("leviathan", false)):
		player.call("restore_leviathan")
	if bool(progress.get("spore", false)):
		player.call("restore_spore")
	if bool(progress.get("gravity",false)):
		player.call("restore_gravity")
	if bool(progress.get("ink",false)):
		player.call("restore_ink")
	if bool(progress.get("chrono",false)):
		player.call("restore_chrono")
	if bool(progress.get("mirror",false)):
		player.call("restore_mirror")
	if bool(progress.get("glutton",false)):
		player.call("restore_glutton")
	if bool(progress.get("bone",false)):
		player.call("restore_bone")
	if bool(progress.get("molten",false)):
		player.call("restore_molten")
	if bool(progress.get("chimera",false)):
		player.call("restore_chimera")
	player.call("restore_parasite_evolution", int(progress.get("parasite_xp", 0)))
	_previous_parasite_stage = int(player.get("parasite_stage"))
	if bool(progress["boss_defeated"]):
		player.call("apply_boss_reward")
	if bool(progress.get("dollmaker_defeated",false)):
		player.call("apply_toybox_reward")
	for x in [460.0, 870.0, 1110.0, 1590.0, 1890.0, 2240.0, 2620.0]:
		_spawn_enemy(Vector2(x, 490), 0)
	# Unique silhouettes and tactics: leap attacks and stationary spore bursts.
	for x in [735.0, 1720.0, 2430.0]:
		_spawn_enemy(Vector2(x, 490), 1)
	for x in [1230.0, 2020.0]:
		_spawn_enemy(Vector2(x, 490), 2)
	# Stationary organic artillery fires three separated heartbeat pulses.
	# Their aim locks during a visible red warning, so jumping/dodging works.
	for x in [270.0, 1495.0, 2130.0]:
		var launcher := Node2D.new()
		launcher.name = "VeinLauncher"
		launcher.set_script(VEIN_LAUNCHER_SCRIPT)
		launcher.position = Vector2(x, 527)
		add_child(launcher)
		launcher.defeated.connect(_on_enemy_defeated)
	# The pools pulse red before they become corrosive.
	for x in [770.0, 1640.0, 2280.0]:
		_spawn_bio_hazard(Vector2(x, 526))
	for x in [3050.0,3275.0,3560.0,3830.0,4090.0]:
		_spawn_enemy(Vector2(x,490),int(x/100)%3)
	for x in [3320.0,3890.0]:
		_spawn_bio_hazard(Vector2(x,526))
	if not bool(progress["boss_defeated"]):
		_spawn_boss(Vector2(4225, 467))
		_had_boss = true
	if not bool(progress["parasite"]):
		_spawn_parasite_pickup(Vector2(1170, 275))
	world_exit = Node2D.new()
	world_exit.name = "LivingWorldExit"
	world_exit.set_script(WORLD_EXIT_SCRIPT)
	world_exit.position = Vector2(4310, 526)
	world_exit.enabled = bool(progress["boss_defeated"]) and not _had_boss
	add_child(world_exit)
	_make_hud()
	var ui := CanvasLayer.new()
	ui.layer = 25
	add_child(ui)
	controls_menu = Control.new()
	controls_menu.set_script(CONTROLS_MENU_SCRIPT)
	ui.add_child(controls_menu)
	_install_lime_bomb()
	# The evolution reveal sits above play but below the pause menu.
	var reveal_layer := CanvasLayer.new()
	reveal_layer.layer = 15
	add_child(reveal_layer)
	evolution_banner = Label.new()
	evolution_banner.position = Vector2(260, 210)
	evolution_banner.size = Vector2(650, 175)
	evolution_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	evolution_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	evolution_banner.add_theme_font_size_override("font_size", 43)
	evolution_banner.add_theme_color_override("font_color", Color("e5ff8d"))
	evolution_banner.add_theme_color_override("font_shadow_color", Color("0c1710"))
	evolution_banner.add_theme_constant_override("shadow_offset_x", 4)
	evolution_banner.add_theme_constant_override("shadow_offset_y", 5)
	evolution_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reveal_layer.add_child(evolution_banner)
	evolution_banner.visible = false
	var boss_layer := CanvasLayer.new()
	boss_layer.layer = 19
	add_child(boss_layer)
	boss_presentation = Control.new()
	boss_presentation.name = "BossPresentation"
	boss_presentation.set_script(BOSS_PRESENTATION_SCRIPT)
	boss_layer.add_child(boss_presentation)
	boss_presentation.intro_finished.connect(_begin_boss_fight)
	var chapter_layer := CanvasLayer.new()
	chapter_layer.layer = 30
	add_child(chapter_layer)
	world_complete_screen = Control.new()
	world_complete_screen.name = "WorldComplete"
	world_complete_screen.set_script(WORLD_COMPLETE_SCRIPT)
	chapter_layer.add_child(world_complete_screen)
	world_complete_screen.closed.connect(_close_world_complete)
	world_complete_screen.visible = false

func _install_lime_bomb() -> void:
	var lime_layer := CanvasLayer.new()
	lime_layer.layer = 14
	add_child(lime_layer)
	lime_bomb = Control.new()
	lime_bomb.name = "LimeBomb"
	lime_bomb.set_script(LIME_BOMB_SCRIPT)
	lime_layer.add_child(lime_bomb)

func _begin_portal_transport() -> void:
	if _transporting or _world_screen_open or _had_boss or not bool(progress["boss_defeated"]):
		return
	_transporting = true
	_transport_clock = 0.0
	_transport_origin = player.global_position
	player.transport_locked = true
	player.velocity = Vector2.ZERO
	world_exit.set_transport(true, 0.0)

func _update_portal_transport(delta: float) -> void:
	if not _transporting:
		return
	_transport_clock += delta
	var amount := clampf(_transport_clock / TRANSPORT_DURATION, 0.0, 1.0)
	var lift := amount * amount * (3.0 - 2.0 * amount)
	var portal_x := world_exit.global_position.x
	player.global_position = Vector2(lerpf(_transport_origin.x, portal_x, minf(1.0, lift * 3.0)), lerpf(_transport_origin.y, world_exit.global_position.y - 510.0, lift))
	player.modulate.a = 1.0 - clampf((amount - 0.65) / 0.35, 0.0, 1.0)
	world_exit.set_transport(true, amount)
	if amount >= 1.0:
		_transporting = false
		world_exit.set_transport(false)
		player.global_position = Vector2(portal_x - 78.0, 490.0)
		player.modulate.a = 1.0
		_open_world_complete()

func _open_world_complete() -> void:
	if _world_screen_open or not bool(progress["boss_defeated"]) or _had_boss:
		return
	_world_screen_open = true
	if not bool(progress.get("world_complete", false)):
		progress["world_complete"] = true
		_save_game()
	world_complete_screen.visible = true
	get_tree().paused = true

func _close_world_complete() -> void:
	if not _world_screen_open:
		return
	_world_screen_open = false
	world_complete_screen.visible = false
	get_tree().paused = false
	player.transport_locked = false
	if bool(progress.get("world_complete", false)):
		get_tree().change_scene_to_file("res://toybox.tscn")

func _on_heart_entrance_finished() -> void:
	if _had_boss:
		boss_presentation.start_intro()

func _begin_boss_fight() -> void:
	var boss := get_tree().get_first_node_in_group("boss")
	if is_instance_valid(boss) and boss.entrance_complete:
		boss.encounter_active = true

func _on_player_respawned() -> void:
	# Corridor deaths remain instant. A failed boss attempt must start fresh.
	if not _had_boss or not _boss_intro_started or _world_screen_open or _transporting:
		return
	if bool(progress.get("boss_defeated",false)):
		# Replay fights are temporary; reloading would remove the boss because
		# the permanent victory flag is already saved. Recreate it locally.
		var old_boss:Node=get_tree().get_first_node_in_group("boss")
		if is_instance_valid(old_boss):
			old_boss.queue_free()
		_spawn_boss(Vector2(4225,467))
		_boss_intro_started=false
		_heart_entrance_clock=0.0
		_heart_entrance_impact=0.0
		_heart_entrance_impacted=false
		boss_presentation.reset_presentation()
	else:
		get_tree().call_deferred("reload_current_scene")

func _process(delta: float) -> void:
	lime_bomb.set_blocked(_boss_intro_started and get_tree().get_nodes_in_group("boss").size() > 0 or _transporting or _world_screen_open)
	_update_portal_transport(delta)
	_save_notice = maxf(0.0, _save_notice - delta)
	_checkpoint_notice = maxf(0.0, _checkpoint_notice - delta)
	_evolution_notice = maxf(0.0, _evolution_notice - delta)
	evolution_banner.visible = _evolution_notice > 0.0
	if evolution_banner.visible:
		evolution_banner.text = "PARASITE EVOLUTION
%s UNLEASHED" % player.call("parasite_stage_name")
		evolution_banner.modulate.a = minf(1.0, _evolution_notice * 1.6)
	if Input.is_action_just_pressed("pause"):
		controls_menu.call("open_menu")
		return
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return
	_update_progress()
	world_exit.enabled = bool(progress["boss_defeated"]) and not _had_boss
	var near_exit: bool = player.global_position.distance_to(Vector2(4310, 485)) < 115.0
	var exit_pressed: bool = Input.is_key_pressed(KEY_E)
	if world_exit.enabled and near_exit and exit_pressed and not _exit_key_held:
		_begin_portal_transport()
	_exit_key_held = exit_pressed
	if not _transporting and bool(progress["boss_defeated"]) and not _had_boss and player.global_position.x >= 4150.0 and Input.is_key_pressed(KEY_B):
		_replay_boss()
	var boss := get_tree().get_first_node_in_group("boss")
	if is_instance_valid(boss) and not _boss_intro_started and player.global_position.x >= 4150.0:
		_boss_intro_started = true
		_heart_entrance_impacted=false
		scenery.begin_heart_regent_entrance()
		boss.begin_entrance()
	if is_instance_valid(boss) and _boss_intro_started:
		if boss.entrance_playing:
			_heart_entrance_clock=boss.entrance_elapsed
			if not _heart_entrance_impacted and _heart_entrance_clock>=2.7:
				_heart_entrance_impacted=true
				_heart_entrance_impact=1.1
		boss_presentation.set_boss_health(float(boss.health), float(boss.max_health))
	_heart_entrance_impact=maxf(0.0,_heart_entrance_impact-delta)
	if _boss_intro_started and is_instance_valid(boss) and boss.entrance_playing:
		status_label.text="THE LIVING WORLD IS AWAKENING... ITS HEART IS RISING!"
	queue_redraw()
	var form: String = str(player.get("form_name"))
	if _last_ambient_form != "" and form != _last_ambient_form:
		scenery.react_to_morph()
	_last_ambient_form=form
	# Nearby heart tissue throbs harder as the Regent's arena approaches.
	var presence: float=clampf((player.global_position.x-2050.0)/660.0,0.0,1.0)
	scenery.set_boss_presence(presence)
	scenery.set_boss_intro_intensity(
		1.0 if is_instance_valid(boss) and boss.entrance_playing else 0.0)
	var energy: float = float(player.get("charge"))
	var hp: float = float(player.get("health"))
	form_label.text = "FLESHSHIFT      /      " + form.to_upper()
	ability_label.text=player.basic_attack_hint()
	health_heart.call("set_health", hp, float(player.get("max_health")))
	super_bar.value = energy
	var remaining: int = get_tree().get_nodes_in_group("enemy").size()
	if bool(progress["boss_defeated"]) and not _had_boss:
		status_label.text = "WORLD EXIT OPEN! Far right: E to enter  /  B to replay boss"
	elif remaining == 0:
		status_label.text = "ARENA CLEARED"
	elif bool(player.get("parasite_unlocked")) and form == "Parasite" and player.global_position.x < 4150.0:
		status_label.text = "PARASITE UNLOCKED  /  Press L for HEARTQUAKE"
	elif get_tree().get_nodes_in_group("boss").size() > 0 and player.global_position.x > 4150.0:
		var enraged: bool = int(boss.get("phase")) == 2
		status_label.text = "HEART REGENT PHASE II: Dodge red slam and wide PINK pulse!" if enraged else "HEART REGENT: J attack / L super; dodge RED ring. Enrages at half health."
	else:
		var progress_text: String = "SUPER READY" if energy >= 100.0 else "Super recharging..."
		if form == "Human":
			progress_text = "No super in human form"
		status_label.text = "%d foes remain  /  %s  /  CHECKPOINT %d" % [remaining, progress_text, _last_checkpoint + 1]

	if player.morph_lock_remaining>0:
		status_label.text = "MORPH BREAK! HUMAN LAST STAND / SHIFT DODGE / %.0fs TO REMORPH" % ceilf(player.morph_lock_remaining)
	elif _transporting:
		status_label.text = "ASCENDING THROUGH THE WORLD GATE..."
	elif _evolution_notice > 0.0:
		status_label.text = "PARASITE EVOLVED: %s! Stronger tendrils and Heartquake." % player.call("parasite_stage_name")
	elif _checkpoint_notice > 0.0:
		status_label.text = "CHECKPOINT ACTIVATED! Respawn point saved."
	elif _save_notice > 0.0:
		status_label.text += "   /   SAVED"

func _update_progress() -> void:
	if bool(player.get("parasite_unlocked")) and not bool(progress["parasite"]):
		progress["parasite"] = true
		_save_game()
	for i in range(_last_checkpoint + 1, CHECKPOINT_POSITIONS.size()):
		# Advance through the stage, but do not award skips from loaded positions.
		if player.global_position.x >= CHECKPOINT_POSITIONS[i].x:
			_last_checkpoint = i
			progress["checkpoint"] = i
			if i>=3:
				player.call("activate_extended_checkpoint", CHECKPOINT_POSITIONS[i])
			else:
				player.call("set_checkpoint", CHECKPOINT_POSITIONS[i])
			scenery.call("set_active_checkpoint", i)
			_checkpoint_notice = 2.5
			_save_game()
	if _had_boss and get_tree().get_nodes_in_group("boss").is_empty():
		_had_boss = false
		boss_presentation.explode()
		progress["boss_defeated"] = true
		player.call("apply_boss_reward")
		_save_game()

func _save_game() -> void:
	var error: Error = PROGRESS.save_progress(progress)
	if error != OK:
		push_warning("Fleshshift save failed: " + error_string(error))
	else:
		_save_notice = 2.0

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

func _spawn_enemy(pos: Vector2, enemy_kind: int = 0) -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(ENEMY_SCRIPT)
	enemy.kind = enemy_kind
	enemy.position = pos
	enemy.add_to_group("enemy")
	add_child(enemy)
	enemy.defeated.connect(_on_enemy_defeated)

func _spawn_bio_hazard(pos: Vector2) -> void:
	var hazard := Node2D.new()
	hazard.set_script(BIO_HAZARD_SCRIPT)
	hazard.position = pos
	add_child(hazard)

func _spawn_parasite_pickup(pos: Vector2) -> void:
	var pickup := Node2D.new()
	pickup.name = "ParasiteMutation"
	pickup.set_script(PARASITE_PICKUP_SCRIPT)
	pickup.position = pos
	add_child(pickup)

func _spawn_boss(pos: Vector2) -> void:
	var boss := CharacterBody2D.new()
	boss.name = "HeartRegent"
	boss.set_script(BOSS_SCRIPT)
	boss.position = pos
	add_child(boss)
	boss.defeated.connect(_on_enemy_defeated)
	boss.entrance_finished.connect(_on_heart_entrance_finished)

func _replay_boss() -> void:
	# Replay is temporary: the original permanent victory reward stays saved.
	if _had_boss or not bool(progress["boss_defeated"]):
		return
	_spawn_boss(Vector2(4225, 467))
	_had_boss = true
	_boss_intro_started = false
	_heart_entrance_clock=0.0
	_heart_entrance_impact=0.0
	_heart_entrance_impacted=false
	boss_presentation.reset_presentation()

func _on_enemy_defeated(xp: int) -> void:
	if not bool(player.get("parasite_unlocked")):
		return
	player.call("add_mutation_xp", xp)
	player.call("on_enemy_defeated")
	var new_stage: int = int(player.get("parasite_stage"))
	if new_stage > _previous_parasite_stage:
		_evolution_notice = 3.0
	_previous_parasite_stage = new_stage
	progress["parasite_xp"] = int(player.get("parasite_xp"))
	_save_game()

func _register_controls() -> void:
	for action in [&"attack", &"morph", &"super", &"restart", &"pause"]:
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
	_bind_key(&"pause", KEY_ESCAPE)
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
	panel.position = Vector2(14, 14)
	panel.custom_minimum_size = Vector2(300, 116)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.08, 0.90)
	style.border_color = Color("8f7963")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	canvas.add_child(panel)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	panel.add_child(layout)
	health_heart = Control.new()
	health_heart.set_script(HEALTH_HEART_SCRIPT)
	layout.add_child(health_heart)
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(184, 0)
	info.add_theme_constant_override("separation", 4)
	layout.add_child(info)
	form_label = _label(info, "FLESHSHIFT", 16, Color("f1d3a3"))
	_label(info, "SUPER ENERGY", 10, Color("c4b6bf"))
	super_bar = _bar(info, Color("d9ac54"))
	super_bar.custom_minimum_size = Vector2(170, 10)
	ability_label = _label(info, "", 11, Color("f1d3a3"))
	ability_label.custom_minimum_size = Vector2(184, 28)
	ability_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Messages appear below the compact HUD instead of widening the health panel.
	status_label = Label.new()
	status_label.position = Vector2(16, 140)
	status_label.custom_minimum_size = Vector2(510, 24)
	status_label.size = Vector2(510, 70)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", Color("ffe6c9"))
	status_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	canvas.add_child(status_label)
	var help := Label.new()
	help.text = "A/D MOVE   SPACE JUMP   J ATTACK   1-9/0 HERO   K CYCLE   L SUPER   R RESTART   ESC CONTROLS"
	help.add_theme_font_size_override("font_size", 11)
	help.add_theme_color_override("font_color", Color("e8dcc9"))
	help.add_theme_color_override("font_shadow_color", Color.BLACK)
	help.position = Vector2(16, 213)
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
	var boss := get_tree().get_first_node_in_group("boss")
	if _boss_intro_started and is_instance_valid(boss) and boss.entrance_playing:
		var t: float=boss.entrance_elapsed/boss.ENTRANCE_DURATION
		var growth: float=clampf((t-.07)/.72,0,1)
		for i in range(17):
			var x: float=2530+float(i)*27
			var sway: float=sin(_heart_entrance_clock*12+i)*12
			var rise: float=growth*(65+float(i%5)*28)
			draw_line(Vector2(x,532),Vector2(x+sway,532-rise),
				Color(.91,.32,.48,.52*(1-t*.25)),5+float(i%3),true)
		for i in range(60):
			var x: float=2510+fposmod(float(i)*47.0,400)
			var y: float=500-fposmod(float(i)*37.0+t*430,265)
			draw_circle(Vector2(x,y),2.0+float(i%4),
				Color(.98,.37,.54,.43*(1-t*.5)))
		for ring in range(3):
			draw_arc(Vector2(4225,530),80+float(ring)*45+t*165,PI,TAU,48,
				Color(.98,.37,.48,.55*(1-t)),4.0,true)
	if _heart_entrance_impact>0:
		var power: float=_heart_entrance_impact/1.1
		for ring in range(4):
			draw_arc(Vector2(4225,525),90+float(ring)*60+(1-power)*210,
				PI,TAU,52,Color(1,.52,.66,.66*power),5,true)
