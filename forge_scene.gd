extends Node2D
const CHAPTER_COMPLETION_ART=preload("res://chapter_completion_art.gd")
## World XI: The Forge of Gods with molten sentries and a divine smith.
const PLAYER_SCRIPT = preload("res://player.gd")
const SCENERY = preload("res://forge_world.gd")
const FOE = preload("res://forge_enemy.gd")
const QUEEN = preload("res://first_smith.gd")
const PICKUP = preload("res://forge_pickup.gd")
const HEART = preload("res://health_heart.gd")
const LIME = preload("res://lime_bomb.gd")
const CONTROLS = preload("res://controls_menu.gd")
const BOSS_UI = preload("res://boss_presentation.gd")
const PROGRESS = preload("res://progress.gd")
const SHELF = preload("res://spore_platform.gd")
const CHECKPOINT_VISUAL = preload("res://gravity_checkpoint.gd")
const LOWER_CHAMBER = preload("res://forge_lower_chamber.gd")
const FIRE_GEYSERS = preload("res://forge_fire_geysers.gd")
const WIDTH := 5600.0
const CHECKPOINTS := [Vector2(130,490),Vector2(1420,490),Vector2(2550,490),Vector2(4500,490),Vector2(5020,490)]
const PLATFORMS := [
    Rect2(0,535,1060,155),Rect2(1140,535,1260,155),
    Rect2(2480,535,680,155),Rect2(3160,535,740,155),
    Rect2(3880,535,430,155),Rect2(4420,535,300,155),Rect2(4830,535,770,155),
    Rect2(4150,414,210,18),Rect2(4630,358,210,18),Rect2(5000,420,210,18),
    Rect2(360,423,210,18),Rect2(750,338,220,18),Rect2(1160,407,210,18),
    Rect2(1550,365,230,18),Rect2(1950,415,230,18),Rect2(2310,340,210,18),
    Rect2(2680,392,230,18)
]
var player: CharacterBody2D
var progress: Dictionary
var first_smith: Node2D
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
const LOWER_FLOOR_Y:=1295.0
const COLLAPSE_DURATION:=2.6
const FRACTURE_DURATION:=.43
var _arena_floor_shape: CollisionShape2D
var _lower_floor: StaticBody2D
var _lower_chamber: Node2D
var fire_geysers: Node2D
var _phase2_started:=false
var _phase2_landed:=false
var _slam_preparing:=false
var _floor_fracturing:=false
var _fracture_elapsed:=0.0
var _collapse_elapsed:=0.0
var _fall_start_player:=Vector2.ZERO
var _fall_start_boss:=Vector2.ZERO
var _collapse_fragments: Array[Vector2] = []




