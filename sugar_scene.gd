extends Node2D
const CHAPTER_COMPLETION_ART=preload("res://chapter_completion_art.gd")
## World IX: The Sugar Apocalypse: sweet shells hide hungry horrors.
const PLAYER_SCRIPT = preload("res://player.gd")
const SCENERY = preload("res://sugar_world.gd")
const FOE = preload("res://sugar_enemy.gd")
const CUPCAKE = preload("res://sugar_cupcake.gd")
const QUEEN = preload("res://confectioner.gd")
const PICKUP = preload("res://sugar_pickup.gd")
const HEART = preload("res://health_heart.gd")
const LIME = preload("res://lime_bomb.gd")
const CONTROLS = preload("res://controls_menu.gd")
const BOSS_UI = preload("res://boss_presentation.gd")
const PROGRESS = preload("res://progress.gd")
const SHELF = preload("res://spore_platform.gd")
const CHECKPOINT_VISUAL = preload("res://gravity_checkpoint.gd")
const WIDTH := 5450.0
const CHECKPOINTS := [Vector2(130,490),Vector2(1420,490),Vector2(2550,490),Vector2(4375,490),Vector2(4895,490)]
const PLATFORMS := [
    Rect2(0,535,1060,155),Rect2(1140,535,1260,155),Rect2(2480,535,1270,155),
    Rect2(360,423,210,18),Rect2(750,338,220,18),Rect2(1160,407,210,18),
    Rect2(1550,365,230,18),Rect2(1950,415,230,18),Rect2(2310,340,210,18),
    Rect2(2680,392,230,18),
    # Extended traversal: two gaps, overhead routes, and a final boss approach.
    Rect2(3630,535,560,155),Rect2(4300,535,400,155),
    Rect2(4810,535,650,155),Rect2(4115,423,215,18),
    Rect2(4500,355,205,18),Rect2(4770,412,225,18),
    Rect2(5010,337,200,18),
]
var player: CharacterBody2D
var progress: Dictionary
var confectioner: Node2D
var boss_ui: Control
var scenery: Node2D
var lime_bomb: Control
var controls: Control
var camera: Camera2D
var form_label: Label
var ability_label: Label
var status_label: Label
var heart: Control
var super_bar: ProgressBar
var _checkpoint := 0
var _checkpoint_lanterns: Array[Node2D] = []
var _boss_started := false
var _entrance_clock := 0.0
var _impact_flash := 0.0
var _entrance_impact_done := false
var _boss_dead := false
var _stage_complete := false
var _victory_notice := 0.0
var _unlock_saved := false
var _unlock_notice := 0.0
var _return_held := false
var _finish_held := false
var _field_clock := 0.0




