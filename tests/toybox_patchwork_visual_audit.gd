extends SceneTree
## World II patchwork follows real colliders; painting bridge stays cosmetic.
const SCENERY=preload("res://toybox_scenery.gd")
const PATCHWORK=preload("res://toybox_patchwork_finish.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var paint:Node2D=stage.get_node("ToyboxPatchworkFinish")
    assert(paint.get_script()==PATCHWORK and paint.z_index<0)
    assert(not paint is CollisionObject2D and paint.get_child_count()==0)
    assert(paint.surfaces.size()==SCENERY.FLOOR_RECTS.size())
    for rect in paint.surfaces:
        assert(rect in SCENERY.FLOOR_RECTS)
    for gap in [Rect2(3235,530,110,160),Rect2(3765,530,110,160)]:
        for rect in paint.surfaces:
            assert(not gap.intersects(rect))
    assert(SCENERY.ILLUSTRATED_BACKDROP.get_width()==2700)
    assert(SCENERY.TOYBOX_PAINT_BRIDGE_WIDTH==320)
    var start:Vector2=stage.player.global_position
    paint.set_process(false)
    paint._process(.4)
    assert(paint.clock>.3 and stage.player.global_position==start)
    print("TOYBOX STITCHED FOREGROUND: CORRECT PHYSICS, OPEN PITS, FEATHERED PAINT: PASS")
    quit(0)