func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input()
    progress = PROGRESS.load_progress()
    _checkpoint = clampi(int(progress.get("forge_checkpoint",0)),0,4)
    scenery = Node2D.new()
    scenery.set_script(SCENERY)
    scenery.z_index = -8
    scenery.name = "ForgeOfGodsScenery"
    add_child(scenery)
    for r in PLATFORMS:
        _make_platform(r)
    var extension_art:=Node2D.new()
    extension_art.name="ExpandedTraversalScenery"
    extension_art.set_script(preload("res://extended_corridor_art.gd"))
    extension_art.position=Vector2(3900,0)
    extension_art.region_color=Color("f7a75d")
    extension_art.biome="forge"
    extension_art.gap_lefts=[410.0,820.0]
    extension_art.gap_widths=[110.0,110.0]
    extension_art.z_index=-6
    add_child(extension_art)
    var armored_0:CharacterBody2D=CharacterBody2D.new()
    armored_0.set_script(preload("res://armored_reliquary.gd"))
    armored_0.position=Vector2(4215,487)
    armored_0.facing=-1.0
    armored_0.name="IronReliquary1"
    add_child(armored_0)
    armored_0.defeated.connect(_on_foe_defeated)
    var armored_1:CharacterBody2D=CharacterBody2D.new()
    armored_1.set_script(preload("res://armored_reliquary.gd"))
    armored_1.position=Vector2(4670,487)
    armored_1.facing=1.0
    armored_1.name="IronReliquary2"
    add_child(armored_1)
    armored_1.defeated.connect(_on_foe_defeated)
    var hazard_0:Node2D=Node2D.new()
    hazard_0.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_0.style=4
    hazard_0.position=Vector2(3970,530)
    hazard_0.name="ExtendedHazard1"
    add_child(hazard_0)
    var hazard_1:Node2D=Node2D.new()
    hazard_1.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_1.style=1
    hazard_1.position=Vector2(4655,530)
    hazard_1.name="ExtendedHazard2"
    add_child(hazard_1)
    _lower_chamber=Node2D.new()
    _lower_chamber.set_script(LOWER_CHAMBER)
    _lower_chamber.name="HeartOfForge"
    _lower_chamber.z_index=-7
    add_child(_lower_chamber)
    _lower_floor=StaticBody2D.new()
    _lower_floor.name="UnderforgeFloor"
    _lower_floor.position=Vector2(5220,1358)
    var lower_shape:=CollisionShape2D.new()
    var lower_rect:=RectangleShape2D.new()
    lower_rect.size=Vector2(760,126)
    lower_shape.shape=lower_rect
    _lower_floor.add_child(lower_shape)
    add_child(_lower_floor)
    for i in range(18):
        _collapse_fragments.append(Vector2(4865+i*41,535))
    fire_geysers=Node2D.new()
    fire_geysers.set_script(FIRE_GEYSERS)
    fire_geysers.name="FireGeysers"
    add_child(fire_geysers)
    for i in range(1,CHECKPOINTS.size()):
        var marker := Node2D.new()
        marker.set_script(CHECKPOINT_VISUAL)
        marker.position=CHECKPOINTS[i]+Vector2(0,23)
        marker.name="ForgeCheckpoint%d" % i
        marker.biome=7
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
    if bool(progress.get("molten",false)):
        _unlock_saved=true
    else:
        var pickup:=Node2D.new()
        pickup.set_script(PICKUP)
        pickup.position=Vector2(840,300)
        pickup.name="MoltenCore"
        add_child(pickup)
    if bool(progress.get("boss_defeated",false)):
        player.apply_boss_reward()
    if bool(progress.get("dollmaker_defeated",false)):
        player.apply_toybox_reward()
    _spawn_enemies()
    first_smith = Node2D.new()
    first_smith.set_script(QUEEN)
    first_smith.name = "TheFirstSmith"
    first_smith.position = Vector2(5170,481)
    add_child(first_smith)
    first_smith.defeated.connect(_on_first_smith_defeated)
    first_smith.entrance_finished.connect(_on_first_smith_entrance_finished)
    first_smith.second_phase_requested.connect(_prepare_slam)
    first_smith.slam_impact_triggered.connect(_begin_floor_fracture)
    camera = Camera2D.new()
    camera.position = Vector2(0,-94)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    camera.limit_left=0
    camera.limit_right=int(WIDTH)
    camera.limit_top=-160
    camera.limit_bottom=1510
    player.add_child(camera)
    camera.make_current()
    _build_hud()
    var presentation_layer := CanvasLayer.new()
    presentation_layer.layer=19
    add_child(presentation_layer)
    boss_ui=Control.new()
    boss_ui.set_script(BOSS_UI)
    boss_ui.name="FirstSmithPresentation"
    boss_ui.boss_title="THE FIRST SMITH"
    boss_ui.title_fill=Color("ffe6ca")
    boss_ui.meter_fill=Color("f3a05b")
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
    if rect.position.x>=4830 and rect.size.y>100:
        _arena_floor_shape=hit
    add_child(floor)
    if rect.size.y<25:
        var cap := Node2D.new()
        cap.position=rect.position
        cap.set_script(SHELF)
        cap.width=rect.size.x
        add_child(cap)

func _spawn_enemies() -> void:
    for i in range(12):
        var foe:=Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2([410,705,995,1210,1460,1730,2000,2270,2490,2730,2940,3160][i],370)
        foe.name="MoltenSentry"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

    for x in [4090.0,4220.0,4550.0,4690.0,4980.0]:
        var foe:=Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2(x,370)
        foe.name="ForgeExtensionSentry"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

