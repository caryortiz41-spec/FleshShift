extends Node2D
## Self-contained World II prototype with familiar controls and a new earned morph.
const PLAYER_SCRIPT = preload("res://player.gd")
const ENEMY_SCRIPT = preload("res://toybox_enemy.gd")
const SCENERY_SCRIPT = preload("res://toybox_scenery.gd")
const PICKUP_SCRIPT = preload("res://toybox_pickup.gd")
const PROGRESS = preload("res://progress.gd")
const HEART = preload("res://health_heart.gd")
const CONTROLS_MENU = preload("res://controls_menu.gd")
const FLOOR_RECTS = SCENERY_SCRIPT.FLOOR_RECTS
var player: CharacterBody2D
var progress: Dictionary
var _back_requested := false
var _return_label: Label
var _form_label: Label
var _ability_label: Label
var _heart: Control
var _super_bar: ProgressBar
var _controls: Control
var _saved_windup := false
var _checkpoint := Vector2(130,480)

func _ready() -> void:
    # World II must also work when launched directly from the editor.
    _ensure_input_actions()
    progress = PROGRESS.load_progress()
    var scenery := Node2D.new()
    scenery.set_script(SCENERY_SCRIPT)
    scenery.z_index = -5
    add_child(scenery)
    for rect in FLOOR_RECTS:
        _make_platform(rect)
    player = CharacterBody2D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = _checkpoint
    player.add_to_group("player")
    var collision := CollisionShape2D.new()
    var box := RectangleShape2D.new()
    box.size = Vector2(28,48)
    collision.shape = box
    player.add_child(collision)
    add_child(player)
    player.set_checkpoint(_checkpoint)
    if bool(progress["parasite"]):
        player.restore_parasite()
    player.restore_parasite_evolution(int(progress["parasite_xp"]))
    if bool(progress["boss_defeated"]):
        player.apply_boss_reward()
    if bool(progress.get("windup",false)):
        player.restore_windup()
    else:
        var pickup := Node2D.new()
        pickup.set_script(PICKUP_SCRIPT)
        pickup.position = Vector2(830,475)
        add_child(pickup)
    for spec in [[420.0,1],[1030.0,0],[1390.0,1],[1910.0,0],[2300.0,1]]:
        var enemy := CharacterBody2D.new()
        enemy.set_script(ENEMY_SCRIPT)
        enemy.position = Vector2(spec[0],490)
        enemy.kind = int(spec[1])
        add_child(enemy)
        enemy.defeated.connect(_on_foe_defeated)
    var camera := Camera2D.new()
    camera.position = Vector2(0,-105)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    camera.limit_left = 0
    camera.limit_right = 2700
    camera.limit_top = -150
    camera.limit_bottom = 710
    player.add_child(camera)
    camera.make_current()
    _make_hud()
    var ui := CanvasLayer.new()
    ui.layer = 25
    add_child(ui)
    _controls = Control.new()
    _controls.set_script(CONTROLS_MENU)
    ui.add_child(_controls)

func _ensure_input_actions() -> void:
    for action in [&"morph", &"attack", &"super", &"pause", &"restart"]:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
    for entry in [
        [&"ui_left", KEY_A], [&"ui_right", KEY_D], [&"ui_up", KEY_SPACE],
        [&"ui_up", KEY_W], [&"attack", KEY_J], [&"morph", KEY_K],
        [&"super", KEY_L], [&"pause", KEY_ESCAPE], [&"restart", KEY_R]
    ]:
        var event := InputEventKey.new()
        event.physical_keycode = entry[1]
        if not InputMap.action_has_event(entry[0], event):
            InputMap.action_add_event(entry[0], event)
    CONTROLS_MENU.apply_saved_bindings()

func _make_platform(rect: Rect2) -> void:
    var body := StaticBody2D.new()
    body.position = rect.get_center()
    var shape := CollisionShape2D.new()
    var box := RectangleShape2D.new()
    box.size = rect.size
    shape.shape = box
    body.add_child(shape)
    add_child(body)

func _on_foe_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"] = player.parasite_xp
        PROGRESS.save_progress(progress)

func _process(_delta: float) -> void:
    if player.windup_unlocked and not _saved_windup:
        _saved_windup = true
        if not bool(progress.get("windup",false)):
            progress["windup"] = true
            PROGRESS.save_progress(progress)
    if Input.is_action_just_pressed("pause"):
        _controls.open_menu()
        return
    if Input.is_action_just_pressed("restart"):
        get_tree().reload_current_scene()
        return
    if player.global_position.y > 760:
        player.global_position = _checkpoint
        player.velocity = Vector2.ZERO
    _form_label.text = "WORLD II / " + player.form_name.to_upper()
    _super_bar.value = player.charge
    _heart.set_health(player.health,player.max_health)
    if player.form_name == "Wind-Up Warrior":
        _ability_label.text = "TOY TANTRUM - L SUPER / SPRING LEAP"
    else:
        _ability_label.text = "FIND THE GLOWING WIND-UP KEY"
    _return_label.text = "FORGOTTEN TOYBOX - PROTOTYPE / T TO RETURN TO LIVING WORLD"
    if Input.is_key_pressed(KEY_T) and not _back_requested:
        _back_requested = true
        get_tree().call_deferred("change_scene_to_file","res://main.tscn")

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(14,14)
    panel.custom_minimum_size = Vector2(370,118)
    layer.add_child(panel)
    var hbox := HBoxContainer.new()
    panel.add_child(hbox)
    _heart = Control.new()
    _heart.set_script(HEART)
    hbox.add_child(_heart)
    var text := VBoxContainer.new()
    hbox.add_child(text)
    _form_label = Label.new()
    text.add_child(_form_label)
    _super_bar = ProgressBar.new()
    _super_bar.custom_minimum_size = Vector2(240,11)
    text.add_child(_super_bar)
    _ability_label = Label.new()
    text.add_child(_ability_label)
    _return_label = Label.new()
    _return_label.position = Vector2(18,145)
    layer.add_child(_return_label)
