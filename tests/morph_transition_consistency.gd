extends SceneTree
## All earned forms and manual morphs must use the same visual transition.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var scene:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(scene)
    current_scene=scene
    await process_frame
    scene.set_process(false)
    var hero:CharacterBody2D=scene.player
    hero.set_physics_process(false)
    # Reset only the test instance; never change the disk save.
    hero.parasite_unlocked=false
    hero.windup_unlocked=false
    hero.leviathan_unlocked=false
    hero.spore_unlocked=false
    hero._form=0
    hero.form_name=hero.FORMS[0]
    var originals:Array=[hero.SPEEDS.duplicate(),hero.JUMPS.duplicate(),
        hero.DAMAGE.duplicate(),hero.REACH.duplicate()]
    hero._meters[4]=64.0
    hero._meters[5]=32.0
    hero._meters[6]=73.0
    hero._meters[7]=51.0
    hero.unlock_parasite()
    assert(hero._form==4 and hero._morph_burst_remaining>=.54)
    assert(hero.charge==64.0 and hero._morph_time==.4)
    print("PARASITE PICKUP TRIGGERS SAME VISUAL MORPH AS SELECTION: PASS")
    hero.unlock_windup()
    assert(hero._form==5 and hero._morph_burst_remaining>=.54)
    assert(hero.charge==32.0 and hero._morph_time==.4)
    print("WIND-UP PICKUP TRIGGERS BURST AND OWN METER: PASS")
    hero.unlock_leviathan()
    assert(hero._form==6 and hero._morph_burst_remaining>=.54)
    assert(hero.charge==73.0 and hero._morph_time==.5)
    print("LEVIATHAN PRESERVES LONGER MORPH AND OWN METER: PASS")
    hero.unlock_spore()
    assert(hero._form==7 and hero._morph_burst_remaining>=.54)
    assert(hero.charge==51.0 and hero._morph_time==.4)
    print("SPORE PICKUP TRIGGERS BURST AND OWN METER: PASS")
    hero._morph_burst_remaining=0
    hero._ready_super_was_available=true
    hero._ready_super_pulse=.6
    hero._meters[5]=99.0
    assert(hero.select_hero(5))
    assert(hero._morph_burst_remaining>=.54 and hero.charge==99.0)
    assert(not hero._ready_super_was_available and hero._ready_super_pulse==0)
    print("DIRECT MORPH RESETS STALE SUPER-READY ANIMATION: PASS")
    # Trigger K through the same action the actual input binding drives.
    hero._morph_burst_remaining=0
    hero._form=4
    hero.form_name=hero.FORMS[4]
    Input.action_press("morph")
    hero._physics_process(.016)
    Input.action_release("morph")
    assert(hero._form==5 and hero._morph_burst_remaining>.5)
    assert(hero.charge>=99 and hero.charge<=100)
    print("K MORPH CYCLE USES BURST AND CORRECT FORM METER: PASS")
    assert(hero.SPEEDS==originals[0] and hero.JUMPS==originals[1])
    assert(hero.DAMAGE==originals[2] and hero.REACH==originals[3])
    print("TRANSITION POLISH PRESERVES MOVEMENT AND DAMAGE STATS: PASS")
    quit(0)
