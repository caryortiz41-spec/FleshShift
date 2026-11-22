extends SceneTree
## Actual GPU frame-pacing probe for expanded-world art.
## Diagnostic only: performance depends on driver, workload and window state.
const WORLDS=["spore","toybox","gravity","forge","void"]
const WARMUP_FRAMES:=15
const MEASURE_FRAMES:=90
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var all_medians:Array[float]=[]
    for name in WORLDS:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var art:Node2D=stage.get_node("ExpandedTraversalScenery")
        var camera:Camera2D=null
        if name=="toybox":
            for child in stage.player.get_children():
                if child is Camera2D:
                    camera=child
        else:
            camera=stage.camera
        assert(camera!=null)
        camera.make_current()
        camera.position_smoothing_enabled=false
        camera.limit_left=-10000
        camera.limit_right=10000
        stage.player.global_position=art.global_position+Vector2(1110,490)
        camera.reset_smoothing()
        for warm in range(WARMUP_FRAMES):
            await process_frame
        var deltas:Array[float]=[]
        var stamp:int=Time.get_ticks_usec()
        for frame in range(MEASURE_FRAMES):
            await process_frame
            var now:int=Time.get_ticks_usec()
            deltas.append(float(now-stamp)*.001)
            stamp=now
        deltas.sort()
        var median:float=deltas[deltas.size()/2]
        var p95:float=deltas[int(float(deltas.size()-1)*.95)]
        var average:float=0.0
        for item in deltas:
            average+=item
        average/=float(deltas.size())
        all_medians.append(median)
        assert(median>0 and average>0)
        print("%s GPU FRAME PACING: mean %.2fms median %.2fms p95 %.2fms approx median %.1f FPS" % [
            name.to_upper(),average,median,p95,1000.0/median])
        current_scene=null
        stage.queue_free()
        await process_frame
    print("FIVE BIOMES FRAME-PACING DIAGNOSTIC COMPLETE; NOT A CROSS-HARDWARE BENCHMARK")
    quit(0)
