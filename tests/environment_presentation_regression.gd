extends SceneTree
## Checks biome-specific atmospheric art stays cosmetic across all 12 chapters.
const ATMOSPHERE=preload("res://environment_atmosphere.gd")
const CASES=[
    ["living_world",0],["toybox_scenery",1],["ocean_world",2],
    ["spore_world",3],["gravity_world",4],["library_world",5],
    ["clockwork_world",6],["mirror_world",7],["sugar_world",8],
    ["graveyard_world",9],["forge_world",10],["void_world",11]
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for item in CASES:
        var scene:Node2D=(load("res://%s.gd" % item[0]) as Script).new()
        root.add_child(scene)
        scene.set_process(false)
        var layer:Node2D=scene.get_node_or_null("AtmosphericPresentation")
        assert(layer!=null)
        assert(layer.get_script()==ATMOSPHERE)
        assert(layer.biome==item[1])
        assert(layer.span>=100 and layer.bottom>layer.top)
        assert(not layer is CollisionObject2D)
        assert(layer.get_child_count()==0)
        assert(ATMOSPHERE.PALETTES[item[1]][0]!=ATMOSPHERE.PALETTES[(item[1]+1)%12][0])
        layer.set_process(false)
        layer._process(.5)
        assert(is_equal_approx(layer._clock,.5))
        scene.queue_free()
        await process_frame
        print("%s ATMOSPHERE PALETTE, DEPTH, MOTION, NO COLLISION: PASS" % item[0])
    print("ALL 12 CHAPTER PRESENTATION LAYERS: PASS")
    quit(0)
