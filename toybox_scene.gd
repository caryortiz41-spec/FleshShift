extends Node2D
const CHAPTER_COMPLETION_ART=preload("res://chapter_completion_art.gd")
const HUD_STYLE = preload("res://hud_style.gd")
## Self-contained World II prototype with familiar controls and a new earned morph.
const LIME_BOMB_SCRIPT = preload("res://lime_bomb.gd")
const PLAYER_SCRIPT = preload("res://player.gd")
const ENEMY_SCRIPT = preload("res://toybox_enemy.gd")
const MARBLE_SHOOTER_SCRIPT = preload("res://toybox_shooter.gd")
const SCENERY_SCRIPT = preload("res://toybox_scenery.gd")
const PICKUP_SCRIPT = preload("res://toybox_pickup.gd")
const EXIT_SCRIPT = preload("res://toybox_exit.gd")
const DOLLMAKER_SCRIPT = preload("res://dollmaker.gd")
const BOSS_UI_SCRIPT = preload("res://boss_presentation.gd")
const PROGRESS = preload("res://progress.gd")
const HEART = preload("res://health_heart.gd")
const CONTROLS_MENU = preload("res://controls_menu.gd")
const FLOOR_RECTS = SCENERY_SCRIPT.FLOOR_RECTS
var lime_bomb: Control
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
var clockwork_gate: Node2D
var dollmaker: CharacterBody2D
var boss_ui: Control
var _boss_intro: bool = false
var _doll_entrance_clock := 0.0
var _doll_landing_glow := 0.0
var _doll_landing_done := false
var _boss_in_fight: bool = false
var _boss_replay: bool = false
var _boss_replay_pressed: bool = false
var _dollmaker_victory_notice: float = 0.0
var _gate_key_held: bool = false
var _gate_transporting: bool = false
var _gate_clock: float = 0.0
var _gate_origin: Vector2
var _preview_overlay: ColorRect
const TOYBOX_CHECKPOINTS=[Vector2(130,480),Vector2(2950,490),Vector2(3570,490)]
const TOYBOX_CHECKPOINT_VISUAL=preload("res://gravity_checkpoint.gd")
var _checkpoint_index:int=0
var _new_checkpoint_markers:Array[Node2D]=[]
const GATE_DURATION := 1.85