func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input()
    progress = PROGRESS.load_progress()
    _checkpoint = clampi(int(progress.get("sugar_checkpoint",0)),0,4)
    scenery = Node2D.new()
    scenery.set_script(SCENERY)
    scenery.z_index = -8
    scenery.name = "SugarApocalypseScenery"
    add_child(scenery)
    for r in PLATFORMS:
        _make_platform(r)
    var extension_art:=Node2D.new()
    extension_art.name="ExpandedTraversalScenery"
    extension_art.set_script(preload("res://extended_corridor_art.gd"))
    extension_art.position=Vector2(3750,0)
    extension_art.region_color=Color("f5b6cf")
    extension_art.biome="sugar"
    extension_art.z_index=-6
    add_child(extension_art)
    var hazard_0:Node2D=Node2D.new()
    hazard_0.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_0.style=5
    hazard_0.position=Vector2(3915,530)
    hazard_0.name="ExtendedHazard1"
    add_child(hazard_0)
    var hazard_1:Node2D=Node2D.new()
    hazard_1.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_1.style=1
    hazard_1.position=Vector2(4505,530)
    hazard_1.name="ExtendedHazard2"
    add_child(hazard_1)
    for i in range(1,CHECKPOINTS.size()):
        var marker := Node2D.new()
        marker.set_script(CHECKPOINT_VISUAL)
        marker.position=CHECKPOINTS[i]+Vector2(0,23)
        marker.name="SugarCheckpoint%d" % i
        marker.biome=5
        marker.activated=i<=_checkpoint
        add_child(marker)
        _checkpoint_lanterns.append(marker)
    player = CharacterBody2D.new()
    player.set_script(PLAYER_SCRIPT)
    player.name = "Player"
    player.position = CHECKPOINTS[_checkpoint]
    var hit := CollisionShape2D.new()
    var box := RectangleShape2D.new()
    box.size = Vector2(28,48)
    hit.shape = box
    player.add_child(hit)
    add_child(player)
    player.set_checkpoint(CHECKPOINTS[_checkpoint])
    player.respawned.connect(_on_player_respawned)
    if bool(progress.get("parasite",false)):
        player.restore_parasite()
    player.restore_parasite_evolution(int(progress.get("parasite_xp",0)))
    if bool(progress.get("windup",false)):
        player.restore_windup()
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
    if bool(progress.get("glutton",false)):
        _unlock_saved=true
    else:
        var pickup:=Node2D.new()
        pickup.set_script(PICKUP)
        pickup.position=Vector2(840,300)
        pickup.name="GluttonCrown"
        add_child(pickup)
    if bool(progress.get("boss_defeated",false)):
        player.apply_boss_reward()
    if bool(progress.get("dollmaker_defeated",false)):
        player.apply_toybox_reward()
    _spawn_enemies()
    confectioner = Node2D.new()
    confectioner.set_script(QUEEN)
    confectioner.name = "TheConfectioner"
    confectioner.position = Vector2(5050,481)
    add_child(confectioner)
    confectioner.defeated.connect(_on_confectioner_defeated)
    confectioner.entrance_finished.connect(_on_confectioner_entrance_finished)
    camera = Camera2D.new()
    camera.position = Vector2(0,-94)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    camera.limit_left=0
    camera.limit_right=int(WIDTH)
    camera.limit_top=-160
    camera.limit_bottom=710
    player.add_child(camera)
    camera.make_current()
    _build_hud()
    var presentation_layer := CanvasLayer.new()
    presentation_layer.layer=19
    add_child(presentation_layer)
    boss_ui=Control.new()
    boss_ui.set_script(BOSS_UI)
    boss_ui.name="ConfectionerPresentation"
    boss_ui.boss_title="THE CONFECTIONER"
    boss_ui.title_fill=Color("ffe2ec")
    boss_ui.meter_fill=Color("ec85ac")
    presentation_layer.add_child(boss_ui)
    boss_ui.intro_finished.connect(_start_boss_combat)
    var menu_layer := CanvasLayer.new()
    menu_layer.layer=25
    add_child(menu_layer)
    controls=Control.new()
    controls.set_script(CONTROLS)
    menu_layer.add_child(controls)
    var lime_layer := CanvasLayer.new()
    lime_layer.layer=14
    add_child(lime_layer)
    lime_bomb=Control.new()
    lime_bomb.set_script(LIME)
    lime_bomb.name="LimeBomb"
    lime_layer.add_child(lime_bomb)

func _setup_input() -> void:
    for action in [&"morph",&"attack",&"super",&"pause",&"restart"]:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
    for entry in [[&"ui_left",KEY_A],[&"ui_right",KEY_D],
        [&"ui_up",KEY_W],[&"ui_up",KEY_SPACE],
        [&"attack",KEY_J],[&"morph",KEY_K],[&"super",KEY_L],
        [&"pause",KEY_ESCAPE],[&"restart",KEY_R]]:
        var event := InputEventKey.new()
        event.physical_keycode=entry[1]
        if not InputMap.action_has_event(entry[0],event):
            InputMap.action_add_event(entry[0],event)
    CONTROLS.install_hero_shortcuts()
    CONTROLS.apply_saved_bindings()

func _make_platform(rect: Rect2) -> void:
    var floor := StaticBody2D.new()
    floor.position=rect.get_center()
    var hit := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size=rect.size
    hit.shape=shape
    floor.add_child(hit)
    add_child(floor)
    if rect.size.y<25:
        var cap := Node2D.new()
        cap.position=rect.position
        cap.set_script(SHELF)
        cap.width=rect.size.x
        add_child(cap)

func _spawn_enemies() -> void:
    for i in range(11):
        var foe:=Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2([410,730,1020,1240,1520,1760,2050,2280,2530,2780,2960][i],505)
        foe.tint=[Color("ff96c0"),Color("ffda92"),Color("9fe3cb")][i%3]
        foe.name="SmilingSugarBomb"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)
    # Cupcakes are rarer, recognizable pursuers: they telegraph a forward
    # toothy bite instead of exploding like the common gumdrops.
    for x in [595.0,1445.0,2190.0,2840.0]:
        var cupcake:=Node2D.new()
        cupcake.set_script(CUPCAKE)
        cupcake.name="CupcakeChomper"
        cupcake.position=Vector2(x,498)
        add_child(cupcake)
        cupcake.defeated.connect(_on_foe_defeated)

    # New meaningful encounters across both extra traversal sections.
    for x in [3970.0,4130.0,4480.0,4600.0,4860.0]:
        var foe := Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2(x,487 if "sugar"=="spore" else 370)
        foe.name="ExtendedSugarFoe"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

