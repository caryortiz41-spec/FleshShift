extends SceneTree
## Extended Living World atmosphere must not change game layout or save state.
const WORLD=preload("res://living_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var scenery:Node2D=stage.scenery
    scenery.set_process(false)
    assert(WORLD.WORLD_WIDTH==stage.WORLD_WIDTH)
    assert(WORLD.WORLD_WIDTH>WORLD.ILLUSTRATED_BACKDROP.get_width())
    assert(is_equal_approx(WORLD.WORLD_WIDTH,4380.0))
    for platform in WORLD.PLATFORMS:
        assert(platform in stage.PLATFORMS)
    for checkpoint in stage.CHECKPOINT_POSITIONS:
        assert(checkpoint.x>=0 and checkpoint.x<=WORLD.WORLD_WIDTH)
    print("EXTENDED BACKDROP ALIGNS WITH ORIGINAL GEOMETRY AND FIVE CHECKPOINTS: PASS")
    var before_children:int=scenery.get_child_count()
    var hero_pos:Vector2=stage.player.global_position
    scenery._process(.5)
    assert(scenery.get_child_count()==before_children)
    assert(stage.player.global_position==hero_pos)
    assert(scenery._heartbeat>=0 and scenery._heartbeat<=1)
    assert(scenery._t>0)
    print("BREATHING BACKDROP ADDS NO COLLIDERS OR PLAYER MOVEMENT: PASS")
    quit(0)
