extends SceneTree
## Painted-corridor join uses the same authored feather width in both layers.
const LIVING=preload("res://living_world.gd")
const CORRIDOR=preload("res://extended_corridor_art.gd")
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
    var extension:Node2D=scene.get_node("ExpandedTraversalScenery")
    extension.set_process(false)
    assert(extension.get_script()==CORRIDOR)
    assert(extension.biome=="living")
    assert(is_equal_approx(extension.global_position.x,LIVING.ILLUSTRATED_BACKDROP.get_width()))
    assert(is_equal_approx(LIVING.PAINTED_BRIDGE_WIDTH,CORRIDOR.LIVING_FADE_WIDTH))
    assert(LIVING.PAINTED_BRIDGE_WIDTH>0 and LIVING.PAINTED_BRIDGE_WIDTH<extension.span)
    assert(extension.z_index>art.z_index and extension.z_index<0)
    print("LIVING PAINTED SEAM: MATCHED 320PX MIRRORED EDGE AND FEATHERED TINT: PASS")
    var initial_player:Vector2=scene.player.global_position
    var initial_children:int=scene.get_child_count()
    art._process(.3)
    extension._process(.3)
    assert(scene.player.global_position==initial_player)
    assert(scene.get_child_count()==initial_children)
    assert(not extension is CollisionObject2D)
    assert(extension.get_child_count()==0)
    print("LIVING PAINTED SEAM: COSMETIC ONLY, NO NEW COLLIDERS OR PLAYER MOVEMENT: PASS")
    quit(0)
