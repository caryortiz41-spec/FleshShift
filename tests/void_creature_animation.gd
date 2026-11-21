extends SceneTree
## Visual-only animation regressions for World XII and the final boss.
func _initialize()->void: call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://void.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var creatures:Array=get_nodes_in_group("void_enemy")
    assert(creatures.size()>0)
    var creature:Node2D=creatures[0]
    creature.set_process(false)
    creature._process(.12)
    assert(creature.fracture_clock>0 and creature.dissolve_clock>0 and creature.shiver_clock>0)
    print("VOID ENEMY FRAGMENT, DISSOLVE AND SHIVER TIMERS: PASS")
    stage.player.global_position=creature.global_position+Vector2(180,0)
    creature.warning=.6
    creature.marked=stage.player.global_position
    var hp:float=stage.player.health
    stage.player.global_position+=Vector2(165,0)
    creature._process(.65)
    assert(creature.warning==0 and creature.rip_afterglow>0)
    assert(stage.player.health==hp)
    print("REALITY RIP TELEGRAPH REMAINS DODGEABLE: PASS")
    var boss:Node2D=stage.unmaking
    boss.set_process(false)
    boss.begin_entrance()
    for i in range(41):boss._process(.1)
    assert(boss.entrance_complete)
    boss.active=true
    boss._process(.11)
    assert(boss.reality_breath>0 and boss.entropy_clock>0 and boss.limb_clock>0)
    print("UNMAKING UNRAVELING AND BREATH MOTION TIMERS: PASS")
    boss.warning=0
    boss.warp_clock=5.3
    stage.player.global_position=Vector2(3440,480)
    boss._process(.03)
    assert(boss.warp_warning>0)
    boss._process(.86)
    assert(boss.warp_warning==0 and boss.warp_afterimage>.65)
    print("REALITY WARP PRODUCES FADING AFTERIMAGE: PASS")
    boss.warp_recovery=0
    boss.take_damage(2000)
    assert(boss.regeneration_used and boss.regeneration_casting)
    assert(boss.health==boss.REGEN_THRESHOLD)
    boss._process(.5)
    assert(boss.regeneration_casting and boss.health==boss.REGEN_THRESHOLD)
    boss._process(1.2)
    assert(boss.health>boss.REGEN_THRESHOLD)
    boss._process(1.0)
    assert(not boss.regeneration_casting and boss.health==boss.REGEN_TARGET)
    assert(boss.phase==2)
    print("ONE-TIME REGENERATION REASSEMBLES AT ORIGINAL 75% HEALTH: PASS")
    boss.take_damage(40)
    assert(boss.health==boss.REGEN_TARGET-40)
    assert(not boss.regeneration_casting)
    boss._process(.04)
    assert(boss.phase==2)
    print("REGENERATION CANNOT RECAST; PHASE TWO REMAINS PERMANENT: PASS")
    quit(0)
