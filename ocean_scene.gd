extends Node2D
const CHAPTER_COMPLETION_ART=preload("res://chapter_completion_art.gd")
const HUD_STYLE = preload("res://hud_style.gd")
## World III first vertical slice: swim through suspended water to climb the sky.
const LIME_BOMB_SCRIPT = preload("res://lime_bomb.gd")
const PLAYER_SCRIPT = preload("res://player.gd")
const LEVIATHAN_PICKUP = preload("res://leviathan_pickup.gd")
const OCEAN_ENEMY_SCRIPT = preload("res://ocean_enemy.gd")
const WORLD_SCRIPT = preload("res://ocean_world.gd")
const SKYWHALE_SCRIPT = preload("res://skywhale.gd")
const BOSS_UI_SCRIPT = preload("res://boss_presentation.gd")
const PROGRESS = preload("res://progress.gd")
const HEART_SCRIPT = preload("res://health_heart.gd")
const CONTROLS_MENU = preload("res://controls_menu.gd")
const STAGE_TOP := -4350.0
const STAGE_FLOOR := 530.0
const START := Vector2(620,482)
const CHECKPOINTS := [Vector2(620,482),Vector2(590,-840),Vector2(620,-1810),Vector2(590,-2650),Vector2(650,-3650)]
const LEDGES := [
    Rect2(0,530,1280,155),
    Rect2(310,175,260,18), Rect2(710,-75,280,18),
    Rect2(245,-425,260,18),Rect2(700,-720,265,18),
    Rect2(310,-1020,240,18),Rect2(640,-1310,305,18),
    Rect2(280,-1600,310,18),
    # New mid/upper ascent: climb and swim through another five chambers.
    Rect2(700,-1850,255,18),Rect2(275,-2100,255,18),
    Rect2(695,-2350,250,18),Rect2(275,-2610,245,18),
    Rect2(650,-2860,250,18),Rect2(680,-3100,245,18),
    Rect2(285,-3380,275,18),Rect2(665,-3670,270,18),
    Rect2(300,-3970,260,18),Rect2(555,-4260,395,20)
]
var lime_bomb: Control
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
var skywhale: Node2D
var skywhale_ui: Control
var _boss_intro_started: bool = false
var _boss_emerged: bool = false
var _boss_dead: bool = false
var _boss_victory_notice: float = 0.0
var _leviathan_saved: bool = false
var _unlock_notice: float = 0.0

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input()
    progress = PROGRESS.load_progress()
    _checkpoint_index = clampi(int(progress.get("ocean_checkpoint",0)),0,4)
    ocean_world = Node2D.new()
    ocean_world.set_script(WORLD_SCRIPT)
    ocean_world.name = "InvertedOcean"
    ocean_world.z_index = -8
    add_child(ocean_world)
    for platform in LEDGES:
        _make_platform(platform)
    # Paint only actual walkable stone silhouettes, with zero new physics.
    var ledge_art:=Node2D.new()
    ledge_art.set_script(preload("res://ocean_ruined_ledge_art.gd"))
    ledge_art.configure(LEDGES)
    add_child(ledge_art)
    _spawn_ocean_enemies()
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
    player.respawned.connect(_on_player_respawned)
    if bool(progress.get("parasite",false)):
        player.restore_parasite()
    player.restore_parasite_evolution(int(progress.get("parasite_xp",0)))
    if bool(progress.get("windup",false)):
        player.restore_windup()
    if bool(progress.get("leviathan",false)):
        player.restore_leviathan()
        _leviathan_saved = true
    else:
        var pearl := Node2D.new()
        pearl.name = "AbyssalPearl"
        pearl.set_script(LEVIATHAN_PICKUP)
        pearl.position = Vector2(690,-125)
        add_child(pearl)
    if bool(progress.get("spore",false)):
        player.restore_spore()
    if bool(progress.get("gravity",false)):
        player.restore_gravity()
    if bool(progress.get("ink",false)):
        player.restore_ink()
    if bool(progress.get("chrono",false)):
        player.restore_chrono()
    if bool(progress.get("mirror",false)):
        player.restore_mirror()
    if bool(progress.get("glutton",false)):
        player.restore_glutton()
    if bool(progress.get("bone",false)):
        player.restore_bone()
    if bool(progress.get("molten",false)):
        player.restore_molten()
    if bool(progress.get("chimera",false)):
        player.restore_chimera()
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
    camera.limit_top = -4520
    camera.limit_bottom = 685
    player.add_child(camera)
    camera.make_current()
    _make_hud()
    # A saved victory is permanent progression, not a reason to remove the
    # boss from repeat visits. Always stage the complete Skywhale encounter.
    _spawn_skywhale()
    var boss_layer := CanvasLayer.new()
    boss_layer.layer = 19
    add_child(boss_layer)
    skywhale_ui = Control.new()
    skywhale_ui.name = "SkywhalePresentation"
    skywhale_ui.set_script(BOSS_UI_SCRIPT)
    skywhale_ui.boss_title = "THE SKYWHALE"
    skywhale_ui.title_fill = Color("a3ebff")
    skywhale_ui.meter_fill = Color("6fd9f3")
    boss_layer.add_child(skywhale_ui)
    skywhale_ui.intro_finished.connect(_begin_skywhale_fight)
    var menu_layer := CanvasLayer.new()
    menu_layer.layer = 25
    add_child(menu_layer)
    _controls = Control.new()
    _controls.set_script(CONTROLS_MENU)
    menu_layer.add_child(_controls)
    _install_lime_bomb()

