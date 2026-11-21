extends SceneTree
## Painted visual layers should retain all existing danger gaps.
const MIRROR=preload("res://mirror_world.gd")
const SUGAR=preload("res://sugar_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    assert(MIRROR.ILLUSTRATED_BACKDROP!=null)
    assert(MIRROR.ILLUSTRATED_BACKDROP.get_size()==Vector2(3750,1120))
    assert(MIRROR.GAP_RECTS==[Vector2(1060,1140),Vector2(2400,2480)])
    print("MIRROR ART IMPORTED AT FULL WIDTH; OPEN PITS PRESERVED: PASS")
    assert(SUGAR.ILLUSTRATED_BACKDROP!=null)
    assert(SUGAR.ILLUSTRATED_BACKDROP.get_size()==Vector2(3750,1100))
    assert(SUGAR.GAP_RECTS==MIRROR.GAP_RECTS)
    print("SUGAR ART IMPORTED AT FULL WIDTH; OPEN PITS PRESERVED: PASS")
    for scene_name in ["mirror","sugar"]:
        var level:Node2D=(load("res://%s.tscn"%scene_name) as PackedScene).instantiate()
        root.add_child(level)
        current_scene=level
        await process_frame
        level.set_process(false)
        assert(level.scenery!=null and level.scenery.z_index<0)
        assert(level.scenery.ILLUSTRATED_BACKDROP!=null)
        print("%s PAINTING BELOW ACTIVE GAMEPLAY: PASS"%scene_name.to_upper())
        current_scene=null
        level.queue_free()
        await process_frame
    quit(0)
