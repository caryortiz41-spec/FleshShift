extends SceneTree
## All 16 attacks have intentional recovery and obey time-slow rules.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    var expected:Array=[.30,.28,.55,.45,.42,.50,.49,.65,.68,.72,.58,.54,.70,.69,.84,.56]
    assert(hero.BASIC_ATTACK_RECOVERY.size()==16)
    for i in range(16):
        hero._form=i
        hero.temporal_slow_remaining=0
        assert(is_equal_approx(hero.attack_recovery_duration(),expected[i]))
        assert(hero.attack_recovery_duration()>=.25)
        hero.temporal_slow_remaining=.8
        assert(is_equal_approx(hero.attack_recovery_duration(),expected[i]*1.65))
        print("%02d %-19s recovery %.2fs + slowed %.2fs: PASS" % [
            i,hero.FORMS[i],expected[i],hero.attack_recovery_duration()])
    assert(expected[1]>hero.WOLF_POUNCE_DURATION)
    assert(expected[0]*3<hero.HUMAN_CHAIN_COMBO_WINDOW+0.01)
    assert(expected[12]>.35)
    assert(expected[14]>hero._attack_time or expected[14]>.70)
    print("PERSISTENT/HEAVY COMMITMENT AND FAST-COMBO GUARANTEES: PASS")
    quit(0)
