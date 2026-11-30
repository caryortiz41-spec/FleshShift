extends Node2D
const CHAPTER_COMPLETION_ART=preload("res://chapter_completion_art.gd")
const HUD_STYLE = preload("res://hud_style.gd")
## World IV first playable horizontal fungal kingdom.
const PLAYER_SCRIPT = preload("res://player.gd")
const SCENERY = preload("res://spore_world.gd")
const FOE = preload("res://spore_enemy.gd")
const QUEEN = preload("res://spore_queen.gd")
const PICKUP = preload("res://spore_pickup.gd")
const HEART = preload("res://health_heart.gd")
const LIME = preload("res://lime_bomb.gd")
const CONTROLS = preload("res://controls_menu.gd")
const BOSS_UI = preload("res://boss_presentation.gd")
const PROGRESS = preload("res://progress.gd")
const SHELF = preload("res://spore_platform.gd")
const CHECKPOINT_VISUAL = preload("res://spore_checkpoint.gd")
const WIDTH := 5100.0
const CHECKPOINTS := [Vector2(130,490),Vector2(1390,490),Vector2(2490,490),Vector2(4025,490),Vector2(4545,490)]
const PLATFORMS := [
    Rect2(0,535,1020,155),Rect2(1100,535,1240,155),Rect2(2440,535,960,155),
    Rect2(410,426,190,18),Rect2(720,348,225,18),Rect2(1110,404,200,18),
    Rect2(1540,361,205,18),Rect2(1900,419,225,18),Rect2(2290,340,195,18),
    Rect2(2680,410,210,18),
    # Extended traversal: two gaps, overhead routes, and a final boss approach.
    Rect2(3280,535,560,155),Rect2(3950,535,400,155),
    Rect2(4460,535,650,155),Rect2(3765,423,215,18),
    Rect2(4150,355,205,18),Rect2(4420,412,225,18),
    Rect2(4660,337,200,18),
]
const SPORE_CLOUDS := [
    Rect2(620,437,160,97),Rect2(1650,445,180,90),
    Rect2(2110,444,180,91),Rect2(2580,444,130,90)
]
var player: CharacterBody2D
var progress: Dictionary
var queen: Node2D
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
var _entrance_impact_done := false
var _root_impact := 0.0
var _boss_dead := false
var _stage_complete := false
var _victory_notice := 0.0
var _unlock_saved := false
var _unlock_notice := 0.0
var _return_held := false
var _finish_held := false
var _cloud_clock := 0.0
var _cloud_damage_clock := 0.0

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input()
    progress = PROGRESS.load_progress()
    _checkpoint = clampi(int(progress.get("spore_checkpoint",0)),0,4)
    scenery = Node2D.new()
    scenery.set_script(SCENERY)
    scenery.z_index = -8
    scenery.name = "SporeEmpireScenery"
    add_child(scenery)
    for r in PLATFORMS:
        _make_platform(r)
    var extension_art:=Node2D.new()
    extension_art.name="ExpandedTraversalScenery"
    extension_art.set_script(preload("res://extended_corridor_art.gd"))
    extension_art.position=Vector2(3400,0)
    extension_art.region_color=Color("9cd78b")
    extension_art.biome="spore"
    extension_art.z_index=-6
    add_child(extension_art)
    var armored_0:CharacterBody2D=CharacterBody2D.new()
    armored_0.set_script(preload("res://armored_reliquary.gd"))
    armored_0.position=Vector2(3640,487)
    armored_0.facing=-1.0
    armored_0.name="IronReliquary1"
    add_child(armored_0)
    armored_0.defeated.connect(_on_foe_defeated)
    var armored_1:CharacterBody2D=CharacterBody2D.new()
    armored_1.set_script(preload("res://armored_reliquary.gd"))
    armored_1.position=Vector2(4270,487)
    armored_1.facing=1.0
    armored_1.name="IronReliquary2"
    add_child(armored_1)
    armored_1.defeated.connect(_on_foe_defeated)
    var hazard_0:Node2D=Node2D.new()
    hazard_0.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_0.style=0
    hazard_0.position=Vector2(3435,530)
    hazard_0.name="ExtendedHazard1"
    add_child(hazard_0)
    var hazard_1:Node2D=Node2D.new()
    hazard_1.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_1.style=2
    hazard_1.position=Vector2(4155,530)
    hazard_1.name="ExtendedHazard2"
    add_child(hazard_1)
    for i in range(1,CHECKPOINTS.size()):
        var marker := Node2D.new()
        marker.set_script(CHECKPOINT_VISUAL)
        marker.position=CHECKPOINTS[i]+Vector2(0,23)
        marker.name="SporeCheckpoint%d" % i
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
        _unlock_saved = true
    else:
        var pickup := Node2D.new()
        pickup.set_script(PICKUP)
        pickup.position = Vector2(900,311)
        pickup.name = "SporeCore"
        add_child(pickup)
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
    _spawn_enemies()
    queen = Node2D.new()
    queen.set_script(QUEEN)
    queen.name = "SporeQueen"
    queen.position = Vector2(4780,481)
    add_child(queen)
    queen.defeated.connect(_on_queen_defeated)
    queen.entrance_finished.connect(_on_queen_entrance_finished)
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
    boss_ui.name="SporeQueenPresentation"
    boss_ui.boss_title="THE SPORE QUEEN"
    boss_ui.title_fill=Color("c1fc92")
    boss_ui.meter_fill=Color("a7d777")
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
    for spec in [[390.0,0],[810.0,1],[1210.0,0],[1520.0,1],
        [1800.0,0],[2000.0,1],[2220.0,0],[2550.0,1],[2745.0,0]]:
        var foe := CharacterBody2D.new()
        foe.set_script(FOE)
        foe.kind=int(spec[1])
        foe.position=Vector2(float(spec[0]),487)
        foe.name="Capcrawler" if foe.kind==0 else "SporeSpitter"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

    # New meaningful encounters across both extra traversal sections.
    for x in [3620.0,3780.0,4130.0,4250.0,4510.0]:
        var foe := CharacterBody2D.new()
        foe.set_script(FOE)
        foe.kind=int(x/100)%2
        foe.position=Vector2(x,487 if "spore"=="spore" else 370)
        foe.name="ExtendedSporeFoe"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

