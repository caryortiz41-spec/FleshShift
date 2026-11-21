extends SceneTree
## Visual additions must not affect the time-zone, bolt or boss-snare rules.
func _initialize()->void: call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://clockwork.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var enemies:Array=get_nodes_in_group("clockwork_enemy")
    assert(enemies.size()>0)
    var gear:Node2D
    var numeral:Node2D
    for enemy in enemies:
        if enemy.numeral_enemy:
            numeral=enemy
        else:
            gear=enemy
    assert(gear!=null and numeral!=null)
    gear.set_process(false)
    numeral.set_process(false)
    gear._process(.22)
    numeral._process(.22)
    assert(gear.motor_beat>0 and gear.jitter_clock>0)
    assert(numeral.motor_beat>0 and numeral.jitter_clock>0)
    print("CLOCKWORK GEAR AND NUMERAL ANIMATION CLOCKS ADVANCE: PASS")
    gear.warning=.16
    var count_before:int=get_nodes_in_group("clockwork_timed").size()
    gear._process(.2)
    var count_after:int=get_nodes_in_group("clockwork_timed").size()
    assert(count_after==count_before+2)
    print("GEAR ENEMY STILL FIRES TWO CLOCK BOLTS: PASS")
    numeral.warning=.17
    count_before=get_nodes_in_group("clockwork_timed").size()
    numeral._process(.20)
    assert(get_nodes_in_group("clockwork_timed").size()==count_before+2)
    print("NUMERAL ENEMY STILL FIRES TWO CLOCK BOLTS: PASS")
    var boss:Node2D=stage.clockkeeper
    boss.set_process(false)
    boss.begin_entrance()
    for i in range(35):boss._process(.1)
    assert(boss.entrance_complete and not boss.active)
    boss.active=true
    boss._process(.17)
    assert(boss.clock_breath>0 and boss.piston_clock>0)
    boss.pattern=2
    boss.warning=1.05
    boss.warning_duration=1.05
    stage.player.global_position=boss.global_position+Vector2(-220,0)
    boss._process(.6)
    assert(boss.warning>0)
    assert(stage.player.temporal_slow_remaining==0)
    boss._process(.55)
    assert(boss.warning==0 and boss.snare_impact_flash>0)
    assert(stage.player.temporal_slow_remaining>0)
    print("CLOCKKEEPER PISTON WINDUP PRESERVES TELEGRAPHED CLOCK SNARE: PASS")
    boss.take_damage(400)
    boss._process(.05)
    assert(boss.phase==2)
    assert(boss.health==300)
    print("CLOCKKEEPER PHASE TWO STILL ACTIVATES: PASS")
    quit(0)
