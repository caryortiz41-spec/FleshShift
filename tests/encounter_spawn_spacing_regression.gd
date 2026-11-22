extends SceneTree
## Regression against unfair overlaps while preserving solid ground and checkpoints.
const FIXES={
    "main":{1:2950.0,2:3690.0},
    "toybox":{1:2755.0},
    "spore":{1:3435.0},
    "forge":{1:3970.0}
}
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in FIXES:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var floor:Array=stage.FLOOR_RECTS if name=="toybox" else stage.PLATFORMS
        var checkpoints:Array=stage.CHECKPOINT_POSITIONS if name=="main" else (stage.TOYBOX_CHECKPOINTS if name=="toybox" else stage.CHECKPOINTS)
        for index in FIXES[name]:
            var trap:Node2D=stage.get_node("ExtendedHazard%d" % index)
            var x:float=FIXES[name][index]
            assert(is_equal_approx(trap.global_position.x,x))
            var on_floor:bool=false
            for platform in floor:
                if platform.size.y>100 and absf(platform.position.y-530)<8:
                    if x>platform.position.x+40 and x<platform.end.x-40:
                        on_floor=true
            assert(on_floor)
            var nearest_foe:float=INF
            for foe in get_nodes_in_group("enemy"):
                if foe is Node2D:
                    nearest_foe=minf(nearest_foe,foe.global_position.distance_to(trap.global_position))
            assert(nearest_foe>100)
            var nearest_checkpoint:float=INF
            for cp in checkpoints:
                nearest_checkpoint=minf(nearest_checkpoint,cp.distance_to(trap.global_position))
            assert(nearest_checkpoint>165)
            print("%s TRAP%d: GROUND VERIFIED; FOE %.0fPX, CHECKPOINT %.0fPX: PASS" % [name.to_upper(),index,nearest_foe,nearest_checkpoint])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
