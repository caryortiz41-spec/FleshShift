extends Node2D
const CHAPTER_COMPLETION_ART=preload("res://chapter_completion_art.gd")
## World VI: The Library of Lost Realities.
const HUD_STYLE = preload("res://hud_style.gd")
const PLAYER_SCRIPT = preload("res://player.gd")
const SCENERY = preload("res://library_world.gd")
const FOE = preload("res://library_enemy.gd")
const QUEEN = preload("res://unwritten_author.gd")
const PICKUP = preload("res://ink_pickup.gd")
const HEART = preload("res://health_heart.gd")
const LIME = preload("res://lime_bomb.gd")
const CONTROLS = preload("res://controls_menu.gd")
const BOSS_UI = preload("res://boss_presentation.gd")
const PROGRESS = preload("res://progress.gd")
const SHELF = preload("res://spore_platform.gd")
const CHECKPOINT_VISUAL = preload("res://gravity_checkpoint.gd")
const ENTRY_BLOB = preload("res://library_ink_blob.gd")
const INK_SHAKE = preload("res://library_ink_shake.gd")
const SCREEN_INK = preload("res://library_screen_ink.gd")
const INK_BOMBER = preload("res://library_ink_bomber.gd")
const REWRITE_TOME = preload("res://library_rewrite_tome.gd")
const GRAVITY_TOME = preload("res://library_gravity_tome.gd")
const SECRET_CHAPTER = preload("res://library_secret_chapter.gd")
const WIDTH := 5260.0
const CHECKPOINTS := [Vector2(130,490),Vector2(1450,490),Vector2(2560,490),Vector2(4185,490),Vector2(4705,490)]
const PLATFORMS := [
    Rect2(0,535,1060,155),Rect2(1140,535,1260,155),Rect2(2480,535,1020,155),
    Rect2(360,423,210,18),Rect2(750,338,220,18),Rect2(1160,407,210,18),
    Rect2(1550,365,230,18),Rect2(1950,415,230,18),Rect2(2310,340,210,18),
    Rect2(2680,392,230,18),
    # Extended traversal: two gaps, overhead routes, and a final boss approach.
    Rect2(3440,535,560,155),Rect2(4110,535,400,155),
    Rect2(4620,535,650,155),Rect2(3925,423,215,18),
    Rect2(4310,355,205,18),Rect2(4580,412,225,18),
    Rect2(4820,337,200,18),
]
const INK_PASSAGES := [
    Rect2(580,225,205,300),Rect2(1600,225,170,300),
    Rect2(2120,225,160,300),Rect2(2650,225,160,300)
]
var player: CharacterBody2D
var progress: Dictionary
var author: Node2D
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
var _ink_clock := 0.0
var _entry_blob: Node2D
var _intro_active := false
var _spit_flight := 0.0
var _shaking := false
var _shake_complete := false
var _blob_escaped := false
var _ink_overlay: Control
var _intro_splash_fired := false
var _rewrite_tomes: Array[Node2D] = []
var _rewrite_press_held := false
var _rewrite_notice := 0.0
var _gravity_tome: Node2D
var _gravity_launch_pending := false
var _secret_chapter: Node2D
var _secret_travel := 0.0
var _inside_secret := false
var _secret_notice := 0.0


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_input()
    progress = PROGRESS.load_progress()
    _checkpoint = clampi(int(progress.get("library_checkpoint",0)),0,4)
    scenery = Node2D.new()
    scenery.set_script(SCENERY)
    scenery.z_index = -8
    scenery.name = "LostLibraryScenery"
    add_child(scenery)
    for r in PLATFORMS:
        _make_platform(r)
    var extension_art:=Node2D.new()
    extension_art.name="ExpandedTraversalScenery"
    extension_art.set_script(preload("res://extended_corridor_art.gd"))
    extension_art.position=Vector2(3560,0)
    extension_art.region_color=Color("a8b3df")
    extension_art.biome="library"
    extension_art.z_index=-6
    add_child(extension_art)
    var hazard_0:Node2D=Node2D.new()
    hazard_0.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_0.style=2
    hazard_0.position=Vector2(3725,530)
    hazard_0.name="ExtendedHazard1"
    add_child(hazard_0)
    var hazard_1:Node2D=Node2D.new()
    hazard_1.set_script(preload("res://extended_encounter_hazard.gd"))
    hazard_1.style=0
    hazard_1.position=Vector2(4315,530)
    hazard_1.name="ExtendedHazard2"
    add_child(hazard_1)
    _spawn_rewrite_tomes()
    _spawn_gravity_tome()
    _spawn_secret_chapter()
    for i in range(1,CHECKPOINTS.size()):
        var marker := Node2D.new()
        marker.set_script(CHECKPOINT_VISUAL)
        marker.position=CHECKPOINTS[i]+Vector2(0,23)
        marker.name="LibraryCheckpoint%d" % i
        marker.biome=2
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
    if bool(progress.get("library_secret_found",false)):
        _secret_chapter.fragment_found=true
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
    if bool(progress.get("ink",false)):
        _unlock_saved=true
    else:
        var pickup := Node2D.new()
        pickup.set_script(PICKUP)
        pickup.position = Vector2(860,296)
        pickup.name = "InkTome"
        add_child(pickup)
    if bool(progress.get("boss_defeated",false)):
        player.apply_boss_reward()
    if bool(progress.get("dollmaker_defeated",false)):
        player.apply_toybox_reward()
    _spawn_enemies()
    if _checkpoint==0:
        _start_entry_cinematic()
    author = Node2D.new()
    author.set_script(QUEEN)
    author.name = "UnwrittenAuthor"
    author.position = Vector2(4890,481)
    add_child(author)
    author.defeated.connect(_on_author_defeated)
    author.entrance_finished.connect(_on_author_entrance_finished)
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
    var ink_layer := CanvasLayer.new()
    ink_layer.layer=22
    add_child(ink_layer)
    _ink_overlay=Control.new()
    _ink_overlay.set_script(SCREEN_INK)
    _ink_overlay.name="InkOnCamera"
    ink_layer.add_child(_ink_overlay)
    var presentation_layer := CanvasLayer.new()
    presentation_layer.layer=19
    add_child(presentation_layer)
    boss_ui=Control.new()
    boss_ui.set_script(BOSS_UI)
    boss_ui.name="UnwrittenAuthorPresentation"
    boss_ui.boss_title="THE UNWRITTEN AUTHOR"
    boss_ui.title_fill=Color("e5d7ff")
    boss_ui.meter_fill=Color("a993dc")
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