func _ready() -> void:
    # World II must also work when launched directly from the editor.
    _ensure_input_actions()
    process_mode = Node.PROCESS_MODE_ALWAYS
    progress = PROGRESS.load_progress()
    _checkpoint_index=clampi(int(progress.get("toybox_checkpoint",0)),0,2)
    _checkpoint=TOYBOX_CHECKPOINTS[_checkpoint_index]
    var scenery := Node2D.new()
    scenery.set_script(SCENERY_SCRIPT)
    scenery.z_index = -5
    add_child(scenery)
    for rect in FLOOR_RECTS:
        _make_platform(rect)
    var patchwork:=Node2D.new()
    patchwork.set_script(preload("res://toybox_patchwork_finish.gd"))
    patchwork.configure(FLOOR_RECTS)
    add_child(patchwork)
    var extension_art:=Node2D.new()
    extension_art.name="ExpandedTraversalScenery"
    extension_art.set_script(preload("res://extended_corridor_art.gd"))
    extension_art.position=Vector2(2700,0)
    extension_art.region_color=Color("dfb0c8")
    extension_art.biome="toybox"
    extension_art.span=1500.0
    extension_art.gap_lefts=[535.0,1065.0]
    extension_art.gap_widths=[110.0,110.0]
    extension_art.z_index=-6
    add_child(extension_art)
    var armored_0:CharacterBody2D=CharacterBody2D.new()
    armored_0.set_script(preload("res://armored_reliquary.gd"))
    armored_0.position=Vector2(3190,487)
    armored_0.facing=-1.0
    armored_0.name="IronReliquary1"
    add_child(armored_0)
    armored_0.defeated.connect(_on_foe_defeated)
    var armored_1:CharacterBody2D=CharacterBody2D.new()
    armored_1.set_script(preload("res://armored_reliquary.gd"))
    armored_1.position=Vector2(3690,487)
    armored_1.facing=1.0
    armored_1.name="IronReliquary2"
    add_child(armored_1)
    armored_1.defeated.connect(_on_foe_defeated)
    var hazard_0:Node2D=Node2D.new()
    hazard_0.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_0.style=1
    hazard_0.position=Vector2(2755,530)
    hazard_0.name="ExtendedHazard1"
    add_child(hazard_0)
    var hazard_1:Node2D=Node2D.new()
    hazard_1.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_1.style=5
    hazard_1.position=Vector2(3455,530)
    hazard_1.name="ExtendedHazard2"
    add_child(hazard_1)
    for i in range(1,TOYBOX_CHECKPOINTS.size()):
        var marker:=Node2D.new()
        marker.set_script(TOYBOX_CHECKPOINT_VISUAL)
        marker.position=TOYBOX_CHECKPOINTS[i]+Vector2(0,23)
        marker.biome=0
        marker.activated=i<=_checkpoint_index
        marker.name="ToyboxCheckpoint%d" % i
        add_child(marker)
        _new_checkpoint_markers.append(marker)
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
    player.respawned.connect(_on_player_respawned)
    if bool(progress["parasite"]):
        player.restore_parasite()
    player.restore_parasite_evolution(int(progress["parasite_xp"]))
    if bool(progress["boss_defeated"]):
        player.apply_boss_reward()
    if bool(progress.get("dollmaker_defeated",false)):
        player.apply_toybox_reward()
    if bool(progress.get("leviathan",false)):
        player.restore_leviathan()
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
    # Distinct Toybox ranged enemies, safely spaced between melee encounters.
    # Their cursed marbles arc and ricochet off platforms rather than tracking.
    for spawn_x in [590.0,1645.0,1995.0]:
        var shooter := Node2D.new()
        shooter.set_script(MARBLE_SHOOTER_SCRIPT)
        shooter.position=Vector2(spawn_x,528)
        shooter.name="HauntedMarbleLauncher"
        add_child(shooter)
        shooter.defeated.connect(_on_foe_defeated)
    for x in [2870.0,3070.0,3490.0,3710.0,3920.0]:
        var foe:=CharacterBody2D.new()
        foe.set_script(ENEMY_SCRIPT)
        foe.position=Vector2(x,490)
        foe.kind=int(x/100)%2
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)
    for x in [3190.0,3620.0]:
        var shooter:=Node2D.new()
        shooter.set_script(MARBLE_SHOOTER_SCRIPT)
        shooter.position=Vector2(x,528)
        add_child(shooter)
        shooter.defeated.connect(_on_foe_defeated)
    if not bool(progress.get("dollmaker_defeated", false)):
        _spawn_dollmaker()
    clockwork_gate = Node2D.new()
    clockwork_gate.name = "ClockworkGate"
    clockwork_gate.set_script(EXIT_SCRIPT)
    clockwork_gate.position = Vector2(4080,527)
    add_child(clockwork_gate)
    var camera := Camera2D.new()
    camera.position = Vector2(0,-105)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    camera.limit_left = 0
    camera.limit_right = 4200
    camera.limit_top = -150
    camera.limit_bottom = 710
    player.add_child(camera)
    camera.make_current()
    _make_hud()
    var boss_layer := CanvasLayer.new()
    boss_layer.layer = 19
    add_child(boss_layer)
    boss_ui = Control.new()
    boss_ui.set_script(BOSS_UI_SCRIPT)
    boss_ui.name = "DollmakerPresentation"
    boss_ui.boss_title = "THE DOLLMAKER"
    boss_ui.title_fill = Color("f5a6d8")
    boss_ui.meter_fill = Color("d96ab2")
    boss_layer.add_child(boss_ui)
    boss_ui.intro_finished.connect(_begin_dollmaker_fight)
    var ui := CanvasLayer.new()
    ui.layer = 25
    add_child(ui)
    _controls = Control.new()
    _controls.set_script(CONTROLS_MENU)
    ui.add_child(_controls)
    _install_lime_bomb()

