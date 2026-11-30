extends Node2D
const CHAPTER_COMPLETION_ART=preload("res://chapter_completion_art.gd")
const HUD_STYLE = preload("res://hud_style.gd")
## World V: The Upside-Down Kingdom with a cinematic falling throne.
const PLAYER_SCRIPT = preload("res://player.gd")
const SCENERY = preload("res://gravity_world.gd")
const FOE = preload("res://gravity_enemy.gd")
const QUEEN = preload("res://inverted_monarch.gd")
const PICKUP = preload("res://gravity_pickup.gd")
const HEART = preload("res://health_heart.gd")
const LIME = preload("res://lime_bomb.gd")
const CONTROLS = preload("res://controls_menu.gd")
const BOSS_UI = preload("res://boss_presentation.gd")
const PROGRESS = preload("res://progress.gd")
const SHELF = preload("res://spore_platform.gd")
const CHECKPOINT_VISUAL = preload("res://gravity_checkpoint.gd")
const FORGOTTEN_ELEVATOR = preload("res://forgotten_elevator.gd")
const WIDTH := 5200.0
const CHECKPOINTS := [Vector2(130,490),Vector2(1420,490),Vector2(2550,490),Vector2(4125,490),Vector2(4645,490)]
const PLATFORMS := [
    Rect2(0,535,1060,155),Rect2(1140,535,1260,155),Rect2(2480,535,1020,155),
    Rect2(360,423,210,18),Rect2(750,338,220,18),Rect2(1160,407,210,18),
    Rect2(1550,365,230,18),Rect2(1950,415,230,18),Rect2(2310,340,210,18),
    Rect2(2680,392,230,18),
    # Extended traversal: two gaps, overhead routes, and a final boss approach.
    Rect2(3380,535,560,155),Rect2(4050,535,400,155),
    Rect2(4560,535,650,155),Rect2(3865,423,215,18),
    Rect2(4250,355,205,18),Rect2(4520,412,225,18),
    Rect2(4760,337,200,18),
]
const GRAVITY_FIELDS := [
    Rect2(570,145,200,365),Rect2(1590,165,185,350),
    Rect2(2070,175,170,340),Rect2(2620,145,165,365)
]
var player: CharacterBody2D
var progress: Dictionary
var monarch: Node2D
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
var forgotten_elevator: Node2D
var _elevator_use_held := false


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input()
    progress = PROGRESS.load_progress()
    _checkpoint = clampi(int(progress.get("gravity_checkpoint",0)),0,4)
    scenery = Node2D.new()
    scenery.set_script(SCENERY)
    scenery.z_index = -8
    scenery.name = "UpsideDownKingdomScenery"
    add_child(scenery)
    for r in PLATFORMS:
        _make_platform(r)
    var extension_art:=Node2D.new()
    extension_art.name="ExpandedTraversalScenery"
    extension_art.set_script(preload("res://extended_corridor_art.gd"))
    extension_art.position=Vector2(3500,0)
    extension_art.region_color=Color("b8a1f4")
    extension_art.biome="gravity"
    extension_art.z_index=-6
    add_child(extension_art)
    var hazard_0:Node2D=Node2D.new()
    hazard_0.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_0.style=2
    hazard_0.position=Vector2(3665,530)
    hazard_0.name="ExtendedHazard1"
    add_child(hazard_0)
    var hazard_1:Node2D=Node2D.new()
    hazard_1.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_1.style=1
    hazard_1.position=Vector2(4255,530)
    hazard_1.name="ExtendedHazard2"
    add_child(hazard_1)
    for i in range(1,CHECKPOINTS.size()):
        var marker := Node2D.new()
        marker.set_script(CHECKPOINT_VISUAL)
        marker.position=CHECKPOINTS[i]+Vector2(0,23)
        marker.name="GravityCheckpoint%d" % i
        marker.biome=1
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
        _unlock_saved = true
    else:
        var pickup := Node2D.new()
        pickup.set_script(PICKUP)
        pickup.position = Vector2(840,301)
        pickup.name = "GravityCrown"
        add_child(pickup)
    if bool(progress.get("boss_defeated",false)):
        player.apply_boss_reward()
    if bool(progress.get("dollmaker_defeated",false)):
        player.apply_toybox_reward()
    _spawn_enemies()
    forgotten_elevator=Node2D.new()
    forgotten_elevator.set_script(FORGOTTEN_ELEVATOR)
    forgotten_elevator.position=Vector2(1875,510)
    add_child(forgotten_elevator)
    monarch = Node2D.new()
    monarch.set_script(QUEEN)
    monarch.name = "InvertedMonarch"
    monarch.position = Vector2(4850,481)
    add_child(monarch)
    monarch.defeated.connect(_on_monarch_defeated)
    monarch.entrance_finished.connect(_on_monarch_entrance_finished)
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
    boss_ui.name="InvertedMonarchPresentation"
    boss_ui.boss_title="THE INVERTED MONARCH"
    boss_ui.title_fill=Color("e1caff")
    boss_ui.meter_fill=Color("ad8cdf")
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
    for x in [410.0,805.0,1220.0,1530.0,1840.0,2040.0,2290.0,2540.0,2835.0]:
        var foe := Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2(x,370)
        foe.name="GravitySentry"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

    # New meaningful encounters across both extra traversal sections.
    for x in [3720.0,3880.0,4230.0,4350.0,4610.0]:
        var foe := Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2(x,487 if "gravity"=="spore" else 370)
        foe.name="ExtendedGravityFoe"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

