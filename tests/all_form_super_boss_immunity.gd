extends SceneTree
## All 15 charged supers hit ordinary foes but not a protected boss.
const PHASE_BOSS=preload("res://tests/phase_protected_boss_dummy.gd")
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    for foe in get_nodes_in_group("enemy"):
        foe.remove_from_group("enemy")
    var boss:Node2D=PHASE_BOSS.new()
    stage.add_child(boss)
    boss.global_position=Vector2(360,490)
    var minion:Node2D=DUMMY.new()
    stage.add_child(minion)
    minion.global_position=Vector2(360,490)
    for form in range(1,16):
        hero._form=form
        hero._facing=1
        hero.global_position=Vector2(260,490)
        hero._meters[form]=100
        hero.charge=100
        hero.shared_super_remaining=0
        hero.morph_lock_remaining=0
        hero.transport_locked=false
        hero.temporal_slow_remaining=0
        boss.vulnerable=false
        var hits_before:int=minion.hits
        var protected_boss_hits:int=boss.hits
        assert(hero.can_cast_super())
        await process_frame
        Input.action_press("super")
        hero._physics_process(.016)
        Input.action_release("super")
        assert(hero._meters[form]==0 and hero.shared_super_remaining>0)
        assert(boss.hits==protected_boss_hits)
        assert(minion.hits>hits_before)
        print("FORM %02d %-20s SUPER HITS EXPOSED MINION, SKIPS PROTECTED BOSS: PASS" % [form,hero.FORMS[form]])
        # The same super should connect normally after the boss reappears.
        boss.vulnerable=true
        var boss_before:int=boss.hits
        hero._meters[form]=100
        hero.charge=100
        hero.shared_super_remaining=0
        hero.global_position=Vector2(260,490)
        await process_frame
        Input.action_press("super")
        hero._physics_process(.016)
        Input.action_release("super")
        assert(boss.hits==boss_before+1)
        assert(hero.shared_super_remaining>0 and hero._meters[form]==0)
        print("FORM %02d SUPER HITS RETURNED BOSS EXACTLY ONCE: PASS" % form)
        # Reset temporary super effects before starting the next form.
        hero._aftershock_time=0
        hero._tsunami_time=0
        hero._aftershock_fired=false
        hero._tsunami_second_wave=false
        hero._spring_time=0
    quit(0)