func _on_foe_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"]=player.parasite_xp
        PROGRESS.save_progress(progress)

func _on_confectioner_entrance_finished() -> void:
    # Hold the first attack until the chrome boss title docks.
    if not _boss_dead:
        boss_ui.start_intro()

func _start_boss_combat() -> void:
    if is_instance_valid(confectioner) and confectioner.entrance_complete:
        confectioner.active=true

func _on_confectioner_defeated(_xp: int) -> void:
    _boss_dead=true
    _victory_notice=5.0
    boss_ui.explode()
    progress["confectioner_defeated"]=true
    PROGRESS.save_progress(progress)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer=8
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position=Vector2(12,13)
    panel.custom_minimum_size=Vector2(400,112)
    layer.add_child(panel)
    var row := HBoxContainer.new()
    panel.add_child(row)
    heart=Control.new()
    heart.set_script(HEART)
    row.add_child(heart)
    var stack := VBoxContainer.new()
    row.add_child(stack)
    form_label=Label.new()
    stack.add_child(form_label)
    super_bar=ProgressBar.new()
    super_bar.custom_minimum_size=Vector2(240,11)
    stack.add_child(super_bar)
    ability_label=Label.new()
    stack.add_child(ability_label)
    status_label=Label.new()
    status_label.position=Vector2(20,150)
    layer.add_child(status_label)

func _on_player_respawned() -> void:
    # When a boss attempt fails, restart the stage from its persisted final
    # checkpoint. This resets boss HP/phases, warning timers and arena hazards
    # rather than leaving a half-finished fight running far offscreen.
    if _boss_started and not _boss_dead and not _stage_complete:
        get_tree().call_deferred("reload_current_scene")

func _process(delta: float) -> void:
    lime_bomb.set_blocked((_boss_started and not _boss_dead) or _stage_complete)
    if _stage_complete:
        return
    _victory_notice=maxf(0.0,_victory_notice-delta)
    _unlock_notice=maxf(0.0,_unlock_notice-delta)
    _field_clock+=delta
    if _boss_started and not _boss_dead and is_instance_valid(confectioner):
        if confectioner.entrance_playing:
            _entrance_clock=confectioner.entrance_elapsed
            if not _entrance_impact_done and _entrance_clock>=2.85:
                _entrance_impact_done=true
                _impact_flash=1.1
        _impact_flash=maxf(0.0,_impact_flash-delta)
    
    if player.glutton_unlocked and not _unlock_saved:
        _unlock_saved=true
        _unlock_notice=5.0
        progress["glutton"]=true
        PROGRESS.save_progress(progress)
    for i in range(1,CHECKPOINTS.size()):
        if _checkpoint<i and player.global_position.x>=CHECKPOINTS[i].x:
            _checkpoint=i
            if i>=3:
                player.activate_extended_checkpoint(CHECKPOINTS[i])
            else:
                player.set_checkpoint(CHECKPOINTS[i])
            for marker_index in range(_checkpoint_lanterns.size()):
                _checkpoint_lanterns[marker_index].activated=marker_index+1<=_checkpoint
            progress["sugar_checkpoint"]=i
            PROGRESS.save_progress(progress)
    player.gravity_lift=false
    # Smiling candy bombs use their own bright burst warning, rather than
    # an invisible attack when the protagonist steps nearby.
    if not _boss_started and player.global_position.x>=4965.0:
        _boss_started=true
        _entrance_impact_done=false
        confectioner.begin_entrance()
    if _boss_started and is_instance_valid(confectioner):
        boss_ui.set_boss_health(confectioner.health,confectioner.MAX_HEALTH)
    if Input.is_action_just_pressed("pause"):
        controls.open_menu()
        return
    if Input.is_action_just_pressed("restart"):
        get_tree().reload_current_scene()
        return
    if player.global_position.y>815:
        player._respawn_after_defeat()
    form_label.text="WORLD IX / "+player.form_name.to_upper()
    heart.set_health(player.health,player.max_health)
    super_bar.value=player.charge
    if player.morph_lock_remaining>0:
        ability_label.text="HUMAN LAST STAND / SHIFT DODGE / MORPH LOCK %.0fs" % ceilf(player.morph_lock_remaining)
    elif player.form_name=="Glutton Beast":
        ability_label.text="GLUTTON BEAST / H SELECT / L SUGAR RUSH"
    else:
        ability_label.text="1-9/0/F/G/H HERO / K CYCLE / WATCH THE CANDY SWELL"
    if player.morph_lock_remaining<=0 and player.form_name!="Human":
        ability_label.text=player.basic_attack_hint()
    status_label.text="SUGAR APOCALYPSE / T: MIRROR DIMENSION / GUMDROPS POP, CUPCAKES CHOMP"
    if _unlock_notice>0:
        status_label.text="GLUTTON BEAST UNLOCKED! PRESS H / L SUGAR RUSH"
    elif _boss_started and not _boss_dead and confectioner.entrance_playing:
        status_label.text="THE SWEET PALACE COLLAPSES... THE CONFECTIONER ARRIVES!"
    elif _boss_started and not _boss_dead:
        if confectioner.warning>0 and confectioner.pattern==2:
            status_label.text="SUGAR CRASH! MOVE AWAY FROM THE GOLDEN MARKER!"
        else:
            status_label.text="THE CONFECTIONER / J ATTACK / L SUPER / DODGE CANDY HAZARDS"
    elif _victory_notice>0:
        status_label.text="THE CONFECTIONER HAS FALLEN! EXIT TO THE RIGHT (E)"
    if player.shared_super_remaining>0.0 and player.morph_lock_remaining<=0.0:
        ability_label.text+=" / SUPER %.1fs" % player.shared_super_remaining
    if Input.is_key_pressed(KEY_T) and not _return_held:
        get_tree().call_deferred("change_scene_to_file","res://mirror.tscn")
    _return_held=Input.is_key_pressed(KEY_T)
    var finish_pressed := Input.is_key_pressed(KEY_E)
    if _boss_dead and player.global_position.x>=5290 and finish_pressed and not _finish_held:
        _show_end()
    _finish_held=finish_pressed
    queue_redraw()

