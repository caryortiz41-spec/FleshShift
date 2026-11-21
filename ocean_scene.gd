extends Node2D
## World III first vertical slice: swim through suspended water to climb the sky.
const PLAYER_SCRIPT = preload("res://player.gd")
const WORLD_SCRIPT = preload("res://ocean_world.gd")
const PROGRESS = preload("res://progress.gd")
const HEART_SCRIPT = preload("res://health_heart.gd")
const CONTROLS_MENU = preload("res://controls_menu.gd")
const STAGE_TOP := -3150.0
const STAGE_FLOOR := 530.0
const START := Vector2(620,482)
const CHECKPOINTS := [Vector2(620,482),Vector2(590,-840),Vector2(620,-1810)]
const LEDGES := [
    Rect2(0,530,1280,155),
    Rect2(310,175,260,18), Rect2(710,-75,280,18),
    Rect2(245,-425,260,18),Rect2(700,-720,265,18),
    Rect2(310,-1020,240,18),Rect2(640,-1310,305,18),
    Rect2(280,-1600,310,18),Rect2(680,-1900,245,18),
    Rect2(285,-2180,275,18),Rect2(665,-2470,270,18),
    Rect2(300,-2770,260,18),Rect2(555,-3060,395,20)
]
var player: CharacterBody2D
var ocean_world: Node2D
var camera: Camera2D
var progress: Dictionary
var _checkpoint_index: int = 0
var _notice: Label
var _form_label: Label
var _ability_label: Label
var _health: Control
var _super: ProgressBar
var _controls: Control
var _return_held: bool = false
var _stage_complete: bool = false
var _end_overlay: ColorRect
var _top_held: bool = false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input()
    progress = PROGRESS.load_progress()
    _checkpoint_index = clampi(int(progress.get("ocean_checkpoint",0)),0,2)
    ocean_world = Node2D.new()
    ocean_world.set_script(WORLD_SCRIPT)
    ocean_world.name = "InvertedOcean"
    ocean_world.z_index = -8
    add_child(ocean_world)
    for platform in LEDGES:
        _make_platform(platform)
    player = CharacterBody2D.new()
    player.set_script(PLAYER_SCRIPT)
    player.name = "Player"
    player.position = CHECKPOINTS[_checkpoint_index]
    var col := CollisionShape2D.new()
    var capsule := RectangleShape2D.new()
    capsule.size = Vector2(28,48)
    col.shape = capsule
    player.add_child(col)
    add_child(player)
    player.set_checkpoint(CHECKPOINTS[_checkpoint_index])
    if bool(progress.get("parasite",false)):
        player.restore_parasite()
    player.restore_parasite_evolution(int(progress.get("parasite_xp",0)))
    if bool(progress.get("windup",false)):
        player.restore_windup()
    if bool(progress.get("boss_defeated",false)):
        player.apply_boss_reward()
    if bool(progress.get("dollmaker_defeated",false)):
        player.apply_toybox_reward()
    camera = Camera2D.new()
    camera.position = Vector2(0,-80)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 6.5
    camera.limit_left = 0
    camera.limit_right = 1280
    camera.limit_top = -3320
    camera.limit_bottom = 685
    player.add_child(camera)
    camera.make_current()
    _make_hud()
    var menu_layer := CanvasLayer.new()
    menu_layer.layer = 25
    add_child(menu_layer)
    _controls = Control.new()
    _controls.set_script(CONTROLS_MENU)
    menu_layer.add_child(_controls)

func _setup_input() -> void:
    for action in [&"morph",&"attack",&"super",&"pause",&"restart"]:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
    for entry in [
        [&"ui_left",KEY_A],[&"ui_right",KEY_D],[&"ui_up",KEY_SPACE],
        [&"ui_up",KEY_W],[&"attack",KEY_J],[&"morph",KEY_K],
        [&"super",KEY_L],[&"pause",KEY_ESCAPE],[&"restart",KEY_R]
    ]:
        var event := InputEventKey.new()
        event.physical_keycode = entry[1]
        if not InputMap.action_has_event(entry[0],event):
            InputMap.action_add_event(entry[0],event)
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

