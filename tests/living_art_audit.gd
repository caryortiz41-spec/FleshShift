extends SceneTree
## A rendered texture must be present, without changing playable platforms.
const WORLD=preload("res://living_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    assert(WORLD.ILLUSTRATED_BACKDROP!=null)
    assert(WORLD.ILLUSTRATED_BACKDROP.get_width()==2880)
    assert(WORLD.ILLUSTRATED_BACKDROP.get_height()==990)
    print("LIVING WORLD PAINTING IMPORTED AT FULL LEVEL WIDTH: PASS")
    var scene:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(scene)
    current_scene=scene
    await process_frame
    scene.set_process(false)
    var art:Node2D=scene.scenery
    assert(art!=null and art.z_index<0)
    assert(art.ILLUSTRATED_BACKDROP==WORLD.ILLUSTRATED_BACKDROP)
    print("PAINTING STAYS BEHIND PLAYABLE LEVEL GEOMETRY: PASS")
    # Expanded chapters add new grounded platforms, but the original art
    # must still align with every platform in the illustrated opening.
    for original in WORLD.PLATFORMS:
        assert(original in scene.PLATFORMS)
    assert(scene.PLATFORMS.size()>=WORLD.PLATFORMS.size())
    print("ILLUSTRATION PRESERVES ALL ORIGINAL PLATFORM BOUNDS: PASS")
    quit(0)