func _start_entry_cinematic() -> void:
    _intro_active=true
    _blob_escaped=false
    _shake_complete=false
    _shaking=false
    _intro_splash_fired=false
    player.transport_locked=true
    player.visible=false
    player.global_position=Vector2(330,490)
    _entry_blob=Node2D.new()
    _entry_blob.set_script(ENTRY_BLOB)
    _entry_blob.name="LibraryInkBlob"
    add_child(_entry_blob)
    _entry_blob.player_spat.connect(_on_blob_spit)
    _entry_blob.escaped.connect(_on_blob_escape)

func _on_blob_spit() -> void:
    player.visible=true
    player.global_position=Vector2(335,445)
    # A short, messy arc lands near the spot where the hero shakes dry.
    player.velocity=Vector2(170,-120)
    _spit_flight=.55
    # The creature retreats while the protagonist is coated with ink.

func _on_blob_escape() -> void:
    _blob_escaped=true
    _finish_intro_if_ready()

func _begin_shake() -> void:
    if _shaking:
        return
    _shaking=true
    player.global_position=Vector2(430,490)
    player.velocity=Vector2.ZERO
    var effect:=Node2D.new()
    effect.name="InkShake"
    effect.set_script(INK_SHAKE)
    player.add_child(effect)
    effect.finished.connect(_on_shake_finished)
    # The vigorous first shake throws ink directly at the viewer. It teaches
    # the same non-lethal visibility effect as a proximity Ink Bomber.
    _intro_splash_fired=true
    _ink_overlay.splash(.85)

func _on_shake_finished() -> void:
    _shake_complete=true
    _finish_intro_if_ready()

func _finish_intro_if_ready() -> void:
    if not _blob_escaped or not _shake_complete:
        return
    player.transport_locked=false
    player.visible=true
    player.rotation=0.0
    player.velocity=Vector2.ZERO
    _intro_active=false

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

func _spawn_secret_chapter() -> void:
    _secret_chapter=Node2D.new()
    _secret_chapter.set_script(SECRET_CHAPTER)
    _secret_chapter.name="MisfiledBookshelf"
    add_child(_secret_chapter)
    _secret_chapter.fragment_collected.connect(_on_secret_fragment_collected)

func _on_secret_fragment_collected() -> void:
    progress["library_secret_found"]=true
    PROGRESS.save_progress(progress)
    player.health=player.max_health
    if player._form!=0:
        player._meters[player._form]=100.0
        player.charge=100.0
    _secret_notice=4.0

func _enter_secret() -> void:
    if _inside_secret:
        return
    if not _secret_chapter.opened:
        _secret_chapter.open_chapter()
        # Let the shelves slide away before moving the camera.
        _secret_travel=.7
        player.transport_locked=true
    else:
        _finish_secret_travel()

