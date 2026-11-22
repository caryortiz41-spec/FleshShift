extends SceneTree
## Actual Volt Jelly at the upper Ocean checkpoint launches valid electric arcs.
const BOLT=preload("res://ocean_electric_bolt.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var jelly:Node2D=null
    for foe in get_nodes_in_group("ocean_enemy"):
        if foe.kind==foe.Type.VOLT_JELLY and foe.global_position.y< -2800:
            jelly=foe
            break
    assert(jelly!=null)
    jelly.set_process(false)
    jelly.global_position=Vector2(680,-3820)
    jelly.center=jelly.position
    stage.player.global_position=Vector2(875,-3820)
    jelly.target=stage.player
    jelly._bolt_direction=Vector2.RIGHT
    jelly._fire_electric_pair()
    var bolts:Array=[]
    for child in stage.get_children():
        if child.get_script()==BOLT:
            bolts.append(child)
    assert(bolts.size()==2)
    for bolt in bolts:
        bolt.set_process(false)
        bolt._process(.12)
        assert(not bolt.is_queued_for_deletion())
    print("ACTUAL UPPER-OCEAN JELLY FIRES TWO SURVIVING ELECTRIC ARCS: PASS")
    quit(0)
