extends SceneTree
## Human swing timing follows actual recovery, while physics and damage stay fixed.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero._form=0
    hero._attack_time=0
    hero._human_combo_window=0
    var damage:Array=hero.HUMAN_CHAIN_DAMAGE.duplicate()
    var reach:Array=hero.HUMAN_CHAIN_REACH.duplicate()
    for slow in [false,true]:
        hero.temporal_slow_remaining=2.0 if slow else 0.0
        for attack in range(3):
            hero._attack_time=hero.attack_recovery_duration()
            hero._human_morning_star_attack()
            assert(hero._human_last_swing==attack)
            var duration:float=hero._human_swing_duration
            assert(is_equal_approx(duration,hero._attack_time))
            assert(is_equal_approx(hero._human_swing_progress(),0.0))
            hero._attack_time=duration*.5
            assert(is_equal_approx(hero._human_swing_progress(),.5))
            hero._attack_time=0.0
            assert(is_equal_approx(hero._human_swing_progress(),1.0))
            print("HUMAN CHAIN %d ANIMATION TIMING %s: PASS" % [attack,"SLOWED" if slow else "NORMAL"])
        hero._human_combo_window=0
    assert(hero.HUMAN_CHAIN_DAMAGE==damage and hero.HUMAN_CHAIN_REACH==reach)
    assert(is_equal_approx(hero.DODGE_DURATION,.32))
    print("DAMAGE, ATTACK REACH, DODGE DURATION UNCHANGED: PASS")
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
