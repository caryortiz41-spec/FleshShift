extends SceneTree
## The boss art pass must not change the three entrance or combat contracts.
func _initialize()->void:
    call_deferred("_run")

func _run()->void:
    await _heart()
    await _doll()
    await _whale()
    quit(0)

func _heart()->void:
    var level:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var boss:CharacterBody2D=get_first_node_in_group("boss") as CharacterBody2D
    if not is_instance_valid(boss):
        level._spawn_boss(Vector2(2725,467))
        boss=get_first_node_in_group("boss") as CharacterBody2D
    boss.set_physics_process(false)
    assert(boss.has_method("_draw_heart_beast_details"))
    assert(boss.max_health==420.0)
    boss.begin_entrance()
    for i in range(35):
        boss._advance_entrance(.1)
    assert(boss.entrance_complete)
    boss.encounter_active=true
    boss._rib_breath=1.2
    boss._claw_clock=2.5
    boss._heart_pulse=3.1
    boss._windup=.45
    boss._pulse_warning=.6
    boss.queue_redraw()
    await process_frame
    print("HEART BEAST ANATOMY, ENTRANCE AND SLAM WARNINGS: PASS")
    boss.take_damage(220.0)
    boss._physics_process(.02)
    assert(boss.phase==2)
    assert(boss.health==200.0)
    print("HEART BEAST PHASE II AND ORIGINAL HEALTH: PASS")
    current_scene=null
    level.queue_free()
    await process_frame

func _doll()->void:
    var level:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var boss:CharacterBody2D=level.dollmaker
    if not is_instance_valid(boss):
        level._spawn_dollmaker()
        boss=level.dollmaker
    boss.set_physics_process(false)
    assert(boss.has_method("_draw_dollmaker_details"))
    assert(boss.max_health==490.0)
    boss.begin_entrance()
    for i in range(35):
        boss._advance_entrance(.1)
    assert(boss.entrance_complete)
    boss.encounter_active=true
    boss._clock=2.4
    boss._thread_clock=1.7
    boss._puppet_twitch=2.6
    boss._neck_clock=1.9
    boss._warning_timer=.6
    boss.queue_redraw()
    await process_frame
    print("DOLLMAKER PORCELAIN ART, ENTRANCE AND THREAD WARNINGS: PASS")
    boss._warning_timer=0
    boss.take_damage(260)
    boss._physics_process(.02)
    assert(boss.phase==2 and boss.health==230.0)
    print("DOLLMAKER PHASE II AND ORIGINAL HEALTH: PASS")
    current_scene=null
    level.queue_free()
    await process_frame

func _whale()->void:
    var level:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var boss:Node2D=level.skywhale
    boss.set_process(false)
    assert(boss.has_method("_draw_skywhale_details"))
    assert(boss.MAX_HEALTH==600.0)
    boss.start_breach()
    boss._process(3.2)
    assert(boss.state=="fight")
    boss.combat_enabled=true
    boss._fin_clock=1.8
    boss._gill_clock=2.3
    boss._pulse=2.7
    boss._windup=.4
    boss.queue_redraw()
    await process_frame
    print("SKYWHALE NEW BIOLOGICAL ART, BREACH AND WARNING STATES: PASS")
    boss._windup=0
    boss.take_damage(310)
    boss._process(.02)
    assert(boss.phase==2 and boss.health==290.0)
    print("SKYWHALE PHASE II AND ORIGINAL HEALTH: PASS")
    current_scene=null
    level.queue_free()
    await process_frame