func _on_foe_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"]=player.parasite_xp
        PROGRESS.save_progress(progress)

func _on_first_smith_entrance_finished() -> void:
    # Hold the first attack until the chrome boss title docks.
    if not _boss_dead:
        boss_ui.start_intro()

func _start_boss_combat() -> void:
    if is_instance_valid(first_smith) and first_smith.entrance_complete:
        first_smith.active=true

func _prepare_slam()->void:
    if _slam_preparing or _phase2_started or _boss_dead:
        return
    _slam_preparing=true
    _floor_fracturing=false
    _fracture_elapsed=0.0
    player.transport_locked=true
    player.velocity=Vector2.ZERO
    first_smith.warning=0.0
    queue_redraw()

func _begin_floor_fracture()->void:
    if not _slam_preparing or _floor_fracturing or _phase2_started:
        return
    _floor_fracturing=true
    _fracture_elapsed=0.0
    _impact_flash=1.15
    queue_redraw()

func _start_floor_collapse() -> void:
    if _phase2_started or _boss_dead or not is_instance_valid(first_smith):
        return
    _phase2_started=true
    _slam_preparing=false
    _floor_fracturing=false
    _phase2_landed=false
    _collapse_elapsed=0.0
    _fall_start_player=player.global_position
    _fall_start_boss=first_smith.global_position
    player.transport_locked=true
    player.velocity=Vector2.ZERO
    # Delay collision mutation to avoid changing physics state during a strike.
    if is_instance_valid(_arena_floor_shape):
        _arena_floor_shape.set_deferred("disabled",true)
    first_smith.warning=0.0
    first_smith.phase_transition_locked=true
    _impact_flash=1.15
    queue_redraw()

func _advance_floor_collapse(delta:float)->void:
    _collapse_elapsed=minf(COLLAPSE_DURATION,_collapse_elapsed+delta)
    var progress_t:float=_collapse_elapsed/COLLAPSE_DURATION
    var drop:float=progress_t*progress_t*(3-2*progress_t)
    # Both bodies descend in view; player controls return on landing.
    player.global_position=Vector2(_fall_start_player.x,
        lerpf(_fall_start_player.y,LOWER_FLOOR_Y-24.0,drop))
    first_smith.global_position=Vector2(_fall_start_boss.x,
        lerpf(_fall_start_boss.y,LOWER_FLOOR_Y-54.0,drop))
    player.velocity=Vector2.ZERO
    camera.offset=Vector2(sin(_collapse_elapsed*76)*3.5*(1-drop),
        cos(_collapse_elapsed*62)*5*(1-drop))
    if _collapse_elapsed>=COLLAPSE_DURATION:
        _phase2_landed=true
        player.fall_limit_y=1600.0
        player.set_checkpoint(Vector2(
            clampf(player.global_position.x,4920,5390),LOWER_FLOOR_Y-24))
        player._hurt_time=maxf(player._hurt_time,1.3)
        player.transport_locked=false
        first_smith.resume_second_phase()
        fire_geysers.begin()
        camera.offset=Vector2.ZERO
    queue_redraw()