func _on_foe_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"]=player.parasite_xp
        PROGRESS.save_progress(progress)

func _on_queen_entrance_finished() -> void:
    if not _boss_dead:
        boss_ui.start_intro()

func _start_boss_combat() -> void:
    if is_instance_valid(queen) and queen.entrance_complete:
        queen.active=true

func _on_queen_defeated(_xp: int) -> void:
    _boss_dead=true
    _victory_notice=5.0
    boss_ui.explode()
    progress["spore_queen_defeated"]=true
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
    _cloud_clock+=delta
    if _boss_started and not _boss_dead and is_instance_valid(queen) and queen.entrance_playing:
        if not _entrance_impact_done and queen.entrance_elapsed>=2.8:
            _entrance_impact_done=true
            _root_impact=1.2
    _root_impact=maxf(0.0,_root_impact-delta)
    _cloud_damage_clock=maxf(0.0,_cloud_damage_clock-delta)
    if player.spore_unlocked and not _unlock_saved:
        _unlock_saved=true
        _unlock_notice=5.0
        progress["spore"]=true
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
            progress["spore_checkpoint"]=i
            PROGRESS.save_progress(progress)
    if _cloud_damage_clock<=0.0 and player.form_name!="Spore Titan":
        for cloud in SPORE_CLOUDS:
            if cloud.has_point(player.global_position):
                player.take_damage(7.0)
                _cloud_damage_clock=1.25
                break
    if not _boss_started and player.global_position.x>=4615.0:
        _boss_started=true
        _entrance_impact_done=false
        queen.begin_entrance()
    if _boss_started and is_instance_valid(queen):
        boss_ui.set_boss_health(queen.health,queen.MAX_HEALTH)
    if Input.is_action_just_pressed("pause"):
        controls.open_menu()
        return
    if Input.is_action_just_pressed("restart"):
        get_tree().reload_current_scene()
        return
    if player.global_position.y>815:
        player._respawn_after_defeat()
    form_label.text="WORLD IV / "+player.form_name.to_upper()
    heart.set_health(player.health,player.max_health)
    super_bar.value=player.charge
    if player.morph_lock_remaining>0:
        ability_label.text="HUMAN LAST STAND / SHIFT DODGE / MORPH LOCK %.0fs" % ceilf(player.morph_lock_remaining)
    elif player.form_name=="Human":
        ability_label.text="HUMAN / J CHAIN MORNING STAR / SHIFT DODGE / 1-9/0 HERO / K CYCLE"
    elif player.form_name=="Spore Titan":
        ability_label.text="SPORE TITAN / L MYCELIUM UPRISING / IMMUNE TO SPORE CLOUDS"
    else:
        ability_label.text="FIND THE SPORE CORE / DODGE POISON CLOUDS"
    if player.morph_lock_remaining<=0 and player.form_name!="Human":
        ability_label.text=player.basic_attack_hint()
    status_label.text="THE SPORE EMPIRE / T: OCEAN / E: EXIT AFTER QUEEN"
    if _unlock_notice>0:
        status_label.text="SPORE TITAN UNLOCKED! PRESS K TO MORPH / L MYCELIUM UPRISING"
    elif _boss_started and not _boss_dead and queen.entrance_playing:
        status_label.text="THE MYCELIUM AWAKENS... SOMETHING ENORMOUS IS GROWING!"
    elif _boss_started and not _boss_dead:
        status_label.text="THE SPORE QUEEN / J ATTACK / L SUPER / DODGE PULSE"
    elif _victory_notice>0:
        status_label.text="THE SPORE QUEEN HAS FALLEN! EXIT AT THE FAR RIGHT (E)"
    if player.shared_super_remaining>0.0 and player.morph_lock_remaining<=0.0:
        ability_label.text+=" / SUPER %.1fs" % player.shared_super_remaining
    if Input.is_key_pressed(KEY_T) and not _return_held:
        get_tree().call_deferred("change_scene_to_file","res://ocean.tscn")
    _return_held=Input.is_key_pressed(KEY_T)
    var finish_pressed := Input.is_key_pressed(KEY_E)
    if _boss_dead and player.global_position.x>=4950 and finish_pressed and not _finish_held:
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
    txt.text="WORLD IV COMPLETE\nTHE SPORE EMPIRE\n\nTHE SPORE QUEEN HAS FALLEN\n\nWORLD V: THE UPSIDE-DOWN KINGDOM AWAITS\n\nENTER: WORLD V / ESC: RETURN TO THE OCEAN ABOVE"
    var chapter_art:Control=CHAPTER_COMPLETION_ART.new()
    chapter_art.configure(3)
    shade.add_child(chapter_art)
    shade.add_child(txt)
    get_tree().paused=true