func _spawn_dollmaker() -> void:
    dollmaker = CharacterBody2D.new()
    dollmaker.name = "Dollmaker"
    dollmaker.set_script(DOLLMAKER_SCRIPT)
    dollmaker.position = Vector2(3950, 464)
    add_child(dollmaker)
    dollmaker.defeated.connect(_on_dollmaker_defeated)
    dollmaker.entrance_finished.connect(_on_doll_entrance_finished)
    _boss_intro = false
    _doll_entrance_clock=0.0
    _doll_landing_glow=0.0
    _doll_landing_done=false
    _boss_in_fight = true

func _on_doll_entrance_finished() -> void:
    if _boss_in_fight:
        boss_ui.start_intro()

func _begin_dollmaker_fight() -> void:
    if is_instance_valid(dollmaker) and dollmaker.entrance_complete:
        dollmaker.encounter_active = true

func _on_dollmaker_defeated(xp: int) -> void:
    _boss_in_fight = false
    boss_ui.explode()
    _dollmaker_victory_notice = 4.0
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"] = player.parasite_xp
    if not bool(progress.get("dollmaker_defeated",false)):
        progress["dollmaker_defeated"] = true
        player.apply_toybox_reward()
    PROGRESS.save_progress(progress)

func _replay_dollmaker() -> void:
    if _boss_in_fight or not bool(progress.get("dollmaker_defeated",false)):
        return
    _boss_replay = true
    _spawn_dollmaker()
    boss_ui.reset_presentation()
    player.global_position = Vector2(3770,490)

func _install_lime_bomb() -> void:
    var lime_layer := CanvasLayer.new()
    lime_layer.layer = 14
    add_child(lime_layer)
    lime_bomb = Control.new()
    lime_bomb.name = "LimeBomb"
    lime_bomb.set_script(LIME_BOMB_SCRIPT)
    lime_layer.add_child(lime_bomb)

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

func _on_foe_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"] = player.parasite_xp
        PROGRESS.save_progress(progress)

func _on_player_respawned() -> void:
    if not _boss_in_fight or not _boss_intro or _gate_transporting or _preview_overlay != null:
        return
    if bool(progress.get("dollmaker_defeated",false)):
        # Replay defeats should not erase the previously earned victory;
        # the rematch must reset in place rather than disappear on reload.
        if is_instance_valid(dollmaker):
            dollmaker.queue_free()
        _spawn_dollmaker()
        _boss_replay=true
        boss_ui.reset_presentation()
    else:
        get_tree().call_deferred("reload_current_scene")

