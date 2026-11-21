extends SceneTree
## Painting additions must leave both worlds' collision geometry untouched.
const TOY=preload("res://toybox_scenery.gd")
const SEA=preload("res://ocean_world.gd")
const TOYSCENE=preload("res://toybox_scene.gd")
const SEASCENE=preload("res://ocean_scene.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    assert(TOY.ILLUSTRATED_BACKDROP!=null)
    assert(TOY.ILLUSTRATED_BACKDROP.get_size()==Vector2(2700,980))
    assert(TOYSCENE.FLOOR_RECTS==TOY.FLOOR_RECTS)
    print("TOYBOX PAINTING IMPORTED; EXISTING PLATFORM RECTS RETAINED: PASS")
    assert(SEA.ILLUSTRATED_BACKDROP!=null)
    assert(SEA.ILLUSTRATED_BACKDROP.get_size()==Vector2(1280,4080))
    assert(SEA.TOP==-3200.0 and SEA.BOTTOM==580.0)
    assert(SEASCENE.STAGE_TOP==-3150.0 and SEASCENE.STAGE_FLOOR==530.0)
    print("OCEAN FULL VERTICAL PAINTING IMPORTED; LEVEL LIMITS RETAINED: PASS")
    var toy:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(toy)
    current_scene=toy
    await process_frame
    toy.set_process(false)
    var toyart:Node2D=null
    for node in toy.get_children():
        if node.get_script()==TOY:
            toyart=node
    assert(toyart!=null and toyart.z_index<0)
    print("TOYBOX PAINTED WORLD STAYS BEHIND THE ACTIVE PLAYER: PASS")
    current_scene=null
    toy.queue_free()
    await process_frame
    var ocean:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(ocean)
    current_scene=ocean
    await process_frame
    ocean.set_process(false)
    assert(ocean.ocean_world!=null and ocean.ocean_world.z_index<0)
    assert(ocean.ocean_world.ILLUSTRATED_BACKDROP==SEA.ILLUSTRATED_BACKDROP)
    print("OCEAN PAINTED WORLD STAYS BEHIND COMBAT AND WATER POCKETS: PASS")
    quit(0)