func _on_foe_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"]=player.parasite_xp
        PROGRESS.save_progress(progress)

func _on_monarch_entrance_finished() -> void:
    # Hold the first attack until the chrome boss title docks.
    if not _boss_dead:
        boss_ui.start_intro()

func _start_boss_combat() -> void:
    if is_instance_valid(monarch) and monarch.entrance_complete:
        monarch.active=true

func _on_monarch_defeated(_xp: int) -> void:
    _boss_dead=true
    _victory_notice=5.0
    boss_ui.explode()
    progress["inverted_monarch_defeated"]=true
    PROGRESS.save_progress(progress)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer=8
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position=Vector2(12,13)
    panel.custom_minimum_size=Vector2(400,112)
    layer.add_child(panel)
    HUD_STYLE.apply_panel(panel)
    var row := HBoxContainer.new()
    panel.add_child(row)
    heart=Control.new()
    heart.set_script(HEART)
    row.add_child(heart)
    var stack := VBoxContainer.new()
    row.add_child(stack)
    form_label=Label.new()
    stack.add_child(form_label)
    HUD_STYLE.apply_form_label(form_label)
    super_bar=ProgressBar.new()
    super_bar.custom_minimum_size=Vector2(240,11)
    stack.add_child(super_bar)
    ability_label=Label.new()
    stack.add_child(ability_label)
    HUD_STYLE.apply_ability_label(ability_label)
    status_label=Label.new()
    status_label.position=Vector2(20,150)
    layer.add_child(status_label)
    HUD_STYLE.apply_status_label(status_label)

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
    if _boss_started and not _boss_dead and is_instance_valid(monarch):
        if monarch.entrance_playing:
            _entrance_clock=monarch.entrance_elapsed
            if not _entrance_impact_done and _entrance_clock>=2.85:
                _entrance_impact_done=true
                _impact_flash=1.1
        _impact_flash=maxf(0.0,_impact_flash-delta)
    
    if player.gravity_unlocked and not _unlock_saved:
        _unlock_saved=true
        _unlock_notice=5.0
        progress["gravity"]=true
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
            progress["gravity_checkpoint"]=i
            PROGRESS.save_progress(progress)
    player.gravity_lift=false
    for field in GRAVITY_FIELDS:
        if field.has_point(player.global_position):
            player.gravity_lift=true
            break
    if not _boss_started and player.global_position.x>=4715.0:
        _boss_started=true
        _entrance_impact_done=false
        monarch.begin_entrance()
    if _boss_started and is_instance_valid(monarch):
        boss_ui.set_boss_health(monarch.health,monarch.MAX_HEALTH)
    if Input.is_action_just_pressed("pause"):
        controls.open_menu()
        return
    if Input.is_action_just_pressed("restart"):
        get_tree().reload_current_scene()
        return
    if player.global_position.y>815:
        player._respawn_after_defeat()
    form_label.text="WORLD V / "+player.form_name.to_upper()
    heart.set_health(player.health,player.max_health)
    super_bar.value=player.charge
    if player.morph_lock_remaining>0:
        ability_label.text="HUMAN LAST STAND / SHIFT DODGE / MORPH LOCK %.0fs" % ceilf(player.morph_lock_remaining)
    elif player.form_name=="Gravity Beast":
        ability_label.text="GRAVITY BEAST / L GRAVITY COLLAPSE / FLOAT THROUGH LIFT FIELDS"
    else:
        ability_label.text="HUMAN SHIFT DODGE / 1-9/0 HERO / K CYCLE / LIFT FIELDS REVERSE GRAVITY"
    if player.morph_lock_remaining<=0 and player.form_name!="Human":
        ability_label.text=player.basic_attack_hint()
    status_label.text="THE UPSIDE-DOWN KINGDOM / T: SPORE EMPIRE / E: EXIT AFTER MONARCH"
    var near_lift:bool=forgotten_elevator.near_player(player)
    var elevator_e:bool=Input.is_key_pressed(KEY_E)
    if near_lift and elevator_e and not _elevator_use_held:
        forgotten_elevator.interact(bool(progress.get("library_secret_found",false)))
    _elevator_use_held=elevator_e
    if near_lift:
        if forgotten_elevator.response_remaining>0:
            status_label.text=forgotten_elevator.response
        else:
            status_label.text="A LIFT WITH NO THIRTEENTH BUTTON / PRESS E TO INSPECT"
    if _unlock_notice>0:
        status_label.text="GRAVITY BEAST UNLOCKED! PRESS 9 / L GRAVITY COLLAPSE"
    elif _boss_started and not _boss_dead and monarch.entrance_playing:
        status_label.text="THE KINGDOM IS TURNING... THE INVERTED MONARCH DESCENDS!"
    elif _boss_started and not _boss_dead:
        status_label.text="THE INVERTED MONARCH / J ATTACK / L SUPER / EVADE GRAVITY RINGS"
    elif _victory_notice>0:
        status_label.text="THE INVERTED MONARCH HAS FALLEN! EXIT AT THE FAR RIGHT (E)"
    if player.shared_super_remaining>0.0 and player.morph_lock_remaining<=0.0:
        ability_label.text+=" / SUPER %.1fs" % player.shared_super_remaining
    if Input.is_key_pressed(KEY_T) and not _return_held:
        get_tree().call_deferred("change_scene_to_file","res://spore.tscn")
    _return_held=Input.is_key_pressed(KEY_T)
    var finish_pressed := Input.is_key_pressed(KEY_E)
    if _boss_dead and player.global_position.x>=5040 and finish_pressed and not _finish_held:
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
    txt.text="WORLD V COMPLETE\nTHE UPSIDE-DOWN KINGDOM\n\nTHE INVERTED MONARCH HAS FALLEN\n\nWORLD VI: LIBRARY OF LOST REALITIES AWAITS\n\nENTER: WORLD VI / ESC: RETURN TO THE SPORE EMPIRE"
    var chapter_art:Control=CHAPTER_COMPLETION_ART.new()
    chapter_art.configure(4)
    shade.add_child(chapter_art)
    shade.add_child(txt)
    get_tree().paused=true

