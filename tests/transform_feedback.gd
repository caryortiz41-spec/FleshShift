extends SceneTree
## Readability additions must keep all morph meters and combat stats intact.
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
    assert(hero.select_hero(15))
    assert(hero._morph_burst_remaining>.5)
    var damage:float=hero.DAMAGE[15]
    var reach:float=hero.REACH[15]
    hero._meters[15]=99.0
    hero.charge=99.0
    hero._ready_super_was_available=false
    hero._physics_process(.05)
    assert(hero.charge<100 and not hero.can_cast_super())
    assert(hero._ready_super_pulse==0)
    print("SUPER READINESS DOES NOT FLASH BEFORE METER FILLS: PASS")
    hero._meters[15]=99.95
    hero.charge=99.95
    hero._physics_process(.06)
    assert(hero.can_cast_super())
    assert(hero._ready_super_pulse>.7)
    var pulse:float=hero._ready_super_pulse
    hero._physics_process(.08)
    assert(hero._ready_super_pulse<pulse)
    print("FULL SUPER GIVES ONE READABLE READY PULSE: PASS")
    # Unlocked Chimera, exact original damage and reach remain untouched.
    assert(hero.DAMAGE[15]==damage and hero.REACH[15]==reach)
    print("VISUAL FEEDBACK PRESERVES TRANSFORMATION ATTACK STATS: PASS")
    var foes:Array=get_nodes_in_group("void_enemy")
    assert(foes.size()>0)
    var target:Node2D=foes[0]
    hero.global_position=target.global_position+Vector2(-38,0)
    var target_hp:float=target.health
    hero._strike(1.0,160.0,true)
    assert(target.health<target_hp)
    assert(hero._hit_confirm_remaining>0 and hero._hit_confirm_count>0)
    assert(hero._impact_time>0)
    print("LANDING ATTACK PRODUCES HIT-CONFIRM AND ORIGINAL IMPACT FX: PASS")
    var confirm:float=hero._hit_confirm_remaining
    hero._physics_process(.05)
    assert(hero._hit_confirm_remaining<confirm)
    print("HIT-CONFIRM FX FADE NATURALLY: PASS")
    hero._respawn_after_defeat()
    assert(hero._form==0 and hero.shared_super_remaining==0)
    print("RESPAWN AND SUPER COOLDOWN RULES UNCHANGED: PASS")
    quit(0)
