extends SceneTree
## Ocean atmosphere remains inside backdrop draw and leaves traversal intact.
const OCEAN=preload("res://ocean_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var art:Node2D=stage.ocean_world
    assert(art.get_script()==OCEAN and art.z_index<0)
    assert(not art is CollisionObject2D)
    assert(art.get_child_count()==1)
    assert(OCEAN.POCKETS.size()==6)
    assert(OCEAN.TOP==-4400.0 and OCEAN.BOTTOM==580.0)
    var original:Vector2=stage.player.global_position
    var count:int=stage.get_child_count()
    art.set_process(false)
    art.monster_wait=99
    art._process(.5)
    assert(art.elapsed>=.5)
    assert(art.get_child_count()==1 and stage.get_child_count()==count)
    assert(stage.player.global_position==original)
    print("OCEAN ABYSSAL GARDEN: FULL DEPTH, ORIGINAL POCKETS AND ZERO NEW COLLIDERS: PASS")
    quit(0)
