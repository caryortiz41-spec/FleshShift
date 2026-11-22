extends SceneTree
## All eleven side-scrolling chapters must attach correctly themed noncolliding art.
const SCENES=["main","toybox","spore","gravity","library","clockwork",
    "mirror","sugar","graveyard","forge","void"]
const BIOMES=["living","toybox","spore","gravity","library","clockwork",
    "mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var palette:Array[String]=[]
    for index in range(SCENES.size()):
        var stage:Node2D=(load("res://"+SCENES[index]+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var scenery:Node2D=stage.get_node("ExpandedTraversalScenery")
        scenery.set_process(false)
        assert(scenery.biome==BIOMES[index])
        assert(scenery.z_index<0 and not scenery is CollisionObject2D)
        assert(scenery.get_child_count()==0)
        var span:float=1500.0 if index<2 else 1700.0
        assert(is_equal_approx(scenery.span,span))
        assert(scenery.gap_lefts.size()==2 and scenery.gap_widths.size()==2)
        for gap in range(2):
            assert(scenery.gap_lefts[gap]>=0)
            assert(scenery.gap_lefts[gap]+scenery.gap_widths[gap]<=span)
        var color:String=scenery.region_color.to_html()
        assert(color not in palette)
        palette.append(color)
        print("%s: %s THEME, UNIQUE PALETTE, BACKGROUND ONLY, %d GAPS: PASS" % [
            SCENES[index].to_upper(),BIOMES[index],scenery.gap_lefts.size()])
        current_scene=null
        stage.queue_free()
        await process_frame
    assert(palette.size()==11)
    print("ALL ELEVEN SIDE-SCROLLING WORLD IDENTITIES: PASS")
    quit(0)
