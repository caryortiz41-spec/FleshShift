extends SceneTree
## Confirm a shared super recovery while preserving separate form meters.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://void.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero.restore_chimera()
    hero.restore_molten()
    assert(hero.select_hero(15))
    hero._meters[15]=100
    hero.charge=100
    assert(hero.can_cast_super())
    print("FULL CHIMERA METER PERMITS FIRST SUPER: PASS")
    Input.action_press("super")
    hero._physics_process(.016)
    Input.action_release("super")
    await process_frame
    assert(hero.shared_super_remaining>2.0 and hero.charge==0)
    assert(hero._meters[15]==0)
    print("FIRST SUPER SPENDS ONLY CHIMERA METER AND STARTS RECOVERY: PASS")
    assert(hero.select_hero(14))
    assert(hero.charge==100 and not hero.can_cast_super())
    print("CHANGING FORMS DOES NOT BYPASS SUPER RECOVERY: PASS")
    # Advance ordinary 60 Hz frames, keeping the test hero stationary.
    hero.global_position=stage.CHECKPOINTS[1]
    for frame in range(72):
        hero._physics_process(1.0/60.0)
    assert(hero.shared_super_remaining>1 and not hero.can_cast_super())
    for frame in range(75):
        hero._physics_process(1.0/60.0)
    assert(hero.shared_super_remaining<=.001 and hero.can_cast_super())
    print("SUPER RECOVERS AFTER 2.4 SECONDS WHILE SECOND FORM STAYS CHARGED: PASS")
    # Process a fresh input edge; a different form can then spend its meter.
    await process_frame
    Input.action_press("super")
    hero._physics_process(.016)
    Input.action_release("super")
    assert(hero.shared_super_remaining>2.0 and hero._meters[14]==0)
    assert(hero._meters[15]==0)
    print("SECOND FORM CAN CAST AFTER COOLDOWN: PASS")
    hero._respawn_after_defeat()
    assert(hero.shared_super_remaining==0)
    assert(hero._form==0 and hero.last_stand_available)
    print("RESPAWN RESETS COOLDOWN WITHOUT ALTERING SAVED FORMS: PASS")
    quit(0)
