extends SceneTree
## Pending attacks cannot leak into the next life after checkpoint recovery.
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var hero:CharacterBody2D=PLAYER.new()
    root.add_child(hero)
    hero.set_physics_process(false)
    hero.restore_parasite()
    hero.restore_leviathan()
    hero.restore_chimera()
    hero.parasite_xp=227
    hero.parasite_stage=3
    hero.set_checkpoint(Vector2(390,495))
    hero.select_hero(4)
    hero._meters[4]=65.0
    hero._meters[6]=77.0
    hero.health=5.0
    # Simulate a fatal hit during a delayed strike and stacked animations.
    hero._aftershock_time=.55
    hero._aftershock_fired=false
    hero._tsunami_time=.42
    hero._tsunami_second_wave=true
    hero._attack_time=.4
    hero._morph_time=.4
    hero._morph_burst_remaining=.5
    hero._parasite_lash_time=.3
    hero._spring_time=.5
    hero._golem_head_flight_time=1.0
    hero._chimera_cycle_step=2
    hero._chimera_combo_flash=.4
    hero._impact_time=.3
    hero._hit_confirm_remaining=.3
    hero._ready_super_pulse=.6
    hero._ready_super_was_available=true
    hero._respawn_after_defeat()
    assert(hero.global_position==Vector2(390,495))
    assert(hero._form==0 and hero.health==hero.max_health)
    assert(hero.last_stand_available and hero.shared_super_remaining==0.0)
    for field in ["_aftershock_time","_tsunami_time","_attack_time","_morph_time",
        "_morph_burst_remaining","_parasite_lash_time","_spring_time",
        "_golem_head_flight_time","_chimera_combo_flash","_impact_time",
        "_hit_confirm_remaining","_ready_super_pulse"]:
        assert(is_zero_approx(float(hero.get(field))),field)
    assert(not hero._tsunami_second_wave)
    assert(not hero._aftershock_fired)
    assert(hero._chimera_cycle_step==0)
    assert(not hero._ready_super_was_available)
    assert(hero.parasite_unlocked and hero.leviathan_unlocked and hero.chimera_unlocked)
    assert(hero.parasite_xp==227 and hero.parasite_stage==3)
    assert(hero._meters[4]==65.0 and hero._meters[6]==77.0)
    print("RESPAWN CANCELS OLD ATTACK TIMERS WHILE KEEPING UNLOCKED FORMS: PASS")
    # Minimal input mapping normally installed by the owning stage.
    for action in ["morph","attack","super","dodge"]:
        if not InputMap.has_action(action): InputMap.add_action(action)
    for slot in range(1,hero.FORMS.size()+1):
        var action:StringName=StringName("hero_%d" % slot)
        if not InputMap.has_action(action): InputMap.add_action(action)
    # Two ordinary physics steps cross the former delayed-effect thresholds.
    # Neither a second wave nor an aftershock can be scheduled now.
    hero._physics_process(.09)
    hero._physics_process(.08)
    assert(hero._aftershock_time==0.0)
    assert(hero._tsunami_time==0.0 and not hero._tsunami_second_wave)
    print("NO DELAYED AFTERSHOCK OR TSUNAMI FIRES AFTER DEFEAT: PASS")
    hero.queue_free()
    await process_frame
    quit(0)
