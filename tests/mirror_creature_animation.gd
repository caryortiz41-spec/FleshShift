extends SceneTree
## Procedural reflection visuals must preserve echo attacks and Mirror Step.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://mirror.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var stalkers:Array=get_nodes_in_group("mirror_enemy")
    assert(stalkers.size()>0)
    var stalker:Node2D=stalkers[0]
    stalker.set_process(false)
    stalker._process(.15)
    assert(stalker.fracture_clock>0 and stalker.stutter_clock>0)
    print("MIRROR STALKER FRACTURE AND DELAYED EYE CLOCKS: PASS")
    stage.player.global_position=stalker.global_position+Vector2(180,0)
    stalker.mirror_aim=stage.player.global_position
    stalker.reflected=false
    stalker.warning=.5
    var health_before:float=stage.player.health
    # Dodge the fixed marker before the attack resolves.
    stage.player.global_position+=Vector2(170,0)
    stalker._process(.52)
    assert(stage.player.health==health_before)
    assert(stalker.recoil_clock>.3)
    print("MIRROR STALKER MARKER STILL DODGEABLE: PASS")
    var boss:Node2D=stage.other_self
    boss.set_process(false)
    boss.begin_entrance()
    for i in range(36):boss._process(.1)
    assert(boss.entrance_complete)
    boss.active=true
    boss.warning=0
    boss.step_clock=4.5
    stage.player.global_position=Vector2(3360,485)
    boss._process(.03)
    assert(boss.step_warning>0)
    assert(boss.step_destination.x>=3070 and boss.step_destination.x<=3660)
    var prior:Vector2=boss.position
    boss._process(.7)
    assert(boss.step_warning==0 and boss.position!=prior)
    assert(boss.afterimage_remaining>.6)
    print("OTHER SELF LEAVES ANIMATED AFTERIMAGE AFTER MARKED STEP: PASS")
    boss._process(.25)
    assert(boss.afterimage_remaining>0 and boss.reflection_breath>0)
    boss._process(.45)
    assert(boss.afterimage_remaining==0)
    print("AFTERIMAGE FADES WITHOUT BLOCKING COMBAT: PASS")
    boss.take_damage(400)
    boss._process(.02)
    assert(boss.phase==2)
    print("OTHER SELF STILL ENTERS PHASE TWO BELOW HALF HEALTH: PASS")
    quit(0)
