extends SceneTree
## Every illustrated ledge is an exact copy of the Ocean's existing collider.
const PAINT=preload("res://ocean_ruined_ledge_art.gd")
const STAGE=preload("res://ocean_scene.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var level:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var art:Node2D=level.get_node_or_null("OceanRuinedLedges")
    assert(art!=null and art.get_script()==PAINT)
    assert(art.z_index>level.ocean_world.z_index and art.z_index<0)
    assert(not art is CollisionObject2D and art.get_child_count()==0)
    assert(art.surfaces.size()==STAGE.LEDGES.size())
    for i in range(STAGE.LEDGES.size()):
        assert(art.surfaces[i]==STAGE.LEDGES[i])
    var start:Vector2=level.player.global_position
    var children:int=level.get_child_count()
    art.set_process(false)
    art._process(.4)
    assert(is_equal_approx(art.elapsed,.4))
    assert(level.player.global_position==start and level.get_child_count()==children)
    print("OCEAN RUINED LEDGES: EXACT 18 ORIGINAL COLLIDERS, ZERO NEW PHYSICS: PASS")
    quit(0)
