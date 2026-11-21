extends SceneTree
## Forge animation-only regression: strike telegraphs and floor-drop preserved.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://forge.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var sentries:Array=get_nodes_in_group("forge_enemy")
    assert(sentries.size()>0)
    var sentry:Node2D=sentries[0]
    sentry.set_process(false)
    sentry._process(.1)
    assert(sentry.piston_clock>0 and sentry.furnace_pulse>0)
    print("MOLTEN SENTRY PISTONS, BELLOWS AND EMBERS ADVANCE: PASS")
    stage.player.global_position=sentry.global_position+Vector2(190,0)
    sentry.warning=.7
    sentry.marked=stage.player.global_position
    var hp:float=stage.player.health
    stage.player.global_position+=Vector2(160,0)
    sentry._process(.72)
    assert(sentry.warning==0 and sentry.strike_recoil>0)
    assert(stage.player.health==hp)
    print("MOLTEN STRIKE WARNING REMAINS DODGEABLE: PASS")
    var smith:Node2D=stage.first_smith
    smith.set_process(false)
    smith.begin_entrance()
    for i in range(39):smith._process(.1)
    assert(smith.entrance_complete)
    smith.active=true
    smith._process(.14)
    assert(smith.bellows_clock>0 and smith.forge_piston_clock>0)
    print("FIRST SMITH BELLOWS AND FURNACE MOTION ADVANCE: PASS")
    smith.take_damage(620)
    assert(smith.slam_playing and smith.phase_transition_locked)
    assert(stage._slam_preparing)
    smith._process(.95)
    assert(stage._floor_fracturing)
    stage._process(.45)
    assert(stage._phase2_started)
    stage._advance_floor_collapse(2.65)
    assert(smith.phase==2 and stage._phase2_landed and not smith.phase_transition_locked)
    print("HAMMER SLAM AND UNDERFORGE FLOOR-COLLAPSE CINEMATIC: PASS")
    var start_x:float=smith.position.x
    stage.player.global_position=Vector2(start_x-280,1271)
    smith.warning=0
    smith._process(.23)
    assert(smith.position.x<start_x and smith.position.y>1200)
    print("SMITH DRAGS ITS FEET WHILE STALKING UNDERFORGE: PASS")
    quit(0)