func _unhandled_key_input(event: InputEvent) -> void:
    if not _stage_complete or not event is InputEventKey:
        return
    if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        get_tree().paused=false
        var next_scene := "res://ocean.tscn" if event.keycode==KEY_ESCAPE else "res://gravity.tscn"
        get_tree().call_deferred("change_scene_to_file",next_scene)

func _draw() -> void:
    # Roots convulse before the Queen erupts through the cavern floor.
    if _boss_started and not _boss_dead and is_instance_valid(queen):
        if queen.entrance_playing:
            var t: float = queen.entrance_elapsed/queen.ENTRANCE_DURATION
            var rumble: float = .6+.35*sin(_cloud_clock*18)
            var expansion: float=clampf((t-.08)/.66,0,1)
            for i in range(18):
                var x: float=2920.0+float(i)*21.0
                var root_height: float=expansion*(65.0+float(i%5)*33.0)
                var sway: float=sin(_cloud_clock*7+i)*11.0
                draw_line(Vector2(x,535),Vector2(x+sway,535-root_height),
                    Color(.53,.82,.4,rumble*.45),4.0+float(i%3),true)
            for i in range(55):
                var x: float=2870+fposmod(float(i)*73.0,470)
                var y: float=515-fposmod(float(i)*41.0+t*420,280)
                draw_circle(Vector2(x,y),2.5+float(i%4),
                    Color(.71,1,.48,(1-t*.45)*.5))
            draw_arc(Vector2(4780,520),70.0+expansion*220,PI,TAU,60,
                Color(.78,1,.54,(1-t)*.7),5,true)
        if _root_impact>0:
            var brightness: float=_root_impact/1.2
            for ring in range(3):
                draw_arc(Vector2(4780,530),100+float(ring)*80+(1-brightness)*200,
                    PI,TAU,56,Color(.71,1,.45,.67*brightness),5,true)
    # Mushroom spores telegraph damaging environmental zones.
    for i in range(SPORE_CLOUDS.size()):
        var r: Rect2 = SPORE_CLOUDS[i]
        var pulse := .55+.22*sin(_cloud_clock*2.5+i)
        draw_rect(r,Color(.50,.78,.25,.11*pulse))
        for j in range(17):
            var x := r.position.x+fposmod(float(j)*41.0+_cloud_clock*13.0,r.size.x)
            var y := r.position.y+fposmod(float(j)*59.0-_cloud_clock*(15.0+j%3*6.0),r.size.y)
            draw_circle(Vector2(x,y),4.0+float(j%3),Color(.72,1,.45,.30*pulse))
        draw_line(Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.end.y),
            Color(.64,1,.37,.7*pulse),3,true)
    if _boss_dead:
        for i in range(11):
            var pos := Vector2(3020+float(i%4)*42.0,410+float(i/4)*26.0)
            draw_circle(pos,5+sin(_cloud_clock*3+i)*2,Color(.45,1,.44,.35))
