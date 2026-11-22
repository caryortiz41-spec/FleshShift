extends SceneTree
## The boss's warning must describe the same attack which actually resolves.
func _initialize()->void: call_deferred("_run")
func _run()->void:
    await _dollmaker_test()
    await _skywhale_test()
    await _heart_test()
    quit(0)
func _dollmaker_test()->void:
    var level:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    if not is_instance_valid(level.dollmaker):level._spawn_dollmaker()
    var doll:CharacterBody2D=level.dollmaker
    doll.set_physics_process(false)
    doll.begin_entrance()
    for i in range(36):doll._advance_entrance(.1)
    doll.encounter_active=true
    doll.position=Vector2(2450,464)
    doll._attack_kind=0
    doll._facing=1.0
    doll._locked_attack_facing=1.0
    doll._warning_timer=.4
    # Move behind the doll during its warning. She may not reverse
    # the telegraphed thread lash at the final instant.
    level.player.global_position=doll.global_position+Vector2(-100,0)
    var old_health:float=level.player.health
    doll._physics_process(.2)
    assert(doll._facing==1 and doll._locked_attack_facing==1)
    doll._physics_process(.25)
    assert(level.player.health==old_health)
    print("DOLLMAKER THREAD LASH CANNOT REVERSE MID-WARNING: PASS")
    doll._warning_timer=0
    doll._attack_timer=3
    level.player.global_position=doll.global_position+Vector2(110,0)
    doll._physics_process(.05)
    assert(doll._warning_timer>0 and doll._locked_attack_facing==1)
    print("DOLLMAKER COMMITS DIRECTION AT ATTACK START: PASS")
    current_scene=null
    level.queue_free()
    await process_frame
func _skywhale_test()->void:
    var level:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var whale:Node2D=level.skywhale
    whale.set_process(false)
    whale.start_breach()
    whale._process(3.2)
    assert(whale.state=="fight")
    whale.combat_enabled=true
    whale._windup=.7
    whale._attack_type=0
    level.player.global_position=whale.CENTER+Vector2(0,84)
    var old_health:float=level.player.health
    whale._process(.71)
    assert(level.player.health<old_health)
    print("SKYWHALE BAND WARNING INCLUDES REAL 84PX HIT ZONE: PASS")
    whale._windup=.7
    level.player._hurt_time=0
    level.player.global_position=whale.CENTER+Vector2(0,94)
    old_health=level.player.health
    whale._process(.71)
    assert(level.player.health==old_health)
    print("SKYWHALE BLAST OUTSIDE 88PX WARNED ZONE IS SAFE: PASS")
    current_scene=null
    level.queue_free()
    await process_frame
func _heart_test()->void:
    var level:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var bosses:Array=get_nodes_in_group("boss")
    if bosses.is_empty():
        level._spawn_boss(Vector2(2725,467))
        bosses=get_nodes_in_group("boss")
    var boss:CharacterBody2D=bosses[0]
    boss.set_physics_process(false)
    boss.begin_entrance()
    for i in range(33):boss._advance_entrance(.1)
    boss.encounter_active=true
    boss.take_damage(boss.max_health*.55)
    boss._physics_process(.03)
    assert(boss.phase==2)
    # A persisted checkpoint or entry hit may leave brief damage immunity.
    # Reset it so this test measures the boss's warned reach, not i-frames.
    level.player._hurt_time=0.0
    level.player.health=level.player.max_health
    boss._pulse_warning=0.0
    boss._pulse_timer=0.0
    boss._windup=.7
    level.player.global_position=boss.global_position+Vector2(180,0)
    var old_health:float=level.player.health
    boss._physics_process(.72)
    assert(level.player.health<old_health)
    print("HEART REGENT PHASE TWO REACH MATCHES 190PX WARNING: PASS")
    current_scene=null
    level.queue_free()
    await process_frame
