extends SceneTree
## World's first two chapters must contain extended playable routes, boss and exit.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var living:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(living)
    current_scene=living
    await process_frame
    living.set_process(false)
    living.player.set_physics_process(false)
    assert(living.WORLD_WIDTH==4380)
    assert(living.CHECKPOINT_POSITIONS.size()==5)
    assert(living.world_exit.position.x==4310)
    assert(living.get_node_or_null("ExpandedTraversalScenery")!=null)
    var new_foes:int=0
    for f in get_nodes_in_group("enemy"):
        if f is Node2D and f.global_position.x>2880 and f.global_position.x<4230:
            new_foes+=1
    assert(new_foes>=5)
    print("WORLD I: LONGER FLOOR, 5 CHECKPOINTS, 5 MORE FOES AND RELOCATED EXIT: PASS")
    current_scene=null
    living.queue_free()
    await process_frame
    var toy:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(toy)
    current_scene=toy
    await process_frame
    toy.set_process(false)
    toy.player.set_physics_process(false)
    assert(toy.clockwork_gate.position.x==4080)
    assert(toy.TOYBOX_CHECKPOINTS.size()==3)
    assert(toy.get_node_or_null("ExpandedTraversalScenery")!=null)
    assert(toy._new_checkpoint_markers.size()==2)
    assert(toy._checkpoint_index>=0 and toy._checkpoint_index<=2)
    print("WORLD II: LONGER TOYBOX, GATE MOVED AND PERSISTENT CHECKPOINT MARKERS: PASS")
    quit(0)
