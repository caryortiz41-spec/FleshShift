extends SceneTree
## The world-anchored entrance theatre must preserve existing boss contracts.
const FX=preload("res://dollmaker_entrance_fx.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var doll:CharacterBody2D=stage.dollmaker
    if not is_instance_valid(doll):
        stage._spawn_dollmaker()
        doll=stage.dollmaker
    doll.set_physics_process(false)
    doll.begin_entrance()
    var curtain:Node2D=stage.get_node_or_null("DollmakerCurtainReveal")
    assert(curtain!=null and curtain.get_script()==FX)
    assert(not curtain is CollisionObject2D and curtain.get_child_count()==0)
    assert(curtain.z_index<0)
    assert(curtain.global_position==doll.get_parent().to_global(doll._home_position))
    var hero_position:Vector2=stage.player.global_position
    assert(doll.collision_layer==0 and doll.collision_mask==0)
    for interval in [.6,.8,1.1,1.0]:
        doll._advance_entrance(interval)
        curtain._process(.0)
        assert(curtain.global_position==doll._home_position)
        assert(is_equal_approx(curtain.elapsed,doll.entrance_elapsed))
    assert(doll.entrance_complete and not doll.entrance_playing)
    assert(doll.scale==Vector2.ONE and doll.rotation==0)
    assert(doll.collision_layer==doll._base_collision_layer)
    assert(stage.player.global_position==hero_position)
    curtain._process(.70)
    assert(curtain.is_queued_for_deletion())
    print("DOLLMAKER CURTAIN REVEAL: WORLD-LOCKED ART, EXISTING COLLISIONS AND CLEANUP: PASS")
    quit(0)
