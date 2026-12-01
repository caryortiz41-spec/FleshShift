extends SceneTree
## The breathing depth scenery must continue into the expanded boss approach.
const WORLD=preload("res://living_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var scene:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(scene)
    current_scene=scene
    await process_frame
    scene.set_process(false)
    scene.player.set_physics_process(false)
    var art:Node2D=scene.scenery
    art.set_process(false)
    var before:int=art.get_child_count()
    var hero_pos:Vector2=scene.player.global_position
    for layer in range(3):
        var ridge:PackedVector2Array=art._living_depth_ridge(layer)
        assert(ridge.size()>45)
        assert(is_equal_approx(ridge[-2].x,WORLD.WORLD_WIDTH))
        assert(is_equal_approx(ridge[-3].x,WORLD.WORLD_WIDTH))
        assert(is_equal_approx(ridge[-2].y,790))
        assert(ridge[-1]==Vector2(0,790))
        for vertex in ridge:
            assert(vertex.x>=0 and vertex.x<=WORLD.WORLD_WIDTH)
    print("LIVING WORLD: THREE BREATHING DEPTH LAYERS REACH FINAL BOSS CORRIDOR: PASS")
    art._process(.45)
    assert(art.get_child_count()==before)
    assert(scene.player.global_position==hero_pos)
    assert(art._t>0)
    for layer in range(3):
        var ridge:PackedVector2Array=art._living_depth_ridge(layer)
        assert(is_equal_approx(ridge[-3].x,WORLD.WORLD_WIDTH))
    print("LIVING WORLD: ANIMATION CHANGES NO COLLISION OR PLAYER STATE: PASS")
    quit(0)
