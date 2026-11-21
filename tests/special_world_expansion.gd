extends SceneTree
## Bespoke world expansions: the two-stage Forge and vertical inverted Ocean.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var forge:Node2D=(load("res://forge.tscn") as PackedScene).instantiate()
    root.add_child(forge)
    current_scene=forge
    await process_frame
    forge.set_process(false)
    forge.player.set_physics_process(false)
    assert(forge.WIDTH==5600.0)
    assert(forge.CHECKPOINTS.size()==5)
    assert(forge.first_smith.global_position.x==5170)
    assert(forge._lower_floor.global_position.x==5220)
    assert(forge.first_smith.UNDERFORGE_MIN_X==4920)
    assert(forge.fire_geysers.LANES[0]==4928.0)
    assert(forge.get_node_or_null("ExpandedTraversalScenery")!=null)
    var floor_body:StaticBody2D=forge._arena_floor_shape.get_parent() as StaticBody2D
    assert(floor_body!=null and floor_body.global_position.x>4800)
    print("FORGE: EXTENDED APPROACH AND RELOCATED TWO-PHASE ARENA: PASS")
    current_scene=null
    forge.queue_free()
    await process_frame
    var ocean:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(ocean)
    current_scene=ocean
    await process_frame
    ocean.set_process(false)
    ocean.player.set_physics_process(false)
    assert(ocean.STAGE_TOP==-4350.0)
    assert(ocean.CHECKPOINTS.size()==5)
    assert(ocean.LEDGES.size()>=18)
    assert(ocean.ocean_world.POCKETS.size()==6)
    assert(ocean.skywhale.global_position.y==-4225)
    assert(ocean.camera.limit_top==-4520)
    print("OCEAN: EXTRA ASCENT, PLATFORMS, WATER POCKET AND HIGHER SKYWHALE: PASS")
    quit(0)
