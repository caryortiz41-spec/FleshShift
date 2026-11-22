extends SceneTree
## Diagnostic: compare painted extended-corridor pits against actual solid floors.
const NAMES=["spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in NAMES:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        var art:Node2D=stage.get_node("ExpandedTraversalScenery")
        var span:float=art.span
        var begin:float=art.global_position.x
        var floor:Array=[]
        for rect in stage.PLATFORMS:
            if rect.size.y>90 and absf(rect.position.y-535.0)<30:
                floor.append(rect)
        floor.sort_custom(func(a,b):return a.position.x<b.position.x)
        assert(is_equal_approx(span,1700.0))
        assert(art.gap_lefts.size()==2 and art.gap_widths.size()==2)
        var probes:Array=[]
        for i in range(int(span)):
            var xx:float=begin+float(i)+.5
            var solid:bool=false
            for rect in floor:
                if xx>=rect.position.x and xx<=rect.end.x:
                    solid=true
                    break
            var gap_art:bool=false
            for g in range(art.gap_lefts.size()):
                var left:float=begin+float(art.gap_lefts[g])
                var right:float=left+float(art.gap_widths[g])
                if xx>=left and xx<right:
                    gap_art=true
            if gap_art==solid:
                probes.append("%.0f" % xx)
        assert(probes.is_empty(),"%s painted gaps disagree with real floor at %s" % [name,", ".join(probes.slice(0,12))])
        print("%s 1,700 FLOOR PIXELS MATCH TWO PAINTED PIT ZONES: PASS" % name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