func _process(_delta: float) -> void:
    if _stage_complete:
        return
    # Swimming is detected in world coordinates, without a collision area that
    # might alter combat. Ocean pockets are large enough for vertical travel.
    var submerged := false
    for rect in WORLD_SCRIPT.POCKETS:
        if rect.has_point(player.global_position):
            submerged = true
            break
    player.water_swimming = submerged
    # The maximum rise is an accomplishment, not an automatic scrolling wall.
    for i in range(1,CHECKPOINTS.size()):
        if _checkpoint_index<i and player.global_position.y <= CHECKPOINTS[i].y+65.0:
            _checkpoint_index = i
            player.set_checkpoint(CHECKPOINTS[i])
            progress["ocean_checkpoint"] = i
            PROGRESS.save_progress(progress)
    if player.global_position.y > STAGE_FLOOR+310.0:
        _respawn()
    if Input.is_action_just_pressed("pause"):
        _controls.open_menu()
        return
    if Input.is_action_just_pressed("restart"):
        get_tree().reload_current_scene()
        return
    _form_label.text = "WORLD III  /  " + player.form_name.to_upper()
    _health.set_health(player.health,player.max_health)
    _super.value = player.charge
    if submerged:
        _ability_label.text = "WATER POCKET: W / SPACE SWIM UP, S SWIM DOWN"
    else:
        _ability_label.text = "CLIMB THE RUINS TO REACH THE OCEAN ABOVE"
    _notice.text = "THE OCEAN ABOVE  /  T: TOYBOX  /  WATER POCKETS ENABLE SWIMMING"
    if _checkpoint_index>0:
        _notice.text += "  /  CHECKPOINT " + str(_checkpoint_index)
    var key_return := Input.is_key_pressed(KEY_T)
    if key_return and not _return_held:
        get_tree().call_deferred("change_scene_to_file","res://toybox.tscn")
    _return_held = key_return
    var reach_top: bool = player.global_position.y < STAGE_TOP+155.0
    var top_pressed := Input.is_key_pressed(KEY_E)
    if reach_top:
        _notice.text = "YOU HAVE REACHED THE INVERTED OCEAN / E TO FINISH THE VERTICAL PROTOTYPE"
    if reach_top and top_pressed and not _top_held:
        _show_end()
    _top_held = top_pressed

func _respawn() -> void:
    player.global_position = CHECKPOINTS[_checkpoint_index]
    player.velocity = Vector2.ZERO

func _show_end() -> void:
    _stage_complete = true
    player.transport_locked = true
    player.velocity = Vector2.ZERO
    var layer := CanvasLayer.new()
    layer.layer = 29
    layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(layer)
    _end_overlay = ColorRect.new()
    _end_overlay.color = Color(0.015,0.08,0.17,0.96)
    _end_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(_end_overlay)
    var txt := Label.new()
    txt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    txt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    txt.add_theme_font_size_override("font_size",30)
    txt.add_theme_color_override("font_color",Color("bdeeff"))
    txt.text = "THE OCEAN ABOVE\n\nYOU REACHED THE INVERTED SEA\n\nTHE SKYWHALE AWAITS...\n\nVERTICAL PROTOTYPE COMPLETE\n\nENTER / ESC: RETURN TO THE TOYBOX"
    _end_overlay.add_child(txt)
    get_tree().paused = true

func _unhandled_key_input(event: InputEvent) -> void:
    if not _stage_complete or not event is InputEventKey:
        return
    if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        get_tree().paused = false
        get_tree().call_deferred("change_scene_to_file","res://toybox.tscn")

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 8
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(14,14)
    panel.custom_minimum_size = Vector2(400,114)
    layer.add_child(panel)
    var row := HBoxContainer.new()
    panel.add_child(row)
    _health = Control.new()
    _health.set_script(HEART_SCRIPT)
    row.add_child(_health)
    var text := VBoxContainer.new()
    row.add_child(text)
    _form_label = Label.new()
    text.add_child(_form_label)
    _super = ProgressBar.new()
    _super.custom_minimum_size = Vector2(250,11)
    text.add_child(_super)
    _ability_label = Label.new()
    text.add_child(_ability_label)
    _notice = Label.new()
    _notice.position = Vector2(20,147)
    layer.add_child(_notice)