func _process(_delta: float) -> void:
    lime_bomb.set_blocked(_boss_intro and _boss_in_fight or _gate_transporting or _preview_overlay != null)
    # The scene root remains available for dismissing the paused interlude.
    if _preview_overlay != null:
        return
    if _gate_transporting:
        _update_clockwork_transport(_delta)
        if _preview_overlay != null:
            return
    _dollmaker_victory_notice = maxf(0.0,_dollmaker_victory_notice-_delta)
    var replay_key: bool = Input.is_key_pressed(KEY_B)
    if not _boss_in_fight and replay_key and not _boss_replay_pressed and player.global_position.x >= 2110.0:
        _replay_dollmaker()
    _boss_replay_pressed = replay_key
    if is_instance_valid(dollmaker) and _boss_in_fight and not _boss_intro and player.global_position.x >= 3620.0:
        _boss_intro = true
        dollmaker.begin_entrance()
    if is_instance_valid(dollmaker) and dollmaker.entrance_playing:
        _doll_entrance_clock=dollmaker.entrance_elapsed
        if not _doll_landing_done and _doll_entrance_clock>=2.95:
            _doll_landing_done=true
            _doll_landing_glow=1.1
    _doll_landing_glow=maxf(0.0,_doll_landing_glow-_delta)
    queue_redraw()
    if is_instance_valid(dollmaker) and _boss_in_fight and _boss_intro:
        boss_ui.set_boss_health(dollmaker.health, dollmaker.max_health)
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
    for i in range(_checkpoint_index+1,TOYBOX_CHECKPOINTS.size()):
        if player.global_position.x>=TOYBOX_CHECKPOINTS[i].x:
            _checkpoint_index=i
            _checkpoint=TOYBOX_CHECKPOINTS[i]
            player.activate_extended_checkpoint(_checkpoint)
            progress["toybox_checkpoint"]=i
            PROGRESS.save_progress(progress)
            for marker_index in range(_new_checkpoint_markers.size()):
                _new_checkpoint_markers[marker_index].activated=marker_index+1<=i
    if player.global_position.y > 760:
        player._respawn_after_defeat()
    _form_label.text = "WORLD II / " + player.form_name.to_upper()
    _super_bar.value = player.charge
    _heart.set_health(player.health,player.max_health)
    if player.morph_lock_remaining>0:
        _ability_label.text = "HUMAN LAST STAND / SHIFT DODGE / MORPHS LOCKED %.0fs" % ceilf(player.morph_lock_remaining)
    elif player.form_name == "Human":
        _ability_label.text = "HUMAN / J CHAIN MORNING STAR / SHIFT DODGE / 1-8 CHOOSE HERO / K CYCLE"
    elif player.form_name == "Wind-Up Warrior":
        _ability_label.text = "TOY TANTRUM - L SUPER / SPRING LEAP"
    else:
        _ability_label.text = "FIND THE GLOWING WIND-UP KEY"
    if player.morph_lock_remaining<=0 and player.form_name!="Human":
        _ability_label.text=player.basic_attack_hint()
    clockwork_gate.enabled = bool(progress.get("dollmaker_defeated",false)) and not _boss_in_fight
    var nearby := player.global_position.distance_to(Vector2(4080,479)) < 120.0
    var key_now := Input.is_key_pressed(KEY_E)
    if nearby and clockwork_gate.enabled and key_now and not _gate_key_held and not _gate_transporting and _preview_overlay == null:
        _begin_clockwork_transport()
    _gate_key_held = key_now
    if _preview_overlay != null:
        _return_label.text = "WORLD II COMPLETE - PRESS ENTER TO PLAY WORLD III: THE OCEAN ABOVE"
    elif _dollmaker_victory_notice > 0.0:
        _return_label.text = "THE DOLLMAKER FALLS! +15 PERMANENT MAX HEALTH - GATE UNLOCKED!"
    elif clockwork_gate.enabled:
        _return_label.text = "CLOCKWORK GATE OPEN / E ENTER / B REPLAY DOLLMAKER / T RETURN"
    elif _boss_in_fight and player.global_position.x > 3540.0:
        _return_label.text = "THE DOLLMAKER / J ATTACK, L SUPER - DODGE PUPPET STRINGS!"
    else:
        _return_label.text = "CLOCKWORK GATE LOCKED - DEFEAT THE DOLLMAKER / T RETURN"
    if Input.is_key_pressed(KEY_T) and not _back_requested and not _gate_transporting and _preview_overlay == null:
        _back_requested = true
        get_tree().call_deferred("change_scene_to_file","res://main.tscn")

func _begin_clockwork_transport() -> void:
    _gate_transporting = true
    _gate_clock = 0.0
    _gate_origin = player.global_position
    player.transport_locked = true
    player.velocity = Vector2.ZERO
    clockwork_gate.set_transport(true,0.0)

func _update_clockwork_transport(delta: float) -> void:
    _gate_clock += delta
    var t := clampf(_gate_clock/GATE_DURATION,0.0,1.0)
    var ease := t*t*(3.0-2.0*t)
    player.global_position = _gate_origin.lerp(Vector2(4080,465),minf(1.0,ease*2.3))
    player.modulate.a = 1.0-clampf((t-0.55)/0.45,0.0,1.0)
    clockwork_gate.set_transport(true,t)
    if t >= 1.0:
        _gate_transporting = false
        clockwork_gate.set_transport(false,0.0)
        player.modulate.a = 1.0
        _show_toybox_complete()