func _on_first_smith_defeated(_xp: int) -> void:
    fire_geysers.stop()
    _boss_dead=true
    _victory_notice=5.0
    boss_ui.explode()
    progress["first_smith_defeated"]=true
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
    if _floor_fracturing and not _phase2_started:
        _fracture_elapsed=minf(FRACTURE_DURATION,_fracture_elapsed+delta)
        camera.offset=Vector2(sin(_field_clock*90)*4,cos(_field_clock*68)*5)
        if _fracture_elapsed>=FRACTURE_DURATION:
            _start_floor_collapse()
    if _phase2_started and not _phase2_landed:
        _advance_floor_collapse(delta)
    if _boss_started and not _boss_dead and is_instance_valid(first_smith):
        if first_smith.entrance_playing:
            _entrance_clock=first_smith.entrance_elapsed
            if not _entrance_impact_done and _entrance_clock>=2.85:
                _entrance_impact_done=true
                _impact_flash=1.1
        _impact_flash=maxf(0.0,_impact_flash-delta)
    
    if player.molten_unlocked and not _unlock_saved:
        _unlock_saved=true
        _unlock_notice=5.0
        progress["molten"]=true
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
            progress["forge_checkpoint"]=i
            PROGRESS.save_progress(progress)
    player.gravity_lift=false
    # Forge sentries telegraph molten strikes at a fixed ground location.
    if not _boss_started and player.global_position.x>=5090.0:
        _boss_started=true
        _entrance_impact_done=false
        first_smith.begin_entrance()
    if _boss_started and is_instance_valid(first_smith):
        boss_ui.set_boss_health(first_smith.health,first_smith.MAX_HEALTH)
    if Input.is_action_just_pressed("pause"):
        controls.open_menu()
        return
    if Input.is_action_just_pressed("restart"):
        get_tree().reload_current_scene()
        return
    if not player.transport_locked and player.global_position.y>(1530 if _phase2_landed else 815):
        player._respawn_after_defeat()
    form_label.text="WORLD XI / "+player.form_name.to_upper()
    heart.set_health(player.health,player.max_health)
    super_bar.value=player.charge
    if player.morph_lock_remaining>0:
        ability_label.text="HUMAN LAST STAND / SHIFT DODGE / MORPH LOCK %.0fs" % ceilf(player.morph_lock_remaining)
    elif player.form_name=="Molten Juggernaut":
        ability_label.text="MOLTEN JUGGERNAUT / N SELECT / L STARFALL"
    else:
        ability_label.text="1-9/0/F/G/H/V/N HERO / K CYCLE / DODGE MOLTEN MARKS"
    if player.morph_lock_remaining<=0 and player.form_name!="Human":
        ability_label.text=player.basic_attack_hint()
    status_label.text="FORGE OF GODS / T: WALKING GRAVEYARD / THE CRUCIBLES ARE AWAKE"
    if _phase2_started and not _phase2_landed:
        status_label.text="THE FLOOR IS COLLAPSING! / THE HEART OF THE FORGE AWAKENS!"
    elif _floor_fracturing:
        status_label.text="THE HAMMER STRIKES! / CRACKS SPREAD ACROSS THE FLOOR!"
    elif _slam_preparing:
        status_label.text="THE FIRST SMITH RAISES HIS HAMMER! / THE GROUND TREMBLES!"
    elif _phase2_landed and not _boss_dead:
        if fire_geysers.warning_remaining>0:
            status_label.text="FIRE GEYSER INCOMING! / MOVE OFF THE GLOWING FLOOR!"
        elif fire_geysers.fire_remaining>0:
            status_label.text="FLAMES! / DODGE THE ERUPTIONS AND FIGHT THE SMITH!"
        else:
            status_label.text="PHASE TWO / THE HEART OF THE FORGE / WATCH THE FLOOR!"
    elif _unlock_notice>0:
        status_label.text="MOLTEN JUGGERNAUT UNLOCKED! PRESS N / L STARFALL"
    elif _boss_started and not _boss_dead and first_smith.entrance_playing:
        status_label.text="THE FORGE SHUDDERS... THE FIRST SMITH DESCENDS!"
    elif _boss_started and not _boss_dead:
        if first_smith.warning>0 and first_smith.pattern==2:
            status_label.text="STAR HAMMER / LEAVE THE GOLDEN MARKED AREA!"
        else:
            status_label.text="THE FIRST SMITH / J ATTACK / L SUPER / DODGE MOLTEN WAVES"
    elif _victory_notice>0:
        status_label.text="THE FIRST SMITH IS DEFEATED! EXIT TO THE RIGHT (E)"
    if player.shared_super_remaining>0.0 and player.morph_lock_remaining<=0.0:
        ability_label.text+=" / SUPER %.1fs" % player.shared_super_remaining
    if Input.is_key_pressed(KEY_T) and not _return_held:
        get_tree().call_deferred("change_scene_to_file","res://graveyard.tscn")
    _return_held=Input.is_key_pressed(KEY_T)
    var finish_pressed := Input.is_key_pressed(KEY_E)
    if _boss_dead and player.global_position.x>=5430 and finish_pressed and not _finish_held:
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
    txt.text="WORLD XI COMPLETE\nTHE FORGE OF GODS\n\nTHE FIRST SMITH IS DEFEATED\n\nWORLD XII: THE END OF EVERYTHING AWAITS\n\nENTER: FINAL WORLD / ESC: RETURN TO THE GRAVEYARD"
    var chapter_art:Control=CHAPTER_COMPLETION_ART.new()
    chapter_art.configure(10)
    shade.add_child(chapter_art)
    shade.add_child(txt)
    get_tree().paused=true

