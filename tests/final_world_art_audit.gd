extends SceneTree
## World X-XII painting must not alter pit hazards or combat geometry.
const GRAVE=preload("res://graveyard_world.gd")
const FORGE=preload("res://forge_world.gd")
const VOID=preload("res://void_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var specs: Array=[
        ["graveyard",GRAVE,Vector2(3900,1040)],
        ["forge",FORGE,Vector2(3900,1090)],
        ["void",VOID,Vector2(3900,1100)]
    ]
    for spec in specs:
        var name:String=spec[0]
        var script=spec[1]
        var dimensions:Vector2=spec[2]
        assert(script.ILLUSTRATED_BACKDROP!=null)
        assert(script.ILLUSTRATED_BACKDROP.get_size()==dimensions)
        assert(script.GAP_RECTS==[Vector2(1060,1140),Vector2(2400,2480)])
        print("%s PAINTING DIMENSIONS AND LETHAL PITS PRESERVED: PASS"%name.to_upper())
        var stage:Node2D=(load("res://%s.tscn"%name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        assert(stage.scenery!=null and stage.scenery.z_index<0)
        assert(stage.scenery.ILLUSTRATED_BACKDROP==script.ILLUSTRATED_BACKDROP)
        print("%s ILLUSTRATION BEHIND THE LIVE LEVEL: PASS"%name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
