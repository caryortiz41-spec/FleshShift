extends SceneTree
## Integrated checkpoint/save/respawn validation, Worlds IV–XII.
## Use a save backup; this intentionally writes progress keys during testing.
const STAGES:=["spore","gravity","library","clockwork","mirror",
    "sugar","graveyard","forge","void"]
const PROGRESS=preload("res://progress.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for stage_name in STAGES:
        var key:String=stage_name+"_checkpoint"
        var data:Dictionary=PROGRESS.load_progress()
        data[key]=0
        assert(PROGRESS.save_progress(data)==OK)
        var stage:Node2D=(load("res://"+stage_name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        # World VI opens with a scripted ink-spit entry cinematic. Finish that
        # introduction before testing its ordinary checkpoint logic.
        if stage_name=="library":
            stage._intro_active=false
            stage._spit_flight=0.0
            stage.player.transport_locked=false
        assert(stage._checkpoint==0)
        for i in [1,2]:
            stage.player.global_position=stage.CHECKPOINTS[i]
            stage._process(.016)
            assert(stage._checkpoint==i)
            assert(stage.player._spawn==stage.CHECKPOINTS[i])
            assert(int(PROGRESS.load_progress()[key])==i)
            print("%s CHECKPOINT %d SAVED: PASS" % [stage_name.to_upper(),i])
        stage.player.global_position=Vector2(120,0)
        stage.player._respawn_after_defeat()
        assert(stage.player.global_position==stage.CHECKPOINTS[2])
        print("%s CHECKPOINT RESPAWN POSITION: PASS" % stage_name.to_upper())
        # Dispose of the old world; its active logic must not interfere with
        # the freshly loaded checkpoint.
        current_scene=null
        stage.queue_free()
        await process_frame
        # New scene must actually load the persisted checkpoint.
        var fresh:Node2D=(load("res://"+stage_name+".tscn") as PackedScene).instantiate()
        root.add_child(fresh)
        current_scene=fresh
        await process_frame
        fresh.player.set_physics_process(false)
        assert(fresh._checkpoint==2)
        assert(fresh.player._spawn==fresh.CHECKPOINTS[2])
        assert(fresh.player.global_position.distance_to(fresh.CHECKPOINTS[2])<12.0)
        print("%s RELOAD PRESERVES CHECKPOINT: PASS" % stage_name.to_upper())
        current_scene=null
        fresh.queue_free()
        await process_frame
    quit(0)
