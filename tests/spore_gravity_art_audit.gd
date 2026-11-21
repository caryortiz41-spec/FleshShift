extends SceneTree
const SPORE=preload("res://spore_world.gd")
const GRAVITY=preload("res://gravity_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    assert(SPORE.ILLUSTRATED_BACKDROP!=null)
    assert(SPORE.ILLUSTRATED_BACKDROP.get_size()==Vector2(3400,900))
    assert(SPORE.GAP_RECTS==[Vector2(1020,1100),Vector2(2340,2440)])
    print("SPORE ORIGINAL FULL-WIDTH ART IMPORTED; DANGER GAPS PRESERVED: PASS")
    assert(GRAVITY.ILLUSTRATED_BACKDROP!=null)
    assert(GRAVITY.ILLUSTRATED_BACKDROP.get_size()==Vector2(3500,1060))
    assert(GRAVITY.GAP_RECTS==[Vector2(1060,1140),Vector2(2400,2480)])
    print("GRAVITY ORIGINAL FULL-WIDTH ART IMPORTED; DANGER GAPS PRESERVED: PASS")
    for world in ["spore","gravity"]:
        var stage:Node2D=(load("res://%s.tscn"%world) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        var art:Node2D=null
        for child in stage.get_children():
            if child.get_script()==SPORE or child.get_script()==GRAVITY:
                art=child
                break
        assert(art!=null and art.z_index<0)
        print("%s ART REMAINS BEHIND THE COLLIDABLE WORLD: PASS"%world.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
