extends SceneTree
## Heart Regent slam and pulse remain radius-accurate in both phases.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var bosses:Array=get_nodes_in_group("boss")
    if bosses.is_empty():
        stage._spawn_boss(Vector2(2725,467))
        bosses=get_nodes_in_group("boss")
    assert(not bosses.is_empty())
    var boss:CharacterBody2D=bosses[0]
    boss.set_physics_process(false)
    boss.begin_entrance()
    for i in range(33):boss._advance_entrance(.1)
    boss.encounter_active=true
    var hero:CharacterBody2D=stage.player
    for phase in [1,2]:
        boss.phase=phase
        boss._pulse_timer=0
        boss._pulse_warning=0
        boss._windup=.7
        hero._hurt_time=0
        hero.health=hero.max_health
        var range:float=190.0 if phase==2 else 160.0
        hero.global_position=boss.global_position+Vector2(range-3,0)
        boss._physics_process(.71)
        assert(hero.health<hero.max_health)
        hero._hurt_time=0
        hero.health=hero.max_health
        boss._windup=.7
        hero.global_position=boss.global_position+Vector2(range+7,0)
        boss._physics_process(.71)
        assert(hero.health==hero.max_health)
        print("HEART REGENT PHASE %d SLAM BOUNDARY: PASS" % phase)
    boss.phase=2
    boss._windup=0
    boss._attack_clock=-4
    boss._pulse_timer=0
    boss._pulse_warning=1.0
    hero._hurt_time=0
    hero.health=hero.max_health
    hero.global_position=boss.global_position+Vector2(245,0)
    boss._physics_process(1.01)
    assert(hero.health<hero.max_health)
    boss._pulse_warning=1.0
    hero._hurt_time=0
    hero.health=hero.max_health
    hero.global_position=boss.global_position+Vector2(259,0)
    boss._physics_process(1.01)
    assert(hero.health==hero.max_health)
    print("HEART REGENT 250PX PULSE BOUNDARY: PASS")
    quit(0)