func _spawn_ocean_enemies() -> void:
    # Spaced vertically so the ascent contains real fights from start to
    # finish without trapping the player inside an unavoidable cluster.
    for spec in [
        [820.0,265.0,0],[380.0,0.0,1],
        [850.0,-380.0,2],[435.0,-600.0,0],
        [770.0,-920.0,1],[350.0,-1100.0,2],
        [830.0,-1340.0,0],[425.0,-1550.0,1],
        [850.0,-1780.0,2],[380.0,-3210.0,0],
        [770.0,-3420.0,1],[480.0,-3670.0,2],
        [390.0,-1870.0,0],[840.0,-2070.0,1],
        [340.0,-2260.0,2],[875.0,-2460.0,3],
        [440.0,-2700.0,0],[785.0,-2920.0,1],
        [925.0,105.0,3],[340.0,-780.0,3],
        [905.0,-1635.0,3],[385.0,-3510.0,3]
    ]:
        var foe := Node2D.new()
        foe.set_script(OCEAN_ENEMY_SCRIPT)
        foe.name = ["Razorfin","VoltJelly","Bonefish","Barracuda"][int(spec[2])]
        foe.kind = int(spec[2])
        foe.position = Vector2(float(spec[0]),float(spec[1]))
        add_child(foe)
        foe.defeated.connect(_on_ocean_enemy_defeated)

func _on_ocean_enemy_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"] = player.parasite_xp
        PROGRESS.save_progress(progress)

func _spawn_skywhale() -> void:
    skywhale = Node2D.new()
    skywhale.name = "Skywhale"
    skywhale.set_script(SKYWHALE_SCRIPT)
    add_child(skywhale)
    skywhale.emerged.connect(_on_skywhale_emerged)
    skywhale.defeated.connect(_on_skywhale_defeated)

func _on_skywhale_emerged() -> void:
    _boss_emerged = true
    skywhale_ui.start_intro()
    ocean_world.aurora_surge = 1.0

func _begin_skywhale_fight() -> void:
    player.transport_locked = false
    camera.position = Vector2(0,-80)
    if is_instance_valid(skywhale):
        skywhale.combat_enabled = true

func _on_skywhale_defeated(_xp: int) -> void:
    _boss_dead = true
    _boss_victory_notice = 5.0
    skywhale_ui.explode()
    ocean_world.aurora_surge = 0.0
    progress["skywhale_defeated"] = true
    PROGRESS.save_progress(progress)

func _install_lime_bomb() -> void:
    var lime_layer := CanvasLayer.new()
    lime_layer.layer = 14
    add_child(lime_layer)
    lime_bomb = Control.new()
    lime_bomb.name = "LimeBomb"
    lime_bomb.set_script(LIME_BOMB_SCRIPT)
    lime_layer.add_child(lime_bomb)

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
    CONTROLS_MENU.install_hero_shortcuts()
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

func _on_player_respawned() -> void:
    # Ocean revisits always spawn the Skywhale, even after a saved victory.
    # Recreating this scene resets breach, combat and arena state together.
    if _boss_intro_started and not _boss_dead and not _stage_complete:
        player.transport_locked=false
        get_tree().call_deferred("reload_current_scene")

