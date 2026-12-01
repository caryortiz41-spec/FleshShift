extends SceneTree
## Visual depth layer belongs behind living combat and doesn't affect physics.
const LIGHTING=preload("res://living_cinematic_lighting.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var layer:Node2D=stage.get_node_or_null("LivingCinematicLighting")
    assert(layer!=null and layer.get_script()==LIGHTING)
    assert(layer.z_index>stage.scenery.z_index and layer.z_index<0)
    assert(not layer is CollisionObject2D and layer.get_child_count()==0)
    assert(LIGHTING.LIGHT_SITES.size()==7)
    assert(LIGHTING.RIB_SITES.size()==7)
    for pos in LIGHTING.LIGHT_SITES:
        assert(pos.x>0 and pos.x<LIGHTING.WORLD_WIDTH)
    var before:Vector2=stage.player.global_position
    layer.set_process(false)
    layer._process(.35)
    assert(is_equal_approx(layer.clock,.35))
    assert(stage.player.global_position==before)
    print("LIVING CINEMATIC DEPTH LIGHTING: FULL-WORLD NONCOLLIDING DECORATION: PASS")
    quit(0)