func _finish_secret_travel() -> void:
    _secret_travel=0.0
    _inside_secret=true
    player.global_position=_secret_chapter.ROOM_ENTRY
    player.velocity=Vector2.ZERO
    player.transport_locked=false

func _leave_secret() -> void:
    _inside_secret=false
    player.global_position=_secret_chapter.DOOR_POINT+Vector2(-62,0)
    player.velocity=Vector2.ZERO
    player.transport_locked=false

func _spawn_gravity_tome() -> void:
    _gravity_tome=Node2D.new()
    _gravity_tome.set_script(GRAVITY_TOME)
    _gravity_tome.position=Vector2(1550,510)
    _gravity_tome.name="GravityRewriteTome"
    add_child(_gravity_tome)
    _gravity_tome.rewritten.connect(_on_gravity_rewritten)

func _on_gravity_rewritten() -> void:
    _gravity_launch_pending=true
    _rewrite_notice=3.0

func _spawn_rewrite_tomes() -> void:
    # Each tome replaces missing paper with a permanent collidable page.
    # All are optional routes, so failing to interact never blocks progress.
    for spec in [
        [Vector2(1008,506),Rect2(1049,525,100,18)],
        [Vector2(2345,506),Rect2(2395,525,100,18)]
    ]:
        var tome:=Node2D.new()
        tome.set_script(REWRITE_TOME)
        tome.position=spec[0]
        tome.bridge_rect=spec[1]
        tome.name="RewriteTome%d" % _rewrite_tomes.size()
        add_child(tome)
        tome.rewritten.connect(_on_page_rewritten)
        _rewrite_tomes.append(tome)

func _nearest_rewrite_tome() -> Node2D:
    var nearest: Node2D=null
    var best:float=95.0
    for tome in _rewrite_tomes:
        if tome.activated:
            continue
        var distance:float=player.global_position.distance_to(tome.global_position)
        if distance<best:
            best=distance
            nearest=tome
    return nearest

func _on_page_rewritten() -> void:
    _rewrite_notice=3.0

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
    # These are close-range detonators, distinct from ranged Ink Scribes.
    for x in [955.0,1775.0,2530.0,2760.0]:
        var bomber:=Node2D.new()
        bomber.set_script(INK_BOMBER)
        bomber.name="InkBomber"
        bomber.position=Vector2(x,505)
        add_child(bomber)
        bomber.exploded.connect(_on_ink_bomber_exploded)
        bomber.defeated.connect(_on_foe_defeated)
    for x in [410.0,820.0,1250.0,1540.0,1860.0,2060.0,2310.0,2560.0,2850.0]:
        var foe := Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2(x,370)
        foe.name="InkScribe"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

    # New meaningful encounters across both extra traversal sections.
    for x in [3780.0,3940.0,4290.0,4410.0,4670.0]:
        var foe := Node2D.new()
        foe.set_script(FOE)
        foe.position=Vector2(x,487 if "library"=="spore" else 370)
        foe.name="ExtendedLibraryFoe"
        add_child(foe)
        foe.defeated.connect(_on_foe_defeated)

func _on_ink_bomber_exploded(power:float) -> void:
    _ink_overlay.splash(power)

func _on_foe_defeated(xp: int) -> void:
    if player.parasite_unlocked:
        player.add_mutation_xp(xp)
        player.on_enemy_defeated()
        progress["parasite_xp"]=player.parasite_xp
        PROGRESS.save_progress(progress)

func _on_author_entrance_finished() -> void:
    # Hold the first attack until the chrome boss title docks.
    if not _boss_dead:
        boss_ui.start_intro()

func _start_boss_combat() -> void:
    if is_instance_valid(author) and author.entrance_complete:
        author.active=true

