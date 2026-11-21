extends SceneTree
## Painted backgrounds must preserve platform gaps and stay behind action.
const LIB=preload("res://library_world.gd")
const CLOCK=preload("res://clockwork_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    assert(LIB.ILLUSTRATED_BACKDROP!=null)
    assert(LIB.ILLUSTRATED_BACKDROP.get_size()==Vector2(3560,995))
    assert(LIB.GAP_RECTS==[Vector2(1060,1140),Vector2(2400,2480)])
    print("LIBRARY PAINTING IMPORTED; ORIGINAL PIT RECTS RETAINED: PASS")
    assert(CLOCK.ILLUSTRATED_BACKDROP!=null)
    assert(CLOCK.ILLUSTRATED_BACKDROP.get_size()==Vector2(3700,1060))
    assert(CLOCK.GAP_RECTS==[Vector2(1060,1140),Vector2(2400,2480)])
    print("CLOCKWORK PAINTING IMPORTED; ORIGINAL PIT RECTS RETAINED: PASS")
    for stage_name in ["library","clockwork"]:
        var stage:Node2D=(load("res://%s.tscn"%stage_name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        assert(stage.scenery!=null and stage.scenery.z_index<0)
        assert(stage.scenery.ILLUSTRATED_BACKDROP!=null)
        print("%s ART BELOW COLLIDABLE STAGE: PASS"%stage_name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