func _unhandled_key_input(event: InputEvent) -> void:
    if not _stage_complete or not event is InputEventKey:
        return
    if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        get_tree().paused=false
        var next_scene := "res://graveyard.tscn" if event.keycode==KEY_ESCAPE else "res://void.tscn"
        get_tree().call_deferred("change_scene_to_file",next_scene)

func _draw() -> void:
    if _slam_preparing and not _phase2_started:
        var origin:=Vector2(first_smith.global_position.x+75,535)
        var fraction:float=clampf(_fracture_elapsed/FRACTURE_DURATION,0,1) if _floor_fracturing else 0.0
        # The fracture travels visibly outward from the hammer's contact.
        if _floor_fracturing:
            draw_circle(origin,32+150*fraction,Color(1,.59,.19,.17*(1-fraction)))
            draw_arc(origin,55+485*fraction,PI,TAU,60,
                Color(1,.81,.34,.76*(1-fraction)),7,true)
            for branch in range(17):
                var direction:float=-1.0 if branch%2 else 1.0
                var max_reach:float=(40+float(branch%5)*48)*fraction
                var y:float=540+float(branch%3)*18
                var x:float=origin.x+direction*max_reach
                draw_line(origin,Vector2(x,y),Color(1,.60,.25,.9),4,true)
                draw_line(Vector2(x,y),Vector2(x+direction*16,y+14),
                    Color(1,.83,.41,.72),3,true)
            for spark in range(35):
                var angle:float=TAU*float(spark)/35
                var p:Vector2=origin+Vector2.from_angle(angle)*fraction*(50+spark%9*9)
                draw_circle(p,2+float(spark%3),Color(1,.81,.37,.85*(1-fraction)))
    if _phase2_started:
        var t:float=clampf(_collapse_elapsed/COLLAPSE_DURATION,0,1)
        draw_rect(Rect2(4860,531,740,161),Color("171018"))
        if not _phase2_landed:
            for i in range(_collapse_fragments.size()):
                var original:Vector2=_collapse_fragments[i]
                var speed:float=.6+float(i%5)*.12
                var fall_y:float=original.y+950*t*t*speed
                var xx:float=original.x+sin(t*8+i)*float(5+i%5)*3
                draw_colored_polygon(PackedVector2Array([
                    Vector2(xx-20,fall_y),Vector2(xx+13,fall_y+7),
                    Vector2(xx+4,fall_y+28),Vector2(xx-14,fall_y+21)
                ]),Color(.4+.1*(i%3),.24,.20,1-t*.35))
    if _boss_started and is_instance_valid(first_smith) and not _boss_dead:
        if first_smith.entrance_playing:
            var t:float=first_smith.entrance_elapsed/first_smith.ENTRANCE_DURATION
            for i in range(28):
                var angle:float=TAU*float(i)/28+_field_clock*.4
                var center:=Vector2(5170,250)
                var radius:float=310*(1-t)+65
                var pos:=center+Vector2.from_angle(angle)*radius
                draw_line(pos,pos+Vector2.from_angle(angle)*22,
                    Color(1,.71,.39,.72*(1-t)),4,true)
        if _impact_flash>0:
            var power:float=_impact_flash/1.1
            for ring in range(4):
                draw_arc(Vector2(5170,500),95+float(ring)*55+(1-power)*240,
                    PI,TAU,60,Color(1,.61,.32,.66*power),5,true)