func _show_toybox_complete() -> void:
    # World III is now a playable vertical prototype. This interlude
    # gives the player a choice to continue or remain in the Toybox.
    var layer := CanvasLayer.new()
    layer.layer = 29
    add_child(layer)
    _preview_overlay = ColorRect.new()
    _preview_overlay.color = Color(0.055,0.035,0.095,0.96)
    _preview_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _preview_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    layer.add_child(_preview_overlay)
    var label := Label.new()
    label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size",28)
    label.add_theme_color_override("font_color",Color("f4dfbb"))
    label.text = "WORLD II COMPLETE!
THE FORGOTTEN TOYBOX

NEXT: WORLD III - THE OCEAN ABOVE

VERTICAL ASCENT NOW PLAYABLE

ENTER TO ASCEND / ESC TO RETURN"
    var chapter_art:Control=CHAPTER_COMPLETION_ART.new()
    chapter_art.configure(1)
    _preview_overlay.add_child(chapter_art)
    _preview_overlay.add_child(label)
    get_tree().paused = true

func _unhandled_key_input(event: InputEvent) -> void:
    if _preview_overlay == null or not event.pressed or event.echo:
        return
    if event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE,KEY_SPACE]:
        get_viewport().set_input_as_handled()
        get_tree().paused = false
        if event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
            get_tree().call_deferred("change_scene_to_file","res://ocean.tscn")
        else:
            _preview_overlay.get_parent().queue_free()
            _preview_overlay = null
            player.transport_locked = false
            player.global_position = Vector2(3990,490)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(14,14)
    panel.custom_minimum_size = Vector2(370,118)
    layer.add_child(panel)
    HUD_STYLE.apply_panel(panel)
    var hbox := HBoxContainer.new()
    panel.add_child(hbox)
    _heart = Control.new()
    _heart.set_script(HEART)
    hbox.add_child(_heart)
    var text := VBoxContainer.new()
    hbox.add_child(text)
    _form_label = Label.new()
    text.add_child(_form_label)
    HUD_STYLE.apply_form_label(_form_label)
    _super_bar = ProgressBar.new()
    _super_bar.custom_minimum_size = Vector2(240,11)
    text.add_child(_super_bar)
    _ability_label = Label.new()
    text.add_child(_ability_label)
    HUD_STYLE.apply_ability_label(_ability_label)
    _return_label = Label.new()
    _return_label.position = Vector2(18,145)
    layer.add_child(_return_label)
    HUD_STYLE.apply_status_label(_return_label)


func _draw() -> void:
    if is_instance_valid(dollmaker) and dollmaker.entrance_playing:
        var t: float=dollmaker.entrance_elapsed/dollmaker.ENTRANCE_DURATION
        # The giant puppet strings descend from a cracked theatre proscenium.
        for i in range(9):
            var x: float=2320+float(i)*33.0
            var drift: float=sin(_doll_entrance_clock*8+i)*11.0
            draw_line(Vector2(x,-140),Vector2(x+drift,390*t),
                Color(.96,.71,1,.52*(1-t*.25)),2.0+float(i%3),true)
            draw_circle(Vector2(x+drift,390*t),4,Color(.95,.68,1,.5))
        for i in range(28):
            var x: float=2290+float(i)*15.0
            var y: float=350-fposmod(float(i)*37.0+t*270,375)
            draw_circle(Vector2(x,y),2.0+float(i%3),
                Color(.93,.66,1,.32*(1-t*.45)))
        draw_arc(Vector2(3950,500),110+160*t,PI,TAU,50,
            Color(.98,.64,1,.42*(1-t)),4,true)
    if _doll_landing_glow>0:
        var power: float=_doll_landing_glow/1.1
        for ring in range(3):
            draw_arc(Vector2(3950,515),95+float(ring)*65+(1-power)*200,
                PI,TAU,48,Color(.99,.68,.94,.52*power),4,true)