func _on_author_defeated(_xp: int) -> void:
    _boss_dead=true
    _victory_notice=5.0
    boss_ui.explode()
    progress["unwritten_author_defeated"]=true
    PROGRESS.save_progress(progress)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer=8
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position=Vector2(12,13)
    panel.custom_minimum_size=Vector2(372,116)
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
    status_label.position=Vector2(18,145)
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
    if _intro_active:
        status_label.text="SPAT INTO THE LIBRARY / SHAKE THE INK OFF!"
        if _spit_flight>0:
            _spit_flight=maxf(0,_spit_flight-delta)
            player.global_position+=player.velocity*delta
            player.velocity.y+=750*delta
            if _spit_flight<=0:
                _begin_shake()
        return
    _victory_notice=maxf(0.0,_victory_notice-delta)
    _unlock_notice=maxf(0.0,_unlock_notice-delta)
    _ink_clock+=delta
    _rewrite_notice=maxf(0.0,_rewrite_notice-delta)
    _secret_notice=maxf(0.0,_secret_notice-delta)
    if _secret_travel>0:
        _secret_travel=maxf(0,_secret_travel-delta)
        if _secret_travel<=0:
            _finish_secret_travel()
        return
    if _inside_secret and not _secret_chapter.fragment_found and (
        player.global_position.distance_to(_secret_chapter.REWARD_POINT)<52):
        _secret_chapter.mark_fragment_found()
    var nearby_tome:Node2D=null if _inside_secret else _nearest_rewrite_tome()
    var use_pressed:bool=Input.is_key_pressed(KEY_E)
    var near_gravity:bool=_gravity_tome.can_activate() and (
        player.global_position.distance_to(_gravity_tome.global_position)<102.0)
    var near_secret_exit:bool=_inside_secret and (
        player.global_position.distance_to(_secret_chapter.ROOM_EXIT)<94.0)
    var near_secret_entrance:bool=not _inside_secret and (
        player.global_position.distance_to(_secret_chapter.DOOR_POINT)<82.0)
    if use_pressed and not _rewrite_press_held:
        if near_secret_exit:
            _leave_secret()
        elif near_secret_entrance:
            _enter_secret()
        elif nearby_tome!=null:
            nearby_tome.activate()
        elif near_gravity and not _inside_secret:
            _gravity_tome.activate()
    _rewrite_press_held=use_pressed
    if _boss_started and not _boss_dead and is_instance_valid(author):
        if author.entrance_playing:
            _entrance_clock=author.entrance_elapsed
            if not _entrance_impact_done and _entrance_clock>=2.85:
                _entrance_impact_done=true
                _impact_flash=1.1
        _impact_flash=maxf(0.0,_impact_flash-delta)
    
    if player.ink_unlocked and not _unlock_saved:
        _unlock_saved=true
        _unlock_notice=5.0
        progress["ink"]=true
        PROGRESS.save_progress(progress)
    for i in range(1,CHECKPOINTS.size()):
        if not _inside_secret and _checkpoint<i and player.global_position.x>=CHECKPOINTS[i].x:
            _checkpoint=i
            if i>=3:
                player.activate_extended_checkpoint(CHECKPOINTS[i])
            else:
                player.set_checkpoint(CHECKPOINTS[i])
            for marker_index in range(_checkpoint_lanterns.size()):
                _checkpoint_lanterns[marker_index].activated=marker_index+1<=_checkpoint
            progress["library_checkpoint"]=i
            PROGRESS.save_progress(progress)
    # The Falling Page temporarily reverses gravity inside its outlined area.
    # Outside it, normal physics always resumes even if the book remains open.
    player.gravity_lift=not _inside_secret and _gravity_tome.is_rewriting() and (
        _gravity_tome.field_rect.has_point(player.global_position))
    if _gravity_launch_pending:
        _gravity_launch_pending=false
        if player.gravity_lift:
            player.velocity.y=minf(player.velocity.y,-240.0)
    if not _inside_secret and not _boss_started and player.global_position.x>=4775.0:
        _boss_started=true
        _entrance_impact_done=false
        author.begin_entrance()
    if _boss_started and is_instance_valid(author):
        boss_ui.set_boss_health(author.health,author.MAX_HEALTH)
    if Input.is_action_just_pressed("pause"):
        controls.open_menu()
        return
    if Input.is_action_just_pressed("restart"):
        get_tree().reload_current_scene()
        return
    if player.global_position.y>815:
        player._respawn_after_defeat()
    form_label.text="WORLD VI / "+player.form_name.to_upper()
    heart.set_health(player.health,player.max_health)
    super_bar.value=player.charge
    if player.morph_lock_remaining>0:
        ability_label.text="HUMAN LAST STAND / SHIFT DODGE / MORPH LOCK %.0fs" % ceilf(player.morph_lock_remaining)
    elif player.form_name=="Ink Demon":
        ability_label.text="INK DEMON / L REWRITE REALITY / INK SHARD ATTACKS"
    else:
        ability_label.text="HUMAN SHIFT DODGE / 1-9/0 HERO / K CYCLE / FOLLOW THE INK"
    status_label.text="LIBRARY OF LOST REALITIES / T: KINGDOM / E: EXIT AFTER AUTHOR"
    if near_secret_exit:
        status_label.text="THE MISSING CHAPTER / PRESS E TO RETURN TO THE LIBRARY"
    elif near_secret_entrance:
        status_label.text="A BOOK IS OUT OF PLACE / PRESS E TO REWRITE THE SHELF"
    elif _inside_secret and not _secret_chapter.fragment_found:
        status_label.text="SECRET CHAPTER / FOLLOW THE GLOWING FRAGMENT"
    elif _secret_notice>0:
        status_label.text="MEMORY FRAGMENT FOUND / A PAGE REVEALS: 13"
    elif nearby_tome!=null:
        status_label.text="UNWRITTEN PAGE NEARBY / PRESS E TO REWRITE THE BRIDGE"
    elif near_gravity:
        status_label.text="THE FALLING PAGE / PRESS E TO REVERSE GRAVITY IN THE VIOLET FIELD"
    elif player.gravity_lift:
        status_label.text="REALITY REWRITTEN! GRAVITY FLOWS UP / %.1fs" % _gravity_tome.active_remaining
    elif _rewrite_notice>0:
        status_label.text="REALITY REWRITTEN / THE LIBRARY CHANGED A PHYSICAL LAW"
    if _unlock_notice>0:
        status_label.text="INK DEMON UNLOCKED! PRESS 0 / L REWRITE REALITY"
    elif _boss_started and not _boss_dead and author.entrance_playing:
        status_label.text="THE PAGES ARE WRITING THEIR OWN AUTHOR... THE UNWRITTEN AUTHOR DESCENDS!"
    elif _boss_started and not _boss_dead:
        status_label.text="THE UNWRITTEN AUTHOR / J ATTACK / L SUPER / EVADE INK WAVES"
    elif _victory_notice>0:
        status_label.text="THE UNWRITTEN AUTHOR HAS BEEN ERASED! EXIT FAR RIGHT (E)"
    if player.morph_lock_remaining<=0 and player.form_name!="Human":
        ability_label.text=player.basic_attack_hint()
    if player.shared_super_remaining>0.0 and player.morph_lock_remaining<=0.0:
        ability_label.text+=" / SUPER %.1fs" % player.shared_super_remaining
    if Input.is_key_pressed(KEY_T) and not _return_held:
        get_tree().call_deferred("change_scene_to_file","res://gravity.tscn")
    _return_held=Input.is_key_pressed(KEY_T)
    var finish_pressed := Input.is_key_pressed(KEY_E)
    if _boss_dead and player.global_position.x>=5110 and finish_pressed and not _finish_held:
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
    txt.text="WORLD VI COMPLETE\nTHE LIBRARY OF LOST REALITIES\n\nTHE UNWRITTEN AUTHOR HAS FALLEN\n\nWORLD VII: CLOCKWORK WASTELAND AWAITS\n\nENTER: WORLD VII / ESC: RETURN TO THE KINGDOM"
    var chapter_art:Control=CHAPTER_COMPLETION_ART.new()
    chapter_art.configure(5)
    shade.add_child(chapter_art)
    shade.add_child(txt)
    get_tree().paused=true

