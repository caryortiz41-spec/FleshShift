extends SceneTree
## Procedural undead animations must not affect marked attacks or boss phases.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://graveyard.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var skulls:Array=get_nodes_in_group("bone_enemy")
    assert(skulls.size()>0)
    var skull:Node2D=skulls[0]
    skull.set_process(false)
    skull._process(.11)
    assert(skull.jaw_clock>0 and skull.bone_rattle_clock>0 and skull.lurch_clock>0)
    print("RATTLING SKULL JAW, ARM AND LURCH ANIMATION TIMERS: PASS")
    stage.player.global_position=skull.global_position+Vector2(170,0)
    skull.warning=.7
    skull.aiming=stage.player.global_position
    var before:float=stage.player.health
    stage.player.global_position+=Vector2(180,0)
    skull._process(.72)
    assert(skull.warning==0 and skull.impact_shiver>0)
    assert(stage.player.health==before)
    print("BONE RAIN WARNING REMAINS DODGEABLE: PASS")
    var boss:Node2D=stage.bone_cathedral
    boss.set_process(false)
    boss.begin_entrance()
    for i in range(39):boss._process(.1)
    assert(boss.entrance_complete)
    boss.active=true
    boss._process(.18)
    assert(boss.rib_breath_clock>0 and boss.footstep_clock>0)
    print("BONE CATHEDRAL BREATHING AND SHAMBLING ANIMATIONS RUN: PASS")
    stage.player.global_position=boss.global_position+Vector2(-155,0)
    boss.pattern=2
    boss.marked=stage.player.global_position
    boss.warning=.8
    var health_before:float=stage.player.health
    stage.player.global_position+=Vector2(-170,0)
    boss._process(.9)
    assert(boss.warning==0 and stage.player.health==health_before)
    print("BONE SPIRE FIXED AIM WARNING REMAINS DODGEABLE: PASS")
    boss.take_damage(440)
    boss._process(.04)
    assert(boss.phase==2 and boss.health==410)
    print("BONE CATHEDRAL SECOND PHASE AND HEALTH UNCHANGED: PASS")
    quit(0)
