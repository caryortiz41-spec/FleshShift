extends SceneTree
## Detect unreachable checkpoint positions and gaps too large for the starter Human.
const STAGES=["main","toybox","spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in STAGES:
        var scene:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(scene)
        current_scene=scene
        await process_frame
        scene.set_process(false)
        scene.player.set_physics_process(false)
        var rects:Array=[]
        var checkpoints:Array=scene.CHECKPOINT_POSITIONS if name=="main" else (scene.TOYBOX_CHECKPOINTS if name=="toybox" else scene.CHECKPOINTS)
        var platform_list:Array=scene.PLATFORMS if name!="toybox" else scene.FLOOR_RECTS
        for platform in platform_list:
            if platform.size.y>90 and absf(platform.position.y-535)<=8:
                rects.append(platform)
        rects.sort_custom(func(a:Rect2,b:Rect2)->bool:return a.position.x<b.position.x)
        var furthest:float=rects[0].end.x
        var gaps:Array=[]
        for rect in rects.slice(1):
            if rect.position.x>furthest+.01:
                var gap:float=rect.position.x-furthest
                assert(gap<=145.0)
                gaps.append(gap)
            furthest=maxf(furthest,rect.end.x)
        for index in range(3,checkpoints.size()):
            var checkpoint:Vector2=checkpoints[index]
            var standing:bool=false
            for platform in rects:
                if checkpoint.x>platform.position.x+20 and checkpoint.x<platform.end.x-20:
                    standing=true
            assert(standing)
        print("%s: %d FLOOR GAPS WITHIN HUMAN JUMP, %d SAFE CHECKPOINTS: PASS" %
            [name.to_upper(),gaps.size(),maxi(0,checkpoints.size()-3)])
        current_scene=null
        scene.queue_free()
        await process_frame
    quit(0)