func _unhandled_key_input(event: InputEvent) -> void:
    if not _stage_complete or not event is InputEventKey:
        return
    if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        get_tree().paused=false
        var next_scene := "res://spore.tscn" if event.keycode==KEY_ESCAPE else "res://library.tscn"
        get_tree().call_deferred("change_scene_to_file",next_scene)

func _draw() -> void:
    if _boss_started and is_instance_valid(monarch) and not _boss_dead:
        # The palace peels away from its own ceiling as the throne falls.
        if monarch.entrance_playing:
            var t: float=monarch.entrance_elapsed/monarch.ENTRANCE_DURATION
            var pulse: float=.36+.25*sin(_field_clock*13.0)
            for i in range(8):
                var x: float=2900.0+float(i)*63.0
                var drop: float=t*245.0*(.65+float(i%3)*.16)
                draw_colored_polygon(PackedVector2Array([
                    Vector2(x,-145+drop),Vector2(x+18,-168+drop),
                    Vector2(x+36,-144+drop),Vector2(x+30,-109+drop),
                    Vector2(x+8,-112+drop)
                ]),Color(.78,.69,1,.32))
            for ring in range(3):
                var radius: float=145.0+float(ring)*80.0+t*180.0
                draw_arc(Vector2(4850,8),radius,PI*.09,PI*.91,58,
                    Color(.83,.65,1,pulse*(1-t)),3.5,true)
        if _impact_flash>0.0:
            var intensity: float=_impact_flash/1.1
            draw_circle(Vector2(4850,495),315*(1-intensity)+55,
                Color(.88,.68,1,.19*intensity))
            for ring in range(4):
                draw_arc(Vector2(4850,510),110+float(ring)*85+(1-intensity)*270,
                    PI*.12,PI*.88,70,Color(.92,.74,1,.6*intensity),5,true)
    for i in range(GRAVITY_FIELDS.size()):
        var region: Rect2=GRAVITY_FIELDS[i]
        var intensity:=.6+.25*sin(_field_clock*3.0+i)
        draw_rect(region,Color(.7,.53,1,.09*intensity))
        draw_line(Vector2(region.position.x,region.end.y),
            Vector2(region.end.x,region.end.y),Color(.86,.66,1,.8*intensity),4,true)
        for j in range(25):
            var px:=region.position.x+fposmod(float(j)*37.0,region.size.x)
            var py:=region.position.y+fposmod(float(j)*61.0-_field_clock*45.0,region.size.y)
            draw_circle(Vector2(px,py),3+float(j%3),Color(.88,.76,1,.35*intensity))
    if _boss_dead:
        for i in range(12):
            draw_circle(Vector2(3130+float(i%4)*30,390+float(i/4)*24),
                5+2*sin(_field_clock*3+i),Color(.82,.67,1,.35))