func _process(_delta: float) -> void:
    lime_bomb.set_blocked(_boss_intro_started and not _boss_dead or _stage_complete)
    if _stage_complete:
        return
    _boss_victory_notice = maxf(0.0,_boss_victory_notice-_delta)
    _unlock_notice = maxf(0.0,_unlock_notice-_delta)
    if player.leviathan_unlocked and not _leviathan_saved:
        _leviathan_saved = true
        _unlock_notice = 5.0
        progress["leviathan"] = true
        PROGRESS.save_progress(progress)
    # Swimming is detected in world coordinates, without a collision area that
    # might alter combat. Ocean pockets are large enough for vertical travel.
    var submerged := false
    for rect in WORLD_SCRIPT.POCKETS:
        if rect.has_point(player.global_position):
            submerged = true
            break
    player.water_swimming = submerged
    # Just beneath the inverted ocean, the shadow grows and breaches from
    # the water into the foreground. A short locked cinematic guarantees
    # the emergence is visible rather than an offscreen surprise.
    if not _boss_dead and not _boss_intro_started and player.global_position.y < -3850.0:
        _boss_intro_started = true
        player.transport_locked = true
        player.velocity = Vector2.ZERO
        # Pull the camera toward the upper sea so the entire breaching
        # whale is framed in the viewport rather than above its edge.
        camera.position = Vector2(0,-355)
        ocean_world.aurora_surge = 1.0
        skywhale.start_breach()
    if _boss_emerged and is_instance_valid(skywhale):
        skywhale_ui.set_boss_health(skywhale.health,skywhale.MAX_HEALTH)
    # The maximum rise is an accomplishment, not an automatic scrolling wall.
    for i in range(1,CHECKPOINTS.size()):
        if _checkpoint_index<i and player.global_position.y <= CHECKPOINTS[i].y+65.0:
            _checkpoint_index = i
            if i>=3:
                player.activate_extended_checkpoint(CHECKPOINTS[i])
            else:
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
    if player.morph_lock_remaining>0:
        _ability_label.text = "HUMAN LAST STAND / SHIFT DODGE / %.0fs MORPH LOCK" % ceilf(player.morph_lock_remaining)
    elif player.form_name == "Human":
        _ability_label.text = "HUMAN / J CHAIN MORNING STAR / SHIFT DODGE / 1-9/0 HERO / K CYCLE"
    elif player.form_name == "Abyssal Leviathan":
        _ability_label.text = "ABYSSAL LEVIATHAN: FAST SWIM / L TSUNAMI DROP"
    elif submerged:
        _ability_label.text = "WATER POCKET: W / SPACE SWIM UP, S SWIM DOWN"
    else:
        _ability_label.text = "CLIMB THE RUINS TO REACH THE OCEAN ABOVE"
    if player.morph_lock_remaining<=0 and player.form_name!="Human":
        _ability_label.text=player.basic_attack_hint()
    _notice.text = "THE OCEAN ABOVE  /  T: TOYBOX  /  WATER POCKETS ENABLE SWIMMING"
    if _checkpoint_index>0:
        _notice.text += "  /  CHECKPOINT " + str(_checkpoint_index)
    var key_return := Input.is_key_pressed(KEY_T)
    if key_return and not _return_held:
        get_tree().call_deferred("change_scene_to_file","res://toybox.tscn")
    _return_held = key_return
    var reach_top: bool = player.global_position.y < STAGE_TOP+255.0
    var top_pressed := Input.is_key_pressed(KEY_E)
    if reach_top and _boss_dead:
        _notice.text = "YOU DEFEATED THE SKYWHALE / E TO FINISH WORLD III"
    elif not _boss_dead and _boss_intro_started:
        _notice.text = "THE SKYWHALE HAS BREACHED! / J ATTACK / L SUPER / DODGE WAVES"
    elif _boss_victory_notice>0.0:
        _notice.text = "THE SKYWHALE FALLS! / SWIM UPWARD TO FINISH WORLD III"
    elif _unlock_notice>0.0:
        _notice.text = "ABYSSAL LEVIATHAN UNLOCKED! PRESS K TO MORPH / L TSUNAMI DROP"
    if reach_top and _boss_dead and top_pressed and not _top_held:
        _show_end()
    _top_held = top_pressed

func _respawn() -> void:
    player._respawn_after_defeat()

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
    txt.text = "THE OCEAN ABOVE\n\nYOU REACHED THE INVERTED SEA\n\nTHE SKYWHALE HAS FALLEN\n\nWORLD IV: THE SPORE EMPIRE AWAITS\n\nENTER: WORLD IV / ESC: RETURN TO THE TOYBOX"
    var chapter_art:Control=CHAPTER_COMPLETION_ART.new()
    chapter_art.configure(2)
    _end_overlay.add_child(chapter_art)
    _end_overlay.add_child(txt)
    get_tree().paused = true

func _unhandled_key_input(event: InputEvent) -> void:
    if not _stage_complete or not event is InputEventKey:
        return
    if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        get_tree().paused = false
        var destination := "res://toybox.tscn" if event.keycode==KEY_ESCAPE else "res://spore.tscn"
        get_tree().call_deferred("change_scene_to_file",destination)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 8
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(14,14)
    panel.custom_minimum_size = Vector2(400,114)
    layer.add_child(panel)
    HUD_STYLE.apply_panel(panel)
    var row := HBoxContainer.new()
    panel.add_child(row)
    _health = Control.new()
    _health.set_script(HEART_SCRIPT)
    row.add_child(_health)
    var text := VBoxContainer.new()
    row.add_child(text)
    _form_label = Label.new()
    text.add_child(_form_label)
    HUD_STYLE.apply_form_label(_form_label)
    _super = ProgressBar.new()
    _super.custom_minimum_size = Vector2(250,11)
    text.add_child(_super)
    _ability_label = Label.new()
    text.add_child(_ability_label)
    HUD_STYLE.apply_ability_label(_ability_label)
    _notice = Label.new()
    _notice.position = Vector2(20,147)
    layer.add_child(_notice)
    HUD_STYLE.apply_status_label(_notice)
