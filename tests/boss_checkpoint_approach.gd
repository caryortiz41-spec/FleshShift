extends SceneTree
## Boss gates trigger after the last checkpoint, not before it.
## Save-changing integration audit; caller must back up and restore the save file.
const STAGES=["spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
const PROGRESS=preload("res://progress.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in STAGES:
        var save:Dictionary=PROGRESS.load_progress()
        save[name+"_checkpoint"]=0
        assert(PROGRESS.save_progress(save)==OK)
        var scene:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(scene)
        current_scene=scene
        await process_frame
        scene.set_process(false)
        scene.player.set_physics_process(false)
        if name=="library":
            scene._intro_active=false
            scene._spit_flight=0.0
            scene.player.transport_locked=false
        scene.player.global_position=scene.CHECKPOINTS[4]
        scene._process(.016)
        assert(scene._checkpoint==4)
        assert(not scene._boss_started)
        assert(scene.player._spawn==scene.CHECKPOINTS[4])
        var latest:Dictionary=PROGRESS.load_progress()
        assert(int(latest[name+"_checkpoint"])==4)
        scene.player.global_position.x+=72.0
        scene._process(.016)
        assert(scene._boss_started)
        print("%s: FINAL CHECKPOINT SAVES BEFORE BOSS INTRO: PASS" % name.to_upper())
        current_scene=null
        scene.queue_free()
        await process_frame
    quit(0)