func _unhandled_key_input(event: InputEvent) -> void:
    if not _stage_complete or not event is InputEventKey:
        return
    if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        get_tree().paused=false
        var destination := "res://gravity.tscn" if event.keycode==KEY_ESCAPE else "res://clockwork.tscn"
        get_tree().call_deferred("change_scene_to_file",destination)

func _draw() -> void:
    for i in range(INK_PASSAGES.size()):
        var r:Rect2=INK_PASSAGES[i]
        var glow:float=.6+.3*sin(_ink_clock*2+i)
        draw_rect(r,Color(.63,.52,.85,.08*glow))
        for j in range(19):
            var x:float=r.position.x+fposmod(float(j)*53.0+_ink_clock*11,r.size.x)
            var y:float=r.position.y+fposmod(float(j)*35.0-_ink_clock*22,r.size.y)
            draw_line(Vector2(x,y),Vector2(x+11,y+5),Color(.8,.75,1,.32*glow),2,true)
    if _boss_started and is_instance_valid(author) and not _boss_dead:
        if author.entrance_playing:
            var t:float=author.entrance_elapsed/author.ENTRANCE_DURATION
            for i in range(35):
                var x:float=3090+fposmod(float(i)*41,250)
                var y:float=100+fposmod(float(i)*37+t*390,350)
                draw_rect(Rect2(x,y,14+float(i%3)*6,8),
                    Color(.91,.85,1,.58*(1-t*.4)))
        if _impact_flash>0:
            var power:float=_impact_flash/1.1
            draw_arc(Vector2(4890,500),100+(1-power)*270,PI,TAU,60,
                Color(.9,.8,1,.7*power),5,true)