func _show_end() -> void:
    _stage_complete=true
    player.transport_locked=true
    var layer := CanvasLayer.new()
    layer.layer=29
    layer.process_mode=Node.PROCESS_MODE_ALWAYS
    add_child(layer)
    var shade := ColorRect.new()
    shade.color=Color(0.025,0.05,0.03,0.96)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(shade)
    var txt := Label.new()
    txt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    txt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    txt.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    txt.add_theme_font_size_override("font_size",30)
    txt.add_theme_color_override("font_color",Color("b4ff9a"))
    txt.text="WORLD IX COMPLETE\nTHE SUGAR APOCALYPSE\n\nTHE CONFECTIONER IS DEFEATED\n\nWORLD X: WALKING GRAVEYARD AWAITS\n\nENTER: WORLD X / ESC: RETURN TO THE MIRROR DIMENSION"
    var chapter_art:Control=CHAPTER_COMPLETION_ART.new()
    chapter_art.configure(8)
    shade.add_child(chapter_art)
    shade.add_child(txt)
    get_tree().paused=true

func _unhandled_key_input(event: InputEvent) -> void:
    if not _stage_complete or not event is InputEventKey:
        return
    if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        get_tree().paused=false
        var next_scene := "res://mirror.tscn" if event.keycode==KEY_ESCAPE else "res://graveyard.tscn"
        get_tree().call_deferred("change_scene_to_file",next_scene)

func _draw() -> void:
    if _boss_started and is_instance_valid(confectioner) and not _boss_dead:
        if confectioner.entrance_playing:
            var t:float=confectioner.entrance_elapsed/confectioner.ENTRANCE_DURATION
            for i in range(28):
                var angle:float=TAU*float(i)/28+_field_clock*.4
                var center:=Vector2(5050,250)
                var radius:float=310*(1-t)+65
                var pos:=center+Vector2.from_angle(angle)*radius
                draw_line(pos,pos+Vector2.from_angle(angle)*22,
                    Color(.61,.92,1,.72*(1-t)),4,true)
        if _impact_flash>0:
            var power:float=_impact_flash/1.1
            for ring in range(4):
                draw_arc(Vector2(5050,500),95+float(ring)*55+(1-power)*240,
                    PI,TAU,60,Color(.61,.91,1,.66*power),5,true)
