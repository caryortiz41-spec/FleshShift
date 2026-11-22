extends SceneTree
const STAGES=["toybox","spore","clockwork","forge"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in STAGES:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        for i in range(1,3):
            var sentry:CharacterBody2D=stage.get_node("IronReliquary%d" % i)
            sentry.set_physics_process(false)
            assert(sentry!=null and sentry.is_in_group("enemy"))
            var standing:bool=false
            var platforms:Array=stage.FLOOR_RECTS if name=="toybox" else stage.PLATFORMS
            for rect in platforms:
                if rect.size.y>90 and sentry.position.x>rect.position.x+25 and sentry.position.x<rect.end.x-25 and absf(rect.position.y-535)<6:
                    standing=true
            assert(standing)
            assert(sentry.shield_health==62.0)
        print("%s: TWO ARMORED GUARDS ON SOLID PLATFORM: PASS" % name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
