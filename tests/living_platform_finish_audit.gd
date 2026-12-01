extends SceneTree
## Foreground-style surface art uses exact platform geometry, no gap covers.
const FINISH=preload("res://living_platform_finish.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var paint:Node2D=stage.get_node_or_null("LivingPlatformFinish")
    assert(paint!=null and paint.get_script()==FINISH)
    assert(paint.z_index>stage.scenery.z_index and paint.z_index<0)
    assert(paint.surfaces.size()==stage.PLATFORMS.size())
    assert(not paint is CollisionObject2D)
    assert(paint.get_child_count()==0)
    for surface in paint.surfaces:
        assert(surface in stage.PLATFORMS)
    # Both extended-ground pits must remain open; no fake art platform.
    for gap in [Rect2(3350,530,105,140),Rect2(3925,530,105,140)]:
        for surface in paint.surfaces:
            assert(not gap.intersects(surface))
    print("LIVING PLATFORM PAINT: MATCHES ALL COLLIDERS AND PRESERVES PITS: PASS")
    var hero_position:Vector2=stage.player.global_position
    paint.set_process(false)
    paint._process(.40)
    assert(is_equal_approx(paint.elapsed,.40))
    assert(stage.player.global_position==hero_position)
    print("LIVING PLATFORM PAINT: NON-COLLIDING ANIMATION AND PLAYER SAFETY: PASS")
    quit(0)
